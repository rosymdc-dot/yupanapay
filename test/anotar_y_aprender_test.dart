// Qué hace: PRUEBAS de dos cosas. Una: de un mensaje que la app no entendió se puede decir
//           "Gasté", "Recibí" o "No es un pago", y nada se anota sin tocar Guardar. Dos: al
//           anotar, la app propone la categoría y aprende solo de las que toca la persona.
//           Los mensajes, nombres y montos son inventados.
// Lenguaje: Dart (flutter_test + Drift).
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:yupanapay/core/tema/app_tema.dart';
import 'package:yupanapay/datos/base_de_datos/base_de_datos.dart';
import 'package:yupanapay/datos/repositorio_drift.dart';
import 'package:yupanapay/dominio/modelos.dart';
import 'package:yupanapay/ui/estado/proveedores.dart';
import 'package:yupanapay/ui/pantallas/agregar_movimiento_pantalla.dart';
import 'package:yupanapay/ui/pantallas/mensajes_no_entendidos_pantalla.dart';
import 'package:yupanapay/ui/pantallas/probar_lector_pantalla.dart';

void main() {
  late BaseDeDatos bd;
  late ProviderContainer app;

  setUp(() {
    bd = BaseDeDatos(NativeDatabase.memory());
    app = ProviderContainer(
      overrides: [
        baseDeDatosProvider.overrideWithValue(bd),
        ajustesInicialesProvider.overrideWithValue(const Ajustes(nombre: 'Ana', ayudasVistas: {'agregar'})),
      ],
    );
  });
  tearDown(() async {
    app.dispose();
    await bd.close();
  });

  /// La base de datos trabaja con tiempo real, que las pruebas de pantalla no dejan correr.
  Future<T> deVerdad<T>(WidgetTester tester, Future<T> Function() hacer) async => (await tester.runAsync(hacer)) as T;

  Future<void> esperar(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  Future<List<Movimiento>> movimientos(WidgetTester tester) =>
      deVerdad(tester, () => RepositorioDrift(bd).obtenerMovimientos());
  Future<int> pendientes(WidgetTester tester) =>
      deVerdad(tester, () async => (await app.read(registradorAvisosProvider).noEntendidos()).length);

  /// Abre la app en [inicio]. "Agregar" recibe lo mismo que en la app de verdad.
  Future<void> abrir(WidgetTester tester, Widget inicio) async {
    tester.view.physicalSize = const Size(1080, 5400); // alta, para ver toda la pantalla
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);
    final rutas = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, __) => const Scaffold(body: Text('Atrás'))),
        GoRoute(path: '/prueba', builder: (_, __) => inicio),
        GoRoute(
          path: '/agregar',
          builder: (_, state) => AgregarMovimientoPantalla(desdeAviso: state.extra as AvisoPorAnotar?),
        ),
      ],
    );
    addTearDown(rutas.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: app,
        child: MaterialApp.router(theme: construirTema(Brightness.light, usarNunito: false), routerConfig: rutas),
      ),
    );
    rutas.push('/prueba');
    await esperar(tester);
  }

  Future<void> guardar(WidgetTester tester) async {
    await tester.tap(find.text('Guardar'));
    await esperar(tester);
    await esperar(tester);
  }

  group('Mensajes que no entendí', () {
    Future<void> llega(WidgetTester tester, String texto) =>
        deVerdad(tester, () => app.read(accionesAvisosProvider).procesar(texto));

    testWidgets('"Gasté" abre Agregar con el monto y solo anota al guardar', (tester) async {
      await llega(tester, 'Hola, tu consumo de S/ 23.40 en BODEGA INVENTADA fue aprobado');
      await abrir(tester, const MensajesNoEntendidosPantalla());
      expect(find.textContaining('23.40'), findsNWidgets(2)); // el mensaje y "Encontré"

      await tester.tap(find.text('Gasté'));
      await esperar(tester);
      expect(await movimientos(tester), isEmpty);
      expect(find.widgetWithText(TextField, '23.40'), findsOneWidget);
      expect(find.textContaining('BODEGA INVENTADA'), findsWidgets);

      await tester.tap(find.text('Comida'));
      await tester.pump();
      await guardar(tester);
      final anotado = (await movimientos(tester)).single;
      expect(anotado.montoCentimos, 2340);
      expect(anotado.tipo, TipoMovimiento.gasto);
      expect(anotado.categoriaId, 'comida');
      expect(await pendientes(tester), 0);
    });

    testWidgets('"Recibí" abre Agregar como ingreso', (tester) async {
      await llega(tester, 'Abono inventado por S/ 80.00 a tu cuenta');
      await abrir(tester, const MensajesNoEntendidosPantalla());
      await tester.tap(find.text('Recibí'));
      await esperar(tester);
      expect(find.text('¿Cuánto recibiste?'), findsOneWidget);
    });

    testWidgets('volver sin guardar deja el mensaje pendiente', (tester) async {
      await llega(tester, 'Abono inventado por S/ 80.00 a tu cuenta');
      await abrir(tester, const MensajesNoEntendidosPantalla());
      await tester.tap(find.text('Recibí'));
      await esperar(tester);
      await tester.pageBack();
      await esperar(tester);
      expect(await movimientos(tester), isEmpty);
      expect(find.text('Recibí'), findsOneWidget);
    });

    testWidgets('"No es un pago" lo quita sin anotar nada', (tester) async {
      await llega(tester, 'Promo inventada: gana hasta S/ 500 este mes');
      await abrir(tester, const MensajesNoEntendidosPantalla());
      await tester.tap(find.text('No es un pago'));
      await esperar(tester);
      expect(await movimientos(tester), isEmpty);
      expect(await pendientes(tester), 0);
      // La misma promoción, otro día, ya no pregunta.
      await deVerdad(
        tester,
        () => app.read(registradorAvisosProvider).procesar(
              texto: 'Promo inventada: gana hasta S/ 500 este mes',
              recibidoEn: DateTime.now().add(const Duration(days: 1)),
              idAndroid: 'otro',
            ),
      );
      expect(await pendientes(tester), 0);
    });

    testWidgets('al abrir, lo que la app ya sabe leer sale de la lista y queda anotado', (tester) async {
      await deVerdad(
        tester,
        () => bd.into(bd.avisos).insert(AvisosCompanion.insert(
              id: 'viejo',
              textoOriginal: const Value('Yape! LUIS PEREZ te envió un pago por S/ 4.00'),
              recibidoEn: DateTime(2026, 12, 1),
              reconocido: false,
            )),
      );
      await abrir(tester, const MensajesNoEntendidosPantalla());
      expect(find.text('Nada pendiente'), findsOneWidget);
      expect(find.textContaining('ya sabe leer'), findsOneWidget);
      expect((await movimientos(tester)).single.montoCentimos, 400);
    });

    testWidgets('"Copiar" tapa los números y pide cambiar los nombres', (tester) async {
      String? copiado;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (llamada) async {
        if (llamada.method == 'Clipboard.setData') copiado = (llamada.arguments as Map)['text'] as String;
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
      await llega(tester, 'Abono inventado por S/ 80.00 a la cuenta 12345678');
      await abrir(tester, const MensajesNoEntendidosPantalla());
      await tester.tap(find.text('Copiar'));
      await esperar(tester);
      expect(copiado, 'Abono inventado por S/ 80.00 a la cuenta XXXXXXXX');
      expect(find.textContaining('Cambia los nombres antes de compartir'), findsOneWidget);
    });

    testWidgets('con dos montos la lista no propone ninguno', (tester) async {
      await llega(tester, 'Compra inventada por S/ 20.00 y comisión S/ 1.00');
      await abrir(tester, const MensajesNoEntendidosPantalla());
      expect(find.text('¿Qué fue?'), findsOneWidget);
      expect(find.textContaining('Encontré'), findsNothing);
    });

    testWidgets('con varios montos avisa, y sin monto deja el campo vacío', (tester) async {
      await llega(tester, 'Compra inventada S/ 30.00 y comisión S/ 12.00');
      await abrir(tester, const MensajesNoEntendidosPantalla());
      await tester.tap(find.text('Gasté'));
      await esperar(tester);
      expect(find.textContaining('más de un número'), findsOneWidget);
    });
  });

  testWidgets('un mensaje pegado de otro banco se puede anotar, y solo al guardar', (tester) async {
    await abrir(tester, const ProbarLectorPantalla());
    await tester.enterText(find.byType(TextField), 'Consumo inventado de S/ 23.40 en BODEGA INVENTADA');
    await tester.pump();
    await tester.tap(find.text('Leer mensaje'));
    await tester.pump();
    await tester.tap(find.text('Gasté'));
    await esperar(tester);
    expect(find.widgetWithText(TextField, '23.40'), findsOneWidget);
    expect(await movimientos(tester), isEmpty);
    await tester.tap(find.text('Comida'));
    await tester.pump();
    await guardar(tester);
    expect((await movimientos(tester)).single.montoCentimos, 2340);
  });

  group('Proponer la categoría y aprender', () {
    Future<int> elecciones(WidgetTester tester) => deVerdad(
          tester,
          () async => (await app.read(repositorioAprendizajeProvider).correcciones()).length,
        );

    testWidgets('propone por la nota, y aceptar sin tocar no cuenta como elección', (tester) async {
      await abrir(tester, const AgregarMovimientoPantalla());
      await tester.enterText(find.byType(TextField).first, '8.50');
      await tester.enterText(find.byType(TextField).last, 'menú del día');
      await esperar(tester);
      expect(find.textContaining('porque dice "menú del día"'), findsOneWidget);
      await guardar(tester);
      expect((await movimientos(tester)).single.categoriaId, 'comida');
      expect(await elecciones(tester), 0);
    });

    testWidgets('lo que toca la persona manda sobre la propuesta', (tester) async {
      await abrir(tester, const AgregarMovimientoPantalla());
      await tester.enterText(find.byType(TextField).last, 'menú del día');
      await esperar(tester);
      await tester.tap(find.text('Estudios'));
      await tester.pump();
      expect(find.textContaining('Categoría propuesta'), findsNothing);
      await tester.enterText(find.byType(TextField).first, '8.50');
      await tester.pump();
      await guardar(tester);
      expect((await movimientos(tester)).single.categoriaId, 'estudios');
      expect(await elecciones(tester), 1);
    });

    testWidgets('tres pagos al mismo nombre enseñan la categoría del cuarto', (tester) async {
      Movimiento pago(int n) => Movimiento(
            id: 'p$n',
            tipo: TipoMovimiento.gasto,
            montoCentimos: 1000 + n,
            categoriaId: 'otros',
            fecha: DateTime(2026, 12, n),
            metodo: MetodoPago.yapePlin,
            comercio: 'Luz Inventada',
            nota: 'Yape a Luz Inventada',
            origen: OrigenDato.notificacion,
            porRevisar: true,
          );
      await deVerdad(tester, () async {
        for (var n = 1; n <= 3; n++) {
          await app.read(repositorioAprendizajeProvider).anotarEleccion(pago(n).copyWith(categoriaId: 'estudios'));
        }
      });
      await abrir(tester, AgregarMovimientoPantalla(existente: pago(4)));
      expect(find.textContaining('para el mismo nombre'), findsOneWidget);
    });

    test('la nota que arma la app no se toma como palabras de la persona', () async {
      // "Luz" es un nombre: no debe proponerse el recibo de luz.
      final clasificador = await app.read(clasificadorProvider(TipoMovimiento.gasto).future);
      expect(clasificador.clasificar(texto: '', nombre: 'Luz Inventada').mejor, isNull);
    });

    test('cambiar de idea sobre un movimiento reemplaza la elección', () async {
      final pago = Movimiento(
        id: 'p1',
        tipo: TipoMovimiento.gasto,
        montoCentimos: 100,
        categoriaId: 'comida',
        fecha: DateTime(2026, 12, 1),
        metodo: MetodoPago.efectivo,
      );
      final repo = app.read(repositorioAprendizajeProvider);
      await repo.anotarEleccion(pago, textoEscrito: 'pan');
      await repo.anotarEleccion(pago.copyWith(categoriaId: 'ocio'), textoEscrito: 'pan');
      expect((await repo.correcciones()).single.categoriaId, 'ocio');
    });
  });
}
