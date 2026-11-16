// Qué hace: habla con el LECTOR DE HUELLA y con el bloqueo del propio celular (patrón,
//           PIN o contraseña del teléfono). La app nunca ve tu huella: solo le pregunta a
//           Android "¿es el dueño?" y recibe un sí o un no.
// Lenguaje: Dart (paquete local_auth).
import 'package:local_auth/local_auth.dart';
import '../core/utilidades/registro.dart';

/// Lo que la app necesita saber del celular. Las pruebas usan una versión de mentira.
abstract class ServicioBiometria {
  /// True si el celular tiene lector y al menos una huella (o rostro) registrada.
  Future<bool> hayHuellaRegistrada();

  /// True si el celular tiene algún bloqueo de pantalla (huella, patrón, PIN o contraseña).
  Future<bool> hayBloqueoDelCelular();

  /// Pide la huella (o el rostro). Devuelve true solo si Android confirma a la persona.
  Future<bool> pedirHuella(String motivo);

  /// Pide el bloqueo del celular: huella o, si no, su patrón/PIN/contraseña del teléfono.
  Future<bool> pedirBloqueoDelCelular(String motivo);
}

/// Versión real, para el celular.
class ServicioBiometriaReal implements ServicioBiometria {
  final LocalAuthentication _auth = LocalAuthentication();

  @override
  Future<bool> hayHuellaRegistrada() async {
    try {
      if (!await _auth.canCheckBiometrics) return false;
      return (await _auth.getAvailableBiometrics()).isNotEmpty;
    } catch (error) {
      registrarFalla('No se pudo consultar el lector de huella', error);
      return false;
    }
  }

  @override
  Future<bool> hayBloqueoDelCelular() async {
    try {
      return await _auth.isDeviceSupported();
    } catch (error) {
      registrarFalla('No se pudo consultar el bloqueo del celular', error);
      return false;
    }
  }

  Future<bool> _pedir(String motivo, {required bool soloHuella}) async {
    try {
      return await _auth.authenticate(
        localizedReason: motivo,
        biometricOnly: soloHuella,
        persistAcrossBackgrounding: true,
      );
    } catch (error) {
      // Cancelar, no tener huella registrada o demasiados intentos cuentan como "no".
      registrarFalla('La comprobación con el celular no se completó', error);
      return false;
    }
  }

  @override
  Future<bool> pedirHuella(String motivo) => _pedir(motivo, soloHuella: true);

  @override
  Future<bool> pedirBloqueoDelCelular(String motivo) => _pedir(motivo, soloHuella: false);
}
