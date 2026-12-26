// Qué hace: PRUEBAS de revisar el correo con la app cerrada y de la pantalla guiada. Comprueban
//           que lo anotado sin pantalla queda guardado una sola vez, que un pago se anota sin
//           tocar Gmail si esa revisión está apagada, que la tarea se enciende y se apaga cuando
//           toca, y que los botones abren la página correcta de Google.
//           (Que Android despierte la app solo se puede probar en un celular.)
// Lenguaje: Dart (flutter_test + Drift).
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yupanapay/core/tema/app_tema.dart';
import 'package:yupanapay/datos/base_de_datos/base_de_datos.dart';
import 'package:yupanapay/datos/cliente_correo.dart';
import 'package:yupanapay/datos/puente_avisos.dart';
import 'package:yupanapay/datos/repositorio_preferencias.dart';
import 'package:yupanapay/dominio/lectores_mensajes.dart';
import 'package:yupanapay/segundo_plano.dart';
import 'package:yupanapay/ui/estado/proveedores.dart';
import 'package:yupanapay/ui/estado/proveedores_ciclo.dart';
import 'package:yupanapay/ui/pantallas/correo_pantalla.dart';

class _Puente extends Fake implements PuenteAvisos {
  final programado = <bool>[];
  final paginas = <PaginaDeGoogle>[];
  final espera = <AvisoEnEspera>[];
  final respuestas = <RespuestaEnNotificacion>[];
  final barra = <String, PreguntaDeGasto>{};
  bool permiso = false;

  @override
  Future<bool> tienePermiso() async => permiso;
  @override
  Future<void> programarCorreo(bool activo) async => programado.add(activo);
  @override
  Future<bool> abrirPagina(PaginaDeGoogle pagina) async {
    paginas.add(pagina);
    return true;
  }

  @override
  Future<bool> sinRestriccionDeBateria() async => false;
  @override
  Future<List<AvisoEnEspera>> leerAvisos() async => [...espera];
  @override
  Future<void> quitarAvisos(List<String> ids) async => espera.removeWhere((a) => ids.contains(a.id));
  @override
  Future<List<RespuestaEnNotificacion>> leerRespuestas() async => [...respuestas];
  @override
  Future<void> quitarRespuestas(List<String> ids) async => respuestas.removeWhere((r) => ids.contains(r.id));
  @override
  Future<bool> puedeNotificar() async => true;
  @override
  Future<void> mostrarPregunta(PreguntaDeGasto pregunta) async => barra[pregunta.id] = pregunta;
  @override
  Future<void> quitarPregunta(String id) async => barra.remove(id);
}

class _Gmail implements ClienteCorreo {
  bool rechaza = false;
  int veces = 0;

  @override
  Future<void> probar({required String usuario, required String clave}) async {}
  @override
  Future<T> conBuzon<T>({
    required String usuario,
    required String clave,
    required Future<T> Function(BuzonDeCorreo buzon) tarea,
  }) {
    veces++;
    if (rechaza) throw const ErrorDeCorreo(FallaDeCorreo.claveIncorrecta);
    return tarea(_BuzonVacio());
  }
}

class _BuzonVacio extends Fake implements BuzonDeCorreo {
  @override
  String get nombre => 'Todos';
  @override
  int get validez => 1;
  @override
  Future<List<int>> buscar(String criterio) async => const [];
}

class _Clave implements AlmacenClaveCorreo {
  String? clave = 'abcdefghijklmnop';
  @override
  Future<String?> leer() async => clave;
  @override
  Future<void> guardar(String nueva) async => clave = nueva;
  @override
  Future<void> borrar() async => clave = null;
}

void main() {
  late BaseDeDatos bd;
  late _Puente puente;
  late _Gmail gmail;
  List<Override> correo() => [
        clienteCorreoProvider.overrideWithValue(gmail),
        almacenClaveCorreoProvider.overrideWithValue(_Clave()),
      ];
  setUp(() {
    bd = BaseDeDatos(NativeDatabase.memory());
    puente = _Puente();
    gmail = _Gmail();
  });
  tearDown(() => bd.close());

  Future<Ajustes> guardados() async => Ajustes.desdeGuardado(await RepositorioPreferencias(bd).leerTodo());
  Future<void> conCorreoActivo() => RepositorioPreferencias(bd).guardar(
        const Ajustes(correoUsuario: 'ejemplo@gmail.com', correoConAppCerrada: true, nombre: 'Prueba').paraGuardar(),
      );

  test('con la app cerrada anota lo que esperaba, una sola vez, y deja dicho cuándo revisó', () async {
    await conCorreoActivo();
    final aviso = AvisoEnEspera(
      id: 'a1',
      fuente: FuenteAviso.yape,
      titulo: '',
      texto: 'Luis Per* te envió un pago por S/ 22.1. El cód. de seguridad es: 556',
      recibidoEn: DateTime(2026, 12, 20, 10),
    );
    puente.espera.add(aviso);
    await revisarCon(bd, puente, mas: correo());
    expect(puente.espera, isEmpty);
    puente.espera.add(aviso); // como si se hubiera cortado antes de quitarlo
    await revisarCon(bd, puente, mas: correo());
    expect(await bd.select(bd.movimientos).get(), hasLength(1));
    expect(gmail.veces, 2);
    expect((await guardados()).correoRevisadoMs, greaterThan(0));
    expect((await guardados()).nombre, 'Prueba'); // lo demás no se toca
  });

  AvisoEnEspera unYape() => AvisoEnEspera(
        id: 'y1',
        fuente: FuenteAviso.yape,
        titulo: '',
        texto: 'Luis Per* te envió un pago por S/ 22.1. El cód. de seguridad es: 556',
        recibidoEn: DateTime(2026, 12, 20, 10),
      );

  for (final (caso, ajustes) in [
    ('sin correo', const Ajustes()),
    ('con el interruptor apagado', const Ajustes(correoUsuario: 'ejemplo@gmail.com')),
    (
      'con la contraseña rechazada',
      const Ajustes(correoUsuario: 'ejemplo@gmail.com', correoConAppCerrada: true, correoClaveRechazada: true)
    ),
  ]) {
    test('$caso, un Yape con la app cerrada se anota igual y no se entra a Gmail', () async {
      await RepositorioPreferencias(bd).guardar(ajustes.paraGuardar());
      puente.espera.add(unYape());
      await revisarCon(bd, puente, mas: correo());
      expect(await bd.select(bd.movimientos).get(), hasLength(1));
      expect(puente.espera, isEmpty);
      expect(gmail.veces, 0);
    });
  }

  test('responder un botón con la app cerrada se anota y no entra a Gmail si está apagado', () async {
    await RepositorioPreferencias(bd).guardar(const Ajustes(correoUsuario: 'ejemplo@gmail.com').paraGuardar());
    puente.espera.add(unYape());
    await revisarCon(bd, puente, mas: correo());
    final pago = (await bd.select(bd.movimientos).get()).single;
    expect(pago.porRevisar, isTrue);
    puente.respuestas.add(
      RespuestaEnNotificacion(id: 'r1', movimientoId: pago.id, categoriaId: 'otros_ingresos'),
    );
    await revisarCon(bd, puente, mas: correo());
    expect((await bd.select(bd.movimientos).get()).single.porRevisar, isFalse);
    expect(puente.respuestas, isEmpty);
    expect(gmail.veces, 0);
  });

  test('con la app cerrada: pregunta por el SMS, anota lo escrito, lo confirma y deja corregir', () async {
    await RepositorioPreferencias(bd).guardar(const Ajustes(preguntarEnNotificacion: true).paraGuardar());
    final ahora = DateTime.now();
    String n(int valor) => '$valor'.padLeft(2, '0');
    puente.espera.add(AvisoEnEspera(
      id: 's1',
      fuente: FuenteAviso.bancoNacion,
      titulo: '20705',
      texto: 'Efectuaste un(a) Transf. a Contacto en/via  Banca Movil de S/ 12.50 el '
          '${n(ahora.day)}/${n(ahora.month)}/${ahora.year} ${n(ahora.hour)}:${n(ahora.minute)}:${n(ahora.second)}. '
          'Si no reconoces la oper. llama al 5192000 Anexo 93120',
      recibidoEn: ahora,
    ));
    await revisarCon(bd, puente, mas: correo());
    final id = (await bd.select(bd.movimientos).get()).single.id;
    expect(puente.barra[id]!.titulo, '¿En qué fue?');

    puente.respuestas.add(RespuestaEnNotificacion(id: 'r1', movimientoId: id, texto: '18.50 almuerzo'));
    await revisarCon(bd, puente, mas: correo());
    expect(puente.barra[id]!.titulo, 'Anotado en Comida');
    expect(puente.barra[id]!.confirmacion, isTrue);
    expect((await bd.select(bd.movimientos).get()).single.montoCentimos, 1850);

    puente.respuestas.add(RespuestaEnNotificacion(id: 'r2', movimientoId: id, corregir: true));
    await revisarCon(bd, puente, mas: correo());
    expect(puente.barra[id]!.titulo, '¿En qué fue?');
    expect(puente.barra[id]!.botones.map((b) => b.id), isNot(contains('comida')));
    expect(puente.respuestas, isEmpty);
    expect(gmail.veces, 0);
  });

  test('avisa que no hay nada que anotar solo si Yape y el banco están apagados', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    const canal = MethodChannel('pe.yupanapay/avisos');
    final pedidos = <String>[];
    final mensajero = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    mensajero.setMockMethodCallHandler(canal, (llamada) async {
      pedidos.add(llamada.method);
      return null;
    });
    addTearDown(() => mensajero.setMockMethodCallHandler(canal, null));
    await RepositorioPreferencias(bd).guardar(const Ajustes(leerYape: false).paraGuardar());
    await revisarCon(bd, puente, mas: correo());
    expect(pedidos, isEmpty);
    await RepositorioPreferencias(bd).guardar(const Ajustes(leerYape: false, leerBancoNacion: false).paraGuardar());
    await revisarCon(bd, puente, mas: correo());
    expect(pedidos, ['nadaQueAnotar']);
  });

  for (final permiso in [true, false]) {
    testWidgets('${permiso ? 'con' : 'sin'} el acceso a notificaciones, la pantalla dice cada cuánto revisa',
        (tester) async {
      tester.view.physicalSize = const Size(320, 4000) * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      puente.permiso = permiso;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            baseDeDatosProvider.overrideWithValue(bd),
            puenteAvisosProvider.overrideWithValue(puente),
            ajustesInicialesProvider.overrideWithValue(
              const Ajustes(correoUsuario: 'ejemplo@gmail.com', correoConAppCerrada: true),
            ),
            ...correo(),
          ],
          child: MaterialApp(theme: construirTema(Brightness.light, usarNunito: false), home: const CorreoPantalla()),
        ),
      );
      await tester.pumpAndSettle();
      final cadaMinuto = find.textContaining('con la pantalla encendida revisa cada minuto');
      expect(cadaMinuto, permiso ? findsOneWidget : findsNothing);
      expect(find.textContaining('el permiso "acceso a notificaciones"'), permiso ? findsNothing : findsOneWidget);
      expect(find.text('Ver el permiso'), permiso ? findsNothing : findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  test('lo pedido en segundo plano no espera: el correo del pago acaba de llegar', () async {
    await conCorreoActivo();
    final estado = ProviderContainer(
      overrides: [
        baseDeDatosProvider.overrideWithValue(bd),
        puenteAvisosProvider.overrideWithValue(puente),
        ajustesInicialesProvider.overrideWithValue(await guardados()),
        ...correo(),
      ],
    );
    addTearDown(estado.dispose);
    final acciones = estado.read(accionesAvisosProvider);
    await acciones.recogerCorreos(); // como al abrir la app
    await acciones.recogerCorreos(); // volver a ella enseguida no insiste
    expect(gmail.veces, 1);
    await acciones.revisarTodo(); // con la app atrás, llega un aviso: se lee ya
    expect(gmail.veces, 2);
  });

  test('volver a la app unos minutos después de pagar lee el correo otra vez', () async {
    await conCorreoActivo();
    var ahora = DateTime(2026, 12, 23, 21, 32, 30);
    final estado = ProviderContainer(
      overrides: [
        baseDeDatosProvider.overrideWithValue(bd),
        puenteAvisosProvider.overrideWithValue(puente),
        ajustesInicialesProvider.overrideWithValue(await guardados()),
        relojProvider.overrideWithValue(() => ahora),
        ...correo(),
      ],
    );
    addTearDown(estado.dispose);
    final acciones = estado.read(accionesAvisosProvider);
    await acciones.recogerCorreos(); // antes de pagar
    ahora = ahora.add(const Duration(seconds: 10));
    await acciones.recogerCorreos(); // ir y volver enseguida no insiste
    expect(gmail.veces, 1);
    ahora = ahora.add(const Duration(minutes: 4));
    await acciones.recogerCorreos(); // ya pagó y abre la app para verlo
    expect(gmail.veces, 2);
  });

  test('si Gmail rechaza la contraseña, la tarea se apaga y no se insiste', () async {
    await conCorreoActivo();
    gmail.rechaza = true;
    await revisarCon(bd, puente, mas: correo());
    expect(puente.programado, [false]);
    await revisarCon(bd, puente, mas: correo());
    expect(gmail.veces, 1);
  });

  testWidgets('los botones abren Google; el interruptor y desconectar mandan en la tarea', (tester) async {
    tester.view.physicalSize = const Size(320, 4000) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    Future<void> esperar() async {
      for (var i = 0; i < 6; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pump(const Duration(milliseconds: 300));
      }
    }

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          baseDeDatosProvider.overrideWithValue(bd),
          puenteAvisosProvider.overrideWithValue(puente),
          ...correo(),
        ],
        child: MaterialApp(
          theme: construirTema(Brightness.light, usarNunito: false),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.3)),
            child: child!,
          ),
          home: const CorreoPantalla(),
        ),
      ),
    );
    await esperar();
    await tester.tap(find.text('Abrir verificación'));
    await tester.tap(find.text('Abrir contraseñas de Google'));
    await esperar();
    expect(puente.paginas, [PaginaDeGoogle.verificacionEnDosPasos, PaginaDeGoogle.contrasenasDeAplicacion]);

    await tester.enterText(find.byType(TextField).at(0), 'ejemplo@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'abcd efgh ijkl mnop');
    await tester.pump();
    await tester.tap(find.text('Conectar'));
    await esperar();
    expect(puente.programado, isEmpty); // apagado hasta que la persona lo encienda
    await tester.tap(find.text('Revisar con la app cerrada'));
    await esperar();
    expect(puente.programado, [true]);
    await tester.dragUntilVisible(find.text('Desconectar'), find.byType(Scrollable).first, const Offset(0, -200));
    await tester.pump();
    await tester.tap(find.text('Desconectar'));
    await esperar();
    expect(puente.programado, [true, false]);
    expect(tester.takeException(), isNull);
  });
}
