// Qué hace: la pregunta "¿Es el mismo pago?" en Inicio. Sale cuando la app anotó dos
//           movimientos que podrían ser uno y no está segura. Muestra uno por vez y no ocupa
//           espacio si no hay dudas.
// Lenguaje: Dart (Flutter).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/tema/app_medidas.dart';
import '../../core/utilidades/formato.dart';
import '../../datos/repositorio_copias.dart';
import '../../dominio/modelos.dart';
import '../estado/proveedores.dart';
import '../estado/proveedores_ciclo.dart';
import 'botones.dart';
import 'tarjeta.dart';

final repositorioCopiasProvider = Provider<RepositorioCopias>(
  (ref) => RepositorioCopias(ref.watch(baseDeDatosProvider)),
);

class TarjetaCopia extends ConsumerWidget {
  const TarjetaCopia({super.key, required this.movimientos});
  final List<Movimiento> movimientos;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final porId = {for (final m in movimientos) m.id: m};
    final copia = movimientos.where((m) => porId.containsKey(m.posibleCopiaDe)).firstOrNull;
    if (copia == null) return const SizedBox.shrink();
    final original = porId[copia.posibleCopiaDe]!;
    final textos = Theme.of(context).textTheme;

    Future<void> responder(Future<void> Function(RepositorioCopias) respuesta) async {
      await respuesta(ref.read(repositorioCopiasProvider));
      ref.invalidate(movimientosProvider);
      ref.invalidate(cicloProvider);
    }

    return Padding(
      padding: const EdgeInsets.only(top: Espacio.m),
      child: Tarjeta(
        padding: const EdgeInsets.all(Espacio.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('¿Es el mismo pago?', style: textos.titleMedium),
            const SizedBox(height: Espacio.xs),
            Text('Hay dos movimientos de ${formatoMonto(copia.montoCentimos)}:', style: textos.bodyMedium),
            const SizedBox(height: Espacio.xs),
            for (final m in [original, copia]) Text('• ${_describir(m)}', style: textos.bodyMedium),
            const SizedBox(height: Espacio.m),
            BotonPrincipal(
              texto: 'Sí, es el mismo',
              icono: Icons.merge_rounded,
              alPresionar: () => responder((repo) => repo.unir(copia.id)),
            ),
            const SizedBox(height: Espacio.s),
            BotonSecundario(texto: 'No, son dos', alPresionar: () => responder((repo) => repo.sonDos(copia.id))),
          ],
        ),
      ),
    );
  }

  static String _describir(Movimiento m) {
    final hora = '${m.fecha.hour.toString().padLeft(2, '0')}:${m.fecha.minute.toString().padLeft(2, '0')}';
    final que = [m.nota, m.comercio, m.metodo.etiqueta].firstWhere((t) => t.isNotEmpty);
    return '$que, ${fechaCorta(m.fecha)} a las $hora';
  }
}
