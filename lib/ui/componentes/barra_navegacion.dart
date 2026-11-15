// Qué hace: barra inferior fija (estilo Yape) con Inicio, Historial, el botón central
//           "+" para agregar un movimiento, Estadísticas y Ajustes.
// Lenguaje: Dart (Flutter).
import 'package:flutter/material.dart';

import '../../core/tema/app_colores.dart';
import 'botones.dart';

class BarraNavegacion extends StatelessWidget {
  const BarraNavegacion({
    super.key,
    required this.indice,
    required this.alCambiar,
    required this.alAgregar,
  });

  final int indice;
  final ValueChanged<int> alCambiar;
  final VoidCallback alAgregar;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    return Container(
      decoration: BoxDecoration(
        color: c.fondo,
        border: Border(top: BorderSide(color: c.borde)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            children: [
              _Item(0, Icons.home_outlined, Icons.home_rounded, 'Inicio', indice, alCambiar),
              _Item(1, Icons.receipt_long_outlined, Icons.receipt_long_rounded, 'Historial', indice, alCambiar),
              Expanded(
                child: Center(
                  child: Semantics(
                    button: true,
                    label: 'Agregar un gasto o un ingreso',
                    excludeSemantics: true,
                    child: PresionAnimada(
                      child: Material(
                        color: c.primario,
                        shape: const CircleBorder(),
                        elevation: 3,
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: alAgregar,
                          child: SizedBox(
                            width: 58,
                            height: 58,
                            child: Icon(Icons.add_rounded, color: c.sobrePrimario, size: 34),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              _Item(2, Icons.pie_chart_outline_rounded, Icons.pie_chart_rounded, 'Estadísticas', indice, alCambiar),
              _Item(3, Icons.settings_outlined, Icons.settings_rounded, 'Ajustes', indice, alCambiar),
            ],
          ),
        ),
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item(this.posicion, this.icono, this.iconoActivo, this.texto, this.indiceActual, this.alCambiar);

  final int posicion;
  final IconData icono;
  final IconData iconoActivo;
  final String texto;
  final int indiceActual;
  final ValueChanged<int> alCambiar;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final activo = posicion == indiceActual;
    final color = activo ? c.primarioTexto : c.textoSecundario;
    return Expanded(
      child: Semantics(
        button: true,
        selected: activo,
        label: texto,
        excludeSemantics: true,
        child: InkWell(
          onTap: () => alCambiar(posicion),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // La rayita de arriba marca la pestaña activa (no solo el color).
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: activo ? 24 : 0,
                height: 3,
                margin: const EdgeInsets.only(bottom: 4),
                decoration: BoxDecoration(color: c.primarioTexto, borderRadius: BorderRadius.circular(2)),
              ),
              Icon(activo ? iconoActivo : icono, color: color, size: 26),
              const SizedBox(height: 2),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    texto,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: activo ? FontWeight.w800 : FontWeight.w600,
                      color: color,
                    ),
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
