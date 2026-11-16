// Qué hace: pantalla de METAS DE AHORRO. Cada meta dice para qué se quiere ahorrar, cuánto
//           y (si se quiere) para cuándo. Muestra una barra con lo que se lleva juntado y
//           calcula cuánto apartar cada mes para llegar a tiempo.
// Lenguaje: Dart (Flutter + Riverpod).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/tema/app_colores.dart';
import '../../core/tema/app_medidas.dart';
import '../../core/utilidades/formato.dart';
import '../../dominio/planes.dart';
import '../componentes/avisos.dart';
import '../componentes/botones.dart';
import '../componentes/campo_texto.dart';
import '../componentes/didacticos.dart';
import '../componentes/planes_widgets.dart';
import '../componentes/tarjeta.dart';
import '../estado/proveedores_planes.dart';

/// "30 de junio de 2027"
String _fechaConAnio(DateTime f) => '${f.day} de ${nombreMes(f.month)} de ${f.year}';

class MetasPantalla extends ConsumerWidget {
  const MetasPantalla({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Theme.of(context).textTheme;
    final metas = ref.watch(metasProvider);
    final hoy = DateTime.now();

    void abrirEditor([MetaDeAhorro? existente]) => abrirHojaDeEdicion(context, _EditorMeta(existente: existente));

    return Scaffold(
      appBar: AppBar(title: const Text('Metas de ahorro')),
      body: SafeArea(
        child: AnchoMaximo(
          child: metas.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(Espacio.pantalla),
                child: Text('No pudimos leer tus metas. Cierra y vuelve a abrir la app.', style: textos.bodyLarge),
              ),
            ),
            data: (lista) {
              if (lista.isEmpty) {
                return ListView(
                  children: [
                    EstadoVacio(
                      icono: Icons.flag_outlined,
                      titulo: 'Todavía no tienes metas',
                      mensaje: 'Elige para qué quieres ahorrar (un viaje, un celular, una emergencia), '
                          'cuánto y para cuándo. Te diremos cuánto apartar cada mes.',
                      textoBoton: 'Crear mi primera meta',
                      alPresionar: abrirEditor,
                    ),
                  ],
                );
              }
              return ListView(
                padding: const EdgeInsets.fromLTRB(Espacio.pantalla, Espacio.m, Espacio.pantalla, Espacio.xxl),
                children: [
                  for (final meta in lista)
                    Padding(
                      padding: const EdgeInsets.only(bottom: Espacio.s),
                      child: _TarjetaMeta(meta: meta, hoy: hoy, alEditar: () => abrirEditor(meta)),
                    ),
                  const SizedBox(height: Espacio.s),
                  BotonPrincipal(texto: 'Nueva meta', icono: Icons.add_rounded, alPresionar: abrirEditor),
                  const DatoDidactico(
                    'Cada vez que guardes dinero para una meta, toca "Sumar ahorro" y escribe cuánto. '
                    'Aquí solo llevas la cuenta: la app no mueve tu dinero.',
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

class _TarjetaMeta extends ConsumerWidget {
  const _TarjetaMeta({required this.meta, required this.hoy, required this.alEditar});

  final MetaDeAhorro meta;
  final DateTime hoy;
  final VoidCallback alEditar;

  Future<void> _sumarAhorro(BuildContext context, WidgetRef ref) async {
    final centimos = await showDialog<int>(context: context, builder: (contexto) => _DialogoSumar(meta: meta));
    if (centimos == null || centimos <= 0) return;
    final nueva = meta.conAhorrado(meta.ahorradoCentimos + centimos);
    await ref.read(accionesPlanesProvider).guardarMeta(nueva);
    if (!context.mounted) return;
    mostrarAviso(
      context,
      nueva.cumplida
          ? '¡Lo lograste! Cumpliste tu meta ${meta.nombre}.'
          : 'Sumaste ${formatoMonto(centimos)} a ${meta.nombre}.',
      tipo: TipoAviso.exito,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colores;
    final textos = Theme.of(context).textTheme;
    final porcentaje = (meta.proporcion * 100).floor();
    final limite = meta.fechaLimite;
    final cuota = apartarPorMes(meta, hoy);

    final String mensaje;
    if (meta.cumplida) {
      mensaje = '¡Meta cumplida! 🎉';
    } else if (metaAtrasada(meta, hoy)) {
      mensaje = 'La fecha ya pasó y te faltan ${formatoMonto(meta.faltaCentimos)}. '
          'Puedes cambiar la fecha tocando el lápiz.';
    } else if (cuota != null && limite != null) {
      mensaje = 'Te faltan ${formatoMonto(meta.faltaCentimos)}. Para llegar el ${_fechaConAnio(limite)}, '
          'aparta ${formatoMonto(cuota)} cada mes.';
    } else {
      mensaje = 'Te faltan ${formatoMonto(meta.faltaCentimos)}.';
    }

    return Tarjeta(
      padding: const EdgeInsets.fromLTRB(Espacio.l, Espacio.m, Espacio.s, Espacio.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CirculoIcono(icono: meta.cumplida ? Icons.emoji_events_outlined : Icons.flag_outlined, color: c.ahorroTexto),
              const SizedBox(width: Espacio.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(meta.nombre, style: textos.titleMedium),
                    Text(
                      '${formatoMonto(meta.ahorradoCentimos)} de ${formatoMonto(meta.objetivoCentimos)}',
                      style: textos.bodySmall,
                    ),
                  ],
                ),
              ),
              Text('$porcentaje%', style: textos.titleMedium),
              IconButton(
                tooltip: 'Editar ${meta.nombre}',
                onPressed: alEditar,
                icon: Icon(Icons.edit_outlined, color: c.textoSecundario),
              ),
            ],
          ),
          const SizedBox(height: Espacio.m),
          Padding(
            padding: const EdgeInsets.only(right: Espacio.s),
            child: BarraDeAvance(
              proporcion: meta.proporcion,
              color: c.ahorro,
              descripcion: 'Llevas el $porcentaje por ciento de tu meta',
            ),
          ),
          const SizedBox(height: Espacio.s),
          Padding(
            padding: const EdgeInsets.only(right: Espacio.s),
            child: Text(mensaje, style: textos.bodyMedium),
          ),
          if (!meta.cumplida)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => _sumarAhorro(context, ref),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Sumar ahorro'),
              ),
            ),
        ],
      ),
    );
  }
}

/// Ventanita para escribir cuánto se acaba de guardar para una meta.
class _DialogoSumar extends StatefulWidget {
  const _DialogoSumar({required this.meta});
  final MetaDeAhorro meta;

  @override
  State<_DialogoSumar> createState() => _DialogoSumarState();
}

class _DialogoSumarState extends State<_DialogoSumar> {
  final _monto = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _monto.dispose();
    super.dispose();
  }

  void _aceptar() {
    final centimos = textoACentimos(_monto.text);
    if (centimos == null || centimos <= 0) {
      setState(() => _error = 'Escribe un monto mayor que cero.');
      return;
    }
    Navigator.of(context).pop(centimos);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('¿Cuánto guardaste para ${widget.meta.nombre}?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CampoMonto(controlador: _monto, etiqueta: 'Monto', pista: 'Ejemplo: 50'),
          ErrorDeFormulario(_error),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancelar')),
        TextButton(onPressed: _aceptar, child: const Text('Sumar')),
      ],
    );
  }
}

/// Formulario para crear o editar una meta.
class _EditorMeta extends ConsumerStatefulWidget {
  const _EditorMeta({required this.existente});
  final MetaDeAhorro? existente;

  @override
  ConsumerState<_EditorMeta> createState() => _EditorMetaState();
}

class _EditorMetaState extends ConsumerState<_EditorMeta> {
  late final TextEditingController _nombre;
  late final TextEditingController _objetivo;
  late final TextEditingController _ahorrado;
  DateTime? _fecha;
  String? _error;
  bool _trabajando = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existente;
    _nombre = TextEditingController(text: e?.nombre ?? '');
    _objetivo = TextEditingController(text: e == null ? '' : centimosATextoEditable(e.objetivoCentimos));
    _ahorrado = TextEditingController(
      text: e == null || e.ahorradoCentimos == 0 ? '' : centimosATextoEditable(e.ahorradoCentimos),
    );
    _fecha = e?.fechaLimite;
  }

  @override
  void dispose() {
    _nombre.dispose();
    _objetivo.dispose();
    _ahorrado.dispose();
    super.dispose();
  }

  Future<void> _elegirFecha() async {
    final hoy = DateTime.now();
    final actual = _fecha;
    final elegida = await showDatePicker(
      context: context,
      initialDate: actual != null && actual.isAfter(hoy) ? actual : DateTime(hoy.year, hoy.month + 6, hoy.day),
      firstDate: hoy,
      lastDate: DateTime(hoy.year + 20),
      helpText: '¿Para cuándo la quieres?',
      cancelText: 'Cancelar',
      confirmText: 'Listo',
    );
    if (elegida != null) setState(() => _fecha = elegida);
  }

  Future<void> _guardar() async {
    final objetivo = textoACentimos(_objetivo.text);
    final ahorrado = _ahorrado.text.trim().isEmpty ? 0 : textoACentimos(_ahorrado.text);
    final error = validarMeta(nombre: _nombre.text, objetivoCentimos: objetivo, ahorradoCentimos: ahorrado);
    setState(() => _error = error);
    if (error != null) return;
    setState(() => _trabajando = true);
    final existente = widget.existente;
    final meta = MetaDeAhorro(
      id: existente?.id ?? 'meta${DateTime.now().microsecondsSinceEpoch}',
      nombre: _nombre.text.trim(),
      objetivoCentimos: objetivo!,
      ahorradoCentimos: ahorrado!,
      fechaLimite: _fecha,
      creadaEn: existente?.creadaEn ?? DateTime.now(),
    );
    await ref.read(accionesPlanesProvider).guardarMeta(meta);
    if (!mounted) return;
    Navigator.of(context).pop();
    mostrarAviso(context, '¡Listo! Guardamos tu meta ${meta.nombre}.', tipo: TipoAviso.exito);
  }

  Future<void> _eliminar() async {
    final existente = widget.existente;
    if (existente == null) return;
    final confirmado = await confirmarQuitar(
      context,
      titulo: '¿Eliminar la meta "${existente.nombre}"?',
      texto: 'Se borra la meta y la cuenta de lo que llevabas juntado. Tus movimientos no cambian.',
    );
    if (!confirmado || !mounted) return;
    setState(() => _trabajando = true);
    await ref.read(accionesPlanesProvider).eliminarMeta(existente.id);
    if (!mounted) return;
    Navigator.of(context).pop();
    mostrarAviso(context, 'Eliminamos la meta ${existente.nombre}.', tipo: TipoAviso.exito);
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final esNueva = widget.existente == null;
    final fecha = _fecha;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(esNueva ? 'Nueva meta' : 'Editar meta', style: textos.titleLarge),
        const SizedBox(height: Espacio.l),
        CampoTexto(
          controlador: _nombre,
          etiqueta: '¿Para qué quieres ahorrar?',
          pista: 'Ejemplo: Viaje a Cusco',
          icono: Icons.flag_outlined,
          maximoCaracteres: 30,
        ),
        const SizedBox(height: Espacio.m),
        CampoMonto(controlador: _objetivo, etiqueta: 'Cuánto quieres juntar', pista: 'Ejemplo: 1000'),
        const SizedBox(height: Espacio.m),
        CampoMonto(controlador: _ahorrado, etiqueta: 'Cuánto ya tienes', pista: 'Si aún nada, déjalo vacío'),
        const SizedBox(height: Espacio.m),
        FilaDeEleccion(
          etiqueta: 'Para cuándo (opcional)',
          valor: fecha == null ? 'Sin fecha' : _fechaConAnio(fecha),
          icono: Icons.event_outlined,
          alTocar: _elegirFecha,
        ),
        if (fecha != null)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(onPressed: () => setState(() => _fecha = null), child: const Text('Quitar la fecha')),
          ),
        ErrorDeFormulario(_error),
        const SizedBox(height: Espacio.xl),
        BotonPrincipal(
          texto: esNueva ? 'Guardar meta' : 'Guardar cambios',
          icono: Icons.check_rounded,
          alPresionar: _trabajando ? null : _guardar,
        ),
        if (!esNueva) ...[
          const SizedBox(height: Espacio.s),
          BotonSecundario(
            texto: 'Eliminar meta',
            icono: Icons.delete_outline,
            alPresionar: _trabajando ? null : _eliminar,
          ),
        ],
      ],
    );
  }
}
