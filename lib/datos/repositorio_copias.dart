// Qué hace: guarda la respuesta a "¿Es el mismo pago?". Si es el mismo, junta los dos
//           movimientos en uno sin perder lo que la persona ya había puesto; si son dos, deja de
//           preguntar.
// Lenguaje: Dart (Drift).
import 'package:drift/drift.dart';

import '../dominio/modelos.dart';
import '../dominio/reglas_avisos.dart';
import 'base_de_datos/base_de_datos.dart';

class RepositorioCopias {
  RepositorioCopias(this._bd);
  final BaseDeDatos _bd;

  Future<FilaMovimiento?> _leer(String id) =>
      (_bd.select(_bd.movimientos)..where((m) => m.id.equals(id))).getSingleOrNull();

  Future<void> _cambiar(String id, MovimientosCompanion cambios) =>
      (_bd.update(_bd.movimientos)..where((m) => m.id.equals(id))).write(cambios);

  /// "Son dos": se quedan los dos y no se vuelve a preguntar.
  Future<void> sonDos(String copiaId) => _cambiar(copiaId, const MovimientosCompanion(posibleCopiaDe: Value(null)));

  /// "Es el mismo": queda uno solo. Se conserva el que la persona ya revisó (con su categoría);
  /// si ninguno o los dos lo están, aquel en el que escribió algo desde la notificación, y si no,
  /// el primero que se anotó.
  Future<void> unir(String copiaId) => _bd.transaction(() async {
        final copia = await _leer(copiaId);
        final originalId = copia?.posibleCopiaDe;
        if (copia == null || originalId == null) return;
        final original = await _leer(originalId);
        if (original == null) return sonDos(copiaId);

        final soloEscribioEnLaCopia = loEscritoEn(original.nota).isEmpty && loEscritoEn(copia.nota).isNotEmpty;
        final seQuedaLaCopia = original.porRevisar && (!copia.porRevisar || soloEscribioEnLaCopia);
        final queda = seQuedaLaCopia ? copia : original;
        final sale = seQuedaLaCopia ? original : copia;

        // Lo que apuntaba al que sale pasa al que queda.
        await (_bd.update(_bd.avisos)..where((a) => a.movimientoId.equals(sale.id)))
            .write(AvisosCompanion(movimientoId: Value(queda.id)));
        await (_bd.update(_bd.reservas)..where((r) => r.movimientoId.equals(sale.id)))
            .write(ReservasCompanion(movimientoId: Value(queda.id)));
        await (_bd.update(_bd.movimientos)..where((m) => m.posibleCopiaDe.equals(sale.id)))
            .write(MovimientosCompanion(posibleCopiaDe: Value(queda.id)));
        await (_bd.delete(_bd.correcciones)..where((c) => c.movimientoId.equals(sale.id))).go();
        await (_bd.delete(_bd.movimientos)..where((m) => m.id.equals(sale.id))).go();

        // Uno salió y el otro entró: es dinero entre cuentas propias.
        final entreMisCuentas = queda.entreMisCuentas || sale.entreMisCuentas || queda.tipo != sale.tipo;
        // El banco sabe mejor por dónde salió la plata que lo anotado a mano.
        final delBanco = queda.origen == OrigenDato.manual && sale.origen != OrigenDato.manual;
        final nota = queda.tipo != sale.tipo && queda.porRevisar
            ? notaBancoAYape
            : queda.nota.isEmpty
                ? sale.nota
                : queda.nota;
        await _cambiar(
          queda.id,
          MovimientosCompanion(
            posibleCopiaDe: Value(seQuedaLaCopia ? original.posibleCopiaDe : queda.posibleCopiaDe),
            entreMisCuentas: Value(entreMisCuentas),
            esGastoFijo: Value(queda.esGastoFijo || sale.esGastoFijo),
            metodo: delBanco ? Value(sale.metodo) : const Value.absent(),
            banco: delBanco ? Value(sale.banco) : const Value.absent(),
            comercio: queda.comercio.isEmpty ? Value(sale.comercio) : const Value.absent(),
            nota: Value(notaSinPerderLoEscrito(nota, [queda.nota, sale.nota])),
          ),
        );
      });
}
