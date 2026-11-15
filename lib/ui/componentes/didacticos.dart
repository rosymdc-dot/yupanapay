// Qué hace: piezas DIDÁCTICAS: estado vacío con ilustración, explicación de primera
//           vez, botón "ⓘ" de ayuda y la tarjeta de "dato didáctico".
// Lenguaje: Dart (Flutter).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/tema/app_colores.dart';
import '../../core/tema/app_medidas.dart';
import '../estado/proveedores.dart';
import 'botones.dart';

/// Ilustración simple hecha con formas e íconos (no necesita imágenes).
class Ilustracion extends StatelessWidget {
  const Ilustracion({super.key, required this.icono, this.tamano = 140});
  final IconData icono;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    return ExcludeSemantics(
      child: SizedBox(
        width: tamano * 1.3,
        height: tamano,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: tamano,
              height: tamano,
              decoration: BoxDecoration(color: c.primario.withAlpha(28), shape: BoxShape.circle),
            ),
            Positioned(
              right: 0,
              top: tamano * 0.08,
              child: _Punto(color: c.acento, tamano: tamano * 0.2),
            ),
            Positioned(
              left: tamano * 0.04,
              bottom: tamano * 0.1,
              child: _Punto(color: c.ahorro, tamano: tamano * 0.15),
            ),
            Positioned(
              left: tamano * 0.16,
              top: tamano * 0.04,
              child: _Punto(color: c.gasto, tamano: tamano * 0.09),
            ),
            Icon(icono, size: tamano * 0.5, color: c.primarioTexto),
          ],
        ),
      ),
    );
  }
}

class _Punto extends StatelessWidget {
  const _Punto({required this.color, required this.tamano});
  final Color color;
  final double tamano;

  @override
  Widget build(BuildContext context) => Container(
        width: tamano,
        height: tamano,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}

/// Lo que se muestra cuando todavía no hay nada que enseñar.
class EstadoVacio extends StatelessWidget {
  const EstadoVacio({
    super.key,
    required this.icono,
    required this.titulo,
    required this.mensaje,
    this.textoBoton,
    this.alPresionar,
  });

  final IconData icono;
  final String titulo;
  final String mensaje;
  final String? textoBoton;
  final VoidCallback? alPresionar;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Espacio.xl, vertical: Espacio.xxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Ilustracion(icono: icono),
          const SizedBox(height: Espacio.xl),
          Text(titulo, style: textos.titleLarge, textAlign: TextAlign.center),
          const SizedBox(height: Espacio.s),
          Text(
            mensaje,
            style: textos.bodyMedium?.copyWith(color: context.colores.textoSecundario),
            textAlign: TextAlign.center,
          ),
          if (textoBoton != null) ...[
            const SizedBox(height: Espacio.xl),
            BotonPrincipal(texto: textoBoton!, alPresionar: alPresionar, expandido: false),
          ],
        ],
      ),
    );
  }
}

/// Explicación que aparece la PRIMERA vez que entras a una sección.
/// Desaparece al tocar "Entendido".
class AyudaPrimeraVez extends ConsumerWidget {
  const AyudaPrimeraVez({
    super.key,
    required this.seccion,
    required this.titulo,
    required this.texto,
  });

  final String seccion;
  final String titulo;
  final String texto;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vista = ref.watch(ajustesProvider.select((a) => a.ayudasVistas.contains(seccion)));
    final c = context.colores;
    final textos = Theme.of(context).textTheme;
    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      alignment: Alignment.topCenter,
      child: vista
          ? const SizedBox(width: double.infinity)
          : Container(
              margin: const EdgeInsets.only(bottom: Espacio.l),
              padding: const EdgeInsets.fromLTRB(Espacio.l, Espacio.l, Espacio.l, Espacio.s),
              decoration: BoxDecoration(
                color: c.primario.withAlpha(20),
                borderRadius: BorderRadius.circular(Radios.tarjeta),
                border: Border.all(color: c.primarioTexto.withAlpha(70)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info_outline, color: c.primarioTexto),
                      const SizedBox(width: Espacio.s),
                      Expanded(
                        child: Text(titulo, style: textos.titleSmall?.copyWith(color: c.primarioTexto)),
                      ),
                    ],
                  ),
                  const SizedBox(height: Espacio.s),
                  Text(texto, style: textos.bodyMedium),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => ref.read(ajustesProvider.notifier).marcarAyudaVista(seccion),
                      child: const Text('Entendido'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

/// Botón "ⓘ": al tocarlo explica qué es esa parte de la pantalla.
class BotonInfo extends StatelessWidget {
  const BotonInfo({super.key, required this.titulo, required this.texto});
  final String titulo;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    return IconButton(
      tooltip: '¿Qué es esto?',
      icon: Icon(Icons.info_outline, color: c.textoSecundario),
      onPressed: () => showDialog<void>(
        context: context,
        builder: (contexto) => AlertDialog(
          icon: Icon(Icons.info_outline, color: c.primarioTexto, size: 32),
          title: Text(titulo),
          content: Text(texto),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(contexto).pop(),
              child: const Text('Entendido'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tarjeta amarilla con una frase simple que explica el gráfico de arriba.
class DatoDidactico extends StatelessWidget {
  const DatoDidactico(this.texto, {super.key});
  final String texto;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    return Container(
      margin: const EdgeInsets.only(top: Espacio.m),
      padding: const EdgeInsets.all(Espacio.m),
      decoration: BoxDecoration(
        color: c.acento,
        borderRadius: BorderRadius.circular(Radios.campo),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sobre golden-pollen el texto siempre es oscuro.
          Icon(Icons.lightbulb_outline, color: c.sobreAcento),
          const SizedBox(width: Espacio.s),
          Expanded(
            child: Text(
              texto,
              style: TextStyle(color: c.sobreAcento, fontSize: 15, fontWeight: FontWeight.w700, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}
