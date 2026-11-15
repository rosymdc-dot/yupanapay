// Qué hace: es el "contrato" de datos de la app. Las pantallas SOLO hablan con estas
//           funciones; nunca saben si detrás hay datos de ejemplo o la base de datos real.
// Lenguaje: Dart.
//
// ┌──────────────────────────────────────────────────────────────────────────────┐
// │ PUNTO DE CONEXIÓN CON LOS DATOS REALES                                       │
// │ Fase 0: se usa RepositorioEjemplo (datos de muestra en memoria).             │
// │ Fase 1: se creará RepositorioDrift (SQLite + SQLCipher) que implemente esta  │
// │ misma clase, y solo se cambiará UNA línea en ui/estado/proveedores.dart.     │
// │ Ninguna pantalla tendrá que modificarse.                                     │
// └──────────────────────────────────────────────────────────────────────────────┘
import '../dominio/modelos.dart';

abstract class RepositorioFinanzas {
  Future<List<Movimiento>> obtenerMovimientos();
  Future<void> guardarMovimiento(Movimiento movimiento);
  Future<void> editarMovimiento(Movimiento movimiento);
  Future<void> eliminarMovimiento(String id);
  Future<List<Categoria>> obtenerCategorias();

  /// Crea el archivo de Excel y devuelve su ubicación.
  /// Devuelve null si todavía no está disponible (Fase 0).
  Future<String?> exportarExcel({
    required DateTime desde,
    required DateTime hasta,
    required Set<String> hojas,
  });
}
