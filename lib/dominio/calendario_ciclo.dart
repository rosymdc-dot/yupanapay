// Qué hace: las FECHAS del ciclo de depósito: qué día es en Lima, cuándo cae el próximo
//           depósito y cuántos días faltan. No mira el reloj del celular: la hora actual
//           siempre llega como dato. Tiene pruebas en test/calendario_ciclo_test.dart.
// Lenguaje: Dart.

// Aquí hay dos clases de DateTime, y mezclarlas corre el resultado un día:
//
// - INSTANTE: un momento exacto, como la fecha de un movimiento. Puede venir en UTC o en la
//   hora del celular. Los parámetros que son instantes se llaman `ahora` o `instante...`.
// - DÍA: una hoja del calendario de Lima, sin hora. Se escribe siempre igual:
//   `DateTime.utc(anio, mes, dia)`. Es UTC solo para que todos los días midan 24 horas y
//   restar dos días sea exacto; no significa "medianoche de Londres".
//
// Para pasar de instante a día se usa `diaDeLima`. Lo demás trabaja con días.

/// Lima está 5 horas detrás de UTC todo el año: Perú no usa horario de verano.
const _desfaseDeLima = Duration(hours: 5);

/// Cuántos días antes de la fecha esperada un depósito todavía cuenta como el de esa fecha.
/// Una semana: los bancos adelantan por feriados, no por medio mes.
const diasDeAdelanto = 7;

/// Día del calendario de Lima al que pertenece un momento, aunque el celular esté en otra
/// zona horaria. Un gasto de las 23:59 en Lima es de ese día, aunque en UTC ya sea mañana.
DateTime diaDeLima(DateTime instante) {
  final lima = instante.toUtc().subtract(_desfaseDeLima);
  return DateTime.utc(lima.year, lima.month, lima.day);
}

/// El momento exacto (en UTC) en que empieza un día en Lima: las 00:00 de allá.
DateTime inicioDelDia(DateTime dia) => exigirDia(dia).add(_desfaseDeLima);

/// Devuelve [dia] si de verdad es un día (`DateTime.utc(anio, mes, dia)`) y falla si es otra
/// cosa. Es mejor un error al programar que un cálculo corrido un día sin que nadie lo note.
DateTime exigirDia(DateTime dia) {
  if (!dia.isUtc || dia != DateTime.utc(dia.year, dia.month, dia.day)) {
    throw ArgumentError.value(
        dia, 'dia', 'Se esperaba un día sin hora: DateTime.utc(anio, mes, dia) o diaDeLima(instante)');
  }
  return dia;
}

/// Días que faltan para el depósito, contando hoy. Si entra mañana, queda 1.
/// Nunca baja de 1, porque el saldo se divide entre este número.
int diasRestantes(DateTime ahora, DateTime proximoDeposito) => _diasEntre(diaDeLima(ahora), proximoDeposito);

/// Cuántos días dura el ciclo, de un depósito al siguiente. Mínimo 1.
int diasDelCiclo(DateTime inicio, DateTime proximoDeposito) => _diasEntre(inicio, proximoDeposito);

/// El primer depósito DESPUÉS de [desde] para quien cobra el día [diaEsperado] (1 a 31).
/// Si hoy es día de depósito, el próximo es el del mes que viene: el de hoy ya abre su ciclo.
DateTime proximoDeposito(DateTime desde, int diaEsperado) {
  exigirDia(desde);
  final esteMes = _depositoDelMes(desde.year, desde.month, diaEsperado);
  return esteMes.isAfter(desde) ? esteMes : _depositoDelMes(desde.year, desde.month + 1, diaEsperado);
}

/// El último depósito que ya ocurrió, contando el de [hoy]. Sirve para quien configura su
/// ciclo a medio camino: si cobró el 5 y hoy es 17, lleva doce días usando esa plata.
DateTime depositoAnterior(DateTime hoy, int diaEsperado) {
  exigirDia(hoy);
  final esteMes = _depositoDelMes(hoy.year, hoy.month, diaEsperado);
  return esteMes.isAfter(hoy) ? _depositoDelMes(hoy.year, hoy.month - 1, diaEsperado) : esteMes;
}

/// El siguiente depósito cuando la plata YA entró el día [cobroEl].
///
/// Si entró el 3 y se esperaba el 5, el depósito del 5 es el que acaba de llegar, así que el
/// siguiente es el del otro mes. Con [proximoDeposito] el ciclo duraría solo dos días.
///
/// Pendiente en UPCH-15: el adelanto que cruza de mes (cobrar a fin de mes el depósito de
/// los primeros días del siguiente). Aquí solo se compara con la fecha del mismo mes.
DateTime proximoDepositoTrasCobrar(DateTime cobroEl, int diaEsperado) {
  exigirDia(cobroEl);
  final esteMes = _depositoDelMes(cobroEl.year, cobroEl.month, diaEsperado);
  // TODO(human): UPCH-15. Si el depósito del mes SIGUIENTE cae a [diasDeAdelanto] días o menos,
  // el que acaba de llegar es ese: hay que devolver el del mes que viene después.
  final faltan = esteMes.difference(cobroEl).inDays;
  return faltan > diasDeAdelanto ? esteMes : _depositoDelMes(cobroEl.year, cobroEl.month + 1, diaEsperado);
}

/// Día en que cae el depósito en un mes. Si el mes no tiene ese día, es su último día: quien
/// cobra el 31 recibe en febrero el 28 (o el 29 si es bisiesto). [mes] puede ser 0 o 13:
/// Dart lo entiende como diciembre del año anterior o enero del siguiente.
DateTime _depositoDelMes(int anio, int mes, int diaEsperado) {
  if (diaEsperado < 1 || diaEsperado > 31) {
    throw RangeError.range(diaEsperado, 1, 31, 'diaEsperado', 'El día de depósito va del 1 al 31');
  }
  final ultimo = DateTime.utc(anio, mes + 1, 0).day;
  return DateTime.utc(anio, mes, diaEsperado > ultimo ? ultimo : diaEsperado);
}

int _diasEntre(DateTime desde, DateTime hasta) {
  final dias = exigirDia(hasta).difference(exigirDia(desde)).inDays;
  return dias < 1 ? 1 : dias;
}
