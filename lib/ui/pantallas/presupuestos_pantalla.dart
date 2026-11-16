// Qué hace: pantalla de PRESUPUESTOS. Un presupuesto es un límite de gasto al mes para una
//           categoría (por ejemplo, "Comida: S/ 300"). Muestra una barra que se va llenando
//           con lo gastado este mes y avisa al llegar al 80% y al pasar el 100%.
// Lenguaje: Dart (Flutter + Riverpod).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/tema/app_colores.dart';
import '../../core/tema/app_medidas.dart';
import '../../core/utilidades/formato.dart';
import '../../dominio/modelos.dart';
import '../../dominio/planes.dart';
import '../componentes/avisos.dart';
import '../componentes/botones.dart';
import '../componentes/chips.dart';
import '../componentes/didacticos.dart';
import '../componentes/planes_widgets.dart';
import '../componentes/tarjeta.dart';
import '../estado/proveedores.dart';
import '../estado/proveedores_planes.dart';

class PresupuestosPantalla extends ConsumerWidget {
  const PresupuestosPantalla({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Theme.of(context).textTheme;
    final presupuestos = ref.watch(presupuestosProvider);
    final movimientos = ref.watch(movimientosProvider).asData?.value ?? const <Movimiento>[];
    final categorias = ref.watch(categoriasProvider).asData?.value ?? const <Categoria>[];
    final hoy = DateTime.now();

    return Scaffold(
      appBar: AppBar(title: const Text('Presupuestos')),
      body: SafeArea(
        child: AnchoMaximo(
          child: presupuestos.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(Espacio.pantalla),
                child: Text('No pudimos leer tus presupuestos. Cierra y vuelve a abrir la app.', style: textos.bodyLarge),
              ),
            ),
            data: (lista) {
              final conPresupuesto = {for (final p in lista) p.categoriaId};
              // Solo se puede poner presupuesto a categorías de gasto que aún no tienen uno.
              final libres = categorias
                  .where((cat) => cat.tipo == TipoMovimiento.gasto && !conPresupuesto.contains(cat.id))
                  .toList();

              void abrirEditor({Presupuesto? existente}) => abrirHojaDeEdicion(
                    context,
                    _EditorPresupuesto(existente: existente, categorias: categorias, libres: libres),
                  );

              if (lista.isEmpty) {
                return ListView(
                  children: [
                    EstadoVacio(
                      icono: Icons.speed_outlined,
                      titulo: 'Todavía no tienes presupuestos',
                      mensaje: 'Un presupuesto es un límite que tú te pones: "este mes no quiero gastar más '
                          'de S/ 300 en comida". La app te muestra cuánto llevas y te avisa si te acercas.',
                      textoBoton: 'Crear mi primer presupuesto',
                      alPresionar: abrirEditor,
                    ),
                  ],
                );
              }
              // Se ordenan como las categorías, para que siempre salgan en el mismo orden.
              final ordenados = [
                for (final cat in categorias)
                  for (final p in lista)
                    if (p.categoriaId == cat.id) p,
              ];
              return ListView(
                padding: const EdgeInsets.fromLTRB(Espacio.pantalla, Espacio.m, Espacio.pantalla, Espacio.xxl),
                children: [
                  Text(
                    'Así van tus límites en ${nombreMes(hoy.month)}. Cada mes empiezan de cero.',
                    style: textos.bodyMedium?.copyWith(color: context.colores.textoSecundario),
                  ),
                  const SizedBox(height: Espacio.m),
                  for (final p in ordenados)
                    Padding(
                      padding: const EdgeInsets.only(bottom: Espacio.s),
                      child: _TarjetaPresupuesto(
                        categoria: categoriaPorId(categorias, p.categoriaId),
                        avance: avanceDePresupuesto(p, movimientos, hoy),
                        alTocar: () => abrirEditor(existente: p),
                      ),
                    ),
                  const SizedBox(height: Espacio.s),
                  if (libres.isNotEmpty)
                    BotonPrincipal(texto: 'Nuevo presupuesto', icono: Icons.add_rounded, alPresionar: abrirEditor),
                  const DatoDidactico(
                    'La barra se pone amarilla cuando ya gastaste el 80% de tu límite, y roja cuando lo pasaste.',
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

class _TarjetaPresupuesto extends StatelessWidget {
  const _TarjetaPresupuesto({required this.categoria, required this.avance, required this.alTocar});

  final Categoria categoria;
  final AvancePresupuesto avance;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final textos = Theme.of(context).textTheme;
    final (Color barra, Color colorTexto, IconData icono, String mensaje) = switch (avance.nivel) {
      NivelPresupuesto.bien => (
          c.ingreso,
          c.ingresoTexto,
          Icons.check_circle_outline,
          'Vas bien: te quedan ${formatoMonto(avance.restanteCentimos)}',
        ),
      NivelPresupuesto.cerca => (
          c.acento,
          c.texto,
          Icons.warning_amber_rounded,
          'Cuidado: solo te quedan ${formatoMonto(avance.restanteCentimos)}',
        ),
      NivelPresupuesto.pasado => (
          c.gasto,
          c.gastoTexto,
          Icons.error_outline,
          avance.restanteCentimos == 0
              ? 'Llegaste a tu límite'
              : 'Te pasaste por ${formatoMonto(-avance.restanteCentimos)}',
        ),
    };
    return Tarjeta(
      etiquetaAccesible: 'Editar el presupuesto de ${categoria.nombre}',
      alTocar: alTocar,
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
                    Text(categoria.nombre, style: textos.titleMedium),
                    Text(
                      '${formatoMonto(avance.gastadoCentimos)} de ${formatoMonto(avance.limiteCentimos)}',
                      style: textos.bodySmall,
                    ),
                  ],
                ),
              ),
              Text('${avance.porcentaje}%', style: textos.titleMedium),
            ],
          ),
          const SizedBox(height: Espacio.m),
          BarraDeAvance(
            proporcion: avance.proporcion,
            color: barra,
            descripcion: 'Gastaste el ${avance.porcentaje} por ciento de tu límite',
          ),
          const SizedBox(height: Espacio.s),
          Row(
            children: [
              Icon(icono, color: colorTexto, size: 20),
              const SizedBox(width: Espacio.xs),
              Expanded(
                child: Text(mensaje, style: TextStyle(color: colorTexto, fontSize: 15, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Formulario para crear un presupuesto o cambiar su límite.
class _EditorPresupuesto extends ConsumerStatefulWidget {
  const _EditorPresupuesto({required this.existente, required this.categorias, required this.libres});
  final Presupuesto? existente;
  final List<Categoria> categorias;

  /// Categorías de gasto que todavía no tienen presupuesto.
  final List<Categoria> libres;

  @override
  ConsumerState<_EditorPresupuesto> createState() => _EditorPresupuestoState();
}

class _EditorPresupuestoState extends ConsumerState<_EditorPresupuesto> {
  late final TextEditingController _limite;
  String? _categoriaId;
  String? _error;
  bool _trabajando = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existente;
    _limite = TextEditingController(text: e == null ? '' : centimosATextoEditable(e.limiteCentimos));
    _categoriaId = e?.categoriaId;
  }

  @override
  void dispose() {
    _limite.dispose();
    super.dispose();
  }

  Future<void> _elegirCategoria() async {
    final elegida = await elegirOpcion<String>(
      context,
      titulo: '¿A qué categoría le pones límite?',
      opciones: [for (final cat in widget.libres) (cat.id, cat.nombre, cat.icono)],
    );
    if (elegida != null) setState(() => _categoriaId = elegida);
  }

  Future<void> _guardar() async {
    final categoriaId = _categoriaId;
    final centimos = textoACentimos(_limite.text);
    final error = categoriaId == null
        ? 'Elige una categoría.'
        : (centimos == null || centimos <= 0)
            ? 'Escribe tu límite del mes, mayor que cero.'
            : null;
    setState(() => _error = error);
    if (error != null) return;
    setState(() => _trabajando = true);
    await ref
        .read(accionesPlanesProvider)
        .guardarPresupuesto(Presupuesto(categoriaId: categoriaId!, limiteCentimos: centimos!));
    if (!mounted) return;
    Navigator.of(context).pop();
    mostrarAviso(context, '¡Listo! Guardamos tu presupuesto.', tipo: TipoAviso.exito);
  }

  Future<void> _eliminar() async {
    final existente = widget.existente;
    if (existente == null) return;
    final nombre = categoriaPorId(widget.categorias, existente.categoriaId).nombre;
    final confirmado = await confirmarQuitar(
      context,
      titulo: '¿Eliminar el presupuesto de $nombre?',
      texto: 'Solo se quita el límite. Tus movimientos y la categoría no cambian.',
    );
    if (!confirmado || !mounted) return;
    setState(() => _trabajando = true);
    await ref.read(accionesPlanesProvider).eliminarPresupuesto(existente.categoriaId);
    if (!mounted) return;
    Navigator.of(context).pop();
    mostrarAviso(context, 'Quitamos el presupuesto de $nombre.', tipo: TipoAviso.exito);
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final esNuevo = widget.existente == null;
    final id = _categoriaId;
    final categoria = id == null ? null : categoriaPorId(widget.categorias, id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(esNuevo ? 'Nuevo presupuesto' : 'Editar presupuesto', style: textos.titleLarge),
        const SizedBox(height: Espacio.l),
        FilaDeEleccion(
          etiqueta: 'Categoría',
          valor: categoria?.nombre ?? 'Toca para elegir',
          icono: categoria?.icono ?? Icons.category_outlined,
          // La categoría solo se elige al crear; después se cambia el límite.
          alTocar: esNuevo ? _elegirCategoria : null,
        ),
        const SizedBox(height: Espacio.m),
        CampoMonto(controlador: _limite, etiqueta: 'Límite del mes', pista: 'Ejemplo: 300'),
        ErrorDeFormulario(_error),
        const SizedBox(height: Espacio.xl),
        BotonPrincipal(
          texto: esNuevo ? 'Guardar presupuesto' : 'Guardar cambios',
          icono: Icons.check_rounded,
          alPresionar: _trabajando ? null : _guardar,
        ),
        if (!esNuevo) ...[
          const SizedBox(height: Espacio.s),
          BotonSecundario(
            texto: 'Eliminar presupuesto',
            icono: Icons.delete_outline,
            alPresionar: _trabajando ? null : _eliminar,
          ),
        ],
      ],
    );
  }
}
