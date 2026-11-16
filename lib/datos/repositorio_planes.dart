// Qué hace: guarda y lee en la base de datos cifrada los GASTOS FIJOS, los PRESUPUESTOS y
//           las METAS DE AHORRO (Fase 4).
// Lenguaje: Dart (Drift).
import 'package:drift/drift.dart';

import '../dominio/planes.dart';
import 'base_de_datos/base_de_datos.dart';

class RepositorioPlanes {
  RepositorioPlanes(this._bd);

  final BaseDeDatos _bd;

  // ── Gastos fijos ──

  /// Todos los gastos fijos, ordenados por el día del mes en que vencen.
  Future<List<GastoFijo>> obtenerGastosFijos() async {
    final consulta = _bd.select(_bd.gastosFijos)
      ..orderBy([(t) => OrderingTerm.asc(t.diaDelMes), (t) => OrderingTerm.asc(t.nombre)]);
    final filas = await consulta.get();
    return [
      for (final f in filas)
        GastoFijo(
          id: f.id,
          nombre: f.nombre,
          montoCentimos: f.montoCentimos,
          categoriaId: f.categoriaId,
          diaDelMes: f.diaDelMes,
          metodo: f.metodo,
        ),
    ];
  }

  /// Crea un gasto fijo o guarda los cambios de uno que ya existe (mismo id).
  Future<void> guardarGastoFijo(GastoFijo gasto) async {
    await _bd.into(_bd.gastosFijos).insertOnConflictUpdate(
          GastosFijosCompanion.insert(
            id: gasto.id,
            nombre: gasto.nombre,
            montoCentimos: gasto.montoCentimos,
            categoriaId: gasto.categoriaId,
            diaDelMes: gasto.diaDelMes,
            metodo: gasto.metodo,
          ),
        );
  }

  /// Quita un gasto fijo de la lista. Los pagos ya anotados NO se borran.
  Future<void> eliminarGastoFijo(String id) async {
    await (_bd.delete(_bd.gastosFijos)..where((t) => t.id.equals(id))).go();
  }

  // ── Presupuestos ──

  Future<List<Presupuesto>> obtenerPresupuestos() async {
    final filas = await _bd.select(_bd.presupuestos).get();
    return [
      for (final f in filas) Presupuesto(categoriaId: f.categoriaId, limiteCentimos: f.limiteCentimos),
    ];
  }

  /// Pone o cambia el límite de una categoría (cada categoría tiene un solo presupuesto).
  Future<void> guardarPresupuesto(Presupuesto presupuesto) async {
    await _bd.into(_bd.presupuestos).insertOnConflictUpdate(
          PresupuestosCompanion.insert(
            categoriaId: presupuesto.categoriaId,
            limiteCentimos: presupuesto.limiteCentimos,
          ),
        );
  }

  Future<void> eliminarPresupuesto(String categoriaId) async {
    await (_bd.delete(_bd.presupuestos)..where((t) => t.categoriaId.equals(categoriaId))).go();
  }

  // ── Metas de ahorro ──

  /// Todas las metas, de la más antigua a la más nueva.
  Future<List<MetaDeAhorro>> obtenerMetas() async {
    final consulta = _bd.select(_bd.metas)..orderBy([(t) => OrderingTerm.asc(t.creadaEn)]);
    final filas = await consulta.get();
    return [
      for (final f in filas)
        MetaDeAhorro(
          id: f.id,
          nombre: f.nombre,
          objetivoCentimos: f.objetivoCentimos,
          ahorradoCentimos: f.ahorradoCentimos,
          fechaLimite: f.fechaLimite,
          creadaEn: f.creadaEn,
        ),
    ];
  }

  /// Crea una meta o guarda los cambios de una que ya existe (mismo id).
  Future<void> guardarMeta(MetaDeAhorro meta) async {
    await _bd.into(_bd.metas).insertOnConflictUpdate(
          MetasCompanion.insert(
            id: meta.id,
            nombre: meta.nombre,
            objetivoCentimos: meta.objetivoCentimos,
            ahorradoCentimos: Value(meta.ahorradoCentimos),
            fechaLimite: Value(meta.fechaLimite),
            creadaEn: meta.creadaEn,
          ),
        );
  }

  Future<void> eliminarMeta(String id) async {
    await (_bd.delete(_bd.metas)..where((t) => t.id.equals(id))).go();
  }
}
