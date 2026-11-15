// Qué hace: versión de MUESTRA del repositorio. Guarda todo en la memoria del celular
//           mientras la app está abierta (al cerrarla, vuelve a los datos de ejemplo).
// Lenguaje: Dart.
//
// Desde la Fase 1 la app usa RepositorioDrift (la base de datos cifrada). Este archivo
// queda para las pruebas automáticas y para la pantalla "Sistema de diseño".
import '../dominio/modelos.dart';
import 'datos_ejemplo.dart';
import 'repositorio_finanzas.dart';

class RepositorioEjemplo implements RepositorioFinanzas {
  RepositorioEjemplo() : _movimientos = crearMovimientosEjemplo(DateTime.now());

  final List<Movimiento> _movimientos;
  final List<Categoria> _categorias = List.of(categoriasEjemplo);

  /// Pequeña espera para imitar una base de datos y poder ver las pantallas de carga.
  Future<void> _espera([int ms = 250]) => Future<void>.delayed(Duration(milliseconds: ms));

  @override
  Future<List<Movimiento>> obtenerMovimientos() async {
    await _espera(700);
    final copia = List<Movimiento>.of(_movimientos);
    copia.sort((a, b) => b.fecha.compareTo(a.fecha)); // del más reciente al más antiguo
    return copia;
  }

  @override
  Future<void> guardarMovimiento(Movimiento movimiento) async {
    await _espera();
    _movimientos.add(movimiento);
  }

  @override
  Future<void> editarMovimiento(Movimiento movimiento) async {
    await _espera();
    final posicion = _movimientos.indexWhere((m) => m.id == movimiento.id);
    if (posicion >= 0) _movimientos[posicion] = movimiento;
  }

  @override
  Future<void> eliminarMovimiento(String id) async {
    await _espera();
    _movimientos.removeWhere((m) => m.id == id);
  }

  @override
  Future<List<Categoria>> obtenerCategorias() async => List.of(_categorias);

  @override
  Future<void> guardarCategoria(Categoria categoria) async {
    final posicion = _categorias.indexWhere((c) => c.id == categoria.id);
    if (posicion >= 0) {
      _categorias[posicion] = categoria;
    } else {
      _categorias.add(categoria);
    }
  }

  @override
  Future<void> eliminarCategoria(String id, {required String moverA}) async {
    for (var i = 0; i < _movimientos.length; i++) {
      if (_movimientos[i].categoriaId == id) {
        _movimientos[i] = _movimientos[i].copyWith(categoriaId: moverA);
      }
    }
    _categorias.removeWhere((c) => c.id == id);
  }

  @override
  Future<String?> exportarExcel({
    required DateTime desde,
    required DateTime hasta,
    required Set<String> hojas,
  }) async {
    await _espera(400);
    return null; // Fase 1: aquí se generará el archivo .xlsx con el paquete `excel`.
  }
}
