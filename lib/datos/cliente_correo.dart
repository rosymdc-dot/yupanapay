// Qué hace: se conecta al correo de Gmail (con la "contraseña de aplicación") y trae SOLO
//           los correos de Yape y del Banco de la Nación. Abre el buzón en modo "solo
//           lectura": no borra, no mueve ni marca nada como leído. También guarda esa
//           contraseña en el almacén cifrado del celular.
// Lenguaje: Dart (paquete enough_mail para hablar con el servidor de correo).
import 'dart:async';
import 'dart:io';

import 'package:enough_mail/enough_mail.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../dominio/lectores_mensajes.dart';
import 'texto_de_correo.dart';
import '../core/utilidades/registro.dart';

/// Direcciones desde las que llegan los correos que interesan (tomadas de los correos
/// reales de Ismael). De cualquier otro remitente no se trae nada.
const remitentesDeCorreo = <String, FuenteAviso>{
  'notificaciones@yape.pe': FuenteAviso.yape,
  'bancamovil_bn@bn.com.pe': FuenteAviso.bancoNacion,
};

/// Un correo traído del servidor.
class CorreoRecibido {
  const CorreoRecibido({
    required this.id,
    required this.fuente,
    required this.asunto,
    required this.textos,
    required this.fecha,
  });

  /// Identificador único del correo (sirve para no registrarlo dos veces).
  final String id;
  final FuenteAviso fuente;
  final String asunto;

  /// El contenido del correo en texto simple. Un correo suele traer dos versiones (una
  /// simple y otra "con diseño"); aquí van las dos, para probar con cuál calza el lector.
  final List<String> textos;
  final DateTime fecha;
}

/// Por qué falló la conexión con el correo.
enum FallaDeCorreo {
  /// El correo o la contraseña de aplicación no son correctos.
  claveIncorrecta,

  /// No hay internet o no se pudo llegar al servidor.
  sinConexion,

  /// Otro problema.
  otro,
}

class ErrorDeCorreo implements Exception {
  const ErrorDeCorreo(this.falla, [this.detalle = '']);
  final FallaDeCorreo falla;
  final String detalle;

  @override
  String toString() => 'ErrorDeCorreo($falla, $detalle)';
}

/// Lo que la app necesita del correo. Las pruebas usan una versión de mentira.
abstract class ClienteCorreo {
  /// Comprueba que se puede entrar con ese correo y contraseña. Lanza [ErrorDeCorreo] si no.
  Future<void> probar({required String usuario, required String clave});

  /// Trae los correos de Yape y del Banco de la Nación recibidos desde el día [desde].
  Future<List<CorreoRecibido>> buscar({
    required String usuario,
    required String clave,
    required DateTime desde,
  });
}

/// Versión real: Gmail por IMAP (la forma estándar de leer un buzón).
class ClienteCorreoGmail implements ClienteCorreo {
  static const _servidor = 'imap.gmail.com';
  static const _puerto = 993;

  /// Como mucho se traen estos correos por vez (los más recientes).
  static const _maximo = 40;

  static const _meses = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

  /// Entra al buzón, hace [tarea] y siempre cierra la conexión al terminar.
  Future<T> _conectado<T>(String usuario, String clave, Future<T> Function(ImapClient) tarea) async {
    final cliente = ImapClient(defaultResponseTimeout: const Duration(seconds: 40));
    try {
      await cliente.connectToServer(_servidor, _puerto, isSecure: true);
      // Google muestra la contraseña de aplicación en grupos separados por espacios.
      await cliente.login(usuario.trim(), clave.replaceAll(' ', ''));
      return await tarea(cliente);
    } on ImapException catch (error) {
      final mensaje = '${error.message ?? ''} ${error.details ?? ''}'.toLowerCase();
      final esClave = mensaje.contains('authenticationfailed') ||
          mensaje.contains('invalid credentials') ||
          mensaje.contains('application-specific password') ||
          mensaje.contains('username and password not accepted');
      throw ErrorDeCorreo(esClave ? FallaDeCorreo.claveIncorrecta : FallaDeCorreo.otro, error.message ?? '');
    } on SocketException catch (error) {
      throw ErrorDeCorreo(FallaDeCorreo.sinConexion, error.message);
    } on HandshakeException catch (error) {
      throw ErrorDeCorreo(FallaDeCorreo.sinConexion, error.message);
    } on TimeoutException {
      throw const ErrorDeCorreo(FallaDeCorreo.sinConexion, 'El servidor tardó demasiado');
    } finally {
      try {
        await cliente.disconnect();
      } catch (_) {
        // Si ya estaba cerrada, no importa.
      }
    }
  }

  @override
  Future<void> probar({required String usuario, required String clave}) =>
      _conectado(usuario, clave, (_) async {});

  @override
  Future<List<CorreoRecibido>> buscar({
    required String usuario,
    required String clave,
    required DateTime desde,
  }) =>
      _conectado(usuario, clave, (cliente) async {
        // Se prefiere "Todos los correos" de Gmail: ahí están también los que Gmail guarda
        // en Promociones o los archivados. Si no existe, se usa la bandeja de entrada.
        final buzones = await cliente.listMailboxes(recursive: true);
        Mailbox? buzon;
        for (final b in buzones) {
          if (b.hasFlag(MailboxFlag.all)) buzon = b;
        }
        if (buzon == null) {
          for (final b in buzones) {
            if (b.isInbox) buzon = b;
          }
        }
        if (buzon == null) throw const ErrorDeCorreo(FallaDeCorreo.otro, 'No se encontró la bandeja');
        // "examine" abre el buzón en modo SOLO LECTURA: el servidor no deja cambiar nada.
        await cliente.examineMailbox(buzon);

        final direcciones = remitentesDeCorreo.keys.toList();
        final dia = '${desde.day}-${_meses[desde.month - 1]}-${desde.year}';
        final criterio = 'OR FROM "${direcciones[0]}" FROM "${direcciones[1]}" SINCE $dia';
        final hallados = await cliente.uidSearchMessages(searchCriteria: criterio);
        final ids = hallados.matchingSequence?.toList() ?? const <int>[];
        if (ids.isEmpty) return const <CorreoRecibido>[];
        ids.sort();
        final recientes = ids.length > _maximo ? ids.sublist(ids.length - _maximo) : ids;

        // Primero se pregunta solo cuánto pesa cada correo, sin descargarlo. Los que pasan
        // del tope no se bajan: un correo de operación nunca es tan grande.
        final pesos = await cliente.uidFetchMessages(
          MessageSequence.fromIds(recientes, isUid: true),
          '(UID RFC822.SIZE)',
        );
        final livianos = idsDeCorreosLivianos([for (final m in pesos.messages) (uid: m.uid, peso: m.size)]);
        if (livianos.isEmpty) return const <CorreoRecibido>[];

        // BODY.PEEK trae el correo completo SIN marcarlo como leído.
        final traidos = await cliente.uidFetchMessages(
          MessageSequence.fromIds(livianos, isUid: true),
          '(UID BODY.PEEK[])',
        );
        final correos = <CorreoRecibido>[];
        for (final mensaje in traidos.messages) {
          final correo = _convertir(mensaje);
          if (correo != null) correos.add(correo);
        }
        return correos;
      });

  CorreoRecibido? _convertir(MimeMessage mensaje) {
    try {
      final fuente = remitentesDeCorreo[(mensaje.fromEmail ?? '').toLowerCase()];
      if (fuente == null) return null; // por si el servidor devolvió algo de otro remitente
      final simple = textoDeCorreoAcotado(mensaje.decodeTextPlainPart()?.trim() ?? '');
      final conDiseno = mensaje.decodeTextHtmlPart();
      final textos = [
        if (simple.isNotEmpty) simple,
        if (conDiseno != null && conDiseno.trim().isNotEmpty) htmlATexto(conDiseno),
      ];
      if (textos.isEmpty) return null;
      final idDelCorreo = mensaje.getHeaderValue('message-id')?.trim();
      return CorreoRecibido(
        id: 'correo|${idDelCorreo == null || idDelCorreo.isEmpty ? 'uid-${mensaje.uid}' : idDelCorreo}',
        fuente: fuente,
        asunto: mensaje.decodeSubject() ?? '',
        textos: textos,
        fecha: mensaje.decodeDate()?.toLocal() ?? DateTime.now(),
      );
    } catch (error) {
      registrarFalla('No se pudo leer un correo', error);
      return null;
    }
  }
}

/// Dónde se guarda la contraseña de aplicación. Las pruebas usan una versión de mentira.
abstract class AlmacenClaveCorreo {
  Future<String?> leer();
  Future<void> guardar(String clave);
  Future<void> borrar();
}

/// Versión real: el almacén cifrado de Android (el mismo que guarda la clave de la base de
/// datos). La contraseña nunca se escribe en la base de datos ni en un archivo normal.
class AlmacenClaveCorreoSeguro implements AlmacenClaveCorreo {
  static const _almacen = FlutterSecureStorage();
  static const _nombre = 'clave_de_aplicacion_del_correo';

  @override
  Future<String?> leer() async {
    try {
      return await _almacen.read(key: _nombre);
    } catch (error) {
      registrarFalla('No se pudo leer la contraseña del correo', error);
      return null;
    }
  }

  @override
  Future<void> guardar(String clave) => _almacen.write(key: _nombre, value: clave);

  @override
  Future<void> borrar() async {
    try {
      await _almacen.delete(key: _nombre);
    } catch (error) {
      registrarFalla('No se pudo borrar la contraseña del correo', error);
    }
  }
}

/// De una lista de correos (su número y su peso en bytes), devuelve los números de los que
/// se pueden descargar: los que no pasan de [tamanoMaximoDeCorreo]. Si el servidor no dijo
/// el peso de alguno, no se descarga.
List<int> idsDeCorreosLivianos(Iterable<({int? uid, int? peso})> correos) => [
      for (final c in correos)
        if (c.uid != null && c.peso != null && c.peso! <= tamanoMaximoDeCorreo) c.uid!,
    ];
