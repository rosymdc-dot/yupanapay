// Qué hace: la tarjeta del SALDO DIARIO en Inicio: cuánto se puede gastar hoy para llegar al
//           próximo depósito. Cuando llega el día esperado, pregunta "¿Ya te depositaron?".
//           No ocupa espacio si la persona no usa el saldo por ciclo.
// Lenguaje: Dart (Flutter).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/tema/app_colores.dart';
import '../../core/tema/app_medidas.dart';
import '../../core/utilidades/formato.dart';
import '../../dominio/ciclo.dart';
import '../estado/proveedores_ciclo.dart';
import '../pantallas/deposito_hoja.dart';
import 'botones.dart';
import 'tarjeta.dart';

class TarjetaCiclo extends ConsumerWidget {
  const TarjetaCiclo({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resumen = ref.watch(resumenCicloProvider);
    if (resumen == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: Espacio.m),
      child: Tarjeta(
        padding: const EdgeInsets.all(Espacio.xl),
        alTocar: () => context.push('/ciclo'),
        child: SaldoDelCiclo(resumen: resumen),
      ),
    );
  }
}

/// El número grande y su explicación. Lo usan Inicio y la pantalla del ciclo.
class SaldoDelCiclo extends StatelessWidget {
  const SaldoDelCiclo({super.key, required this.resumen});
  final ResumenCiclo resumen;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final textos = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: switch (resumen.resultado) {
        final CicloActivo activo => [
            Text('Hoy puedes gastar', style: textos.titleSmall),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                formatoMonto(activo.saldoDiarioCentimos),
                style: textos.displaySmall?.copyWith(color: c.primarioTexto, fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(height: Espacio.xs),
            Text(_detalle(activo), style: textos.bodyMedium),
            if (activo.reservadoCentimos > 0)
              Text('Ya están apartados ${formatoMonto(activo.reservadoCentimos)}.', style: textos.bodySmall),
          ],
        DepositoPendiente(:final disponibleCentimos, :final esperado) => [
            Text('¿Ya te depositaron?', style: textos.titleMedium),
            const SizedBox(height: Espacio.xs),
            Text(
              'Lo esperabas el ${esperado.day} de ${nombreMes(esperado.month)}. '
              'Mientras tanto te quedan ${formatoMonto(disponibleCentimos)}.',
              style: textos.bodyMedium,
            ),
            const SizedBox(height: Espacio.m),
            BotonPrincipal(
              texto: 'Ya me depositaron',
              icono: Icons.check_rounded,
              alPresionar: () => abrirHojaDeDeposito(context),
            ),
          ],
        SinCiclo() => const [],
      },
    );
  }

  static String _detalle(CicloActivo a) {
    final hasta = '${a.proximoDeposito.day} de ${nombreMes(a.proximoDeposito.month)}';
    if (a.ingresoCentimos == 0) return 'Anota la plata que tienes para calcular cuánto te toca por día.';
    if (a.disponibleCentimos <= 0) {
      return 'Lo que tenías ya está gastado o apartado. Tu próximo depósito es el $hasta.';
    }
    final queda = formatoMonto(a.disponibleCentimos);
    return a.diasRestantes == 1
        ? 'Te quedan $queda y el depósito llega mañana.'
        : 'Te quedan $queda para ${a.diasRestantes} días, hasta el depósito del $hasta.';
  }
}
