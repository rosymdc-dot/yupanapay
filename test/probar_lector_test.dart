// Qué hace: PRUEBAS de la pantalla "Probar lector de mensajes". Comprueban que al pegar un
//           mensaje conocido muestra los datos leídos, que con uno desconocido avisa que
//           no lo reconoce, y que no se desborda en un celular pequeño con letra grande.
//           También el botón "Registrar", la pantalla "Mensajes que no entendí" y su
//           aviso en Inicio.
// Lenguaje: Dart (flutter_test).
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yupanapay/core/tema/app_tema.dart';
import 'package:yupanapay/datos/base_de_datos/base_de_datos.dart';
import 'package:yupanapay/datos/registrador_avisos.dart';
import 'package:yupanapay/datos/repositorio_drift.dart';
import 'package:yupanapay/ui/estado/proveedores.dart';
import 'package:yupanapay/ui/pantallas/inicio_pantalla.dart';
import 'package:yupanapay/ui/pantallas/mensajes_no_entendidos_pantalla.dart';
import 'package:yupanapay/ui/pantallas/probar_lector_pantalla.dart';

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
  for (var i = 0; i < 6; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    await tester.pump(const Duration(milliseconds: 300));
  }
}

/// Abre una pantalla con una base de datos vacía en memoria. Devuelve la base de datos.
Future<BaseDeDatos> _montar(
  WidgetTester tester, {
  Widget pantalla = const ProbarLectorPantalla(),
  Size tamano = const Size(360, 800),
  double tamanoLetra = 1,
  String nombreCompleto = 'Ana Lucía Torres Ruiz',
  List<String> avisosPrevios = const [],
}) async {
  await tester.runAsync(_cargarLetraReal);
  tester.view.physicalSize = tamano * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final bd = BaseDeDatos(NativeDatabase.memory());
  addTearDown(bd.close);
  await tester.runAsync(() async {
    for (final texto in avisosPrevios) {
      await RegistradorAvisos(bd).procesar(texto: texto, recibidoEn: DateTime.now(), miNombre: nombreCompleto);
    }
  });
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        baseDeDatosProvider.overrideWithValue(bd),
        ajustesInicialesProvider.overrideWithValue(
          Ajustes(nombre: 'Ana', nombreCompleto: nombreCompleto, ayudasVistas: const {'inicio'}),
        ),
      ],
      child: MaterialApp(
        theme: construirTema(Brightness.light, usarNunito: false),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(tamanoLetra)),
          child: child!,
        ),
        home: pantalla,
      ),
    ),
  );
  await _esperar(tester);
  return bd;
}

/// Toca el botón temporal "Registrar" y espera a que termine.
Future<void> _registrar(WidgetTester tester) async {
  final boton = find.text('Registrar como si acabara de llegar');
  await tester.ensureVisible(boton);
  await tester.pump();
  await tester.tap(boton);
  await _esperar(tester);
  expect(tester.takeException(), isNull);
}

Future<void> _leer(WidgetTester tester, String mensaje) async {
  await tester.enterText(find.byType(TextField), mensaje);
  await tester.pump();
  await tester.ensureVisible(find.text('Leer mensaje'));
  await tester.tap(find.text('Leer mensaje'));
  await tester.pump();
  // Baja hasta el final para que también se dibuje el resultado.
  await tester.drag(find.byType(Scrollable).first, const Offset(0, -900));
  await tester.pump();
  expect(tester.takeException(), isNull);
}

void main() {
  const yape = 'Luis Per* te envió un pago por S/ 22.1. El cód. de seguridad es: 556';
  const enviada = 'Efectuaste un(a) Transf. a Contacto en/via  Banca Movil de S/ 53.00 el 08/11/2026 15:30:08. '
      'Si no reconoces la oper. llama al 5192000 Anexo 93120';

  testWidgets('sin texto, el botón de leer está apagado', (tester) async {
    await _montar(tester);
    await tester.tap(find.text('Leer mensaje'));
    await tester.pump();
    expect(find.text('Mensaje reconocido'), findsNothing);
    expect(find.text('No reconozco este mensaje'), findsNothing);
  });

  testWidgets('un Yape recibido muestra monto, persona y código', (tester) async {
    await _montar(tester);
    await _leer(tester, yape);
    expect(find.text('Mensaje reconocido'), findsOneWidget);
    expect(find.text('Ingreso (recibiste dinero)'), findsOneWidget);
    expect(find.text('S/ 22.10'), findsOneWidget);
    expect(find.text('Luis Per*'), findsOneWidget);
    expect(find.text('556'), findsOneWidget);
  });

  testWidgets('una transferencia enviada muestra que es gasto, sin destinatario y con su fecha', (tester) async {
    await _montar(tester);
    await _leer(tester, enviada);
    expect(find.text('Gasto (salió dinero)'), findsOneWidget);
    expect(find.text('S/ 53.00'), findsOneWidget);
    expect(find.text('El mensaje no lo dice'), findsOneWidget);
    expect(find.textContaining('8 de noviembre de 2026'), findsOneWidget);
  });

  testWidgets('un mensaje desconocido avisa que no lo reconoce', (tester) async {
    await _montar(tester);
    await _leer(tester, 'Hola, ¿almorzamos mañana?');
    expect(find.text('No reconozco este mensaje'), findsOneWidget);
    expect(find.text('Mensaje reconocido'), findsNothing);
  });

  testWidgets('no se desborda en un celular pequeño (320) con la letra al 130%', (tester) async {
    await _montar(tester, tamano: const Size(320, 640), tamanoLetra: 1.3);
    expect(tester.takeException(), isNull);
    await _leer(
      tester,
      'Has recibido una transferencia por S/ 24.00 de ANA LUCIA TORRES RUIZ desde BANCO DE CREDITO DEL PERU.',
    );
    expect(find.text('ANA LUCIA TORRES RUIZ'), findsOneWidget);
    expect(find.text('BANCO DE CREDITO DEL PERU'), findsOneWidget);
  });

  group('Botón "Registrar"', () {
    testWidgets('un Yape de otra persona se guarda como movimiento por revisar', (tester) async {
      final bd = await _montar(tester);
      await _leer(tester, yape);
      await _registrar(tester);
      expect(find.textContaining('Se registró como movimiento "por revisar"'), findsOneWidget);
      final guardados = await tester.runAsync(() => RepositorioDrift(bd).obtenerMovimientos());
      expect(guardados!.single.montoCentimos, 2210);
      expect(guardados.single.porRevisar, isTrue);
    });

    testWidgets('una transferencia con mi nombre se guarda como "entre mis cuentas"', (tester) async {
      final bd = await _montar(tester);
      await _leer(
        tester,
        'Has recibido una transferencia por S/ 24.00 de ANA LUCIA TORRES RUIZ desde BANCO DE CREDITO DEL PERU.',
      );
      await _registrar(tester);
      expect(find.textContaining('el nombre del aviso es el tuyo'), findsOneWidget);
      final guardados = await tester.runAsync(() => RepositorioDrift(bd).obtenerMovimientos());
      expect(guardados!.single.entreMisCuentas, isTrue);
    });

    testWidgets('registrar dos veces la misma transferencia enviada no la duplica', (tester) async {
      final bd = await _montar(tester, avisosPrevios: [enviada]);
      await _leer(tester, enviada);
      await _registrar(tester);
      expect(find.textContaining('ya estaba registrado'), findsOneWidget);
      final guardados = await tester.runAsync(() => RepositorioDrift(bd).obtenerMovimientos());
      expect(guardados!.length, 1);
    });

    testWidgets('un mensaje desconocido no crea movimiento y va a "Mensajes que no entendí"', (tester) async {
      final bd = await _montar(tester);
      await _leer(tester, 'Efectuaste un(a) Retiro en/via Cajero de S/ 50.00');
      await _registrar(tester);
      expect(find.textContaining('Quedó guardado en "Mensajes que no entendí"'), findsOneWidget);
      final guardados = await tester.runAsync(() => RepositorioDrift(bd).obtenerMovimientos());
      expect(guardados, isEmpty);
      final pendientes = await tester.runAsync(() => RegistradorAvisos(bd).noEntendidos());
      expect(pendientes!.single.texto, 'Efectuaste un(a) Retiro en/via Cajero de S/ 50.00');
    });

    testWidgets('sin nombre completo guardado, la pantalla recuerda escribirlo', (tester) async {
      await _montar(tester, nombreCompleto: '');
      await _leer(tester, yape);
      expect(find.textContaining('escribe tu nombre completo en Ajustes'), findsOneWidget);
    });
  });

  group('Mensajes que no entendí', () {
    const raro = 'Efectuaste un(a) Retiro en/via Cajero de S/ 50.00';

    testWidgets('sin pendientes, la pantalla lo dice e Inicio no muestra aviso', (tester) async {
      await _montar(tester, pantalla: const MensajesNoEntendidosPantalla());
      expect(find.text('Nada pendiente'), findsOneWidget);
      await _montar(tester, pantalla: const InicioPantalla());
      expect(find.textContaining('que no entendí'), findsNothing);
    });

    testWidgets('Inicio avisa cuántos hay, aunque todavía no haya movimientos', (tester) async {
      await _montar(tester, pantalla: const InicioPantalla(), avisosPrevios: [raro]);
      expect(find.text('Hay 1 mensaje que no entendí'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('la lista muestra el texto y al descartarlo desaparece', (tester) async {
      await _montar(
        tester,
        pantalla: const MensajesNoEntendidosPantalla(),
        avisosPrevios: [raro],
        tamano: const Size(320, 640),
        tamanoLetra: 1.3,
      );
      expect(find.text(raro), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Descartar'));
      await _esperar(tester);
      expect(find.text(raro), findsNothing);
      expect(find.text('Nada pendiente'), findsOneWidget);
    });
  });

  testWidgets('un mensaje pegado con la hora y el título igual se lee, y se avisa', (tester) async {
    final bd = await _montar(tester);
    await _leer(tester, '8:57 p.m.\n\nConfirmación de Pago\n\nYape! ANA TORRES te envió un\npago por S/4.00');
    expect(find.text('Mensaje reconocido'), findsOneWidget);
    expect(find.text('S/ 4.00'), findsOneWidget);
    expect(find.textContaining('traía texto de más'), findsOneWidget);
    await _registrar(tester);
    final guardados = await tester.runAsync(() => RepositorioDrift(bd).obtenerMovimientos());
    expect(guardados!.single.entreMisCuentas, isTrue, reason: 'ANA TORRES es el nombre del dueño en esta prueba');
  });
}
