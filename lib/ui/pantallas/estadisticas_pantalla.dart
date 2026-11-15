// Qué hace: pantalla de ESTADÍSTICAS: selector Semana/Mes/Año, dona por categoría, barras
//           con tendencia, comparación de los dos últimos meses, calendario de calor,
//           resumen por método de pago y banco, y tarjetas con datos clave.
// Lenguaje: Dart (Flutter).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/tema/app_colores.dart';
import '../../core/tema/app_medidas.dart';
import '../../core/utilidades/formato.dart';
import '../../dominio/calculos.dart';
import '../../dominio/modelos.dart';
import '../componentes/chips.dart';
import '../componentes/didacticos.dart';
import '../componentes/esqueleto.dart';
import '../componentes/tarjeta.dart';
import '../estado/proveedores.dart';
import 'graficos.dart';

enum _Periodo { semana, mes, anio }

class EstadisticasPantalla extends ConsumerStatefulWidget {
  const EstadisticasPantalla({super.key});

  @override
  ConsumerState<EstadisticasPantalla> createState() => _EstadisticasState();
}

class _EstadisticasState extends ConsumerState<EstadisticasPantalla> {
  _Periodo _periodo = _Periodo.mes;
  bool _mismosDias = false;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final movimientos = ref.watch(movimientosProvider);
    final categorias = ref.watch(categoriasProvider).asData?.value ?? const <Categoria>[];
    final nombre = ref.watch(ajustesProvider.select((a) => a.nombre));

    return Scaffold(
      body: SafeArea(
        child: AnchoMaximo(
          child: movimientos.when(
            loading: () => const PantallaCargando(filas: 4),
            error: (error, _) => Center(
              child: EstadoVacio(
                icono: Icons.cloud_off_outlined,
                titulo: 'No pudimos cargar tus estadísticas',
                mensaje: 'Cierra la app y vuelve a abrirla. Si sigue pasando, reinicia tu celular.',
                textoBoton: 'Intentar de nuevo',
                alPresionar: () => ref.invalidate(movimientosProvider),
              ),
            ),
            data: (todos) {
              if (todos.isEmpty) {
                return Center(
                  child: EstadoVacio(
                    icono: Icons.pie_chart_outline_rounded,
                    titulo: 'Aún no hay nada que graficar',
                    mensaje: 'Anota algunos gastos y aquí verás gráficos que te muestran en qué se va tu dinero.',
                    textoBoton: 'Agregar mi primer gasto',
                    alPresionar: () => context.push('/agregar'),
                  ),
                );
              }
              return ListView(
                padding: const EdgeInsets.fromLTRB(Espacio.pantalla, Espacio.l, Espacio.pantalla, Espacio.xxl),
                children: [
                  Text('Estadísticas', style: textos.headlineSmall),
                  const SizedBox(height: Espacio.m),
                  const AyudaPrimeraVez(
                    seccion: 'estadisticas',
                    titulo: 'Tus gastos en dibujos',
                    texto: 'Los gráficos te muestran en qué gastas más y cómo vas cambiando. '
                        'Puedes tocarlos para ver el detalle. Debajo de cada uno hay una frase '
                        'amarilla que te lo explica en simple.',
                  ),
                  Row(
                    children: [
                      for (final (periodo, texto) in const [
                        (_Periodo.semana, 'Semana'),
                        (_Periodo.mes, 'Mes'),
                        (_Periodo.anio, 'Año'),
                      ]) ...[
                        ChipSeleccion(
                          texto: texto,
                          seleccionado: _periodo == periodo,
                          alTocar: () => setState(() => _periodo = periodo),
                        ),
                        const SizedBox(width: Espacio.s),
                      ],
                    ],
                  ),
                  ..._secciones(context, todos, categorias, nombre),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  List<Widget> _secciones(
    BuildContext context,
    List<Movimiento> todos,
    List<Categoria> categorias,
    String nombre,
  ) {
    final c = context.colores;
    final textos = Theme.of(context).textTheme;
    final hoy = DateTime.now();

    // ── Movimientos del período elegido ──
    final DateTime desde = switch (_periodo) {
      _Periodo.semana => DateTime(hoy.year, hoy.month, hoy.day - 6),
      _Periodo.mes => DateTime(hoy.year, hoy.month, 1),
      _Periodo.anio => DateTime(hoy.year, 1, 1),
    };
    final delPeriodo = entreFechas(todos, desde, hoy);
    final gastos = totalGastos(delPeriodo);
    final ingresos = totalIngresos(delPeriodo);
    final porCategoria = gastoPorCategoria(delPeriodo);
    final porDia = gastoPorDia(delPeriodo);
    final nombrePeriodo = switch (_periodo) {
      _Periodo.semana => 'estos 7 días',
      _Periodo.mes => 'este mes',
      _Periodo.anio => 'este año',
    };

    // ── Datos para las barras ──
    final valores = <double>[];
    final etiquetas = <String>[];
    final etiquetasLargas = <String>[];
    switch (_periodo) {
      case _Periodo.semana:
        for (var i = 0; i < 7; i++) {
          final dia = DateTime(desde.year, desde.month, desde.day + i);
          valores.add((porDia[dia] ?? 0) / 100);
          etiquetas.add(nombreDia(dia).substring(0, 1));
          etiquetasLargas.add(fechaLarga(dia));
        }
      case _Periodo.mes:
        for (var d = 1; d <= diasDelMes(hoy); d++) {
          final dia = DateTime(hoy.year, hoy.month, d);
          valores.add((porDia[dia] ?? 0) / 100);
          etiquetas.add(d == 1 || d % 5 == 0 ? '$d' : '');
          etiquetasLargas.add(fechaLarga(dia));
        }
      case _Periodo.anio:
        for (var mes = 1; mes <= 12; mes++) {
          final delMesX = todos.where((m) => m.esGasto && m.fecha.year == hoy.year && m.fecha.month == mes);
          valores.add(totalGastos(delMesX) / 100);
          etiquetas.add(nombreMes(mes).substring(0, 1).toUpperCase());
          etiquetasLargas.add(nombreMesMayuscula(mes));
        }
    }

    // ── Datos clave ──
    final diasTranscurridos = switch (_periodo) {
      _Periodo.semana => 7,
      _Periodo.mes => hoy.day,
      _Periodo.anio => hoy.difference(DateTime(hoy.year, 1, 1)).inDays + 1,
    };
    final promedioDiario = gastos ~/ diasTranscurridos;
    MapEntry<DateTime, int>? diaMayor;
    for (final e in porDia.entries) {
      if (diaMayor == null || e.value > diaMayor.value) diaMayor = e;
    }
    MapEntry<String, int>? categoriaMayor;
    for (final e in porCategoria.entries) {
      if (categoriaMayor == null || e.value > categoriaMayor.value) categoriaMayor = e;
    }

    // ── Frases didácticas ──
    final String datoDona;
    if (categoriaMayor == null || gastos == 0) {
      datoDona = 'Todavía no tienes gastos en $nombrePeriodo. ¡Buen momento para empezar a anotar!';
    } else {
      final pct = (categoriaMayor.value * 100 / gastos).round();
      final cat = categoriaPorId(categorias, categoriaMayor.key).nombre.toLowerCase();
      datoDona = 'En $nombrePeriodo gastaste $pct% en $cat. ¡Es tu categoría principal!';
    }
    final (pendiente, _) = lineaDeTendencia(valores);
    final String datoBarras;
    if (gastos == 0) {
      datoBarras = 'Sin gastos en $nombrePeriodo: no hay barras que mostrar todavía.';
    } else if (pendiente.abs() < 0.05) {
      datoBarras = 'Tu gasto se mantiene parejo en $nombrePeriodo. La línea punteada casi no sube ni baja.';
    } else if (pendiente > 0) {
      datoBarras = 'La línea punteada sube: en $nombrePeriodo vas gastando cada vez un poco más. Ojo con eso 👀';
    } else {
      datoBarras = 'La línea punteada baja: en $nombrePeriodo vas gastando cada vez menos. ¡Bien ahí! 🎉';
    }

    // ── Comparación de los dos últimos meses (siempre mes actual vs. anterior) ──
    final comparacion = compararMeses(todos, hoy, mismosDias: _mismosDias);

    // ── Resumen por método de pago y por banco ──
    final porMetodo = <MetodoPago, int>{};
    final porBanco = <String, int>{};
    for (final m in delPeriodo.where((m) => m.esGasto && m.cuentaEnTotales)) {
      porMetodo[m.metodo] = (porMetodo[m.metodo] ?? 0) + m.montoCentimos;
      final banco = m.banco ?? 'Sin banco (efectivo u otro)';
      porBanco[banco] = (porBanco[banco] ?? 0) + m.montoCentimos;
    }
    final metodos = porMetodo.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final bancos = porBanco.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    return [
      // 1. Dona
      const TituloSeccion(
        '¿En qué gastas?',
        accion: BotonInfo(
          titulo: 'Gráfico de dona',
          texto: 'Cada color es una categoría. Mientras más grande el pedazo, más gastaste en eso. '
              'Toca un pedazo o un nombre de la lista para ver su monto.',
        ),
      ),
      Tarjeta(
        child: porCategoria.isEmpty
            ? const EstadoVacio(
                icono: Icons.donut_large_outlined,
                titulo: 'Sin gastos en este período',
                mensaje: 'Cambia a "Mes" o "Año" arriba, o anota un gasto para ver este gráfico.',
              )
            : GraficoDona(porCategoria: porCategoria, categorias: categorias),
      ),
      DatoDidactico(datoDona),

      // 2. Barras con tendencia
      TituloSeccion(
        _periodo == _Periodo.anio ? 'Gasto por mes' : 'Gasto por día',
        accion: const BotonInfo(
          titulo: 'Barras y tendencia',
          texto: 'Cada barra es lo que gastaste ese día (o ese mes). La línea punteada es la '
              '"tendencia": si sube, estás gastando cada vez más; si baja, cada vez menos. '
              'Toca una barra para ver el monto exacto.',
        ),
      ),
      Tarjeta(
        child: GraficoBarrasTendencia(valores: valores, etiquetas: etiquetas, etiquetasLargas: etiquetasLargas),
      ),
      DatoDidactico(datoBarras),

      // 3. Comparación mensual
      const TituloSeccion(
        'Este mes vs. el anterior',
        accion: BotonInfo(
          titulo: 'Comparación mensual',
          texto: 'Compara solo dos meses: el actual y el anterior. Por cada categoría hay dos barras, '
              'una por mes. Así ves rápido en qué subiste y en qué bajaste.',
        ),
      ),
      if (!comparacion.hayDosMeses)
        const Tarjeta(
          child: EstadoVacio(
            icono: Icons.compare_arrows_rounded,
            titulo: 'Falta un poquito',
            mensaje: 'Cuando tengas dos meses de gastos, aquí verás cómo vas.',
          ),
        )
      else ...[
        _TarjetaComparacion(comparacion: comparacion),
        if (comparacion.esParcial)
          Padding(
            padding: const EdgeInsets.only(top: Espacio.s),
            child: Tarjeta(
              padding: const EdgeInsets.fromLTRB(Espacio.l, Espacio.s, Espacio.s, Espacio.s),
              child: Row(
                children: [
                  Icon(Icons.hourglass_bottom_rounded, color: c.textoSecundario),
                  const SizedBox(width: Espacio.s),
                  Expanded(
                    child: Text(
                      _mismosDias
                          ? 'Comparando los primeros ${hoy.day} días de cada mes.'
                          : 'Comparación parcial: ${nombreMes(hoy.month)} aún no termina. '
                              'Activa el interruptor para comparar los mismos días.',
                      style: textos.bodySmall,
                    ),
                  ),
                  Semantics(
                    label: 'Comparar el mismo número de días',
                    child: Switch(
                      value: _mismosDias,
                      onChanged: (valor) => setState(() => _mismosDias = valor),
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: Espacio.s),
        Tarjeta(child: GraficoComparacion(comparacion: comparacion, categorias: categorias)),
        DatoDidactico(_fraseComparacion(comparacion, nombre)),
      ],

      // 4. Calendario de calor
      TituloSeccion(
        'Calendario de ${nombreMes(hoy.month)}',
        accion: const BotonInfo(
          titulo: 'Calendario de calor',
          texto: 'Cada cuadrito es un día del mes. Mientras más oscuro, más gastaste ese día. '
              'Toca un día para ver el monto.',
        ),
      ),
      Tarjeta(
        child: CalendarioCalor(
          mes: hoy,
          gastoPorDia: gastoPorDia(delMes(todos, hoy)),
        ),
      ),
      DatoDidactico(
        diaMayor == null
            ? 'Cuando anotes gastos, los días se irán pintando de morado.'
            : 'Los días más oscuros son los de mayor gasto. Si se repiten (por ejemplo, los fines de semana), ya sabes dónde cuidarte.',
      ),

      // 5. Por método de pago y por banco
      const TituloSeccion('¿Cómo pagas?'),
      Tarjeta(
        child: metodos.isEmpty
            ? Text('Sin gastos en $nombrePeriodo.', style: textos.bodySmall)
            : Column(
                children: [
                  for (final e in metodos)
                    _BarraResumen(icono: e.key.icono, texto: e.key.etiqueta, monto: e.value, total: gastos),
                ],
              ),
      ),
      const TituloSeccion('Por banco o billetera'),
      Tarjeta(
        child: bancos.isEmpty
            ? Text('Sin gastos en $nombrePeriodo.', style: textos.bodySmall)
            : Column(
                children: [
                  for (final e in bancos)
                    _BarraResumen(
                      icono: Icons.account_balance_outlined,
                      texto: e.key,
                      monto: e.value,
                      total: gastos,
                    ),
                ],
              ),
      ),
      DatoDidactico(
        metodos.isEmpty
            ? 'Aquí verás si pagas más en efectivo, con tarjeta o con tu billetera.'
            : 'Lo que más usas para pagar es ${metodos.first.key.etiqueta.toLowerCase()}: '
                '${formatoMonto(metodos.first.value)} en $nombrePeriodo.',
      ),

      // 6. Datos clave
      const TituloSeccion('Datos clave'),
      Row(
        children: [
          Expanded(
            child: _DatoClave(
              icono: Icons.calendar_view_day_outlined,
              etiqueta: 'Promedio por día',
              valor: formatoMonto(promedioDiario),
            ),
          ),
          const SizedBox(width: Espacio.m),
          Expanded(
            child: _DatoClave(
              icono: Icons.local_fire_department_outlined,
              etiqueta: 'Día de mayor gasto',
              valor: diaMayor == null ? '—' : '${fechaCorta(diaMayor.key)} · ${formatoMonto(diaMayor.value)}',
            ),
          ),
        ],
      ),
      const SizedBox(height: Espacio.m),
      Row(
        children: [
          Expanded(
            child: _DatoClave(
              icono: Icons.emoji_events_outlined,
              etiqueta: 'Categoría principal',
              valor: categoriaMayor == null ? '—' : categoriaPorId(categorias, categoriaMayor.key).nombre,
            ),
          ),
          const SizedBox(width: Espacio.m),
          Expanded(
            child: _DatoClave(
              icono: ingresos >= gastos ? Icons.thumb_up_alt_outlined : Icons.warning_amber_rounded,
              etiqueta: 'Ingresos vs. gastos',
              valor: '${formatoMonto(ingresos)} / ${formatoMonto(gastos)}',
            ),
          ),
        ],
      ),
      DatoDidactico(
        ingresos >= gastos
            ? 'En $nombrePeriodo te entró más dinero del que gastaste. Te sobran ${formatoMonto(ingresos - gastos)}.'
            : 'En $nombrePeriodo gastaste ${formatoMonto(gastos - ingresos)} más de lo que te entró. Revisa tu categoría principal.',
      ),

      // Accesos a las secciones que llegan en fases siguientes
      const TituloSeccion('Más herramientas'),
      Wrap(
        spacing: Espacio.s,
        runSpacing: Espacio.s,
        children: [
          for (final (texto, icono, ruta) in const [
            ('Consejos', Icons.lightbulb_outline, '/proximamente/consejos'),
            ('Gastos fijos', Icons.event_repeat_outlined, '/proximamente/gastos-fijos'),
            ('Presupuestos', Icons.speed_outlined, '/proximamente/presupuestos'),
            ('Metas', Icons.flag_outlined, '/proximamente/metas'),
          ])
            ChipSeleccion(
              texto: texto,
              icono: icono,
              seleccionado: false,
              alTocar: () => context.push(ruta),
            ),
        ],
      ),
    ];
  }

  String _fraseComparacion(ComparacionMensual comp, String nombre) {
    final inicio = nombre.isEmpty ? 'Este mes' : '$nombre, este mes';
    final parcial = comp.esParcial && !_mismosDias ? ' (el mes aún no termina)' : '';
    if (comp.diferencia < 0) {
      return '$inicio gastaste ${formatoMonto(-comp.diferencia)} menos que el anterior$parcial. ¡Vas bien! 🎉';
    }
    if (comp.diferencia > 0) {
      return '$inicio ya gastaste ${formatoMonto(comp.diferencia)} más que el anterior$parcial. Mira qué categoría subió.';
    }
    return '$inicio gastaste lo mismo que el anterior.';
  }
}

/// Tarjeta con el total de cada mes, la diferencia en S/ y en %, con flecha y texto.
class _TarjetaComparacion extends StatelessWidget {
  const _TarjetaComparacion({required this.comparacion});
  final ComparacionMensual comparacion;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final textos = Theme.of(context).textTheme;
    final comp = comparacion;
    final sube = comp.diferencia > 0;
    final igual = comp.diferencia == 0;
    final color = igual ? c.textoSecundario : (sube ? c.gastoTexto : c.ingresoTexto);
    final pct = comp.porcentaje;
    final textoPct = pct == null ? '' : ' (${pct.abs().toStringAsFixed(0)}%)';
    return Tarjeta(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _TotalMes(
                  mes: nombreMesMayuscula(comp.mesAnterior.month),
                  nota: 'Mes anterior',
                  monto: comp.totalAnterior,
                ),
              ),
              Icon(Icons.arrow_forward_rounded, color: c.decorativo),
              const SizedBox(width: Espacio.m),
              Expanded(
                child: _TotalMes(
                  mes: nombreMesMayuscula(comp.mesActual.month),
                  nota: 'Este mes',
                  monto: comp.totalActual,
                ),
              ),
            ],
          ),
          const SizedBox(height: Espacio.m),
          Row(
            children: [
              Icon(
                igual
                    ? Icons.remove_rounded
                    : (sube ? Icons.trending_up_rounded : Icons.trending_down_rounded),
                color: color,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  igual
                      ? 'Sin cambios entre los dos meses'
                      : (sube
                          ? 'Subió ${formatoMonto(comp.diferencia)}$textoPct'
                          : 'Bajó ${formatoMonto(-comp.diferencia)}$textoPct'),
                  style: textos.titleSmall?.copyWith(color: color),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TotalMes extends StatelessWidget {
  const _TotalMes({required this.mes, required this.nota, required this.monto});
  final String mes;
  final String nota;
  final int monto;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$mes · $nota', style: textos.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(formatoMonto(monto), style: textos.titleLarge),
        ),
      ],
    );
  }
}

class _BarraResumen extends StatelessWidget {
  const _BarraResumen({required this.icono, required this.texto, required this.monto, required this.total});
  final IconData icono;
  final String texto;
  final int monto;
  final int total;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final textos = Theme.of(context).textTheme;
    final fraccion = total == 0 ? 0.0 : monto / total;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icono, size: 20, color: c.texto),
              const SizedBox(width: Espacio.s),
              Expanded(child: Text(texto, style: textos.bodyMedium, maxLines: 1, overflow: TextOverflow.ellipsis)),
              Text('${(fraccion * 100).round()}%', style: textos.labelMedium?.copyWith(color: c.textoSecundario)),
              const SizedBox(width: Espacio.m),
              Text(formatoMonto(monto), style: textos.titleSmall),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: fraccion,
              minHeight: 8,
              backgroundColor: c.borde,
              color: c.primarioTexto,
            ),
          ),
        ],
      ),
    );
  }
}

class _DatoClave extends StatelessWidget {
  const _DatoClave({required this.icono, required this.etiqueta, required this.valor});
  final IconData icono;
  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final textos = Theme.of(context).textTheme;
    return Tarjeta(
      padding: const EdgeInsets.all(Espacio.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, color: c.primarioTexto, size: 22),
          const SizedBox(height: 6),
          Text(etiqueta, style: textos.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(valor, style: textos.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}
