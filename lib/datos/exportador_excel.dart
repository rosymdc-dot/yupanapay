// Qué hace: arma el archivo de EXCEL (.xlsx) con tus movimientos. Recibe los movimientos
//           y las categorías y devuelve el archivo listo, con una hoja por cada tema:
//           Movimientos, Resumen mensual, Comparación mensual y Por categoría.
//           No dibuja nada ni toca la base de datos.
// Lenguaje: Dart (paquete archive: un .xlsx es un .zip con archivos de texto adentro).
import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import '../core/utilidades/formato.dart';
import '../dominio/calculos.dart';
import '../dominio/modelos.dart';

/// Nombres de las hojas que se pueden pedir.
const hojaMovimientos = 'Movimientos';
const hojaResumenMensual = 'Resumen mensual';
const hojaComparacion = 'Comparación mensual';
const hojaPorCategoria = 'Por categoría';

/// Hojas disponibles, en el orden en que aparecen en el archivo.
const hojasExcel = <String>[hojaMovimientos, hojaResumenMensual, hojaComparacion, hojaPorCategoria];

// ── Tipos de celda ──

/// Una celda: texto, número (dinero o entero), porcentaje o fecha.
sealed class _Celda {
  const _Celda();
}

class _Texto extends _Celda {
  const _Texto(this.valor, {this.negrita = false});
  final String valor;
  final bool negrita;
}

class _Dinero extends _Celda {
  const _Dinero(this.centimos);
  final int centimos;
}

class _Entero extends _Celda {
  const _Entero(this.valor);
  final int valor;
}

class _Porcentaje extends _Celda {
  const _Porcentaje(this.fraccion);
  final double fraccion; // 0.25 = 25%
}

class _Fecha extends _Celda {
  const _Fecha(this.fecha);
  final DateTime fecha;
}

class _Hoja {
  _Hoja(this.nombre, this.anchos);
  final String nombre;
  final List<double> anchos; // ancho de cada columna
  final List<List<_Celda>> filas = [];

  void titulos(List<String> textos) => filas.add([for (final t in textos) _Texto(t, negrita: true)]);
}

// ── Contenido de cada hoja ──

String _nombreCategoria(Map<String, Categoria> categorias, String id) =>
    categorias[id]?.nombre ?? 'Sin categoría';

_Hoja _movimientos(List<Movimiento> movimientos, Map<String, Categoria> categorias) {
  final hoja = _Hoja(hojaMovimientos, [12, 8, 10, 18, 14, 14, 20, 34, 22]);
  hoja.titulos([
    'Fecha',
    'Hora',
    'Tipo',
    'Categoría',
    'Monto (${simboloMoneda()})',
    'Método',
    'Banco o billetera',
    'Nota',
    'Origen',
  ]);
  final ordenados = [...movimientos]..sort((a, b) => b.fecha.compareTo(a.fecha));
  for (final m in ordenados) {
    hoja.filas.add([
      _Fecha(m.fecha),
      _Texto(horaCorta(m.fecha)),
      _Texto(m.entreMisCuentas ? 'Entre mis cuentas' : (m.esGasto ? 'Gasto' : 'Ingreso')),
      _Texto(_nombreCategoria(categorias, m.categoriaId)),
      _Dinero(m.montoCentimos),
      _Texto(m.metodo.etiqueta),
      _Texto(m.banco ?? ''),
      _Texto(m.nota),
      _Texto(m.origen.etiqueta),
    ]);
  }
  return hoja;
}

_Hoja _resumenMensual(List<Movimiento> movimientos) {
  final hoja = _Hoja(hojaResumenMensual, [20, 16, 16, 16, 16]);
  hoja.titulos([
    'Mes',
    'Ingresos (${simboloMoneda()})',
    'Gastos (${simboloMoneda()})',
    'Te quedó (${simboloMoneda()})',
    'Movimientos',
  ]);
  final meses = <DateTime>{for (final m in movimientos) DateTime(m.fecha.year, m.fecha.month)}.toList()
    ..sort((a, b) => b.compareTo(a));
  for (final mes in meses) {
    final delMesActual = delMes(movimientos, mes);
    final ingresos = totalIngresos(delMesActual);
    final gastos = totalGastos(delMesActual);
    hoja.filas.add([
      _Texto('${nombreMesMayuscula(mes.month)} ${mes.year}'),
      _Dinero(ingresos),
      _Dinero(gastos),
      _Dinero(ingresos - gastos),
      _Entero(delMesActual.length),
    ]);
  }
  return hoja;
}

_Hoja _comparacion(List<Movimiento> movimientos, Map<String, Categoria> categorias, DateTime hasta) {
  final comp = compararMeses(movimientos, hasta);
  final actual = '${nombreMesMayuscula(comp.mesActual.month)} ${comp.mesActual.year}';
  final anterior = '${nombreMesMayuscula(comp.mesAnterior.month)} ${comp.mesAnterior.year}';
  final hoja = _Hoja(hojaComparacion, [20, 20, 20, 18]);
  hoja.titulos([
    'Gastos por categoría',
    '$anterior (${simboloMoneda()})',
    '$actual (${simboloMoneda()})',
    'Diferencia (${simboloMoneda()})',
  ]);
  final ids = {...comp.porCategoriaActual.keys, ...comp.porCategoriaAnterior.keys}.toList()
    ..sort((a, b) => (comp.porCategoriaActual[b] ?? 0).compareTo(comp.porCategoriaActual[a] ?? 0));
  for (final id in ids) {
    final a = comp.porCategoriaAnterior[id] ?? 0;
    final b = comp.porCategoriaActual[id] ?? 0;
    hoja.filas.add([_Texto(_nombreCategoria(categorias, id)), _Dinero(a), _Dinero(b), _Dinero(b - a)]);
  }
  hoja.filas.add([
    const _Texto('Total', negrita: true),
    _Dinero(comp.totalAnterior),
    _Dinero(comp.totalActual),
    _Dinero(comp.diferencia),
  ]);
  return hoja;
}

_Hoja _porCategoria(List<Movimiento> movimientos, Map<String, Categoria> categorias) {
  final hoja = _Hoja(hojaPorCategoria, [20, 10, 16, 14, 16]);
  hoja.titulos(['Categoría', 'Tipo', 'Total (${simboloMoneda()})', 'Movimientos', '% de su tipo']);
  for (final tipo in TipoMovimiento.values) {
    // Lo que es "entre mis cuentas" no es gasto ni ingreso: no entra en este resumen.
    final delTipo = movimientos.where((m) => m.tipo == tipo && m.cuentaEnTotales).toList();
    final total = totalPorTipo(delTipo, tipo);
    final sumas = <String, int>{};
    final cuentas = <String, int>{};
    for (final m in delTipo) {
      sumas[m.categoriaId] = (sumas[m.categoriaId] ?? 0) + m.montoCentimos;
      cuentas[m.categoriaId] = (cuentas[m.categoriaId] ?? 0) + 1;
    }
    final ids = sumas.keys.toList()..sort((a, b) => sumas[b]!.compareTo(sumas[a]!));
    for (final id in ids) {
      hoja.filas.add([
        _Texto(_nombreCategoria(categorias, id)),
        _Texto(tipo == TipoMovimiento.gasto ? 'Gasto' : 'Ingreso'),
        _Dinero(sumas[id]!),
        _Entero(cuentas[id]!),
        _Porcentaje(total == 0 ? 0 : sumas[id]! / total),
      ]);
    }
  }
  return hoja;
}

// ── Escritura del archivo ──

/// Estilos de celda (posición en la lista de styles.xml).
const _estiloNormal = 0, _estiloNegrita = 1, _estiloDinero = 2, _estiloFecha = 3, _estiloPorcentaje = 4;

String _escapar(String texto) {
  final limpio = StringBuffer();
  for (final codigo in texto.runes) {
    // Caracteres de control que un archivo XML no acepta.
    if (codigo < 0x20 && codigo != 0x09 && codigo != 0x0A && codigo != 0x0D) continue;
    limpio.writeCharCode(codigo);
  }
  return const HtmlEscape(HtmlEscapeMode.element).convert(limpio.toString()).replaceAll('"', '&quot;');
}

/// Letra(s) de una columna: 0 -> A, 1 -> B, 26 -> AA.
String _columna(int indice) {
  var n = indice;
  var letras = '';
  do {
    letras = String.fromCharCode(65 + n % 26) + letras;
    n = n ~/ 26 - 1;
  } while (n >= 0);
  return letras;
}

/// Número con el que Excel guarda una fecha (días desde el 30 de diciembre de 1899).
int _numeroDeFecha(DateTime fecha) =>
    DateTime.utc(fecha.year, fecha.month, fecha.day).difference(DateTime.utc(1899, 12, 30)).inDays;

String _centimosComoNumero(int centimos) {
  final signo = centimos < 0 ? '-' : '';
  final absoluto = centimos.abs();
  return '$signo${absoluto ~/ 100}.${(absoluto % 100).toString().padLeft(2, '0')}';
}

String _xmlCelda(_Celda celda, String referencia) => switch (celda) {
      _Texto(:final valor, :final negrita) =>
        '<c r="$referencia" t="inlineStr" s="${negrita ? _estiloNegrita : _estiloNormal}">'
            '<is><t xml:space="preserve">${_escapar(valor)}</t></is></c>',
      _Dinero(:final centimos) =>
        '<c r="$referencia" s="$_estiloDinero"><v>${_centimosComoNumero(centimos)}</v></c>',
      _Entero(:final valor) => '<c r="$referencia" s="$_estiloNormal"><v>$valor</v></c>',
      _Porcentaje(:final fraccion) =>
        '<c r="$referencia" s="$_estiloPorcentaje"><v>${fraccion.toStringAsFixed(4)}</v></c>',
      _Fecha(:final fecha) => '<c r="$referencia" s="$_estiloFecha"><v>${_numeroDeFecha(fecha)}</v></c>',
    };

String _xmlHoja(_Hoja hoja) {
  final xml = StringBuffer()
    ..write('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>')
    ..write('<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">')
    // La primera fila (los títulos) queda fija al bajar.
    ..write('<sheetViews><sheetView workbookViewId="0">'
        '<pane ySplit="1" topLeftCell="A2" activePane="bottomLeft" state="frozen"/>'
        '</sheetView></sheetViews>')
    ..write('<cols>');
  for (var i = 0; i < hoja.anchos.length; i++) {
    xml.write('<col min="${i + 1}" max="${i + 1}" width="${hoja.anchos[i]}" customWidth="1"/>');
  }
  xml.write('</cols><sheetData>');
  for (var f = 0; f < hoja.filas.length; f++) {
    xml.write('<row r="${f + 1}">');
    for (var c = 0; c < hoja.filas[f].length; c++) {
      xml.write(_xmlCelda(hoja.filas[f][c], '${_columna(c)}${f + 1}'));
    }
    xml.write('</row>');
  }
  xml.write('</sheetData></worksheet>');
  return xml.toString();
}

const _xmlEstilos = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
    '<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'
    '<numFmts count="2"><numFmt numFmtId="164" formatCode="#,##0.00"/>'
    '<numFmt numFmtId="165" formatCode="dd/mm/yyyy"/></numFmts>'
    '<fonts count="2"><font><sz val="11"/><name val="Calibri"/></font>'
    '<font><b/><sz val="11"/><name val="Calibri"/></font></fonts>'
    '<fills count="2"><fill><patternFill patternType="none"/></fill>'
    '<fill><patternFill patternType="gray125"/></fill></fills>'
    '<borders count="1"><border><left/><right/><top/><bottom/><diagonal/></border></borders>'
    '<cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>'
    '<cellXfs count="5">'
    '<xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>'
    '<xf numFmtId="0" fontId="1" fillId="0" borderId="0" xfId="0" applyFont="1"/>'
    '<xf numFmtId="164" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"/>'
    '<xf numFmtId="165" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"/>'
    '<xf numFmtId="10" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"/>'
    '</cellXfs>'
    '<cellStyles count="1"><cellStyle name="Normal" xfId="0" builtinId="0"/></cellStyles>'
    '</styleSheet>';

/// Crea el archivo .xlsx. Devuelve sus bytes, listos para guardarse en un archivo.
///
/// [movimientos] ya deben venir filtrados por fechas. [hasta] es el último día incluido
/// (se usa para saber qué dos meses comparar). [hojas] son los nombres de las hojas pedidas.
Uint8List crearExcel({
  required List<Movimiento> movimientos,
  required List<Categoria> categorias,
  required DateTime hasta,
  required Set<String> hojas,
}) {
  final porId = {for (final c in categorias) c.id: c};
  final contenido = <_Hoja>[
    if (hojas.contains(hojaMovimientos)) _movimientos(movimientos, porId),
    if (hojas.contains(hojaResumenMensual)) _resumenMensual(movimientos),
    if (hojas.contains(hojaComparacion)) _comparacion(movimientos, porId, hasta),
    if (hojas.contains(hojaPorCategoria)) _porCategoria(movimientos, porId),
  ];
  if (contenido.isEmpty) contenido.add(_movimientos(movimientos, porId));

  final tipos = StringBuffer()
    ..write('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>')
    ..write('<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">')
    ..write('<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>')
    ..write('<Default Extension="xml" ContentType="application/xml"/>')
    ..write('<Override PartName="/xl/workbook.xml" '
        'ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>')
    ..write('<Override PartName="/xl/styles.xml" '
        'ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>');
  final libro = StringBuffer()
    ..write('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>')
    ..write('<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" '
        'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><sheets>');
  final relaciones = StringBuffer()
    ..write('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>')
    ..write('<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">');

  final archivo = Archive();
  void agregar(String ruta, String texto) => archivo.addFile(ArchiveFile.bytes(ruta, utf8.encode(texto)));

  for (var i = 0; i < contenido.length; i++) {
    final n = i + 1;
    tipos.write('<Override PartName="/xl/worksheets/sheet$n.xml" '
        'ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>');
    libro.write('<sheet name="${_escapar(contenido[i].nombre)}" sheetId="$n" r:id="rId$n"/>');
    relaciones.write('<Relationship Id="rId$n" '
        'Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" '
        'Target="worksheets/sheet$n.xml"/>');
    agregar('xl/worksheets/sheet$n.xml', _xmlHoja(contenido[i]));
  }
  tipos.write('</Types>');
  libro.write('</sheets></workbook>');
  relaciones
    ..write('<Relationship Id="rId${contenido.length + 1}" '
        'Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" '
        'Target="styles.xml"/>')
    ..write('</Relationships>');

  agregar('[Content_Types].xml', tipos.toString());
  agregar(
    '_rels/.rels',
    '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        '<Relationship Id="rId1" '
        'Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" '
        'Target="xl/workbook.xml"/></Relationships>',
  );
  agregar('xl/workbook.xml', libro.toString());
  agregar('xl/_rels/workbook.xml.rels', relaciones.toString());
  agregar('xl/styles.xml', _xmlEstilos);

  return Uint8List.fromList(ZipEncoder().encode(archivo));
}
