// Qué hace: PRUEBAS con datos "de la vida real". Comprueban que Inicio, Historial y
//           Estadísticas no fallan ni se desbordan con pocos datos, con solo ingresos, con
//           gastos solo del mes pasado, con montos enormes, en un celular pequeño y con
//           la letra agrandada; y que la moneda elegida se usa en toda la app.
// Lenguaje: Dart (flutter_test).
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yupanapay/app.dart';
import 'package:yupanapay/core/tema/app_tema.dart';
import 'package:yupanapay/core/utilidades/formato.dart';
import 'package:yupanapay/datos/base_de_datos/base_de_datos.dart';
import 'package:yupanapay/datos/datos_ejemplo.dart';
import 'package:yupanapay/datos/repositorio_drift.dart';
import 'package:yupanapay/dominio/modelos.dart';
import 'package:yupanapay/ui/estado/proveedores.dart';
import 'package:yupanapay/ui/pantallas/estadisticas_pantalla.dart';
import 'package:yupanapay/ui/pantallas/historial_pantalla.dart';
import 'package:yupanapay/ui/pantallas/inicio_pantalla.dart';

Movimiento _mov(String id, TipoMovimiento tipo, int centimos, DateTime fecha, String categoria) => Movimiento(
      id: id,
      tipo: tipo,
      montoCentimos: centimos,
      categoriaId: categoria,
      fecha: fecha,
      metodo: MetodoPago.efectivo,
      nota: 'Nota de prueba bastante larga para ver si el texto se corta bien',
    );

bool _letraCargada = false;

/// Carga una letra de verdad (Roboto, que viene con Flutter) para que los textos midan
/// parecido a como se ven en un celular. Sin esto, las pruebas usan una letra de cuadritos
/// el doble de ancha y todo "se sale" aunque en el celular entre bien.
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

/// Baja por toda la pantalla, para que también se dibuje lo que está más abajo.
Future<void> _recorrer(WidgetTester tester) async {
  final lista = find.byType(Scrollable).first;
  for (var i = 0; i < 25; i++) {
    await tester.drag(lista, const Offset(0, -500));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull, reason: 'falló al bajar (paso $i)');
  }
}

Future<void> _montar(
  WidgetTester tester,
  Widget pantalla,
  List<Movimiento> movimientos, {
  Size tamano = const Size(360, 800),
  Ajustes ajustes = const Ajustes(nombre: 'Ana'),
  double tamanoLetra = 1,
}) async {
  await tester.runAsync(_cargarLetraReal);
  tester.view.physicalSize = tamano * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  addTearDown(() => monedaDeLaApp = Moneda.soles);
  final bd = BaseDeDatos(NativeDatabase.memory());
  addTearDown(bd.close);
  await tester.runAsync(() async {
    final repo = RepositorioDrift(bd);
    for (final m in movimientos) {
      await repo.guardarMovimiento(m);
    }
  });
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        baseDeDatosProvider.overrideWithValue(bd),
        ajustesInicialesProvider.overrideWithValue(ajustes),
      ],
      child: MaterialApp(
        theme: construirTema(Brightness.light, usarNunito: false),
        locale: const Locale('es'),
        supportedLocales: const [Locale('es')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        // Imita el ajuste "tamaño de letra" del celular.
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(tamanoLetra)),
          child: child!,
        ),
        home: pantalla,
      ),
    ),
  );
  await _esperar(tester);
  expect(tester.takeException(), isNull, reason: 'falló al abrir');
}

void main() {
  final hoy = DateTime.now();
  final mesPasado = DateTime(hoy.year, hoy.month - 1, 10, 12);

  final casos = <String, List<Movimiento>>{
    'un solo gasto de hoy': [_mov('a', TipoMovimiento.gasto, 1250, hoy, 'comida')],
    'solo ingresos': [
      _mov('a', TipoMovimiento.ingreso, 150000, hoy, 'sueldo'),
      _mov('b', TipoMovimiento.ingreso, 5000, hoy, 'propina'),
    ],
    'gastos solo del mes pasado': [
      _mov('a', TipoMovimiento.gasto, 4500, mesPasado, 'transporte'),
      _mov('b', TipoMovimiento.gasto, 9900, mesPasado, 'comida'),
    ],
    'montos enormes': [
      _mov('a', TipoMovimiento.gasto, 98765432199, hoy, 'hogar'),
      _mov('b', TipoMovimiento.ingreso, 123456789012, hoy, 'sueldo'),
      _mov('c', TipoMovimiento.gasto, 55555555555, mesPasado, 'ocio'),
    ],
    'una categoría que ya no existe': [_mov('a', TipoMovimiento.gasto, 2000, hoy, 'categoria_borrada')],
    'los 34 movimientos de ejemplo': crearMovimientosEjemplo(hoy),
  };
  final pantallas = <String, Widget Function()>{
    'Inicio': () => const InicioPantalla(),
    'Historial': () => const HistorialPantalla(),
    'Estadísticas': () => const EstadisticasPantalla(),
  };

  for (final caso in casos.entries) {
    for (final pantalla in pantallas.entries) {
      testWidgets('${pantalla.key} con ${caso.key}', (tester) async {
        await _montar(tester, pantalla.value(), caso.value);
        await _recorrer(tester);
      });
    }
  }

  for (final pantalla in pantallas.entries) {
    testWidgets('${pantalla.key} en un celular pequeño (320 de ancho) con montos de millones', (tester) async {
      final millones = [
        _mov('a', TipoMovimiento.gasto, 987654321, hoy, 'hogar'),
        _mov('b', TipoMovimiento.ingreso, 1234567890, hoy, 'sueldo'),
        _mov('c', TipoMovimiento.gasto, 555555555, mesPasado, 'ocio'),
      ];
      await _montar(tester, pantalla.value(), millones, tamano: const Size(320, 568));
      await _recorrer(tester);
    });
  }

  for (final pantalla in pantallas.entries) {
    testWidgets('${pantalla.key} con la letra del celular agrandada (130%)', (tester) async {
      await _montar(tester, pantalla.value(), casos['los 34 movimientos de ejemplo']!, tamanoLetra: 1.3);
      await _recorrer(tester);
    });
  }

  group('Guardar cada mes', () {
    // Ingreso de S/ 600 y sin gastos: quedan S/ 600 este mes.
    final ingreso = [_mov('a', TipoMovimiento.ingreso, 60000, hoy, 'sueldo')];
    final dias = DateTime(hoy.year, hoy.month + 1, 0).day - hoy.day + 1;

    testWidgets('sin apartar nada, Inicio reparte todo lo que queda', (tester) async {
      await _montar(tester, const InicioPantalla(), ingreso);
      expect(find.text(formatoMonto(60000 ~/ dias)), findsOneWidget);
      expect(find.textContaining('Para que te queden'), findsNothing);
    });

    testWidgets('apartando S/ 200, el disponible por día baja y Inicio lo explica', (tester) async {
      await _montar(
        tester,
        const InicioPantalla(),
        ingreso,
        ajustes: const Ajustes(nombre: 'Ana', apartarAlMesCentimos: 20000),
      );
      expect(find.text(formatoMonto(40000 ~/ dias)), findsOneWidget);
      expect(find.textContaining('Para que te queden S/ 200.00 al terminar el mes'), findsOneWidget);
    });

    testWidgets('si queda menos de lo que se quiere guardar, el disponible es cero y se avisa', (tester) async {
      await _montar(
        tester,
        const InicioPantalla(),
        ingreso,
        ajustes: const Ajustes(nombre: 'Ana', apartarAlMesCentimos: 80000),
      );
      expect(find.text('S/ 0.00'), findsWidgets);
      expect(find.textContaining('Te queda menos de los S/ 800.00'), findsOneWidget);
    });
  });

  group('Moneda', () {
    testWidgets('si elegiste dólares, Inicio muestra US\$ y no S/', (tester) async {
      await _montar(
        tester,
        const InicioPantalla(),
        [_mov('a', TipoMovimiento.gasto, 1250, hoy, 'comida')],
        ajustes: const Ajustes(nombre: 'Ana', moneda: Moneda.dolares),
      );
      expect(find.textContaining(r'US$ 12.50'), findsWidgets);
      expect(find.textContaining('S/ '), findsNothing);
    });

    testWidgets('cambiar la moneda en la app completa vuelve a dibujar todo con el símbolo nuevo', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      addTearDown(() => monedaDeLaApp = Moneda.soles);
      final bd = BaseDeDatos(NativeDatabase.memory());
      addTearDown(bd.close);
      await tester.runAsync(
        () => RepositorioDrift(bd).guardarMovimiento(_mov('a', TipoMovimiento.gasto, 1250, hoy, 'comida')),
      );
      late WidgetRef refApp;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            baseDeDatosProvider.overrideWithValue(bd),
            ajustesInicialesProvider.overrideWithValue(const Ajustes(nombre: 'Ana', bienvenidaCompletada: true)),
          ],
          child: Consumer(
            builder: (context, ref, _) {
              refApp = ref;
              return const YupanaPayApp(usarNunito: false);
            },
          ),
        ),
      );
      await _esperar(tester);
      // La bienvenida ya se completó: la app abre directo en Inicio.
      expect(find.text('¡Hola, Ana! 👋'), findsOneWidget);
      expect(find.textContaining('S/ 12.50'), findsWidgets);

      await tester.runAsync(() => refApp.read(ajustesProvider.notifier).cambiarMoneda(Moneda.dolares));
      await _esperar(tester);
      expect(find.textContaining(r'US$ 12.50'), findsWidgets);
      expect(find.textContaining('S/ 12.50'), findsNothing);
      expect(find.text('¡Hola, Ana! 👋'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('una app recién instalada abre en la bienvenida', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final bd = BaseDeDatos(NativeDatabase.memory());
      addTearDown(bd.close);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [baseDeDatosProvider.overrideWithValue(bd)],
          child: const YupanaPayApp(usarNunito: false),
        ),
      );
      await _esperar(tester);
      expect(find.text('Paso 1 de 5'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
