// Qué hace: es el PUENTE entre la app (Dart) y la parte nativa de Android (Kotlin) que
//           escucha las notificaciones. Sirve para preguntar si el permiso está dado, abrir
//           los ajustes del celular para darlo, y recoger los avisos que llegaron. También
//           pide ocultar el contenido de la app en capturas y en "apps recientes".
// Lenguaje: Dart (canal de Flutter hacia Kotlin).
import 'dart:async';

import 'package:flutter/services.dart';

import '../dominio/lectores_mensajes.dart';
import '../core/utilidades/registro.dart';

/// Un aviso que la parte nativa guardó en espera.
class AvisoEnEspera {
  const AvisoEnEspera({
    required this.id,
    required this.fuente,
    required this.titulo,
    required this.texto,
    required this.recibidoEn,
  });

  /// Identificador único que arma la parte nativa (sirve para no registrarlo dos veces).
  final String id;
  final FuenteAviso fuente;
  final String titulo;
  final String texto;
  final DateTime recibidoEn;
}

/// Si la app puede recibir el SMS del banco en el momento en que llega. Los nombres son los
/// mismos que manda Kotlin.
enum LecturaDeSms {
  /// Esta versión de la app no lleva el permiso.
  noDisponible,

  /// La lleva, pero la persona no lo activó.
  apagada,
  activa,
}

/// Un botón de categoría en la notificación.
class BotonDeCategoria {
  const BotonDeCategoria({required this.id, required this.nombre});
  final String id;
  final String nombre;
}

/// Lo que se muestra en una notificación de la app: la pregunta "¿En qué fue?", la confirmación
/// de lo que se respondió o el aviso de un pago que se anotó solo. [id] es el del movimiento:
/// así una respuesta sabe a cuál va, y la confirmación ocupa el lugar de la pregunta.
class PreguntaDeGasto {
  const PreguntaDeGasto({
    required this.id,
    required this.titulo,
    required this.texto,
    this.botones = const [],
    this.escribir = false,
    this.silenciosa = false,
    this.confirmacion = false,
  });

  final String id;
  final String titulo;
  final String texto;
  final List<BotonDeCategoria> botones;

  /// Si lleva el botón "Escribir…" para responder con palabras.
  final bool escribir;

  /// Sin sonido: para contar algo, no para preguntar.
  final bool silenciosa;

  /// Cuenta cómo quedó lo que la persona respondió: lleva el botón "Corregir" y, con el celular
  /// bloqueado, solo dice "Anotado".
  final bool confirmacion;

  Map<String, Object> aMapa() => {
        'id': id,
        'titulo': titulo,
        'texto': texto,
        'botones': [
          for (final b in botones) {'id': b.id, 'nombre': b.nombre},
        ],
        'escribir': escribir,
        'silenciosa': silenciosa,
        'confirmacion': confirmacion,
      };
}

/// Lo que la persona respondió en una notificación: una categoría tocada, un texto escrito o el
/// botón "Corregir" de la confirmación.
class RespuestaEnNotificacion {
  const RespuestaEnNotificacion({
    required this.id,
    required this.movimientoId,
    this.categoriaId = '',
    this.texto = '',
    this.corregir = false,
  });

  final String id;
  final String movimientoId;
  final String categoriaId;
  final String texto;

  /// True si tocó "Corregir": hay que volver a preguntar.
  final bool corregir;
}

/// Las páginas de la cuenta de Google que la app sabe abrir. Los nombres y las direcciones
/// están en ActividadPrincipal.kt.
enum PaginaDeGoogle { verificacionEnDosPasos, contrasenasDeAplicacion }

/// Lo que la app necesita de la parte nativa. Las pruebas usan una versión de mentira.
abstract class PuenteAvisos {
  /// True si la persona le dio a YupanaPay el "acceso a notificaciones".
  Future<bool> tienePermiso();

  /// Abre la pantalla de Android donde se activa o desactiva ese permiso.
  Future<void> abrirAjustesDelPermiso();

  /// True si el celular NO le aplica el ahorro de batería a YupanaPay. Con el ahorro
  /// puesto, algunos celulares (como los Samsung) pueden apagar la escucha de avisos.
  Future<bool> sinRestriccionDeBateria();

  /// Abre "Información de la aplicación" de YupanaPay en los ajustes del celular.
  Future<void> abrirAjustesDeLaApp();

  /// Si se puede recibir el SMS del banco directamente.
  Future<LecturaDeSms> lecturaDeSms();

  /// Hace que Android le pregunte a la persona por el permiso de SMS. Devuelve true si lo dio.
  Future<bool> pedirPermisoDeSms();

  /// Los avisos que llegaron y todavía no se registraron (no los borra).
  Future<List<AvisoEnEspera>> leerAvisos();

  /// Borra de la espera los avisos que ya se registraron.
  Future<void> quitarAvisos(List<String> ids);

  /// Avisa cada vez que llega un aviso nuevo mientras la app está abierta.
  Stream<void> get alLlegarAvisos;

  /// Con [activo] en true, Android no deja hacer capturas de la app y la muestra en blanco
  /// en la vista de apps recientes.
  Future<void> ocultarContenido(bool activo);

  /// Abre una página en el navegador del celular. Devuelve false si no se pudo.
  Future<bool> abrirPagina(PaginaDeGoogle pagina);

  /// Enciende o apaga la revisión del correo con la app cerrada.
  Future<void> programarCorreo(bool activo);

  /// Qué hacer cuando Android pide una revisión y la app sigue viva detrás de otra.
  set alPedirRevision(Future<void> Function()? revisar);

  /// True si Android deja que la app muestre sus notificaciones.
  Future<bool> puedeNotificar();

  /// Pide el permiso de mostrar notificaciones (Android 13 o más). Devuelve true si quedó dado.
  Future<bool> pedirPermisoDeNotificar();

  /// Abre los ajustes de Android con los tipos de aviso de la app (banners, pantalla de bloqueo).
  Future<void> abrirAjustesDeNotificaciones();

  /// Muestra (o reemplaza) la notificación de un movimiento.
  Future<void> mostrarPregunta(PreguntaDeGasto pregunta);

  /// Quita la notificación de un movimiento, si sigue en la barra.
  Future<void> quitarPregunta(String id);

  /// Las respuestas dadas en notificaciones que todavía no se anotaron (no las borra).
  Future<List<RespuestaEnNotificacion>> leerRespuestas();

  /// Borra las respuestas que ya se anotaron.
  Future<void> quitarRespuestas(List<String> ids);
}

/// Versión real, para el celular.
class PuenteAvisosReal implements PuenteAvisos {
  PuenteAvisosReal() {
    _canal.setMethodCallHandler((llamada) async {
      switch (llamada.method) {
        case 'avisosNuevos':
          _llegadas.add(null);
        case 'revisarTodo':
          await _revisar?.call();
        case 'para':
          if (!_parar.isCompleted) _parar.complete();
      }
    });
  }

  static const _canal = MethodChannel('pe.yupanapay/avisos');
  final _llegadas = StreamController<void>.broadcast();
  final _parar = Completer<void>();
  Future<void> Function()? _revisar;

  @override
  set alPedirRevision(Future<void> Function()? revisar) => _revisar = revisar;

  /// Se completa cuando la parte nativa pide dejar el trabajo sin pantalla.
  Future<void> get alPedirParar => _parar.future;

  /// Avisa que el trabajo sin pantalla terminó, para que lo apaguen.
  Future<void> avisarQueTermine() => _canal.invokeMethod<void>('termine');

  /// Espera a que el trabajo sin pantalla suelte la base de datos. Casi siempre no hay ninguno.
  Future<void> esperarTurno() async {
    try {
      await _canal.invokeMethod<void>('esperarTurno');
    } catch (error) {
      registrarFalla('No se pudo esperar el turno', error);
    }
  }

  @override
  Future<bool> abrirPagina(PaginaDeGoogle pagina) async {
    try {
      return await _canal.invokeMethod<bool>('abrirPagina', {'pagina': pagina.name}) ?? false;
    } catch (error) {
      registrarFalla('No se pudo abrir la página', error);
      return false;
    }
  }

  @override
  Future<void> programarCorreo(bool activo) async {
    try {
      await _canal.invokeMethod<void>('programarCorreo', {'activo': activo});
    } catch (error) {
      registrarFalla('No se pudo programar la revisión del correo', error);
    }
  }

  @override
  Stream<void> get alLlegarAvisos => _llegadas.stream;

  @override
  Future<void> ocultarContenido(bool activo) async {
    try {
      await _canal.invokeMethod<void>('ocultarContenido', {'activo': activo});
    } catch (error) {
      registrarFalla('No se pudo cambiar el ocultar contenido', error);
    }
  }

  @override
  Future<bool> tienePermiso() async {
    try {
      return await _canal.invokeMethod<bool>('tienePermiso') ?? false;
    } catch (error) {
      registrarFalla('No se pudo consultar el permiso de notificaciones', error);
      return false;
    }
  }

  @override
  Future<void> abrirAjustesDelPermiso() async {
    try {
      await _canal.invokeMethod<void>('abrirAjustesDelPermiso');
    } catch (error) {
      registrarFalla('No se pudieron abrir los ajustes de notificaciones', error);
    }
  }

  @override
  Future<bool> sinRestriccionDeBateria() async {
    try {
      return await _canal.invokeMethod<bool>('sinRestriccionDeBateria') ?? false;
    } catch (error) {
      registrarFalla('No se pudo consultar el ahorro de batería', error);
      return false;
    }
  }

  @override
  Future<void> abrirAjustesDeLaApp() async {
    try {
      await _canal.invokeMethod<void>('abrirAjustesDeLaApp');
    } catch (error) {
      registrarFalla('No se pudieron abrir los ajustes de la app', error);
    }
  }

  @override
  Future<LecturaDeSms> lecturaDeSms() async {
    try {
      final estado = await _canal.invokeMethod<String>('lecturaDeSms');
      return LecturaDeSms.values.asNameMap()[estado] ?? LecturaDeSms.noDisponible;
    } catch (error) {
      registrarFalla('No se pudo consultar el permiso de SMS', error);
      return LecturaDeSms.noDisponible;
    }
  }

  @override
  Future<bool> pedirPermisoDeSms() async {
    try {
      return await _canal.invokeMethod<bool>('pedirPermisoDeSms') ?? false;
    } catch (error) {
      registrarFalla('No se pudo pedir el permiso de SMS', error);
      return false;
    }
  }

  @override
  Future<List<AvisoEnEspera>> leerAvisos() async {
    try {
      final crudos = await _canal.invokeMethod<List<Object?>>('leerAvisos') ?? const [];
      final avisos = <AvisoEnEspera>[];
      for (final crudo in crudos) {
        final aviso = avisoDesdeMapa(crudo);
        if (aviso != null) avisos.add(aviso);
      }
      return avisos;
    } catch (error) {
      registrarFalla('No se pudieron leer los avisos en espera', error);
      return const [];
    }
  }

  @override
  Future<bool> puedeNotificar() async {
    try {
      return await _canal.invokeMethod<bool>('puedeNotificar') ?? false;
    } catch (error) {
      registrarFalla('No se pudo consultar el permiso de mostrar notificaciones', error);
      return false;
    }
  }

  @override
  Future<bool> pedirPermisoDeNotificar() async {
    try {
      return await _canal.invokeMethod<bool>('pedirPermisoDeNotificar') ?? false;
    } catch (error) {
      registrarFalla('No se pudo pedir el permiso de mostrar notificaciones', error);
      return false;
    }
  }

  @override
  Future<void> abrirAjustesDeNotificaciones() async {
    try {
      await _canal.invokeMethod<void>('abrirAjustesDeNotificaciones');
    } catch (error) {
      registrarFalla('No se pudieron abrir los tipos de aviso', error);
    }
  }

  @override
  Future<void> mostrarPregunta(PreguntaDeGasto pregunta) async {
    try {
      await _canal.invokeMethod<void>('mostrarPregunta', pregunta.aMapa());
    } catch (error) {
      registrarFalla('No se pudo mostrar la pregunta', error);
    }
  }

  @override
  Future<void> quitarPregunta(String id) async {
    try {
      await _canal.invokeMethod<void>('quitarPregunta', {'id': id});
    } catch (error) {
      registrarFalla('No se pudo quitar la pregunta', error);
    }
  }

  @override
  Future<List<RespuestaEnNotificacion>> leerRespuestas() async {
    try {
      final crudas = await _canal.invokeMethod<List<Object?>>('leerRespuestas') ?? const [];
      return [
        for (final c in crudas)
          if (c is Map && c['id'] is String && c['movimiento'] is String)
            RespuestaEnNotificacion(
              id: c['id'] as String,
              movimientoId: c['movimiento'] as String,
              categoriaId: c['categoria'] as String? ?? '',
              texto: c['texto'] as String? ?? '',
              corregir: c['corregir'] == '1',
            ),
      ];
    } catch (error) {
      registrarFalla('No se pudieron leer las respuestas', error);
      return const [];
    }
  }

  @override
  Future<void> quitarRespuestas(List<String> ids) async {
    if (ids.isEmpty) return;
    try {
      await _canal.invokeMethod<void>('quitarRespuestas', {'ids': ids});
    } catch (error) {
      registrarFalla('No se pudieron quitar las respuestas ya anotadas', error);
    }
  }

  @override
  Future<void> quitarAvisos(List<String> ids) async {
    if (ids.isEmpty) return;
    try {
      await _canal.invokeMethod<void>('quitarAvisos', {'ids': ids});
    } catch (error) {
      registrarFalla('No se pudieron quitar los avisos ya registrados', error);
    }
  }
}

/// Convierte lo que manda Kotlin en un [AvisoEnEspera]. Devuelve null si viene incompleto.
AvisoEnEspera? avisoDesdeMapa(Object? crudo) {
  if (crudo is! Map) return null;
  final id = crudo['id'];
  final texto = crudo['texto'];
  final cuando = crudo['cuando'];
  final fuente = FuenteAviso.values.asNameMap()[crudo['fuente']];
  if (id is! String || id.isEmpty || texto is! String || cuando is! int || fuente == null) return null;
  final titulo = crudo['titulo'];
  return AvisoEnEspera(
    id: id,
    fuente: fuente,
    titulo: titulo is String ? titulo : '',
    texto: texto,
    recibidoEn: DateTime.fromMillisecondsSinceEpoch(cuando),
  );
}
