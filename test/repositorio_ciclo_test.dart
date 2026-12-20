// Qué hace: PRUEBAS de guardar el ciclo y sus reservas, y del resumen que junta gastos fijos y
//           ahorro. Comprueban que nunca hay dos ciclos abiertos, que borrar el pago de una
//           reserva la devuelve a "por pagar", y que nada se descuenta dos veces.
// Lenguaje: Dart (pruebas).
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yupanapay/datos/base_de_datos/base_de_datos.dart';
import 'package:yupanapay/datos/repositorio_ciclo.dart';
import 'package:yupanapay/datos/repositorio_drift.dart';
import 'package:yupanapay/dominio/ciclo.dart';
import 'package:yupanapay/dominio/modelos.dart';
import 'package:yupanapay/dominio/planes.dart';

Movimiento _mov(String id, TipoMovimiento tipo, int centimos, DateTime fecha, {bool propias = false}) => Movimiento(
      id: id,
      tipo: tipo,
      montoCentimos: centimos,
      categoriaId: tipo == TipoMovimiento.gasto ? 'otros' : 'otros_ingresos',
      fecha: fecha,
      metodo: MetodoPago.efectivo,
      entreMisCuentas: propias,
    );

/// Mediodía de Lima.
DateTime _el(int dia, [int mes = 10]) => DateTime.utc(2026, mes, dia, 17);

final _ciclo = Ciclo(inicio: DateTime.utc(2026, 10, 25), proximoDeposito: DateTime.utc(2026, 11, 25));

GastoFijo _fijo(int dia, {String id = 'f'}) =>
    GastoFijo(id: id, nombre: 'Cuarto', montoCentimos: 10000, categoriaId: 'hogar', diaDelMes: dia);

void main() {
  group('Guardar el ciclo', () {
    late BaseDeDatos bd;
    late RepositorioCiclo repo;
    setUp(() {
      bd = BaseDeDatos(NativeDatabase.memory());
      repo = RepositorioCiclo(bd);
    });
    tearDown(() => bd.close());

    test('se guarda y se lee igual', () async {
      expect(await repo.abierto(), isNull);
      await repo.abrir(Ciclo(
        inicio: _ciclo.inicio,
        proximoDeposito: _ciclo.proximoDeposito,
        cuentaDesde: _el(28),
        saldoInicialCentimos: 5000,
      ));
      final leido = (await repo.abierto())!;
      expect(leido.id, isNotEmpty);
      expect(leido.inicio, _ciclo.inicio);
      expect(leido.proximoDeposito, _ciclo.proximoDeposito);
      expect(leido.cuentaDesde!.isAtSameMomentAs(_el(28)), isTrue);
      expect(leido.saldoInicialCentimos, 5000);
    });

    test('abrir otro cierra el anterior y pasa las reservas sin pagar', () async {
      await repo.abrir(_ciclo);
      final primero = (await repo.abierto())!;
      await repo.guardarReserva(primero.id, const Reserva(nombre: 'Viaje', montoCentimos: 8000));
      final pendientes = await repo.reservasDe(primero.id);
      await repo.abrir(
        Ciclo(inicio: DateTime.utc(2026, 11, 25), proximoDeposito: DateTime.utc(2026, 12, 25)),
        mantener: pendientes,
      );
      final segundo = (await repo.abierto())!;
      expect(segundo.inicio, DateTime.utc(2026, 11, 25));
      expect((await repo.reservasDe(segundo.id)).single.nombre, 'Viaje');
      // La del ciclo anterior queda como estaba.
      expect((await repo.reservasDe(primero.id)).single.id, pendientes.single.id);
      final abiertos = await (bd.select(bd.ciclos)..where((t) => t.cerradoEn.isNull())).get();
      expect(abiertos, hasLength(1));
    });

    test('borrar el gasto con que se pagó una reserva la deja otra vez por pagar', () async {
      await repo.abrir(_ciclo);
      final ciclo = (await repo.abierto())!;
      await repo.guardarReserva(ciclo.id, const Reserva(nombre: 'Viaje', montoCentimos: 8000));
      final reserva = (await repo.reservasDe(ciclo.id)).single;
      final movimientos = RepositorioDrift(bd);
      await movimientos.guardarMovimiento(_mov('g', TipoMovimiento.gasto, 8000, _el(28)));
      await repo.marcarPagada(reserva.id, movimientoId: 'g');
      expect((await repo.reservasDe(ciclo.id)).single.pagada, isTrue);
      await movimientos.eliminarMovimiento('g');
      final despues = (await repo.reservasDe(ciclo.id)).single;
      expect(despues.pagada, isFalse);
      expect(despues.movimientoId, isNull);
    });
  });

  group('Gastos fijos del ciclo', () {
    test('cuenta el que vence el mes siguiente, antes del depósito', () {
      final pendientes = gastosFijosDelCiclo(_ciclo, [_fijo(1)], const []);
      expect(pendientes.single.vence, DateTime.utc(2026, 11, 1));
    });

    test('el que vence el día del próximo depósito es del ciclo siguiente', () {
      expect(gastosFijosDelCiclo(_ciclo, [_fijo(25)], const []).single.vence, DateTime.utc(2026, 10, 25));
    });

    test('pagado no se descuenta', () {
      final pago = _mov(idDelPago('f', DateTime(2026, 11)), TipoMovimiento.gasto, 10000, _el(1, 11));
      expect(gastosFijosDelCiclo(_ciclo, [_fijo(1)], [pago]), isEmpty);
    });

    test('lo vencido antes de empezar a contar no entra', () {
      final aMedias = Ciclo(inicio: _ciclo.inicio, proximoDeposito: _ciclo.proximoDeposito, cuentaDesde: _el(5, 11));
      expect(gastosFijosDelCiclo(aMedias, [_fijo(1)], const []), isEmpty);
    });

    test('un ciclo que cruza el año no se queda sin revisar ningún mes', () {
      final largo = Ciclo(inicio: DateTime.utc(2026, 12, 25), proximoDeposito: DateTime.utc(2027, 1, 25));
      expect(gastosFijosDelCiclo(largo, [_fijo(31)], const []).single.vence, DateTime.utc(2026, 12, 31));
    });
  });

  group('Resumen', () {
    final movimientos = [_mov('d', TipoMovimiento.ingreso, 35000, _el(25))];

    test('descuenta reservas, gastos fijos y ahorro', () {
      final resumen = resumirCiclo(
        ciclo: _ciclo,
        movimientos: movimientos,
        reservas: const [Reserva(nombre: 'Viaje', montoCentimos: 5000)],
        gastosFijos: [_fijo(1)],
        ahorroCentimos: 2000,
        ahora: _el(25),
      )!;
      final activo = resumen.resultado as CicloActivo;
      expect(activo.reservadoCentimos, 17000);
      expect(activo.disponibleCentimos, 18000);
      expect(activo.saldoDiarioCentimos, 18000 ~/ 31);
    });

    test('al terminar el ciclo el ahorro ya no se descuenta: es lo que quedó', () {
      final resumen = resumirCiclo(
        ciclo: _ciclo,
        movimientos: movimientos,
        ahorroCentimos: 2000,
        ahora: _el(25, 11),
      )!;
      expect((resumen.resultado as DepositoPendiente).disponibleCentimos, 35000);
    });

    test('sin ciclo no hay resumen', () {
      expect(resumirCiclo(ciclo: null, movimientos: movimientos, ahora: _el(25)), isNull);
    });

    test('posibles depósitos: solo ingresos cercanos a la fecha y no propios', () {
      final hallados = posiblesDepositos(_ciclo, [
        ...movimientos, // el que abrió este ciclo
        _mov('lejano', TipoMovimiento.ingreso, 90000, _el(10, 11)),
        _mov('chico', TipoMovimiento.ingreso, 500, _el(24, 11)),
        _mov('bueno', TipoMovimiento.ingreso, 35000, _el(23, 11)),
        _mov('propio', TipoMovimiento.ingreso, 99000, _el(24, 11), propias: true),
        _mov('gasto', TipoMovimiento.gasto, 99000, _el(24, 11)),
      ]);
      expect(hallados.map((m) => m.id), ['bueno', 'chico']);
    });
  });
}
