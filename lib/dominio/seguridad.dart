// Qué hace: protege el PIN. El PIN nunca se guarda tal cual: se guarda una "huella
//           matemática" (hash) que no se puede revertir. Para comprobar un PIN se calcula
//           su huella y se compara con la guardada. También dice cuánto hay que esperar
//           después de varios intentos fallidos.
// Lenguaje: Dart.
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Vueltas del cálculo para un PIN NUEVO. Más vueltas = más lento de adivinar por fuerza
/// bruta, pero también más lento de comprobar al entrar. Medido el 16 nov 2026 en un Samsung
/// de gama alta: 30 000 vueltas tardan medio segundo; 100 000, un segundo y medio. En un
/// celular modesto sería varias veces más, así que se deja en 30 000.
const vueltasActuales = 30000;

/// Vueltas con las que se guardaron los PIN antes de que la app anotara ese número.
const vueltasDeAntes = 30000;

/// Un PIN nuevo tiene exactamente [pinLargo] números.
const pinLargo = 6;

/// Antes se aceptaban PIN de 4 y 5 números. Quien tenga uno así puede entrar con él una
/// vez; enseguida la app le pide crear uno de [pinLargo].
const pinMinimo = 4;
const pinMaximo = pinLargo;

/// Cada cuántos fallos seguidos se hace esperar.
const fallosPorTanda = 5;

/// Lo máximo que se hace esperar a alguien.
const esperaMaxima = Duration(hours: 1);

/// Cuánto hay que esperar después de [fallos] intentos fallidos seguidos. La espera crece
/// con cada tanda de [fallosPorTanda]: 30 segundos, 2 minutos, 10 minutos, 30 minutos y,
/// de ahí en adelante, 1 hora. Entre tanda y tanda no se espera.
Duration esperaTrasFallos(int fallos) {
  if (fallos <= 0 || fallos % fallosPorTanda != 0) return Duration.zero;
  return switch (fallos ~/ fallosPorTanda) {
    1 => const Duration(seconds: 30),
    2 => const Duration(minutes: 2),
    3 => const Duration(minutes: 10),
    4 => const Duration(minutes: 30),
    _ => esperaMaxima,
  };
}

/// Cuánto falta para poder intentar otra vez. [bloqueadoHastaMs] es el momento guardado
/// (0 = sin espera). Si el reloj del celular se movió y la espera saldría más larga que la
/// máxima, se recorta a la máxima: nadie queda fuera para siempre.
Duration esperaRestante(int bloqueadoHastaMs, DateTime ahora) {
  final falta = Duration(milliseconds: bloqueadoHastaMs - ahora.millisecondsSinceEpoch);
  if (falta <= Duration.zero) return Duration.zero;
  return falta > esperaMaxima ? esperaMaxima : falta;
}

/// La espera dicha en simple: "30 segundos", "2 minutos", "1 hora".
String textoDeEspera(Duration espera) {
  final segundos = espera.inSeconds;
  if (segundos < 60) return segundos == 1 ? '1 segundo' : '$segundos segundos';
  final minutos = (segundos / 60).ceil();
  if (minutos < 60) return minutos == 1 ? '1 minuto' : '$minutos minutos';
  return '1 hora';
}

/// Crea una "sal": texto al azar que se mezcla con el PIN para que dos personas con el
/// mismo PIN no tengan la misma huella.
String crearSal() {
  final azar = Random.secure();
  final bytes = List<int>.generate(16, (_) => azar.nextInt(256));
  return base64Encode(bytes);
}

/// Calcula la huella del PIN (PBKDF2 con HMAC-SHA256, 32 bytes). Tarda una fracción de
/// segundo a propósito; conviene llamarla fuera de la pantalla (con `compute`).
String calcularHuellaPin(String pin, String sal, {int vueltas = vueltasActuales}) {
  final hmac = Hmac(sha256, utf8.encode(pin));
  final salBytes = base64Decode(sal);
  // PBKDF2, un solo bloque (32 bytes): U1 = HMAC(sal + 0x00000001), Un = HMAC(Un-1).
  var u = Uint8List.fromList(hmac.convert([...salBytes, 0, 0, 0, 1]).bytes);
  final resultado = Uint8List.fromList(u);
  for (var i = 1; i < vueltas; i++) {
    u = Uint8List.fromList(hmac.convert(u).bytes);
    for (var j = 0; j < resultado.length; j++) {
      resultado[j] ^= u[j];
    }
  }
  return base64Encode(resultado);
}

/// Compara dos huellas sin detenerse en la primera diferencia.
bool huellasIguales(String a, String b) {
  if (a.length != b.length) return false;
  var diferencia = 0;
  for (var i = 0; i < a.length; i++) {
    diferencia |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
  }
  return diferencia == 0;
}

/// Datos para comprobar un PIN en segundo plano (ver [comprobarPin]).
/// [vueltas] es con cuántas vueltas se guardó ese PIN (null = las de antes).
typedef DatosPin = ({String pin, String sal, String huella, int? vueltas});

/// Devuelve true si el PIN escrito corresponde a la huella guardada.
bool comprobarPin(DatosPin d) =>
    huellasIguales(calcularHuellaPin(d.pin, d.sal, vueltas: d.vueltas ?? vueltasDeAntes), d.huella);

/// Calcula una huella nueva para un PIN (función de un solo argumento para `compute`).
String huellaParaCompute(({String pin, String sal}) d) => calcularHuellaPin(d.pin, d.sal);

/// Mensaje si el PIN no es válido, o null si está bien.
String? validarPinNuevo(String pin, String repetido) {
  if (!RegExp(r'^\d*$').hasMatch(pin)) return 'El PIN solo puede tener números.';
  if (pin.length != pinLargo) return 'Tu PIN debe tener exactamente $pinLargo números.';
  if (pin != repetido) return 'Los dos PIN no son iguales. Escríbelos otra vez con calma.';
  return null;
}
