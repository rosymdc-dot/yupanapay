// Qué hace: los LECTORES de mensajes. Reciben el texto de un aviso (una notificación de
//           Yape o un SMS del Banco de la Nación) y sacan los datos: si es ingreso o gasto,
//           el monto, la persona y la fecha. Si el texto no calza EXACTO con un formato
//           conocido, no adivinan: devuelven "no lo reconozco".
// Lenguaje: Dart.
//
// REGLA: cada lector se escribió con mensajes reales que pegó Ismael (15 nov 2026). No se
// agrega ni se "afloja" un formato sin tener un mensaje real de ejemplo.
import 'modelos.dart';

/// De dónde llegó el aviso.
enum FuenteAviso {
  /// Notificación de la app Yape.
  yape,

  /// SMS del Banco de la Nación (número 20705).
  bancoNacion,
}

extension FuenteAvisoTexto on FuenteAviso {
  String get etiqueta => switch (this) {
        FuenteAviso.yape => 'Yape',
        FuenteAviso.bancoNacion => 'Banco de la Nación',
      };

  MetodoPago get metodo => switch (this) {
        FuenteAviso.yape => MetodoPago.yapePlin,
        FuenteAviso.bancoNacion => MetodoPago.bancoNacion,
      };
}

/// Los formatos de mensaje que la app conoce. Para agregar una variante nueva: se suma un
/// valor aquí, su lector más abajo y se anota en la lista `_lectores`.
enum FormatoAviso {
  yapeRecibidoConCodigo,
  yapeRecibidoDesdeBanco,
  bnTransferenciaRecibida,
  bnTransferenciaEnviada,
}

extension FormatoAvisoTexto on FormatoAviso {
  String get etiqueta => switch (this) {
        FormatoAviso.yapeRecibidoConCodigo => 'Yape: pago recibido',
        FormatoAviso.yapeRecibidoDesdeBanco => 'Yape: pago recibido desde un banco',
        FormatoAviso.bnTransferenciaRecibida => 'Banco de la Nación: transferencia recibida',
        FormatoAviso.bnTransferenciaEnviada => 'Banco de la Nación: transferencia enviada',
      };
}

/// Lo que un lector entendió de un aviso.
class AvisoLeido {
  const AvisoLeido({
    required this.fuente,
    required this.formato,
    required this.tipo,
    required this.montoCentimos,
    this.persona = '',
    this.bancoDeOrigen = '',
    this.fecha,
    this.codigoSeguridad,
  });

  final FuenteAviso fuente;

  /// Cuál de los formatos conocidos calzó.
  final FormatoAviso formato;

  /// Ingreso (recibiste dinero) o gasto (salió dinero).
  final TipoMovimiento tipo;
  final int montoCentimos;

  /// Quién envió el dinero. Vacío si el aviso no lo dice.
  final String persona;

  /// Desde qué banco llegó el dinero. Vacío si el aviso no lo dice.
  final String bancoDeOrigen;

  /// Fecha y hora de la operación, solo si el aviso la trae escrita. Si es null, se usará
  /// el momento en que llegó el aviso.
  final DateTime? fecha;

  /// Código de seguridad de Yape, si viene. Sirve para distinguir un pago de otro.
  final String? codigoSeguridad;
}

/// Lee un aviso. Devuelve null si ningún lector lo reconoce.
/// Si se indica la [fuente], solo se prueban los lectores de esa fuente.
AvisoLeido? leerAviso(String texto, {FuenteAviso? fuente}) {
  final limpio = _limpiar(texto);
  if (limpio.isEmpty) return null;
  for (final lector in _lectores) {
    if (fuente != null && lector.fuente != fuente) continue;
    final leido = lector.leer(limpio);
    if (leido != null) return leido;
  }
  return null;
}

/// Un aviso encontrado dentro de un texto pegado a mano.
class AvisoPegado {
  const AvisoPegado({required this.aviso, required this.fragmento, required this.sobraTexto});
  final AvisoLeido aviso;

  /// La parte del texto pegado que es el aviso.
  final String fragmento;

  /// True si en lo pegado había líneas de más (la hora, el título de la notificación…).
  final bool sobraTexto;
}

/// Para la pantalla de prueba: busca un aviso dentro de un texto PEGADO A MANO, que puede
/// traer líneas de más (por ejemplo la hora y el título "Confirmación de Pago").
/// Primero prueba el texto entero; si no calza, prueba con grupos de líneas seguidas,
/// empezando por los más largos. Devuelve null si nada calza.
///
/// Las notificaciones de verdad NO pasan por aquí: Android entrega el título y el texto
/// por separado, y ese texto debe calzar entero con [leerAviso].
AvisoPegado? leerAvisoPegado(String texto) {
  final entero = leerAviso(texto);
  if (entero != null) return AvisoPegado(aviso: entero, fragmento: _limpiar(texto), sobraTexto: false);
  final lineas = texto.split('\n').map(_limpiar).where((l) => l.isNotEmpty).take(30).toList();
  for (var cuantas = lineas.length - 1; cuantas >= 1; cuantas--) {
    for (var desde = 0; desde + cuantas <= lineas.length; desde++) {
      final fragmento = lineas.sublist(desde, desde + cuantas).join(' ');
      final aviso = leerAviso(fragmento);
      if (aviso != null) return AvisoPegado(aviso: aviso, fragmento: fragmento, sobraTexto: true);
    }
  }
  return null;
}

/// Quita espacios de más: los del inicio y el final, y los dobles de en medio (el SMS del
/// banco trae dos espacios seguidos en "en/via  Banca Movil").
String _limpiar(String texto) => texto.replaceAll(RegExp(r'[\s ]+'), ' ').trim();

/// Convierte "10", "22.1", "2.45" o "24.00" a céntimos. Yape no siempre escribe los dos
/// decimales. Cualquier otra forma (por ejemplo con comas) devuelve null: todavía no hay
/// un mensaje real que muestre cómo escriben los montos de mil soles o más.
int? _aCentimos(String monto) {
  final partes = RegExp(r'^(\d{1,7})(?:\.(\d{1,2}))?$').firstMatch(monto);
  if (partes == null) return null;
  final soles = int.parse(partes.group(1)!);
  final decimales = (partes.group(2) ?? '').padRight(2, '0');
  final centimos = soles * 100 + int.parse(decimales);
  return centimos > 0 ? centimos : null;
}

/// Un monto tal como aparece en los mensajes vistos: números con punto decimal opcional.
const _monto = r'(\d+(?:\.\d+)?)';

class _Lector {
  const _Lector(this.fuente, this.leer);
  final FuenteAviso fuente;
  final AvisoLeido? Function(String texto) leer;
}

const _lectores = <_Lector>[
  _Lector(FuenteAviso.yape, _yapeRecibidoConCodigo),
  _Lector(FuenteAviso.yape, _yapeRecibidoDesdeBanco),
  _Lector(FuenteAviso.bancoNacion, _bnTransferenciaRecibida),
  _Lector(FuenteAviso.bancoNacion, _bnTransferenciaEnviada),
];

// ── Yape ──

/// Ejemplo real: "Rosa Dia* te envió un pago por S/ 2.45. El cód. de seguridad es: 484"
final _expYapeConCodigo =
    RegExp('^(.+) te envió un pago por S/ ?$_monto\\. El cód\\. de seguridad es: (\\d+)\$');

AvisoLeido? _yapeRecibidoConCodigo(String texto) {
  final m = _expYapeConCodigo.firstMatch(texto);
  final centimos = m == null ? null : _aCentimos(m.group(2)!);
  if (m == null || centimos == null) return null;
  return AvisoLeido(
    fuente: FuenteAviso.yape,
    formato: FormatoAviso.yapeRecibidoConCodigo,
    tipo: TipoMovimiento.ingreso,
    montoCentimos: centimos,
    persona: m.group(1)!.trim(),
    codigoSeguridad: m.group(3),
  );
}

/// Ejemplo real: "Yape! ANA TORRES te envió un pago por S/ 4.00"
/// (así llega cuando el dinero viene desde un banco y no desde otro Yape).
final _expYapeDesdeBanco = RegExp('^Yape! (.+) te envió un pago por S/ ?$_monto\$');

AvisoLeido? _yapeRecibidoDesdeBanco(String texto) {
  final m = _expYapeDesdeBanco.firstMatch(texto);
  final centimos = m == null ? null : _aCentimos(m.group(2)!);
  if (m == null || centimos == null) return null;
  return AvisoLeido(
    fuente: FuenteAviso.yape,
    formato: FormatoAviso.yapeRecibidoDesdeBanco,
    tipo: TipoMovimiento.ingreso,
    montoCentimos: centimos,
    persona: m.group(1)!.trim(),
  );
}

// ── Banco de la Nación (SMS del 20705) ──

/// Ejemplo real: "Has recibido una transferencia por S/ 24.00 de ANA TORRES RUIZ desde
/// BANCO DE CREDITO DEL PERU."
final _expBnRecibida = RegExp('^Has recibido una transferencia por S/ ?$_monto de (.+) desde (.+)\\.\$');

AvisoLeido? _bnTransferenciaRecibida(String texto) {
  final m = _expBnRecibida.firstMatch(texto);
  final centimos = m == null ? null : _aCentimos(m.group(1)!);
  if (m == null || centimos == null) return null;
  return AvisoLeido(
    fuente: FuenteAviso.bancoNacion,
    formato: FormatoAviso.bnTransferenciaRecibida,
    tipo: TipoMovimiento.ingreso,
    montoCentimos: centimos,
    persona: m.group(2)!.trim(),
    bancoDeOrigen: m.group(3)!.trim(),
  );
}

/// Ejemplo real: "Efectuaste un(a) Transf. a Contacto en/via Banca Movil de S/ 53.00 el
/// 08/11/2026 15:30:08. Si no reconoces la oper. llama al 5192000 Anexo 93120"
/// Este aviso NO dice a quién se le envió el dinero.
final _expBnEnviada = RegExp(
  '^Efectuaste un\\(a\\) Transf\\. a Contacto en/via Banca Movil de S/ ?$_monto '
  'el (\\d{2})/(\\d{2})/(\\d{4}) (\\d{2}):(\\d{2}):(\\d{2})\\. Si no reconoces la oper\\. llama al .+\$',
);

AvisoLeido? _bnTransferenciaEnviada(String texto) {
  final m = _expBnEnviada.firstMatch(texto);
  final centimos = m == null ? null : _aCentimos(m.group(1)!);
  if (m == null || centimos == null) return null;
  int n(int grupo) => int.parse(m.group(grupo)!);
  final dia = n(2), mes = n(3), anio = n(4), hora = n(5), minuto = n(6), segundo = n(7);
  final fecha = DateTime(anio, mes, dia, hora, minuto, segundo);
  // Si la fecha escrita no existe (por ejemplo 31/02), DateTime la "corrige" sola a otro
  // día. En ese caso el mensaje no es confiable: mejor no reconocerlo.
  if (fecha.day != dia || fecha.month != mes || fecha.hour != hora || fecha.minute != minuto) return null;
  return AvisoLeido(
    fuente: FuenteAviso.bancoNacion,
    formato: FormatoAviso.bnTransferenciaEnviada,
    tipo: TipoMovimiento.gasto,
    montoCentimos: centimos,
    fecha: fecha,
  );
}
