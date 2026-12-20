// Qué hace: calcula el SALDO DIARIO: convierte "me quedan tantos soles" en "puedo gastar tanto
//           hoy". Cuenta por ciclo de depósito (de un depósito al siguiente), no por mes. No
//           dibuja nada ni toca la base de datos: recibe datos y devuelve números. Tiene
//           pruebas en test/ciclo_test.dart.
// Lenguaje: Dart.
import 'calculos.dart';
import 'calendario_ciclo.dart';
import 'modelos.dart';
import 'planes.dart';

// ───────────────────────────── Lo que entra ─────────────────────────────

/// De un depósito al siguiente. El día del próximo depósito ya no pertenece a este ciclo.
///
/// No guarda cuánto se cobró: el depósito es un movimiento de ingreso más, y tenerlo también
/// aquí haría contarlo dos veces.
class Ciclo {
  Ciclo({
    this.id = '',
    required DateTime inicio,
    required DateTime proximoDeposito,
    this.cuentaDesde,
    this.saldoInicialCentimos = 0,
  })  : inicio = exigirDia(inicio),
        proximoDeposito = exigirDia(proximoDeposito);

  /// Vacío mientras no se guardó en la base de datos.
  final String id;

  /// Día de Lima en que entró la plata (ver la nota sobre días en calendario_ciclo.dart).
  final DateTime inicio;

  /// Día de Lima en que se espera el siguiente depósito.
  final DateTime proximoDeposito;

  /// Para quien configura su ciclo a medio camino: el momento en que respondió "¿cuánto te
  /// queda hoy?". Lo anterior no se cuenta, porque esa respuesta ya lo incluye. Null si el
  /// ciclo se sigue desde el depósito.
  final DateTime? cuentaDesde;

  /// La plata que ya tenía al empezar a contar: su respuesta a "¿cuánto te queda hoy?", o lo
  /// que le sobró del ciclo anterior si quiso sumarlo. Nunca es el depósito.
  final int saldoInicialCentimos;

  /// El primer día que se cuenta: entre este y el próximo depósito se reparte la plata.
  DateTime get primerDia {
    final desde = cuentaDesde;
    return desde == null ? inicio : diaDeLima(desde);
  }

  /// True si ese momento cae dentro del ciclo, según el día que era en Lima.
  bool contiene(DateTime instante) {
    final dia = diaDeLima(instante);
    return !dia.isBefore(inicio) && dia.isBefore(proximoDeposito);
  }

  /// True si un movimiento de ese momento suma o resta en este ciclo. El límite de arriba no
  /// se mira: si el depósito se atrasa, lo que se gasta mientras tanto sale de esta plata.
  bool cuenta(DateTime instante) {
    if (diaDeLima(instante).isBefore(inicio)) return false;
    final desde = cuentaDesde;
    return desde == null || !instante.isBefore(desde);
  }
}

/// Plata apartada para un gasto que ya se sabe que viene ("el cuarto, S/ 200, el 20").
/// Al pagarse deja de contar, porque ese día el gasto real entra como movimiento.
class Reserva {
  const Reserva({
    this.id = '',
    required this.nombre,
    required this.montoCentimos,
    this.fecha,
    this.pagada = false,
    this.movimientoId,
  });

  /// Vacío mientras no se guardó en la base de datos.
  final String id;
  final String nombre;
  final int montoCentimos;

  /// Día en que se piensa pagar. Es solo para mostrarlo: no cambia el cálculo.
  final DateTime? fecha;
  final bool pagada;

  /// El gasto real con el que se pagó. Null si todavía no se paga.
  final String? movimientoId;
}

// ───────────────────────────── Lo que sale ─────────────────────────────

/// Cómo está el saldo de hoy frente al que había al empezar el ciclo. Es un dato para
/// informar: los textos que lo acompañen no deben juzgar a la persona.
enum EstadoSaldo {
  /// Desde el 90 % del saldo inicial.
  holgado,

  /// Desde el 60 %.
  ajustado,

  /// Menos del 60 %.
  corto,

  /// No queda disponible.
  sinPlata,
}

/// Respuesta del cálculo. Son tres casos, y `switch` obliga a la pantalla a atender los tres.
sealed class ResultadoCiclo {
  const ResultadoCiclo();
}

/// Nadie configuró un ciclo. No es lo mismo que cero: un "S/ 0" se leería como "no te queda
/// nada", así que la pantalla simplemente no muestra el número.
class SinCiclo extends ResultadoCiclo {
  const SinCiclo();
}

/// Ya llegó el día esperado y todavía no se confirma el depósito. Se muestra lo disponible
/// sin dividir: repartirlo entre los días de un ciclo que no empezó sería inventar un dato.
class DepositoPendiente extends ResultadoCiclo {
  const DepositoPendiente({required this.disponibleCentimos, required this.esperado});

  /// Nunca negativo.
  final int disponibleCentimos;

  /// Día en que se esperaba el depósito.
  final DateTime esperado;
}

/// Un ciclo en curso: aquí está el saldo diario.
class CicloActivo extends ResultadoCiclo {
  const CicloActivo({
    required this.inicio,
    required this.proximoDeposito,
    required this.ingresoCentimos,
    required this.gastadoCentimos,
    required this.reservadoCentimos,
    required this.diasRestantes,
    required this.diasDelCiclo,
    int? diasARepartir,
  }) : diasARepartir = diasARepartir ?? diasDelCiclo;

  final DateTime inicio;
  final DateTime proximoDeposito;

  /// Todo lo que entró en el ciclo: el depósito, cualquier otro ingreso y lo que ya había al
  /// empezar a contar.
  final int ingresoCentimos;
  final int gastadoCentimos;

  /// Suma de las reservas sin pagar.
  final int reservadoCentimos;

  /// Días que faltan, contando hoy. Mínimo 1.
  final int diasRestantes;

  /// Días que dura el ciclo completo. Mínimo 1.
  final int diasDelCiclo;

  /// Entre cuántos días se repartía la plata al empezar a contar. Es igual a [diasDelCiclo],
  /// salvo para quien empezó a medio camino: comparar lo que le quedaba ese día con el ciclo
  /// entero haría parecer que va holgado sin ser cierto.
  final int diasARepartir;

  /// Lo que queda para gastar. Puede ser negativo si se gastó o se apartó más de lo que entró.
  int get disponibleCentimos => ingresoCentimos - gastadoCentimos - reservadoCentimos;

  /// Cuánto se puede gastar hoy. Se redondea hacia abajo, para no prometer un céntimo que
  /// no existe, y nunca es negativo.
  int get saldoDiarioCentimos => _repartir(disponibleCentimos, diasRestantes);

  /// El saldo diario del primer día, antes de gastar nada. Sirve de comparación.
  int get saldoDiarioInicialCentimos => _repartir(ingresoCentimos, diasARepartir);

  EstadoSaldo get estado {
    if (disponibleCentimos <= 0) return EstadoSaldo.sinPlata;
    final inicial = saldoDiarioInicialCentimos;
    // Queda plata y no hay con qué compararla: no hay motivo de alarma.
    if (inicial == 0) return EstadoSaldo.holgado;
    // Se multiplica en vez de dividir para comparar porcentajes sin decimales.
    final actual = saldoDiarioCentimos * 100;
    if (actual >= inicial * 90) return EstadoSaldo.holgado;
    if (actual >= inicial * 60) return EstadoSaldo.ajustado;
    return EstadoSaldo.corto;
  }

  /// Cuánto baja el saldo diario por tener plata apartada. Se resta el saldo con y sin
  /// reservas, en vez de dividir lo apartado entre los días: si lo apartado supera lo que
  /// hay, el saldo se queda en 0 y esa división diría que baja más de lo que baja.
  int get costoDiarioDeReservasCentimos =>
      _repartir(ingresoCentimos - gastadoCentimos, diasRestantes) - saldoDiarioCentimos;

  /// "¿Puedo gastar esto?": cómo quedaría el saldo diario si se gasta [montoCentimos].
  int siGasto(int montoCentimos) => _repartir(disponibleCentimos - montoCentimos, diasRestantes);
}

/// Reparte un monto entre los días, hacia abajo y sin pasar nunca de 0 a negativo.
int _repartir(int centimos, int dias) => centimos <= 0 ? 0 : centimos ~/ dias;

// ───────────────────────────── El cálculo ─────────────────────────────

/// Calcula cómo va [ciclo] en el momento [ahora].
///
/// De [movimientos] solo toma los que caen dentro del ciclo por su fecha, no por cuándo se
/// anotaron. Los "entre mis cuentas" no cuentan. Los que están por revisar sí: esa plata ya
/// salió, aunque falte ponerles categoría.
ResultadoCiclo calcularCiclo({
  required Ciclo? ciclo,
  required Iterable<Movimiento> movimientos,
  Iterable<Reserva> reservas = const [],
  required DateTime ahora,
}) {
  if (ciclo == null) return const SinCiclo();

  final pendiente = !diaDeLima(ahora).isBefore(ciclo.proximoDeposito);
  final delCiclo =
      movimientos.where((m) => ciclo.cuenta(m.fecha) && (pendiente || ciclo.contiene(m.fecha))).toList();
  final ingreso = ciclo.saldoInicialCentimos + totalIngresos(delCiclo);
  final gastado = totalGastos(delCiclo);
  final reservado = reservas.where((r) => !r.pagada).fold(0, (suma, r) => suma + r.montoCentimos);

  if (pendiente) {
    final disponible = ingreso - gastado - reservado;
    return DepositoPendiente(
      disponibleCentimos: disponible < 0 ? 0 : disponible,
      esperado: ciclo.proximoDeposito,
    );
  }

  return CicloActivo(
    inicio: ciclo.inicio,
    proximoDeposito: ciclo.proximoDeposito,
    ingresoCentimos: ingreso,
    gastadoCentimos: gastado,
    reservadoCentimos: reservado,
    diasRestantes: diasRestantes(ahora, ciclo.proximoDeposito),
    diasDelCiclo: diasDelCiclo(ciclo.inicio, ciclo.proximoDeposito),
    diasARepartir: diasDelCiclo(ciclo.primerDia, ciclo.proximoDeposito),
  );
}

/// Un gasto fijo que vence dentro del ciclo y todavía no se paga.
typedef GastoFijoDelCiclo = ({GastoFijo gasto, DateTime vence});

/// Los gastos fijos sin pagar que vencen antes del próximo depósito, aunque caigan en otro mes:
/// si cobras el 25, el alquiler del día 1 también sale de esta plata.
///
/// Los que vencieron antes de empezar a contar no entran: quien respondió "¿cuánto te queda
/// hoy?" ya los pagó o ya los descontó.
List<GastoFijoDelCiclo> gastosFijosDelCiclo(
  Ciclo ciclo,
  Iterable<GastoFijo> gastos,
  Iterable<Movimiento> movimientos,
) {
  final anotados = {for (final m in movimientos) m.id};
  final pendientes = <GastoFijoDelCiclo>[];
  for (final gasto in gastos) {
    final primero = ciclo.primerDia;
    // Un ciclo puede tocar dos o tres meses del calendario, y el gasto vence en cada uno.
    for (var mes = DateTime(primero.year, primero.month);
        DateTime.utc(mes.year, mes.month).isBefore(ciclo.proximoDeposito);
        mes = DateTime(mes.year, mes.month + 1)) {
      final fecha = fechaDeVencimiento(gasto, mes);
      final vence = DateTime.utc(fecha.year, fecha.month, fecha.day);
      if (vence.isBefore(primero) || !vence.isBefore(ciclo.proximoDeposito)) continue;
      if (!anotados.contains(idDelPago(gasto.id, mes))) pendientes.add((gasto: gasto, vence: vence));
    }
  }
  return pendientes..sort((a, b) => a.vence.compareTo(b.vence));
}

/// Todo lo que se muestra de un ciclo, ya calculado.
class ResumenCiclo {
  const ResumenCiclo({
    required this.ciclo,
    required this.resultado,
    required this.reservas,
    required this.gastosFijos,
    required this.ahorroCentimos,
  });

  final Ciclo ciclo;

  /// [CicloActivo] o [DepositoPendiente]; nunca [SinCiclo].
  final ResultadoCiclo resultado;

  /// Las reservas del ciclo, también las ya pagadas.
  final List<Reserva> reservas;
  final List<GastoFijoDelCiclo> gastosFijos;

  /// Lo que la persona quiere que le quede al final. 0 si no pidió guardar nada.
  final int ahorroCentimos;
}

/// Junta en una sola respuesta el ciclo, las reservas, los gastos fijos y el ahorro. Lo usan
/// Inicio, la notificación, el chat y el widget, para que todos digan el mismo número.
/// Null si no hay ciclo.
ResumenCiclo? resumirCiclo({
  required Ciclo? ciclo,
  required Iterable<Movimiento> movimientos,
  List<Reserva> reservas = const [],
  Iterable<GastoFijo> gastosFijos = const [],
  int ahorroCentimos = 0,
  required DateTime ahora,
}) {
  if (ciclo == null) return null;
  final fijos = gastosFijosDelCiclo(ciclo, gastosFijos, movimientos);
  // Terminado el ciclo, lo que sobró ES el ahorro: descontarlo diría que no quedó nada.
  final terminado = !diaDeLima(ahora).isBefore(ciclo.proximoDeposito);
  final ahorro = terminado || ahorroCentimos < 0 ? 0 : ahorroCentimos;
  return ResumenCiclo(
    ciclo: ciclo,
    reservas: reservas,
    gastosFijos: fijos,
    ahorroCentimos: ahorro,
    resultado: calcularCiclo(
      ciclo: ciclo,
      movimientos: movimientos,
      reservas: [
        ...reservas,
        for (final (:gasto, :vence) in fijos)
          Reserva(nombre: gasto.nombre, montoCentimos: gasto.montoCentimos, fecha: vence),
        if (ahorro > 0) Reserva(nombre: 'Ahorro', montoCentimos: ahorro),
      ],
      ahora: ahora,
    ),
  );
}

/// Lo que quedaba del ciclo justo antes del día [dia] en que llegó el depósito nuevo. No usa lo
/// disponible de la pantalla, que ya podría incluir ese depósito. Tampoco resta las reservas:
/// las que sigan pendientes se descuentan en el ciclo nuevo. Nunca es negativo.
int sobranteAntesDe(DateTime dia, {required Ciclo ciclo, required Iterable<Movimiento> movimientos}) {
  final previos = movimientos.where((m) => ciclo.cuenta(m.fecha) && diaDeLima(m.fecha).isBefore(dia));
  final queda = ciclo.saldoInicialCentimos + totalIngresos(previos) - totalGastos(previos);
  return queda < 0 ? 0 : queda;
}

/// Los ingresos que podrían ser el depósito esperado, del más grande al más chico. Sirven para
/// enlazar el que la app ya anotó sola (por un SMS del banco) en vez de anotarlo otra vez.
List<Movimiento> posiblesDepositos(Ciclo ciclo, Iterable<Movimiento> movimientos) {
  final desde = ciclo.proximoDeposito.subtract(const Duration(days: diasDeAdelanto));
  return movimientos
      .where((m) =>
          m.tipo == TipoMovimiento.ingreso &&
          m.cuentaEnTotales &&
          // El depósito con el que se abrió este ciclo no puede abrir también el siguiente.
          diaDeLima(m.fecha).isAfter(ciclo.inicio) &&
          !diaDeLima(m.fecha).isBefore(desde))
      .toList()
    ..sort((a, b) => b.montoCentimos.compareTo(a.montoCentimos));
}

/// Abre el ciclo que empieza con un depósito que ya entró. Empieza el día en que llegó la
/// plata y no el día esperado, porque desde ese día se está usando.
///
/// [sobranteCentimos] es lo que quedaba del ciclo anterior, si la persona quiso sumarlo.
Ciclo abrirCiclo({required DateTime instanteDelCobro, required int diaEsperado, int sobranteCentimos = 0}) {
  final dia = diaDeLima(instanteDelCobro);
  return Ciclo(
    inicio: dia,
    proximoDeposito: proximoDepositoTrasCobrar(dia, diaEsperado),
    saldoInicialCentimos: sobranteCentimos,
  );
}

/// Abre el ciclo de quien lo configura a medio camino. Lo que gastó antes no está anotado,
/// así que se parte de lo que dice tener ahora ([saldoCentimos]) y se cuenta desde [ahora].
Ciclo abrirCicloEmpezado({required DateTime ahora, required int diaEsperado, required int saldoCentimos}) {
  final hoy = diaDeLima(ahora);
  return Ciclo(
    inicio: depositoAnterior(hoy, diaEsperado),
    proximoDeposito: proximoDeposito(hoy, diaEsperado),
    cuentaDesde: ahora,
    saldoInicialCentimos: saldoCentimos,
  );
}
