// Qué hace: las PALABRAS con las que la app ya sabe clasificar desde el primer día ("menú" es
//           Comida, "combi" es Transporte). Son de uso común en Perú. Lo que la persona
//           corrija después manda sobre esta lista (ver memoria.dart).
// Lenguaje: Dart.

/// "Si el texto dice [palabra], es de [categoriaId]".
///
/// Se escribe como la diría una persona, con tildes y de una o varias palabras ("pollo a la
/// brasa"), porque así se muestra en el motivo. El clasificador la normaliza al compararla.
class ReglaDePalabra {
  const ReglaDePalabra(this.palabra, this.categoriaId);

  final String palabra;
  final String categoriaId;
}

/// La categoría de lo que no se sabe qué es.
const idCategoriaOtros = 'otros';

// Las listas vienen de un proyecto hermano hecho en Kotlin, que tiene otras categorías.
// Así se corresponden:
//
//   Categoría en el proyecto Kotlin | Identificador aquí
//   --------------------------------|-------------------
//   Comida                          | comida
//   Pasaje                          | transporte
//   Estudios                        | estudios
//   Casa/servicios                  | hogar
//   Salud                           | salud
//   Ocio                            | ocio
//   Ropa/personal                   | ropa
//   Transferencia a familia         | otros   (aquí no existe; es lo más cercano)
//   Otro                            | otros   (no tiene palabras)

/// Palabras iniciales de cada categoría. El plural no hace falta: "copias" ya se reconoce
/// con "copia".
const palabrasIniciales = <String, List<String>>{
  'comida': [
    'menú', 'menú del día', 'almuerzo', 'desayuno', 'cena', 'pollo', 'brasa', 'pollo a la brasa',
    'chifa', 'broaster', 'ceviche', 'jugo', 'pan', 'snack', 'café', 'galleta', 'bodega', 'mercado',
    'caldo', 'anticucho', 'papa', 'salchipapa', 'emoliente',
  ],
  'transporte': [
    'pasaje', 'combi', 'micro', 'cúster', 'metropolitano', 'corredor', 'taxi', 'indrive', 'uber',
    'didi', 'mototaxi', 'colectivo', 'tren', 'tren eléctrico', 'línea', 'peaje', 'gasolina',
  ],
  'estudios': [
    'copia', 'impresión', 'separata', 'libro', 'útiles', 'matrícula', 'curso', 'usb', 'cuaderno',
    'tesis', 'anillado', 'laboratorio', 'examen',
  ],
  'hogar': [
    'alquiler', 'cuarto', 'luz', 'agua', 'internet', 'wifi', 'recarga', 'plan', 'gas',
    'balón de gas', 'detergente', 'limpieza',
  ],
  'salud': [
    'farmacia', 'inkafarma', 'mifarma', 'botica', 'pastilla', 'medicina', 'consulta', 'dentista',
    'análisis', 'vacuna',
  ],
  'ocio': [
    'cine', 'cerveza', 'juego', 'salida', 'fiesta', 'netflix', 'spotify', 'helado', 'parque',
    'concierto',
  ],
  'ropa': [
    'ropa', 'zapatilla', 'polo', 'corte', 'corte de pelo', 'peluquería', 'shampoo', 'jabón',
    'pantalón', 'mochila',
  ],
  idCategoriaOtros: [
    'mamá', 'papá', 'hermano', 'hermana', 'familia', 'abuela', 'abuelo', 'prima', 'primo',
  ],
};

/// Las mismas palabras, como reglas sueltas.
final List<ReglaDePalabra> reglasIniciales = List.unmodifiable([
  for (final MapEntry(key: categoriaId, value: palabras) in palabrasIniciales.entries)
    for (final palabra in palabras) ReglaDePalabra(palabra, categoriaId),
]);
