// Qué hace: decide si dos avisos hablan de UNA MISMA operación. Un solo pago puede avisar por
//           la app, por SMS y por correo; si se anotan los tres, parece que se gastó el triple.
//           Solo compara y responde: "la misma", "hay duda" o "son distintas". No guarda nada.
// Lenguaje: Dart.
import 'lectores_mensajes.dart';
import 'modelos.dart';
import 'reglas_avisos.dart';

/// Hasta cuánto después del pago puede llegar un aviso que no dice su hora y seguir siendo
/// sospechoso de ser el mismo. Más allá, se considera otro pago.
const ventanaDeDuda = Duration(hours: 12);

enum Parecido {
  /// Seguro: se juntan sin preguntar.
  misma,

  /// No alcanza para estar seguros: quedan los dos y se le pregunta a la persona.
  dudosa,
  distinta,
}

/// Lo que se sabe de una operación según UNO de sus avisos: una de sus "caras".
class CaraDeOperacion {
  const CaraDeOperacion({
    required this.fuente,
    required this.formato,
    required this.canal,
    required this.tipo,
    required this.fecha,
    required this.diceLaHora,
    this.numeroOperacion,
    this.esMio = false,
  });

  final FuenteAviso fuente;
  final FormatoAviso formato;
  final CanalAviso canal;
  final TipoMovimiento tipo;

  /// La hora escrita en el mensaje o, si no la trae, la hora en que llegó.
  final DateTime fecha;

  /// True si [fecha] es la hora escrita en el mensaje.
  final bool diceLaHora;
  final String? numeroOperacion;

  /// True si el nombre del aviso es el del dueño de la app.
  final bool esMio;
}

/// Compara un aviso [nuevo] con los avisos que ya tiene juntados un movimiento DEL MISMO MONTO.
Parecido compararOperaciones(CaraDeOperacion nuevo, Iterable<CaraDeOperacion> yaJuntados) {
  if (yaJuntados.isEmpty) return Parecido.distinta;

  // 1. El número de operación manda. Solo se compara dentro del mismo banco: cada uno lleva
  //    su propia numeración.
  final numeros = yaJuntados
      .where((c) => c.fuente == nuevo.fuente)
      .map((c) => c.numeroOperacion)
      .whereType<String>();
  if (nuevo.numeroOperacion != null && numeros.isNotEmpty) {
    return numeros.contains(nuevo.numeroOperacion) ? Parecido.misma : Parecido.distinta;
  }

  // 2. Tienen que poder ser caras de un mismo pago.
  if (!yaJuntados.every((c) => _puedenSerDelMismoPago(nuevo, c))) return Parecido.distinta;

  // 3. La hora.
  if (yaJuntados.any((c) => nuevo.fecha.difference(c.fecha).abs() <= ventanaParaUnirAvisos)) {
    return Parecido.misma;
  }
  return yaJuntados.any((c) => _pudoLlegarTarde(nuevo, c)) ? Parecido.dudosa : Parecido.distinta;
}

bool _puedenSerDelMismoPago(CaraDeOperacion a, CaraDeOperacion b) {
  // El mismo banco contando lo mismo por caminos distintos. Dos SMS iguales, en cambio, son
  // dos pagos: cada canal avisa una sola vez.
  if (a.fuente == b.fuente) return a.tipo == b.tipo && a.canal != b.canal;
  // De mi banco a mi propio Yape: el banco dice "enviaste" y Yape dice "recibiste".
  return _deMiBancoAMiYape(a, b) || _deMiBancoAMiYape(b, a);
}

bool _deMiBancoAMiYape(CaraDeOperacion salida, CaraDeOperacion llegada) =>
    salida.fuente == FuenteAviso.bancoNacion &&
    salida.tipo == TipoMovimiento.gasto &&
    llegada.formato == FormatoAviso.yapeRecibidoDesdeBanco &&
    llegada.esMio &&
    // El correo dice a quién se le envió. Si no fui yo, es otro pago del mismo monto.
    (salida.canal != CanalAviso.correo || salida.esMio);

/// Si uno de los dos no dice su hora, puede ser el mismo pago avisado con retraso. Un aviso
/// nunca llega antes del pago, así que eso se descarta.
bool _pudoLlegarTarde(CaraDeOperacion a, CaraDeOperacion b) {
  if (a.diceLaHora && b.diceLaHora) return false;
  final retraso = switch ((a.diceLaHora, b.diceLaHora)) {
    (true, false) => b.fecha.difference(a.fecha),
    (false, true) => a.fecha.difference(b.fecha),
    _ => a.fecha.difference(b.fecha).abs(),
  };
  return !retraso.isNegative && retraso <= ventanaDeDuda;
}
