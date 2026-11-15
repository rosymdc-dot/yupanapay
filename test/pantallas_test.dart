// Qué hace: PRUEBAS de las pantallas principales. Comprueban que Inicio, Historial,
//           Estadísticas, Ajustes, Seguridad y la Bienvenida se dibujan sin errores tanto con la base de datos
//           VACÍA (app recién instalada) como con movimientos guardados.
// Lenguaje: Dart (flutter_test).
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yupanapay/datos/base_de_datos/base_de_datos.dart';
import 'package:yupanapay/datos/datos_ejemplo.dart';
import 'package:yupanapay/datos/repositorio_drift.dart';
import 'package:yupanapay/core/tema/app_tema.dart';
import 'package:yupanapay/ui/estado/proveedores.dart';
import 'package:yupanapay/ui/pantallas/ajustes_pantalla.dart';
import 'package:yupanapay/ui/pantallas/categorias_pantalla.dart';
import 'package:yupanapay/ui/pantallas/estadisticas_pantalla.dart';
import 'package:yupanapay/ui/pantallas/historial_pantalla.dart';
import 'package:yupanapay/ui/pantallas/inicio_pantalla.dart';
import 'package:yupanapay/ui/pantallas/onboarding_pantalla.dart';
import 'package:yupanapay/ui/pantallas/seguridad_pantalla.dart';

Future<void> _mostrar(WidgetTester tester, BaseDeDatos bd, Widget pantalla) async {
  // Tamaño de un celular común (360 x 800 puntos).
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [baseDeDatosProvider.overrideWithValue(bd)],
      child: MaterialApp(
        theme: construirTema(Brightness.light, usarNunito: false),
        locale: const Locale('es'),
        supportedLocales: const [Locale('es')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: pantalla,
      ),
    ),
  );
  // Deja que la base de datos responda y que terminen las animaciones de entrada.
  for (var i = 0; i < 10; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    await tester.pump(const Duration(milliseconds: 300));
  }
}

void main() {
  final pantallas = <String, Widget Function()>{
    'Inicio': () => const InicioPantalla(),
    'Historial': () => const HistorialPantalla(),
    'Estadísticas': () => const EstadisticasPantalla(),
    'Ajustes': () => const AjustesPantalla(),
    'Seguridad (PIN)': () => const SeguridadPantalla(),
    'Categorías': () => const CategoriasPantalla(),
    'Bienvenida': () => const OnboardingPantalla(),
  };

  for (final entrada in pantallas.entries) {
    testWidgets('${entrada.key} se dibuja con la base de datos vacía', (tester) async {
      final bd = BaseDeDatos(NativeDatabase.memory());
      addTearDown(bd.close);
      await _mostrar(tester, bd, entrada.value());
      expect(tester.takeException(), isNull);
      expect(find.byType(Scaffold), findsWidgets);
      if (entrada.key == 'Inicio') {
        // Sin datos, Inicio invita a anotar el primer gasto.
        expect(find.textContaining('primer gasto'), findsWidgets);
      }
    });

    testWidgets('${entrada.key} se dibuja con movimientos guardados', (tester) async {
      final bd = BaseDeDatos(NativeDatabase.memory());
      addTearDown(bd.close);
      final repo = RepositorioDrift(bd);
      await tester.runAsync(() async {
        for (final m in crearMovimientosEjemplo(DateTime.now())) {
          await repo.guardarMovimiento(m);
        }
      });
      await _mostrar(tester, bd, entrada.value());
      expect(tester.takeException(), isNull);
      expect(find.byType(Scaffold), findsWidgets);
      if (entrada.key == 'Inicio') {
        // Con datos, ya no aparece la invitación y sí los montos leídos de la base de datos.
        expect(find.textContaining('primer gasto'), findsNothing);
        expect(find.textContaining('S/'), findsWidgets);
      }
    });
  }
}
