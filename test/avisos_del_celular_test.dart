// Qué hace: PRUEBAS de la parte 2D, con un celular "de mentira". Comprueban que los avisos
//           que guarda la parte nativa se recogen y se registran, que no se registran dos
//           veces aunque el celular los entregue de nuevo, que se borran de la espera, y
//           que la pantalla del permiso muestra bien si está activado o no.
//           (La parte en Kotlin que escucha las notificaciones solo se puede probar en un
//           celular de verdad.)
// Lenguaje: Dart (flutter_test + Drift).
import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yupanapay/core/tema/app_tema.dart';
import 'package:yupanapay/datos/base_de_datos/base_de_datos.dart';
import 'package:yupanapay/datos/puente_avisos.dart';
import 'package:yupanapay/datos/repositorio_drift.dart';
import 'package:yupanapay/dominio/calculos.dart';
import 'package:yupanapay/dominio/lectores_mensajes.dart';
import 'package:yupanapay/dominio/modelos.dart';
import 'package:yupanapay/ui/componentes/vigilante_avisos.dart';
import 'package:yupanapay/ui/estado/proveedores.dart';
import 'package:yupanapay/ui/pantallas/permisos_pantalla.dart';

/// Hace de celular: tiene una lista de avisos en espera y un permiso que se puede cambiar.
class _CelularDePrueba implements PuenteAvisos {
  _CelularDePrueba({this.permiso = false, this.sinAhorro = false});

  bool permiso;
  bool sinAhorro;
  int vecesQueAbrioLaApp = 0;
  final enEspera = <AvisoEnEspera>[];
  final _llegadas = StreamController<void>.broadcast();
  int vecesQueAbrioAjustes = 0;

  /// Simula que llega una notificación.
  void llega(AvisoEnEspera aviso) {
    enEspera.add(aviso);
    _llegadas.add(null);
  }

  @override
  Stream<void> get alLlegarAvisos => _llegadas.stream;

  @override
  Future<bool> abrirPagina(PaginaDeGoogle pagina) async => true;

  @override
  Future<void> programarCorreo(bool activo) async {}

  @override
  set alPedirRevision(Future<void> Function()? revisar) {}

  // ── La pregunta "¿En qué fue?" en una notificación ──

  bool notificaciones = true;
  final preguntas = <String, PreguntaDeGasto>{};
  final respuestas = <RespuestaEnNotificacion>[];

  @override
  Future<bool> puedeNotificar() async => notificaciones;
  @override
  Future<void> abrirAjustesDeNotificaciones() async {}
  @override
  Future<bool> pedirPermisoDeNotificar() async => notificaciones;
  @override
  Future<void> mostrarPregunta(PreguntaDeGasto pregunta) async => preguntas[pregunta.id] = pregunta;
  @override
  Future<void> quitarPregunta(String id) async => preguntas.remove(id);
  @override
  Future<List<RespuestaEnNotificacion>> leerRespuestas() async => [...respuestas];
  @override
  Future<void> quitarRespuestas(List<String> ids) async => respuestas.removeWhere((r) => ids.contains(r.id));

  /// Lo último que la app pidió sobre ocultar su contenido en capturas (null = nunca pidió).
  bool? contenidoOculto;

  @override
  Future<void> ocultarContenido(bool activo) async => contenidoOculto = activo;

  @override
  Future<bool> tienePermiso() async => permiso;

  @override
  Future<void> abrirAjustesDelPermiso() async => vecesQueAbrioAjustes++;

  @override
  Future<bool> sinRestriccionDeBateria() async => sinAhorro;

  @override
  Future<void> abrirAjustesDeLaApp() async => vecesQueAbrioLaApp++;

  LecturaDeSms sms = LecturaDeSms.noDisponible;

  /// Lo que la persona responde cuando Android pregunta por el permiso de SMS.
  bool aceptaSms = true;

  @override
  Future<LecturaDeSms> lecturaDeSms() async => sms;

  @override
  Future<bool> pedirPermisoDeSms() async {
    if (aceptaSms) sms = LecturaDeSms.activa;
    return aceptaSms;
  }

  @override
  Future<List<AvisoEnEspera>> leerAvisos() async => [...enEspera];

  @override
  Future<void> quitarAvisos(List<String> ids) async => enEspera.removeWhere((a) => ids.contains(a.id));
}

AvisoEnEspera _yape(String id, String texto, DateTime cuando) => AvisoEnEspera(
      id: id,
      fuente: FuenteAviso.yape,
      titulo: 'Confirmación de Pago',
      texto: texto,
      recibidoEn: cuando,
    );

AvisoEnEspera _sms(String id, String texto, DateTime cuando) =>
    AvisoEnEspera(id: id, fuente: FuenteAviso.bancoNacion, titulo: '20705', texto: texto, recibidoEn: cuando);

const _yapeDeOtro = 'Luis Per* te envió un pago por S/ 5. El cód. de seguridad es: 916';
const _yapeMio = 'Yape! ANA TORRES te envió un pago por S/ 4.00';
const _smsEnviada = 'Efectuaste un(a) Transf. a Contacto en/via  Banca Movil de S/ 4.00 el 15/11/2026 20:57:05. '
    'Si no reconoces la oper. llama al 5192000 Anexo 93120';

void main() {
  group('Recoger los avisos del celular', () {
    late BaseDeDatos bd;
    late _CelularDePrueba celular;
    late ProviderContainer app;
    final noche = DateTime(2026, 11, 15, 20, 57, 20);

    setUp(() {
      bd = BaseDeDatos(NativeDatabase.memory());
      celular = _CelularDePrueba(permiso: true);
      app = ProviderContainer(
        overrides: [
          baseDeDatosProvider.overrideWithValue(bd),
          puenteAvisosProvider.overrideWithValue(celular),
          ajustesInicialesProvider.overrideWithValue(const Ajustes(nombreCompleto: 'Ana Lucía Torres Ruiz')),
        ],
      );
    });
    tearDown(() async {
      app.dispose();
      await bd.close();
    });

    Future<int> recoger() => app.read(accionesAvisosProvider).recogerAvisosDelCelular();
    Future<List<dynamic>> movimientos() => RepositorioDrift(bd).obtenerMovimientos();

    test('sin avisos en espera no pasa nada', () async {
      expect(await recoger(), 0);
      expect(await movimientos(), isEmpty);
    });

    test('si apago Yape, sus avisos se descartan y los del banco se siguen anotando', () async {
      await app.read(ajustesProvider.notifier).cambiarLeerFuente(FuenteAviso.yape, false);
      celular.enEspera.add(_yape('n1', _yapeDeOtro, noche));
      celular.enEspera.add(_sms('sms1', _smsEnviada, noche));
      expect(await recoger(), 1);
      final lista = await RepositorioDrift(bd).obtenerMovimientos();
      expect(lista.single.metodo, MetodoPago.bancoNacion);
      expect(celular.enEspera, isEmpty, reason: 'el aviso apagado también sale de la espera');
      expect(await app.read(registradorAvisosProvider).noEntendidos(), isEmpty);

      // Al volver a encenderlo, los avisos nuevos de Yape se anotan otra vez.
      await app.read(ajustesProvider.notifier).cambiarLeerFuente(FuenteAviso.yape, true);
      celular.enEspera.add(_yape('n2', _yapeDeOtro, noche));
      expect(await recoger(), 1);
    });

    test('el encendido de cada fuente se guarda y empieza en "sí"', () {
      const nuevos = Ajustes();
      expect(nuevos.leerYape, isTrue);
      expect(nuevos.leerBancoNacion, isTrue);
      final guardado = nuevos.copyWith(leerBancoNacion: false).paraGuardar();
      final leidos = Ajustes.desdeGuardado({
        for (final e in guardado.entries)
          if (e.value != null) e.key: e.value!,
      });
      expect(leidos.leerYape, isTrue);
      expect(leidos.leerBancoNacion, isFalse);
      expect(Ajustes.desdeGuardado(const {}).leerYape, isTrue, reason: 'sin nada guardado vale "sí"');
    });

    test('un Yape de otra persona se registra con la hora en que llegó y sale de la espera', () async {
      celular.enEspera.add(_yape('n1', _yapeDeOtro, DateTime(2026, 11, 15, 19, 55)));
      expect(await recoger(), 1);
      final m = (await RepositorioDrift(bd).obtenerMovimientos()).single;
      expect(m.montoCentimos, 500);
      expect(m.fecha, DateTime(2026, 11, 15, 19, 55));
      expect(m.porRevisar, isTrue);
      expect(celular.enEspera, isEmpty);
    });

    test('si el celular entrega el mismo aviso otra vez, no se duplica', () async {
      final aviso = _yape('n1', _yapeMio, noche);
      celular.enEspera.add(aviso);
      await recoger();
      celular.enEspera.add(aviso); // por ejemplo, al reiniciar el celular
      expect(await recoger(), 0);
      expect((await movimientos()).length, 1);
      expect(celular.enEspera, isEmpty);
    });

    test('del banco a mi Yape: dos avisos del celular, un solo movimiento que no cuenta', () async {
      // Llegan en desorden a propósito: se deben procesar del más antiguo al más reciente.
      celular.enEspera.add(_yape('n2', _yapeMio, noche));
      celular.enEspera.add(_sms('sms1', _smsEnviada, DateTime(2026, 11, 15, 20, 57, 6)));
      await recoger();
      final lista = await RepositorioDrift(bd).obtenerMovimientos();
      expect(lista.length, 1);
      expect(lista.single.entreMisCuentas, isTrue);
      expect(totalGastos(lista), 0);
      expect(totalIngresos(lista), 0);
    });

    test('un aviso que no se entiende va a "Mensajes que no entendí" y también sale de la espera', () async {
      celular.enEspera.add(_yape('raro', 'Pago inventado de S/ 12.00 en BODEGA INVENTADA', noche));
      expect(await recoger(), 0);
      expect(await movimientos(), isEmpty);
      expect((await app.read(registradorAvisosProvider).noEntendidos()).single.texto, contains('BODEGA INVENTADA'));
      expect(celular.enEspera, isEmpty);
    });

    test('un aviso sin monto no se guarda en ningún lado, y también sale de la espera', () async {
      celular.enEspera.add(_yape('promo', '¡Yapea y gana premios esta semana!', noche));
      expect(await recoger(), 0);
      expect(await movimientos(), isEmpty);
      expect(await bd.select(bd.avisos).get(), isEmpty);
      expect(celular.enEspera, isEmpty);
    });

    test('lo que manda Kotlin se convierte bien, y lo incompleto se descarta', () {
      final aviso = avisoDesdeMapa({
        'id': 'n1',
        'fuente': 'bancoNacion',
        'titulo': '20705',
        'texto': 'hola',
        'cuando': DateTime(2026, 11, 15, 12).millisecondsSinceEpoch,
      })!;
      expect(aviso.fuente, FuenteAviso.bancoNacion);
      expect(aviso.recibidoEn, DateTime(2026, 11, 15, 12));
      expect(avisoDesdeMapa({'id': 'n1', 'fuente': 'otraApp', 'texto': 'x', 'cuando': 1}), isNull);
      expect(avisoDesdeMapa({'id': '', 'fuente': 'yape', 'texto': 'x', 'cuando': 1}), isNull);
      expect(avisoDesdeMapa('cualquier cosa'), isNull);
    });
  });

  group('En la app', () {
    Future<void> esperar(WidgetTester tester) async {
      for (var i = 0; i < 6; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
        await tester.pump(const Duration(milliseconds: 300));
      }
    }

    Future<BaseDeDatos> montar(
      WidgetTester tester,
      _CelularDePrueba celular,
      Widget pantalla, {
      Ajustes ajustes = const Ajustes(),
      Future<void> Function(BaseDeDatos bd)? antes,
    }) async {
      tester.view.physicalSize = const Size(320, 640) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final bd = BaseDeDatos(NativeDatabase.memory());
      addTearDown(bd.close);
      if (antes != null) await tester.runAsync(() => antes(bd));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            baseDeDatosProvider.overrideWithValue(bd),
            puenteAvisosProvider.overrideWithValue(celular),
            ajustesInicialesProvider.overrideWithValue(ajustes),
          ],
          child: MaterialApp(
            theme: construirTema(Brightness.light, usarNunito: false),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.3)),
              child: VigilanteDeAvisos(child: child!),
            ),
            home: pantalla,
          ),
        ),
      );
      await esperar(tester);
      expect(tester.takeException(), isNull);
      return bd;
    }

    testWidgets('al abrir la app se registra lo que llegó mientras estaba cerrada', (tester) async {
      final celular = _CelularDePrueba(permiso: true)
        ..enEspera.add(_yape('n1', _yapeDeOtro, DateTime(2026, 11, 15, 19, 55)));
      final bd = await montar(tester, celular, const Scaffold());
      final lista = await tester.runAsync(() => RepositorioDrift(bd).obtenerMovimientos());
      expect(lista!.single.montoCentimos, 500);
      expect(celular.enEspera, isEmpty);
    });

    testWidgets('al abrir la app se anotan los pendientes que ya sabe leer y las pantallas se enteran', (tester) async {
      await montar(
        tester,
        _CelularDePrueba(permiso: true),
        Scaffold(
          body: Consumer(
            builder: (context, ref, _) {
              final anotados = ref.watch(movimientosProvider).valueOrNull ?? const <Movimiento>[];
              final pendientes = ref.watch(avisosNoEntendidosProvider).valueOrNull?.length;
              final mios = anotados.where((m) => m.entreMisCuentas).length;
              return Text('anotados ${anotados.length}, míos $mios, pendientes $pendientes');
            },
          ),
        ),
        // El nombre sale de los ajustes: sin él no sabría que esa plata es mía.
        ajustes: const Ajustes(nombreCompleto: 'Ana Lucía Torres Ruiz'),
        antes: (bd) async {
          for (final (i, texto) in [_yapeMio, 'Pago inventado de S/ 12.00 en BODEGA INVENTADA'].indexed) {
            await bd.into(bd.avisos).insert(AvisosCompanion.insert(
                  id: 'viejo$i',
                  textoOriginal: Value(texto),
                  recibidoEn: DateTime(2026, 11, 15, 19, 55),
                  reconocido: false,
                ));
          }
        },
      );
      expect(find.text('anotados 1, míos 1, pendientes 1'), findsOneWidget);
    });

    testWidgets('con la app abierta, un aviso que llega se registra al instante', (tester) async {
      final celular = _CelularDePrueba(permiso: true);
      final bd = await montar(tester, celular, const Scaffold());
      celular.llega(_yape('n1', _yapeDeOtro, DateTime(2026, 11, 15, 19, 55)));
      await esperar(tester);
      final lista = await tester.runAsync(() => RepositorioDrift(bd).obtenerMovimientos());
      expect(lista!.length, 1);
    });

    testWidgets('la pantalla del permiso explica qué lee y ofrece activarlo', (tester) async {
      final celular = _CelularDePrueba();
      await montar(tester, celular, const PermisosPantalla());
      expect(find.text('Desactivado'), findsOneWidget);
      await tester.dragUntilVisible(
        find.textContaining('20705'),
        find.byType(Scrollable).first,
        const Offset(0, -150),
      );
      final boton = find.text('Activar en los ajustes del celular');
      await tester.dragUntilVisible(boton, find.byType(Scrollable).first, const Offset(0, -200));
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.tap(boton);
      await tester.pump();
      expect(celular.vecesQueAbrioAjustes, 1);
    });

    testWidgets('con el permiso dado, la pantalla dice "Activado" y ofrece quitarlo', (tester) async {
      await montar(tester, _CelularDePrueba(permiso: true), const PermisosPantalla());
      expect(find.text('Activado'), findsOneWidget);
      await tester.dragUntilVisible(
        find.text('Quitar el permiso en los ajustes'),
        find.byType(Scrollable).first,
        const Offset(0, -200),
      );
      expect(tester.takeException(), isNull);
    });

    for (final (permiso, activa) in [(false, true), (false, false), (true, true)]) {
      testWidgets('la pregunta ${activa ? 'encendida' : 'apagada'}, ${permiso ? 'con' : 'sin'} el permiso',
          (tester) async {
        tester.view.physicalSize = const Size(320, 5000) * 2;
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        final bd = BaseDeDatos(NativeDatabase.memory());
        addTearDown(bd.close);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              baseDeDatosProvider.overrideWithValue(bd),
              puenteAvisosProvider.overrideWithValue(_CelularDePrueba(permiso: permiso)),
              ajustesInicialesProvider.overrideWithValue(Ajustes(preguntarEnNotificacion: activa)),
            ],
            child: MaterialApp(
              theme: construirTema(Brightness.light, usarNunito: false),
              home: const PermisosPantalla(),
            ),
          ),
        );
        await esperar(tester);
        final interruptor = find.widgetWithText(SwitchListTile, 'Preguntar "¿En qué fue?" tras un pago');
        expect(interruptor, activa ? findsOneWidget : findsNothing);
        // Con el celular bloqueado la app tapa el monto, y solo puede hacerlo con ese permiso.
        expect(find.textContaining('ahí también se verán el monto'), findsNothing);
        expect(find.textContaining('aparecen al desbloquear'), permiso ? findsOneWidget : findsNothing);
        if (activa) {
          await tester.tap(interruptor); // sin el permiso también se puede apagar
          await esperar(tester);
          expect(interruptor, permiso ? findsOneWidget : findsNothing);
        }
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('la versión normal no habla del permiso de SMS', (tester) async {
      await montar(tester, _CelularDePrueba(permiso: true, sinAhorro: true), const PermisosPantalla());
      await tester.dragUntilVisible(
        find.textContaining('no le aplica el ahorro de batería'),
        find.byType(Scrollable).first,
        const Offset(0, -200),
      );
      expect(find.textContaining('SMS del banco:'), findsNothing);
      expect(find.text('Activar los SMS del banco'), findsNothing);
    });

    for (final acepta in [true, false]) {
      testWidgets('el permiso de SMS viene apagado y la persona ${acepta ? 'lo activa' : 'dice que no'}',
          (tester) async {
        final celular = _CelularDePrueba()
          ..sms = LecturaDeSms.apagada
          ..aceptaSms = acepta;
        await montar(tester, celular, const PermisosPantalla());
        final boton = find.text('Activar los SMS del banco');
        await tester.dragUntilVisible(boton, find.byType(Scrollable).first, const Offset(0, -200));
        await tester.ensureVisible(boton);
        await tester.pumpAndSettle();
        await tester.tap(boton);
        await tester.pumpAndSettle();
        expect(boton, acepta ? findsNothing : findsOneWidget);
        expect(find.textContaining('No se activó'), acepta ? findsNothing : findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('con el permiso dado y el ahorro de batería puesto, explica cómo quitarlo', (tester) async {
      final celular = _CelularDePrueba(permiso: true);
      await montar(tester, celular, const PermisosPantalla());
      final boton = find.text('Abrir los ajustes de la app');
      await tester.dragUntilVisible(boton, find.byType(Scrollable).first, const Offset(0, -200));
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.tap(boton);
      await tester.pump();
      expect(celular.vecesQueAbrioLaApp, 1);
    });

    testWidgets('si el celular ya no le aplica el ahorro de batería, no pide nada más', (tester) async {
      await montar(tester, _CelularDePrueba(permiso: true, sinAhorro: true), const PermisosPantalla());
      await tester.dragUntilVisible(
        find.textContaining('no le aplica el ahorro de batería'),
        find.byType(Scrollable).first,
        const Offset(0, -200),
      );
      expect(find.text('Abrir los ajustes de la app'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });
}
