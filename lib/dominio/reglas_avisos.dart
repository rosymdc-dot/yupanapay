// Qué hace: las REGLAS para registrar un aviso ya leído: saber si el nombre del aviso es
//           el del dueño de la app (dinero entre sus cuentas), armar la "seña" que permite
//           notar un aviso repetido, y escribir la nota del movimiento. No guarda nada:
//           solo decide.
// Lenguaje: Dart.
import 'lectores_mensajes.dart';
import 'modelos.dart';

/// Cuánto pueden separarse dos avisos de la misma operación (el SMS del banco y la
/// notificación de Yape) para considerarlos una sola.
const ventanaParaUnirAvisos = Duration(minutes: 5);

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
///   "…TORRES RUI").
bool esMiNombre(String personaDelAviso, String miNombre) {
  final mias = _palabras(miNombre).map((p) => p.replaceAll('*', '')).toSet();
  final delAviso = _palabras(personaDelAviso);
  if (mias.length < 2 || delAviso.length < 2) return false;
  var completas = 0; // palabras que calzan enteras (no solo por su comienzo)
  for (var i = 0; i < delAviso.length; i++) {
    final palabra = delAviso[i].replaceAll('*', '');
    if (mias.contains(palabra)) {
      completas++;
      continue;
    }
    final esUltima = i == delAviso.length - 1;
    final puedeEstarCortada =
        delAviso[i].endsWith('*') || palabra.length == 1 || (esUltima && palabra.length >= 3);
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

/// Los avisos que pueden hablar de UNA misma operación: enviar dinero desde mi Banco de la
/// Nación. El banco avisa por SMS y por correo; y si el dinero fue a mi propio Yape, Yape
/// avisa además que lo recibí.
const _avisosDeUnEnvioDelBanco = {
  FormatoAviso.bnTransferenciaEnviada,
  FormatoAviso.correoBnTransferenciaEnviada,
  FormatoAviso.yapeRecibidoDesdeBanco,
};

/// True si un aviso [nuevo] puede ser otra cara de una operación que ya tiene anotados los
/// avisos [yaJuntados]. Deben ser todos del mismo grupo y no puede repetirse el formato
/// (dos SMS "enviaste" son dos envíos distintos, no el mismo).
bool puedeSerLaMismaOperacion(FormatoAviso nuevo, Set<FormatoAviso?> yaJuntados) =>
    _avisosDeUnEnvioDelBanco.contains(nuevo) &&
    yaJuntados.isNotEmpty &&
    yaJuntados.every(_avisosDeUnEnvioDelBanco.contains) &&
    !yaJuntados.contains(nuevo);

/// Frases con las que empiezan los correos de operaciones. Si un correo no se pudo leer
/// pero trae una de ellas, vale la pena avisar; si no, es publicidad u otra cosa y se ignora.
bool pareceCorreoDeOperacion(String texto) =>
    texto.contains('¡Acabas de yapear') || texto.contains('Su operación fue realizada con éxito');

/// Nota del movimiento cuando se unen el SMS del banco ("enviaste") y la notificación de
/// Yape ("recibiste") de una misma operación.
const notaBancoAYape = 'De mi Banco de la Nación a mi Yape';

/// True si este aviso es el lado "recibí en Yape" de un envío desde mi banco: es el único
/// caso visto en que una sola operación genera dos avisos.
bool esLlegadaAYapeDesdeBanco(AvisoLeido aviso) => aviso.formato == FormatoAviso.yapeRecibidoDesdeBanco;

/// True si este aviso es el lado "salió de mi banco".
bool esSalidaDeMiBanco(AvisoLeido aviso) => aviso.formato == FormatoAviso.bnTransferenciaEnviada;

/// Categoría con la que entra un movimiento registrado solo (la persona la cambia al revisar).
String categoriaInicialDe(TipoMovimiento tipo) => tipo == TipoMovimiento.gasto ? 'otros' : 'otros_ingresos';
