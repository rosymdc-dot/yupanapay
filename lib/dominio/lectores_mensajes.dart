// Qué hace: los LECTORES de mensajes. Reciben el texto de un aviso (una notificación de
//           Yape, un SMS del Banco de la Nación o uno de sus correos) y sacan los datos: si es ingreso o gasto,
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

/// Por dónde llegó un aviso. Un mismo pago puede llegar por los tres.
enum CanalAviso {
  /// La notificación de la propia app (Yape, la app del banco).
  app,
  sms,
  correo,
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

  // Correos (Fase 3):
  correoYapePagoEnviado,
  correoBnTransferenciaEnviada,
}

extension FormatoAvisoTexto on FormatoAviso {
  String get etiqueta => switch (this) {
        FormatoAviso.yapeRecibidoConCodigo => 'Yape: pago recibido',
        FormatoAviso.yapeRecibidoDesdeBanco => 'Yape: pago recibido desde un banco',
        FormatoAviso.bnTransferenciaRecibida => 'Banco de la Nación: transferencia recibida',
        FormatoAviso.bnTransferenciaEnviada => 'Banco de la Nación: transferencia enviada',
        FormatoAviso.correoYapePagoEnviado => 'Correo de Yape: pago que hiciste',
        FormatoAviso.correoBnTransferenciaEnviada => 'Correo del Banco de la Nación: transferencia enviada',
      };

  /// True si este formato es de un correo (y no de una notificación o SMS).
  bool get esCorreo =>
      this == FormatoAviso.correoYapePagoEnviado || this == FormatoAviso.correoBnTransferenciaEnviada;

  /// Si el dinero entró o salió.
  TipoMovimiento get tipo => switch (this) {
        FormatoAviso.yapeRecibidoConCodigo ||
        FormatoAviso.yapeRecibidoDesdeBanco ||
        FormatoAviso.bnTransferenciaRecibida =>
          TipoMovimiento.ingreso,
        FormatoAviso.bnTransferenciaEnviada ||
        FormatoAviso.correoYapePagoEnviado ||
        FormatoAviso.correoBnTransferenciaEnviada =>
          TipoMovimiento.gasto,
      };

  /// True si el mensaje trae escrita la hora de la operación.
  bool get diceLaHora => tipo == TipoMovimiento.gasto;

  /// Por dónde llega este formato. Yape avisa con su app; el banco, por SMS y por correo.
  CanalAviso get canal => switch (this) {
        FormatoAviso.yapeRecibidoConCodigo || FormatoAviso.yapeRecibidoDesdeBanco => CanalAviso.app,
        FormatoAviso.bnTransferenciaRecibida || FormatoAviso.bnTransferenciaEnviada => CanalAviso.sms,
        FormatoAviso.correoYapePagoEnviado || FormatoAviso.correoBnTransferenciaEnviada => CanalAviso.correo,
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
    this.bancoDeDestino = '',
    this.fecha,
    this.codigoSeguridad,
    this.numeroOperacion,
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

  /// A qué banco o billetera se envió el dinero. Vacío si el aviso no lo dice.
  final String bancoDeDestino;

  /// Número de operación, si viene (los correos lo traen). Identifica la operación.
  final String? numeroOperacion;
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
  final entero = leerAviso(texto) ?? leerCorreo(texto);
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
/// decimales.
///
/// La coma se acepta solo como separador de miles y tal como la escribe el Banco de la
/// Nación en un mensaje real: "1,000.00", con grupos de tres cifras y los dos decimales.
/// Algo como "10,50" o "1,000" se puede entender de dos maneras: devuelve null.
int? _aCentimos(String monto) {
  final conMiles = RegExp(r'^[1-9]\d{0,2}(?:,\d{3}){1,2}\.\d{2}$').hasMatch(monto);
  final partes = RegExp(r'^(\d{1,9})(?:\.(\d{1,2}))?$').firstMatch(conMiles ? monto.replaceAll(',', '') : monto);
  if (partes == null) return null;
  final soles = int.parse(partes.group(1)!);
  final decimales = (partes.group(2) ?? '').padRight(2, '0');
  final centimos = soles * 100 + int.parse(decimales);
  return centimos > 0 ? centimos : null;
}

/// Un monto tal como aparece en los mensajes vistos: números con punto decimal opcional, y
/// comas de miles. Aquí solo se separa del resto del texto; [_aCentimos] revisa que esté
/// bien escrito.
const _monto = r'(\d[\d,]*(?:\.\d+)?)';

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

/// Ejemplos reales: "Efectuaste un(a) Transf. a Contacto en/via Banca Movil de S/ 53.00 el
/// 08/11/2026 15:30:08. Si no reconoces la oper. llama al 5192000 Anexo 93120" y lo mismo
/// con "Transf. Interb. Inm" (la transferencia inmediata a otro banco).
/// Este aviso NO dice a quién se le envió el dinero.
final _expBnEnviada = RegExp(
  '^Efectuaste un\\(a\\) Transf\\. (?:a Contacto|Interb\\. Inm) en/via Banca Movil de S/ ?$_monto '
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

// ══ Correos (Fase 3) ══
//
// Un correo no es una frase: es una lista de "etiqueta: valor" (Monto, Fecha, Nombre del
// Beneficiario…). Se lee buscando cada etiqueta conocida y tomando lo que hay hasta la
// siguiente. Igual que con los avisos: si falta una etiqueta importante o un valor no tiene
// la forma esperada, el correo NO se reconoce.
//
// Escritos con los dos correos reales que pegó Ismael (15 nov 2026), copiados desde Gmail.
// Pendiente de comprobar: que el texto llegue igual cuando la app lo lea sola del correo.

/// Lee el texto de un correo de Yape o del Banco de la Nación. Devuelve null si no calza
/// con ninguno de los correos conocidos.
AvisoLeido? leerCorreo(String texto) {
  final limpio = _limpiar(texto);
  if (limpio.isEmpty) return null;
  return _correoYapePagoEnviado(limpio) ?? _correoBnTransferenciaEnviada(limpio);
}

/// Separa un texto en "etiqueta → valor" usando la lista de etiquetas conocidas. El valor
/// de cada etiqueta es lo que hay entre ella y la siguiente etiqueta que aparezca.
Map<String, String> _campos(String texto, List<String> etiquetas) {
  final encontradas = <({int inicio, int fin, String etiqueta})>[];
  for (final etiqueta in etiquetas) {
    final lugar = RegExp('${RegExp.escape(etiqueta)}:? ?').firstMatch(texto);
    if (lugar != null) encontradas.add((inicio: lugar.start, fin: lugar.end, etiqueta: etiqueta));
  }
  encontradas.sort((a, b) => a.inicio.compareTo(b.inicio));
  final campos = <String, String>{};
  for (var i = 0; i < encontradas.length; i++) {
    final hasta = i + 1 < encontradas.length ? encontradas[i + 1].inicio : texto.length;
    if (hasta < encontradas[i].fin) continue; // dos etiquetas encimadas: no es confiable
    campos[encontradas[i].etiqueta] = texto.substring(encontradas[i].fin, hasta).trim();
  }
  return campos;
}

/// Convierte "S/ 4.00" a céntimos. Null si no tiene esa forma.
int? _solesACentimos(String? valor) {
  final m = valor == null ? null : RegExp('^S/ ?$_monto\$').firstMatch(valor);
  return m == null ? null : _aCentimos(m.group(1)!);
}

/// Arma una fecha solo si existe de verdad (no acepta 31 de febrero ni 25 horas).
DateTime? _fechaValida(int anio, int mes, int dia, int hora, int minuto, [int segundo = 0]) {
  if (mes < 1 || mes > 12 || hora > 23 || minuto > 59 || segundo > 59) return null;
  final fecha = DateTime(anio, mes, dia, hora, minuto, segundo);
  return fecha.day == dia && fecha.month == mes ? fecha : null;
}

/// El primer "código" (letras y números seguidos) de un valor. Sirve para el número de
/// operación, que puede venir seguido del pie del correo.
String? _primerCodigo(String? valor) {
  final m = valor == null ? null : RegExp(r'^[0-9A-Za-z]{4,}').firstMatch(valor);
  return m?.group(0);
}

// ── Correo de Yape: "¡Acabas de yapear exitosamente!" (un pago que hizo la persona) ──

const _mesesDelAnio = [
  'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', //
  'julio', 'agosto', 'setiembre', 'octubre', 'noviembre', 'diciembre',
];

/// Ejemplo real: "15 noviembre 2026 - 12:54 p. m."
final _expFechaCorreoYape = RegExp(r'^(\d{1,2}) ([a-z]+) (\d{4}) - (\d{1,2}):(\d{2}) ([ap])\. ?m\.');

AvisoLeido? _correoYapePagoEnviado(String texto) {
  if (!texto.contains('¡Acabas de yapear exitosamente!')) return null;
  final campos = _campos(texto, const [
    'Monto de yapeo*',
    'Yapero',
    'Tu número de celular',
    'Fecha y Hora de la operación',
    'Celular del Beneficiario',
    'Nombre del Beneficiario',
    'Nº de operación',
  ]);
  final centimos = _solesACentimos(campos['Monto de yapeo*']);
  final beneficiario = campos['Nombre del Beneficiario'] ?? '';
  final f = _expFechaCorreoYape.firstMatch(campos['Fecha y Hora de la operación'] ?? '');
  if (centimos == null || beneficiario.isEmpty || f == null) return null;

  var mes = _mesesDelAnio.indexOf(f.group(2)!) + 1;
  if (f.group(2) == 'septiembre') mes = 9;
  var hora = int.parse(f.group(4)!);
  if (hora < 1 || hora > 12) return null;
  // Hora de reloj de 12: las 12 a. m. son las 0, y de 1 a 11 p. m. se suman 12.
  if (f.group(6) == 'p' && hora != 12) hora += 12;
  if (f.group(6) == 'a' && hora == 12) hora = 0;
  final fecha = _fechaValida(int.parse(f.group(3)!), mes, int.parse(f.group(1)!), hora, int.parse(f.group(5)!));
  if (fecha == null) return null;

  return AvisoLeido(
    fuente: FuenteAviso.yape,
    formato: FormatoAviso.correoYapePagoEnviado,
    tipo: TipoMovimiento.gasto,
    montoCentimos: centimos,
    persona: beneficiario,
    fecha: fecha,
    numeroOperacion: _primerCodigo(campos['Nº de operación']),
  );
}

// ── Correo del Banco de la Nación: "CONSTANCIA DE OPERACIÓN - APP MÓVIL" ──

/// Ejemplo real: "15/11/2026 12:54:04"
final _expFechaCorreoBn = RegExp(r'^(\d{2})/(\d{2})/(\d{4}) (\d{2}):(\d{2}):(\d{2})$');

AvisoLeido? _correoBnTransferenciaEnviada(String texto) {
  if (!texto.contains('Su operación fue realizada con éxito')) return null;
  final campos = _campos(texto, const [
    'Canal empleado',
    'Tipo de Operación',
    'Cuenta origen',
    'Banco Destino',
    'Celular Destino',
    'Nombre del Beneficiario',
    'Importe transferido',
    'Comisión Origen',
    'Comisión Destino',
    'ITF',
    'Importe total cargado en cuenta origen',
    'Fecha y hora de operación',
    'Número de Transferencia',
    'Número de operación',
    'Medio de Seguridad',
  ]);
  // Solo se conoce este tipo de operación. Otro (pago de servicio, retiro…) no se adivina.
  if (campos['Tipo de Operación'] != 'Transferencia a Contacto') return null;
  // Lo que de verdad salió de la cuenta: el importe más comisiones e impuestos.
  final centimos = _solesACentimos(campos['Importe total cargado en cuenta origen']);
  final beneficiario = campos['Nombre del Beneficiario'] ?? '';
  final f = _expFechaCorreoBn.firstMatch(campos['Fecha y hora de operación'] ?? '');
  if (centimos == null || beneficiario.isEmpty || f == null) return null;
  int n(int grupo) => int.parse(f.group(grupo)!);
  final fecha = _fechaValida(n(3), n(2), n(1), n(4), n(5), n(6));
  if (fecha == null) return null;

  return AvisoLeido(
    fuente: FuenteAviso.bancoNacion,
    formato: FormatoAviso.correoBnTransferenciaEnviada,
    tipo: TipoMovimiento.gasto,
    montoCentimos: centimos,
    persona: beneficiario,
    bancoDeDestino: campos['Banco Destino'] ?? '',
    fecha: fecha,
    numeroOperacion: _primerCodigo(campos['Número de operación']),
  );
}

// ── Antes de compartir un mensaje ──

/// Tapa con X los números largos (cuentas, tarjetas, DNI, celulares) para poder pasar un
/// mensaje y pedir que se agregue su formato. Montos, fechas y horas quedan igual: sus cifras
/// van separadas por comas, puntos, barras o dos puntos, o en grupos cortos.
String taparNumerosLargos(String texto) => texto.replaceAllMapped(
      RegExp(r'\d{3,}(?:[ -]\d{3,})+|\d{6,}'),
      (m) => m[0]!.replaceAll(RegExp(r'\d'), 'X'),
    );
