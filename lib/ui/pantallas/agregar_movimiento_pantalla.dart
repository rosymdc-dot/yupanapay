// Qué hace: pantalla para AGREGAR (o editar) un gasto o un ingreso: monto grande,
//           categoría en cuadrícula, fecha, método de pago y nota.
// Lenguaje: Dart (Flutter).
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/tema/app_colores.dart';
import '../../core/tema/app_medidas.dart';
import '../../core/utilidades/formato.dart';
import '../../datos/categorias_iniciales.dart';
import '../../dominio/modelos.dart';
import '../componentes/avisos.dart';
import '../componentes/botones.dart';
import '../componentes/campo_texto.dart';
import '../componentes/chips.dart';
import '../componentes/didacticos.dart';
import '../componentes/movimiento_widgets.dart';
import '../componentes/tarjeta.dart';
import '../estado/proveedores.dart';

class AgregarMovimientoPantalla extends ConsumerStatefulWidget {
  const AgregarMovimientoPantalla({super.key, this.existente, this.metodoInicial});

  /// Si llega un movimiento, la pantalla funciona en modo "editar".
  final Movimiento? existente;

  /// Método de pago que viene ya elegido al abrir (por ejemplo Yape, desde el botón
  /// "Pagué con Yape" de Inicio). Si no se indica, empieza en efectivo.
  final MetodoPago? metodoInicial;

  @override
  ConsumerState<AgregarMovimientoPantalla> createState() => _AgregarState();
}

class _AgregarState extends ConsumerState<AgregarMovimientoPantalla> {
  late TipoMovimiento _tipo;
  late final TextEditingController _monto;
  late final TextEditingController _nota;
  String? _categoriaId;
  late DateTime _fecha;
  late MetodoPago _metodo;
  bool _tocoMonto = false;
  bool _guardando = false;

  /// True si es dinero pasado entre cuentas propias (no cuenta como gasto ni ingreso).
  late bool _entreMisCuentas;

  bool get _editando => widget.existente != null;

  /// True si se está revisando un movimiento que la app registró sola.
  bool get _revisando => widget.existente?.porRevisar ?? false;

  @override
  void initState() {
    super.initState();
    final e = widget.existente;
    _tipo = e?.tipo ?? TipoMovimiento.gasto;
    _monto = TextEditingController(text: e == null ? '' : centimosATextoEditable(e.montoCentimos));
    _nota = TextEditingController(text: e?.nota ?? '');
    _categoriaId = e?.categoriaId;
    _fecha = e?.fecha ?? DateTime.now();
    _metodo = e?.metodo ?? widget.metodoInicial ?? MetodoPago.efectivo;
    _entreMisCuentas = e?.entreMisCuentas ?? false;
  }

  @override
  void dispose() {
    _monto.dispose();
    _nota.dispose();
    super.dispose();
  }

  int? get _centimos => textoACentimos(_monto.text);

  /// Mensaje amable si el monto no es válido. Null si está bien.
  String? get _errorMonto {
    if (!_tocoMonto) return null;
    final valor = _centimos;
    if (_monto.text.trim().isEmpty) return 'Escribe cuánto fue. Por ejemplo: 12.50';
    if (valor == null) return 'Usa solo números. Por ejemplo: 12.50';
    if (valor <= 0) return 'Ingresa un monto mayor a 0';
    return null;
  }

  /// Si es "entre mis cuentas", la categoría no hace falta: se usa "Otros" si no se eligió.
  bool get _valido => (_centimos ?? 0) > 0 && (_categoriaId != null || _entreMisCuentas);

  Future<void> _elegirOtraFecha() async {
    final hoy = DateTime.now();
    final elegida = await showDatePicker(
      context: context,
      initialDate: _fecha.isAfter(hoy) ? hoy : _fecha,
      firstDate: DateTime(hoy.year - 5),
      lastDate: hoy,
      helpText: '¿Qué día fue?',
      cancelText: 'Cancelar',
      confirmText: 'Listo',
    );
    if (elegida != null) {
      setState(() => _fecha = DateTime(elegida.year, elegida.month, elegida.day, 12));
    }
  }

  Future<void> _guardar() async {
    final centimos = _centimos;
    final categoriaId = _categoriaId ?? (_entreMisCuentas ? idRespaldoPara(_tipo) : null);
    if (centimos == null || centimos <= 0 || categoriaId == null) return;
    FocusScope.of(context).unfocus();
    setState(() => _guardando = true);

    final e = widget.existente;
    final notifier = ref.read(movimientosProvider.notifier);
    try {
      if (e == null) {
        await notifier.guardar(
          Movimiento(
            id: 'm${DateTime.now().microsecondsSinceEpoch}',
            tipo: _tipo,
            montoCentimos: centimos,
            moneda: monedaDeLaApp,
            categoriaId: categoriaId,
            fecha: _fecha,
            metodo: _metodo,
            nota: _nota.text.trim(),
            banco: bancoDeMetodo(_metodo),
            origen: OrigenDato.manual,
            entreMisCuentas: _entreMisCuentas,
          ),
        );
      } else {
        await notifier.editar(
          e.copyWith(
            tipo: _tipo,
            montoCentimos: centimos,
            categoriaId: categoriaId,
            fecha: _fecha,
            metodo: _metodo,
            nota: _nota.text.trim(),
            entreMisCuentas: _entreMisCuentas,
            // Al guardar, la persona ya lo revisó: se quita la marca "por revisar".
            porRevisar: false,
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _guardando = false);
      mostrarAviso(
        context,
        'No se pudo guardar. Revisa que tu celular tenga espacio libre e inténtalo otra vez.',
        tipo: TipoAviso.error,
      );
      return;
    }
    if (!mounted) return;
    await mostrarCheckGuardado(context);
    if (!mounted) return;
    final mensaje = _editando
        ? '¡Cambios guardados!'
        : (_tipo == TipoMovimiento.gasto ? '¡Gasto guardado!' : '¡Ingreso guardado!');
    mostrarAviso(context, mensaje, tipo: TipoAviso.exito);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final textos = Theme.of(context).textTheme;
    final todas = ref.watch(categoriasProvider).asData?.value ?? const <Categoria>[];
    final categorias = todas.where((cat) => cat.tipo == _tipo).toList();
    final hoy = DateTime.now();
    final ayer = hoy.subtract(const Duration(days: 1));
    final esHoy = mismoDia(_fecha, hoy);
    final esAyer = mismoDia(_fecha, ayer);
    final esGasto = _tipo == TipoMovimiento.gasto;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: c.fondo,
        foregroundColor: c.texto,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(_editando ? 'Editar movimiento' : 'Agregar movimiento', style: textos.titleLarge),
      ),
      body: SafeArea(
        child: AnchoMaximo(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(Espacio.pantalla, Espacio.s, Espacio.pantalla, Espacio.xl),
                  children: [
                    const AyudaPrimeraVez(
                      seccion: 'agregar',
                      titulo: 'Anotar es fácil',
                      texto: 'Elige si fue un gasto o un ingreso, escribe el monto y toca una categoría. '
                          'Lo demás es opcional. Al final, toca "Guardar".',
                    ),
                    if (_revisando) ...[
                      const DatoDidactico(
                        'Este movimiento se registró solo. Revisa que esté bien, ponle su '
                        'categoría y toca "Guardar".',
                      ),
                      const SizedBox(height: Espacio.m),
                    ],
                    // --- Selector Gasto / Ingreso ---
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: c.borde,
                        borderRadius: BorderRadius.circular(Radios.boton),
                      ),
                      child: Row(
                        children: [
                          _OpcionTipo(
                            texto: 'Gasto',
                            icono: Icons.arrow_downward_rounded,
                            activo: esGasto,
                            alTocar: () => _cambiarTipo(TipoMovimiento.gasto),
                          ),
                          _OpcionTipo(
                            texto: 'Ingreso',
                            icono: Icons.arrow_upward_rounded,
                            activo: !esGasto,
                            alTocar: () => _cambiarTipo(TipoMovimiento.ingreso),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: Espacio.xl),
                    // --- Monto grande y centrado ---
                    Text(
                      esGasto ? '¿Cuánto gastaste?' : '¿Cuánto recibiste?',
                      style: textos.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(simboloMoneda(), style: textos.headlineMedium?.copyWith(color: c.textoSecundario)),
                        const SizedBox(width: Espacio.s),
                        IntrinsicWidth(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minWidth: 110),
                            child: Semantics(
                              label: 'Monto en ${simboloMoneda()}',
                              child: TextField(
                                controller: _monto,
                                autofocus: !_editando,
                                textAlign: TextAlign.center,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(RegExp(r'^\d{0,7}([.,]\d{0,2})?')),
                                ],
                                style: textos.displaySmall?.copyWith(
                                  color: esGasto ? c.gastoTexto : c.ingresoTexto,
                                  fontSize: 48,
                                ),
                                decoration: InputDecoration(
                                  border: InputBorder.none,
                                  hintText: '0.00',
                                  hintStyle: textos.displaySmall?.copyWith(color: c.decorativo, fontSize: 48),
                                ),
                                onChanged: (_) => setState(() => _tocoMonto = true),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (_errorMonto != null)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.error_outline, size: 18, color: c.gastoTexto),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(_errorMonto!, style: TextStyle(color: c.gastoTexto, fontSize: 14)),
                          ),
                        ],
                      ),
                    // --- ¿Es dinero entre mis cuentas? ---
                    const SizedBox(height: Espacio.m),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _entreMisCuentas,
                      onChanged: (valor) => setState(() => _entreMisCuentas = valor),
                      secondary: Icon(Icons.swap_horiz_rounded, color: c.textoSecundario),
                      title: Text('Es dinero entre mis cuentas', style: textos.titleSmall),
                      subtitle: Text(
                        'Por ejemplo, de tu banco a tu Yape. No cuenta como gasto ni como ingreso.',
                        style: textos.bodySmall,
                      ),
                    ),
                    // --- Categoría en cuadrícula ---
                    TituloSeccion(_entreMisCuentas ? 'Categoría (opcional)' : 'Categoría'),
                    GridView.count(
                      crossAxisCount: 4,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: Espacio.s,
                      crossAxisSpacing: Espacio.s,
                      childAspectRatio: 0.78,
                      children: [
                        for (final cat in categorias)
                          _BotonCategoria(
                            categoria: cat,
                            seleccionada: cat.id == _categoriaId,
                            alTocar: () => setState(() => _categoriaId = cat.id),
                          ),
                      ],
                    ),
                    // --- Fecha ---
                    const TituloSeccion('¿Cuándo fue?'),
                    Wrap(
                      spacing: Espacio.s,
                      runSpacing: Espacio.s,
                      children: [
                        ChipSeleccion(texto: 'Hoy', seleccionado: esHoy, alTocar: () => setState(() => _fecha = DateTime.now())),
                        ChipSeleccion(
                          texto: 'Ayer',
                          seleccionado: esAyer,
                          alTocar: () => setState(() => _fecha = DateTime(ayer.year, ayer.month, ayer.day, 12)),
                        ),
                        ChipSeleccion(
                          texto: esHoy || esAyer ? 'Otra fecha' : fechaLarga(_fecha),
                          seleccionado: !esHoy && !esAyer,
                          icono: Icons.calendar_today_outlined,
                          alTocar: _elegirOtraFecha,
                        ),
                      ],
                    ),
                    // --- Método de pago ---
                    TituloSeccion(esGasto ? '¿Cómo pagaste?' : '¿Cómo lo recibiste?'),
                    Wrap(
                      spacing: Espacio.s,
                      runSpacing: Espacio.s,
                      children: [
                        for (final metodo in MetodoPago.values)
                          ChipSeleccion(
                            texto: metodo.etiqueta,
                            icono: metodo.icono,
                            seleccionado: _metodo == metodo,
                            alTocar: () => setState(() => _metodo = metodo),
                          ),
                      ],
                    ),
                    // --- Nota y foto (opcionales) ---
                    const TituloSeccion('Nota (opcional)'),
                    CampoTexto(
                      controlador: _nota,
                      etiqueta: esGasto ? '¿En qué gastaste?' : '¿De dónde vino?',
                      pista: esGasto ? 'Ejemplo: almuerzo con amigos' : 'Ejemplo: pago del mes',
                      icono: Icons.edit_note_outlined,
                      maximoCaracteres: 80,
                      accionTeclado: TextInputAction.done,
                    ),
                    const SizedBox(height: Espacio.m),
                    BotonSecundario(
                      texto: 'Agregar foto del comprobante',
                      icono: Icons.photo_camera_outlined,
                      // PUNTO DE CONEXIÓN: en la Fase 1 aquí se abre la cámara o la galería.
                      alPresionar: () => mostrarAviso(
                        context,
                        'La foto del comprobante se activará en la Fase 1. Por ahora puedes guardar sin foto.',
                      ),
                    ),
                  ],
                ),
              ),
              // --- Botón Guardar, siempre visible abajo ---
              Padding(
                padding: const EdgeInsets.fromLTRB(Espacio.pantalla, Espacio.s, Espacio.pantalla, Espacio.l),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!_valido)
                      Padding(
                        padding: const EdgeInsets.only(bottom: Espacio.s),
                        child: Text(
                          _entreMisCuentas
                              ? 'Para guardar, escribe el monto.'
                              : 'Para guardar, escribe el monto y elige una categoría.',
                          style: textos.bodySmall,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    BotonPrincipal(
                      texto: _guardando ? 'Guardando…' : 'Guardar',
                      icono: Icons.check_rounded,
                      alPresionar: _valido && !_guardando ? _guardar : null,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _cambiarTipo(TipoMovimiento tipo) {
    if (tipo == _tipo) return;
    setState(() {
      _tipo = tipo;
      _categoriaId = null; // las categorías de gasto e ingreso son distintas
    });
  }
}

class _OpcionTipo extends StatelessWidget {
  const _OpcionTipo({required this.texto, required this.icono, required this.activo, required this.alTocar});
  final String texto;
  final IconData icono;
  final bool activo;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final color = activo ? c.sobrePrimario : c.texto;
    return Expanded(
      child: Semantics(
        button: true,
        selected: activo,
        label: texto,
        excludeSemantics: true,
        child: GestureDetector(
          onTap: alTocar,
          behavior: HitTestBehavior.opaque,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 48,
            decoration: BoxDecoration(
              color: activo ? c.primario : Colors.transparent,
              borderRadius: BorderRadius.circular(Radios.boton - 4),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icono, size: 20, color: color),
                const SizedBox(width: 6),
                Text(texto, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: color)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BotonCategoria extends StatelessWidget {
  const _BotonCategoria({required this.categoria, required this.seleccionada, required this.alTocar});
  final Categoria categoria;
  final bool seleccionada;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    return Semantics(
      button: true,
      selected: seleccionada,
      label: 'Categoría ${categoria.nombre}',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(Radios.campo),
        onTap: alTocar,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Radios.campo),
            border: Border.all(
              color: seleccionada ? c.primarioTexto : Colors.transparent,
              width: 2,
            ),
            color: seleccionada ? c.primario.withAlpha(22) : Colors.transparent,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  IconoCategoria(categoria: categoria, tamano: 46),
                  if (seleccionada)
                    Positioned(
                      right: -6,
                      top: -6,
                      child: Container(
                        decoration: BoxDecoration(color: c.primario, shape: BoxShape.circle),
                        padding: const EdgeInsets.all(2),
                        child: Icon(Icons.check_rounded, size: 14, color: c.sobrePrimario),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  categoria.nombre,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: seleccionada ? FontWeight.w800 : FontWeight.w600,
                    color: c.texto,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
