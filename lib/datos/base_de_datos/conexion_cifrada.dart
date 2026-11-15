// Qué hace: ABRE la base de datos CIFRADA. Crea (la primera vez) una clave secreta al
//           azar, la guarda en el almacén seguro de Android (Keystore) y la usa para
//           cifrar el archivo donde viven tus datos. Sin esa clave, el archivo es ilegible.
// Lenguaje: Dart (Drift + SQLite3MultipleCiphers + flutter_secure_storage).
import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

const _nombreArchivo = 'yupanapay.db';
const _claveEnAlmacen = 'clave_base_de_datos_v1';

/// Devuelve la clave de cifrado (64 letras/números). Si no existe, la crea.
Future<String> _obtenerOCrearClave() async {
  const almacen = FlutterSecureStorage();
  final guardada = await almacen.read(key: _claveEnAlmacen);
  if (guardada != null && guardada.length == 64) return guardada;

  final azar = Random.secure();
  final bytes = List<int>.generate(32, (_) => azar.nextInt(256));
  final nueva = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  await almacen.write(key: _claveEnAlmacen, value: nueva);
  return nueva;
}

/// Conexión "perezosa": el archivo recién se abre cuando la app pide datos por primera vez.
QueryExecutor abrirConexionCifrada() {
  return LazyDatabase(() async {
    final carpeta = await getApplicationSupportDirectory();
    final archivo = File(p.join(carpeta.path, _nombreArchivo));
    final clave = await _obtenerOCrearClave();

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
