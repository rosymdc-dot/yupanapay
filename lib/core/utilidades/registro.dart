// Qué hace: escribe una línea en el REGISTRO TÉCNICO del celular cuando algo falla, para poder
//           investigar. Por privacidad anota solo QUÉ falló y la clase de error, nunca el
//           mensaje del error: ese mensaje podría arrastrar parte de un aviso, un correo, un
//           monto o un nombre.
// Lenguaje: Dart.
import 'package:flutter/foundation.dart';

/// Anota que [queFallo] (una frase fija, sin datos de la persona) falló con un [error].
void registrarFalla(String queFallo, Object error) {
  debugPrint('$queFallo (${error.runtimeType})');
}
