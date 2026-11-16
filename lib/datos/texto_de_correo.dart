// Qué hace: convierte un correo que viene "con diseño" (en HTML, el lenguaje de las páginas
//           web) en texto simple, como el que se ve al leerlo. Los lectores de correos
//           trabajan sobre ese texto simple. También fija los TOPES de tamaño: un correo
//           enorme o raro se descarta o se recorta, para que no cuelgue la app.
// Lenguaje: Dart.

/// Un correo más pesado que esto (en bytes) ni se descarga. Los correos reales de Yape y del
/// banco pesan mucho menos; uno más grande trae adjuntos o no es una operación.
const tamanoMaximoDeCorreo = 500 * 1024;

/// Lo más largo (en letras) que puede ser el HTML que se convierte a texto.
const largoMaximoDeHtml = 600 * 1000;

/// Lo más largo (en letras) que puede ser el texto que se le pasa a los lectores.
const largoMaximoDeTextoDeCorreo = 20000;

/// Recorta el texto de un correo a [largoMaximoDeTextoDeCorreo].
String textoDeCorreoAcotado(String texto) =>
    texto.length <= largoMaximoDeTextoDeCorreo ? texto : texto.substring(0, largoMaximoDeTextoDeCorreo);

/// Letras y signos que el HTML escribe con un nombre (por ejemplo "&aacute;" es "á").
const _nombres = {
  'nbsp': ' ', 'amp': '&', 'lt': '<', 'gt': '>', 'quot': '"', 'apos': "'", //
  'aacute': 'á', 'eacute': 'é', 'iacute': 'í', 'oacute': 'ó', 'uacute': 'ú',
  'Aacute': 'Á', 'Eacute': 'É', 'Iacute': 'Í', 'Oacute': 'Ó', 'Uacute': 'Ú',
  'ntilde': 'ñ', 'Ntilde': 'Ñ', 'uuml': 'ü', 'Uuml': 'Ü',
  'iexcl': '¡', 'iquest': '¿', 'ordm': 'º', 'ordf': 'ª', 'deg': '°',
};

/// Quita las etiquetas HTML y deja el texto, con un salto de línea donde el correo cambia de
/// renglón (fin de párrafo, de fila de tabla, etc.).
String htmlATexto(String html) {
  if (html.length > largoMaximoDeHtml) html = html.substring(0, largoMaximoDeHtml);
  // Un código de letra inventado (fuera de lo que existe) se deja tal cual, sin fallar.
  String letra(int? codigo, String original) =>
      (codigo == null || codigo <= 0 || codigo > 0x10FFFF || (codigo >= 0xD800 && codigo <= 0xDFFF))
          ? original
          : String.fromCharCode(codigo);
  var texto = html
      // Partes que no son texto para leer: estilos, programas y comentarios.
      .replaceAll(RegExp(r'<(style|script|head)\b[^>]*>.*?</\1>', caseSensitive: false, dotAll: true), ' ')
      .replaceAll(RegExp(r'<!--.*?-->', dotAll: true), ' ')
      // Los saltos de línea del archivo no significan nada en HTML.
      .replaceAll(RegExp(r'[\r\n\t]+'), ' ')
      // Donde termina un renglón se pone un salto de línea de verdad.
      .replaceAll(RegExp(r'<br\s*/?>|</(p|div|tr|li|table|h[1-6])\s*>', caseSensitive: false), '\n')
      // Entre celdas de una misma fila, un espacio.
      .replaceAll(RegExp(r'</(td|th)\s*>', caseSensitive: false), ' ')
      // El resto de etiquetas se quita.
      .replaceAll(RegExp(r'<[^>]+>'), '');

  // Letras escritas con nombre (&aacute;) o con número (&#225; o &#xE1;).
  texto = texto.replaceAllMapped(RegExp(r'&(#x[0-9a-fA-F]+|#\d+|[a-zA-Z]+);'), (m) {
    final clave = m.group(1)!;
    if (clave.startsWith('#x')) {
      return letra(int.tryParse(clave.substring(2), radix: 16), m.group(0)!);
    }
    if (clave.startsWith('#')) {
      return letra(int.tryParse(clave.substring(1)), m.group(0)!);
    }
    return _nombres[clave] ?? m.group(0)!;
  });

  // Se ordena: sin espacios repetidos ni renglones vacíos.
  final ordenado = texto
      .split('\n')
      .map((linea) => linea.replaceAll(RegExp('[  ]+'), ' ').trim())
      .where((linea) => linea.isNotEmpty)
      .join('\n');
  return textoDeCorreoAcotado(ordenado);
}
