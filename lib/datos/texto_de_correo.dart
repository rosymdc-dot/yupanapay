// Qué hace: convierte un correo que viene "con diseño" (en HTML, el lenguaje de las páginas
//           web) en texto simple, como el que se ve al leerlo. Los lectores de correos
//           trabajan sobre ese texto simple.
// Lenguaje: Dart.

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
      final codigo = int.tryParse(clave.substring(2), radix: 16);
      return codigo == null ? m.group(0)! : String.fromCharCode(codigo);
    }
    if (clave.startsWith('#')) {
      final codigo = int.tryParse(clave.substring(1));
      return codigo == null ? m.group(0)! : String.fromCharCode(codigo);
    }
    return _nombres[clave] ?? m.group(0)!;
  });

  // Se ordena: sin espacios repetidos ni renglones vacíos.
  return texto
      .split('\n')
      .map((linea) => linea.replaceAll(RegExp('[  ]+'), ' ').trim())
      .where((linea) => linea.isNotEmpty)
      .join('\n');
}
