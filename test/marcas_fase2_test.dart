// Qué hace: PRUEBAS de la parte 2A. Comprueban las dos marcas nuevas de un movimiento:
//           "por revisar" (lo registró la app sola; sí cuenta en los totales) y "entre mis
//           cuentas" (no cuenta como gasto ni ingreso). También que una base de datos de
//           la versión anterior se actualiza sin perder nada.
// Lenguaje: Dart (flutter_test + Drift).
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:yupanapay/core/tema/app_tema.dart';
import 'package:yupanapay/datos/base_de_datos/base_de_datos.dart';
import 'package:yupanapay/datos/repositorio_drift.dart';
import 'package:yupanapay/dominio/calculos.dart';
import 'package:yupanapay/dominio/modelos.dart';
import 'package:yupanapay/ui/estado/proveedores.dart';
import 'package:yupanapay/ui/pantallas/agregar_movimiento_pantalla.dart';
import 'package:yupanapay/ui/pantallas/historial_pantalla.dart';
import 'package:yupanapay/ui/pantallas/inicio_pantalla.dart';

Movimiento _mov(
  String id,
  TipoMovimiento tipo,
  int centimos, {
  DateTime? fecha,
  bool porRevisar = false,
  bool entreMisCuentas = false,
  String nota = 'Movimiento de prueba',
}) =>
    Movimiento(
      id: id,
      tipo: tipo,
      montoCentimos: centimos,
      categoriaId: tipo == TipoMovimiento.gasto ? 'otros' : 'otros_ingresos',
      fecha: fecha ?? DateTime.now(),
      metodo: MetodoPago.yapePlin,
      nota: nota,
      origen: OrigenDato.notificacion,
      porRevisar: porRevisar,
      entreMisCuentas: entreMisCuentas,
    );

bool _letraCargada = false;

/// Carga una letra de verdad (Roboto) para que los textos midan como en un celular.
Future<void> _cargarLetraReal() async {
  if (_letraCargada) return;
  final raiz = Platform.environment['FLUTTER_ROOT'] ?? File(Platform.resolvedExecutable).parent.parent.parent.parent.parent.path;
  final carpeta = Directory('$raiz/bin/cache/artifacts/material_fonts');
  final cargador = FontLoader('Roboto');
  for (final nombre in ['Roboto-Regular.ttf', 'Roboto-Medium.ttf', 'Roboto-Bold.ttf', 'Roboto-Black.ttf']) {
    final archivo = File('${carpeta.path}/$nombre');
    if (archivo.existsSync()) {
      cargador.addFont(Future.value(ByteData.sublistView(archivo.readAsBytesSync())));
    }
  }
  await cargador.load();
  _letraCargada = true;
}

Future<void> _esperar(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    await tester.pump(const Duration(milliseconds: 300));
  }
}

/// Abre una pantalla con una base de datos en memoria que ya tiene [movimientos].
Future<BaseDeDatos> _montar(
  WidgetTester tester,
  Widget pantalla,
  List<Movimiento> movimientos, {
  Size tamano = const Size(360, 800),
  double tamanoLetra = 1,
}) async {
  await tester.runAsync(_cargarLetraReal);
  tester.view.physicalSize = tamano * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final bd = BaseDeDatos(NativeDatabase.memory());
  addTearDown(bd.close);
  await tester.runAsync(() async {
    final repo = RepositorioDrift(bd);
    for (final m in movimientos) {
      await repo.guardarMovimiento(m);
    }
  });
  // Un navegador pequeño: la pantalla a probar más una página "atrás" a la que volver.
  final rutas = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (_, __) => const Scaffold(body: Text('Atrás'))),
      GoRoute(path: '/prueba', builder: (_, __) => pantalla),
      GoRoute(path: '/historial', builder: (_, __) => const HistorialPantalla()),
    ],
  );
  addTearDown(rutas.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        baseDeDatosProvider.overrideWithValue(bd),
        ajustesInicialesProvider.overrideWithValue(
          const Ajustes(nombre: 'Ana', ayudasVistas: {'inicio', 'historial', 'agregar'}),
        ),
      ],
      child: MaterialApp.router(
        routerConfig: rutas,
        theme: construirTema(Brightness.light, usarNunito: false),
        locale: const Locale('es'),
        supportedLocales: const [Locale('es')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(tamanoLetra)),
          child: child!,
        ),
      ),
    ),
  );
  await _esperar(tester);
  // Se abre encima de "Atrás", igual que en la app, para que la pantalla pueda cerrarse.
  rutas.push('/prueba');
  await _esperar(tester);
  expect(tester.takeException(), isNull, reason: 'falló al abrir');
  return bd;
}

void main() {
  const g = TipoMovimiento.gasto;
  const i = TipoMovimiento.ingreso;

  group('Cálculos', () {
    final dia = DateTime(2026, 11, 10, 12);
    final lista = [
      _mov('sueldo', i, 100000, fecha: dia),
      _mov('comida', g, 2000, fecha: dia),
      _mov('yape_solo', i, 1000, fecha: dia, porRevisar: true),
      _mov('banco_a_yape_sale', g, 400, fecha: dia, entreMisCuentas: true),
      _mov('banco_a_yape_entra', i, 400, fecha: dia, entreMisCuentas: true),
    ];

    test('lo "por revisar" sí cuenta; lo "entre mis cuentas" no', () {
      expect(totalIngresos(lista), 101000);
      expect(totalGastos(lista), 2000);
    });

    test('"entre mis cuentas" tampoco entra por categoría, por día ni al comparar meses', () {
      expect(gastoPorCategoria(lista), {'otros': 2000});
      expect(gastoPorDia(lista), {DateTime(2026, 11, 10): 2000});
      final comparacion = compararMeses(lista, DateTime(2026, 11, 15));
      expect(comparacion.totalActual, 2000);
    });

    test('el disponible por día no cambia por pasar dinero entre mis cuentas', () {
      final sin = lista.where((m) => !m.entreMisCuentas).toList();
      int porDia(List<Movimiento> x) => disponiblePorDia(totalIngresos(x) - totalGastos(x), DateTime(2026, 11, 15));
      expect(porDia(lista), porDia(sin));
    });
  });

  group('Base de datos', () {
    test('guarda y lee las dos marcas, y se pueden cambiar al editar', () async {
      final bd = BaseDeDatos(NativeDatabase.memory());
      addTearDown(bd.close);
      final repo = RepositorioDrift(bd);
      final original = _mov('a', i, 1000, porRevisar: true);
      await repo.guardarMovimiento(original);
      var leido = (await repo.obtenerMovimientos()).single;
      expect(leido.porRevisar, isTrue);
      expect(leido.entreMisCuentas, isFalse);

      await repo.editarMovimiento(original.copyWith(porRevisar: false, entreMisCuentas: true));
      leido = (await repo.obtenerMovimientos()).single;
      expect(leido.porRevisar, isFalse);
      expect(leido.entreMisCuentas, isTrue);
    });

    test('una base de datos de la versión anterior se actualiza sin perder movimientos', () async {
      // Se arma a mano una base de datos como la de la Fase 1 (versión 1), con un gasto.
      final bd = BaseDeDatos(
        NativeDatabase.memory(
          setup: (cruda) {
            cruda.execute('''
              CREATE TABLE movimientos (
                id TEXT NOT NULL, tipo TEXT NOT NULL, monto_centimos INTEGER NOT NULL,
                moneda TEXT NOT NULL, categoria_id TEXT NOT NULL, fecha INTEGER NOT NULL,
                metodo TEXT NOT NULL, nota TEXT NOT NULL DEFAULT '',
                comercio TEXT NOT NULL DEFAULT '', banco TEXT NULL, origen TEXT NOT NULL,
                es_gasto_fijo INTEGER NOT NULL DEFAULT 0 CHECK (es_gasto_fijo IN (0, 1)),
                PRIMARY KEY (id));
            ''');
            cruda.execute('''
              CREATE TABLE categorias (
                id TEXT NOT NULL, nombre TEXT NOT NULL, icono_clave TEXT NOT NULL,
                color INTEGER NOT NULL, tipo TEXT NOT NULL, orden INTEGER NOT NULL DEFAULT 0,
                PRIMARY KEY (id));
            ''');
            cruda.execute('CREATE TABLE preferencias (clave TEXT NOT NULL, valor TEXT NOT NULL, PRIMARY KEY (clave));');
            cruda.execute(
              "INSERT INTO movimientos (id, tipo, monto_centimos, moneda, categoria_id, fecha, metodo, nota, origen) "
              "VALUES ('viejo', 'gasto', 1250, 'soles', 'comida', 1794000000, 'efectivo', 'Menú', 'manual');",
            );
            cruda.execute("INSERT INTO preferencias (clave, valor) VALUES ('nombre', 'Ana');");
            cruda.execute('PRAGMA user_version = 1;');
          },
        ),
      );
      addTearDown(bd.close);
      final repo = RepositorioDrift(bd);

      final viejo = (await repo.obtenerMovimientos()).single;
      expect(viejo.id, 'viejo');
      expect(viejo.montoCentimos, 1250);
      expect(viejo.nota, 'Menú');
      expect(viejo.porRevisar, isFalse);
      expect(viejo.entreMisCuentas, isFalse);
      // Los ajustes guardados siguen ahí.
      expect((await bd.select(bd.preferencias).get()).single.valor, 'Ana');

      // Y ya se puede guardar uno nuevo con las marcas.
      await repo.guardarMovimiento(_mov('nuevo', i, 1000, porRevisar: true));
      expect((await repo.obtenerMovimientos()).where((m) => m.porRevisar).single.id, 'nuevo');
    });
  });

  group('Pantallas', () {
    final datos = [
      _mov('sueldo', i, 100000, nota: 'Sueldo'),
      _mov('yape_solo', i, 1000, porRevisar: true, nota: 'Yape recibido'),
      _mov('propio', g, 400, entreMisCuentas: true, nota: 'A mi Yape'),
    ];

    testWidgets('Inicio avisa cuántos hay por revisar y no cuenta lo que es entre mis cuentas', (tester) async {
      await _montar(tester, const InicioPantalla(), datos);
      expect(find.text('Tienes 1 movimiento por revisar'), findsOneWidget);
      // Ingresos: 1000 + 10. El envío a mi propio Yape (4.00) no es gasto.
      expect(find.text('S/ 1,010.00'), findsWidgets);
      expect(find.text('S/ 0.00'), findsWidgets);
    });

    testWidgets('sin nada por revisar, Inicio no muestra el aviso', (tester) async {
      await _montar(tester, const InicioPantalla(), [datos.first]);
      expect(find.textContaining('por revisar'), findsNothing);
    });

    testWidgets('tocar el aviso abre el Historial mostrando solo lo que falta revisar', (tester) async {
      await _montar(tester, const InicioPantalla(), datos);
      await tester.tap(find.text('Tienes 1 movimiento por revisar'));
      await _esperar(tester);
      expect(find.text('Yape recibido'), findsOneWidget);
      expect(find.text('Sueldo'), findsNothing);
      expect(find.text('1 movimientos con estos filtros'), findsOneWidget);
    });

    testWidgets('Historial muestra las marcas, también en celular pequeño con letra grande', (tester) async {
      await _montar(tester, const HistorialPantalla(), datos, tamano: const Size(320, 700), tamanoLetra: 1.3);
      expect(find.textContaining('Por revisar · ', findRichText: true), findsOneWidget);
      expect(find.textContaining('Entre mis cuentas · ', findRichText: true), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('al revisar y guardar, se quita la marca "por revisar"', (tester) async {
      final bd = await _montar(tester, AgregarMovimientoPantalla(existente: datos[1]), datos);
      expect(find.textContaining('Este movimiento se registró solo'), findsOneWidget);
      await tester.tap(find.text('Guardar'));
      await _esperar(tester);
      expect(tester.takeException(), isNull);
      final guardado = await tester.runAsync(() => RepositorioDrift(bd).obtenerMovimientos());
      final revisado = guardado!.firstWhere((m) => m.id == 'yape_solo');
      expect(revisado.porRevisar, isFalse);
      expect(revisado.montoCentimos, 1000);
      expect(revisado.origen, OrigenDato.notificacion);
    });

    testWidgets('"Pagué con Yape" abre el formulario con Yape ya elegido y guarda un gasto', (tester) async {
      final bd = await _montar(tester, const AgregarMovimientoPantalla(metodoInicial: MetodoPago.yapePlin), const []);
      await tester.enterText(find.byType(TextField).first, '12.50');
      await tester.pump();
      await tester.ensureVisible(find.text('Comida'));
      await tester.tap(find.text('Comida'));
      await tester.pump();
      await tester.tap(find.text('Guardar'));
      await _esperar(tester);
      expect(tester.takeException(), isNull);
      final guardado = (await tester.runAsync(() => RepositorioDrift(bd).obtenerMovimientos()))!.single;
      expect(guardado.tipo, TipoMovimiento.gasto);
      expect(guardado.montoCentimos, 1250);
      expect(guardado.metodo, MetodoPago.yapePlin);
      expect(guardado.banco, 'Yape/Plin');
      expect(guardado.porRevisar, isFalse);
    });

    testWidgets('Inicio muestra el botón "Pagué con Yape"', (tester) async {
      await _montar(tester, const InicioPantalla(), datos, tamano: const Size(320, 700), tamanoLetra: 1.3);
      await tester.dragUntilVisible(find.text('Pagué con Yape'), find.byType(Scrollable).first, const Offset(0, -200));
      expect(tester.takeException(), isNull);
    });

    testWidgets('marcar "entre mis cuentas" al editar lo guarda así', (tester) async {
      final bd = await _montar(tester, AgregarMovimientoPantalla(existente: datos[1]), datos);
      await tester.tap(find.text('Es dinero entre mis cuentas'));
      await tester.pump();
      await tester.tap(find.text('Guardar'));
      await _esperar(tester);
      final guardado = await tester.runAsync(() => RepositorioDrift(bd).obtenerMovimientos());
      expect(guardado!.firstWhere((m) => m.id == 'yape_solo').entreMisCuentas, isTrue);
    });
  });
}
