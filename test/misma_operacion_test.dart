// Qué hace: PRUEBAS de que un pago que avisa por la app, por SMS y por correo quede UNA sola
//           vez, en cualquier orden; que dos pagos iguales queden como dos; y que, si hay duda,
//           la app pregunte en vez de decidir. Todos los nombres y montos son inventados.
// Lenguaje: Dart (flutter_test + Drift).
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yupanapay/core/tema/app_tema.dart';
import 'package:yupanapay/datos/base_de_datos/base_de_datos.dart';
import 'package:yupanapay/datos/registrador_avisos.dart';
import 'package:yupanapay/datos/repositorio_ciclo.dart';
import 'package:yupanapay/datos/repositorio_copias.dart';
import 'package:yupanapay/datos/repositorio_drift.dart';
import 'package:yupanapay/dominio/ciclo.dart';
import 'package:yupanapay/dominio/lectores_mensajes.dart';
import 'package:yupanapay/dominio/misma_operacion.dart';
import 'package:yupanapay/dominio/modelos.dart';
import 'package:yupanapay/dominio/reglas_avisos.dart';
import 'package:yupanapay/ui/componentes/tarjeta_copia.dart';
import 'package:yupanapay/ui/estado/proveedores.dart';

const _yo = 'Ana Lucía Torres Ruiz';
const _yapeMio = 'Yape! ANA TORRES te envió un pago por S/ 4.00';

String _sms(String hora) => 'Efectuaste un(a) Transf. a Contacto en/via  Banca Movil de S/ 4.00 el 15/11/2026 $hora. '
    'Si no reconoces la oper. llama al 5192000 Anexo 93120';

String _correo(String hora, {String operacion = '0796851', String beneficiario = 'LUIS PEREZ SOTO'}) =>
    'Su operación fue realizada con éxito\nCanal empleado: App\nTipo de Operación: Transferencia a Contacto\n'
    'Banco Destino: OTRO BANCO\nNombre del Beneficiario: $beneficiario\n'
    'Importe total cargado en cuenta origen: S/ 4.00\nFecha y hora de operación: 15/11/2026 $hora\n'
    'Número de Transferencia: 000000000018013\nNúmero de operación: $operacion\nMedio de Seguridad: Clave';

DateTime _a(int hora, int minuto, [int segundo = 0]) => DateTime(2026, 11, 15, hora, minuto, segundo);

void main() {
  group('Comparar dos avisos', () {
    CaraDeOperacion cara(
      DateTime fecha, {
      CanalAviso canal = CanalAviso.sms,
      String? numero,
      bool diceLaHora = true,
      TipoMovimiento tipo = TipoMovimiento.gasto,
    }) =>
        CaraDeOperacion(
          fuente: FuenteAviso.bancoNacion,
          formato: FormatoAviso.bnTransferenciaEnviada,
          canal: canal,
          tipo: tipo,
          fecha: fecha,
          diceLaHora: diceLaHora,
          numeroOperacion: numero,
        );

    test('el número de operación manda sobre la hora', () {
      final correo = cara(_a(9, 0), canal: CanalAviso.correo, numero: '111');
      expect(compararOperaciones(cara(_a(20, 0), numero: '111'), [correo]), Parecido.misma);
      expect(compararOperaciones(cara(_a(9, 0), numero: '222'), [correo]), Parecido.distinta);
    });

    test('sin número: mismo minuto y otro canal es el mismo; mismo canal son dos', () {
      final sms = cara(_a(9, 0));
      expect(compararOperaciones(cara(_a(9, 5), canal: CanalAviso.correo), [sms]), Parecido.misma);
      expect(compararOperaciones(cara(_a(9, 6), canal: CanalAviso.correo), [sms]), Parecido.distinta);
      expect(compararOperaciones(cara(_a(9, 0)), [sms]), Parecido.distinta);
      expect(compararOperaciones(sms, []), Parecido.distinta);
    });

    test('un ingreso y un gasto del mismo banco nunca son el mismo', () {
      final ingreso = cara(_a(9, 0), canal: CanalAviso.correo, tipo: TipoMovimiento.ingreso);
      expect(compararOperaciones(cara(_a(9, 0)), [ingreso]), Parecido.distinta);
    });

    test('si uno no dice su hora y llegó tarde, hay duda; antes del pago no pudo llegar', () {
      final correo = cara(_a(9, 0), canal: CanalAviso.correo);
      expect(compararOperaciones(cara(_a(11, 0), diceLaHora: false), [correo]), Parecido.dudosa);
      expect(compararOperaciones(cara(_a(21, 1), diceLaHora: false), [correo]), Parecido.distinta);
      expect(compararOperaciones(cara(_a(7, 0), diceLaHora: false), [correo]), Parecido.distinta);
    });
  });

  group('Registrar sin repetir', () {
    late BaseDeDatos bd;
    late RegistradorAvisos registrador;
    late RepositorioDrift repo;

    setUp(() {
      bd = BaseDeDatos(NativeDatabase.memory());
      registrador = RegistradorAvisos(bd);
      repo = RepositorioDrift(bd);
    });
    tearDown(() => bd.close());

    Future<ResultadoAviso> llega(String texto, DateTime cuando, {bool correo = false}) =>
        registrador.procesar(texto: texto, recibidoEn: cuando, miNombre: _yo, esCorreo: correo);

    Movimiento manual(String id, {MetodoPago metodo = MetodoPago.bancoNacion, int hora = 12}) => Movimiento(
          id: id,
          tipo: TipoMovimiento.gasto,
          montoCentimos: 400,
          categoriaId: 'comida',
          fecha: _a(hora, 0),
          metodo: metodo,
        );

    final caminos = <String, Future<ResultadoAviso> Function()>{
      'sms': () => llega(_sms('12:54:04'), _a(12, 54, 10)),
      'correo': () => llega(_correo('12:54:04', beneficiario: 'ANA LUCIA TORRES RUI'), _a(18, 0), correo: true),
      'yape': () => llega(_yapeMio, _a(12, 54, 30)),
    };
    for (final orden in const [
      ['sms', 'correo', 'yape'],
      ['sms', 'yape', 'correo'],
      ['correo', 'sms', 'yape'],
      ['correo', 'yape', 'sms'],
      ['yape', 'sms', 'correo'],
      ['yape', 'correo', 'sms'],
    ]) {
      test('SMS, correo tardío y Yape del mismo envío dan uno: ${orden.join(' > ')}', () async {
        for (final canal in orden) {
          await caminos[canal]!();
        }
        final m = (await repo.obtenerMovimientos()).single;
        expect(m.entreMisCuentas, isTrue);
        expect(m.posibleCopiaDe, isNull);
      });
    }

    test('dos pagos iguales seguidos quedan como dos, cada SMS con su correo', () async {
      await llega(_sms('12:54:04'), _a(12, 54, 10));
      await llega(_sms('12:55:40'), _a(12, 55, 45));
      expect(await llega(_correo('12:54:04', operacion: '0000001'), _a(13, 0), correo: true), ResultadoAviso.unidoConOtro);
      expect(await llega(_correo('12:55:40', operacion: '0000002'), _a(13, 1), correo: true), ResultadoAviso.unidoConOtro);
      expect(await repo.obtenerMovimientos(), hasLength(2));
      final avisos = await bd.select(bd.avisos).get();
      expect(avisos.map((a) => a.canal), containsAll([CanalAviso.sms, CanalAviso.correo]));
      expect(avisos.map((a) => a.numeroOperacion).whereType<String>(), hasLength(2));
    });

    test('unir no cambia la categoría que ya puso la persona', () async {
      await llega(_sms('12:54:04'), _a(12, 54, 10));
      final m = (await repo.obtenerMovimientos()).single;
      await repo.editarMovimiento(m.copyWith(categoriaId: 'comida', porRevisar: false));
      await llega(_correo('12:54:04'), _a(18, 0), correo: true);
      final junto = (await repo.obtenerMovimientos()).single;
      expect(junto.categoriaId, 'comida');
      expect(junto.porRevisar, isFalse);
    });

    test('un Yape mío que llega tarde queda en duda; al unirlos es dinero entre mis cuentas', () async {
      await llega(_sms('12:54:04'), _a(12, 54, 10));
      await llega(_yapeMio, _a(13, 40));
      final lista = await repo.obtenerMovimientos();
      expect(lista, hasLength(2));
      final copia = lista.firstWhere((m) => m.posibleCopiaDe != null);
      await RepositorioCopias(bd).unir(copia.id);
      final m = (await repo.obtenerMovimientos()).single;
      expect(m.entreMisCuentas, isTrue);
      expect(m.nota, notaBancoAYape);
      expect((await bd.select(bd.avisos).get()).every((a) => a.movimientoId == m.id), isTrue);
    });

    /// Lo que la persona escribe en la notificación: queda en la nota y sigue "por revisar".
    Future<void> escribe(String id, String nota, {int? centimos}) =>
        (bd.update(bd.movimientos)..where((m) => m.id.equals(id))).write(MovimientosCompanion(
          nota: Value(nota),
          montoCentimos: centimos == null ? const Value.absent() : Value(centimos),
        ));

    test('el correo y el Yape tardío no borran lo que escribió la persona', () async {
      await llega(_sms('12:54:04'), _a(12, 54, 10));
      final id = (await repo.obtenerMovimientos()).single.id;
      await escribe(id, 'Transferencia enviada · Escribiste: pan');
      await llega(_correo('12:54:04'), _a(18, 0), correo: true);
      expect((await repo.obtenerMovimientos()).single.nota, 'Transferencia a LUIS PEREZ SOTO · Escribiste: pan');

      await llega(_sms('19:00:00'), _a(19, 0, 5));
      final otro = (await repo.obtenerMovimientos()).firstWhere((m) => m.id != id).id;
      await escribe(otro, 'Transferencia enviada · Escribiste: pasaje');
      await llega(_yapeMio, _a(19, 0, 40));
      final unido = (await repo.obtenerMovimientos()).firstWhere((m) => m.id == otro);
      expect(unido.nota, '$notaBancoAYape · Escribiste: pasaje');
    });

    test('al responder "es el mismo" tampoco se pierde lo escrito, esté en el original o en la copia', () async {
      for (final enLaCopia in [false, true]) {
        final hora = enLaCopia ? 9 : 15;
        await llega(_sms('${'$hora'.padLeft(2, '0')}:00:00'), _a(hora, 0, 5));
        await llega(_yapeMio, _a(hora, 40));
        final copia = (await repo.obtenerMovimientos()).firstWhere((m) => m.posibleCopiaDe != null);
        final escrito = enLaCopia ? copia.id : copia.posibleCopiaDe!;
        await escribe(escrito, 'Lo que puso la app · Escribiste: menú');
        await RepositorioCopias(bd).unir(copia.id);
        final queda = (await repo.obtenerMovimientos()).singleWhere((m) => m.fecha.hour == hora);
        expect(queda.id, escrito, reason: 'se queda aquel en el que escribió, con su categoría y su monto');
        expect(queda.nota, '$notaBancoAYape · Escribiste: menú');
      }
    });

    test('lo escrito en el que sale pasa al que ya estaba revisado', () async {
      await repo.guardarMovimiento(manual('a-mano').copyWith(nota: 'Almuerzo'));
      await llega(_sms('12:54:04'), _a(12, 54, 10));
      final copia = (await repo.obtenerMovimientos()).firstWhere((m) => m.posibleCopiaDe != null);
      await escribe(copia.id, 'Transferencia enviada · Escribiste: con Rosa');
      await RepositorioCopias(bd).unir(copia.id);
      expect((await repo.obtenerMovimientos()).single.nota, 'Almuerzo · Escribiste: con Rosa');
    });

    for (final orden in const [
      ['yape', 'sms', 'correo'],
      ['sms', 'yape', 'correo'],
      ['yape', 'correo', 'sms'],
      ['correo', 'yape', 'sms'],
    ]) {
      test('plata mía de otro banco y un pago igual a otra persona: el gasto no desaparece (${orden.join(' > ')})',
          () async {
        final avisos = {
          'yape': () => llega(_yapeMio, _a(12, 53)),
          'sms': () => llega(_sms('12:54:04'), _a(12, 54, 10)),
          'correo': () => llega(_correo('12:54:04'), _a(12, 56), correo: true),
        };
        for (final aviso in orden) {
          await avisos[aviso]!();
        }
        final lista = await repo.obtenerMovimientos();
        expect(lista, hasLength(2));
        final gasto = lista.singleWhere((m) => !m.entreMisCuentas);
        expect((gasto.tipo, gasto.montoCentimos, gasto.comercio), (TipoMovimiento.gasto, 400, 'LUIS PEREZ SOTO'));
      });
    }

    test('el correo que llega después de revisar completa a quién, sin tocar lo de la persona', () async {
      await llega(_sms('12:54:04'), _a(12, 54, 10));
      await llega(_sms('15:00:00'), _a(15, 0, 5));
      for (final m in await repo.obtenerMovimientos()) {
        await repo.editarMovimiento(m.copyWith(categoriaId: 'comida', nota: 'Lo mío', porRevisar: false));
      }
      await llega(_correo('12:54:04', operacion: '0000001'), _a(18, 0), correo: true);
      await llega(_correo('15:00:00', operacion: '0000002', beneficiario: 'ANA LUCIA TORRES RUI'), _a(18, 1), correo: true);
      final lista = await repo.obtenerMovimientos();
      expect(lista, hasLength(2));
      expect(lista.every((m) => m.categoriaId == 'comida' && m.nota == 'Lo mío' && !m.porRevisar), isTrue);
      final aOtro = lista.singleWhere((m) => m.fecha.hour == 12);
      expect((aOtro.comercio, aOtro.entreMisCuentas), ('LUIS PEREZ SOTO', false));
      final aMi = lista.singleWhere((m) => m.fecha.hour == 15);
      expect((aMi.comercio, aMi.entreMisCuentas), ('ANA LUCIA TORRES RUI', true));
    });

    for (final orden in const [
      ['sms', 'correo', 'yape'],
      ['correo', 'sms', 'yape'],
      ['yape', 'sms', 'correo'],
    ]) {
      test('si la persona corrige el monto, las demás copias lo encuentran igual: ${orden.join(' > ')}', () async {
        await caminos[orden.first]!();
        final id = (await repo.obtenerMovimientos()).single.id;
        await escribe(id, 'Escribiste: 18.50 almuerzo', centimos: 1850);
        for (final canal in orden.skip(1)) {
          expect(await caminos[canal]!(), ResultadoAviso.unidoConOtro);
        }
        expect((await repo.obtenerMovimientos()).single.montoCentimos, 1850);
        // El mismo aviso otra vez sigue contando como repetido.
        if (orden.first != 'yape') expect(await caminos[orden.first]!(), ResultadoAviso.repetido);
      });
    }

    test('un pago distinto, igual al monto que corrigió la persona, no se pierde: se pregunta', () async {
      await llega(_sms('12:54:04'), _a(12, 54, 10));
      final id = (await repo.obtenerMovimientos()).single.id;
      await escribe(id, 'Transferencia enviada · Escribiste: 18.50 almuerzo', centimos: 1850);
      final otroPago = _correo('12:56:00').replaceAll('S/ 4.00', 'S/ 18.50');
      expect(await llega(otroPago, _a(12, 57), correo: true), ResultadoAviso.registrado);
      final lista = await repo.obtenerMovimientos();
      expect(lista, hasLength(2));
      expect(lista.singleWhere((m) => m.id != id).posibleCopiaDe, id);
    });

    test('un correo anotado por una versión anterior (seña sin monto) no se repite', () async {
      await llega(_correo('12:54:04'), _a(13, 0), correo: true);
      await bd.update(bd.avisos).write(const AvisosCompanion(sena: Value('correoBnTransferenciaEnviada|0796851')));
      expect(await llega(_correo('12:54:04'), _a(18, 0), correo: true), ResultadoAviso.repetido);
    });

    test('un gasto anotado a mano con el mismo banco y su SMS: pregunta y conserva el revisado', () async {
      await repo.guardarMovimiento(manual('a-mano'));
      await llega(_sms('12:54:04'), _a(12, 54, 10));
      final copia = (await repo.obtenerMovimientos()).firstWhere((m) => m.posibleCopiaDe != null);
      expect(copia.posibleCopiaDe, 'a-mano');
      await RepositorioCopias(bd).unir(copia.id);
      final m = (await repo.obtenerMovimientos()).single;
      expect((m.id, m.categoriaId), ('a-mano', 'comida'));
      // Su correo, que llega después, se junta solo.
      expect(await llega(_correo('12:54:04'), _a(18, 0), correo: true), ResultadoAviso.unidoConOtro);
    });

    test('un gasto en efectivo del mismo monto no genera la pregunta; el pago de una reserva, sí', () async {
      await repo.guardarMovimiento(manual('efectivo', metodo: MetodoPago.efectivo));
      await llega(_sms('12:54:04'), _a(12, 54, 10));
      expect((await repo.obtenerMovimientos()).every((m) => m.posibleCopiaDe == null), isTrue);

      final ciclos = RepositorioCiclo(bd);
      await ciclos.abrir(Ciclo(inicio: DateTime.utc(2026, 11, 5), proximoDeposito: DateTime.utc(2026, 12, 5)));
      final ciclo = (await ciclos.abierto())!;
      await ciclos.guardarReserva(ciclo.id, const Reserva(nombre: 'Pasaje', montoCentimos: 400));
      await ciclos.marcarPagada((await ciclos.reservasDe(ciclo.id)).single.id, movimientoId: 'efectivo');
      await llega(_sms('15:00:00'), _a(15, 0, 5));
      final copia = (await repo.obtenerMovimientos()).singleWhere((m) => m.posibleCopiaDe == 'efectivo');
      // Al unirlos, la reserva sigue pagada y el método pasa a ser el que dijo el banco.
      await RepositorioCopias(bd).unir(copia.id);
      final m = (await repo.obtenerMovimientos()).singleWhere((m) => m.id == 'efectivo');
      expect(m.metodo, MetodoPago.bancoNacion);
      expect((await ciclos.reservasDe(ciclo.id)).single.movimientoId, 'efectivo');
    });

    test('"son dos" conserva los dos y no vuelve a preguntar', () async {
      await repo.guardarMovimiento(manual('a-mano'));
      await llega(_sms('12:54:04'), _a(12, 54, 10));
      final copia = (await repo.obtenerMovimientos()).firstWhere((m) => m.posibleCopiaDe != null);
      await RepositorioCopias(bd).sonDos(copia.id);
      final lista = await repo.obtenerMovimientos();
      expect(lista, hasLength(2));
      expect(lista.every((m) => m.posibleCopiaDe == null), isTrue);
    });

    test('si el que queda es la copia, la reserva y las demás dudas la siguen', () async {
      await repo.guardarMovimiento(manual('x').copyWith(porRevisar: true));
      await repo.guardarMovimiento(manual('y'));
      await repo.guardarMovimiento(manual('z'));
      for (final id in ['y', 'z']) {
        await (bd.update(bd.movimientos)..where((m) => m.id.equals(id)))
            .write(const MovimientosCompanion(posibleCopiaDe: Value('x')));
      }
      await RepositorioCopias(bd).unir('y');
      final lista = {for (final m in await repo.obtenerMovimientos()) m.id: m};
      expect(lista.keys, unorderedEquals(['y', 'z']));
      expect(lista['y']!.posibleCopiaDe, isNull);
      expect(lista['z']!.posibleCopiaDe, 'y');
    });
  });

  testWidgets('la tarjeta muestra los dos, y al responder desaparece', (tester) async {
    tester.view.physicalSize = const Size(960, 1700);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final bd = BaseDeDatos(NativeDatabase.memory());
    addTearDown(bd.close);
    await tester.runAsync(() async {
      await RepositorioDrift(bd).guardarMovimiento(Movimiento(
        id: 'a-mano',
        tipo: TipoMovimiento.gasto,
        montoCentimos: 400,
        categoriaId: 'comida',
        fecha: _a(12, 0),
        metodo: MetodoPago.bancoNacion,
        nota: 'Almuerzo',
      ));
      await RegistradorAvisos(bd).procesar(texto: _sms('12:54:04'), recibidoEn: _a(12, 54));
    });
    await tester.pumpWidget(ProviderScope(
      overrides: [baseDeDatosProvider.overrideWithValue(bd)],
      child: MaterialApp(
        theme: construirTema(Brightness.light, usarNunito: false),
        builder: (context, hijo) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.6)),
          child: hijo!,
        ),
        home: Scaffold(
          body: SingleChildScrollView(
            child: Consumer(
              builder: (context, ref, _) =>
                  TarjetaCopia(movimientos: ref.watch(movimientosProvider).valueOrNull ?? const []),
            ),
          ),
        ),
      ),
    ));
    Future<void> esperar() async {
      for (var i = 0; i < 6; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
        await tester.pump(const Duration(milliseconds: 200));
      }
    }

    await esperar();
    expect(find.text('¿Es el mismo pago?'), findsOneWidget);
    expect(find.textContaining('Almuerzo'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Sí, es el mismo'));
    await tester.tap(find.text('Sí, es el mismo'));
    await esperar();
    expect(find.text('¿Es el mismo pago?'), findsNothing);
    expect(await tester.runAsync(RepositorioDrift(bd).obtenerMovimientos), hasLength(1));
  });
}
