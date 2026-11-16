// Qué hace: PRUEBAS de la Fase 4 (gastos fijos, presupuestos y metas de ahorro). Comprueban
//           los cálculos (vencimientos, avance del presupuesto, cuánto apartar por mes), que
//           todo se guarda en la base de datos, que eliminar una categoría no deja datos
//           sueltos, y que las tres pantallas crean, muestran y marcan como pagado. También
//           que "Disponible por día" descuenta los gastos fijos sin pagar.
// Lenguaje: Dart (flutter_test).
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yupanapay/core/tema/app_tema.dart';
import 'package:yupanapay/datos/base_de_datos/base_de_datos.dart';
import 'package:yupanapay/datos/repositorio_drift.dart';
import 'package:yupanapay/datos/repositorio_planes.dart';
import 'package:yupanapay/dominio/calculos.dart';
import 'package:yupanapay/dominio/modelos.dart';
import 'package:yupanapay/dominio/planes.dart';
import 'package:yupanapay/ui/estado/proveedores.dart';
import 'package:yupanapay/core/utilidades/formato.dart';
import 'package:yupanapay/ui/pantallas/gastos_fijos_pantalla.dart';
import 'package:yupanapay/ui/pantallas/inicio_pantalla.dart';
import 'package:yupanapay/ui/pantallas/metas_pantalla.dart';
import 'package:yupanapay/ui/pantallas/presupuestos_pantalla.dart';

const _luz = GastoFijo(id: 'luz', nombre: 'Luz', montoCentimos: 8000, categoriaId: 'servicios', diaDelMes: 15);

Movimiento _gasto(String id, String categoriaId, int centimos, DateTime fecha, {bool entreMisCuentas = false}) =>
    Movimiento(
      id: id,
      tipo: TipoMovimiento.gasto,
      montoCentimos: centimos,
      categoriaId: categoriaId,
      fecha: fecha,
      metodo: MetodoPago.efectivo,
      entreMisCuentas: entreMisCuentas,
    );

void main() {
  group('Gastos fijos: cálculos', () {
    test('vence el día indicado; si el mes es más corto, su último día', () {
      const fin = GastoFijo(id: 'a', nombre: 'Alquiler', montoCentimos: 1, categoriaId: 'otros', diaDelMes: 31);
      expect(fechaDeVencimiento(_luz, DateTime(2026, 11, 3)), DateTime(2026, 11, 15));
      expect(fechaDeVencimiento(fin, DateTime(2026, 11, 3)), DateTime(2026, 11, 30));
      expect(fechaDeVencimiento(fin, DateTime(2027, 2, 10)), DateTime(2027, 2, 28));
      expect(fechaDeVencimiento(fin, DateTime(2026, 12, 1)), DateTime(2026, 12, 31));
    });

    test('estado: por vencer, mañana, hoy, vencido y pagado', () {
      EstadoGastoFijo estado(int dia, [List<Movimiento> m = const []]) =>
          estadoDeGastoFijo(_luz, m, DateTime(2026, 11, dia, 18, 30));
      expect(estado(10).situacion, SituacionGastoFijo.porVencer);
      expect(estado(10).texto, 'Vence en 5 días');
      expect(estado(14).texto, 'Vence mañana');
      expect(estado(15).situacion, SituacionGastoFijo.venceHoy);
      expect(estado(16).texto, 'Venció ayer');
      expect(estado(20).texto, 'Venció hace 5 días');
      final pago = movimientoDePago(_luz, DateTime(2026, 11, 12));
      expect(estado(20, [pago]).situacion, SituacionGastoFijo.pagado);
      expect(estado(20, [pago]).pendiente, isFalse);
    });

    test('el pago es un gasto marcado como fijo, y vale solo para su mes', () {
      final pago = movimientoDePago(_luz, DateTime(2026, 11, 12, 9));
      expect(pago.id, 'fijo_luz_202611');
      expect(pago.esGasto, isTrue);
      expect(pago.esGastoFijo, isTrue);
      expect(pago.montoCentimos, 8000);
      expect(pago.categoriaId, 'servicios');
      expect(pago.porRevisar, isFalse);
      expect(estaPagado(_luz, [pago], DateTime(2026, 11, 30)), isTrue);
      // En diciembre vuelve a estar pendiente.
      expect(estaPagado(_luz, [pago], DateTime(2026, 12, 1)), isFalse);
    });

    test('totales: lo que cuestan al mes y lo que falta pagar', () {
      const agua = GastoFijo(id: 'agua', nombre: 'Agua', montoCentimos: 3050, categoriaId: 'servicios', diaDelMes: 5);
      final hoy = DateTime(2026, 11, 10);
      expect(totalGastosFijos([_luz, agua]), 11050);
      expect(gastosFijosPorPagar([_luz, agua], const [], hoy), 11050);
      expect(gastosFijosPorPagar([_luz, agua], [movimientoDePago(agua, hoy)], hoy), 8000);
      expect(totalGastosFijos(const []), 0);
    });

    test('no acepta nombre vacío, monto cero ni un día que no existe', () {
      expect(validarGastoFijo(nombre: ' ', montoCentimos: 100, dia: 5), contains('nombre'));
      expect(validarGastoFijo(nombre: 'Luz', montoCentimos: 0, dia: 5), contains('mayor que cero'));
      expect(validarGastoFijo(nombre: 'Luz', montoCentimos: null, dia: 5), isNotNull);
      expect(validarGastoFijo(nombre: 'Luz', montoCentimos: 100, dia: 0), contains('del 1 al 31'));
      expect(validarGastoFijo(nombre: 'Luz', montoCentimos: 100, dia: 32), isNotNull);
      expect(validarGastoFijo(nombre: 'Luz', montoCentimos: 100, dia: 31), isNull);
    });
  });

  group('Presupuestos: cálculos', () {
    const comida = Presupuesto(categoriaId: 'comida', limiteCentimos: 30000);
    final hoy = DateTime(2026, 11, 16);

    test('suma solo los gastos de esa categoría y de este mes', () {
      final avance = avanceDePresupuesto(
        comida,
        [
          _gasto('a', 'comida', 10000, DateTime(2026, 11, 2)),
          _gasto('b', 'comida', 2050, DateTime(2026, 11, 16)),
          _gasto('c', 'ropa', 9999, DateTime(2026, 11, 5)), // otra categoría
          _gasto('d', 'comida', 5000, DateTime(2026, 10, 31)), // otro mes
          _gasto('e', 'comida', 7000, DateTime(2026, 11, 6), entreMisCuentas: true), // no es gasto
        ],
        hoy,
      );
      expect(avance.gastadoCentimos, 12050);
      expect(avance.porcentaje, 40);
      expect(avance.nivel, NivelPresupuesto.bien);
      expect(avance.restanteCentimos, 17950);
    });

    test('avisa "cerca" desde el 80% y "pasado" desde el 100%', () {
      AvancePresupuesto con(int gastado) => AvancePresupuesto(gastadoCentimos: gastado, limiteCentimos: 30000);
      expect(con(0).nivel, NivelPresupuesto.bien);
      expect(con(23999).nivel, NivelPresupuesto.bien);
      expect(con(24000).nivel, NivelPresupuesto.cerca);
      expect(con(29999).nivel, NivelPresupuesto.cerca);
      expect(con(30000).nivel, NivelPresupuesto.pasado);
      expect(con(45000).nivel, NivelPresupuesto.pasado);
      expect(con(45000).porcentaje, 150);
      expect(con(45000).proporcion, 1); // la barra no se sale
      expect(con(45000).restanteCentimos, -15000);
    });
  });

  group('Metas: cálculos', () {
    MetaDeAhorro meta({int ahorrado = 0, DateTime? limite}) => MetaDeAhorro(
          id: 'm',
          nombre: 'Viaje',
          objetivoCentimos: 100000,
          ahorradoCentimos: ahorrado,
          fechaLimite: limite,
          creadaEn: DateTime(2026, 11, 1),
        );
    final hoy = DateTime(2026, 11, 16);

    test('cuánto falta y cuánto apartar por mes (contando el mes actual)', () {
      final m = meta(ahorrado: 20000, limite: DateTime(2027, 2, 28));
      expect(m.faltaCentimos, 80000);
      expect(mesesQueFaltan(m, hoy), 4); // nov, dic, ene, feb
      expect(apartarPorMes(m, hoy), 20000);
      expect(m.proporcion, closeTo(0.2, 0.0001));
    });

    test('redondea hacia arriba para no quedar corto por céntimos', () {
      final m = meta(limite: DateTime(2027, 1, 15)); // 3 meses
      expect(apartarPorMes(m, hoy), 33334);
      expect(apartarPorMes(m, hoy)! * 3, greaterThanOrEqualTo(100000));
    });

    test('sin fecha no hay cuota; con la fecha en este mes, es todo lo que falta', () {
      expect(apartarPorMes(meta(), hoy), isNull);
      expect(apartarPorMes(meta(limite: DateTime(2026, 11, 30)), hoy), 100000);
    });

    test('cumplida, pasada de largo y atrasada', () {
      final cumplida = meta(ahorrado: 120000, limite: DateTime(2027, 1, 1));
      expect(cumplida.cumplida, isTrue);
      expect(cumplida.faltaCentimos, 0);
      expect(cumplida.proporcion, 1);
      expect(apartarPorMes(cumplida, hoy), isNull);
      expect(metaAtrasada(meta(limite: DateTime(2026, 11, 15)), hoy), isTrue);
      expect(metaAtrasada(meta(limite: DateTime(2026, 11, 16)), hoy), isFalse);
      expect(metaAtrasada(meta(ahorrado: 100000, limite: DateTime(2026, 1, 1)), hoy), isFalse);
      expect(metaAtrasada(meta(), hoy), isFalse);
    });

    test('no acepta nombre vacío, objetivo cero ni ahorro negativo', () {
      expect(validarMeta(nombre: '', objetivoCentimos: 100, ahorradoCentimos: 0), contains('para qué'));
      expect(validarMeta(nombre: 'Viaje', objetivoCentimos: 0, ahorradoCentimos: 0), contains('mayor que cero'));
      expect(validarMeta(nombre: 'Viaje', objetivoCentimos: 100, ahorradoCentimos: -1), contains('negativo'));
      expect(validarMeta(nombre: 'Viaje', objetivoCentimos: 100, ahorradoCentimos: null), isNotNull);
      expect(validarMeta(nombre: 'Viaje', objetivoCentimos: 100, ahorradoCentimos: 0), isNull);
    });
  });

  group('Planes en la base de datos', () {
    late BaseDeDatos bd;
    late RepositorioPlanes planes;

    setUp(() {
      bd = BaseDeDatos(NativeDatabase.memory());
      planes = RepositorioPlanes(bd);
    });
    tearDown(() => bd.close());

    test('gastos fijos: se guardan, se editan, salen por día y se eliminan', () async {
      await planes.guardarGastoFijo(_luz);
      await planes.guardarGastoFijo(const GastoFijo(
        id: 'alq',
        nombre: 'Alquiler',
        montoCentimos: 60000,
        categoriaId: 'vivienda',
        diaDelMes: 1,
        metodo: MetodoPago.bancoNacion,
      ));
      var lista = await planes.obtenerGastosFijos();
      expect(lista.map((g) => g.nombre), ['Alquiler', 'Luz']);
      expect(lista.first.metodo, MetodoPago.bancoNacion);

      await planes.guardarGastoFijo(
        const GastoFijo(id: 'luz', nombre: 'Luz del Sur', montoCentimos: 9500, categoriaId: 'servicios', diaDelMes: 20),
      );
      lista = await planes.obtenerGastosFijos();
      expect(lista.length, 2);
      expect(lista.last.nombre, 'Luz del Sur');
      expect(lista.last.montoCentimos, 9500);

      await planes.eliminarGastoFijo('alq');
      expect((await planes.obtenerGastosFijos()).single.id, 'luz');
    });

    test('presupuestos: uno por categoría; guardar de nuevo cambia el límite', () async {
      await planes.guardarPresupuesto(const Presupuesto(categoriaId: 'comida', limiteCentimos: 30000));
      await planes.guardarPresupuesto(const Presupuesto(categoriaId: 'comida', limiteCentimos: 45000));
      await planes.guardarPresupuesto(const Presupuesto(categoriaId: 'ropa', limiteCentimos: 10000));
      final lista = await planes.obtenerPresupuestos();
      expect(lista.length, 2);
      expect(lista.firstWhere((p) => p.categoriaId == 'comida').limiteCentimos, 45000);
      await planes.eliminarPresupuesto('comida');
      expect((await planes.obtenerPresupuestos()).single.categoriaId, 'ropa');
    });

    test('metas: se guardan con y sin fecha, se suman ahorros y se eliminan', () async {
      final viaje = MetaDeAhorro(
        id: 'm1',
        nombre: 'Viaje',
        objetivoCentimos: 100000,
        fechaLimite: DateTime(2027, 6, 30),
        creadaEn: DateTime(2026, 11, 1),
      );
      await planes.guardarMeta(viaje);
      await planes.guardarMeta(
        MetaDeAhorro(id: 'm2', nombre: 'Emergencias', objetivoCentimos: 50000, creadaEn: DateTime(2026, 11, 2)),
      );
      await planes.guardarMeta(viaje.conAhorrado(25050));
      final lista = await planes.obtenerMetas();
      expect(lista.map((m) => m.nombre), ['Viaje', 'Emergencias']);
      expect(lista.first.ahorradoCentimos, 25050);
      expect(lista.first.fechaLimite, DateTime(2027, 6, 30));
      expect(lista.last.fechaLimite, isNull);
      await planes.eliminarMeta('m1');
      expect((await planes.obtenerMetas()).single.id, 'm2');
    });

    test('al eliminar una categoría, su presupuesto se quita y sus gastos fijos pasan a Otros', () async {
      await planes.guardarGastoFijo(
        const GastoFijo(id: 'cine', nombre: 'Cine', montoCentimos: 3000, categoriaId: 'ocio', diaDelMes: 8),
      );
      await planes.guardarPresupuesto(const Presupuesto(categoriaId: 'ocio', limiteCentimos: 10000));
      await planes.guardarPresupuesto(const Presupuesto(categoriaId: 'comida', limiteCentimos: 30000));

      await RepositorioDrift(bd).eliminarCategoria('ocio', moverA: 'otros');

      expect((await planes.obtenerGastosFijos()).single.categoriaId, 'otros');
      expect((await planes.obtenerPresupuestos()).single.categoriaId, 'comida');
    });

    test('el pago de un gasto fijo entra en los totales del mes', () async {
      final repo = RepositorioDrift(bd);
      final hoy = DateTime(2026, 11, 16);
      await repo.guardarMovimiento(movimientoDePago(_luz, hoy));
      // Marcarlo dos veces no lo duplica: el identificador es el mismo.
      await repo.guardarMovimiento(movimientoDePago(_luz, hoy));
      final movimientos = await repo.obtenerMovimientos();
      expect(movimientos.length, 1);
      expect(movimientos.single.esGastoFijo, isTrue);
      expect(totalGastos(delMes(movimientos, hoy)), 8000);
    });
  });

  group('Pantallas de la Fase 4', () {
    Future<void> esperar(WidgetTester tester) async {
      for (var i = 0; i < 8; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
        await tester.pump(const Duration(milliseconds: 300));
      }
    }

    Future<BaseDeDatos> montar(
      WidgetTester tester,
      Widget pantalla, {
      Future<void> Function(BaseDeDatos bd)? antes,
      Size tamano = const Size(1080, 2400),
      double letra = 1,
    }) async {
      tester.view.physicalSize = tamano;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final bd = BaseDeDatos(NativeDatabase.memory());
      addTearDown(bd.close);
      if (antes != null) await tester.runAsync(() => antes(bd));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [baseDeDatosProvider.overrideWithValue(bd)],
          child: MaterialApp(
            theme: construirTema(Brightness.light, usarNunito: false),
            locale: const Locale('es'),
            supportedLocales: const [Locale('es')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(letra)),
              child: child!,
            ),
            home: pantalla,
          ),
        ),
      );
      await esperar(tester);
      return bd;
    }

    Future<void> tocar(WidgetTester tester, String texto) async {
      await tester.scrollUntilVisible(find.text(texto), 200, scrollable: find.byType(Scrollable).last);
      await tester.tap(find.text(texto));
      await esperar(tester);
    }

    testWidgets('las tres pantallas vacías explican qué son, sin errores', (tester) async {
      await montar(tester, const GastosFijosPantalla());
      expect(find.text('Todavía no tienes gastos fijos'), findsOneWidget);
      await montar(tester, const PresupuestosPantalla());
      expect(find.text('Todavía no tienes presupuestos'), findsOneWidget);
      await montar(tester, const MetasPantalla());
      expect(find.text('Todavía no tienes metas'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('gasto fijo: se crea, se marca pagado (anota el gasto) y se deshace', (tester) async {
      final bd = await montar(tester, const GastosFijosPantalla());
      await tocar(tester, 'Agregar mi primer gasto fijo');

      // Sin datos no deja guardar.
      await tocar(tester, 'Guardar gasto fijo');
      expect(find.textContaining('Escribe un nombre'), findsOneWidget);

      await tester.enterText(find.byType(TextField).at(0), 'Internet');
      await tester.enterText(find.byType(TextField).at(1), '89.90');
      await tester.enterText(find.byType(TextField).at(2), '28');
      await tocar(tester, 'Guardar gasto fijo');

      expect(find.text('Internet'), findsOneWidget);
      expect(find.textContaining('S/ 89.90 · cada día 28'), findsOneWidget);
      expect(find.text('Te falta pagar S/ 89.90'), findsOneWidget);

      await tocar(tester, 'Ya lo pagué');
      expect(find.text('Pagado este mes'), findsOneWidget);
      expect(find.text('¡Ya pagaste todos los de este mes!'), findsOneWidget);
      var movimientos = await tester.runAsync(RepositorioDrift(bd).obtenerMovimientos);
      expect(movimientos!.single.montoCentimos, 8990);
      expect(movimientos.single.esGastoFijo, isTrue);
      expect(movimientos.single.comercio, 'Internet');

      await tocar(tester, 'Deshacer');
      expect(find.text('Pagado este mes'), findsNothing);
      movimientos = await tester.runAsync(RepositorioDrift(bd).obtenerMovimientos);
      expect(movimientos, isEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets('presupuesto: se crea eligiendo categoría y muestra el avance del mes', (tester) async {
      final ahora = DateTime.now();
      final bd = await montar(
        tester,
        const PresupuestosPantalla(),
        antes: (bd) => RepositorioDrift(bd).guardarMovimiento(_gasto('a', 'comida', 27000, ahora)),
      );
      await tocar(tester, 'Crear mi primer presupuesto');
      await tocar(tester, 'Guardar presupuesto');
      expect(find.text('Elige una categoría.'), findsOneWidget);

      await tester.tap(find.text('Toca para elegir'));
      await esperar(tester);
      await tester.tap(find.text('Comida').last);
      await esperar(tester);
      await tester.enterText(find.byType(TextField), '300');
      await tocar(tester, 'Guardar presupuesto');

      expect(find.text('S/ 270.00 de S/ 300.00'), findsOneWidget);
      expect(find.text('90%'), findsOneWidget);
      expect(find.text('Cuidado: solo te quedan S/ 30.00'), findsOneWidget);
      final guardados = await tester.runAsync(RepositorioPlanes(bd).obtenerPresupuestos);
      expect(guardados!.single.limiteCentimos, 30000);
      expect(tester.takeException(), isNull);
    });

    testWidgets('presupuesto pasado: lo dice con palabras, no solo con color', (tester) async {
      final ahora = DateTime.now();
      await montar(
        tester,
        const PresupuestosPantalla(),
        antes: (bd) async {
          await RepositorioDrift(bd).guardarMovimiento(_gasto('a', 'comida', 35000, ahora));
          await RepositorioPlanes(bd).guardarPresupuesto(const Presupuesto(categoriaId: 'comida', limiteCentimos: 30000));
        },
      );
      expect(find.text('Te pasaste por S/ 50.00'), findsOneWidget);
      expect(find.text('116%'), findsOneWidget);
    });

    testWidgets('meta: se crea, se le suma ahorro y avisa al cumplirse', (tester) async {
      final bd = await montar(tester, const MetasPantalla());
      await tocar(tester, 'Crear mi primera meta');
      await tester.enterText(find.byType(TextField).at(0), 'Viaje');
      await tester.enterText(find.byType(TextField).at(1), '1000');
      await tocar(tester, 'Guardar meta');

      expect(find.text('S/ 0.00 de S/ 1,000.00'), findsOneWidget);
      expect(find.text('Te faltan S/ 1,000.00.'), findsOneWidget);

      await tocar(tester, 'Sumar ahorro');
      await tester.enterText(find.byType(TextField), '250.50');
      await tester.tap(find.text('Sumar'));
      await esperar(tester);
      expect(find.text('S/ 250.50 de S/ 1,000.00'), findsOneWidget);
      expect(find.text('25%'), findsOneWidget);

      await tocar(tester, 'Sumar ahorro');
      await tester.enterText(find.byType(TextField), '800');
      await tester.tap(find.text('Sumar'));
      await esperar(tester);
      expect(find.text('¡Meta cumplida! 🎉'), findsOneWidget);
      expect(find.text('Sumar ahorro'), findsNothing);
      final metas = await tester.runAsync(RepositorioPlanes(bd).obtenerMetas);
      expect(metas!.single.ahorradoCentimos, 105050);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Inicio: "Disponible por día" descuenta los gastos fijos que faltan pagar', (tester) async {
      final ahora = DateTime.now();
      final sueldo = Movimiento(
        id: 'sueldo',
        tipo: TipoMovimiento.ingreso,
        montoCentimos: 100000,
        categoriaId: 'otros_ingresos',
        fecha: ahora,
        metodo: MetodoPago.efectivo,
      );
      // Con la luz (S/ 80) sin pagar: se reparte 1000 − 80.
      await montar(
        tester,
        const InicioPantalla(),
        antes: (bd) async {
          await RepositorioDrift(bd).guardarMovimiento(sueldo);
          await RepositorioPlanes(bd).guardarGastoFijo(_luz);
        },
      );
      final sinPagar = formatoMonto(disponiblePorDia(100000, ahora, porPagarCentimos: 8000));
      final normal = formatoMonto(disponiblePorDia(100000, ahora));
      Future<void> bajarHasta(Finder que) =>
          tester.scrollUntilVisible(que, 200, scrollable: find.byType(Scrollable).first);
      await bajarHasta(find.text(sinPagar));
      expect(find.text(sinPagar), findsOneWidget);
      await bajarHasta(find.textContaining('ya descuenta S/ 80.00'));
      expect(find.textContaining('ya descuenta S/ 80.00'), findsOneWidget);
      // Se desmonta todo para que la segunda vez arranque con datos nuevos.
      await tester.pumpWidget(const SizedBox());

      // Con la luz ya pagada: el pago es un gasto más y el aviso desaparece.
      await montar(
        tester,
        const InicioPantalla(),
        antes: (bd) async {
          await RepositorioDrift(bd).guardarMovimiento(sueldo);
          await RepositorioDrift(bd).guardarMovimiento(movimientoDePago(_luz, ahora));
          await RepositorioPlanes(bd).guardarGastoFijo(_luz);
        },
      );
      // Pagado o por pagar, el número del día es el mismo: los S/ 80 se cuentan una sola vez.
      await bajarHasta(find.text(sinPagar));
      expect(find.text(sinPagar), findsOneWidget);
      expect(sinPagar == normal, isFalse);
      expect(find.textContaining('ya descuenta'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('pantalla pequeña y letra agrandada con datos extremos: nada se desborda', (tester) async {
      final ahora = DateTime.now();
      Future<void> datos(BaseDeDatos bd) async {
        final planes = RepositorioPlanes(bd);
        await planes.guardarGastoFijo(const GastoFijo(
          id: 'x',
          nombre: 'Mensualidad de la universidad',
          montoCentimos: 999999999,
          categoriaId: 'educacion',
          diaDelMes: 31,
        ));
        await planes.guardarPresupuesto(const Presupuesto(categoriaId: 'comida', limiteCentimos: 999999999));
        await planes.guardarMeta(MetaDeAhorro(
          id: 'm',
          nombre: 'Cuota inicial del departamento',
          objetivoCentimos: 999999999,
          ahorradoCentimos: 123456789,
          fechaLimite: DateTime(ahora.year + 3, 9, 30),
          creadaEn: ahora,
        ));
        await RepositorioDrift(bd).guardarMovimiento(_gasto('a', 'comida', 888888888, ahora));
      }

      for (final pantalla in const <Widget>[GastosFijosPantalla(), PresupuestosPantalla(), MetasPantalla()]) {
        await montar(tester, pantalla, antes: datos, tamano: const Size(960, 1700), letra: 1.6);
        expect(tester.takeException(), isNull, reason: pantalla.runtimeType.toString());
      }
    });
  });
}
