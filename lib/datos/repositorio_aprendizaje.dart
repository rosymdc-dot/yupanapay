// Qué hace: guarda y lee las categorías que la PERSONA eligió con su dedo, para que la app las
//           proponga la próxima vez. Todo queda en la base cifrada del celular. Lo que la app
//           propuso y nadie tocó no se guarda: si no, se daría la razón a sí misma.
// Lenguaje: Dart (Drift).
import 'package:drift/drift.dart';

import '../dominio/clasificador/memoria.dart';
import '../dominio/modelos.dart';
import 'base_de_datos/base_de_datos.dart';

class RepositorioAprendizaje {
  RepositorioAprendizaje(this._bd);
  final BaseDeDatos _bd;

  /// Todo lo que la persona eligió, de lo más antiguo a lo más reciente.
  Future<List<Correccion>> correcciones() async {
    final filas = await (_bd.select(_bd.correcciones)..orderBy([(c) => OrderingTerm.asc(c.fecha)])).get();
    return [
      for (final f in filas)
        Correccion(categoriaId: f.categoriaId, fecha: f.fecha, texto: f.textoEscrito, nombre: f.nombre),
    ];
  }

  /// Anota que la persona eligió la categoría de [movimiento]. Si cambia de idea sobre el mismo
  /// movimiento, la nueva reemplaza a la anterior. [textoEscrito] es solo lo que escribió la
  /// persona, no las notas que arma la app ("Yape a Luz Díaz").
  Future<void> anotarEleccion(Movimiento movimiento, {String textoEscrito = ''}) =>
      _bd.into(_bd.correcciones).insertOnConflictUpdate(
            CorreccionesCompanion.insert(
              movimientoId: movimiento.id,
              categoriaId: movimiento.categoriaId,
              textoEscrito: Value(textoEscrito.isEmpty ? null : textoAcotado(textoEscrito)),
              nombre: Value(movimiento.comercio.isEmpty ? null : textoAcotado(movimiento.comercio)),
              fecha: DateTime.now(),
            ),
          );
}
