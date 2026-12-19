// Qué hace: define UNA sola forma de abrir el almacén seguro de Android (Keystore), donde
//           viven la clave de la base de datos y la contraseña del correo.
// Lenguaje: Dart (flutter_secure_storage).
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// El almacén seguro de la app. Todo el que guarde o lea algo secreto usa ESTE, nunca crea
/// el suyo.
///
/// `resetOnError: false` es lo importante. De fábrica el paquete trae `true`: si Android
/// falla al leer un dato, lo BORRA y responde "no hay nada guardado". Con la clave de la
/// base de datos eso significaría perder todos los movimientos por una falla pasajera.
///
/// Tiene que ser el mismo para todos porque el paquete se queda con la configuración del
/// primero que lo usa: un segundo almacén con otra configuración no serviría de nada.
const almacenSeguro = FlutterSecureStorage(aOptions: AndroidOptions(resetOnError: false));
