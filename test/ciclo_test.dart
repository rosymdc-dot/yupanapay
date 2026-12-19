// Qué hace: PRUEBAS del saldo diario por ciclo de depósito. Cada resultado esperado está
//           calculado a mano en el comentario, no copiado de lo que respondió la app.
// Lenguaje: Dart (flutter_test).
import 'package:flutter_test/flutter_test.dart';
import 'package:yupanapay/dominio/calendario_ciclo.dart';
import 'package:yupanapay/dominio/ciclo.dart';
import 'package:yupanapay/dominio/modelos.dart';

// El ejemplo de casi todas las pruebas: ciclo del 5 de octubre al 5 de noviembre (31 días),
// depósito de S/ 349.80, hoy es 17 de octubre (faltan 19 días) y se gastaron S/ 270. Quedan
// S/ 79.80, que entre 19 días son S/ 4.20.

/// Un día del calendario de Lima.
DateTime _dia(int anio, int mes, int dia) => DateTime.utc(anio, mes, dia);

/// Un momento según el reloj de Lima. Se arma en UTC (5 horas más) para que la prueba dé lo
/// mismo en una computadora de cualquier país.
DateTime _lima(int anio, int mes, int dia, [int hora = 0, int minuto = 0]) =>
    DateTime.utc(anio, mes, dia, hora + 5, minuto);

final _inicio = _dia(2026, 10, 5);
final _proximo = _dia(2026, 11, 5);
final _ciclo = Ciclo(inicio: _inicio, proximoDeposito: _proximo);
final _hoy = _lima(2026, 10, 17, 12);

Movimiento _mov(
  int centimos,
  DateTime fecha, {
  TipoMovimiento tipo = TipoMovimiento.gasto,
  bool porRevisar = false,
  bool entreMisCuentas = false,
}) =>
    Movimiento(
      id: '$tipo $centimos $fecha',
      tipo: tipo,
      montoCentimos: centimos,
      categoriaId: 'otros',
      fecha: fecha,
      metodo: MetodoPago.efectivo,
      porRevisar: porRevisar,
      entreMisCuentas: entreMisCuentas,
    );

Movimiento _ingreso(int centimos, DateTime fecha, {bool entreMisCuentas = false}) =>
    _mov(centimos, fecha, tipo: TipoMovimiento.ingreso, entreMisCuentas: entreMisCuentas);

/// El depósito del ejemplo: un ingreso más, anotado el 5 de octubre a las 9 de la mañana.
final _deposito = _ingreso(34980, _lima(2026, 10, 5, 9));

/// El gasto del ejemplo, hecho el 10 de octubre.
Movimiento _gasto([int centimos = 27000]) => _mov(centimos, _lima(2026, 10, 10));

/// Calcula y comprueba que hay un ciclo en curso. Si no se indica otro, el depósito es el del
/// ejemplo.
CicloActivo _activo({
  Ciclo? ciclo,
  Movimiento? deposito,
  List<Movimiento> movimientos = const [],
  List<Reserva> reservas = const [],
  DateTime? ahora,
}) {
  final resultado = calcularCiclo(
    ciclo: ciclo ?? _ciclo,
    movimientos: [deposito ?? _deposito, ...movimientos],
    reservas: reservas,
    ahora: ahora ?? _hoy,
  );
  expect(resultado, isA<CicloActivo>());
  return resultado as CicloActivo;
}

/// Todos los números de un resultado, para comparar dos de un golpe.
(int, int, int, int, int) _numeros(CicloActivo r) =>
    (r.ingresoCentimos, r.gastadoCentimos, r.reservadoCentimos, r.diasRestantes, r.diasDelCiclo);

void main() {
  group('Empezar a medio camino', () {
    // Es 17 de octubre a las 2 de la tarde, cobra los 5 y dice que le quedan S/ 79.80.
    final ahora = _lima(2026, 10, 17, 14);
    final ciclo = abrirCicloEmpezado(ahora: ahora, diaEsperado: 5, saldoCentimos: 7980);

    test('el ciclo va del depósito que ya pasó al que viene', () {
      expect(ciclo.inicio, _inicio);
      expect(ciclo.proximoDeposito, _proximo);
      expect(ciclo.primerDia, _dia(2026, 10, 17));
    });

    test('reparte lo que queda hoy entre los días que faltan, y arranca holgado', () {
      // 79.80 ÷ 19 días = 4.20
      final r = calcularCiclo(ciclo: ciclo, movimientos: const [], ahora: ahora) as CicloActivo;
      expect(r.saldoDiarioCentimos, 420);
      expect(r.saldoDiarioInicialCentimos, 420);
      expect(r.estado, EstadoSaldo.holgado);
    });

    test('lo anotado antes de responder no se descuenta otra vez', () {
      final antes = [_deposito, _gasto(), _mov(500, _lima(2026, 10, 17, 13))];
      final despues = _mov(300, _lima(2026, 10, 17, 15));
      final r = calcularCiclo(ciclo: ciclo, movimientos: [...antes, despues], ahora: ahora) as CicloActivo;
      expect(r.ingresoCentimos, 7980);
      expect(r.gastadoCentimos, 300);
    });

    test('quien lo configura el mismo día del depósito tiene el ciclo completo', () {
      final r = calcularCiclo(
        ciclo: abrirCicloEmpezado(ahora: _lima(2026, 10, 5, 10), diaEsperado: 5, saldoCentimos: 31000),
        movimientos: const [],
        ahora: _lima(2026, 10, 5, 10),
      ) as CicloActivo;
      expect(r.diasRestantes, 31);
      expect(r.saldoDiarioCentimos, 1000);
    });
  });

  test('lo que sobró del ciclo anterior se suma solo si la persona lo pide', () {
    final cobro = _lima(2026, 10, 5, 9);
    CicloActivo con(int sobrante) => calcularCiclo(
          ciclo: abrirCiclo(instanteDelCobro: cobro, diaEsperado: 5, sobranteCentimos: sobrante),
          movimientos: [_ingreso(31000, cobro)],
          ahora: cobro,
        ) as CicloActivo;
    expect(con(0).ingresoCentimos, 31000);
    expect(con(1200).ingresoCentimos, 32200);
  });

  group('Abrir el ciclo', () {
    test('con depósito el 31, el siguiente cae el 28 de febrero y no se salta el mes', () {
      final enero = abrirCiclo(instanteDelCobro: _lima(2026, 1, 31), diaEsperado: 31);
      expect(enero.proximoDeposito, _dia(2026, 2, 28));
      // Desde ese 28 vuelve al 31.
      final febrero = abrirCiclo(instanteDelCobro: _lima(2026, 2, 28), diaEsperado: 31);
      expect(febrero.proximoDeposito, _dia(2026, 3, 31));
      final bisiesto = abrirCiclo(instanteDelCobro: _lima(2028, 1, 31), diaEsperado: 31);
      expect(bisiesto.proximoDeposito, _dia(2028, 2, 29));
    });

    test('un depósito puntual abre el ciclo hasta el mismo día del otro mes', () {
      final ciclo = abrirCiclo(instanteDelCobro: _lima(2026, 10, 5), diaEsperado: 5);
      expect(ciclo.inicio, _dia(2026, 10, 5));
      expect(ciclo.proximoDeposito, _dia(2026, 11, 5));
    });

    test('un depósito adelantado abre el ciclo el día que entró la plata', () {
      final cobro = _lima(2026, 10, 3, 8);
      final ciclo = abrirCiclo(instanteDelCobro: cobro, diaEsperado: 5);
      expect(ciclo.inicio, _dia(2026, 10, 3));
      // Llega al 5 de NOVIEMBRE: con el 5 de octubre el ciclo duraría dos días.
      expect(ciclo.proximoDeposito, _dia(2026, 11, 5));
      expect(diasDelCiclo(ciclo.inicio, ciclo.proximoDeposito), 33);

      final r = _activo(ciclo: ciclo, deposito: _ingreso(35000, cobro), ahora: _lima(2026, 10, 3, 9));
      expect(r.ingresoCentimos, 35000);
    });

    test('un cobro a las 23:59 de Lima abre el ciclo ese día, aunque en UTC sea mañana', () {
      final ciclo = abrirCiclo(instanteDelCobro: _lima(2026, 10, 5, 23, 59), diaEsperado: 5);
      expect(ciclo.inicio, _dia(2026, 10, 5));
    });

    test('un ciclo se arma con días, no con momentos', () {
      expect(() => Ciclo(inicio: DateTime(2026, 10, 5), proximoDeposito: _proximo), throwsArgumentError);
      expect(() => Ciclo(inicio: _inicio, proximoDeposito: _lima(2026, 11, 5)), throwsArgumentError);
    });
  });

  group('Ingresos', () {
    test('el depósito se cuenta una sola vez', () {
      final r = _activo();
      expect(r.ingresoCentimos, 34980);
      expect(r.disponibleCentimos, 34980);
    });

    test('dos depósitos en un ciclo suman al ingreso y no lo reinician', () {
      final r = _activo(movimientos: [_gasto(), _ingreso(10000, _lima(2026, 10, 12))]);
      expect(r.ingresoCentimos, 44980);
      expect(r.inicio, _inicio);
      expect(r.proximoDeposito, _proximo);
      expect(r.diasDelCiclo, 31);
      // 44 980 − 27 000 = 17 980; entre 19 días = 946.3…
      expect(r.disponibleCentimos, 17980);
      expect(r.saldoDiarioCentimos, 946);
    });

    test('una devolución dentro del ciclo sube el disponible', () {
      expect(_activo(movimientos: [_gasto()]).saldoDiarioCentimos, 420);
      final r = _activo(movimientos: [_gasto(), _ingreso(1900, _lima(2026, 10, 16))]);
      // 34 980 + 1 900 − 27 000 = 9 880; entre 19 días = 520 exacto.
      expect(r.ingresoCentimos, 36880);
      expect(r.disponibleCentimos, 9880);
      expect(r.saldoDiarioCentimos, 520);
    });

    test('el depósito del ciclo siguiente no entra en este', () {
      final r = _activo(movimientos: [_ingreso(34980, _lima(2026, 11, 5))]);
      expect(r.ingresoCentimos, 34980);
    });

    test('sin ningún ingreso anotado el saldo es 0, nunca negativo', () {
      final r = calcularCiclo(ciclo: _ciclo, movimientos: [_gasto(500)], ahora: _hoy) as CicloActivo;
      expect(r.disponibleCentimos, -500);
      expect(r.saldoDiarioCentimos, 0);
      expect(r.saldoDiarioInicialCentimos, 0);
      expect(r.siGasto(100), 0);
    });
  });

  group('Reservas', () {
    test('una reserva mayor que lo disponible deja el número en cero', () {
      // Quedan S/ 79.80 y el cuarto cuesta S/ 200.
      final cuarto = Reserva(nombre: 'Cuarto', montoCentimos: 20000, fecha: _dia(2026, 10, 20));
      final r = _activo(movimientos: [_gasto()], reservas: [cuarto]);
      expect(r.disponibleCentimos, -12020);
      expect(r.saldoDiarioCentimos, 0);
      expect(r.estado, EstadoSaldo.sinPlata);
    });

    test('una reserva ya pagada no vuelve a bajar el número', () {
      const pagada = Reserva(nombre: 'Cuarto', montoCentimos: 20000, pagada: true);
      final r = _activo(movimientos: [_gasto()], reservas: [pagada]);
      expect(r.reservadoCentimos, 0);
      expect(r.saldoDiarioCentimos, 420);
    });

    test('sin reservas, apartar no cuesta nada', () {
      expect(_activo(movimientos: [_gasto()]).costoDiarioDeReservasCentimos, 0);
    });

    test('el costo diario es lo que el número baja de verdad', () {
      // Sin reservas: 7 980 entre 19 = 420. Con S/ 20 apartados: 5 980 entre 19 = 314.7…
      const recibo = Reserva(nombre: 'Recibo', montoCentimos: 2000);
      final r = _activo(movimientos: [_gasto()], reservas: [recibo]);
      expect(r.saldoDiarioCentimos, 314);
      expect(r.costoDiarioDeReservasCentimos, 106);
    });

    test('una reserva más grande que lo disponible no cobra más de lo que hay', () {
      // Baja los 420 que había, no 20 000 entre 19 = 1 052.
      const cuarto = Reserva(nombre: 'Cuarto', montoCentimos: 20000);
      final r = _activo(movimientos: [_gasto()], reservas: [cuarto]);
      expect(r.saldoDiarioCentimos, 0);
      expect(r.costoDiarioDeReservasCentimos, 420);
    });

    test('una reserva pagada ya no cuesta nada al día', () {
      const pagada = Reserva(nombre: 'Cuarto', montoCentimos: 20000, pagada: true);
      expect(_activo(movimientos: [_gasto()], reservas: [pagada]).costoDiarioDeReservasCentimos, 0);
    });

    test('apartar nunca sube el saldo diario', () {
      for (final monto in [1, 500, 7980, 20000, 1000000]) {
        final r = _activo(movimientos: [_gasto()], reservas: [Reserva(nombre: 'X', montoCentimos: monto)]);
        expect(r.costoDiarioDeReservasCentimos, greaterThanOrEqualTo(0), reason: 'al apartar $monto');
      }
    });
  });

  group('Fechas', () {
    test('el primer día quedan todos los días del ciclo', () {
      final r = _activo(ahora: _lima(2026, 10, 5, 8));
      expect(r.diasDelCiclo, 31);
      expect(r.diasRestantes, 31);
      // 34 980 entre 31 = 1 128.3…
      expect(r.saldoDiarioInicialCentimos, 1128);
      expect(r.saldoDiarioCentimos, 1128);
      expect(r.estado, EstadoSaldo.holgado);
    });

    test('el último día el número es todo lo disponible', () {
      for (final ahora in [_lima(2026, 11, 4), _lima(2026, 11, 4, 20), _lima(2026, 11, 4, 23, 59)]) {
        final r = _activo(movimientos: [_gasto()], ahora: ahora);
        expect(r.diasRestantes, 1);
        expect(r.disponibleCentimos, 7980);
        expect(r.saldoDiarioCentimos, 7980);
      }
    });

    test('el día cambia a medianoche de Lima y no de UTC', () {
      final antes = _activo(movimientos: [_gasto()], ahora: _lima(2026, 10, 16, 23, 59));
      expect(antes.diasRestantes, 20);
      expect(antes.saldoDiarioCentimos, 399); // 7 980 entre 20
      final despues = _activo(movimientos: [_gasto()], ahora: _lima(2026, 10, 17, 0, 1));
      expect(despues.diasRestantes, 19);
      expect(despues.saldoDiarioCentimos, 420); // 7 980 entre 19
    });

    test('un gasto de las 23:30 del último día todavía entra al ciclo', () {
      final r = _activo(
        movimientos: [_mov(1000, _lima(2026, 11, 4, 23, 30))],
        ahora: _lima(2026, 11, 4, 23, 45),
      );
      expect(r.gastadoCentimos, 1000);
    });

    test('el ciclo empieza a las 00:00 del depósito y termina a las 23:59 del último día', () {
      final r = _activo(movimientos: [
        _mov(1, _lima(2026, 10, 4, 23, 59)), // ciclo anterior
        _mov(20, _lima(2026, 10, 5)), // primer minuto
        _mov(300, _lima(2026, 11, 4, 23, 59)), // último minuto
        _mov(4000, _lima(2026, 11, 5)), // ciclo siguiente
      ]);
      expect(r.gastadoCentimos, 320);
    });

    test('la misma hora escrita en otra zona da el mismo resultado', () {
      // Las 23:59 del 4 de noviembre en Lima: en UTC y en Tokio ya es 5.
      final formas = [
        DateTime.parse('2026-11-04T23:59:00-05:00'),
        DateTime.parse('2026-11-05T04:59:00Z'),
        DateTime.parse('2026-11-05T13:59:00+09:00'),
        DateTime.parse('2026-11-05T04:59:00Z').toLocal(),
      ];
      for (final momento in formas) {
        final r = _activo(movimientos: [_mov(1000, momento)], ahora: momento);
        expect(r.gastadoCentimos, 1000);
        expect(r.diasRestantes, 1);
      }
    });

    test('un gasto con fecha de ayer entra por su fecha, no por cuándo se anotó', () {
      final r = _activo(movimientos: [_mov(27000, _lima(2026, 10, 16, 19))]);
      expect(r.gastadoCentimos, 27000);
      expect(r.saldoDiarioCentimos, 420);
    });

    test('un gasto del ciclo anterior no entra aunque se anote hoy', () {
      final r = _activo(movimientos: [_mov(27000, _lima(2026, 10, 4, 23, 30))]);
      expect(r.gastadoCentimos, 0);
      expect(r.disponibleCentimos, 34980);
    });

    test('ciclo del 31 de enero: termina el 27 de febrero, o el 28 si es bisiesto', () {
      for (final (anio, dias, ultimo) in [(2026, 28, 27), (2028, 29, 28)]) {
        final cobro = _lima(anio, 1, 31, 9);
        final r = _activo(
          ciclo: abrirCiclo(instanteDelCobro: cobro, diaEsperado: 31),
          deposito: _ingreso(29000, cobro),
          movimientos: [
            _mov(1000, _lima(anio, 2, ultimo, 23, 59)),
            _mov(5000, _lima(anio, 2, ultimo + 1)), // ya es del ciclo siguiente
          ],
          ahora: _lima(anio, 2, ultimo, 23, 59),
        );
        expect(r.diasDelCiclo, dias);
        expect(r.diasRestantes, 1);
        expect(r.gastadoCentimos, 1000);
        expect(r.saldoDiarioCentimos, 28000);
      }
    });
  });

  group('Qué movimientos cuentan', () {
    test('mover plata entre mis cuentas no cambia ni un céntimo', () {
      final sin = _activo(movimientos: [_gasto()]);
      final con = _activo(movimientos: [
        _gasto(),
        _mov(5000, _lima(2026, 10, 11), entreMisCuentas: true),
        _ingreso(5000, _lima(2026, 10, 11), entreMisCuentas: true),
      ]);
      expect(_numeros(con), _numeros(sin));
      expect(con.gastadoCentimos, 27000);
      expect(con.ingresoCentimos, 34980);
      expect(con.saldoDiarioCentimos, 420);
    });

    test('los que están por revisar sí cuentan como gasto', () {
      final r = _activo(movimientos: [
        _mov(1000, _lima(2026, 10, 9), porRevisar: true),
        _mov(2000, _lima(2026, 10, 11), porRevisar: true),
      ]);
      expect(r.gastadoCentimos, 3000);
      expect(r.disponibleCentimos, 31980);
    });

    test('sin ciclo configurado no hay número, que no es lo mismo que cero', () {
      expect(calcularCiclo(ciclo: null, movimientos: [_gasto()], ahora: _hoy), isA<SinCiclo>());
    });
  });

  group('Estados', () {
    // Para ver los porcentajes a simple vista: depósito de S/ 310 en 31 días (1 000 céntimos
    // al día) y hoy es 26 de octubre, cuando faltan 10 días.
    CicloActivo conGasto(int gastado) => _activo(
          deposito: _ingreso(31000, _lima(2026, 10, 5, 9)),
          movimientos: [_mov(gastado, _lima(2026, 10, 20))],
          ahora: _lima(2026, 10, 26, 12),
        );

    test('holgado cuando queda al menos el 90 % del inicial', () {
      final r = conGasto(5000); // 26 000 entre 10
      expect(r.diasRestantes, 10);
      expect(r.saldoDiarioInicialCentimos, 1000);
      expect(r.saldoDiarioCentimos, 2600);
      expect(r.estado, EstadoSaldo.holgado);
    });

    test('justo el 90 % sigue siendo holgado', () {
      expect(conGasto(22000).saldoDiarioCentimos, 900);
      expect(conGasto(22000).estado, EstadoSaldo.holgado);
      expect(conGasto(22010).saldoDiarioCentimos, 899);
      expect(conGasto(22010).estado, EstadoSaldo.ajustado);
    });

    test('ajustado entre el 60 % y el 90 %', () {
      expect(conGasto(23500).saldoDiarioCentimos, 750);
      expect(conGasto(23500).estado, EstadoSaldo.ajustado);
    });

    test('justo el 60 % sigue siendo ajustado', () {
      expect(conGasto(25000).saldoDiarioCentimos, 600);
      expect(conGasto(25000).estado, EstadoSaldo.ajustado);
      expect(conGasto(25010).saldoDiarioCentimos, 599);
      expect(conGasto(25010).estado, EstadoSaldo.corto);
    });

    test('corto por debajo del 60 %', () {
      expect(conGasto(28000).saldoDiarioCentimos, 300);
      expect(conGasto(28000).estado, EstadoSaldo.corto);
    });

    test('sin plata cuando lo disponible llega a cero o se pasa', () {
      expect(conGasto(31000).disponibleCentimos, 0);
      expect(conGasto(31000).saldoDiarioCentimos, 0);
      expect(conGasto(31000).estado, EstadoSaldo.sinPlata);
      expect(conGasto(35000).disponibleCentimos, -4000);
      expect(conGasto(35000).saldoDiarioCentimos, 0);
      expect(conGasto(35000).estado, EstadoSaldo.sinPlata);
    });

    test('si el ingreso no llega a un céntimo por día, no hay alarma mientras quede plata', () {
      final r = _activo(deposito: _ingreso(20, _lima(2026, 10, 5, 9)));
      expect(r.saldoDiarioInicialCentimos, 0); // 20 entre 31
      expect(r.estado, EstadoSaldo.holgado);
    });
  });

  group('El número y "¿puedo gastar esto?"', () {
    test('el ejemplo cuadra al céntimo', () {
      final r = _activo(movimientos: [_gasto()]);
      expect(r.ingresoCentimos, 34980);
      expect(r.gastadoCentimos, 27000);
      expect(r.disponibleCentimos, 7980); // S/ 79.80
      expect(r.diasRestantes, 19);
      expect(r.saldoDiarioCentimos, 420); // S/ 4.20
      expect(r.proximoDeposito, _proximo);
    });

    test('la división que no es exacta se redondea hacia abajo', () {
      // 34 980 − 26 982 = 7 998; entre 19 días = 420.9…
      final r = _activo(movimientos: [_gasto(26982)]);
      expect(r.disponibleCentimos, 7998);
      expect(r.saldoDiarioCentimos, 420);
      expect(r.saldoDiarioCentimos * r.diasRestantes, lessThanOrEqualTo(r.disponibleCentimos));
    });

    test('si gasto S/ 15, el número baja a S/ 3.41', () {
      final r = _activo(movimientos: [_gasto()]);
      expect(r.saldoDiarioCentimos, 420);
      expect(r.siGasto(1500), 341); // 6 480 entre 19
    });

    test('gastar todo o más de lo disponible deja el número en cero, nunca negativo', () {
      final r = _activo(movimientos: [_gasto()]);
      expect(r.siGasto(7980), 0);
      expect(r.siGasto(10000), 0);
    });
  });

  group('Depósito pendiente', () {
    DepositoPendiente pendiente(List<Movimiento> movimientos, DateTime ahora) =>
        calcularCiclo(ciclo: _ciclo, movimientos: [_deposito, ...movimientos], ahora: ahora)
            as DepositoPendiente;

    test('lo que se gasta mientras el depósito se atrasa también baja lo disponible', () {
      // Quedaban S/ 79.80. El depósito era el 5; el 6 sigue sin llegar y se gastan S/ 10.
      final r = pendiente([_gasto(), _mov(1000, _lima(2026, 11, 6, 8))], _lima(2026, 11, 6, 12));
      expect(r.disponibleCentimos, 6980);
      expect(r.esperado, _proximo);
    });

    test('desde las 00:00 del día esperado se muestra lo disponible sin dividir', () {
      for (final ahora in [_lima(2026, 11, 5), _lima(2026, 11, 5, 10)]) {
        final r = pendiente([_gasto()], ahora);
        expect(r.disponibleCentimos, 7980);
        expect(r.esperado, _proximo);
      }
    });

    test('nunca muestra un número negativo', () {
      final r = pendiente([_gasto(40000)], _lima(2026, 11, 6, 10));
      expect(r.disponibleCentimos, 0);
      expect(r.esperado, _proximo);
    });
  });
}
