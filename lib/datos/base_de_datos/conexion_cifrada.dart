// Qué hace: ABRE la base de datos CIFRADA. Crea (la primera vez) una clave secreta al
//           azar, la guarda en el almacén seguro de Android (Keystore) y la usa para
//           cifrar el archivo donde viven tus datos. Sin esa clave, el archivo es ilegible:
//           por eso nunca se cambia por otra (las reglas están en clave_de_la_base.dart).
// Lenguaje: Dart (Drift + SQLite3MultipleCiphers + flutter_secure_storage).
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../almacen_seguro.dart';
import 'clave_de_la_base.dart';

const _nombreArchivo = 'yupanapay.db';
const _claveEnAlmacen = 'clave_base_de_datos_v1';

/// La clave guardada en el almacén seguro de Android.
class _ClaveEnAlmacenSeguro implements AlmacenDeClave {
  const _ClaveEnAlmacenSeguro();

  @override
  Future<String?> leer() => almacenSeguro.read(key: _claveEnAlmacen);

  @override
  Future<void> guardar(String clave) => almacenSeguro.write(key: _claveEnAlmacen, value: clave);
}

/// Conexión "perezosa": el archivo recién se abre cuando la app pide datos por primera vez.
/// Con [soloSiExiste] (la app trabajando sin pantalla) nunca crea la clave: si falta, falla.
QueryExecutor abrirConexionCifrada({bool soloSiExiste = false}) {
  return LazyDatabase(() async {
    final carpeta = await getApplicationSupportDirectory();
    final archivo = File(p.join(carpeta.path, _nombreArchivo));
    final clave = await obtenerClaveDeLaBase(
      almacen: const _ClaveEnAlmacenSeguro(),
      // Un archivo vacío no tiene nada que perder: cuenta como recién instalada.
      hayDatosGuardados: soloSiExiste || archivo.existsSync() && archivo.lengthSync() > 0,
    );

    return NativeDatabase.createInBackground(
      archivo,
      setup: (baseCruda) {
        // Comprueba que la app trae el motor con cifrado. Si no, se detiene en vez de
        // guardar tus datos sin cifrar.
        final tieneCifrado = baseCruda.select('PRAGMA cipher;').isNotEmpty;
        if (!tieneCifrado) {
          throw StateError('Esta versión de la app no incluye el cifrado de la base de datos.');
        }
        // La clave va en formato hexadecimal "crudo": se usa tal cual, sin transformarla.
        baseCruda.execute('PRAGMA key = "x\'$clave\'";');
        // Si la clave fuera incorrecta, esta consulta falla aquí mismo.
        baseCruda.select('SELECT count(*) FROM sqlite_master;');
      },
    );
  });
}
