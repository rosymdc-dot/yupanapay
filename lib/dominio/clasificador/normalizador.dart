// Qué hace: deja los textos en una forma COMPARABLE, para que "Menú", "MENU" y "menus" se
//           reconozcan como la misma palabra. Es la base del clasificador: si dos textos
//           iguales no quedan iguales aquí, la app no puede aprender de ellos.
// Lenguaje: Dart.

// Las dos listas van en el mismo orden: la letra 1 de arriba se cambia por la 1 de abajo.
const _conTilde = 'áàäâãéèëêíìïîóòöôõúùüûñçÁÀÄÂÃÉÈËÊÍÌÏÎÓÒÖÔÕÚÙÜÛÑÇ';
const _sinTilde = 'aaaaaeeeeiiiiooooouuuuncAAAAAEEEEIIIIOOOOOUUUUNC';

/// Tildes sueltas: algunos teclados mandan "é" como una "e" seguida de la tilde aparte.
final _tildesSueltas = RegExp(r'[\u0300-\u036F]');

/// "s/", "s/." y "pen" (la moneda), solo como palabra: "pensión" no debe perder su comienzo.
final _moneda = RegExp(r'(?<![a-z])(?:s/\.?|pen(?![a-z]))');

/// "papá", "papás" y "mi papa": aquí la tilde (o el "mi") cambia el significado. Sin esto, el papá
/// y la papa de comer serían la misma palabra. Se busca antes de quitar las tildes.
final _papa = RegExp(
  r'(?<![a-zñáéíóú])(?:pap(?:á|à|a[\u0300\u0301])|(?<=(?<![a-zñáéíóú])mis?\s+)papa)(s?)(?![a-zñáéíóú])',
);

/// Palabras que no ayudan a saber en qué se gastó.
const _vacias = {
  // Palabras de enlace.
  'a', 'al', 'ante', 'con', 'de', 'del', 'desde', 'en', 'entre', 'hacia', 'hasta', 'para',
  'por', 'sin', 'sobre', 'tras', 'el', 'la', 'los', 'las', 'un', 'una', 'unos', 'unas', 'lo',
  'mi', 'mis', 'me', 'te', 'se', 'su', 'sus', 'y', 'o', 'u', 'que', 'fue', 'era', 'es', 'son',
  // Palabras de pagar: están en casi todos los gastos, así que no distinguen ninguno.
  'soles', 'sol', 'pago', 'pague', 'pagar', 'gaste', 'gastar', 'compre', 'comprar', 'yape',
  'yapeo', 'yapee', 'plin', 'transferencia', 'enviada',
};

/// Quita las tildes sin cambiar mayúsculas ni minúsculas: "Almuérzo" → "Almuerzo".
///
/// La ñ también pierde su tilde ("mañana" → "manana"). Es a propósito: mucha gente escribe
/// sin ñ en el celular, y lo que importa es que las dos formas terminen iguales.
String sinTildes(String texto) {
  final limpio = StringBuffer();
  for (final letra in texto.replaceAll(_tildesSueltas, '').split('')) {
    final i = _conTilde.indexOf(letra);
    limpio.write(i >= 0 ? _sinTilde[i] : letra);
  }
  return limpio.toString();
}

/// Las palabras de un texto que sirven para clasificarlo, en orden: sin tildes, montos,
/// números, signos, palabras vacías ni letras sueltas.
///
/// `"Invité a ALMORZAR a una amiga, S/ 20!!"` → `[invite, almorzar, amiga]`
///
/// "papá" sale como "papi", para no confundirse con la papa de comer.
List<String> palabrasUtiles(String? texto) => sinTildes(
      (texto ?? '').toLowerCase().replaceAllMapped(_papa, (m) => 'papi${m.group(1)}'),
    )
    .replaceAll(_moneda, ' ')
    .split(RegExp('[^a-z]+'))
    .where((p) => p.length > 1 && !_vacias.contains(p))
    .toList();

/// El nombre de a quién se pagó, siempre escrito igual: `"ROSA D."` → `"rosa d"`.
/// Es la llave con la que la app recuerda a cada persona o negocio. Null si no hay nombre.
String? normalizarNombre(String? nombre) {
  final limpio = sinTildes((nombre ?? '').toLowerCase()).replaceAll(RegExp('[^a-z0-9]+'), ' ').trim();
  return limpio.isEmpty ? null : limpio;
}

/// "menus" → "menu", pero solo si "menu" está en el [vocabulario] conocido. No se intenta
/// nada más: cortar mal una palabra ("mes" → "me") haría reglas falsas.
String enSingular(String palabra, Set<String> vocabulario) {
  if (vocabulario.contains(palabra)) return palabra;
  for (final plural in const ['es', 's']) {
    if (!palabra.endsWith(plural)) continue;
    final raiz = palabra.substring(0, palabra.length - plural.length);
    if (vocabulario.contains(raiz)) return raiz;
  }
  return palabra;
}
