// Qué hace: todos los CÁLCULOS financieros (totales, por categoría, comparación de meses,
//           tendencia). No dibuja nada: solo recibe movimientos y devuelve números.
//           Tiene pruebas en test/calculos_test.dart.
// Lenguaje: Dart.
import 'modelos.dart';

// Regla para todo este archivo: los movimientos "entre mis cuentas" (dinero que la persona
// pasa de una cuenta suya a otra) no son gasto ni ingreso, así que no entran en ninguna suma.

int totalPorTipo(Iterable<Movimiento> movimientos, TipoMovimiento tipo) => movimientos
    .where((m) => m.tipo == tipo && m.cuentaEnTotales)
    .fold(0, (suma, m) => suma + m.montoCentimos);

int totalGastos(Iterable<Movimiento> movimientos) =>
    totalPorTipo(movimientos, TipoMovimiento.gasto);

int totalIngresos(Iterable<Movimiento> movimientos) =>
    totalPorTipo(movimientos, TipoMovimiento.ingreso);

List<Movimiento> delMes(Iterable<Movimiento> movimientos, DateTime mes) => movimientos
    .where((m) => m.fecha.year == mes.year && m.fecha.month == mes.month)
    .toList();

/// Movimientos entre dos días (incluye ambos días completos).
List<Movimiento> entreFechas(Iterable<Movimiento> movimientos, DateTime desde, DateTime hasta) {
  final inicio = DateTime(desde.year, desde.month, desde.day);
  final fin = DateTime(hasta.year, hasta.month, hasta.day + 1);
  return movimientos
      .where((m) => !m.fecha.isBefore(inicio) && m.fecha.isBefore(fin))
      .toList();
}

/// Suma de gastos por categoría: {'comida': 12050, ...}
Map<String, int> gastoPorCategoria(Iterable<Movimiento> movimientos) {
  final mapa = <String, int>{};
  for (final m in movimientos.where((m) => m.esGasto && m.cuentaEnTotales)) {
    mapa[m.categoriaId] = (mapa[m.categoriaId] ?? 0) + m.montoCentimos;
  }
  return mapa;
}

/// Suma de gastos por día (la clave es la fecha sin hora).
Map<DateTime, int> gastoPorDia(Iterable<Movimiento> movimientos) {
  final mapa = <DateTime, int>{};
  for (final m in movimientos.where((m) => m.esGasto && m.cuentaEnTotales)) {
    final dia = DateTime(m.fecha.year, m.fecha.month, m.fecha.day);
    mapa[dia] = (mapa[dia] ?? 0) + m.montoCentimos;
  }
  return mapa;
}

DateTime primerDiaMesAnterior(DateTime fecha) => DateTime(fecha.year, fecha.month - 1, 1);

int diasDelMes(DateTime fecha) => DateTime(fecha.year, fecha.month + 1, 0).day;

/// Lunes de la semana de [fecha].
DateTime inicioDeSemana(DateTime fecha) =>
    DateTime(fecha.year, fecha.month, fecha.day - (fecha.weekday - 1));

/// Cuánto se puede gastar por día hasta fin de mes (contando hoy). Nunca negativo.
/// [apartarCentimos] es lo que la persona quiere que le quede al terminar el mes: se
/// descuenta antes de repartir, así el gasto diario baja para poder guardarlo.
/// [porPagarCentimos] es la suma de los gastos fijos que todavía no se pagaron este mes:
/// esa plata ya está comprometida, así que tampoco se reparte.
int disponiblePorDia(int saldoCentimos, DateTime hoy, {int apartarCentimos = 0, int porPagarCentimos = 0}) {
  final paraGastar = saldoCentimos -
      (apartarCentimos > 0 ? apartarCentimos : 0) -
      (porPagarCentimos > 0 ? porPagarCentimos : 0);
  if (paraGastar <= 0) return 0;
  final diasRestantes = diasDelMes(hoy) - hoy.day + 1;
  return paraGastar ~/ diasRestantes;
}

/// Resultado de comparar el mes actual con el anterior (solo esos dos meses).
class ComparacionMensual {
  const ComparacionMensual({
    required this.mesActual,
    required this.mesAnterior,
    required this.totalActual,
    required this.totalAnterior,
    required this.porCategoriaActual,
    required this.porCategoriaAnterior,
    required this.esParcial,
    required this.hayDosMeses,
  });

  final DateTime mesActual;
  final DateTime mesAnterior;
  final int totalActual;
  final int totalAnterior;
  final Map<String, int> porCategoriaActual;
  final Map<String, int> porCategoriaAnterior;

  /// True si el mes actual todavía no termina.
  final bool esParcial;

  /// True si hay gastos en los dos meses.
  final bool hayDosMeses;

  int get diferencia => totalActual - totalAnterior;

  /// Diferencia en porcentaje respecto al mes anterior. Null si el anterior fue 0.
  double? get porcentaje => totalAnterior == 0 ? null : diferencia * 100 / totalAnterior;
}

/// Compara el mes de [hoy] con el mes anterior.
/// Si [mismosDias] es true, del mes anterior solo cuenta hasta el mismo número de día.
ComparacionMensual compararMeses(
  Iterable<Movimiento> movimientos,
  DateTime hoy, {
  bool mismosDias = false,
}) {
  final anterior = primerDiaMesAnterior(hoy);
  bool esGastoReal(Movimiento m) => m.esGasto && m.cuentaEnTotales;
  final gastosActual = delMes(movimientos, hoy).where(esGastoReal).toList();
  var gastosAnterior = delMes(movimientos, anterior).where(esGastoReal).toList();
  if (mismosDias) {
    gastosAnterior = gastosAnterior.where((m) => m.fecha.day <= hoy.day).toList();
  }
  return ComparacionMensual(
    mesActual: DateTime(hoy.year, hoy.month, 1),
    mesAnterior: anterior,
    totalActual: totalGastos(gastosActual),
    totalAnterior: totalGastos(gastosAnterior),
    porCategoriaActual: gastoPorCategoria(gastosActual),
    porCategoriaAnterior: gastoPorCategoria(gastosAnterior),
    esParcial: hoy.day < diasDelMes(hoy),
    hayDosMeses: gastosActual.isNotEmpty && gastosAnterior.isNotEmpty,
  );
}

/// Línea de tendencia (regresión lineal simple). Devuelve (pendiente, inicio):
/// el valor estimado en la posición i es `pendiente * i + inicio`.
(double, double) lineaDeTendencia(List<double> valores) {
  final n = valores.length;
  if (n == 0) return (0, 0);
  if (n == 1) return (0, valores.first);
  var sumaX = 0.0, sumaY = 0.0, sumaXY = 0.0, sumaX2 = 0.0;
  for (var i = 0; i < n; i++) {
    sumaX += i;
    sumaY += valores[i];
    sumaXY += i * valores[i];
    sumaX2 += i * i;
  }
  final divisor = n * sumaX2 - sumaX * sumaX;
  if (divisor == 0) return (0, sumaY / n);
  final pendiente = (n * sumaXY - sumaX * sumaY) / divisor;
  final inicio = (sumaY - pendiente * sumaX) / n;
  return (pendiente, inicio);
}
