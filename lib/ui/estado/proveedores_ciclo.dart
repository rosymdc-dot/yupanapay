// Qué hace: guarda el ESTADO del ciclo de depósito (el saldo diario y las reservas) y avisa a
//           las pantallas cuando algo cambia. Las cuentas están en dominio/ciclo.dart.
// Lenguaje: Dart (Flutter + Riverpod).
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../datos/categorias_iniciales.dart';
import '../../datos/repositorio_ciclo.dart';
import '../../dominio/calendario_ciclo.dart';
import '../../dominio/ciclo.dart';
import '../../dominio/clasificador/clasificador.dart';
import '../../dominio/modelos.dart';
import 'proveedores.dart';
import 'proveedores_planes.dart';

/// La hora actual. Las pruebas ponen otra para "viajar" al día del depósito.
final relojProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final repositorioCicloProvider = Provider<RepositorioCiclo>(
  (ref) => RepositorioCiclo(ref.watch(baseDeDatosProvider)),
);

/// El ciclo en curso con sus reservas, o null si la persona no usa el saldo por ciclo.
/// Mira los movimientos porque borrar un pago devuelve su reserva a "por pagar".
final cicloProvider = FutureProvider<({Ciclo ciclo, List<Reserva> reservas})?>((ref) async {
  ref.watch(movimientosProvider);
  final repo = ref.watch(repositorioCicloProvider);
  final ciclo = await repo.abierto();
  if (ciclo == null) return null;
  return (ciclo: ciclo, reservas: await repo.reservasDe(ciclo.id));
});

/// El saldo diario y todo lo que lo explica. Null si no hay ciclo o si aún se está leyendo.
final resumenCicloProvider = Provider<ResumenCiclo?>((ref) {
  final guardado = ref.watch(cicloProvider).valueOrNull;
  final movimientos = ref.watch(movimientosProvider).valueOrNull;
  final gastosFijos = ref.watch(gastosFijosProvider).valueOrNull;
  // Sin los gastos fijos el saldo saldría más alto de lo real: se espera a tenerlos.
  if (guardado == null || movimientos == null || gastosFijos == null) return null;
  return resumirCiclo(
    ciclo: guardado.ciclo,
    reservas: guardado.reservas,
    movimientos: movimientos,
    gastosFijos: gastosFijos,
    ahorroCentimos: ref.watch(ajustesProvider.select((a) => a.apartarAlMesCentimos)),
    ahora: ref.watch(relojProvider)(),
  );
});

/// Lo que la persona puede hacer con su ciclo.
class AccionesCiclo {
  AccionesCiclo(this._ref);
  final Ref _ref;

  RepositorioCiclo get _repo => _ref.read(repositorioCicloProvider);
  DateTime get _ahora => _ref.read(relojProvider)();

  /// Empieza a usar el saldo por ciclo a medio camino, con lo que le queda hoy.
  Future<void> empezar({required int diaEsperado, required int saldoCentimos}) async {
    await _ref.read(ajustesProvider.notifier).cambiarDiaPago(diaEsperado);
    await _repo.abrir(
      abrirCicloEmpezado(ahora: _ahora, diaEsperado: diaEsperado, saldoCentimos: saldoCentimos),
    );
    _ref.invalidate(cicloProvider);
  }

  /// Llegó el depósito: cierra este ciclo y abre el siguiente. Con [yaAnotado] se usa ese
  /// ingreso; si no, se anota uno nuevo de [montoCentimos].
  Future<void> confirmarDeposito({
    Movimiento? yaAnotado,
    int montoCentimos = 0,
    DateTime? fecha,
    MetodoPago metodo = MetodoPago.bancoNacion,
    required int diaEsperado,
    bool sumarSobrante = false,
    bool mantenerReservas = true,
  }) async {
    final guardado = await _ref.read(cicloProvider.future);
    final movimientos = await _ref.read(movimientosProvider.future);
    final cuando = yaAnotado?.fecha ?? fecha ?? _ahora;
    final sobrante = sumarSobrante && guardado != null
        ? sobranteAntesDe(diaDeLima(cuando), ciclo: guardado.ciclo, movimientos: movimientos)
        : 0;
    if (yaAnotado == null) {
      final categorias = await _ref.read(categoriasProvider.future);
      await _ref.read(movimientosProvider.notifier).guardar(Movimiento(
            id: 'm${DateTime.now().microsecondsSinceEpoch}',
            tipo: TipoMovimiento.ingreso,
            montoCentimos: montoCentimos,
            categoriaId: categorias.any((c) => c.id == 'sueldo') ? 'sueldo' : idRespaldoIngresos,
            fecha: cuando,
            metodo: metodo,
            banco: bancoDeMetodo(metodo),
            nota: 'Depósito',
          ));
    }
    await _ref.read(ajustesProvider.notifier).cambiarDiaPago(diaEsperado);
    await _repo.abrir(
      abrirCiclo(instanteDelCobro: cuando, diaEsperado: diaEsperado, sobranteCentimos: sobrante),
      mantener: [
        if (mantenerReservas && guardado != null) ...guardado.reservas.where((r) => !r.pagada),
      ],
    );
    _ref.invalidate(cicloProvider);
  }

  /// Cambia solo la fecha del próximo depósito (por ejemplo, si avisaron que se atrasa).
  Future<void> cambiarProximoDeposito(String cicloId, DateTime dia) async {
    await _repo.cambiarProximoDeposito(cicloId, dia);
    _ref.invalidate(cicloProvider);
  }

  /// Deja de usar el saldo por ciclo. Los movimientos no se tocan.
  Future<void> dejarDeUsar() async {
    await _repo.cerrar();
    _ref.invalidate(cicloProvider);
  }

  Future<void> guardarReserva(String cicloId, Reserva reserva) async {
    await _repo.guardarReserva(cicloId, reserva);
    _ref.invalidate(cicloProvider);
  }

  Future<void> eliminarReserva(String id) async {
    await _repo.eliminarReserva(id);
    _ref.invalidate(cicloProvider);
  }

  /// Un gasto ya anotado que podría ser el pago de [reserva]: mismo monto, en este ciclo y sin
  /// enlazar a otra. Sirve para preguntar antes de anotarlo dos veces.
  Movimiento? posiblePago(Reserva reserva) {
    final guardado = _ref.read(cicloProvider).valueOrNull;
    if (guardado == null) return null;
    final enlazados = {for (final r in guardado.reservas) r.movimientoId};
    return (_ref.read(movimientosProvider).valueOrNull ?? const <Movimiento>[])
        .where((m) =>
            m.esGasto &&
            m.cuentaEnTotales &&
            m.montoCentimos == reserva.montoCentimos &&
            guardado.ciclo.cuenta(m.fecha) &&
            !enlazados.contains(m.id))
        .firstOrNull;
  }

  /// Marca la reserva como pagada. Con [yaAnotado] se enlaza ese gasto; si no, se anota uno de
  /// hoy, con la categoría que sugiera su nombre.
  Future<void> pagarReserva(Reserva reserva, {Movimiento? yaAnotado}) async {
    var pago = yaAnotado;
    if (pago == null) {
      final deGasto = (await _ref.read(categoriasProvider.future)).where((c) => c.tipo == TipoMovimiento.gasto);
      final propuesta = Clasificador(categoriasDisponibles: deGasto.map((c) => c.id)).clasificar(texto: reserva.nombre);
      pago = Movimiento(
        id: _idDelPago(reserva),
        tipo: TipoMovimiento.gasto,
        montoCentimos: reserva.montoCentimos,
        categoriaId: propuesta.mejor?.categoriaId ?? idRespaldoGastos,
        fecha: _ahora,
        metodo: MetodoPago.efectivo,
        nota: reserva.nombre,
      );
      await _ref.read(movimientosProvider.notifier).guardar(pago);
    }
    await _repo.marcarPagada(reserva.id, movimientoId: pago.id);
    _ref.invalidate(cicloProvider);
  }

  /// Deshace "ya lo pagué". Solo borra el gasto si lo había anotado la propia reserva.
  Future<void> deshacerPago(Reserva reserva) async {
    if (reserva.movimientoId == _idDelPago(reserva)) {
      await _ref.read(movimientosProvider.notifier).eliminar(_idDelPago(reserva));
    }
    await _repo.desmarcarPagada(reserva.id);
    _ref.invalidate(cicloProvider);
  }

  String _idDelPago(Reserva reserva) => 'reserva_${reserva.id}';
}

final accionesCicloProvider = Provider<AccionesCiclo>(AccionesCiclo.new);
