// Qué hace: protege el PIN. El PIN nunca se guarda tal cual: se guarda una "huella
//           matemática" (hash) que no se puede revertir. Para comprobar un PIN se calcula
//           su huella y se compara con la guardada.
// Lenguaje: Dart.
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Vueltas del cálculo. Más vueltas = más lento de adivinar por fuerza bruta.
const _vueltas = 30000;

/// Longitud mínima y máxima del PIN.
const pinMinimo = 4;
const pinMaximo = 6;

/// Crea una "sal": texto al azar que se mezcla con el PIN para que dos personas con el
/// mismo PIN no tengan la misma huella.
String crearSal() {
  final azar = Random.secure();
  final bytes = List<int>.generate(16, (_) => azar.nextInt(256));
  return base64Encode(bytes);
}

/// Calcula la huella del PIN (PBKDF2 con HMAC-SHA256, 32 bytes). Tarda una fracción de
/// segundo a propósito; conviene llamarla fuera de la pantalla (con `compute`).
String calcularHuellaPin(String pin, String sal) {
  final hmac = Hmac(sha256, utf8.encode(pin));
  final salBytes = base64Decode(sal);
  // PBKDF2, un solo bloque (32 bytes): U1 = HMAC(sal + 0x00000001), Un = HMAC(Un-1).
  var u = Uint8List.fromList(hmac.convert([...salBytes, 0, 0, 0, 1]).bytes);
  final resultado = Uint8List.fromList(u);
  for (var i = 1; i < _vueltas; i++) {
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
typedef DatosPin = ({String pin, String sal, String huella});

/// Devuelve true si el PIN escrito corresponde a la huella guardada.
bool comprobarPin(DatosPin d) => huellasIguales(calcularHuellaPin(d.pin, d.sal), d.huella);

/// Calcula una huella nueva para un PIN (función de un solo argumento para `compute`).
String huellaParaCompute(({String pin, String sal}) d) => calcularHuellaPin(d.pin, d.sal);

/// Mensaje si el PIN no es válido, o null si está bien.
String? validarPinNuevo(String pin, String repetido) {
  if (pin.length < pinMinimo) return 'Tu PIN debe tener al menos $pinMinimo números.';
  if (pin.length > pinMaximo) return 'Tu PIN puede tener como máximo $pinMaximo números.';
  if (!RegExp(r'^\d+$').hasMatch(pin)) return 'El PIN solo puede tener números.';
  if (pin != repetido) return 'Los dos PIN no son iguales. Escríbelos otra vez con calma.';
  return null;
}
