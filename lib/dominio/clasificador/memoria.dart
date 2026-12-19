// Qué hace: lo que la app APRENDE de las categorías que elige la persona. No hay ningún
//           modelo: solo mira si la persona eligió lo mismo varias veces seguidas. Una
//           corrección suelta no cambia nada para siempre; tres seguidas, sí.
// Lenguaje: Dart.
import 'normalizador.dart';

/// Cuántas veces seguidas hay que elegir lo mismo para que la app lo aprenda.
const repeticionesParaAprender = 3;

/// Una categoría que la PERSONA eligió para un movimiento, o que confirmó al revisarlo.
///
/// Aquí no entra lo que la app clasificó sola: se daría la razón a sí misma. Y va una por
/// movimiento: si la persona cambia de idea, la nueva reemplaza a la anterior.
class Correccion {
  const Correccion({required this.categoriaId, required this.fecha, this.texto, this.nombre});

  final String categoriaId;

  /// Cuándo la eligió. Sirve para saber cuál es la más reciente.
  final DateTime fecha;

  /// La nota del movimiento, tal como se escribió.
  final String? texto;

  /// A quién se pagó.
  final String? nombre;
}

/// Lo que se aprendió de un nombre o de una palabra.
class Aprendido {
  const Aprendido({required this.categoriaId, required this.aciertos, required this.fallos});

  final String categoriaId;

  /// Veces que se eligió esta categoría desde que se aprendió, contando las que la enseñaron.
  final int aciertos;

  /// Veces que, después de aprenderla, se eligió otra.
  final int fallos;

  /// True si nadie la ha contradicho desde que se aprendió.
  bool get firme => fallos == 0;

  /// De 0.5 a casi 1. El "+1" evita que pocas repeticiones parezcan una certeza: con 3 vale
  /// 0.75 y con 9 vale 0.90.
  double get confianza => aciertos / (aciertos + fallos + 1);

  /// Para completar un motivo: "las últimas 3 veces" o "3 de las últimas 4 veces".
  String get veces =>
      firme ? 'las últimas $aciertos veces' : '$aciertos de las últimas ${aciertos + fallos} veces';
}

/// Qué se aprende de las categorías [elegidas], ordenadas de la más antigua a la más reciente.
/// Null si todavía no hay nada claro.
///
/// Manda la ÚLTIMA racha de [repeticionesParaAprender] o más iguales; lo anterior a ella se
/// olvida. Si después las contradicciones llegan a ser tantas como los aciertos, se descarta:
/// una regla que falla la mitad de las veces estorba más de lo que ayuda.
Aprendido? aprenderDe(List<String> elegidas) {
  var fin = elegidas.length;
  while (fin > 0) {
    final categoriaId = elegidas[fin - 1];
    var inicio = fin - 1;
    while (inicio > 0 && elegidas[inicio - 1] == categoriaId) {
      inicio--;
    }
    if (fin - inicio >= repeticionesParaAprender) {
      final aciertos = elegidas.skip(inicio).where((c) => c == categoriaId).length;
      final fallos = elegidas.length - inicio - aciertos;
      if (fallos >= aciertos) return null;
      return Aprendido(categoriaId: categoriaId, aciertos: aciertos, fallos: fallos);
    }
    fin = inicio;
  }
  return null;
}

/// Una palabra nueva que podría volverse regla, si la persona está de acuerdo.
class PalabraPropuesta {
  const PalabraPropuesta({required this.palabra, required this.categoriaId, required this.veces});

  final String palabra;
  final String categoriaId;
  final int veces;
}

/// Palabras sin regla que siempre terminaron en la misma categoría, la más repetida primero.
///
/// Solo se PROPONEN: la app no las usa hasta que la persona las acepte. Una palabra ambigua
/// convertida en regla sin preguntar clasificaría mal todo lo que venga después. Tampoco se
/// proponen las palabras del nombre de a quién se pagó: de eso ya se encarga la memoria por
/// nombre.
List<PalabraPropuesta> palabrasPropuestas(
  Iterable<Correccion> correcciones, {
  Set<String> yaConocidas = const {},
}) {
  final porPalabra = <String, List<String>>{};
  for (final correccion in correcciones) {
    final delNombre = palabrasUtiles(correccion.nombre).toSet();
    // toSet: "menú menú menú" en una sola nota cuenta una vez.
    final palabras = palabrasUtiles(correccion.texto).map((p) => enSingular(p, yaConocidas)).toSet();
    for (final palabra in palabras.difference(yaConocidas).difference(delNombre)) {
      porPalabra.putIfAbsent(palabra, () => []).add(correccion.categoriaId);
    }
  }
  return [
    for (final MapEntry(key: palabra, value: elegidas) in porPalabra.entries)
      if (elegidas.length >= repeticionesParaAprender && elegidas.toSet().length == 1)
        PalabraPropuesta(palabra: palabra, categoriaId: elegidas.first, veces: elegidas.length),
  ]..sort((a, b) {
      final porVeces = b.veces.compareTo(a.veces);
      return porVeces != 0 ? porVeces : a.palabra.compareTo(b.palabra);
    });
}
