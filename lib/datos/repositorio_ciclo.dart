// Qué hace: guarda y lee en la base de datos cifrada el CICLO de depósito y sus RESERVAS (la
//           plata apartada para algo que ya se sabe que viene). No calcula nada: las cuentas
//           están en dominio/ciclo.dart.
// Lenguaje: Dart (Drift).
import 'package:drift/drift.dart';

import '../dominio/ciclo.dart';
import 'base_de_datos/base_de_datos.dart';

class RepositorioCiclo {
  RepositorioCiclo(this._bd);

  final BaseDeDatos _bd;

  /// Para que dos identificadores creados en el mismo instante no se repitan.
  static int _contador = 0;
  String _idNuevo(String prefijo) => '$prefijo${DateTime.now().microsecondsSinceEpoch}_${_contador++}';

  // ── Ciclo ──

  /// El ciclo en curso, o null si la persona no usa el saldo por ciclo.
  Future<Ciclo?> abierto() async {
    final consulta = _bd.select(_bd.ciclos)
      ..where((t) => t.cerradoEn.isNull())
      ..orderBy([(t) => OrderingTerm.desc(t.inicio)])
      ..limit(1);
    final f = await consulta.getSingleOrNull();
    if (f == null) return null;
    return Ciclo(
      id: f.id,
      inicio: f.inicio,
      proximoDeposito: f.proximoDeposito,
      cuentaDesde: f.cuentaDesde,
      saldoInicialCentimos: f.saldoInicialCentimos,
    );
  }

  /// Empieza un ciclo y cierra el anterior, si había. [mantener] son las reservas sin pagar
  /// que pasan al ciclo nuevo.
  Future<void> abrir(Ciclo ciclo, {List<Reserva> mantener = const []}) async {
    final id = _idNuevo('ciclo');
    // Todo junto: si algo falla a la mitad, no quedan dos ciclos abiertos ni ninguno.
    await _bd.transaction(() async {
      await cerrar();
      await _bd.into(_bd.ciclos).insert(
            CiclosCompanion.insert(
              id: id,
              inicio: ciclo.inicio,
              proximoDeposito: ciclo.proximoDeposito,
              cuentaDesde: Value(ciclo.cuentaDesde),
              saldoInicialCentimos: Value(ciclo.saldoInicialCentimos),
            ),
          );
      for (final reserva in mantener) {
        await guardarReserva(
          id,
          Reserva(nombre: reserva.nombre, montoCentimos: reserva.montoCentimos, fecha: reserva.fecha),
        );
      }
    });
  }

  /// Deja de usar el ciclo en curso. No borra nada: ni movimientos ni reservas.
  Future<void> cerrar() async {
    await (_bd.update(_bd.ciclos)..where((t) => t.cerradoEn.isNull()))
        .write(CiclosCompanion(cerradoEn: Value(DateTime.now())));
  }

  Future<void> cambiarProximoDeposito(String cicloId, DateTime dia) async {
    await (_bd.update(_bd.ciclos)..where((t) => t.id.equals(cicloId)))
        .write(CiclosCompanion(proximoDeposito: Value(dia)));
  }

  // ── Reservas ──

  /// Las reservas de un ciclo: primero las que faltan pagar, por fecha.
  Future<List<Reserva>> reservasDe(String cicloId) async {
    final consulta = _bd.select(_bd.reservas)
      ..where((t) => t.cicloId.equals(cicloId))
      ..orderBy([
        (t) => OrderingTerm.asc(t.pagada),
        (t) => OrderingTerm.asc(t.fecha.isNull()), // las que no tienen fecha van al final
        (t) => OrderingTerm.asc(t.fecha),
        (t) => OrderingTerm.asc(t.nombre),
      ]);
    return [
      for (final f in await consulta.get())
        Reserva(
          id: f.id,
          nombre: f.nombre,
          montoCentimos: f.montoCentimos,
          fecha: f.fecha,
          pagada: f.pagada,
          movimientoId: f.movimientoId,
        ),
    ];
  }

  /// Crea una reserva (si su id está vacío) o guarda los cambios de una que ya existe.
  Future<void> guardarReserva(String cicloId, Reserva reserva) async {
    await _bd.into(_bd.reservas).insertOnConflictUpdate(
          ReservasCompanion.insert(
            id: reserva.id.isEmpty ? _idNuevo('res') : reserva.id,
            cicloId: cicloId,
            nombre: reserva.nombre,
            montoCentimos: reserva.montoCentimos,
            fecha: Value(reserva.fecha),
            pagada: Value(reserva.pagada),
            movimientoId: Value(reserva.movimientoId),
          ),
        );
  }

  /// Marca la reserva como pagada con ese gasto: deja de descontarse, porque el gasto ya resta.
  Future<void> marcarPagada(String reservaId, {required String movimientoId}) async {
    await (_bd.update(_bd.reservas)..where((t) => t.id.equals(reservaId)))
        .write(ReservasCompanion(pagada: const Value(true), movimientoId: Value(movimientoId)));
  }

  /// La reserva vuelve a estar sin pagar. El gasto enlazado no se toca.
  Future<void> desmarcarPagada(String reservaId) async {
    await (_bd.update(_bd.reservas)..where((t) => t.id.equals(reservaId)))
        .write(const ReservasCompanion(pagada: Value(false), movimientoId: Value(null)));
  }

  Future<void> eliminarReserva(String id) async {
    await (_bd.delete(_bd.reservas)..where((t) => t.id.equals(id))).go();
  }
}
