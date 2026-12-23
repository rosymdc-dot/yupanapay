// Qué hace: decide si un pago recién detectado merece una PREGUNTA ("¿en qué fue?") o si es
//           mejor no molestar. El mayor riesgo no es fallar una categoría, es que la persona
//           apague las notificaciones porque la app la cansa. Por eso solo pregunta por montos
//           que importan y junta los pagos seguidos; el silencio de noche y el tope por hora
//           existen pero vienen apagados. No muestra nada: solo decide.
// Lenguaje: Dart.

/// Los límites, que la persona puede cambiar.
class AjustesAntifatiga {
  const AjustesAntifatiga({
    this.montoMinimoCentimos = 500,
    this.maximoPorHora = 0,
    this.silencioDesdeHora = 0,
    this.silencioHastaHora = 0,
    this.pagosParaAgrupar = 3,
  });

  /// Por debajo de este monto no se pregunta: queda "por revisar". De fábrica, 5.00.
  final int montoMinimoCentimos;

  /// Cuántas preguntas como máximo dentro de [ventanaDePreguntas]; 0 es sin tope. De fábrica no
  /// hay: un pago sin preguntar parece una falla (decidido por Patrick el 22 dic 2026).
  final int maximoPorHora;

  /// Horas de Lima (0 a 23) sin preguntas. La hora "hasta" ya no es de silencio. Si las dos
  /// son iguales, no hay horas de silencio. De fábrica no hay: los pagos de noche son comunes
  /// (decidido por Patrick el 22 dic 2026).
  final int silencioDesdeHora;
  final int silencioHastaHora;

  /// Cuántos pagos dentro de [ventanaDeRafaga] se juntan en un solo aviso.
  final int pagosParaAgrupar;
}

/// Tiempo hacia atrás en que se cuentan las preguntas ya hechas.
const ventanaDePreguntas = Duration(hours: 1);

/// Tiempo hacia atrás en que varios pagos cuentan como seguidos (la cola del mercado).
const ventanaDeRafaga = Duration(minutes: 2);

/// Qué hacer con un pago recién detectado.
sealed class DecisionDeAviso {
  const DecisionDeAviso();
}

/// Mostrar una notificación con botones de categoría.
class Preguntar extends DecisionDeAviso {
  const Preguntar();
}

/// No molestar: el movimiento queda "por revisar".
class DejarPorRevisar extends DecisionDeAviso {
  const DejarPorRevisar();
}

/// Un solo aviso para varios pagos seguidos. También quedan "por revisar".
class AgruparPagos extends DecisionDeAviso {
  const AgruparPagos();
}

/// No hay nada que preguntar ni que clasificar.
class NoAvisar extends DecisionDeAviso {
  const NoAvisar();
}

/// Ponerle la categoría sin preguntar y contarlo con un aviso sin sonido.
class AnotarSola extends DecisionDeAviso {
  const AnotarSola(this.categoriaId);
  final String categoriaId;
}

/// Decide qué hacer con un pago. El orden de las reglas importa: gana la primera que aplica.
///
/// - [ahora]: el momento del pago. Las horas de silencio se miran en la hora de Lima.
/// - [preguntasUltimaHora] y [pagosEnRafaga] salen de [cuantosRecientes]. En los pagos se
///   cuenta también el actual.
/// - [categoriaSegura]: la de `Clasificacion.segura`, o null si la app no está segura o si la
///   persona no quiere que clasifique sola.
DecisionDeAviso decidirAviso({
  required bool esGasto,
  required int montoCentimos,
  required DateTime ahora,
  bool entreMisCuentas = false,
  int preguntasUltimaHora = 0,
  int pagosEnRafaga = 1,
  String? categoriaSegura,
  AjustesAntifatiga ajustes = const AjustesAntifatiga(),
}) {
  // Que me paguen, o pasar dinero entre mis cuentas, no es un gasto que clasificar.
  if (!esGasto || entreMisCuentas) return const NoAvisar();

  // Lo que ya se sabe no se pregunta. Como no hace ruido, vale a cualquier hora.
  if (categoriaSegura != null) return AnotarSola(categoriaSegura);

  if (montoCentimos < ajustes.montoMinimoCentimos) return const DejarPorRevisar();
  if (enHorasDeSilencio(ahora, ajustes)) return const DejarPorRevisar();
  if (ajustes.maximoPorHora > 0 && preguntasUltimaHora >= ajustes.maximoPorHora) return const DejarPorRevisar();
  if (pagosEnRafaga >= ajustes.pagosParaAgrupar) return const AgruparPagos();
  return const Preguntar();
}

/// True si a esa hora de Lima no se debe preguntar.
bool enHorasDeSilencio(DateTime ahora, AjustesAntifatiga ajustes) {
  final hora = horaDeLima(ahora);
  final desde = ajustes.silencioDesdeHora;
  final hasta = ajustes.silencioHastaHora;
  // De 23 a 7 se cruza la medianoche: basta con cumplir uno de los dos lados.
  return desde <= hasta ? hora >= desde && hora < hasta : hora >= desde || hora < hasta;
}

/// La hora (0 a 23) en Lima, aunque el celular esté en otra zona horaria. Lima está 5 horas
/// detrás de UTC todo el año: Perú no usa horario de verano.
int horaDeLima(DateTime instante) => instante.toUtc().subtract(const Duration(hours: 5)).hour;

/// Cuántos de esos [momentos] caen dentro de la [ventana] de tiempo que termina [ahora].
int cuantosRecientes(Iterable<DateTime> momentos, DateTime ahora, Duration ventana) =>
    momentos.where((m) => !m.isAfter(ahora) && ahora.difference(m) <= ventana).length;
