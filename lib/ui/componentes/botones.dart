// Qué hace: botones base de la app (principal y secundario), grandes y con una
//           pequeña animación al tocarlos.
// Lenguaje: Dart (Flutter).
import 'package:flutter/material.dart';

/// Encoge un poquito su contenido mientras lo presionas (microanimación).
class PresionAnimada extends StatefulWidget {
  const PresionAnimada({super.key, required this.child});
  final Widget child;

  @override
  State<PresionAnimada> createState() => _PresionAnimadaState();
}

class _PresionAnimadaState extends State<PresionAnimada> {
  bool _presionado = false;

  void _cambiar(bool valor) {
    if (mounted && _presionado != valor) setState(() => _presionado = valor);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _cambiar(true),
      onPointerUp: (_) => _cambiar(false),
      onPointerCancel: (_) => _cambiar(false),
      child: AnimatedScale(
        scale: _presionado ? 0.97 : 1,
        duration: const Duration(milliseconds: 110),
        child: widget.child,
      ),
    );
  }
}

/// Botón principal (indigo). Si [alPresionar] es null se ve desactivado.
class BotonPrincipal extends StatelessWidget {
  const BotonPrincipal({
    super.key,
    required this.texto,
    required this.alPresionar,
    this.icono,
    this.expandido = true,
  });

  final String texto;
  final VoidCallback? alPresionar;
  final IconData? icono;
  final bool expandido;

  @override
  Widget build(BuildContext context) {
    final boton = icono == null
        ? FilledButton(onPressed: alPresionar, child: Text(texto))
        : FilledButton.icon(onPressed: alPresionar, icon: Icon(icono), label: Text(texto));
    return PresionAnimada(
      child: expandido ? SizedBox(width: double.infinity, child: boton) : boton,
    );
  }
}

/// Botón secundario (borde indigo, fondo transparente).
class BotonSecundario extends StatelessWidget {
  const BotonSecundario({
    super.key,
    required this.texto,
    required this.alPresionar,
    this.icono,
    this.expandido = true,
  });

  final String texto;
  final VoidCallback? alPresionar;
  final IconData? icono;
  final bool expandido;

  @override
  Widget build(BuildContext context) {
    final boton = icono == null
        ? OutlinedButton(onPressed: alPresionar, child: Text(texto))
        : OutlinedButton.icon(onPressed: alPresionar, icon: Icon(icono), label: Text(texto));
    return PresionAnimada(
      child: expandido ? SizedBox(width: double.infinity, child: boton) : boton,
    );
  }
}
