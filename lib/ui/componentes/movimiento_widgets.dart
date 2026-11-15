// Qué hace: ícono de categoría (con fondo suave) y la fila de un movimiento en las listas,
//           con sus marcas "Por revisar" y "Entre mis cuentas".
// Lenguaje: Dart (Flutter).
import 'package:flutter/material.dart';

import '../../core/tema/app_colores.dart';
import '../../core/tema/app_medidas.dart';
import '../../core/utilidades/formato.dart';
import '../../dominio/modelos.dart';

/// Textos de las dos marcas de un movimiento (se usan igual en toda la app).
const etiquetaPorRevisar = 'Por revisar';
const etiquetaEntreMisCuentas = 'Entre mis cuentas';

class IconoCategoria extends StatelessWidget {
  const IconoCategoria({super.key, required this.categoria, this.tamano = 48});
  final Categoria categoria;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    final oscuro = Theme.of(context).brightness == Brightness.dark;
    return ExcludeSemantics(
      child: Container(
        width: tamano,
        height: tamano,
        decoration: BoxDecoration(
          color: categoria.color.withAlpha(oscuro ? 70 : 44), // fondo suave
          borderRadius: BorderRadius.circular(tamano * 0.3),
        ),
        // Ícono en color de texto para que siempre se distinga bien.
        child: Icon(categoria.icono, color: context.colores.texto, size: tamano * 0.5),
      ),
    );
  }
}

/// Monto con signo, flecha y color: egreso en watermelon, ingreso en jungle-green.
class MontoMovimiento extends StatelessWidget {
  const MontoMovimiento({super.key, required this.movimiento, this.tamano = 16});
  final Movimiento movimiento;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    if (movimiento.entreMisCuentas) {
      // No es gasto ni ingreso: va en gris, sin signo y con flechas de ida y vuelta.
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.swap_horiz_rounded, size: tamano, color: c.textoSecundario),
          const SizedBox(width: 2),
          Text(
            formatoMonto(movimiento.montoCentimos),
            style: TextStyle(fontSize: tamano, fontWeight: FontWeight.w800, color: c.textoSecundario),
          ),
        ],
      );
    }
    final color = movimiento.esGasto ? c.gastoTexto : c.ingresoTexto;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          movimiento.esGasto ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
          size: tamano,
          color: color,
        ),
        const SizedBox(width: 2),
        Text(
          formatoMonto(
            movimiento.esGasto ? -movimiento.montoCentimos : movimiento.montoCentimos,
            conSigno: true,
          ),
          style: TextStyle(fontSize: tamano, fontWeight: FontWeight.w800, color: color),
        ),
      ],
    );
  }
}

class ItemMovimiento extends StatelessWidget {
  const ItemMovimiento({
    super.key,
    required this.movimiento,
    required this.categoria,
    this.alTocar,
    this.mostrarFecha = true,
  });

  final Movimiento movimiento;
  final Categoria categoria;
  final VoidCallback? alTocar;
  final bool mostrarFecha;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final titulo = movimiento.nota.isNotEmpty ? movimiento.nota : categoria.nombre;
    final cuando = mostrarFecha
        ? etiquetaDia(movimiento.fecha, DateTime.now())
        : horaCorta(movimiento.fecha);
    final detalle = '$cuando · ${movimiento.metodo.etiqueta}';
    final tipo = movimiento.entreMisCuentas
        ? 'Movimiento entre tus cuentas'
        : (movimiento.esGasto ? 'Gasto' : 'Ingreso');
    // Marcas que van antes del detalle: "Por revisar" y "Entre mis cuentas".
    final marcas = [
      if (movimiento.porRevisar) etiquetaPorRevisar,
      if (movimiento.entreMisCuentas) etiquetaEntreMisCuentas,
    ];
    return Semantics(
      button: alTocar != null,
      label: '$tipo de ${formatoMonto(movimiento.montoCentimos)}. '
          '$titulo. Categoría ${categoria.nombre}. ${[...marcas, detalle].join('. ')}',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(Radios.campo),
        onTap: alTocar,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Espacio.s, horizontal: Espacio.xs),
          child: Row(
            children: [
              IconoCategoria(categoria: categoria),
              const SizedBox(width: Espacio.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(titulo, style: textos.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text.rich(
                      TextSpan(
                        children: [
                          for (final marca in marcas)
                            TextSpan(
                              text: '$marca · ',
                              style: TextStyle(color: context.colores.primarioTexto, fontWeight: FontWeight.w800),
                            ),
                          TextSpan(text: detalle),
                        ],
                      ),
                      style: textos.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Espacio.s),
              // Un monto muy largo se achica en vez de salirse de la pantalla.
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 140),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: MontoMovimiento(movimiento: movimiento),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
