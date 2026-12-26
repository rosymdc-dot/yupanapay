// Qué hace: comprueba que quien ya usa la app no pierde NADA al pasar a la versión 6 de la
//           base de datos, venga de la versión que venga, y que una instalación nueva queda
//           con las mismas tablas que una actualizada.
// Lenguaje: Dart (pruebas).
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yupanapay/datos/base_de_datos/base_de_datos.dart';
import 'package:yupanapay/dominio/lectores_mensajes.dart';
import 'package:yupanapay/dominio/modelos.dart';

// Las tablas tal como las crea la versión 5 de la app (copiadas de una base recién hecha con
// ese código, no escritas de memoria).
const _movimientosV1 = 'CREATE TABLE "movimientos" ("id" TEXT NOT NULL, "tipo" TEXT NOT NULL, '
    '"monto_centimos" INTEGER NOT NULL, "moneda" TEXT NOT NULL, "categoria_id" TEXT NOT NULL, '
    '"fecha" INTEGER NOT NULL, "metodo" TEXT NOT NULL, "nota" TEXT NOT NULL DEFAULT \'\', '
    '"comercio" TEXT NOT NULL DEFAULT \'\', "banco" TEXT NULL, "origen" TEXT NOT NULL, '
    '"es_gasto_fijo" INTEGER NOT NULL DEFAULT 0 CHECK ("es_gasto_fijo" IN (0, 1)), PRIMARY KEY ("id"));';
const _marcasV2 = [
  'ALTER TABLE "movimientos" ADD COLUMN "por_revisar" INTEGER NOT NULL DEFAULT 0 CHECK ("por_revisar" IN (0, 1));',
  'ALTER TABLE "movimientos" ADD COLUMN "entre_mis_cuentas" INTEGER NOT NULL DEFAULT 0 '
      'CHECK ("entre_mis_cuentas" IN (0, 1));',
];
const _basicasV1 = [
  'CREATE TABLE "categorias" ("id" TEXT NOT NULL, "nombre" TEXT NOT NULL, "icono_clave" TEXT NOT NULL, '
      '"color" INTEGER NOT NULL, "tipo" TEXT NOT NULL, "orden" INTEGER NOT NULL DEFAULT 0, PRIMARY KEY ("id"));',
  'CREATE TABLE "preferencias" ("clave" TEXT NOT NULL, "valor" TEXT NOT NULL, PRIMARY KEY ("clave"));',
];
const _avisosV3 = 'CREATE TABLE "avisos" ("id" TEXT NOT NULL, "id_android" TEXT NULL, "fuente" TEXT NULL, '
    '"sena" TEXT NOT NULL DEFAULT \'\', "texto_original" TEXT NOT NULL DEFAULT \'\', '
    '"recibido_en" INTEGER NOT NULL, "reconocido" INTEGER NOT NULL CHECK ("reconocido" IN (0, 1)), '
    '"movimiento_id" TEXT NULL, PRIMARY KEY ("id"));';
const _formatoV4 = 'ALTER TABLE "avisos" ADD COLUMN "formato" TEXT NULL;';
const _planesV5 = [
  'CREATE TABLE "gastos_fijos" ("id" TEXT NOT NULL, "nombre" TEXT NOT NULL, "monto_centimos" INTEGER NOT NULL, '
      '"categoria_id" TEXT NOT NULL, "dia_del_mes" INTEGER NOT NULL, "metodo" TEXT NOT NULL, PRIMARY KEY ("id"));',
  'CREATE TABLE "presupuestos" ("categoria_id" TEXT NOT NULL, "limite_centimos" INTEGER NOT NULL, '
      'PRIMARY KEY ("categoria_id"));',
  'CREATE TABLE "metas" ("id" TEXT NOT NULL, "nombre" TEXT NOT NULL, "objetivo_centimos" INTEGER NOT NULL, '
      '"ahorrado_centimos" INTEGER NOT NULL DEFAULT 0, "fecha_limite" INTEGER NULL, "creada_en" INTEGER NOT NULL, '
      'PRIMARY KEY ("id"));',
];

/// Arma una base como la de un celular con la [version] indicada, con datos adentro.
void _armarBaseVieja(void Function(String sql) ejecutar, int version) {
  ejecutar(_movimientosV1);
  _basicasV1.forEach(ejecutar);
  if (version >= 2) _marcasV2.forEach(ejecutar);
  if (version >= 3) ejecutar(_avisosV3);
  if (version >= 4) ejecutar(_formatoV4);
  if (version >= 5) _planesV5.forEach(ejecutar);

  ejecutar("INSERT INTO movimientos (id, tipo, monto_centimos, moneda, categoria_id, fecha, metodo, nota, origen) "
      "VALUES ('menu', 'gasto', 1250, 'soles', 'comida', 1794000000, 'efectivo', 'Menú', 'manual'), "
      "('pago', 'ingreso', 34980, 'soles', 'sueldo', 1793000000, 'bancoNacion', '', 'sms');");
  ejecutar("INSERT INTO categorias (id, nombre, icono_clave, color, tipo) "
      "VALUES ('comida', 'Comidita', 'comida', 1, 'gasto');");
  ejecutar("INSERT INTO preferencias (clave, valor) VALUES ('nombre', 'Ana');");
  if (version >= 2) ejecutar("UPDATE movimientos SET por_revisar = 1 WHERE id = 'pago';");
  if (version >= 3) {
    ejecutar("INSERT INTO avisos (id, id_android, fuente, sena, recibido_en, reconocido, movimiento_id) "
        "VALUES ('a1', 'n1', 'bancoNacion', 'bn|x', 1793000000, 1, 'pago');");
  }
  if (version >= 5) {
    ejecutar("INSERT INTO gastos_fijos VALUES ('g1', 'Cuarto', 20000, 'comida', 20, 'efectivo');");
    ejecutar("INSERT INTO presupuestos VALUES ('comida', 30000);");
    ejecutar("INSERT INTO metas VALUES ('m1', 'Laptop', 200000, 5000, NULL, 1793000000);");
  }
  ejecutar('PRAGMA user_version = $version;');
}

/// Las columnas de cada tabla, sin importar en qué orden estén.
Future<Map<String, Set<String>>> _columnas(BaseDeDatos bd) async {
  final tablas = await bd.customSelect("SELECT name FROM sqlite_master WHERE type = 'table'").get();
  return {
    for (final t in tablas.map((f) => f.read<String>('name')))
      t: {
        for (final c in await bd.customSelect('PRAGMA table_info("$t")').get())
          '${c.read<String>('name')} ${c.read<String>('type')} ${c.read<int>('notnull')} '
              '${c.readNullable<String>('dflt_value')} ${c.read<int>('pk')}',
      },
  };
}

void main() {
  for (var version = 1; version <= 5; version++) {
    test('de la versión $version a la 6 no se pierde nada', () async {
      final bd = BaseDeDatos(NativeDatabase.memory(setup: (cruda) => _armarBaseVieja(cruda.execute, version)));
      addTearDown(bd.close);

      final movimientos = {for (final m in await bd.select(bd.movimientos).get()) m.id: m};
      expect(movimientos.keys, unorderedEquals(['menu', 'pago']));
      expect(movimientos['menu']!.montoCentimos, 1250);
      expect(movimientos['menu']!.nota, 'Menú');
      expect(movimientos['pago']!.origen, OrigenDato.sms);
      expect(movimientos['pago']!.porRevisar, version >= 2);
      // Lo nuevo empieza vacío: no se inventa quién puso la categoría.
      expect(movimientos.values.map((m) => m.categoriaPor), everyElement(isNull));
      expect(movimientos.values.map((m) => m.posibleCopiaDe), everyElement(isNull));

      expect((await bd.select(bd.categorias).get()).single.nombre, 'Comidita');
      expect((await bd.select(bd.preferencias).get()).single.valor, 'Ana');
      final avisos = await bd.select(bd.avisos).get();
      expect(avisos, hasLength(version >= 3 ? 1 : 0));
      if (version >= 3) {
        expect(avisos.single.movimientoId, 'pago');
        expect(avisos.single.canal, isNull);
      }
      expect(await bd.select(bd.gastosFijos).get(), hasLength(version >= 5 ? 1 : 0));
      expect(await bd.select(bd.presupuestos).get(), hasLength(version >= 5 ? 1 : 0));
      expect(await bd.select(bd.metas).get(), hasLength(version >= 5 ? 1 : 0));
      expect(await bd.select(bd.ciclos).get(), isEmpty);
    });

    test('actualizada desde la $version queda con las mismas tablas que una nueva', () async {
      final actualizada = BaseDeDatos(NativeDatabase.memory(setup: (cruda) => _armarBaseVieja(cruda.execute, version)));
      final nueva = BaseDeDatos(NativeDatabase.memory());
      addTearDown(actualizada.close);
      addTearDown(nueva.close);
      expect(await _columnas(actualizada), await _columnas(nueva));
    });
  }

  test('instalar una versión vieja encima y volver a esta no deja la base sin abrir', () async {
    // La app vieja no quita las columnas nuevas, pero deja guardada su versión. Al volver a
    // actualizar, los pasos se repiten sobre una base que ya los tiene.
    final carpeta = Directory.systemTemp.createTempSync('yupana');
    addTearDown(() => carpeta.deleteSync(recursive: true));
    final archivo = File('${carpeta.path}/datos.sqlite');

    final nueva = BaseDeDatos(NativeDatabase(archivo));
    await nueva.into(nueva.preferencias).insert(PreferenciasCompanion.insert(clave: 'nombre', valor: 'Ana'));
    await nueva.close();

    for (var version = 1; version <= 5; version++) {
      final otraVez = BaseDeDatos(
        NativeDatabase(archivo, setup: (cruda) => cruda.execute('PRAGMA user_version = $version')),
      );
      expect((await otraVez.select(otraVez.preferencias).get()).single.valor, 'Ana', reason: 'desde la $version');
      await otraVez.close();
    }
  });

  test('los días del ciclo se guardan como día, sin que importe la zona del celular', () async {
    final bd = BaseDeDatos(NativeDatabase.memory());
    addTearDown(bd.close);
    await bd.into(bd.ciclos).insert(CiclosCompanion.insert(
          id: 'c1',
          inicio: DateTime.utc(2026, 10, 5),
          proximoDeposito: DateTime.utc(2026, 11, 5),
        ));
    final guardado = await bd.customSelect('SELECT inicio FROM ciclos').getSingle();
    expect(guardado.read<String>('inicio'), '2026-10-05');
    final leido = await bd.select(bd.ciclos).getSingle();
    expect(leido.inicio, DateTime.utc(2026, 10, 5));
    expect(leido.inicio.isUtc, isTrue);
  });

  test('se guarda el canal y el número de operación de un aviso', () async {
    final bd = BaseDeDatos(NativeDatabase.memory());
    addTearDown(bd.close);
    await bd.into(bd.avisos).insert(AvisosCompanion.insert(
          id: 'a1',
          recibidoEn: DateTime(2026, 11, 15),
          reconocido: true,
          canal: const Value(CanalAviso.sms),
          numeroOperacion: const Value('0123456'),
        ));
    final aviso = await bd.select(bd.avisos).getSingle();
    expect(aviso.canal, CanalAviso.sms);
    expect(aviso.numeroOperacion, '0123456');
  });
}
