// Qué hace: "skeletons": bloques grises que laten mientras cargan los datos,
//           para que se entienda qué va a aparecer (en vez de solo un círculo girando).
// Lenguaje: Dart (Flutter).
import 'package:flutter/material.dart';

import '../../core/tema/app_colores.dart';
import '../../core/tema/app_medidas.dart';

class Esqueleto extends StatefulWidget {
  const Esqueleto({super.key, this.ancho = double.infinity, this.alto = 16, this.radio = 8});
  final double ancho;
  final double alto;
  final double radio;

  @override
  State<Esqueleto> createState() => _EsqueletoState();
}

class _EsqueletoState extends State<Esqueleto> with SingleTickerProviderStateMixin {
  late final AnimationController _control = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _control.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.45, end: 1).animate(_control),
      child: Container(
        width: widget.ancho,
        height: widget.alto,
        decoration: BoxDecoration(
          color: context.colores.borde,
          borderRadius: BorderRadius.circular(widget.radio),
        ),
      ),
    );
  }
}

/// Pantalla de carga genérica: una tarjeta grande y varias filas.
class PantallaCargando extends StatelessWidget {
  const PantallaCargando({super.key, this.filas = 5});
  final int filas;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Cargando tus datos',
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(Espacio.pantalla),
        children: [
          const Esqueleto(ancho: 180, alto: 26),
          const SizedBox(height: Espacio.l),
          const Esqueleto(alto: 150, radio: Radios.tarjeta),
          const SizedBox(height: Espacio.xl),
          for (var i = 0; i < filas; i++) ...[
            const Row(
              children: [
                Esqueleto(ancho: 48, alto: 48, radio: 14),
                SizedBox(width: Espacio.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Esqueleto(ancho: 150),
                      SizedBox(height: 8),
                      Esqueleto(ancho: 90, alto: 12),
                    ],
                  ),
                ),
                Esqueleto(ancho: 70),
              ],
            ),
            const SizedBox(height: Espacio.l),
          ],
        ],
      ),
    );
  }
}
