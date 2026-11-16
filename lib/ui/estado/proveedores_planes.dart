// Qué hace: guarda el ESTADO de la Fase 4 (gastos fijos, presupuestos y metas de ahorro) y
//           avisa a las pantallas cuando algo cambia para que se redibujen.
// Lenguaje: Dart (Flutter + Riverpod).
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../datos/repositorio_planes.dart';
import '../../dominio/planes.dart';
import 'proveedores.dart';

/// El que lee y guarda los planes en la base de datos cifrada.
final repositorioPlanesProvider = Provider<RepositorioPlanes>(
  (ref) => RepositorioPlanes(ref.watch(baseDeDatosProvider)),
);

// Los dos primeros miran también las categorías: si se elimina una, sus gastos fijos
// cambian de categoría y su presupuesto se quita, así que hay que volver a leerlos.
final gastosFijosProvider = FutureProvider<List<GastoFijo>>((ref) {
  ref.watch(categoriasProvider);
  return ref.watch(repositorioPlanesProvider).obtenerGastosFijos();
});

final presupuestosProvider = FutureProvider<List<Presupuesto>>((ref) {
  ref.watch(categoriasProvider);
  return ref.watch(repositorioPlanesProvider).obtenerPresupuestos();
});

final metasProvider = FutureProvider<List<MetaDeAhorro>>(
  (ref) => ref.watch(repositorioPlanesProvider).obtenerMetas(),
);

/// Acciones sobre los planes. Después de cada cambio se vuelven a leer de la base de
/// datos, para que todas las pantallas muestren lo mismo.
class AccionesPlanes {
  AccionesPlanes(this._ref);
  final Ref _ref;

  RepositorioPlanes get _repo => _ref.read(repositorioPlanesProvider);

  Future<void> guardarGastoFijo(GastoFijo gasto) async {
    await _repo.guardarGastoFijo(gasto);
    _ref.invalidate(gastosFijosProvider);
  }

  Future<void> eliminarGastoFijo(String id) async {
    await _repo.eliminarGastoFijo(id);
    _ref.invalidate(gastosFijosProvider);
  }

  /// Anota el pago de este mes como un gasto de hoy. Si ya estaba anotado, no hace nada.
  /// Devuelve true si lo anotó.
  Future<bool> marcarPagado(GastoFijo gasto) async {
    final ahora = DateTime.now();
    final movimientos = await _ref.read(movimientosProvider.future);
    if (estaPagado(gasto, movimientos, ahora)) return false;
    await _ref.read(movimientosProvider.notifier).guardar(movimientoDePago(gasto, ahora));
    return true;
  }

  /// Deshace "marcar pagado": borra el gasto que se había anotado este mes.
  Future<void> desmarcarPagado(GastoFijo gasto) async {
    await _ref.read(movimientosProvider.notifier).eliminar(idDelPago(gasto.id, DateTime.now()));
  }

  Future<void> guardarPresupuesto(Presupuesto presupuesto) async {
    await _repo.guardarPresupuesto(presupuesto);
    _ref.invalidate(presupuestosProvider);
  }

  Future<void> eliminarPresupuesto(String categoriaId) async {
    await _repo.eliminarPresupuesto(categoriaId);
    _ref.invalidate(presupuestosProvider);
  }

  Future<void> guardarMeta(MetaDeAhorro meta) async {
    await _repo.guardarMeta(meta);
    _ref.invalidate(metasProvider);
  }

  Future<void> eliminarMeta(String id) async {
    await _repo.eliminarMeta(id);
    _ref.invalidate(metasProvider);
  }
}

final accionesPlanesProvider = Provider<AccionesPlanes>(AccionesPlanes.new);
