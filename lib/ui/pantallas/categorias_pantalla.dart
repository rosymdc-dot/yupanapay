// Qué hace: pantalla de CATEGORÍAS (se abre desde Ajustes). Muestra las categorías de
//           gastos y de ingresos, y permite crear una nueva, cambiarle el nombre, el ícono
//           y el color, o eliminarla (sus movimientos pasan a "Otros", no se borran).
// Lenguaje: Dart (Flutter + Riverpod).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/tema/app_colores.dart';
import '../../core/tema/app_medidas.dart';
import '../../datos/catalogo_iconos.dart';
import '../../datos/categorias_iniciales.dart';
import '../../dominio/modelos.dart';
import '../componentes/avisos.dart';
import '../componentes/botones.dart';
import '../componentes/campo_texto.dart';
import '../componentes/chips.dart';
import '../componentes/didacticos.dart';
import '../componentes/tarjeta.dart';
import '../estado/proveedores.dart';

class CategoriasPantalla extends ConsumerStatefulWidget {
  const CategoriasPantalla({super.key});

  @override
  ConsumerState<CategoriasPantalla> createState() => _CategoriasState();
}

class _CategoriasState extends ConsumerState<CategoriasPantalla> {
  TipoMovimiento _tipo = TipoMovimiento.gasto;

  Future<void> _abrirEditor(List<Categoria> todas, {Categoria? existente}) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (contexto) => _EditorCategoria(tipo: _tipo, existente: existente, todas: todas),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final textos = Theme.of(context).textTheme;
    final categorias = ref.watch(categoriasProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Categorías')),
      body: SafeArea(
        child: AnchoMaximo(
          child: categorias.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(Espacio.pantalla),
                child: Text('No pudimos leer tus categorías. Cierra y vuelve a abrir la app.', style: textos.bodyLarge),
              ),
            ),
            data: (todas) {
              final delTipo = todas.where((cat) => cat.tipo == _tipo).toList();
              final esGasto = _tipo == TipoMovimiento.gasto;
              return ListView(
                padding: const EdgeInsets.fromLTRB(Espacio.pantalla, Espacio.m, Espacio.pantalla, Espacio.xxl),
                children: [
                  Text(
                    'Las categorías sirven para saber en qué se va (o de dónde viene) tu dinero. '
                    'Toca una para cambiarla.',
                    style: textos.bodyMedium?.copyWith(color: c.textoSecundario),
                  ),
                  const SizedBox(height: Espacio.m),
                  Row(
                    children: [
                      ChipSeleccion(
                        texto: 'Gastos',
                        icono: Icons.arrow_downward_rounded,
                        seleccionado: esGasto,
                        alTocar: () => setState(() => _tipo = TipoMovimiento.gasto),
                      ),
                      const SizedBox(width: Espacio.s),
                      ChipSeleccion(
                        texto: 'Ingresos',
                        icono: Icons.arrow_upward_rounded,
                        seleccionado: !esGasto,
                        alTocar: () => setState(() => _tipo = TipoMovimiento.ingreso),
                      ),
                    ],
                  ),
                  const SizedBox(height: Espacio.m),
                  for (final categoria in delTipo)
                    Padding(
                      padding: const EdgeInsets.only(bottom: Espacio.s),
                      child: Tarjeta(
                        padding: const EdgeInsets.symmetric(horizontal: Espacio.l, vertical: Espacio.m),
                        etiquetaAccesible: 'Editar la categoría ${categoria.nombre}',
                        alTocar: () => _abrirEditor(todas, existente: categoria),
                        child: Row(
                          children: [
                            _CirculoCategoria(icono: categoria.icono, color: categoria.color),
                            const SizedBox(width: Espacio.m),
                            Expanded(child: Text(categoria.nombre, style: textos.titleMedium)),
                            Icon(Icons.edit_outlined, color: c.textoSecundario),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: Espacio.s),
                  BotonPrincipal(
                    texto: esGasto ? 'Nueva categoría de gasto' : 'Nueva categoría de ingreso',
                    icono: Icons.add_rounded,
                    alPresionar: () => _abrirEditor(todas),
                  ),
                  const SizedBox(height: Espacio.l),
                  const DatoDidactico(
                    'Si eliminas una categoría, sus movimientos no se borran: pasan a "Otros".',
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

/// Círculo de color con el ícono de la categoría.
class _CirculoCategoria extends StatelessWidget {
  const _CirculoCategoria({required this.icono, required this.color, this.tamano = 44});
  final IconData icono;
  final Color color;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: tamano,
      height: tamano,
      decoration: BoxDecoration(color: color.withValues(alpha: 0.18), shape: BoxShape.circle),
      child: Icon(icono, color: color, size: tamano * 0.55),
    );
  }
}

/// Hoja inferior para crear o editar una categoría.
class _EditorCategoria extends ConsumerStatefulWidget {
  const _EditorCategoria({required this.tipo, required this.existente, required this.todas});

  final TipoMovimiento tipo;
  final Categoria? existente;
  final List<Categoria> todas;

  @override
  ConsumerState<_EditorCategoria> createState() => _EditorCategoriaState();
}

class _EditorCategoriaState extends ConsumerState<_EditorCategoria> {
  late final TextEditingController _nombre;
  late IconData _icono;
  late Color _color;
  String? _error;
  bool _trabajando = false;

  bool get _esNueva => widget.existente == null;

  @override
  void initState() {
    super.initState();
    final existente = widget.existente;
    _nombre = TextEditingController(text: existente?.nombre ?? '');
    _icono = existente?.icono ?? catalogoIconos.values.first;
    _color = existente?.color ?? coloresDeCategoria.first;
  }

  @override
  void dispose() {
    _nombre.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    final existente = widget.existente;
    final otras = widget.todas.where((c) => c.tipo == widget.tipo && c.id != existente?.id);
    final error = validarNombreCategoria(_nombre.text, otras);
    setState(() => _error = error);
    if (error != null) return;

    setState(() => _trabajando = true);
    final categoria = Categoria(
      id: existente?.id ?? 'cat_${DateTime.now().microsecondsSinceEpoch}',
      nombre: _nombre.text.trim(),
      icono: _icono,
      color: _color,
      tipo: widget.tipo,
    );
    await ref.read(accionesCategoriasProvider).guardar(categoria);
    if (!mounted) return;
    Navigator.of(context).pop();
    mostrarAviso(
      context,
      _esNueva ? '¡Listo! Creaste la categoría ${categoria.nombre}.' : '¡Listo! Guardamos los cambios.',
      tipo: TipoAviso.exito,
    );
  }

  Future<void> _eliminar() async {
    final existente = widget.existente;
    if (existente == null) return;
    final c = context.colores;
    // Se leen los movimientos (esperando si aún no cargaron) para contar cuántos usa.
    final movimientos = await ref.read(movimientosProvider.future);
    if (!mounted) return;
    final usados = movimientos.where((m) => m.categoriaId == existente.id).length;
    final respaldoId = idRespaldoPara(existente.tipo);
    final respaldo = categoriaPorId(widget.todas, respaldoId).nombre;

    final confirmado = await showDialog<bool>(
      context: context,
      builder: (contexto) => AlertDialog(
        icon: Icon(Icons.delete_outline, color: c.gastoTexto, size: 32),
        title: Text('¿Eliminar "${existente.nombre}"?'),
        content: Text(
          usados == 0
              ? 'Esta categoría no tiene movimientos. Solo dejará de aparecer en la lista.'
              : usados == 1
                  ? 'Tiene 1 movimiento. No se borra: pasará a la categoría "$respaldo".'
                  : 'Tiene $usados movimientos. No se borran: pasarán a la categoría "$respaldo".',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(contexto).pop(false), child: const Text('No, conservar')),
          TextButton(
            onPressed: () => Navigator.of(contexto).pop(true),
            child: Text('Sí, eliminar', style: TextStyle(color: c.gastoTexto)),
          ),
        ],
      ),
    );
    if (confirmado != true || !mounted) return;

    setState(() => _trabajando = true);
    await ref.read(accionesCategoriasProvider).eliminar(existente.id, moverA: respaldoId);
    if (!mounted) return;
    Navigator.of(context).pop();
    mostrarAviso(context, 'Categoría ${existente.nombre} eliminada.', tipo: TipoAviso.exito);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final textos = Theme.of(context).textTheme;
    final existente = widget.existente;
    final sePuedeEliminar = existente != null && !esCategoriaDeRespaldo(existente.id);
    final tecladoAlto = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: tecladoAlto),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Espacio.pantalla, 0, Espacio.pantalla, Espacio.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                _CirculoCategoria(icono: _icono, color: _color, tamano: 52),
                const SizedBox(width: Espacio.m),
                Expanded(
                  child: Text(
                    _esNueva
                        ? (widget.tipo == TipoMovimiento.gasto ? 'Nueva categoría de gasto' : 'Nueva categoría de ingreso')
                        : 'Editar categoría',
                    style: textos.titleLarge,
                  ),
                ),
              ],
            ),
            const SizedBox(height: Espacio.l),
            CampoTexto(
              controlador: _nombre,
              etiqueta: 'Nombre',
              pista: 'Ejemplo: Mascotas',
              icono: Icons.label_outline,
              maximoCaracteres: largoMaximoNombreCategoria,
              error: _error,
            ),
            const SizedBox(height: Espacio.l),
            Text('Ícono', style: textos.labelLarge),
            const SizedBox(height: Espacio.s),
            Wrap(
              spacing: Espacio.s,
              runSpacing: Espacio.s,
              children: [
                for (final entrada in catalogoIconos.entries)
                  _Opcion(
                    etiqueta: 'Ícono ${entrada.key}',
                    seleccionada: entrada.value == _icono,
                    alTocar: () => setState(() => _icono = entrada.value),
                    child: Icon(entrada.value, color: entrada.value == _icono ? _color : c.texto),
                  ),
              ],
            ),
            const SizedBox(height: Espacio.l),
            Text('Color', style: textos.labelLarge),
            const SizedBox(height: Espacio.s),
            Wrap(
              spacing: Espacio.s,
              runSpacing: Espacio.s,
              children: [
                for (var i = 0; i < coloresDeCategoria.length; i++)
                  _Opcion(
                    etiqueta: 'Color ${i + 1}',
                    seleccionada: coloresDeCategoria[i].toARGB32() == _color.toARGB32(),
                    alTocar: () => setState(() => _color = coloresDeCategoria[i]),
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(color: coloresDeCategoria[i], shape: BoxShape.circle),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: Espacio.xl),
            BotonPrincipal(
              texto: _esNueva ? 'Crear categoría' : 'Guardar cambios',
              icono: Icons.check_rounded,
              alPresionar: _trabajando ? null : _guardar,
            ),
            if (sePuedeEliminar) ...[
              const SizedBox(height: Espacio.s),
              BotonSecundario(
                texto: 'Eliminar categoría',
                icono: Icons.delete_outline,
                alPresionar: _trabajando ? null : _eliminar,
              ),
            ],
            if (existente != null && !sePuedeEliminar) ...[
              const SizedBox(height: Espacio.m),
              Text(
                'Esta categoría no se puede eliminar: recibe los movimientos de las categorías que elimines.',
                style: textos.bodySmall?.copyWith(color: c.textoSecundario),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Un cuadrito para elegir (un ícono o un color). El elegido se marca con un borde.
class _Opcion extends StatelessWidget {
  const _Opcion({required this.etiqueta, required this.seleccionada, required this.alTocar, required this.child});

  final String etiqueta;
  final bool seleccionada;
  final VoidCallback alTocar;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    return Semantics(
      button: true,
      selected: seleccionada,
      label: etiqueta,
      excludeSemantics: true,
      child: InkWell(
        onTap: alTocar,
        borderRadius: BorderRadius.circular(Radios.campo),
        child: Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Radios.campo),
            border: Border.all(color: seleccionada ? c.primarioTexto : c.borde, width: seleccionada ? 2.5 : 1.5),
          ),
          child: child,
        ),
      ),
    );
  }
}
