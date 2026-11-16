// Qué hace: piezas que comparten las pantallas de Gastos fijos, Presupuestos y Metas: el
//           campo para escribir un monto, la barra que se va llenando, el círculo con ícono,
//           la fila para elegir una opción y la pregunta antes de eliminar.
// Lenguaje: Dart (Flutter).
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/tema/app_colores.dart';
import '../../core/tema/app_medidas.dart';
import '../../core/utilidades/formato.dart';
import 'campo_texto.dart';

/// Campo para escribir dinero: solo deja números, con hasta dos decimales.
class CampoMonto extends StatelessWidget {
  const CampoMonto({super.key, required this.controlador, required this.etiqueta, this.pista});

  final TextEditingController controlador;
  final String etiqueta;
  final String? pista;

  @override
  Widget build(BuildContext context) {
    return CampoTexto(
      controlador: controlador,
      etiqueta: '$etiqueta (${simboloMoneda()})',
      pista: pista ?? 'Ejemplo: 80.00',
      icono: Icons.payments_outlined,
      teclado: const TextInputType.numberWithOptions(decimal: true),
      formatos: [FilteringTextInputFormatter.allow(RegExp(r'^\d{0,7}([.,]\d{0,2})?'))],
    );
  }
}

/// Barra horizontal que se llena de 0 a 1.
class BarraDeAvance extends StatelessWidget {
  const BarraDeAvance({super.key, required this.proporcion, required this.color, required this.descripcion});

  final double proporcion;
  final Color color;

  /// Lo que lee el lector de pantalla (por ejemplo "40 por ciento").
  final String descripcion;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: descripcion,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: LinearProgressIndicator(
          value: proporcion,
          minHeight: 12,
          color: color,
          backgroundColor: context.colores.borde,
        ),
      ),
    );
  }
}

/// Círculo de color suave con un ícono dentro.
class CirculoIcono extends StatelessWidget {
  const CirculoIcono({super.key, required this.icono, required this.color, this.tamano = 44});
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

/// Fila con borde que muestra una elección ("Categoría: Comida") y se toca para cambiarla.
class FilaDeEleccion extends StatelessWidget {
  const FilaDeEleccion({
    super.key,
    required this.etiqueta,
    required this.valor,
    required this.icono,
    required this.alTocar,
  });

  final String etiqueta;
  final String valor;
  final IconData icono;
  final VoidCallback? alTocar;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final textos = Theme.of(context).textTheme;
    final radio = BorderRadius.circular(Radios.campo);
    return Semantics(
      button: alTocar != null,
      label: '$etiqueta: $valor',
      excludeSemantics: true,
      child: InkWell(
        onTap: alTocar,
        borderRadius: radio,
        child: Container(
          constraints: const BoxConstraints(minHeight: Tamano.altoBoton),
          padding: const EdgeInsets.symmetric(horizontal: Espacio.l, vertical: Espacio.m),
          decoration: BoxDecoration(borderRadius: radio, border: Border.all(color: c.borde, width: 1.5)),
          child: Row(
            children: [
              Icon(icono, color: c.decorativo),
              const SizedBox(width: Espacio.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(etiqueta, style: textos.bodySmall),
                    Text(valor, style: textos.titleSmall),
                  ],
                ),
              ),
              if (alTocar != null) Icon(Icons.expand_more_rounded, color: c.textoSecundario),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pregunta antes de eliminar algo. Devuelve true solo si la persona confirma.
Future<bool> confirmarQuitar(BuildContext context, {required String titulo, required String texto}) async {
  final c = context.colores;
  final respuesta = await showDialog<bool>(
    context: context,
    builder: (contexto) => AlertDialog(
      icon: Icon(Icons.delete_outline, color: c.gastoTexto, size: 32),
      title: Text(titulo),
      content: Text(texto),
      actions: [
        TextButton(onPressed: () => Navigator.of(contexto).pop(false), child: const Text('No, conservar')),
        TextButton(
          onPressed: () => Navigator.of(contexto).pop(true),
          child: Text('Sí, eliminar', style: TextStyle(color: c.gastoTexto)),
        ),
      ],
    ),
  );
  return respuesta ?? false;
}

/// Abre una hoja desde abajo con un formulario (la usan los tres editores).
Future<void> abrirHojaDeEdicion(BuildContext context, Widget editor) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (contexto) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(contexto).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Espacio.pantalla, 0, Espacio.pantalla, Espacio.xl),
        child: editor,
      ),
    ),
  );
}

/// Texto rojo de error debajo de un formulario (no se muestra si [mensaje] es null).
class ErrorDeFormulario extends StatelessWidget {
  const ErrorDeFormulario(this.mensaje, {super.key});
  final String? mensaje;

  @override
  Widget build(BuildContext context) {
    final texto = mensaje;
    if (texto == null) return const SizedBox.shrink();
    final c = context.colores;
    return Padding(
      padding: const EdgeInsets.only(top: Espacio.m),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline, color: c.gastoTexto, size: 20),
          const SizedBox(width: Espacio.s),
          Expanded(child: Text(texto, style: TextStyle(color: c.gastoTexto, fontSize: 15, fontWeight: FontWeight.w700))),
        ],
      ),
    );
  }
}
