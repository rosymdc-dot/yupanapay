// Qué hace: PRUEBAS de la pregunta "¿En qué fue?" en una notificación (tarea 22), con un
//           celular "de mentira": cuándo se pregunta y cuándo no, que no se pregunte dos veces,
//           que la respuesta tocada en la notificación se anote y enseñe a la app, y que la
//           confirmación diga cuánto queda y deje corregir.
//           (La notificación de verdad, en Kotlin, solo se puede probar en un celular.)
// Lenguaje: Dart (flutter_test + Drift).
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart' show MaterialApp, Scaffold, SingleChildScrollView;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yupanapay/datos/base_de_datos/base_de_datos.dart';
import 'package:yupanapay/datos/cliente_correo.dart';
import 'package:yupanapay/datos/puente_avisos.dart';
import 'package:yupanapay/datos/registrador_avisos.dart';
import 'package:yupanapay/datos/repositorio_ciclo.dart';
import 'package:yupanapay/datos/repositorio_drift.dart';
import 'package:yupanapay/dominio/ciclo.dart';
import 'package:yupanapay/dominio/lectores_mensajes.dart';
import 'package:yupanapay/dominio/modelos.dart';
import 'package:yupanapay/ui/componentes/tarjeta_copia.dart';
import 'package:yupanapay/ui/estado/proveedores.dart';
import 'package:yupanapay/ui/estado/proveedores_ciclo.dart';
import 'package:yupanapay/ui/estado/proveedores_preguntas.dart';

class _Celular extends Fake implements PuenteAvisos {
  bool notificaciones = true;

  /// Como si la confirmación no se pudiera armar.
  bool fallaAlMostrar = false;
  final espera = <AvisoEnEspera>[];

  /// Lo que hay ahora en la barra, y todo lo que se mostró alguna vez (aunque ya no esté).
  final preguntas = <String, PreguntaDeGasto>{};
  final mostradas = <PreguntaDeGasto>[];
  final respuestas = <RespuestaEnNotificacion>[];

  @override
  Future<bool> puedeNotificar() async => notificaciones;
  @override
  Future<bool> pedirPermisoDeNotificar() async => notificaciones;
  @override
  Future<void> mostrarPregunta(PreguntaDeGasto pregunta) async {
    if (fallaAlMostrar) throw StateError('inventado');
    preguntas[pregunta.id] = pregunta;
    mostradas.add(pregunta);
  }

  @override
  Future<void> quitarPregunta(String id) async => preguntas.remove(id);
  @override
  Future<List<RespuestaEnNotificacion>> leerRespuestas() async => [...respuestas];
  @override
  Future<void> quitarRespuestas(List<String> ids) async => respuestas.removeWhere((r) => ids.contains(r.id));
  @override
  Future<void> programarCorreo(bool activo) async {}
  @override
  Future<List<AvisoEnEspera>> leerAvisos() async => [...espera];
  @override
  Future<void> quitarAvisos(List<String> ids) async => espera.removeWhere((a) => ids.contains(a.id));
}

/// Un Gmail que entrega un correo y se corta al pedir la segunda tanda.
class _GmailQueSeCorta extends Fake implements ClienteCorreo, BuzonDeCorreo {
  _GmailQueSeCorta(this.correo);
  final CorreoRecibido correo;

  @override
  Future<T> conBuzon<T>({
    required String usuario,
    required String clave,
    required Future<T> Function(BuzonDeCorreo buzon) tarea,
  }) =>
      tarea(this);
  @override
  String get nombre => 'Todos';
  @override
  int get validez => 1;
  @override
  Future<List<int>> buscar(String criterio) async => [for (var uid = 1; uid <= correosPorTanda + 1; uid++) uid];
  @override
  Future<List<({int? uid, int? peso})>> pesos(List<int> uids) async => [for (final uid in uids) (uid: uid, peso: 900)];
  @override
  Future<List<CorreoRecibido>> bajar(List<int> uids) async =>
      uids.contains(1) ? [correo] : throw const ErrorDeCorreo(FallaDeCorreo.sinConexion);
}

class _Clave extends Fake implements AlmacenClaveCorreo {
  @override
  Future<String?> leer() async => 'abcdefghijklmnop';
}

void main() {
  late BaseDeDatos bd;
  late _Celular celular;
  late ProviderContainer app;
  // Mediodía en Lima (17:00 en UTC): fuera de las horas de silencio.
  final mediodia = DateTime.utc(2026, 12, 20, 17);

  setUp(() {
    bd = BaseDeDatos(NativeDatabase.memory());
    celular = _Celular();
    app = ProviderContainer(
      overrides: [
        baseDeDatosProvider.overrideWithValue(bd),
        puenteAvisosProvider.overrideWithValue(celular),
        ajustesInicialesProvider.overrideWithValue(const Ajustes(preguntarEnNotificacion: true)),
        relojProvider.overrideWithValue(() => mediodia),
      ],
    );
  });
  tearDown(() async {
    app.dispose();
    await bd.close();
  });

  Future<void> pago(
    String id,
    int centimos, {
    bool porRevisar = true,
    bool entreMisCuentas = false,
    DateTime? en,
    String comercio = 'Bodega Inventada',
  }) =>
      RepositorioDrift(bd).guardarMovimiento(
        Movimiento(
          id: id,
          tipo: TipoMovimiento.gasto,
          montoCentimos: centimos,
          categoriaId: 'otros',
          fecha: (en ?? mediodia).subtract(const Duration(minutes: 10)),
          metodo: MetodoPago.yapePlin,
          comercio: comercio,
          origen: OrigenDato.notificacion,
          porRevisar: porRevisar,
          entreMisCuentas: entreMisCuentas,
        ),
      );
  Future<Movimiento> leer(String id) async =>
      (await RepositorioDrift(bd).obtenerMovimientos()).firstWhere((m) => m.id == id);
  Future<void> preguntar() => app.read(preguntasProvider).preguntarPorNuevos(ahora: mediodia);

  /// La persona responde en la notificación y la app lo anota.
  var numero = 0;
  Future<int> responder(String id, {String categoria = '', String texto = '', bool corregir = false}) {
    celular.respuestas.add(
      RespuestaEnNotificacion(
        id: 'r${numero++}',
        movimientoId: id,
        categoriaId: categoria,
        texto: texto,
        corregir: corregir,
      ),
    );
    return app.read(preguntasProvider).anotarRespuestas();
  }

  Future<void> ingreso(int centimos) => RepositorioDrift(bd).guardarMovimiento(
        Movimiento(
          id: 'ingreso',
          tipo: TipoMovimiento.ingreso,
          montoCentimos: centimos,
          categoriaId: 'sueldo',
          fecha: mediodia.subtract(const Duration(days: 1)),
          metodo: MetodoPago.efectivo,
        ),
      );

  group('Cuándo se pregunta', () {
    test('un pago nuevo por revisar trae la pregunta con botones y "Escribir…"', () async {
      await pago('m1', 1250);
      await preguntar();
      final p = celular.preguntas['m1']!;
      expect(p.titulo, '¿En qué fue?');
      expect(p.texto, contains('12.50'));
      expect(p.botones, hasLength(2));
      expect(p.escribir, isTrue);
      expect(p.silenciosa, isFalse);
    });

    test('un pago de madrugada también se pregunta', () async {
      final dosDeLaManana = DateTime.utc(2026, 12, 20, 7); // las 2:00 en Lima
      await pago('m1', 1250, en: dosDeLaManana);
      await app.read(preguntasProvider).preguntarPorNuevos(ahora: dosDeLaManana);
      expect(celular.preguntas, contains('m1'));
    });

    test('no hay tope por hora: el sexto pago también se pregunta', () async {
      for (var i = 0; i < 6; i++) {
        await pago('m$i', 1250, en: mediodia.subtract(Duration(minutes: 5 * i)));
        await preguntar();
      }
      expect(celular.preguntas, hasLength(6));
    });

    test('no se pregunta dos veces por el mismo pago', () async {
      await pago('m1', 1250);
      await preguntar();
      celular.preguntas.clear();
      await preguntar();
      expect(celular.preguntas, isEmpty);
    });

    test('con el interruptor apagado no se pregunta', () async {
      await app.read(ajustesProvider.notifier).cambiarPreguntarEnNotificacion(false);
      await pago('m1', 1250);
      await preguntar();
      expect(celular.preguntas, isEmpty);
    });

    test('si Android no deja notificar, no se pregunta', () async {
      celular.notificaciones = false;
      await pago('m1', 1250);
      await preguntar();
      expect(celular.preguntas, isEmpty);
    });

    test('por montos chicos o pasos entre mis cuentas no se pregunta', () async {
      await pago('chico', 300);
      await pago('mio', 5000, entreMisCuentas: true);
      await preguntar();
      expect(celular.preguntas, isEmpty);
      expect((await leer('chico')).porRevisar, isTrue, reason: 'queda por revisar');
    });

    test('por lo ya revisado en la app no se pregunta', () async {
      await pago('m1', 1250, porRevisar: false);
      await preguntar();
      expect(celular.preguntas, isEmpty);
    });

    test('el interruptor se guarda y empieza apagado', () {
      expect(const Ajustes().preguntarEnNotificacion, isFalse);
      final guardado = const Ajustes(preguntarEnNotificacion: true).paraGuardar();
      final leidos = Ajustes.desdeGuardado({
        for (final e in guardado.entries)
          if (e.value != null) e.key: e.value!,
      });
      expect(leidos.preguntarEnNotificacion, isTrue);
    });
  });

  group('La respuesta en la notificación', () {
    test('tocar "Comida" anota la categoría, quita "por revisar" y enseña a la app', () async {
      await pago('m1', 1250);
      celular.respuestas.add(const RespuestaEnNotificacion(id: 'r1', movimientoId: 'm1', categoriaId: 'comida'));
      expect(await app.read(preguntasProvider).anotarRespuestas(), 1);
      final m = await leer('m1');
      expect(m.categoriaId, 'comida');
      expect(m.porRevisar, isFalse);
      expect(celular.respuestas, isEmpty);
      final aprendido = await app.read(repositorioAprendizajeProvider).correcciones();
      expect(aprendido.single.categoriaId, 'comida');
    });

    test('si ya lo revisé en la app, la respuesta de la notificación no lo cambia', () async {
      await pago('m1', 1250, porRevisar: false);
      celular.respuestas.add(const RespuestaEnNotificacion(id: 'r1', movimientoId: 'm1', categoriaId: 'comida'));
      expect(await app.read(preguntasProvider).anotarRespuestas(), 0);
      expect((await leer('m1')).categoriaId, 'otros');
      expect(celular.respuestas, isEmpty, reason: 'igual sale de la espera');
    });

    test('escribir "cine" lo anota en Ocio, pero queda por revisar y con lo escrito en la nota', () async {
      await pago('m1', 1800);
      celular.respuestas.add(const RespuestaEnNotificacion(id: 'r1', movimientoId: 'm1', texto: 'cine'));
      await app.read(preguntasProvider).anotarRespuestas();
      final m = await leer('m1');
      expect(m.categoriaId, 'ocio');
      expect(m.porRevisar, isTrue, reason: 'lo clasificó la app: la persona lo confirma después');
      expect(m.nota, contains('Escribiste: cine'));
      final aprendido = await app.read(repositorioAprendizajeProvider).correcciones();
      expect(aprendido.single.categoriaId, 'ocio');
    });

    test('escribir el nombre de una categoría la usa tal cual, sin tildes ni mayúsculas', () async {
      await pago('m1', 1800);
      celular.respuestas.add(const RespuestaEnNotificacion(id: 'r1', movimientoId: 'm1', texto: ' SALUD '));
      await app.read(preguntasProvider).anotarRespuestas();
      expect((await leer('m1')).categoriaId, 'salud');
    });

    test('si lo escrito no da pista, no se adivina: queda la categoría y se guarda la nota', () async {
      await pago('m1', 1800);
      celular.respuestas.add(const RespuestaEnNotificacion(id: 'r1', movimientoId: 'm1', texto: 'zzqx'));
      await app.read(preguntasProvider).anotarRespuestas();
      final m = await leer('m1');
      expect(m.categoriaId, 'otros');
      expect(m.porRevisar, isTrue);
      expect(m.nota, contains('Escribiste: zzqx'));
      expect(await app.read(repositorioAprendizajeProvider).correcciones(), isEmpty);
    });

    test('una categoría que no existe se ignora', () async {
      await pago('m1', 1250);
      celular.respuestas.add(const RespuestaEnNotificacion(id: 'r1', movimientoId: 'm1', categoriaId: 'no_existe'));
      expect(await app.read(preguntasProvider).anotarRespuestas(), 0);
      expect((await leer('m1')).porRevisar, isTrue);
    });
  });

  group('Qué no se pregunta y qué se junta', () {
    test('por la posible copia de un pago ya anotado no se pregunta, hasta que diga que son dos', () async {
      await pago('mano', 1250, porRevisar: false);
      await pago('m1', 1250);
      await (bd.update(bd.movimientos)..where((m) => m.id.equals('m1')))
          .write(const MovimientosCompanion(posibleCopiaDe: Value('mano')));
      await preguntar();
      expect(celular.preguntas, isEmpty);
      await (bd.update(bd.movimientos)..where((m) => m.id.equals('m1')))
          .write(const MovimientosCompanion(posibleCopiaDe: Value(null)));
      await preguntar();
      expect(celular.preguntas, contains('m1'));
    });

    test('el tercer pago seguido quita las preguntas anteriores y deja solo el resumen', () async {
      for (final (i, segundos) in [100, 50, 0].indexed) {
        await pago('m$i', 1250, en: mediodia.subtract(Duration(seconds: segundos)));
        await preguntar();
      }
      expect(celular.preguntas.keys, [idDePagosJuntos]);
    });

    test('si los tres llegan juntos, las dos primeras ni siquiera suenan', () async {
      for (final (i, segundos) in [100, 50, 0].indexed) {
        await pago('m$i', 1250, en: mediodia.subtract(Duration(seconds: segundos)));
      }
      await preguntar();
      expect(celular.mostradas.map((p) => p.id), [idDePagosJuntos]);
      await preguntar();
      expect(celular.mostradas, hasLength(1), reason: 'tampoco se pregunta por ellas después');
    });

    test('al juntar no se quita la pregunta de un pago de hace rato, ni una confirmación', () async {
      await pago('viejo', 1250, en: mediodia.subtract(const Duration(minutes: 30)));
      await pago('m0', 1250, en: mediodia.subtract(const Duration(seconds: 100)));
      await preguntar();
      await responder('m0', texto: 'cine');
      await pago('m1', 1250, en: mediodia.subtract(const Duration(seconds: 50)));
      await pago('m2', 1250);
      await preguntar();
      expect(celular.preguntas.keys, unorderedEquals(['viejo', 'm0', idDePagosJuntos]));
    });

    test('el nombre del negocio sugiere el primer botón', () async {
      await pago('m1', 1250, comercio: 'INKAFARMA');
      await preguntar();
      expect(celular.preguntas['m1']!.botones.first.id, 'salud');
    });

    test('pero nunca se anota solo por el nombre del negocio, por claro que sea', () async {
      await pago('m1', 1250, comercio: 'Pollo a la Brasa Inventado');
      await preguntar();
      expect(celular.preguntas['m1']!.titulo, '¿En qué fue?');
      expect((await leer('m1')).porRevisar, isTrue);
    });
  });

  group('Escribir en la notificación', () {
    test('"18.50 almuerzo" corrige el monto, clasifica y queda por revisar', () async {
      await pago('m1', 1250);
      await responder('m1', texto: '18.50 almuerzo');
      final m = await leer('m1');
      expect(m.montoCentimos, 1850);
      expect(m.categoriaId, 'comida');
      expect(m.porRevisar, isTrue);
      expect(celular.preguntas['m1']!.texto, contains('Monto corregido: S/ 18.50.'));
    });

    test('un entero suelto no cambia el monto', () async {
      await pago('m1', 1250);
      await responder('m1', texto: '2 panes');
      expect((await leer('m1')).montoCentimos, 1250);
      expect(celular.preguntas['m1']!.texto, isNot(contains('Monto')));
    });

    test('la misma respuesta dos veces (la app se cerró a la mitad) no repite la nota', () async {
      await pago('m1', 1250);
      await responder('m1', texto: 'cine');
      await responder('m1', texto: 'cine');
      expect((await leer('m1')).nota, 'Escribiste: cine');
    });

    test('la nota solo se considera repetida si es exactamente la misma', () {
      expect(notaConLoEscrito('Yape a Ana · Escribiste: cine', 'cine '), 'Yape a Ana · Escribiste: cine');
      expect(notaConLoEscrito('Escribiste: pantalón', 'pan'), 'Escribiste: pantalón · Escribiste: pan');
      final larga = notaConLoEscrito('Yape a Ana', 'x' * 200);
      expect(notaConLoEscrito(larga, 'x' * 200), larga);
    });
  });

  group('La confirmación', () {
    test('ocupa el lugar de la pregunta, sin sonar, y dice cuánto queda por día', () async {
      // Del 20 al 31 de diciembre son 12 días: (100.00 - 40.00) / 12 = 5.00.
      await ingreso(10000);
      await pago('m1', 4000);
      await preguntar();
      await responder('m1', categoria: 'comida');
      final c = celular.preguntas['m1']!;
      expect(c.titulo, 'Anotado en Comida');
      expect(c.texto, 'Te quedan S/ 5.00 por día.');
      expect(c.confirmacion, isTrue);
      expect(c.silenciosa, isTrue);
      expect(c.botones, isEmpty);
      expect(c.aMapa()['confirmacion'], isTrue, reason: 'así Kotlin pone "Corregir" y tapa el texto');
    });

    test('con el saldo por ciclo encendido usa ese número', () async {
      await ingreso(10000);
      await RepositorioCiclo(bd).abrir(
        Ciclo(inicio: DateTime.utc(2026, 12, 19), proximoDeposito: DateTime.utc(2026, 12, 26)),
      );
      await pago('m1', 4000);
      await responder('m1', categoria: 'comida');
      expect(celular.preguntas['m1']!.texto, 'Te quedan S/ 10.00 por día.', reason: '60.00 entre 6 días');
    });

    test('sin ningún ingreso anotado no dice "te quedan 0"', () async {
      await pago('m1', 4000);
      await responder('m1', categoria: 'comida');
      expect(celular.preguntas['m1']!.titulo, 'Anotado en Comida');
      expect(celular.preguntas['m1']!.texto, isEmpty);
    });

    test('lo escrito sin ninguna pista dice que falta la categoría', () async {
      await pago('m1', 1250);
      await responder('m1', texto: 'zzqx');
      expect(celular.preguntas['m1']!.titulo, 'Anotado, falta la categoría');
      expect(celular.preguntas['m1']!.texto, 'Queda por revisar en la app.');
    });

    test('"Corregir" lo devuelve a por revisar, olvida lo aprendido y pregunta otra vez sin sonar', () async {
      await pago('m1', 1250);
      await responder('m1', categoria: 'comida');
      await responder('m1', corregir: true);
      expect((await leer('m1')).porRevisar, isTrue);
      expect(await app.read(repositorioAprendizajeProvider).correcciones(), isEmpty);
      final otraVez = celular.preguntas['m1']!;
      expect(otraVez.titulo, '¿En qué fue?');
      expect(otraVez.botones, hasLength(2));
      expect(otraVez.botones.map((b) => b.id), isNot(contains('comida')), reason: 'esa es la que no era');
      expect(otraVez.escribir, isTrue);
      expect(otraVez.silenciosa, isTrue);

      await responder('m1', categoria: 'ocio');
      expect((await leer('m1')).categoriaId, 'ocio');
      expect(celular.preguntas['m1']!.titulo, 'Anotado en Ocio');
      expect(celular.respuestas, isEmpty);
    });

    test('"Corregir" lo escrito también suelta la categoría: la que no era no se queda puesta', () async {
      await pago('m1', 1250);
      await responder('m1', texto: '18.50 almuerzo');
      expect((await leer('m1')).categoriaId, 'comida');
      await responder('m1', corregir: true);
      expect((await leer('m1')).categoriaId, 'otros');
      expect(celular.preguntas['m1']!.botones.map((b) => b.id), isNot(contains('comida')));
      await responder('m1', texto: 'zzqx');
      expect(celular.preguntas['m1']!.titulo, 'Anotado, falta la categoría');
      final m = await leer('m1');
      expect((m.categoriaId, m.montoCentimos), ('otros', 1850));
      expect(m.nota, 'Escribiste: 18.50 almuerzo · Escribiste: zzqx', reason: 'lo escrito no se borra');
      expect(await app.read(repositorioAprendizajeProvider).correcciones(), isEmpty);
    });

    test('si no se puede confirmar, la barra no se queda en "Se está anotando…"', () async {
      await pago('m1', 1250);
      await preguntar();
      celular.fallaAlMostrar = true;
      expect(await responder('m1', categoria: 'comida'), 1);
      expect((await leer('m1')).categoriaId, 'comida');
      expect(celular.preguntas, isEmpty);
      expect(celular.respuestas, isEmpty);
    });

    test('un segundo toque que llega tarde no cambia nada y vuelve a decir cómo quedó', () async {
      await pago('m1', 1250);
      await responder('m1', categoria: 'comida');
      expect(await responder('m1', categoria: 'ocio'), 0);
      expect(celular.preguntas['m1']!.titulo, 'Anotado en Comida');
    });

    test('si el movimiento ya se borró, el aviso se va', () async {
      await pago('m1', 1250);
      await preguntar();
      await RepositorioDrift(bd).eliminarMovimiento('m1');
      await responder('m1', categoria: 'comida');
      expect(celular.preguntas, isEmpty);
    });
  });

  group('Avisos de verdad y preguntas, juntos', () {
    final ahora = DateTime.now();
    String n(int valor) => '$valor'.padLeft(2, '0');
    String fecha(DateTime d) => '${n(d.day)}/${n(d.month)}/${d.year} ${n(d.hour)}:${n(d.minute)}:${n(d.second)}';
    String sms(DateTime d) => 'Efectuaste un(a) Transf. a Contacto en/via  Banca Movil de S/ 12.50 el ${fecha(d)}. '
        'Si no reconoces la oper. llama al 5192000 Anexo 93120';
    String correo(DateTime d) =>
        'Su operación fue realizada con éxito\nTipo de Operación: Transferencia a Contacto\n'
        'Banco Destino: OTRO BANCO\nNombre del Beneficiario: LUIS INVENTADO\n'
        'Importe total cargado en cuenta origen: S/ 12.50\nFecha y hora de operación: ${fecha(d)}\n'
        'Número de operación: 0000001\nMedio de Seguridad: Clave';

    Future<int> llega(String id, FuenteAviso fuente, String texto) {
      celular.espera.add(AvisoEnEspera(id: id, fuente: fuente, titulo: '', texto: texto, recibidoEn: ahora));
      return app.read(accionesAvisosProvider).recogerAvisosDelCelular();
    }

    test('corregir el monto escribiendo y que después llegue el correo: un solo pago, con lo escrito', () async {
      await llega('s1', FuenteAviso.bancoNacion, sms(ahora));
      final id = celular.preguntas.keys.single;
      await responder(id, texto: '18.50 almuerzo');
      final resultado = await app
          .read(registradorAvisosProvider)
          .procesar(texto: correo(ahora), fuente: FuenteAviso.bancoNacion, recibidoEn: ahora, esCorreo: true);
      expect(resultado, ResultadoAviso.unidoConOtro);
      final m = (await RepositorioDrift(bd).obtenerMovimientos()).single;
      expect((m.montoCentimos, m.categoriaId, m.porRevisar), (1850, 'comida', true));
      expect(m.nota, 'Transferencia a LUIS INVENTADO · Escribiste: 18.50 almuerzo');
      celular.preguntas.clear();
      await app.read(preguntasProvider).preguntarPorNuevos();
      expect(celular.preguntas, isEmpty, reason: 'ya se había preguntado');
    });

    test('si después se sabe que era plata mía, la pregunta se va de la barra', () async {
      await app.read(ajustesProvider.notifier).cambiarNombreCompleto('Ana Lucía Torres Ruiz');
      await llega('s1', FuenteAviso.bancoNacion, sms(ahora));
      expect(celular.preguntas.values.single.titulo, '¿En qué fue?');
      await llega('y1', FuenteAviso.yape, 'Yape! ANA TORRES te envió un pago por S/ 12.50');
      expect((await RepositorioDrift(bd).obtenerMovimientos()).single.entreMisCuentas, isTrue);
      expect(celular.preguntas, isEmpty);
    });

    test('de los pendientes que se vuelven a leer solo se pregunta por los recientes, y una vez', () async {
      for (final (id, cuando) in [
        ('viejo', ahora.subtract(const Duration(days: 3))),
        ('reciente', ahora.subtract(const Duration(hours: 1))),
      ]) {
        await bd.into(bd.avisos).insert(AvisosCompanion.insert(
              id: id,
              fuente: const Value(FuenteAviso.bancoNacion),
              textoOriginal: Value(sms(cuando)),
              recibidoEn: cuando,
              reconocido: false,
            ));
      }
      expect(await app.read(accionesAvisosProvider).releerPendientes(), 2);
      expect(await app.read(accionesAvisosProvider).releerPendientes(), 0);
      await app.read(preguntasProvider).preguntarPorNuevos();
      await app.read(preguntasProvider).preguntarPorNuevos();
      expect(celular.mostradas, hasLength(1));
    });
  });

  group('Lo que se resuelve en la app sale de la barra', () {
    /// Espera a que termine lo que quedó en la fila.
    Future<void> terminar() => app.read(preguntasProvider).anotarRespuestas();

    test('al revisarlo', () async {
      await pago('m1', 1250);
      await preguntar();
      await app.read(movimientosProvider.notifier).editar((await leer('m1')).copyWith(porRevisar: false));
      await terminar();
      expect(celular.preguntas, isEmpty);
    });

    test('al borrarlo, y el resumen se va con el último', () async {
      for (var i = 0; i < 3; i++) {
        await pago('m$i', 1250);
      }
      await preguntar();
      expect(celular.preguntas, contains(idDePagosJuntos));
      final movimientos = app.read(movimientosProvider.notifier);
      await movimientos.eliminar('m0');
      await movimientos.eliminar('m1');
      await terminar();
      expect(celular.preguntas, contains(idDePagosJuntos));
      await movimientos.eliminar('m2');
      await terminar();
      expect(celular.preguntas, isEmpty);
    });
  });

  testWidgets('al decir "es el mismo pago" se va el aviso del que se borra, y el otro sigue', (tester) async {
    await tester.runAsync(() async {
      await pago('m1', 1250);
      await pago('m2', 1250);
      await preguntar();
      await (bd.update(bd.movimientos)..where((m) => m.id.equals('m2')))
          .write(const MovimientosCompanion(posibleCopiaDe: Value('m1')));
    });
    expect(celular.preguntas.keys, unorderedEquals(['m1', 'm2']));
    await tester.pumpWidget(UncontrolledProviderScope(
      container: app,
      child: MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: Consumer(
              builder: (context, ref, _) =>
                  TarjetaCopia(movimientos: ref.watch(movimientosProvider).valueOrNull ?? const []),
            ),
          ),
        ),
      ),
    ));
    Future<void> esperar() async {
      for (var i = 0; i < 6; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
        await tester.pump(const Duration(milliseconds: 200));
      }
    }

    await esperar();
    await tester.tap(find.text('Sí, es el mismo'));
    await esperar();
    expect(celular.preguntas.keys, ['m1']);
  });

  test('si la lectura del correo se corta a la mitad, igual se pregunta por lo ya registrado', () async {
    final ahora = DateTime.now();
    const meses = [
      'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', //
      'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre',
    ];
    final hora = '${ahora.hour % 12 == 0 ? 12 : ahora.hour % 12}:${'${ahora.minute}'.padLeft(2, '0')}';
    final correo = CorreoRecibido(
      id: 'correo|1',
      fuente: FuenteAviso.yape,
      asunto: 'Constancia',
      textos: [
        '¡Hola, ANA INVENTADA.!\n¡Acabas de yapear exitosamente!\nMonto de yapeo*  S/ 12.50\n'
            'Yapero: ANA INVENTADA.\nTu número de celular: XXXXXXXXX000\n'
            'Fecha y Hora de la operación: ${ahora.day} ${meses[ahora.month - 1]} ${ahora.year} - '
            '$hora ${ahora.hour < 12 ? 'a' : 'p'}. m.\n'
            'Celular del Beneficiario: XXXXXXXXX111\nNombre del Beneficiario: BODEGA INVENTADA\n'
            'Nº de operación: 11112222\n',
      ],
      fecha: ahora,
    );
    final conCorreo = ProviderContainer(
      overrides: [
        baseDeDatosProvider.overrideWithValue(bd),
        puenteAvisosProvider.overrideWithValue(celular),
        clienteCorreoProvider.overrideWithValue(_GmailQueSeCorta(correo)),
        almacenClaveCorreoProvider.overrideWithValue(_Clave()),
        ajustesInicialesProvider.overrideWithValue(
          Ajustes(
            preguntarEnNotificacion: true,
            correoUsuario: 'ana@example.com',
            correoDesdeMs: ahora.subtract(const Duration(hours: 1)).millisecondsSinceEpoch,
          ),
        ),
      ],
    );
    addTearDown(conCorreo.dispose);
    expect(await conCorreo.read(accionesAvisosProvider).recogerCorreos(), isNull);
    expect(await RepositorioDrift(bd).obtenerMovimientos(), hasLength(1));
    expect(celular.preguntas.values.single.titulo, '¿En qué fue?');
  });
}
