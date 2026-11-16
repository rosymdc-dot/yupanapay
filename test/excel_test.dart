// Qué hace: PRUEBAS de la exportación a Excel. Comprueban que el archivo se crea, que trae
//           las hojas pedidas con los montos correctos, que los textos raros (&, <, emojis)
//           no lo rompen, y que solo entran los movimientos de las fechas elegidas.
// Lenguaje: Dart (flutter_test).
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yupanapay/datos/base_de_datos/base_de_datos.dart';
import 'package:yupanapay/datos/categorias_iniciales.dart';
import 'package:yupanapay/datos/datos_ejemplo.dart';
import 'package:yupanapay/datos/exportador_excel.dart';
import 'package:yupanapay/datos/repositorio_drift.dart';
import 'package:yupanapay/dominio/modelos.dart';

Movimiento _mov(String id, TipoMovimiento tipo, int centimos, DateTime fecha, String categoria, {String nota = ''}) =>
    Movimiento(
      id: id,
      tipo: tipo,
      montoCentimos: centimos,
      categoriaId: categoria,
      fecha: fecha,
      metodo: MetodoPago.yapePlin,
      nota: nota,
      banco: 'Yape/Plin',
    );

/// Abre el .xlsx (que es un .zip) y devuelve el texto de cada archivo interno.
Map<String, String> _abrir(List<int> bytes) {
  final zip = ZipDecoder().decodeBytes(bytes);
  return {for (final f in zip.files) f.name: utf8.decode(f.content as List<int>)};
}

void main() {
  final categorias = [for (final c in categoriasIniciales) c.aCategoria()];
  final movimientos = [
    _mov('a', TipoMovimiento.gasto, 1250, DateTime(2026, 11, 3, 13, 5), 'comida', nota: 'Menú & gaseosa <2x1> "promo" 🍗'),
    _mov('b', TipoMovimiento.gasto, 350, DateTime(2026, 11, 4, 8, 0), 'transporte'),
    _mov('c', TipoMovimiento.ingreso, 150000, DateTime(2026, 11, 1, 9, 0), 'sueldo'),
    _mov('d', TipoMovimiento.gasto, 2000, DateTime(2026, 10, 20, 20, 30), 'comida'),
    _mov('e', TipoMovimiento.gasto, 999, DateTime(2026, 10, 21, 10, 0), 'categoria_borrada'),
  ];

  group('Archivo de Excel', () {
    test('un texto que empieza con = + - o @ queda como texto, nunca como fórmula', () {
      // El nombre de una persona llega desde un aviso: no lo escribe quien usa la app.
      const peligrosos = ['=1+1', '+51 999', '-2+3', '@SUM(A1:A9)', '=HYPERLINK("http://x","clic")'];
      final partes = _abrir(crearExcel(
        movimientos: [
          for (var i = 0; i < peligrosos.length; i++)
            Movimiento(
              id: 'p$i',
              tipo: TipoMovimiento.gasto,
              montoCentimos: 100,
              categoriaId: 'comida',
              fecha: DateTime(2026, 11, 5),
              metodo: MetodoPago.yapePlin,
              nota: peligrosos[i],
              comercio: peligrosos[i],
            ),
        ],
        categorias: categorias,
        hasta: DateTime(2026, 11, 15),
        hojas: {...hojasExcel},
      ));
      final hojas = partes.entries.where((e) => e.key.startsWith('xl/worksheets/')).toList();
      expect(hojas, isNotEmpty);
      final todo = hojas.map((e) => e.value).join();
      // Ninguna hoja tiene una sola fórmula (en un Excel van dentro de <f>).
      expect(todo.contains('<f>') || todo.contains('<f '), isFalse);
      // Cada texto peligroso aparece, y siempre dentro de una celda de texto (inlineStr).
      for (final texto in peligrosos) {
        final escapado = texto.replaceAll('"', '&quot;');
        expect(todo.contains('>$escapado</t>'), isTrue, reason: texto);
        final celdas = RegExp('<c [^>]*>(?:(?!</c>).)*>${RegExp.escape(escapado)}</t>').allMatches(todo);
        expect(celdas, isNotEmpty, reason: texto);
        for (final celda in celdas) {
          expect(celda.group(0)!.startsWith(RegExp(r'<c [^>]*t="inlineStr"')), isTrue, reason: texto);
        }
      }
    });

    test('trae las cuatro hojas, en orden, con sus títulos', () {
      final partes = _abrir(crearExcel(
        movimientos: movimientos,
        categorias: categorias,
        hasta: DateTime(2026, 11, 15),
        hojas: {...hojasExcel},
      ));
      for (final ruta in [
        '[Content_Types].xml',
        '_rels/.rels',
        'xl/workbook.xml',
        'xl/_rels/workbook.xml.rels',
        'xl/styles.xml',
        'xl/worksheets/sheet1.xml',
        'xl/worksheets/sheet4.xml',
      ]) {
        expect(partes.containsKey(ruta), isTrue, reason: 'falta $ruta');
      }
      final libro = partes['xl/workbook.xml']!;
      final posiciones = [for (final h in hojasExcel) libro.indexOf('name="$h"')];
      expect(posiciones.every((p) => p >= 0), isTrue);
      expect([...posiciones]..sort(), posiciones);
    });

    test('la hoja Movimientos trae cada movimiento con su monto exacto, del más reciente al más antiguo', () {
      final hoja = _abrir(crearExcel(
        movimientos: movimientos,
        categorias: categorias,
        hasta: DateTime(2026, 11, 15),
        hojas: {hojaMovimientos},
      ))['xl/worksheets/sheet1.xml']!;
      // 1 fila de títulos + 5 movimientos.
      expect('<row '.allMatches(hoja).length, 6);
      expect(hoja.contains('<v>12.50</v>'), isTrue);
      expect(hoja.contains('<v>1500.00</v>'), isTrue);
      expect(hoja.indexOf('<v>3.50</v>') < hoja.indexOf('<v>12.50</v>'), isTrue); // 4 nov antes que 3 nov
      expect(hoja.contains('Sin categoría'), isTrue); // la categoría que ya no existe
      // 3 de noviembre de 2026 como número de fecha de Excel.
      expect(hoja.contains('<v>46329</v>'), isTrue);
    });

    test('los textos con &, <, comillas y emojis se guardan sin romper el archivo', () {
      final hoja = _abrir(crearExcel(
        movimientos: movimientos,
        categorias: categorias,
        hasta: DateTime(2026, 11, 15),
        hojas: {hojaMovimientos},
      ))['xl/worksheets/sheet1.xml']!;
      expect(hoja.contains('Menú &amp; gaseosa &lt;2x1&gt; &quot;promo&quot; 🍗'), isTrue);
      expect(hoja.contains('<2x1>'), isFalse);
    });

    test('Resumen mensual y Por categoría suman bien', () {
      final partes = _abrir(crearExcel(
        movimientos: movimientos,
        categorias: categorias,
        hasta: DateTime(2026, 11, 15),
        hojas: {hojaResumenMensual, hojaPorCategoria},
      ));
      final resumen = partes['xl/worksheets/sheet1.xml']!;
      expect(resumen.contains('Noviembre 2026'), isTrue);
      expect(resumen.contains('Octubre 2026'), isTrue);
      expect(resumen.contains('<v>16.00</v>'), isTrue); // gastos de noviembre: 12.50 + 3.50
      expect(resumen.contains('<v>1484.00</v>'), isTrue); // 1500 - 16
      expect(resumen.contains('<v>-29.99</v>'), isTrue); // octubre: sin ingresos, 20 + 9.99 de gasto

      final porCategoria = partes['xl/worksheets/sheet2.xml']!;
      expect(porCategoria.contains('<v>32.50</v>'), isTrue); // comida: 12.50 + 20
      // comida es 32.50 de 45.99 en gastos = 70.67%
      expect(porCategoria.contains('<v>0.7067</v>'), isTrue);
    });

    test('Comparación mensual compara el mes de la fecha final con el anterior', () {
      final hoja = _abrir(crearExcel(
        movimientos: movimientos,
        categorias: categorias,
        hasta: DateTime(2026, 11, 15),
        hojas: {hojaComparacion},
      ))['xl/worksheets/sheet1.xml']!;
      expect(hoja.contains('Octubre 2026'), isTrue);
      expect(hoja.contains('Noviembre 2026'), isTrue);
      expect(hoja.contains('<v>29.99</v>'), isTrue); // total de octubre
      expect(hoja.contains('<v>-13.99</v>'), isTrue); // 16.00 - 29.99
    });
  });

  group('Exportar desde la base de datos', () {
    late BaseDeDatos bd;
    late Directory carpeta;
    late RepositorioDrift repo;

    setUp(() async {
      bd = BaseDeDatos(NativeDatabase.memory());
      carpeta = Directory.systemTemp.createTempSync('yupanapay_excel');
      repo = RepositorioDrift(bd, carpetaParaExportar: () async => carpeta);
      for (final m in movimientos) {
        await repo.guardarMovimiento(m);
      }
    });
    tearDown(() async {
      await bd.close();
      carpeta.deleteSync(recursive: true);
    });

    test('guarda un archivo .xlsx solo con los movimientos de las fechas elegidas', () async {
      final ruta = await repo.exportarExcel(
        desde: DateTime(2026, 11, 1),
        hasta: DateTime(2026, 11, 30),
        hojas: {hojaMovimientos},
      );
      expect(ruta, isNotNull);
      expect(ruta!.endsWith('.xlsx'), isTrue);
      final hoja = _abrir(File(ruta).readAsBytesSync())['xl/worksheets/sheet1.xml']!;
      expect('<row '.allMatches(hoja).length, 4); // títulos + 3 movimientos de noviembre
      expect(hoja.contains('<v>20.00</v>'), isFalse); // el de octubre no entra
    });

    test('si no hay movimientos en esas fechas, no crea nada y avisa con null', () async {
      final ruta = await repo.exportarExcel(
        desde: DateTime(2020, 1, 1),
        hasta: DateTime(2020, 12, 31),
        hojas: {...hojasExcel},
      );
      expect(ruta, isNull);
      expect(carpeta.listSync(), isEmpty);
    });

    test('deja un archivo de muestra para revisarlo con otros programas', () async {
      for (final m in crearMovimientosEjemplo(DateTime(2026, 11, 15))) {
        await repo.guardarMovimiento(m);
      }
      final ruta = await repo.exportarExcel(desde: DateTime(2000), hasta: DateTime(2026, 11, 15), hojas: {...hojasExcel});
      final destino = Platform.environment['YUPANAPAY_EXCEL_DE_MUESTRA'];
      if (destino != null) File(ruta!).copySync(destino);
      expect(File(ruta!).lengthSync(), greaterThan(1000));
    });
  });
}
