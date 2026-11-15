// Qué hace: tarjeta base (esquinas de 16 px, borde suave y sombra muy ligera) y
//           el marco que centra el contenido en pantallas grandes.
// Lenguaje: Dart (Flutter).
import 'package:flutter/material.dart';

import '../../core/tema/app_colores.dart';
import '../../core/tema/app_medidas.dart';

class Tarjeta extends StatelessWidget {
  const Tarjeta({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(Espacio.l),
    this.color,
    this.alTocar,
    this.etiquetaAccesible,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final VoidCallback? alTocar;
  final String? etiquetaAccesible;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final radio = BorderRadius.circular(Radios.tarjeta);
    final contenido = Padding(padding: padding, child: child);
    return Semantics(
      button: alTocar != null,
      label: etiquetaAccesible,
      child: Container(
        decoration: BoxDecoration(
          color: color ?? c.superficie,
          borderRadius: radio,
          border: color == null ? Border.all(color: c.borde) : null,
          boxShadow: [
            BoxShadow(color: Colors.black.withAlpha(10), blurRadius: 12, offset: const Offset(0, 4)),
          ],
        ),
        child: alTocar == null
            ? contenido
            : Material(
                color: Colors.transparent,
                child: InkWell(borderRadius: radio, onTap: alTocar, child: contenido),
              ),
      ),
    );
  }
}

/// Centra el contenido y limita su ancho en tablets o pantallas grandes.
class AnchoMaximo extends StatelessWidget {
  const AnchoMaximo({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: Tamano.anchoMaximo),
        child: child,
      ),
    );
  }
}

/// Título de sección con un botón opcional a la derecha.
class TituloSeccion extends StatelessWidget {
  const TituloSeccion(this.texto, {super.key, this.accion});
  final String texto;
  final Widget? accion;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: Espacio.xl, bottom: Espacio.s),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(texto, style: Theme.of(context).textTheme.titleMedium),
            ),
          ),
          if (accion != null) accion!,
        ],
      ),
    );
  }
}
