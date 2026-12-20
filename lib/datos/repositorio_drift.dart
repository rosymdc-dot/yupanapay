// Qué hace: versión REAL del repositorio. Lee y escribe los movimientos y las categorías
//           en la base de datos cifrada del celular, así nada se pierde al cerrar la app.
//           También guarda el archivo de Excel cuando se pide exportar.
// Lenguaje: Dart (Drift).
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/painting.dart' show Color;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../dominio/calculos.dart';
import '../dominio/modelos.dart';
import 'base_de_datos/base_de_datos.dart';
import 'catalogo_iconos.dart';
import 'exportador_excel.dart';
import 'repositorio_finanzas.dart';

class RepositorioDrift implements RepositorioFinanzas {
  RepositorioDrift(this._bd, {Future<Directory> Function()? carpetaParaExportar})
      : _carpetaParaExportar = carpetaParaExportar;

  final BaseDeDatos _bd;

  /// Dónde se guarda el Excel. Si no se indica, en la carpeta temporal de la app.
  /// (Las pruebas automáticas indican otra carpeta.)
  final Future<Directory> Function()? _carpetaParaExportar;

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
        porRevisar: f.porRevisar,
        entreMisCuentas: f.entreMisCuentas,
        posibleCopiaDe: f.posibleCopiaDe,
      );

  MovimientosCompanion _aFila(Movimiento m) => MovimientosCompanion.insert(
        id: m.id,
        tipo: m.tipo,
        montoCentimos: m.montoCentimos,
        moneda: m.moneda,
        categoriaId: m.categoriaId,
        fecha: m.fecha,
        metodo: m.metodo,
        nota: Value(textoAcotado(m.nota)),
        comercio: Value(textoAcotado(m.comercio)),
        banco: Value(m.banco),
        origen: m.origen,
        esGastoFijo: Value(m.esGastoFijo),
        porRevisar: Value(m.porRevisar),
        entreMisCuentas: Value(m.entreMisCuentas),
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
    await _bd.transaction(() async {
      await (_bd.delete(_bd.movimientos)..where((t) => t.id.equals(id))).go();
      // Lo que se aprendió de él se va también: guarda a quién se pagó.
      await (_bd.delete(_bd.correcciones)..where((t) => t.movimientoId.equals(id))).go();
      // Si era el pago de una reserva, esa plata vuelve a estar apartada.
      await (_bd.update(_bd.reservas)..where((t) => t.movimientoId.equals(id)))
          .write(const ReservasCompanion(pagada: Value(false), movimientoId: Value(null)));
      // Si otro movimiento era su posible copia, ya no hay nada que preguntar.
      await (_bd.update(_bd.movimientos)..where((t) => t.posibleCopiaDe.equals(id)))
          .write(const MovimientosCompanion(posibleCopiaDe: Value(null)));
    });
  }

  // ── Categorías ──

  @override
  Future<List<Categoria>> obtenerCategorias() async {
    final consulta = _bd.select(_bd.categorias)
      ..orderBy([(t) => OrderingTerm.asc(t.orden), (t) => OrderingTerm.asc(t.nombre)]);
    final filas = await consulta.get();
    return filas.map(_aCategoria).toList();
  }

  @override
  Future<void> guardarCategoria(Categoria categoria) async {
    final existente = await (_bd.select(_bd.categorias)..where((t) => t.id.equals(categoria.id)))
        .getSingleOrNull();
    if (existente != null) {
      // Ya existe: se cambian nombre, ícono y color; conserva su tipo y su posición.
      await (_bd.update(_bd.categorias)..where((t) => t.id.equals(categoria.id))).write(
        CategoriasCompanion(
          nombre: Value(categoria.nombre),
          iconoClave: Value(claveDeIcono(categoria.icono)),
          color: Value(categoria.color.toARGB32()),
        ),
      );
      return;
    }
    // Nueva: va al final de la lista.
    final mayorOrden = _bd.categorias.orden.max();
    final fila = await (_bd.selectOnly(_bd.categorias)..addColumns([mayorOrden])).getSingle();
    await _bd.into(_bd.categorias).insert(
          CategoriasCompanion.insert(
            id: categoria.id,
            nombre: categoria.nombre,
            iconoClave: claveDeIcono(categoria.icono),
            color: categoria.color.toARGB32(),
            tipo: categoria.tipo,
            orden: Value((fila.read(mayorOrden) ?? -1) + 1),
          ),
        );
  }

  @override
  Future<void> eliminarCategoria(String id, {required String moverA}) async {
    // Las dos cosas se hacen juntas: o se hacen ambas, o ninguna.
    await _bd.transaction(() async {
      await (_bd.update(_bd.movimientos)..where((t) => t.categoriaId.equals(id)))
          .write(MovimientosCompanion(categoriaId: Value(moverA)));
      // Los gastos fijos de esa categoría también pasan a la de respaldo, y su presupuesto
      // (el límite de gasto) se quita, porque ya no hay categoría que limitar.
      await (_bd.update(_bd.gastosFijos)..where((t) => t.categoriaId.equals(id)))
          .write(GastosFijosCompanion(categoriaId: Value(moverA)));
      await (_bd.delete(_bd.presupuestos)..where((t) => t.categoriaId.equals(id))).go();
      // Lo aprendido sobre esa categoría ya no sirve para proponer nada.
      await (_bd.delete(_bd.reglas)..where((t) => t.categoriaId.equals(id))).go();
      await (_bd.delete(_bd.correcciones)..where((t) => t.categoriaId.equals(id))).go();
      await (_bd.delete(_bd.categorias)..where((t) => t.id.equals(id))).go();
    });
  }

  // ── Excel ──

  @override
  Future<String?> exportarExcel({
    required DateTime desde,
    required DateTime hasta,
    required Set<String> hojas,
  }) async {
    final enRango = entreFechas(await obtenerMovimientos(), desde, hasta);
    if (enRango.isEmpty) return null;
    final bytes = crearExcel(
      movimientos: enRango,
      categorias: await obtenerCategorias(),
      hasta: hasta,
      hojas: hojas,
    );
    // Se guarda en la carpeta temporal de la app; desde ahí se comparte o se guarda donde
    // la persona elija. El nombre lleva la fecha de hoy: YupanaPay_2026-11-15.xlsx
    final carpeta = await (_carpetaParaExportar ?? getTemporaryDirectory)();
    final hoy = DateTime.now();
    final fecha = '${hoy.year}-${hoy.month.toString().padLeft(2, '0')}-${hoy.day.toString().padLeft(2, '0')}';
    final archivo = File(p.join(carpeta.path, 'YupanaPay_$fecha.xlsx'));
    await archivo.writeAsBytes(bytes, flush: true);
    return archivo.path;
  }
}
