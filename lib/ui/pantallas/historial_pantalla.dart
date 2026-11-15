// Qué hace: pantalla de HISTORIAL: lista de movimientos agrupada por día, con buscador,
//           filtros, total del período, detalle para editar o eliminar y exportar a Excel.
// Lenguaje: Dart (Flutter).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/tema/app_colores.dart';
import '../../core/tema/app_medidas.dart';
import '../../core/utilidades/formato.dart';
import '../../dominio/calculos.dart';
import '../../dominio/modelos.dart';
import '../componentes/avisos.dart';
import '../componentes/botones.dart';
import '../componentes/campo_texto.dart';
import '../componentes/chips.dart';
import '../componentes/didacticos.dart';
import '../componentes/esqueleto.dart';
import '../componentes/exportar_excel.dart';
import '../componentes/movimiento_widgets.dart';
import '../componentes/tarjeta.dart';
import '../estado/proveedores.dart';

class HistorialPantalla extends ConsumerStatefulWidget {
  const HistorialPantalla({super.key});

  @override
  ConsumerState<HistorialPantalla> createState() => _HistorialState();
}

class _HistorialState extends ConsumerState<HistorialPantalla> {
  final _busqueda = TextEditingController();
  TipoMovimiento? _tipo;
  String? _categoriaId;
  MetodoPago? _metodo;
  String? _banco;
  DateTimeRange? _rango;

  @override
  void dispose() {
    _busqueda.dispose();
    super.dispose();
  }

  bool get _hayFiltros =>
      ref.read(soloPorRevisarProvider) ||
      _tipo != null ||
      _categoriaId != null ||
      _metodo != null ||
      _banco != null ||
      _rango != null ||
      _busqueda.text.trim().isNotEmpty;

  void _limpiar() => setState(() {
        ref.read(soloPorRevisarProvider.notifier).state = false;
        _tipo = null;
        _categoriaId = null;
        _metodo = null;
        _banco = null;
        _rango = null;
        _busqueda.clear();
      });

  List<Movimiento> _filtrar(List<Movimiento> todos) {
    final texto = _busqueda.text.trim().toLowerCase();
    final soloPorRevisar = ref.watch(soloPorRevisarProvider);
    var lista = todos.where((m) {
      if (soloPorRevisar && !m.porRevisar) return false;
      if (_tipo != null && m.tipo != _tipo) return false;
      if (_categoriaId != null && m.categoriaId != _categoriaId) return false;
      if (_metodo != null && m.metodo != _metodo) return false;
      if (_banco != null && m.banco != _banco) return false;
      if (texto.isNotEmpty &&
          !m.nota.toLowerCase().contains(texto) &&
          !m.comercio.toLowerCase().contains(texto)) {
        return false;
      }
      return true;
    }).toList();
    final rango = _rango;
    if (rango != null) lista = entreFechas(lista, rango.start, rango.end);
    return lista;
  }

  Future<void> _elegirFechas() async {
    final hoy = DateTime.now();
    final elegido = await showDateRangePicker(
      context: context,
      firstDate: DateTime(hoy.year - 5),
      lastDate: hoy,
      initialDateRange: _rango,
      helpText: 'Elige desde y hasta qué día',
      saveText: 'Listo',
    );
    if (elegido != null) setState(() => _rango = elegido);
  }

  Future<void> _eliminar(Movimiento m) async {
    final confirmo = await confirmarEliminar(
      context,
      descripcion: '${m.nota.isEmpty ? 'Movimiento' : m.nota} · ${formatoMonto(m.montoCentimos)}',
    );
    if (!confirmo || !mounted) return;
    await ref.read(movimientosProvider.notifier).eliminar(m.id);
    if (!mounted) return;
    mostrarAviso(context, 'Movimiento eliminado', tipo: TipoAviso.exito);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final textos = Theme.of(context).textTheme;
    final movimientos = ref.watch(movimientosProvider);
    final categorias = ref.watch(categoriasProvider).asData?.value ?? const <Categoria>[];

    return Scaffold(
      body: SafeArea(
        child: AnchoMaximo(
          child: movimientos.when(
            loading: () => const PantallaCargando(filas: 7),
            error: (error, _) => Center(
              child: EstadoVacio(
                icono: Icons.cloud_off_outlined,
                titulo: 'No pudimos cargar tu historial',
                mensaje: 'Cierra la app y vuelve a abrirla. Si sigue pasando, reinicia tu celular.',
                textoBoton: 'Intentar de nuevo',
                alPresionar: () => ref.invalidate(movimientosProvider),
              ),
            ),
            data: (todos) {
              final lista = _filtrar(todos);
              final gastos = totalGastos(lista);
              final ingresos = totalIngresos(lista);
              final bancos = todos.map((m) => m.banco).whereType<String>().toSet().toList()..sort();

              // Agrupar por día manteniendo el orden (más reciente primero).
              final filas = <Widget>[];
              DateTime? diaActual;
              final hoy = DateTime.now();
              for (final m in lista) {
                if (diaActual == null || !mismoDia(diaActual, m.fecha)) {
                  diaActual = m.fecha;
                  filas.add(
                    Padding(
                      padding: const EdgeInsets.only(top: Espacio.l, bottom: Espacio.xs),
                      child: Semantics(
                        header: true,
                        child: Text(
                          etiquetaDia(m.fecha, hoy),
                          style: textos.labelMedium?.copyWith(color: c.textoSecundario),
                        ),
                      ),
                    ),
                  );
                }
                final categoria = categoriaPorId(categorias, m.categoriaId);
                filas.add(
                  Dismissible(
                    key: ValueKey(m.id),
                    direction: DismissDirection.endToStart,
                    // Devuelve false: la fila desaparece sola cuando la lista se actualiza.
                    confirmDismiss: (_) async {
                      await _eliminar(m);
                      return false;
                    },
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.symmetric(horizontal: Espacio.l),
                      decoration: BoxDecoration(
                        color: Paleta.watermelonTexto,
                        borderRadius: BorderRadius.circular(Radios.campo),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.delete_outline, color: Colors.white),
                          SizedBox(width: 6),
                          Text('Eliminar', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                    child: ItemMovimiento(
                      movimiento: m,
                      categoria: categoria,
                      mostrarFecha: false,
                      alTocar: () => mostrarDetalleMovimiento(context, m, categoria),
                    ),
                  ),
                );
              }

              return ListView(
                padding: const EdgeInsets.fromLTRB(Espacio.pantalla, Espacio.l, Espacio.pantalla, Espacio.xxl),
                children: [
                  Row(
                    children: [
                      Expanded(child: Text('Historial', style: textos.headlineSmall)),
                      TextButton.icon(
                        onPressed: () => mostrarExportarExcel(context),
                        icon: const Icon(Icons.file_download_outlined),
                        label: const Text('Exportar a Excel'),
                      ),
                    ],
                  ),
                  const SizedBox(height: Espacio.s),
                  const AyudaPrimeraVez(
                    seccion: 'historial',
                    titulo: 'Aquí está todo lo que anotaste',
                    texto: 'Toca un movimiento para ver su detalle, editarlo o eliminarlo. '
                        'También puedes deslizarlo hacia la izquierda para eliminarlo. '
                        'Usa los filtros para encontrar algo rápido.',
                  ),
                  CampoTexto(
                    controlador: _busqueda,
                    etiqueta: 'Buscar',
                    pista: 'Ejemplo: almuerzo, pasaje…',
                    icono: Icons.search,
                    accionTeclado: TextInputAction.search,
                    alCambiar: (_) => setState(() {}),
                  ),
                  const SizedBox(height: Espacio.m),
                  // --- Filtros tipo chip ---
                  SizedBox(
                    height: Tamano.altoChip + 4,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        // Solo aparece si hay algo por revisar (o si el filtro está puesto).
                        if (ref.watch(soloPorRevisarProvider) || todos.any((m) => m.porRevisar)) ...[
                          ChipSeleccion(
                            texto: etiquetaPorRevisar,
                            icono: Icons.fact_check_outlined,
                            seleccionado: ref.watch(soloPorRevisarProvider),
                            alTocar: () => ref.read(soloPorRevisarProvider.notifier).update((v) => !v),
                          ),
                          const SizedBox(width: Espacio.s),
                        ],
                        ChipSeleccion(
                          texto: 'Gastos',
                          seleccionado: _tipo == TipoMovimiento.gasto,
                          alTocar: () => setState(
                            () => _tipo = _tipo == TipoMovimiento.gasto ? null : TipoMovimiento.gasto,
                          ),
                        ),
                        const SizedBox(width: Espacio.s),
                        ChipSeleccion(
                          texto: 'Ingresos',
                          seleccionado: _tipo == TipoMovimiento.ingreso,
                          alTocar: () => setState(
                            () => _tipo = _tipo == TipoMovimiento.ingreso ? null : TipoMovimiento.ingreso,
                          ),
                        ),
                        const SizedBox(width: Espacio.s),
                        ChipSeleccion(
                          texto: _categoriaId == null
                              ? 'Categoría'
                              : categoriaPorId(categorias, _categoriaId!).nombre,
                          icono: Icons.category_outlined,
                          seleccionado: _categoriaId != null,
                          alTocar: () async {
                            if (_categoriaId != null) {
                              setState(() => _categoriaId = null);
                              return;
                            }
                            final elegida = await elegirOpcion<String>(
                              context,
                              titulo: 'Filtrar por categoría',
                              opciones: [for (final cat in categorias) (cat.id, cat.nombre, cat.icono)],
                            );
                            if (elegida != null) setState(() => _categoriaId = elegida);
                          },
                        ),
                        const SizedBox(width: Espacio.s),
                        ChipSeleccion(
                          texto: _metodo?.etiqueta ?? 'Método de pago',
                          icono: Icons.payments_outlined,
                          seleccionado: _metodo != null,
                          alTocar: () async {
                            if (_metodo != null) {
                              setState(() => _metodo = null);
                              return;
                            }
                            final elegido = await elegirOpcion<MetodoPago>(
                              context,
                              titulo: 'Filtrar por método de pago',
                              opciones: [for (final x in MetodoPago.values) (x, x.etiqueta, x.icono)],
                            );
                            if (elegido != null) setState(() => _metodo = elegido);
                          },
                        ),
                        const SizedBox(width: Espacio.s),
                        ChipSeleccion(
                          texto: _banco ?? 'Banco',
                          icono: Icons.account_balance_outlined,
                          seleccionado: _banco != null,
                          alTocar: () async {
                            if (_banco != null) {
                              setState(() => _banco = null);
                              return;
                            }
                            final elegido = await elegirOpcion<String>(
                              context,
                              titulo: 'Filtrar por banco o billetera',
                              opciones: [for (final b in bancos) (b, b, Icons.account_balance_outlined)],
                            );
                            if (elegido != null) setState(() => _banco = elegido);
                          },
                        ),
                        const SizedBox(width: Espacio.s),
                        ChipSeleccion(
                          texto: _rango == null
                              ? 'Fechas'
                              : '${fechaCorta(_rango!.start)} – ${fechaCorta(_rango!.end)}',
                          icono: Icons.calendar_today_outlined,
                          seleccionado: _rango != null,
                          alTocar: () {
                            if (_rango != null) {
                              setState(() => _rango = null);
                            } else {
                              _elegirFechas();
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  if (_hayFiltros)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: _limpiar,
                        icon: const Icon(Icons.filter_alt_off_outlined),
                        label: const Text('Quitar filtros'),
                      ),
                    ),
                  const SizedBox(height: Espacio.m),
                  // --- Total del período filtrado ---
                  Tarjeta(
                    child: Row(
                      children: [
                        Expanded(
                          child: _Total(
                            etiqueta: 'Gastos',
                            icono: Icons.arrow_downward_rounded,
                            valor: formatoMonto(gastos),
                            color: c.gastoTexto,
                          ),
                        ),
                        Container(width: 1, height: 40, color: c.borde),
                        const SizedBox(width: Espacio.l),
                        Expanded(
                          child: _Total(
                            etiqueta: 'Ingresos',
                            icono: Icons.arrow_upward_rounded,
                            valor: formatoMonto(ingresos),
                            color: c.ingresoTexto,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: Espacio.s),
                    child: Text(
                      _hayFiltros
                          ? '${lista.length} movimientos con estos filtros'
                          : '${lista.length} movimientos en total',
                      style: textos.bodySmall,
                    ),
                  ),
                  if (todos.isEmpty)
                    EstadoVacio(
                      icono: Icons.receipt_long_outlined,
                      titulo: 'Tu historial está vacío',
                      mensaje: 'Cuando anotes gastos o ingresos, aparecerán aquí ordenados por día.',
                      textoBoton: 'Agregar mi primer gasto',
                      alPresionar: () => context.push('/agregar'),
                    )
                  else if (lista.isEmpty)
                    EstadoVacio(
                      icono: Icons.search_off_outlined,
                      titulo: 'No encontramos nada',
                      mensaje: 'Ningún movimiento coincide con tu búsqueda. Prueba con otra palabra o quita los filtros.',
                      textoBoton: 'Quitar filtros',
                      alPresionar: _limpiar,
                    )
                  else
                    ...filas,
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({required this.etiqueta, required this.icono, required this.valor, required this.color});
  final String etiqueta;
  final IconData icono;
  final String valor;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icono, size: 18, color: color),
            const SizedBox(width: 4),
            Flexible(
              child: Text(etiqueta, style: textos.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(valor, style: textos.titleMedium?.copyWith(color: color, fontWeight: FontWeight.w800)),
        ),
      ],
    );
  }
}

/// Abre el detalle de un movimiento con opciones para editarlo o eliminarlo.
Future<void> mostrarDetalleMovimiento(BuildContext context, Movimiento m, Categoria categoria) {
  final c = context.colores;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: c.superficie,
    builder: (contextoHoja) => Consumer(
      builder: (contextoHoja, ref, _) {
        final textos = Theme.of(contextoHoja).textTheme;
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(Espacio.xl, 0, Espacio.xl, Espacio.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconoCategoria(categoria: categoria, tamano: 64),
                const SizedBox(height: Espacio.m),
                Text(
                  m.nota.isEmpty ? categoria.nombre : m.nota,
                  style: textos.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: Espacio.xs),
                MontoMovimiento(movimiento: m, tamano: 30),
                const SizedBox(height: Espacio.l),
                _FilaDetalle(icono: Icons.category_outlined, etiqueta: 'Categoría', valor: categoria.nombre),
                _FilaDetalle(
                  icono: Icons.calendar_today_outlined,
                  etiqueta: 'Fecha y hora',
                  valor: '${fechaLarga(m.fecha)}, ${horaCorta(m.fecha)}',
                ),
                _FilaDetalle(icono: m.metodo.icono, etiqueta: 'Método de pago', valor: m.metodo.etiqueta),
                if (m.comercio.isNotEmpty)
                  _FilaDetalle(icono: Icons.storefront_outlined, etiqueta: 'Comercio o persona', valor: m.comercio),
                _FilaDetalle(icono: m.origen.icono, etiqueta: '¿De dónde vino este dato?', valor: m.origen.etiqueta),
                if (m.porRevisar)
                  const _FilaDetalle(
                    icono: Icons.fact_check_outlined,
                    etiqueta: etiquetaPorRevisar,
                    valor: 'Se registró solo. Toca "Editar" para revisarlo y ponerle categoría',
                  ),
                if (m.entreMisCuentas)
                  const _FilaDetalle(
                    icono: Icons.swap_horiz_rounded,
                    etiqueta: etiquetaEntreMisCuentas,
                    valor: 'No cuenta como gasto ni como ingreso',
                  ),
                if (m.esGastoFijo)
                  const _FilaDetalle(
                    icono: Icons.event_repeat_outlined,
                    etiqueta: 'Gasto fijo',
                    valor: 'Sí, se repite todos los meses',
                  ),
                const SizedBox(height: Espacio.l),
                Row(
                  children: [
                    Expanded(
                      child: BotonSecundario(
                        texto: 'Eliminar',
                        icono: Icons.delete_outline,
                        alPresionar: () async {
                          final confirmo = await confirmarEliminar(
                            contextoHoja,
                            descripcion:
                                '${m.nota.isEmpty ? categoria.nombre : m.nota} · ${formatoMonto(m.montoCentimos)}',
                          );
                          if (!confirmo) return;
                          await ref.read(movimientosProvider.notifier).eliminar(m.id);
                          if (!contextoHoja.mounted) return;
                          mostrarAviso(contextoHoja, 'Movimiento eliminado', tipo: TipoAviso.exito);
                          Navigator.of(contextoHoja).pop();
                        },
                      ),
                    ),
                    const SizedBox(width: Espacio.m),
                    Expanded(
                      child: BotonPrincipal(
                        texto: 'Editar',
                        icono: Icons.edit_outlined,
                        alPresionar: () {
                          Navigator.of(contextoHoja).pop();
                          context.push('/agregar', extra: m);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

class _FilaDetalle extends StatelessWidget {
  const _FilaDetalle({required this.icono, required this.etiqueta, required this.valor});
  final IconData icono;
  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final textos = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Espacio.s),
      child: Row(
        children: [
          Icon(icono, color: c.textoSecundario),
          const SizedBox(width: Espacio.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(etiqueta, style: textos.bodySmall),
                Text(valor, style: textos.titleSmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
