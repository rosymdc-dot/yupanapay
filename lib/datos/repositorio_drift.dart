// Qué hace: versión REAL del repositorio. Lee y escribe los movimientos y las categorías
//           en la base de datos cifrada del celular, así nada se pierde al cerrar la app.
// Lenguaje: Dart (Drift).
import 'package:drift/drift.dart';
import 'package:flutter/painting.dart' show Color;

import '../dominio/modelos.dart';
import 'base_de_datos/base_de_datos.dart';
import 'catalogo_iconos.dart';
import 'repositorio_finanzas.dart';

class RepositorioDrift implements RepositorioFinanzas {
  RepositorioDrift(this._bd);

  final BaseDeDatos _bd;

  // ── Conversión entre las filas de la base de datos y los modelos de la app ──

  Movimiento _aMovimiento(FilaMovimiento f) => Movimiento(
        id: f.id,
        tipo: f.tipo,
        montoCentimos: f.montoCentimos,
        moneda: f.moneda,
        categoriaId: f.categoriaId,
        fecha: f.fecha,
        metodo: f.metodo,
        nota: f.nota,
        comercio: f.comercio,
        banco: f.banco,
        origen: f.origen,
        esGastoFijo: f.esGastoFijo,
      );

  MovimientosCompanion _aFila(Movimiento m) => MovimientosCompanion.insert(
        id: m.id,
        tipo: m.tipo,
        montoCentimos: m.montoCentimos,
        moneda: m.moneda,
        categoriaId: m.categoriaId,
        fecha: m.fecha,
        metodo: m.metodo,
        nota: Value(m.nota),
        comercio: Value(m.comercio),
        banco: Value(m.banco),
        origen: m.origen,
        esGastoFijo: Value(m.esGastoFijo),
      );

  Categoria _aCategoria(FilaCategoria f) => Categoria(
        id: f.id,
        nombre: f.nombre,
        icono: iconoDeClave(f.iconoClave),
        color: Color(f.color),
        tipo: f.tipo,
      );

  // ── Movimientos ──

  @override
  Future<List<Movimiento>> obtenerMovimientos() async {
    final consulta = _bd.select(_bd.movimientos)
      ..orderBy([(t) => OrderingTerm.desc(t.fecha)]); // del más reciente al más antiguo
    final filas = await consulta.get();
    return filas.map(_aMovimiento).toList();
  }

  @override
  Future<void> guardarMovimiento(Movimiento movimiento) async {
    await _bd.into(_bd.movimientos).insertOnConflictUpdate(_aFila(movimiento));
  }

  @override
  Future<void> editarMovimiento(Movimiento movimiento) async {
    await (_bd.update(_bd.movimientos)..where((t) => t.id.equals(movimiento.id)))
        .write(_aFila(movimiento));
  }

  @override
  Future<void> eliminarMovimiento(String id) async {
    await (_bd.delete(_bd.movimientos)..where((t) => t.id.equals(id))).go();
  }

  // ── Categorías ──

  @override
  Future<List<Categoria>> obtenerCategorias() async {
    final consulta = _bd.select(_bd.categorias)
      ..orderBy([(t) => OrderingTerm.asc(t.orden), (t) => OrderingTerm.asc(t.nombre)]);
    final filas = await consulta.get();
    return filas.map(_aCategoria).toList();
  }

  // ── Excel ──

  @override
  Future<String?> exportarExcel({
    required DateTime desde,
    required DateTime hasta,
    required Set<String> hojas,
  }) async {
    return null; // Parte 1E: aquí se generará el archivo .xlsx.
  }
}
