// Qué hace: las REGLAS para registrar un aviso ya leído: saber si el nombre del aviso es
//           el del dueño de la app (dinero entre sus cuentas), armar la "seña" que permite
//           notar un aviso repetido, escribir la nota del movimiento sin perder lo que
//           escribió la persona, y decidir si vale la pena preguntar por un aviso que no se
//           supo leer. No guarda nada: solo decide.
// Lenguaje: Dart.
import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'extractor_monto.dart';
import 'lectores_mensajes.dart';
import 'modelos.dart';

/// Cuánto pueden separarse dos avisos de la misma operación (el SMS del banco y la
/// notificación de Yape) para considerarlos una sola.
const ventanaParaUnirAvisos = Duration(minutes: 5);

/// Dos avisos que no se entienden, con el mismo texto y separados por menos que esto, son el
/// mismo aviso entregado dos veces. Con más tiempo pueden ser dos pagos iguales.
const ventanaDeAvisoIgual = Duration(minutes: 5);

/// Deja un nombre en MAYÚSCULAS, sin tildes ni signos, separado en palabras.
/// La última palabra puede venir cortada con "*" (así los escribe Yape: "Rosa Dia*").
List<String> _palabras(String nombre) {
  const conTilde = 'ÁÉÍÓÚÜ';
  const sinTilde = 'AEIOUU';
  final mayusculas = nombre.toUpperCase();
  final limpio = StringBuffer();
  for (final letra in mayusculas.split('')) {
    final i = conTilde.indexOf(letra);
    limpio.write(i >= 0 ? sinTilde[i] : letra);
  }
  return limpio
      .toString()
      .replaceAll(RegExp(r'[^A-ZÑ* ]'), ' ')
      .split(' ')
      .where((p) => p.replaceAll('*', '').isNotEmpty)
      .toList();
}

/// True si [personaDelAviso] es el dueño de la app, cuyo nombre completo es [miNombre].
///
/// Los bancos escriben el nombre de distintas formas ("ANA TORRES", "ANA LUCIA TORRES
/// RUIZ", "Ana Tor*"). La regla: el aviso debe traer al menos dos palabras, y TODAS deben
/// estar en mi nombre completo. Tres formas de palabra incompleta también valen, si alguna
/// palabra de mi nombre empieza así:
/// - cortada con "*" (Yape: "Ana Tor*");
/// - una sola letra, que es una inicial (correo de Yape: "ANA TORRES R.");
/// - la ÚLTIMA palabra, de 3 letras o más (el correo del banco corta el nombre a 30 letras:
///   "…TORRES RUI"), o de 2 si el nombre llena justo esas 30 letras.
bool esMiNombre(String personaDelAviso, String miNombre) {
  final mias = _palabras(miNombre).map((p) => p.replaceAll('*', '')).toSet();
  final delAviso = _palabras(personaDelAviso);
  if (mias.length < 2 || delAviso.length < 2) return false;
  final llenaElEspacio = personaDelAviso.trim().length >= 30;
  var completas = 0; // palabras que calzan enteras (no solo por su comienzo)
  for (var i = 0; i < delAviso.length; i++) {
    final palabra = delAviso[i].replaceAll('*', '');
    if (mias.contains(palabra)) {
      completas++;
      continue;
    }
    final esUltima = i == delAviso.length - 1;
    final puedeEstarCortada = delAviso[i].endsWith('*') ||
        palabra.length == 1 ||
        (esUltima && (palabra.length >= 3 || llenaElEspacio));
    if (!puedeEstarCortada || !mias.any((mia) => mia.startsWith(palabra))) return false;
  }
  // Al menos una palabra debe calzar entera: solo iniciales o trozos no alcanza.
  return completas >= 1;
}

/// La "seña" de un aviso: un texto corto que es igual solo si el aviso es el mismo.
class SenaDeAviso {
  const SenaDeAviso(this.texto, {this.vigencia});
  final String texto;

  /// Por cuánto tiempo otra seña igual se considera repetida. Null = siempre.
  final Duration? vigencia;
}

/// Arma la seña de un aviso, o null si el aviso no trae nada que lo haga único.
///
/// - Transferencia enviada del banco: trae fecha y hora al segundo. Otra igual es, sin
///   duda, el mismo aviso repetido.
/// - Yape con código de seguridad: misma persona, monto y código dentro de una hora es el
///   mismo aviso (el código tiene solo 3 números, así que con más tiempo podría repetirse
///   en un pago distinto).
/// - Los otros dos formatos no traen hora ni código: dos avisos iguales pueden ser dos
///   pagos distintos, así que no tienen seña y se registran ambos.
SenaDeAviso? senaDeAviso(AvisoLeido aviso) => switch (aviso.formato) {
      FormatoAviso.bnTransferenciaEnviada =>
        SenaDeAviso('bn-enviada|${aviso.montoCentimos}|${aviso.fecha!.toIso8601String()}'),
      FormatoAviso.yapeRecibidoConCodigo => SenaDeAviso(
          'yape-codigo|${aviso.persona.toUpperCase()}|${aviso.montoCentimos}|${aviso.codigoSeguridad}',
          vigencia: const Duration(hours: 1),
        ),
      FormatoAviso.yapeRecibidoDesdeBanco || FormatoAviso.bnTransferenciaRecibida => null,
      // Los correos traen número de operación: con él no hay duda de si es el mismo.
      FormatoAviso.correoYapePagoEnviado ||
      FormatoAviso.correoBnTransferenciaEnviada =>
        aviso.numeroOperacion == null ? null : SenaDeAviso('${aviso.formato.name}|${aviso.numeroOperacion}'),
    };

const _marcaDeMonto = '|monto=';

/// Lo que se guarda en la base como seña de un aviso: la seña y, si ella no lo dice, el monto
/// del mensaje. Así, aunque la persona corrija el monto del movimiento, la segunda copia del
/// mismo pago (que trae el monto original) todavía lo encuentra.
String senaParaGuardar(AvisoLeido aviso) {
  final sena = senaDeAviso(aviso)?.texto ?? '';
  return switch (aviso.formato) {
    FormatoAviso.bnTransferenciaEnviada || FormatoAviso.yapeRecibidoConCodigo => sena,
    _ => '$sena$_marcaDeMonto${aviso.montoCentimos}',
  };
}

/// Cómo buscar (con LIKE) las señas guardadas de los avisos que decían [montoCentimos].
List<String> senasConMonto(int montoCentimos) => ['bn-enviada|$montoCentimos|%', '%$_marcaDeMonto$montoCentimos'];

final _montoEnSena = RegExp(r'^bn-enviada\|(\d+)\||^yape-codigo\|.*\|(\d+)\|\d+$|\|monto=(\d+)$');

/// El monto que decía el mensaje, según su seña guardada. Null si no se sabe (las señas de
/// versiones anteriores no siempre lo traen).
int? montoDeSena(String? sena) {
  final m = _montoEnSena.firstMatch(sena ?? '');
  return m == null ? null : int.parse(m[1] ?? m[2] ?? m[3]!);
}

/// La seña que queda de un aviso del que la persona dijo "No es un pago". No se guarda su
/// texto, solo una huella: alcanza para reconocerlo si llega igual, pero no se puede leer.
String huellaDeNoEsPago(String texto) {
  final parejo = texto.replaceAll(RegExp(r'\s+'), ' ').trim().toLowerCase();
  return 'no-es|${sha256.convert(utf8.encode(parejo))}';
}

final _montoConMoneda = RegExp(r'(?:S/\.?|\$)\s?(\d[\d.,]*)', caseSensitive: false);

/// Palabras que explican por qué un pago de verdad trae un segundo monto.
final _hablaDeSaldoOComision = RegExp(r'\bsaldo|\bdisponible|(?<!\bsin )\bcomisi[oó]n|\bITF\b', caseSensitive: false);

/// True si vale la pena preguntar por un aviso (que no es correo) que ningún lector entendió.
///
/// Tiene que traer UN monto. Con dos o más casi siempre es una promoción ("gana S/ 50 o S/ 20")
/// y no se pregunta, salvo que parezca un pago de verdad: el monto está junto a una palabra de
/// pago ("Pagaste", "Importe"…) o el mensaje habla de un saldo o una comisión. Ahí se prefiere
/// preguntar de más: un pago perdido no se nota.
bool valeLaPenaPreguntar(String texto) {
  final lectura = leerMontoDeVoucher(texto);
  if (lectura.montoSeguro != null) return true;
  final montos = {
    for (final m in _montoConMoneda.allMatches(texto))
      if (m[1]!.contains(RegExp('[1-9]'))) m[1]!.replaceAll(RegExp(r'[.,]+$'), ''),
  };
  if (montos.length <= 1) return montos.isNotEmpty;
  final juntoAPalabraDePago = lectura.candidatos.isNotEmpty && lectura.candidatos.first.pista != PistaMonto.suelto;
  return juntoAPalabraDePago || _hablaDeSaldoOComision.hasMatch(texto);
}

/// Con esto empieza, dentro de la nota, lo que la persona escribió al responder la notificación
/// (lo agrega `notaConLoEscrito`, en ui/estado/proveedores_preguntas.dart). Se busca tal cual en
/// las notas ya guardadas: no cambiarla.
const marcaDeLoEscrito = 'Escribiste: ';

/// La parte de [nota] que escribió la persona en la notificación, o vacío si no hay.
String loEscritoEn(String nota) {
  final desde = nota.indexOf(marcaDeLoEscrito);
  return desde < 0 ? '' : nota.substring(desde).trim();
}

/// Cambia la nota por [nueva] sin perder lo que la persona escribió en las [anteriores]. Si no
/// entra todo, se recorta [nueva].
String notaSinPerderLoEscrito(String nueva, Iterable<String> anteriores) {
  final escrito = anteriores.map(loEscritoEn).where((e) => e.isNotEmpty).toSet().join(' · ');
  if (escrito.isEmpty) return nueva;
  final corte = nueva.indexOf(marcaDeLoEscrito);
  final base = (corte < 0 ? nueva : nueva.substring(0, corte)).replaceAll(RegExp(r'[ ·]+$'), '');
  final espacio = largoMaximoDeTexto - escrito.length - 3;
  if (base.isEmpty || espacio <= 0) return textoAcotado(escrito);
  return '${base.length <= espacio ? base : base.substring(0, espacio)} · $escrito';
}

/// La nota con la que se guarda el movimiento de un aviso.
String notaDeAviso(AvisoLeido aviso, {required bool entreMisCuentas}) {
  if (entreMisCuentas) {
    return switch (aviso.formato) {
      FormatoAviso.bnTransferenciaRecibida => 'De otra cuenta mía al Banco de la Nación',
      _ => 'De otra cuenta mía a mi Yape',
    };
  }
  return switch (aviso.formato) {
    FormatoAviso.yapeRecibidoConCodigo || FormatoAviso.yapeRecibidoDesdeBanco => 'Yape de ${aviso.persona}',
    FormatoAviso.bnTransferenciaRecibida => 'Transferencia de ${aviso.persona}',
    FormatoAviso.bnTransferenciaEnviada => 'Transferencia enviada',
    FormatoAviso.correoYapePagoEnviado => 'Yape a ${aviso.persona}',
    FormatoAviso.correoBnTransferenciaEnviada => 'Transferencia a ${aviso.persona}',
  };
}

/// Nota cuando el dinero fue a otra cuenta propia que no es Yape.
const notaAOtraCuentaMia = 'A otra cuenta mía';

/// Frases con las que empiezan los correos de operaciones. Si un correo no se pudo leer
/// pero trae una de ellas, vale la pena avisar; si no, es publicidad u otra cosa y se ignora.
bool pareceCorreoDeOperacion(String texto) =>
    texto.contains('¡Acabas de yapear') || texto.contains('Su operación fue realizada con éxito');

/// Nota del movimiento cuando se unen el SMS del banco ("enviaste") y la notificación de
/// Yape ("recibiste") de una misma operación.
const notaBancoAYape = 'De mi Banco de la Nación a mi Yape';

/// Categoría con la que entra un movimiento registrado solo (la persona la cambia al revisar).
String categoriaInicialDe(TipoMovimiento tipo) => tipo == TipoMovimiento.gasto ? 'otros' : 'otros_ingresos';
