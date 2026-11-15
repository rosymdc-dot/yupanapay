// Qué hace: chip (pastilla) para elegir opciones y filtros, y una hoja inferior
//           para escoger una opción de una lista.
// Lenguaje: Dart (Flutter).
import 'package:flutter/material.dart';

import '../../core/tema/app_colores.dart';
import '../../core/tema/app_medidas.dart';

class ChipSeleccion extends StatelessWidget {
  const ChipSeleccion({
    super.key,
    required this.texto,
    required this.seleccionado,
    required this.alTocar,
    this.icono,
  });

  final String texto;
  final bool seleccionado;
  final VoidCallback alTocar;
  final IconData? icono;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final colorTexto = seleccionado ? c.sobrePrimario : c.texto;
    return Semantics(
      button: true,
      selected: seleccionado,
      label: texto,
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        constraints: const BoxConstraints(minHeight: Tamano.altoChip),
        decoration: BoxDecoration(
          color: seleccionado ? c.primario : c.superficie,
          borderRadius: BorderRadius.circular(Radios.chip),
          border: Border.all(color: seleccionado ? c.primario : c.borde, width: 1.5),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(Radios.chip),
            onTap: alTocar,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // El check acompaña al color: no se depende solo del color.
                  if (seleccionado) ...[
                    Icon(Icons.check_rounded, size: 18, color: colorTexto),
                    const SizedBox(width: 6),
                  ] else if (icono != null) ...[
                    Icon(icono, size: 18, color: colorTexto),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    texto,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: colorTexto),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Abre una hoja desde abajo para elegir una opción. Devuelve null si se cierra sin elegir.
Future<T?> elegirOpcion<T>(
  BuildContext context, {
  required String titulo,
  required List<(T, String, IconData?)> opciones,
}) {
  final c = context.colores;
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: c.superficie,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (contexto) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(contexto).size.height * 0.7),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.only(bottom: Espacio.l),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Espacio.xl, 0, Espacio.xl, Espacio.s),
              child: Text(titulo, style: Theme.of(contexto).textTheme.titleMedium),
            ),
            for (final (valor, texto, icono) in opciones)
              ListTile(
                leading: icono == null ? null : Icon(icono, color: c.texto),
                title: Text(texto),
                onTap: () => Navigator.of(contexto).pop(valor),
              ),
          ],
        ),
      ),
    ),
  );
}
