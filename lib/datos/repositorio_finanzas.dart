// Qué hace: es el "contrato" de datos de la app. Las pantallas SOLO hablan con estas
//           funciones; nunca saben si detrás hay datos de ejemplo o la base de datos real.
// Lenguaje: Dart.
//
// PUNTO DE CONEXIÓN CON LOS DATOS
// - RepositorioDrift (repositorio_drift.dart): la base de datos cifrada. Es la que usa la app.
// - RepositorioEjemplo (repositorio_ejemplo.dart): datos de muestra en memoria, para pruebas.
// Cuál se usa se decide en UNA línea de ui/estado/proveedores.dart.
import '../dominio/modelos.dart';

abstract class RepositorioFinanzas {
  Future<List<Movimiento>> obtenerMovimientos();
  Future<void> guardarMovimiento(Movimiento movimiento);
  Future<void> editarMovimiento(Movimiento movimiento);
  Future<void> eliminarMovimiento(String id);
  Future<List<Categoria>> obtenerCategorias();

  /// Crea una categoría nueva o guarda los cambios de una que ya existe (mismo id).
  Future<void> guardarCategoria(Categoria categoria);

  /// Elimina una categoría. Sus movimientos NO se borran: pasan a la categoría [moverA].
  Future<void> eliminarCategoria(String id, {required String moverA});

  /// Crea el archivo de Excel con los movimientos entre [desde] y [hasta] y devuelve
  /// dónde quedó guardado. Devuelve null si no hay ningún movimiento en esas fechas.
  Future<String?> exportarExcel({
    required DateTime desde,
    required DateTime hasta,
    required Set<String> hojas,
  });
}
