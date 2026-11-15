// Qué hace: PRUEBAS de la base de datos. Comprueban que guardar, editar, borrar y leer
//           funcionan, que los datos siguen ahí al cerrar y volver a abrir, y que el
//           archivo queda cifrado (ilegible sin la clave).
// Lenguaje: Dart (flutter_test + Drift).
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yupanapay/datos/base_de_datos/base_de_datos.dart';
import 'package:yupanapay/datos/categorias_iniciales.dart';
import 'package:yupanapay/datos/datos_ejemplo.dart';
import 'package:yupanapay/datos/repositorio_drift.dart';
import 'package:yupanapay/dominio/modelos.dart';

const _clave = '00112233445566778899aabbccddeeff00112233445566778899aabbccddeeff';

NativeDatabase _abrirCifrada(File archivo, String clave) => NativeDatabase(
      archivo,
      setup: (bd) {
        expect(bd.select('PRAGMA cipher;'), isNotEmpty, reason: 'falta el motor con cifrado');
        bd.execute('PRAGMA key = "x\'$clave\'";');
        bd.select('SELECT count(*) FROM sqlite_master;');
      },
    );

Movimiento _gasto(String id, int centimos, DateTime fecha) => Movimiento(
      id: id,
      tipo: TipoMovimiento.gasto,
      montoCentimos: centimos,
      categoriaId: 'comida',
      fecha: fecha,
      metodo: MetodoPago.yapePlin,
      nota: 'Menú',
      banco: 'Yape/Plin',
    );

void main() {
  group('RepositorioDrift en memoria', () {
    late BaseDeDatos bd;
    late RepositorioDrift repo;

    setUp(() {
      bd = BaseDeDatos(NativeDatabase.memory());
      repo = RepositorioDrift(bd);
    });
    tearDown(() => bd.close());

    test('empieza sin movimientos y con las categorías iniciales en orden', () async {
      expect(await repo.obtenerMovimientos(), isEmpty);
      final categorias = await repo.obtenerCategorias();
      expect(categorias.map((c) => c.id), categoriasIniciales.map((c) => c.id));
      // Mismos íconos y colores que tenía la app en la Fase 0.
      for (final original in categoriasEjemplo) {
        final guardada = categorias.firstWhere((c) => c.id == original.id);
        expect(guardada.nombre, original.nombre);
        expect(guardada.icono, original.icono);
        expect(guardada.color.toARGB32(), original.color.toARGB32());
        expect(guardada.tipo, original.tipo);
      }
    });

    test('guarda y devuelve del más reciente al más antiguo, con todos sus datos', () async {
      await repo.guardarMovimiento(_gasto('a', 1250, DateTime(2026, 11, 1, 13, 30)));
      await repo.guardarMovimiento(_gasto('b', 990, DateTime(2026, 11, 3, 8, 0)));
      final lista = await repo.obtenerMovimientos();
      expect(lista.map((m) => m.id), ['b', 'a']);
      final a = lista.last;
      expect(a.montoCentimos, 1250);
      expect(a.fecha, DateTime(2026, 11, 1, 13, 30));
      expect(a.metodo, MetodoPago.yapePlin);
      expect(a.moneda, Moneda.soles);
      expect(a.nota, 'Menú');
      expect(a.banco, 'Yape/Plin');
      expect(a.origen, OrigenDato.manual);
      expect(a.esGastoFijo, isFalse);
    });

    test('edita y elimina', () async {
      final original = _gasto('a', 1250, DateTime(2026, 11, 1));
      await repo.guardarMovimiento(original);
      await repo.editarMovimiento(original.copyWith(montoCentimos: 2000, metodo: MetodoPago.efectivo));
      var lista = await repo.obtenerMovimientos();
      expect(lista.single.montoCentimos, 2000);
      expect(lista.single.metodo, MetodoPago.efectivo);
      expect(lista.single.banco, isNull);

      await repo.eliminarMovimiento('a');
      lista = await repo.obtenerMovimientos();
      expect(lista, isEmpty);
    });

    test('guarda los 34 movimientos de ejemplo sin perder ninguno', () async {
      final ejemplos = crearMovimientosEjemplo(DateTime(2026, 11, 14));
      for (final m in ejemplos) {
        await repo.guardarMovimiento(m);
      }
      final lista = await repo.obtenerMovimientos();
      expect(lista.length, ejemplos.length);
      final suma = lista.fold<int>(0, (s, m) => s + m.montoCentimos);
      expect(suma, ejemplos.fold<int>(0, (s, m) => s + m.montoCentimos));
    });
  });

  group('Archivo cifrado', () {
    late Directory carpeta;
    late File archivo;

    setUp(() {
      carpeta = Directory.systemTemp.createTempSync('yupanapay_prueba');
      archivo = File('${carpeta.path}/prueba.db');
    });
    tearDown(() => carpeta.deleteSync(recursive: true));

    test('los datos siguen ahí al cerrar y volver a abrir con la misma clave', () async {
      var bd = BaseDeDatos(_abrirCifrada(archivo, _clave));
      await RepositorioDrift(bd).guardarMovimiento(_gasto('a', 1250, DateTime(2026, 11, 1)));
      await bd.close();

      bd = BaseDeDatos(_abrirCifrada(archivo, _clave));
      final lista = await RepositorioDrift(bd).obtenerMovimientos();
      expect(lista.single.id, 'a');
      expect((await RepositorioDrift(bd).obtenerCategorias()).length, categoriasIniciales.length);
      await bd.close();
    });

    test('el archivo no se puede leer sin la clave ni con otra clave', () async {
      final bd = BaseDeDatos(_abrirCifrada(archivo, _clave));
      await RepositorioDrift(bd).guardarMovimiento(_gasto('a', 1250, DateTime(2026, 11, 1)));
      await bd.close();

      // Un archivo SQLite sin cifrar empieza con el texto "SQLite format 3".
      final inicio = String.fromCharCodes(archivo.readAsBytesSync().take(15));
      expect(inicio, isNot('SQLite format 3'));
      // El texto de la nota no aparece en claro dentro del archivo.
      expect(String.fromCharCodes(archivo.readAsBytesSync()).contains('Men'), isFalse);

      final otraClave = _clave.replaceFirst('00', 'ff');
      final bdMala = BaseDeDatos(_abrirCifrada(archivo, otraClave));
      await expectLater(RepositorioDrift(bdMala).obtenerMovimientos(), throwsA(anything));
      await bdMala.close();
    });
  });
}
