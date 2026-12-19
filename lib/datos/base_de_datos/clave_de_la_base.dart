// Qué hace: decide qué clave abre la base de datos cifrada. Crea una nueva SOLO en la
//           primera instalación; si ya hay datos guardados y la clave no aparece, se
//           detiene sin escribir nada, porque una clave nueva los dejaría ilegibles.
// Lenguaje: Dart.
import 'dart:math';

/// Dónde se guarda la clave. Las pruebas usan una versión de mentira.
abstract class AlmacenDeClave {
  Future<String?> leer();
  Future<void> guardar(String clave);
}

/// Hay datos guardados, pero el celular no entregó la clave que los abre.
class ClaveNoDisponible implements Exception {
  const ClaveNoDisponible(this.motivo);
  final String motivo;

  @override
  String toString() => motivo;
}

final _formaDeClave = RegExp(r'^[0-9a-f]{64}$');

/// Devuelve la clave de cifrado (64 letras y números).
///
/// [hayDatosGuardados] indica si el archivo de la base ya existe y tiene contenido. Es lo
/// que separa "recién instalada" (se crea la clave) de "algo falló" (hay que detenerse).
Future<String> obtenerClaveDeLaBase({
  required AlmacenDeClave almacen,
  required bool hayDatosGuardados,
  Random? azar,
}) async {
  final guardada = await almacen.leer();
  if (guardada != null && _formaDeClave.hasMatch(guardada)) return guardada;

  if (hayDatosGuardados) {
    throw ClaveNoDisponible(
      guardada == null
          ? 'El celular no entregó la clave que abre tus datos. Suele ser una falla pasajera.'
          : 'La clave que abre tus datos llegó incompleta.',
    );
  }

  final fuente = azar ?? Random.secure();
  final nueva = List.generate(32, (_) => fuente.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
  await almacen.guardar(nueva);
  // Se vuelve a leer antes de crear la base: si el almacén no la guardó de verdad, es mejor
  // saberlo ahora, sin datos, que mañana con un mes de gastos adentro.
  if (await almacen.leer() != nueva) {
    throw const ClaveNoDisponible('El celular no pudo guardar la clave que protege tus datos.');
  }
  return nueva;
}
