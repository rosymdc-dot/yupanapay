// Qué hace: PRUEBAS de la pantalla "Probar lector de mensajes". Comprueban que al pegar un
//           mensaje conocido muestra los datos leídos, que con uno desconocido avisa que
//           no lo reconoce, y que no se desborda en un celular pequeño con letra grande.
// Lenguaje: Dart (flutter_test).
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yupanapay/core/tema/app_tema.dart';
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

Future<void> _montar(WidgetTester tester, {Size tamano = const Size(360, 800), double tamanoLetra = 1}) async {
  await tester.runAsync(_cargarLetraReal);
  tester.view.physicalSize = tamano * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: construirTema(Brightness.light, usarNunito: false),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(tamanoLetra)),
        child: child!,
      ),
      home: const ProbarLectorPantalla(),
    ),
  );
  await tester.pump();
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
}
