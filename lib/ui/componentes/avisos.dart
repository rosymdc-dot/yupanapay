// Qué hace: avisos cortos en la parte baja de la pantalla (toasts), el check verde
//           animado al guardar y el diálogo de confirmación antes de eliminar.
// Lenguaje: Dart (Flutter).
import 'package:flutter/material.dart';

import '../../core/tema/app_colores.dart';
import '../../core/tema/app_medidas.dart';

enum TipoAviso { exito, error, informacion }

/// Muestra un aviso corto (toast). Siempre lleva ícono además del color.
void mostrarAviso(BuildContext context, String mensaje, {TipoAviso tipo = TipoAviso.informacion}) {
  final (Color fondo, IconData icono) = switch (tipo) {
    TipoAviso.exito => (Paleta.jungleGreenTexto, Icons.check_circle_outline),
    TipoAviso.error => (Paleta.watermelonTexto, Icons.error_outline),
    TipoAviso.informacion => (Paleta.indigo, Icons.info_outline),
  };
  final mensajero = ScaffoldMessenger.of(context);
  mensajero.hideCurrentSnackBar();
  mensajero.showSnackBar(
    SnackBar(
      backgroundColor: fondo,
      duration: const Duration(seconds: 3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radios.campo)),
      content: Row(
        children: [
          Icon(icono, color: Colors.white),
          const SizedBox(width: Espacio.m),
          Expanded(
            child: Text(
              mensaje,
              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Muestra un check verde animado por un momento (confirmación visual al guardar).
Future<void> mostrarCheckGuardado(BuildContext context) async {
  final navegador = Navigator.of(context, rootNavigator: true);
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const _CheckAnimado(),
  );
  await Future<void>.delayed(const Duration(milliseconds: 1100));
  if (navegador.mounted) navegador.pop();
}

class _CheckAnimado extends StatelessWidget {
  const _CheckAnimado();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Semantics(
        label: 'Guardado correctamente',
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 600),
          curve: Curves.elasticOut,
          builder: (_, valor, hijo) => Transform.scale(scale: valor, child: hijo),
          child: Container(
            width: 112,
            height: 112,
            decoration: const BoxDecoration(color: Paleta.jungleGreenTexto, shape: BoxShape.circle),
            child: const Icon(Icons.check_rounded, color: Colors.white, size: 72),
          ),
        ),
      ),
    );
  }
}

/// Pregunta antes de eliminar. Devuelve true solo si la persona confirma.
Future<bool> confirmarEliminar(BuildContext context, {required String descripcion}) async {
  final c = context.colores;
  final respuesta = await showDialog<bool>(
    context: context,
    builder: (contexto) => AlertDialog(
      icon: Icon(Icons.delete_outline, color: c.gastoTexto, size: 32),
      title: const Text('¿Eliminar este movimiento?'),
      content: Text('$descripcion\n\nSi lo eliminas, ya no aparecerá en tu historial ni en tus gráficos.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(contexto).pop(false),
          child: const Text('No, conservar'),
        ),
        TextButton(
          onPressed: () => Navigator.of(contexto).pop(true),
          child: Text('Sí, eliminar', style: TextStyle(color: c.gastoTexto)),
        ),
      ],
    ),
  );
  return respuesta ?? false;
}
