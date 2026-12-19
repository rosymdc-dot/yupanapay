// Qué hace: se conecta al correo de Gmail (con la "contraseña de aplicación") y trae SOLO
//           los correos de Yape y del Banco de la Nación. Abre el buzón en modo "solo
//           lectura": no borra, no mueve ni marca nada como leído. Los trae por tandas, del
//           más antiguo al más nuevo, y con una MARCA recuerda hasta cuál se leyó. También
//           guarda la contraseña en el almacén cifrado del celular.
// Lenguaje: Dart (paquete enough_mail para hablar con el servidor de correo).
import 'dart:async';
import 'dart:io';
import 'dart:math' show min;

import 'package:enough_mail/enough_mail.dart';

import '../dominio/lectores_mensajes.dart';
import 'almacen_seguro.dart';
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

/// Decide qué clase de falla es según lo que respondió el servidor (o el paquete de correo).
/// Solo es "clave incorrecta" si Gmail lo dice con sus palabras. Un corte o una demora es
/// falta de conexión: nunca se confunde con una contraseña rechazada.
FallaDeCorreo fallaSegunElServidor(String mensaje) {
  final texto = mensaje.toLowerCase();
  const deClave = [
    'authenticationfailed',
    'invalid credentials',
    'application-specific password',
    'username and password not accepted',
  ];
  const deConexion = [
    'connection lost',
    'connection error',
    'connection closed',
    'no server greeting',
    'unable to send command',
    'timeout',
  ];
  if (deClave.any(texto.contains)) return FallaDeCorreo.claveIncorrecta;
  if (deConexion.any(texto.contains)) return FallaDeCorreo.sinConexion;
  return FallaDeCorreo.otro;
}

/// La MARCA de avance: hasta qué correo se leyó. El servidor le pone a cada correo de un
/// buzón un número que siempre va subiendo (el UID), así que basta con recordar el último.
///
/// Ese número solo sirve en el mismo [buzon] y mientras no cambie su [validez] (el
/// UIDVALIDITY): si cambia, el servidor volvió a numerar todo y hay que empezar de nuevo.
class MarcaDeCorreo {
  const MarcaDeCorreo({required this.buzon, required this.validez, required this.uid});

  final String buzon;
  final int validez;
  final int uid;

  /// Lee una marca guardada. Null si no hay ninguna o no se entiende: se empieza de nuevo,
  /// que es seguro porque el registrador ignora los correos repetidos.
  static MarcaDeCorreo? desdeTexto(String texto) {
    final partes = RegExp(r'^(\d+)\|(\d+)\|(.+)$').firstMatch(texto);
    final validez = int.tryParse(partes?.group(1) ?? '');
    final uid = int.tryParse(partes?.group(2) ?? '');
    if (partes == null || validez == null || uid == null) return null;
    return MarcaDeCorreo(buzon: partes.group(3)!, validez: validez, uid: uid);
  }

  /// Cómo se guarda en los ajustes.
  String get texto => '$validez|$uid|$buzon';

  /// True si la marca vale para [otro]. Una validez 0 significa "el servidor no la dijo".
  bool sirvePara(BuzonDeCorreo otro) => validez > 0 && validez == otro.validez && buzon == otro.nombre;
}

/// Un grupo de correos traídos juntos. Primero se registran y DESPUÉS se guarda la [marca].
class TandaDeCorreos {
  const TandaDeCorreos({
    required this.correos,
    required this.marca,
    required this.gigantes,
    required this.descartados,
  });

  /// Los correos de la tanda, del más antiguo al más nuevo.
  final List<CorreoRecibido> correos;

  /// Hasta dónde queda leído al terminar esta tanda.
  final MarcaDeCorreo marca;

  /// Cuántos no se bajaron por pesar más que [tamanoMaximoDeCorreo].
  final int gigantes;

  /// Cuántos se bajaron pero no se pudieron usar: venían de otro remitente, vacíos o con un
  /// error al convertirlos. La marca TAMBIÉN pasa por encima de estos: el mismo correo daría
  /// el mismo error siempre, y esperarlo dejaría sin leer todos los que llegaron después.
  final int descartados;
}

/// Un buzón ya abierto en modo solo lectura. Las pruebas usan uno de mentira.
abstract class BuzonDeCorreo {
  String get nombre;

  /// El UIDVALIDITY del buzón (ver [MarcaDeCorreo]). 0 si el servidor no lo dijo.
  int get validez;

  /// Los números (UID) de los correos que cumplen el [criterio] de búsqueda.
  Future<List<int>> buscar(String criterio);

  /// Cuánto pesa cada correo, sin descargarlo.
  Future<List<({int? uid, int? peso})>> pesos(List<int> uids);

  /// Descarga esos correos. Los que no se pueden usar no vienen en la respuesta.
  Future<List<CorreoRecibido>> bajar(List<int> uids);
}

/// Lo que la app necesita del correo. Las pruebas usan una versión de mentira.
abstract class ClienteCorreo {
  /// Comprueba que se puede entrar con ese correo y contraseña. Lanza [ErrorDeCorreo] si no.
  Future<void> probar({required String usuario, required String clave});

  /// Entra al correo, abre el buzón en modo solo lectura, hace [tarea] con él y siempre
  /// cierra la conexión al terminar. Lanza [ErrorDeCorreo] si no se pudo entrar o se cortó.
  Future<T> conBuzon<T>({
    required String usuario,
    required String clave,
    required Future<T> Function(BuzonDeCorreo buzon) tarea,
  });
}

/// Cuántos correos se traen juntos. Pocos, para que un corte de internet haga perder poco
/// avance.
const correosPorTanda = 20;

const _meses = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/// True si [direccion] se puede escribir en una búsqueda. Solo letras sin tilde, números y
/// los signos normales de un correo: así ninguna puede colar comillas, espacios, barras ni
/// saltos de línea, que el servidor leería como otra orden.
bool esDireccionSegura(String direccion) =>
    RegExp(r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+$').hasMatch(direccion);

/// Escribe la búsqueda que se le pide al servidor: los correos de cualquiera de los
/// [remitentes], desde el día [desde] y con número mayor que [despuesDe]. Las direcciones
/// que no son seguras se dejan fuera. Null si no queda ninguna: no hay nada que buscar.
String? criterioDeBusqueda(Iterable<String> remitentes, {required DateTime desde, int despuesDe = 0}) {
  final partes = [
    for (final direccion in remitentes)
      if (esDireccionSegura(direccion)) 'FROM "$direccion"',
  ];
  if (partes.isEmpty) return null;
  // "OR" une exactamente DOS condiciones. Para más, la segunda es a su vez otro "OR":
  // OR a OR b c.
  final deAlguno = partes.reversed.reduce((resto, parte) => 'OR $parte $resto');
  final dia = '${desde.day}-${_meses[desde.month - 1]}-${desde.year}';
  return '${despuesDe > 0 ? 'UID ${despuesDe + 1}:* ' : ''}$deAlguno SINCE $dia';
}

/// Trae TODOS los correos pendientes de un [buzon], por tandas y del más antiguo al más
/// nuevo. Con una [marca] que sirve para ese buzón, solo los posteriores a ella; sin marca,
/// desde el día [desde].
///
/// No guarda nada: quien la usa registra cada tanda y luego guarda su marca. Si algo se
/// corta a la mitad, la próxima vez se sigue desde la última marca guardada.
Stream<TandaDeCorreos> tandasDeCorreo(
  BuzonDeCorreo buzon, {
  required Iterable<String> remitentes,
  required DateTime desde,
  MarcaDeCorreo? marca,
}) async* {
  final leidoHasta = marca != null && marca.sirvePara(buzon) ? marca.uid : 0;
  final criterio = criterioDeBusqueda(remitentes, desde: desde, despuesDe: leidoHasta);
  if (criterio == null) return;
  // "UID n:*" devuelve siempre al menos el último correo, aunque su número sea menor que n.
  // Por eso se vuelve a filtrar aquí.
  final pendientes = (await buzon.buscar(criterio)).where((uid) => uid > leidoHasta).toSet().toList()..sort();

  for (var i = 0; i < pendientes.length; i += correosPorTanda) {
    final uids = pendientes.sublist(i, min(i + correosPorTanda, pendientes.length));
    // Primero se pregunta solo cuánto pesa cada correo. Los que pasan del tope no se bajan:
    // un correo de operación nunca es tan grande.
    final livianos = idsDeCorreosLivianos(await buzon.pesos(uids));
    final correos = [if (livianos.isNotEmpty) ...await buzon.bajar(livianos)]
      ..sort((a, b) => a.fecha.compareTo(b.fecha));
    yield TandaDeCorreos(
      correos: correos,
      marca: MarcaDeCorreo(buzon: buzon.nombre, validez: buzon.validez, uid: uids.last),
      gigantes: uids.length - livianos.length,
      descartados: livianos.length - correos.length,
    );
  }
}

/// Versión real: Gmail por IMAP (la forma estándar de leer un buzón).
class ClienteCorreoGmail implements ClienteCorreo {
  static const _servidor = 'imap.gmail.com';
  static const _puerto = 993;

  /// Entra al correo, hace [tarea] y siempre cierra la conexión al terminar.
  Future<T> _conectado<T>(String usuario, String clave, Future<T> Function(ImapClient) tarea) async {
    final cliente = ImapClient(defaultResponseTimeout: const Duration(seconds: 40));
    try {
      await cliente.connectToServer(_servidor, _puerto, isSecure: true);
      // Google muestra la contraseña de aplicación en grupos separados por espacios.
      await cliente.login(usuario.trim(), clave.replaceAll(' ', ''));
      return await tarea(cliente);
    } on ImapException catch (error) {
      throw ErrorDeCorreo(
        fallaSegunElServidor('${error.message ?? ''} ${error.details ?? ''}'),
        error.message ?? '',
      );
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
  Future<T> conBuzon<T>({
    required String usuario,
    required String clave,
    required Future<T> Function(BuzonDeCorreo buzon) tarea,
  }) =>
      _conectado(usuario, clave, (cliente) async => tarea(await BuzonImap.abrir(cliente)));
}

/// Un buzón de verdad, leído con una conexión ya abierta.
class BuzonImap implements BuzonDeCorreo {
  BuzonImap._(this._cliente, this._buzon);

  final ImapClient _cliente;
  final Mailbox _buzon;

  /// Cuánto se espera cada respuesta. Sin esto, una conexión que se queda muda dejaría la
  /// lectura colgada para siempre. Bajar los correos puede tardar más.
  static const _espera = Duration(seconds: 40);
  static const _esperaAlBajar = Duration(minutes: 2);

  static Future<BuzonImap> abrir(ImapClient cliente) async {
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
    return BuzonImap._(cliente, await cliente.examineMailbox(buzon));
  }

  @override
  String get nombre => _buzon.encodedPath;

  @override
  int get validez => _buzon.uidValidity ?? 0;

  @override
  Future<List<int>> buscar(String criterio) async {
    final hallados = await _cliente.uidSearchMessages(searchCriteria: criterio, responseTimeout: _espera);
    return hallados.matchingSequence?.toList() ?? const <int>[];
  }

  @override
  Future<List<({int? uid, int? peso})>> pesos(List<int> uids) async {
    final respuesta = await _cliente.uidFetchMessages(
      MessageSequence.fromIds(uids, isUid: true),
      '(UID RFC822.SIZE)',
      responseTimeout: _espera,
    );
    return [for (final m in respuesta.messages) (uid: m.uid, peso: m.size)];
  }

  @override
  Future<List<CorreoRecibido>> bajar(List<int> uids) async {
    // BODY.PEEK trae el correo completo SIN marcarlo como leído.
    final respuesta = await _cliente.uidFetchMessages(
      MessageSequence.fromIds(uids, isUid: true),
      '(UID BODY.PEEK[])',
      responseTimeout: _esperaAlBajar,
    );
    final correos = <CorreoRecibido>[];
    for (final mensaje in respuesta.messages) {
      final correo = _convertir(mensaje);
      if (correo != null) correos.add(correo);
    }
    return correos;
  }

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
  static const _nombre = 'clave_de_aplicacion_del_correo';

  /// Si Android falla al leerla, devuelve null: esa vez no se revisa el correo, pero no
  /// cuenta como contraseña rechazada ni se desconecta nada.
  @override
  Future<String?> leer() async {
    try {
      return await almacenSeguro.read(key: _nombre);
    } catch (error) {
      registrarFalla('No se pudo leer la contraseña del correo', error);
      return null;
    }
  }

  @override
  Future<void> guardar(String clave) => almacenSeguro.write(key: _nombre, value: clave);

  @override
  Future<void> borrar() async {
    try {
      await almacenSeguro.delete(key: _nombre);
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
