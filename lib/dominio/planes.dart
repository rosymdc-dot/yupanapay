// Qué hace: define los tres "planes" de la Fase 4 y sus cálculos: GASTOS FIJOS (pagos de
//           todos los meses, como luz o alquiler), PRESUPUESTOS (un límite de gasto al mes
//           por categoría) y METAS DE AHORRO. No dibuja nada ni toca la base de datos: solo
//           recibe datos y devuelve respuestas. Tiene pruebas en test/planes_test.dart.
// Lenguaje: Dart.
import 'calculos.dart';
import 'modelos.dart';

// ───────────────────────────── Gastos fijos ─────────────────────────────

/// Un pago que se repite todos los meses (alquiler, luz, internet, una suscripción).
class GastoFijo {
  const GastoFijo({
    required this.id,
    required this.nombre,
    required this.montoCentimos,
    required this.categoriaId,
    required this.diaDelMes,
    this.metodo = MetodoPago.efectivo,
  });

  final String id;
  final String nombre;
  final int montoCentimos;
  final String categoriaId;

  /// Día del mes en que vence (1 a 31). Si el mes es más corto, vence su último día.
  final int diaDelMes;

  /// Con qué se suele pagar. Se usa al anotar el pago.
  final MetodoPago metodo;
}

/// Fecha en que vence [gasto] en el mes de [mes]. Un gasto del día 31 vence el 30 en
/// noviembre y el 28 (o 29) en febrero.
DateTime fechaDeVencimiento(GastoFijo gasto, DateTime mes) {
  final ultimo = diasDelMes(mes);
  final dia = gasto.diaDelMes < 1 ? 1 : (gasto.diaDelMes > ultimo ? ultimo : gasto.diaDelMes);
  return DateTime(mes.year, mes.month, dia);
}

/// Identificador del movimiento con el que se anota el pago de un gasto fijo en un mes.
/// Como es siempre el mismo para ese gasto y ese mes, sirve para saber si ya se pagó y
/// evita anotarlo dos veces.
String idDelPago(String gastoFijoId, DateTime mes) =>
    'fijo_${gastoFijoId}_${mes.year}${mes.month.toString().padLeft(2, '0')}';

/// True si el gasto fijo ya tiene anotado su pago del mes de [mes].
bool estaPagado(GastoFijo gasto, Iterable<Movimiento> movimientos, DateTime mes) {
  final id = idDelPago(gasto.id, mes);
  return movimientos.any((m) => m.id == id);
}

enum SituacionGastoFijo { pagado, vencido, venceHoy, porVencer }

/// Cómo está un gasto fijo este mes.
class EstadoGastoFijo {
  const EstadoGastoFijo(this.situacion, this.dias, this.vence);

  final SituacionGastoFijo situacion;

  /// Días que faltan para que venza (porVencer) o días que lleva vencido (vencido).
  final int dias;
  final DateTime vence;

  bool get pendiente => situacion != SituacionGastoFijo.pagado;

  /// Texto corto para mostrar: "Pagado", "Vence hoy", "Vence en 3 días"...
  String get texto => switch (situacion) {
        SituacionGastoFijo.pagado => 'Pagado este mes',
        SituacionGastoFijo.venceHoy => 'Vence hoy',
        SituacionGastoFijo.porVencer => dias == 1 ? 'Vence mañana' : 'Vence en $dias días',
        SituacionGastoFijo.vencido => dias == 1 ? 'Venció ayer' : 'Venció hace $dias días',
      };
}

EstadoGastoFijo estadoDeGastoFijo(GastoFijo gasto, Iterable<Movimiento> movimientos, DateTime hoy) {
  final vence = fechaDeVencimiento(gasto, hoy);
  if (estaPagado(gasto, movimientos, hoy)) {
    return EstadoGastoFijo(SituacionGastoFijo.pagado, 0, vence);
  }
  final hoySinHora = DateTime(hoy.year, hoy.month, hoy.day);
  final dias = vence.difference(hoySinHora).inDays;
  if (dias == 0) return EstadoGastoFijo(SituacionGastoFijo.venceHoy, 0, vence);
  if (dias > 0) return EstadoGastoFijo(SituacionGastoFijo.porVencer, dias, vence);
  return EstadoGastoFijo(SituacionGastoFijo.vencido, -dias, vence);
}

/// El movimiento (gasto) que se anota al marcar un gasto fijo como pagado.
Movimiento movimientoDePago(GastoFijo gasto, DateTime ahora) => Movimiento(
      id: idDelPago(gasto.id, ahora),
      tipo: TipoMovimiento.gasto,
      montoCentimos: gasto.montoCentimos,
      categoriaId: gasto.categoriaId,
      fecha: ahora,
      metodo: gasto.metodo,
      banco: bancoDeMetodo(gasto.metodo),
      nota: 'Gasto fijo: ${gasto.nombre}',
      comercio: gasto.nombre,
      esGastoFijo: true,
    );

/// Suma de todos los gastos fijos (lo que cuestan en un mes).
int totalGastosFijos(Iterable<GastoFijo> gastos) => gastos.fold(0, (suma, g) => suma + g.montoCentimos);

/// Suma de los gastos fijos que todavía no se pagaron este mes.
int gastosFijosPorPagar(Iterable<GastoFijo> gastos, Iterable<Movimiento> movimientos, DateTime hoy) => gastos
    .where((g) => !estaPagado(g, movimientos, hoy))
    .fold(0, (suma, g) => suma + g.montoCentimos);

/// Mensaje si el nombre, el monto o el día no sirven; null si todo está bien.
String? validarGastoFijo({required String nombre, required int? montoCentimos, required int? dia}) {
  if (nombre.trim().isEmpty) return 'Escribe un nombre, por ejemplo "Luz".';
  if (montoCentimos == null || montoCentimos <= 0) return 'Escribe cuánto pagas, mayor que cero.';
  if (dia == null || dia < 1 || dia > 31) return 'Escribe el día del mes en que vence (del 1 al 31).';
  return null;
}

// ───────────────────────────── Presupuestos ─────────────────────────────

/// Límite de gasto al mes para una categoría.
class Presupuesto {
  const Presupuesto({required this.categoriaId, required this.limiteCentimos});
  final String categoriaId;
  final int limiteCentimos;
}

enum NivelPresupuesto { bien, cerca, pasado }

/// Cómo va un presupuesto: lo gastado frente al límite.
class AvancePresupuesto {
  const AvancePresupuesto({required this.gastadoCentimos, required this.limiteCentimos});
  final int gastadoCentimos;
  final int limiteCentimos;

  /// De 0 a 1 (aunque se haya pasado, no sube de 1): sirve para llenar la barra.
  double get proporcion {
    if (limiteCentimos <= 0) return 1;
    final p = gastadoCentimos / limiteCentimos;
    return p < 0 ? 0 : (p > 1 ? 1 : p);
  }

  /// Porcentaje real gastado (puede pasar de 100).
  int get porcentaje => limiteCentimos <= 0 ? 100 : (gastadoCentimos * 100 / limiteCentimos).floor();

  /// "cerca" desde el 80% y "pasado" desde el 100%.
  NivelPresupuesto get nivel {
    if (gastadoCentimos >= limiteCentimos) return NivelPresupuesto.pasado;
    if (gastadoCentimos * 100 >= limiteCentimos * 80) return NivelPresupuesto.cerca;
    return NivelPresupuesto.bien;
  }

  /// Lo que queda por gastar (negativo si se pasó).
  int get restanteCentimos => limiteCentimos - gastadoCentimos;
}

/// Avance de [presupuesto] con los gastos del mes de [hoy].
AvancePresupuesto avanceDePresupuesto(Presupuesto presupuesto, Iterable<Movimiento> movimientos, DateTime hoy) {
  final gastado = gastoPorCategoria(delMes(movimientos, hoy))[presupuesto.categoriaId] ?? 0;
  return AvancePresupuesto(gastadoCentimos: gastado, limiteCentimos: presupuesto.limiteCentimos);
}

// ───────────────────────────── Metas de ahorro ─────────────────────────────

/// Algo para lo que la persona quiere juntar dinero.
class MetaDeAhorro {
  const MetaDeAhorro({
    required this.id,
    required this.nombre,
    required this.objetivoCentimos,
    required this.creadaEn,
    this.ahorradoCentimos = 0,
    this.fechaLimite,
  });

  final String id;
  final String nombre;

  /// Cuánto quiere juntar.
  final int objetivoCentimos;

  /// Cuánto lleva juntado.
  final int ahorradoCentimos;

  /// Para cuándo lo quiere. Null si no puso fecha.
  final DateTime? fechaLimite;
  final DateTime creadaEn;

  bool get cumplida => ahorradoCentimos >= objetivoCentimos;

  int get faltaCentimos => cumplida ? 0 : objetivoCentimos - ahorradoCentimos;

  /// De 0 a 1, para llenar la barra.
  double get proporcion {
    if (objetivoCentimos <= 0) return 1;
    final p = ahorradoCentimos / objetivoCentimos;
    return p < 0 ? 0 : (p > 1 ? 1 : p);
  }

  MetaDeAhorro conAhorrado(int centimos) => MetaDeAhorro(
        id: id,
        nombre: nombre,
        objetivoCentimos: objetivoCentimos,
        creadaEn: creadaEn,
        ahorradoCentimos: centimos < 0 ? 0 : centimos,
        fechaLimite: fechaLimite,
      );
}

/// Meses que quedan para llegar a la fecha de la meta, contando el mes actual. Mínimo 1.
/// Null si la meta no tiene fecha.
int? mesesQueFaltan(MetaDeAhorro meta, DateTime hoy) {
  final limite = meta.fechaLimite;
  if (limite == null) return null;
  final meses = (limite.year - hoy.year) * 12 + (limite.month - hoy.month) + 1;
  return meses < 1 ? 1 : meses;
}

/// Cuánto apartar cada mes para llegar a tiempo (redondeado hacia arriba, para no quedar
/// corto por céntimos). Null si la meta no tiene fecha o ya está cumplida.
int? apartarPorMes(MetaDeAhorro meta, DateTime hoy) {
  final meses = mesesQueFaltan(meta, hoy);
  if (meses == null || meta.cumplida) return null;
  return (meta.faltaCentimos + meses - 1) ~/ meses;
}

/// True si la fecha de la meta ya pasó y todavía no se cumplió.
bool metaAtrasada(MetaDeAhorro meta, DateTime hoy) {
  final limite = meta.fechaLimite;
  if (limite == null || meta.cumplida) return false;
  return DateTime(limite.year, limite.month, limite.day).isBefore(DateTime(hoy.year, hoy.month, hoy.day));
}

/// Mensaje si el nombre o el monto de una meta no sirven; null si todo está bien.
String? validarMeta({required String nombre, required int? objetivoCentimos, required int? ahorradoCentimos}) {
  if (nombre.trim().isEmpty) return 'Escribe para qué quieres ahorrar, por ejemplo "Viaje".';
  if (objetivoCentimos == null || objetivoCentimos <= 0) return 'Escribe cuánto quieres juntar, mayor que cero.';
  if (ahorradoCentimos == null || ahorradoCentimos < 0) return 'Lo que ya tienes no puede ser negativo.';
  return null;
}
