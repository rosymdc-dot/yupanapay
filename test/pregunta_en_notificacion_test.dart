// Qué hace: PRUEBAS de la pregunta "¿En qué fue?" en una notificación (tarea 22), con un
//           celular "de mentira": cuándo se pregunta y cuándo no, que no se pregunte dos veces,
//           y que la respuesta tocada en la notificación se anote y enseñe a la app.
//           (La notificación de verdad, en Kotlin, solo se puede probar en un celular.)
// Lenguaje: Dart (flutter_test + Drift).
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yupanapay/datos/base_de_datos/base_de_datos.dart';
import 'package:yupanapay/datos/puente_avisos.dart';
import 'package:yupanapay/datos/repositorio_drift.dart';
import 'package:yupanapay/dominio/modelos.dart';
import 'package:yupanapay/ui/estado/proveedores.dart';
import 'package:yupanapay/ui/estado/proveedores_preguntas.dart';

class _Celular extends Fake implements PuenteAvisos {
  bool notificaciones = true;
  final preguntas = <String, PreguntaDeGasto>{};
  final respuestas = <RespuestaEnNotificacion>[];

  @override
  Future<bool> puedeNotificar() async => notificaciones;
  @override
  Future<bool> pedirPermisoDeNotificar() async => notificaciones;
  @override
  Future<void> mostrarPregunta(PreguntaDeGasto pregunta) async => preguntas[pregunta.id] = pregunta;
  @override
  Future<List<RespuestaEnNotificacion>> leerRespuestas() async => [...respuestas];
  @override
  Future<void> quitarRespuestas(List<String> ids) async => respuestas.removeWhere((r) => ids.contains(r.id));
  @override
  Future<void> programarCorreo(bool activo) async {}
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
      ],
    );
  });
  tearDown(() async {
    app.dispose();
    await bd.close();
  });

  Future<void> pago(String id, int centimos, {bool porRevisar = true, bool entreMisCuentas = false, DateTime? en}) =>
      RepositorioDrift(bd).guardarMovimiento(
        Movimiento(
          id: id,
          tipo: TipoMovimiento.gasto,
          montoCentimos: centimos,
          categoriaId: 'otros',
          fecha: (en ?? mediodia).subtract(const Duration(minutes: 10)),
          metodo: MetodoPago.yapePlin,
          comercio: 'Bodega Inventada',
          origen: OrigenDato.notificacion,
          porRevisar: porRevisar,
          entreMisCuentas: entreMisCuentas,
        ),
      );
  Future<Movimiento> leer(String id) async =>
      (await RepositorioDrift(bd).obtenerMovimientos()).firstWhere((m) => m.id == id);
  Future<void> preguntar() => app.read(preguntasProvider).preguntarPorNuevos(ahora: mediodia);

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
}
