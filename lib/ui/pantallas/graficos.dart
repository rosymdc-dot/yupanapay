// Qué hace: los GRÁFICOS interactivos de Estadísticas: dona por categoría, barras con
//           línea de tendencia, comparación de los dos últimos meses y calendario de calor.
// Lenguaje: Dart (Flutter + fl_chart).
import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../core/tema/app_colores.dart';
import '../../core/tema/app_medidas.dart';
import '../../core/utilidades/formato.dart';
import '../../dominio/calculos.dart';
import '../../dominio/modelos.dart';
import '../estado/proveedores.dart';

const _sinTitulos = AxisTitles(sideTitles: SideTitles(showTitles: false));

TextStyle _estiloEje(BuildContext context) =>
    TextStyle(fontSize: 14, color: context.colores.textoSecundario, fontWeight: FontWeight.w600);

// ───────────────────────────── Dona por categoría ─────────────────────────────

class GraficoDona extends StatefulWidget {
  const GraficoDona({super.key, required this.porCategoria, required this.categorias});

  /// Gasto por categoría en céntimos.
  final Map<String, int> porCategoria;
  final List<Categoria> categorias;

  @override
  State<GraficoDona> createState() => _GraficoDonaState();
}

class _GraficoDonaState extends State<GraficoDona> {
  int? _tocado;

  @override
  void didUpdateWidget(covariant GraficoDona oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.porCategoria.length != widget.porCategoria.length) _tocado = null;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final textos = Theme.of(context).textTheme;
    final entradas = widget.porCategoria.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final total = entradas.fold<int>(0, (s, e) => s + e.value);
    final tocado = (_tocado != null && _tocado! < entradas.length) ? _tocado : null;

    String porcentaje(int valor) => total == 0 ? '0%' : '${(valor * 100 / total).round()}%';

    return Column(
      children: [
        SizedBox(
          height: 210,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: PieChart(
                PieChartData(
                  sectionsSpace: 3,
                  centerSpaceRadius: 62,
                  startDegreeOffset: -90,
                  pieTouchData: PieTouchData(
                    touchCallback: (evento, respuesta) {
                      if (evento is! FlTapUpEvent) return;
                      final indice = respuesta?.touchedSection?.touchedSectionIndex ?? -1;
                      setState(() => _tocado = (indice < 0 || indice == _tocado) ? null : indice);
                    },
                  ),
                  sections: [
                    for (var i = 0; i < entradas.length; i++)
                      PieChartSectionData(
                        value: entradas[i].value.toDouble(),
                        color: categoriaPorId(widget.categorias, entradas[i].key).color,
                        radius: tocado == i ? 40 : 30,
                        showTitle: false,
                      ),
                  ],
                ),
                ),
              ),
              // Centro de la dona: total o detalle del segmento tocado.
              IgnorePointer(
                child: SizedBox(
                  width: 112,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        tocado == null
                            ? 'Total'
                            : categoriaPorId(widget.categorias, entradas[tocado].key).nombre,
                        style: textos.bodySmall,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          formatoMonto(tocado == null ? total : entradas[tocado].value),
                          style: textos.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                      if (tocado != null)
                        Text(
                          porcentaje(entradas[tocado].value),
                          style: textos.labelMedium?.copyWith(color: c.primarioTexto),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Espacio.m),
        // Leyenda con nombre, porcentaje y monto (también se puede tocar).
        for (var i = 0; i < entradas.length; i++)
          _FilaLeyenda(
            categoria: categoriaPorId(widget.categorias, entradas[i].key),
            porcentaje: porcentaje(entradas[i].value),
            monto: formatoMonto(entradas[i].value),
            resaltada: tocado == i,
            alTocar: () => setState(() => _tocado = _tocado == i ? null : i),
          ),
      ],
    );
  }
}

class _FilaLeyenda extends StatelessWidget {
  const _FilaLeyenda({
    required this.categoria,
    required this.porcentaje,
    required this.monto,
    required this.resaltada,
    required this.alTocar,
  });

  final Categoria categoria;
  final String porcentaje;
  final String monto;
  final bool resaltada;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final textos = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: '${categoria.nombre}: $porcentaje, $monto',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: alTocar,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: Espacio.s, vertical: 6),
          decoration: BoxDecoration(
            color: resaltada ? c.primario.withAlpha(22) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(color: categoria.color, borderRadius: BorderRadius.circular(4)),
              ),
              const SizedBox(width: Espacio.s),
              Icon(categoria.icono, size: 20, color: c.texto),
              const SizedBox(width: Espacio.s),
              Expanded(child: Text(categoria.nombre, style: textos.bodyMedium)),
              Text(porcentaje, style: textos.labelMedium?.copyWith(color: c.textoSecundario)),
              const SizedBox(width: Espacio.m),
              Text(monto, style: textos.titleSmall),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────── Barras con línea de tendencia ────────────────────────

class GraficoBarrasTendencia extends StatelessWidget {
  const GraficoBarrasTendencia({
    super.key,
    required this.valores,
    required this.etiquetas,
    required this.etiquetasLargas,
  });

  /// Gasto de cada barra, en soles.
  final List<double> valores;

  /// Texto bajo cada barra ('' para no mostrar).
  final List<String> etiquetas;

  /// Texto completo que aparece al tocar la barra.
  final List<String> etiquetasLargas;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final n = valores.length;
    final maximo = valores.fold<double>(0, math.max);
    final maxY = maximo <= 0 ? 10.0 : maximo * 1.2;
    final (pendiente, inicio) = lineaDeTendencia(valores);
    double tendencia(int i) => (pendiente * i + inicio).clamp(0, maxY).toDouble();
    final anchoBarra = n <= 7 ? 20.0 : (n <= 12 ? 13.0 : 5.0);

    // Los dos gráficos (barras y línea) usan EXACTAMENTE los mismos márgenes
    // para que la línea de tendencia quede alineada con las barras.
    FlTitlesData titulos({required bool visibles}) => FlTitlesData(
          topTitles: _sinTitulos,
          rightTitles: _sinTitulos,
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 48,
              getTitlesWidget: (valor, meta) {
                if (!visibles || valor == meta.max) return const SizedBox.shrink();
                return Text(valor.round().toString(), style: _estiloEje(context));
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: 1,
              getTitlesWidget: (valor, meta) {
                final i = valor.round();
                if (!visibles || i < 0 || i >= n || (valor - i).abs() > 0.01) {
                  return const SizedBox.shrink();
                }
                if (etiquetas[i].isEmpty) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(etiquetas[i], style: _estiloEje(context)),
                );
              },
            ),
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 220,
          child: Stack(
            fit: StackFit.expand,
            children: [
              BarChart(
                BarChartData(
                  maxY: maxY,
                  minY: 0,
                  alignment: BarChartAlignment.spaceAround,
                  titlesData: titulos(visibles: true),
                  borderData: FlBorderData(show: false),
                  gridData: FlGridData(
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (_) => FlLine(color: c.borde, strokeWidth: 1),
                  ),
                  barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(
                      fitInsideHorizontally: true,
                      fitInsideVertically: true,
                      getTooltipColor: (_) => Paleta.texto,
                      getTooltipItem: (grupo, indiceGrupo, barra, indiceBarra) => BarTooltipItem(
                        '${etiquetasLargas[grupo.x]}\n${formatoMonto((barra.toY * 100).round())}',
                        const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  barGroups: [
                    for (var i = 0; i < n; i++)
                      BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                            toY: valores[i],
                            width: anchoBarra,
                            color: c.primarioTexto,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              if (n >= 2 && maximo > 0)
                IgnorePointer(
                  child: LineChart(
                    LineChartData(
                      minX: -0.5,
                      maxX: n - 0.5,
                      minY: 0,
                      maxY: maxY,
                      titlesData: titulos(visibles: false),
                      borderData: FlBorderData(show: false),
                      gridData: const FlGridData(show: false),
                      lineTouchData: const LineTouchData(enabled: false),
                      lineBarsData: [
                        LineChartBarData(
                          spots: [FlSpot(0, tendencia(0)), FlSpot(n - 1.0, tendencia(n - 1))],
                          color: c.gastoTexto,
                          barWidth: 2.5,
                          dashArray: [8, 5],
                          dotData: const FlDotData(show: false),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: Espacio.s),
        Wrap(
          spacing: Espacio.l,
          runSpacing: Espacio.xs,
          children: [
            _Leyenda(color: c.primarioTexto, texto: 'Gasto (${simboloMoneda()})'),
            _Leyenda(color: c.gastoTexto, texto: 'Tendencia', punteada: true),
          ],
        ),
      ],
    );
  }
}

class _Leyenda extends StatelessWidget {
  const _Leyenda({required this.color, required this.texto, this.punteada = false});
  final Color color;
  final String texto;
  final bool punteada;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (punteada)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 7, height: 3, color: color),
              const SizedBox(width: 3),
              Container(width: 7, height: 3, color: color),
            ],
          )
        else
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
          ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            texto,
            style: Theme.of(context).textTheme.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────── Comparación de los dos últimos meses ─────────────────

class GraficoComparacion extends StatefulWidget {
  const GraficoComparacion({super.key, required this.comparacion, required this.categorias});
  final ComparacionMensual comparacion;
  final List<Categoria> categorias;

  @override
  State<GraficoComparacion> createState() => _GraficoComparacionState();
}

class _GraficoComparacionState extends State<GraficoComparacion> {
  int? _tocado;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final textos = Theme.of(context).textTheme;
    final comp = widget.comparacion;
    final colorAnterior = c.acento; // mes anterior: golden-pollen
    final colorActual = c.primarioTexto; // mes actual: indigo
    final mesAnterior = nombreMesMayuscula(comp.mesAnterior.month);
    final mesActual = nombreMesMayuscula(comp.mesActual.month);

    // Categorías con gasto en alguno de los dos meses (máximo 6, las de mayor gasto).
    final ids = {...comp.porCategoriaActual.keys, ...comp.porCategoriaAnterior.keys}.toList()
      ..sort((a, b) {
        final sumaA = (comp.porCategoriaActual[a] ?? 0) + (comp.porCategoriaAnterior[a] ?? 0);
        final sumaB = (comp.porCategoriaActual[b] ?? 0) + (comp.porCategoriaAnterior[b] ?? 0);
        return sumaB.compareTo(sumaA);
      });
    final visibles = ids.take(6).toList();
    double soles(int? centimos) => (centimos ?? 0) / 100;
    var maximo = 0.0;
    for (final id in visibles) {
      maximo = math.max(maximo, math.max(soles(comp.porCategoriaActual[id]), soles(comp.porCategoriaAnterior[id])));
    }
    final tocado = (_tocado != null && _tocado! < visibles.length) ? _tocado : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 220,
          child: BarChart(
            BarChartData(
              maxY: maximo <= 0 ? 10 : maximo * 1.2,
              minY: 0,
              alignment: BarChartAlignment.spaceAround,
              borderData: FlBorderData(show: false),
              gridData: FlGridData(
                drawVerticalLine: false,
                getDrawingHorizontalLine: (_) => FlLine(color: c.borde, strokeWidth: 1),
              ),
              titlesData: FlTitlesData(
                topTitles: _sinTitulos,
                rightTitles: _sinTitulos,
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 48,
                    getTitlesWidget: (valor, meta) => valor == meta.max
                        ? const SizedBox.shrink()
                        : Text(valor.round().toString(), style: _estiloEje(context)),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 34,
                    getTitlesWidget: (valor, meta) {
                      final i = valor.round();
                      if (i < 0 || i >= visibles.length) return const SizedBox.shrink();
                      final categoria = categoriaPorId(widget.categorias, visibles[i]);
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Icon(
                          categoria.icono,
                          size: 22,
                          color: tocado == i ? c.primarioTexto : c.texto,
                          semanticLabel: categoria.nombre,
                        ),
                      );
                    },
                  ),
                ),
              ),
              barTouchData: BarTouchData(
                touchTooltipData: BarTouchTooltipData(
                  fitInsideHorizontally: true,
                  fitInsideVertically: true,
                  getTooltipColor: (_) => Paleta.texto,
                  getTooltipItem: (grupo, indiceGrupo, barra, indiceBarra) => BarTooltipItem(
                    '${indiceBarra == 0 ? mesAnterior : mesActual}\n${formatoMonto((barra.toY * 100).round())}',
                    const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                ),
                touchCallback: (evento, respuesta) {
                  if (evento is! FlTapUpEvent) return;
                  final indice = respuesta?.spot?.touchedBarGroupIndex;
                  if (indice != null) setState(() => _tocado = indice);
                },
              ),
              barGroups: [
                for (var i = 0; i < visibles.length; i++)
                  BarChartGroupData(
                    x: i,
                    barsSpace: 4,
                    barRods: [
                      BarChartRodData(
                        toY: soles(comp.porCategoriaAnterior[visibles[i]]),
                        width: 13,
                        color: colorAnterior,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                      ),
                      BarChartRodData(
                        toY: soles(comp.porCategoriaActual[visibles[i]]),
                        width: 13,
                        color: colorActual,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: Espacio.s),
        Wrap(
          spacing: Espacio.l,
          runSpacing: Espacio.xs,
          children: [
            _Leyenda(color: colorAnterior, texto: '$mesAnterior (mes anterior)'),
            _Leyenda(color: colorActual, texto: '$mesActual (este mes)'),
          ],
        ),
        const SizedBox(height: Espacio.m),
        // Detalle de la categoría tocada, en ambos meses.
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(Espacio.m),
          decoration: BoxDecoration(
            color: c.primario.withAlpha(18),
            borderRadius: BorderRadius.circular(Radios.campo),
          ),
          child: tocado == null
              ? Row(
                  children: [
                    Icon(Icons.touch_app_outlined, color: c.primarioTexto),
                    const SizedBox(width: Espacio.s),
                    Expanded(
                      child: Text('Toca una barra para ver el detalle de esa categoría.', style: textos.bodySmall),
                    ),
                  ],
                )
              : Builder(
                  builder: (context) {
                    final id = visibles[tocado];
                    final categoria = categoriaPorId(widget.categorias, id);
                    final antes = comp.porCategoriaAnterior[id] ?? 0;
                    final ahora = comp.porCategoriaActual[id] ?? 0;
                    final diferencia = ahora - antes;
                    final sube = diferencia > 0;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(categoria.icono, color: c.texto),
                            const SizedBox(width: Espacio.s),
                            Text(categoria.nombre, style: textos.titleSmall),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text('$mesAnterior: ${formatoMonto(antes)}', style: textos.bodyMedium),
                        Text('$mesActual: ${formatoMonto(ahora)}', style: textos.bodyMedium),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              diferencia == 0
                                  ? Icons.remove_rounded
                                  : (sube ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded),
                              size: 18,
                              color: sube ? c.gastoTexto : c.ingresoTexto,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                diferencia == 0
                                    ? 'Gastaste lo mismo en los dos meses'
                                    : (sube
                                        ? 'Subió ${formatoMonto(diferencia)}'
                                        : 'Bajó ${formatoMonto(-diferencia)}'),
                                style: textos.labelMedium?.copyWith(color: sube ? c.gastoTexto : c.ingresoTexto),
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
        ),
      ],
    );
  }
}

// ───────────────────────────── Calendario de calor ────────────────────────────

class CalendarioCalor extends StatefulWidget {
  const CalendarioCalor({super.key, required this.mes, required this.gastoPorDia});
  final DateTime mes;

  /// Gasto por día en céntimos (clave: fecha sin hora).
  final Map<DateTime, int> gastoPorDia;

  @override
  State<CalendarioCalor> createState() => _CalendarioCalorState();
}

class _CalendarioCalorState extends State<CalendarioCalor> {
  int? _dia;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final textos = Theme.of(context).textTheme;
    final dias = diasDelMes(widget.mes);
    final desfase = DateTime(widget.mes.year, widget.mes.month, 1).weekday - 1; // lunes = 0
    int gasto(int dia) => widget.gastoPorDia[DateTime(widget.mes.year, widget.mes.month, dia)] ?? 0;
    var maximo = 0;
    for (var d = 1; d <= dias; d++) {
      maximo = math.max(maximo, gasto(d));
    }
    final hoy = DateTime.now();
    final dia = _dia;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            for (final letra in const ['L', 'M', 'M', 'J', 'V', 'S', 'D'])
              Expanded(
                child: Center(child: Text(letra, style: _estiloEje(context))),
              ),
          ],
        ),
        const SizedBox(height: 6),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 5,
          crossAxisSpacing: 5,
          children: [
            for (var i = 0; i < desfase; i++) const SizedBox.shrink(),
            for (var d = 1; d <= dias; d++)
              Builder(
                builder: (context) {
                  final valor = gasto(d);
                  final intensidad = maximo == 0 ? 0.0 : valor / maximo;
                  // Tres niveles fijos de color: así el número siempre se lee bien (WCAG AA).
                  final fuerte = intensidad > 0.66;
                  final alfa = fuerte ? 255 : (intensidad > 0.33 ? 105 : 45);
                  final esHoy = d == hoy.day && widget.mes.month == hoy.month && widget.mes.year == hoy.year;
                  return Semantics(
                    button: true,
                    label: 'Día $d: ${valor == 0 ? 'sin gastos' : formatoMonto(valor)}',
                    excludeSemantics: true,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(9),
                      onTap: () => setState(() => _dia = d),
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: valor == 0
                              ? c.borde.withAlpha(120)
                              : c.primario.withAlpha(alfa),
                          borderRadius: BorderRadius.circular(9),
                          border: _dia == d
                              ? Border.all(color: c.acento, width: 3)
                              : (esHoy ? Border.all(color: c.texto, width: 1.5) : null),
                        ),
                        child: Text(
                          '$d',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: fuerte ? Colors.white : c.texto,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
        const SizedBox(height: Espacio.m),
        Row(
          children: [
            Text('Menos gasto', style: textos.bodySmall),
            const SizedBox(width: 6),
            for (final alfa in const [45, 105, 255])
              Container(
                width: 18,
                height: 18,
                margin: const EdgeInsets.only(right: 4),
                decoration: BoxDecoration(
                  color: c.primario.withAlpha(alfa),
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            const SizedBox(width: 2),
            Text('Más gasto', style: textos.bodySmall),
          ],
        ),
        const SizedBox(height: Espacio.s),
        Text(
          dia == null
              ? 'Toca un día para ver cuánto gastaste.'
              : '${fechaLarga(DateTime(widget.mes.year, widget.mes.month, dia))}: '
                  '${gasto(dia) == 0 ? 'no gastaste nada 🎉' : formatoMonto(gasto(dia))}',
          style: textos.titleSmall,
        ),
      ],
    );
  }
}
