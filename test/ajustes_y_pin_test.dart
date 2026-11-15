// Qué hace: PRUEBAS de los ajustes guardados y del PIN. Comprueban que el nombre y demás
//           ajustes sobreviven al cerrar la app, que la bienvenida solo sale la primera
//           vez, que el PIN nunca se guarda en claro, que la pantalla de bloqueo solo
//           abre con el PIN correcto o la huella, y que el PIN olvidado se puede quitar
//           con el bloqueo del celular.
// Lenguaje: Dart (flutter_test).
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yupanapay/core/tema/app_tema.dart';
import 'package:yupanapay/datos/base_de_datos/base_de_datos.dart';
import 'package:yupanapay/datos/repositorio_preferencias.dart';
import 'package:yupanapay/datos/servicio_biometria.dart';
import 'package:yupanapay/dominio/modelos.dart';
import 'package:yupanapay/dominio/seguridad.dart';
import 'package:yupanapay/ui/estado/proveedores.dart';
import 'package:yupanapay/ui/navegacion/rutas.dart';
import 'package:yupanapay/ui/pantallas/bloqueo_pantalla.dart';

/// Celular de mentira para las pruebas: se le dice qué responder.
class _CelularDePrueba implements ServicioBiometria {
  _CelularDePrueba({this.hayHuella = true, this.hayBloqueo = true, this.huellaCorrecta = true, this.bloqueoCorrecto = true});

  final bool hayHuella;
  final bool hayBloqueo;
  bool huellaCorrecta;
  bool bloqueoCorrecto;
  int vecesHuella = 0;
  int vecesBloqueo = 0;

  @override
  Future<bool> hayHuellaRegistrada() async => hayHuella;
  @override
  Future<bool> hayBloqueoDelCelular() async => hayBloqueo;
  @override
  Future<bool> pedirHuella(String motivo) async {
    vecesHuella++;
    return huellaCorrecta;
  }

  @override
  Future<bool> pedirBloqueoDelCelular(String motivo) async {
    vecesBloqueo++;
    return bloqueoCorrecto;
  }
}

void main() {
  group('PIN', () {
    test('la huella es estable, depende de la sal y no contiene el PIN', () {
      final sal = crearSal();
      final huella = calcularHuellaPin('1234', sal);
      expect(calcularHuellaPin('1234', sal), huella);
      expect(calcularHuellaPin('1235', sal), isNot(huella));
      expect(calcularHuellaPin('1234', crearSal()), isNot(huella));
      expect(huella.contains('1234'), isFalse);
      expect(comprobarPin((pin: '1234', sal: sal, huella: huella)), isTrue);
      expect(comprobarPin((pin: '4321', sal: sal, huella: huella)), isFalse);
    });

    test('coincide con un valor conocido de PBKDF2-HMAC-SHA256', () {
      // Valor calculado aparte con Python, para confirmar que el cálculo es el estándar:
      // hashlib.pbkdf2_hmac('sha256', b'1234', bytes(16), 30000, 32)
      const salDeCeros = 'AAAAAAAAAAAAAAAAAAAAAA==';
      expect(calcularHuellaPin('1234', salDeCeros), _esperadoPython);
    });

    test('valida el PIN nuevo con mensajes claros', () {
      expect(validarPinNuevo('123', '123'), contains('al menos'));
      expect(validarPinNuevo('1234', '1235'), contains('no son iguales'));
      expect(validarPinNuevo('12a4', '12a4'), contains('solo puede tener números'));
      expect(validarPinNuevo('1234', '1234'), isNull);
      expect(validarPinNuevo('123456', '123456'), isNull);
    });
  });

  group('Ajustes guardados', () {
    late BaseDeDatos bd;
    late ProviderContainer contenedor;

    setUp(() {
      bd = BaseDeDatos(NativeDatabase.memory());
      contenedor = ProviderContainer(overrides: [baseDeDatosProvider.overrideWithValue(bd)]);
    });
    tearDown(() async {
      contenedor.dispose();
      await bd.close();
    });

    /// Imita cerrar y volver a abrir la app: lee todo de la base de datos otra vez.
    Future<Ajustes> reabrir() async => Ajustes.desdeGuardado(await RepositorioPreferencias(bd).leerTodo());

    test('una app recién instalada muestra la bienvenida y no tiene PIN', () async {
      final ajustes = await reabrir();
      expect(ajustes.bienvenidaCompletada, isFalse);
      expect(ajustes.tienePin, isFalse);
      expect(ajustes.nombre, '');
      expect(ajustes.bancos, {'Banco de la Nación', 'Cuenta DNI'});
    });

    test('nombre, modo oscuro, datos iniciales y ayudas sobreviven al cerrar', () async {
      final n = contenedor.read(ajustesProvider.notifier);
      n.cambiarNombre('  Ismael ');
      n.cambiarModoOscuro(true);
      n.guardarDatosIniciales(
        moneda: Moneda.dolares,
        ingresoMensualCentimos: 157000,
        diaPago: 30,
        bancos: {'Banco de la Nación', 'Yape'},
      );
      n.marcarAyudaVista('inicio');
      await n.marcarBienvenidaCompletada();

      final ajustes = await reabrir();
      expect(ajustes.nombre, 'Ismael');
      expect(ajustes.modoOscuro, isTrue);
      expect(ajustes.moneda, Moneda.dolares);
      expect(ajustes.ingresoMensualCentimos, 157000);
      expect(ajustes.diaPago, 30);
      expect(ajustes.bancos, {'Banco de la Nación', 'Yape'});
      expect(ajustes.ayudasVistas, {'inicio'});
      expect(ajustes.bienvenidaCompletada, isTrue);
    });

    test('lo que se quiere guardar cada mes se recuerda y no se pierde al quitar el PIN', () async {
      final n = contenedor.read(ajustesProvider.notifier);
      await n.cambiarApartarAlMes(20000);
      expect((await reabrir()).apartarAlMesCentimos, 20000);
      await n.definirPin('2580');
      await n.quitarPin();
      expect((await reabrir()).apartarAlMesCentimos, 20000);
      await n.cambiarApartarAlMes(0);
      expect((await reabrir()).apartarAlMesCentimos, 0);
    });

    test('se puede dejar sin ningún banco y eso también se recuerda', () async {
      final n = contenedor.read(ajustesProvider.notifier);
      n.guardarDatosIniciales(moneda: Moneda.soles, bancos: {});
      await n.marcarBienvenidaCompletada();
      expect((await reabrir()).bancos, isEmpty);
    });

    test('la entrada con huella se recuerda y se apaga al quitar el PIN', () async {
      final n = contenedor.read(ajustesProvider.notifier);
      await n.definirPin('2580');
      await n.cambiarUsarHuella(true);
      expect((await reabrir()).usarHuella, isTrue);
      await n.definirPin('1379'); // cambiar el PIN no apaga la huella
      expect((await reabrir()).usarHuella, isTrue);
      await n.quitarPin();
      expect((await reabrir()).usarHuella, isFalse);
    });

    test('crear, comprobar, cambiar y quitar el PIN; nunca se guarda en claro', () async {
      final n = contenedor.read(ajustesProvider.notifier);
      await n.definirPin('2580');
      expect(contenedor.read(ajustesProvider).tienePin, isTrue);
      expect(await n.verificarPin('2580'), isTrue);
      expect(await n.verificarPin('0000'), isFalse);

      final guardado = await RepositorioPreferencias(bd).leerTodo();
      expect(guardado.values.any((v) => v.contains('2580')), isFalse);
      expect((await reabrir()).tienePin, isTrue);

      await n.definirPin('1379');
      expect(await n.verificarPin('2580'), isFalse);
      expect(await n.verificarPin('1379'), isTrue);

      await n.quitarPin();
      expect(contenedor.read(ajustesProvider).tienePin, isFalse);
      expect((await reabrir()).tienePin, isFalse);
    });

    test('la app abre en la bienvenida solo la primera vez', () {
      final primera = crearEnrutador(mostrarBienvenida: true);
      final despues = crearEnrutador(mostrarBienvenida: false);
      expect(primera.routeInformationProvider.value.uri.path, '/bienvenida');
      expect(despues.routeInformationProvider.value.uri.path, '/');
      primera.dispose();
      despues.dispose();
    });
  });

  group('Pantalla de bloqueo', () {
    Future<void> montar(WidgetTester tester, Ajustes ajustes, BaseDeDatos bd, {ServicioBiometria? celular}) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            baseDeDatosProvider.overrideWithValue(bd),
            ajustesInicialesProvider.overrideWithValue(ajustes),
            servicioBiometriaProvider.overrideWithValue(celular ?? _CelularDePrueba(hayHuella: false)),
          ],
          child: MaterialApp(
            theme: construirTema(Brightness.light, usarNunito: false),
            locale: const Locale('es'),
            supportedLocales: const [Locale('es')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            // Igual que en la app real: la puerta va por encima del navegador.
            builder: (context, child) => PuertaDeBloqueo(child: child!),
            home: const Scaffold(body: Center(child: Text('CONTENIDO DE LA APP'))),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
    }

    Ajustes conPin(String pin, {bool usarHuella = false}) {
      final sal = crearSal();
      return Ajustes(nombre: 'Ana', pinSal: sal, pinHuella: calcularHuellaPin(pin, sal), usarHuella: usarHuella);
    }

    Future<void> escribir(WidgetTester tester, String pin) async {
      for (final numero in pin.split('')) {
        await tester.tap(find.text(numero));
        await tester.pump();
      }
      await tester.tap(find.bySemanticsLabel('Entrar'));
      // La comprobación corre en segundo plano; se le da tiempo real para terminar.
      for (var i = 0; i < 40; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pump();
      }
    }

    testWidgets('sin PIN, la app se ve directamente', (tester) async {
      final bd = BaseDeDatos(NativeDatabase.memory());
      addTearDown(bd.close);
      await montar(tester, const Ajustes(nombre: 'Ana'), bd);
      expect(find.text('CONTENIDO DE LA APP'), findsOneWidget);
      expect(find.text('Escribe tu PIN para entrar'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('con PIN, tapa la app y solo abre con el PIN correcto', (tester) async {
      final bd = BaseDeDatos(NativeDatabase.memory());
      addTearDown(bd.close);
      final sal = crearSal();
      final ajustes = Ajustes(nombre: 'Ana', pinSal: sal, pinHuella: calcularHuellaPin('2580', sal));
      await montar(tester, ajustes, bd);

      expect(find.text('¡Hola, Ana!'), findsOneWidget);
      expect(find.text('Escribe tu PIN para entrar'), findsOneWidget);
      expect(find.text('CONTENIDO DE LA APP'), findsNothing);
      expect(tester.takeException(), isNull);

      await escribir(tester, '1111');
      expect(find.text('Ese no es tu PIN. Inténtalo otra vez.'), findsOneWidget);
      expect(find.text('CONTENIDO DE LA APP'), findsNothing);

      await escribir(tester, '2580');
      expect(find.text('CONTENIDO DE LA APP'), findsOneWidget);
      expect(find.text('Escribe tu PIN para entrar'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('con huella activada, pide la huella al aparecer y abre si es correcta', (tester) async {
      final bd = BaseDeDatos(NativeDatabase.memory());
      addTearDown(bd.close);
      final celular = _CelularDePrueba();
      await montar(tester, conPin('2580', usarHuella: true), bd, celular: celular);
      await tester.pump();
      expect(celular.vecesHuella, 1);
      expect(find.text('CONTENIDO DE LA APP'), findsOneWidget);
    });

    testWidgets('si la huella falla, la app sigue cerrada y el PIN sigue funcionando', (tester) async {
      final bd = BaseDeDatos(NativeDatabase.memory());
      addTearDown(bd.close);
      final celular = _CelularDePrueba(huellaCorrecta: false);
      await montar(tester, conPin('2580', usarHuella: true), bd, celular: celular);
      await tester.pump();
      expect(celular.vecesHuella, 1);
      expect(find.text('CONTENIDO DE LA APP'), findsNothing);
      expect(find.text('Pon tu huella o escribe tu PIN'), findsOneWidget);
      expect(find.text('Entrar con mi huella'), findsOneWidget);

      await escribir(tester, '2580');
      expect(find.text('CONTENIDO DE LA APP'), findsOneWidget);
    });

    testWidgets('sin huella activada, nunca se pide la huella', (tester) async {
      final bd = BaseDeDatos(NativeDatabase.memory());
      addTearDown(bd.close);
      final celular = _CelularDePrueba();
      await montar(tester, conPin('2580'), bd, celular: celular);
      await tester.pump();
      expect(celular.vecesHuella, 0);
      expect(find.text('Entrar con mi huella'), findsNothing);
      expect(find.text('CONTENIDO DE LA APP'), findsNothing);
    });

    testWidgets('PIN olvidado: se quita solo si el bloqueo del celular confirma a la persona', (tester) async {
      final bd = BaseDeDatos(NativeDatabase.memory());
      addTearDown(bd.close);
      final celular = _CelularDePrueba(bloqueoCorrecto: false);
      await montar(tester, conPin('2580'), bd, celular: celular);

      await tester.tap(find.text('¿Olvidaste tu PIN?'));
      await tester.pump();
      await tester.pump();
      final boton = find.text('Quitar el PIN con el bloqueo de mi celular');
      expect(boton, findsOneWidget);

      // Si alguien cancela o falla el bloqueo del celular, nada cambia.
      await tester.ensureVisible(boton);
      await tester.tap(boton);
      await tester.pump();
      await tester.pump();
      expect(celular.vecesBloqueo, 1);
      expect(find.text('CONTENIDO DE LA APP'), findsNothing);

      // Con el bloqueo del celular correcto, el PIN se quita y la app se abre.
      celular.bloqueoCorrecto = true;
      await tester.tap(boton);
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pump();
      }
      expect(celular.vecesBloqueo, 2);
      expect(find.text('CONTENIDO DE LA APP'), findsOneWidget);
      final guardado = Ajustes.desdeGuardado(await tester.runAsync(() => RepositorioPreferencias(bd).leerTodo()) ?? {});
      expect(guardado.tienePin, isFalse);
      expect(guardado.usarHuella, isFalse);
      expect(guardado.nombre, 'Ana');
    });

    testWidgets('PIN olvidado en un celular sin bloqueo de pantalla: se explica y no se ofrece quitarlo', (tester) async {
      final bd = BaseDeDatos(NativeDatabase.memory());
      addTearDown(bd.close);
      await montar(tester, conPin('2580'), bd, celular: _CelularDePrueba(hayHuella: false, hayBloqueo: false));
      await tester.tap(find.text('¿Olvidaste tu PIN?'));
      await tester.pump();
      await tester.pump();
      expect(find.text('Quitar el PIN con el bloqueo de mi celular'), findsNothing);
      expect(find.textContaining('no tiene un'), findsOneWidget);
    });
  });
}

const _esperadoPython = 'KB+z5QG31JmiWnp1ccTNFRcdbabeSmh6g+Oca1GcCKo=';
