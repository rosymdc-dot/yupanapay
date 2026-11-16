// Qué hace: pantalla de GASTOS FIJOS. Es la lista de los pagos que se repiten todos los
//           meses (alquiler, luz, internet...). Muestra cuáles ya se pagaron este mes y
//           cuáles vencen pronto, y con un botón anota el pago como un gasto de hoy.
// Lenguaje: Dart (Flutter + Riverpod).
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/tema/app_colores.dart';
import '../../core/tema/app_medidas.dart';
import '../../core/utilidades/formato.dart';
import '../../datos/categorias_iniciales.dart';
import '../../dominio/modelos.dart';
import '../../dominio/planes.dart';
import '../componentes/avisos.dart';
import '../componentes/botones.dart';
import '../componentes/campo_texto.dart';
import '../componentes/chips.dart';
import '../componentes/didacticos.dart';
import '../componentes/planes_widgets.dart';
import '../componentes/tarjeta.dart';
import '../estado/proveedores.dart';
import '../estado/proveedores_planes.dart';

class GastosFijosPantalla extends ConsumerWidget {
  const GastosFijosPantalla({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colores;
    final textos = Theme.of(context).textTheme;
    final gastos = ref.watch(gastosFijosProvider);
    final movimientos = ref.watch(movimientosProvider).asData?.value ?? const <Movimiento>[];
    final categorias = ref.watch(categoriasProvider).asData?.value ?? const <Categoria>[];
    final hoy = DateTime.now();

    void abrirEditor([GastoFijo? existente]) =>
        abrirHojaDeEdicion(context, _EditorGastoFijo(existente: existente, categorias: categorias));

    return Scaffold(
      appBar: AppBar(title: const Text('Gastos fijos')),
      body: SafeArea(
        child: AnchoMaximo(
          child: gastos.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(Espacio.pantalla),
                child: Text('No pudimos leer tus gastos fijos. Cierra y vuelve a abrir la app.', style: textos.bodyLarge),
              ),
            ),
            data: (lista) {
              if (lista.isEmpty) {
                return ListView(
                  children: [
                    EstadoVacio(
                      icono: Icons.event_repeat_outlined,
                      titulo: 'Todavía no tienes gastos fijos',
                      mensaje: 'Son los pagos que haces todos los meses: alquiler, luz, agua, internet, '
                          'una suscripción. Anótalos una vez y aquí verás cuándo vence cada uno.',
                      textoBoton: 'Agregar mi primer gasto fijo',
                      alPresionar: abrirEditor,
                    ),
                  ],
                );
              }
              final total = totalGastosFijos(lista);
              final porPagar = gastosFijosPorPagar(lista, movimientos, hoy);
              return ListView(
                padding: const EdgeInsets.fromLTRB(Espacio.pantalla, Espacio.m, Espacio.pantalla, Espacio.xxl),
                children: [
                  Tarjeta(
                    color: c.primario,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Tus gastos fijos de ${nombreMes(hoy.month)}',
                            style: textos.bodyMedium?.copyWith(color: c.sobrePrimario)),
                        const SizedBox(height: Espacio.xs),
                        Text(formatoMonto(total),
                            style: textos.headlineMedium?.copyWith(color: c.sobrePrimario, fontWeight: FontWeight.w800)),
                        const SizedBox(height: Espacio.xs),
                        Text(
                          porPagar == 0
                              ? '¡Ya pagaste todos los de este mes!'
                              : 'Te falta pagar ${formatoMonto(porPagar)}',
                          style: textos.bodyMedium?.copyWith(color: c.sobrePrimario, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Espacio.m),
                  for (final gasto in lista)
                    Padding(
                      padding: const EdgeInsets.only(bottom: Espacio.s),
                      child: _TarjetaGastoFijo(
                        gasto: gasto,
                        estado: estadoDeGastoFijo(gasto, movimientos, hoy),
                        categoria: categoriaPorId(categorias, gasto.categoriaId),
                        alEditar: () => abrirEditor(gasto),
                      ),
                    ),
                  const SizedBox(height: Espacio.s),
                  BotonPrincipal(texto: 'Nuevo gasto fijo', icono: Icons.add_rounded, alPresionar: abrirEditor),
                  const DatoDidactico(
                    'Al tocar "Ya lo pagué", la app anota ese pago como un gasto de hoy. Si la app ya lo '
                    'había anotado sola (por un aviso del banco), elimina uno de los dos en el Historial '
                    'para que no se cuente doble.',
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TarjetaGastoFijo extends ConsumerWidget {
  const _TarjetaGastoFijo({
    required this.gasto,
    required this.estado,
    required this.categoria,
    required this.alEditar,
  });

  final GastoFijo gasto;
  final EstadoGastoFijo estado;
  final Categoria categoria;
  final VoidCallback alEditar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colores;
    final textos = Theme.of(context).textTheme;
    final (Color colorEstado, IconData iconoEstado) = switch (estado.situacion) {
      SituacionGastoFijo.pagado => (c.ingresoTexto, Icons.check_circle_outline),
      SituacionGastoFijo.vencido => (c.gastoTexto, Icons.error_outline),
      SituacionGastoFijo.venceHoy => (c.gastoTexto, Icons.notifications_active_outlined),
      SituacionGastoFijo.porVencer => (c.textoSecundario, Icons.schedule_outlined),
    };

    return Tarjeta(
      padding: const EdgeInsets.fromLTRB(Espacio.l, Espacio.m, Espacio.s, Espacio.s),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CirculoIcono(icono: categoria.icono, color: categoria.color),
              const SizedBox(width: Espacio.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(gasto.nombre, style: textos.titleMedium),
                    Text('${formatoMonto(gasto.montoCentimos)} · cada día ${gasto.diaDelMes}', style: textos.bodySmall),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Editar ${gasto.nombre}',
                onPressed: alEditar,
                icon: Icon(Icons.edit_outlined, color: c.textoSecundario),
              ),
            ],
          ),
          const SizedBox(height: Espacio.xs),
          Row(
            children: [
              Icon(iconoEstado, color: colorEstado, size: 20),
              const SizedBox(width: Espacio.xs),
              Expanded(
                child: Text(
                  estado.texto,
                  style: TextStyle(color: colorEstado, fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
              if (estado.pendiente)
                TextButton(
                  onPressed: () async {
                    final anotado = await ref.read(accionesPlanesProvider).marcarPagado(gasto);
                    if (!context.mounted || !anotado) return;
                    mostrarAviso(context, 'Anotamos el pago de ${gasto.nombre} como gasto de hoy.', tipo: TipoAviso.exito);
                  },
                  child: const Text('Ya lo pagué'),
                )
              else
                TextButton(
                  onPressed: () async {
                    await ref.read(accionesPlanesProvider).desmarcarPagado(gasto);
                    if (!context.mounted) return;
                    mostrarAviso(context, 'Quitamos el pago de ${gasto.nombre} de este mes.');
                  },
                  child: const Text('Deshacer'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Formulario para crear o editar un gasto fijo.
class _EditorGastoFijo extends ConsumerStatefulWidget {
  const _EditorGastoFijo({required this.existente, required this.categorias});
  final GastoFijo? existente;
  final List<Categoria> categorias;

  @override
  ConsumerState<_EditorGastoFijo> createState() => _EditorGastoFijoState();
}

class _EditorGastoFijoState extends ConsumerState<_EditorGastoFijo> {
  late final TextEditingController _nombre;
  late final TextEditingController _monto;
  late final TextEditingController _dia;
  late String _categoriaId;
  late MetodoPago _metodo;
  String? _error;
  bool _trabajando = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existente;
    _nombre = TextEditingController(text: e?.nombre ?? '');
    _monto = TextEditingController(text: e == null ? '' : centimosATextoEditable(e.montoCentimos));
    _dia = TextEditingController(text: e?.diaDelMes.toString() ?? '');
    _categoriaId = e?.categoriaId ?? idRespaldoPara(TipoMovimiento.gasto);
    _metodo = e?.metodo ?? MetodoPago.efectivo;
  }

  @override
  void dispose() {
    _nombre.dispose();
    _monto.dispose();
    _dia.dispose();
    super.dispose();
  }

  List<Categoria> get _deGasto => widget.categorias.where((c) => c.tipo == TipoMovimiento.gasto).toList();

  Future<void> _elegirCategoria() async {
    final elegida = await elegirOpcion<String>(
      context,
      titulo: '¿En qué categoría va?',
      opciones: [for (final cat in _deGasto) (cat.id, cat.nombre, cat.icono)],
    );
    if (elegida != null) setState(() => _categoriaId = elegida);
  }

  Future<void> _elegirMetodo() async {
    final elegido = await elegirOpcion<MetodoPago>(
      context,
      titulo: '¿Con qué lo pagas normalmente?',
      opciones: [for (final m in MetodoPago.values) (m, m.etiqueta, m.icono)],
    );
    if (elegido != null) setState(() => _metodo = elegido);
  }

  Future<void> _guardar() async {
    final centimos = textoACentimos(_monto.text);
    final dia = int.tryParse(_dia.text.trim());
    final error = validarGastoFijo(nombre: _nombre.text, montoCentimos: centimos, dia: dia);
    setState(() => _error = error);
    if (error != null) return;
    setState(() => _trabajando = true);
    final gasto = GastoFijo(
      id: widget.existente?.id ?? 'gf${DateTime.now().microsecondsSinceEpoch}',
      nombre: _nombre.text.trim(),
      montoCentimos: centimos!,
      categoriaId: _categoriaId,
      diaDelMes: dia!,
      metodo: _metodo,
    );
    await ref.read(accionesPlanesProvider).guardarGastoFijo(gasto);
    if (!mounted) return;
    Navigator.of(context).pop();
    mostrarAviso(context, '¡Listo! Guardamos ${gasto.nombre}.', tipo: TipoAviso.exito);
  }

  Future<void> _eliminar() async {
    final existente = widget.existente;
    if (existente == null) return;
    final confirmado = await confirmarQuitar(
      context,
      titulo: '¿Eliminar "${existente.nombre}"?',
      texto: 'Dejará de aparecer en tus gastos fijos. Los pagos que ya anotaste siguen en tu historial.',
    );
    if (!confirmado || !mounted) return;
    setState(() => _trabajando = true);
    await ref.read(accionesPlanesProvider).eliminarGastoFijo(existente.id);
    if (!mounted) return;
    Navigator.of(context).pop();
    mostrarAviso(context, 'Eliminamos ${existente.nombre} de tus gastos fijos.', tipo: TipoAviso.exito);
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final esNuevo = widget.existente == null;
    final categoria = categoriaPorId(widget.categorias, _categoriaId);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(esNuevo ? 'Nuevo gasto fijo' : 'Editar gasto fijo', style: textos.titleLarge),
        const SizedBox(height: Espacio.l),
        CampoTexto(
          controlador: _nombre,
          etiqueta: 'Nombre',
          pista: 'Ejemplo: Luz',
          icono: Icons.label_outline,
          maximoCaracteres: 30,
        ),
        const SizedBox(height: Espacio.m),
        CampoMonto(controlador: _monto, etiqueta: 'Cuánto pagas al mes'),
        const SizedBox(height: Espacio.m),
        CampoTexto(
          controlador: _dia,
          etiqueta: 'Día del mes en que vence',
          pista: 'Del 1 al 31',
          icono: Icons.event_outlined,
          teclado: TextInputType.number,
          formatos: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(2)],
        ),
        const SizedBox(height: Espacio.m),
        FilaDeEleccion(etiqueta: 'Categoría', valor: categoria.nombre, icono: categoria.icono, alTocar: _elegirCategoria),
        const SizedBox(height: Espacio.m),
        FilaDeEleccion(etiqueta: 'Lo pagas con', valor: _metodo.etiqueta, icono: _metodo.icono, alTocar: _elegirMetodo),
        ErrorDeFormulario(_error),
        const SizedBox(height: Espacio.xl),
        BotonPrincipal(
          texto: esNuevo ? 'Guardar gasto fijo' : 'Guardar cambios',
          icono: Icons.check_rounded,
          alPresionar: _trabajando ? null : _guardar,
        ),
        if (!esNuevo) ...[
          const SizedBox(height: Espacio.s),
          BotonSecundario(
            texto: 'Eliminar gasto fijo',
            icono: Icons.delete_outline,
            alPresionar: _trabajando ? null : _eliminar,
          ),
        ],
      ],
    );
  }
}
