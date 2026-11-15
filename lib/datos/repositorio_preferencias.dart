// Qué hace: guarda y lee los AJUSTES sueltos de la app (nombre, modo oscuro, si ya viste
//           la bienvenida, la huella del PIN...) en la base de datos cifrada, como pares
//           "clave = valor".
// Lenguaje: Dart (Drift).
import 'package:drift/drift.dart';

import 'base_de_datos/base_de_datos.dart';

class RepositorioPreferencias {
  RepositorioPreferencias(this._bd);

  final BaseDeDatos _bd;

  /// Devuelve todo lo guardado.
  Future<Map<String, String>> leerTodo() async {
    final filas = await _bd.select(_bd.preferencias).get();
    return {for (final f in filas) f.clave: f.valor};
  }

  /// Guarda varios valores de una vez. Un valor null borra esa clave.
  Future<void> guardar(Map<String, String?> cambios) async {
    await _bd.batch((lote) {
      for (final cambio in cambios.entries) {
        final valor = cambio.value;
        if (valor == null) {
          lote.deleteWhere(_bd.preferencias, (t) => t.clave.equals(cambio.key));
        } else {
          lote.insert(
            _bd.preferencias,
            PreferenciasCompanion.insert(clave: cambio.key, valor: valor),
            mode: InsertMode.insertOrReplace,
          );
        }
      }
    });
  }
}
