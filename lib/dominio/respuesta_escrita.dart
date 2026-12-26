// Qué hace: entiende lo que la persona ESCRIBIÓ al responder "¿En qué fue?" desde la
//           notificación ("almuerzo", "18.50 pasaje", "comida con Ana") y dice a qué categoría
//           va y si está corrigiendo el monto. Regla de Patrick: se clasifica aunque no sea
//           seguro, porque el gasto queda "por revisar" y una categoría aproximada ayuda a
//           recordar en qué fue. No guarda nada.
// Lenguaje: Dart.
import 'clasificador/clasificador.dart';
import 'clasificador/normalizador.dart';
import 'clasificador/reglas_iniciales.dart' show idCategoriaOtros;
import 'intenciones.dart';
import 'modelos.dart';

/// Un número escrito claramente como plata: con "S/", con "soles" o con dos decimales.
final _montoClaro = RegExp(
  r'(?<![a-z])s/\.?\s*\d|\d\s*(?:soles|sol|s/)(?![a-z])|\d[.,]\d{2}(?![.,]?\d)',
  caseSensitive: false,
);

final _numero = RegExp(r'\d(?:[\d.,]*\d)?');

/// El monto (en céntimos) que la persona escribió para corregir el anotado, o null si no hay uno
/// claro. Un entero suelto no cuenta: en "2 panes" el 2 no es plata. Con más de un número tampoco:
/// en "3 panes a 1.50" lo pagado fue otra cosa.
int? montoDeLoEscrito(String escrito) {
  if (_numero.allMatches(escrito).length != 1 || !_montoClaro.hasMatch(escrito)) return null;
  final intencion = entenderFrase(escrito);
  return intencion is RegistrarGasto && !intencion.pareceIngreso ? intencion.montoCentimos : null;
}

/// La categoría (su id) que quiso decir la persona con [escrito], o null si no hay ninguna pista.
///
/// - [clasificador]: el de gastos, con lo que la persona ya le enseñó.
/// - [categorias]: las categorías de gasto que existen (id y nombre).
String? categoriaDeLoEscrito(
  String escrito, {
  required Clasificador clasificador,
  required List<Categoria> categorias,
}) {
  // 1. Escribió solo el nombre de una categoría ("comida", "Salud").
  final limpio = sinTildes(escrito.trim().toLowerCase());
  for (final c in categorias) {
    if (sinTildes(c.nombre.toLowerCase()) == limpio) return c.id;
  }
  // 2. Lo nombró junto a otras palabras ("comida con Ana"). "Otros" no cuenta aquí: en "otros
  //    pasajes" es una palabra cualquiera.
  final nombrada = _categoriaNombrada(escrito, categorias.where((c) => c.id != idCategoriaOtros));
  if (nombrada != null) return nombrada;
  // 3. Por las palabras ("cine" es Ocio). Con empate se toma la primera: total, queda por revisar.
  return clasificador.clasificar(texto: escrito).opciones.firstOrNull?.categoriaId;
}

/// La categoría cuyo nombre aparece completo en la frase, en palabras enteras. Si hay varias, la
/// que se nombra primero y, en el mismo lugar, la de nombre más largo.
String? _categoriaNombrada(String escrito, Iterable<Categoria> categorias) {
  final frase = ' ${palabrasUtiles(escrito).join(' ')} ';
  ({String id, int lugar, int largo})? mejor;
  for (final c in categorias) {
    final nombre = palabrasUtiles(c.nombre).join(' ');
    final lugar = nombre.isEmpty ? -1 : frase.indexOf(' $nombre ');
    if (lugar < 0) continue;
    if (mejor == null || lugar < mejor.lugar || (lugar == mejor.lugar && nombre.length > mejor.largo)) {
      mejor = (id: c.id, lugar: lugar, largo: nombre.length);
    }
  }
  return mejor?.id;
}
