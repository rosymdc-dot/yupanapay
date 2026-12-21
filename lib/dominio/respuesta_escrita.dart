// Qué hace: entiende lo que la persona ESCRIBIÓ al responder "¿En qué fue?" desde la
//           notificación ("almuerzo", "pasaje", "cine") y dice a qué categoría va. Regla de
//           Patrick: se clasifica aunque no sea seguro, porque el gasto queda "por revisar"
//           y una categoría aproximada ayuda a recordar en qué fue. No guarda nada.
// Lenguaje: Dart.
import 'clasificador/clasificador.dart';
import 'clasificador/normalizador.dart';
import 'modelos.dart';

/// La categoría (su id) que quiso decir la persona con [escrito], o null si no hay ninguna pista.
///
/// - [clasificador]: el de gastos, con lo que la persona ya le enseñó.
/// - [categorias]: las categorías de gasto que existen (id y nombre).
String? categoriaDeLoEscrito(
  String escrito, {
  required Clasificador clasificador,
  required List<Categoria> categorias,
}) {
  // 1. Escribió el nombre de una categoría ("comida", "Salud").
  final limpio = sinTildes(escrito.trim().toLowerCase());
  for (final c in categorias) {
    if (sinTildes(c.nombre.toLowerCase()) == limpio) return c.id;
  }
  // 2. Por las palabras ("cine" es Ocio). Con empate se toma la primera: total, queda por revisar.
  return clasificador.clasificar(texto: escrito).opciones.firstOrNull?.categoriaId;
}
