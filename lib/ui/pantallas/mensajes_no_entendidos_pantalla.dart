// Qué hace: pantalla "MENSAJES QUE NO ENTENDÍ". Al abrirse vuelve a leer los pendientes, por si
//           la app ya aprendió su formato. Lista los avisos de Yape o del banco que
//           la app no supo leer y pregunta "¿Gasté, recibí o no es?". Si encuentra un monto, lo
//           deja listo para confirmarlo. También permite copiar el texto, para pedir que se
//           agregue ese formato.
// Lenguaje: Dart (Flutter).
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/tema/app_colores.dart';
import '../../core/tema/app_medidas.dart';
import '../../core/utilidades/formato.dart';
import '../../datos/registrador_avisos.dart';
import '../../dominio/extractor_monto.dart';
import '../../dominio/lectores_mensajes.dart';
import '../../dominio/modelos.dart';
import '../componentes/avisos.dart';
import '../componentes/didacticos.dart';
import '../componentes/esqueleto.dart';
import '../componentes/tarjeta.dart';
import '../estado/proveedores.dart';
import 'agregar_movimiento_pantalla.dart' show AvisoPorAnotar;

class MensajesNoEntendidosPantalla extends ConsumerStatefulWidget {
  const MensajesNoEntendidosPantalla({super.key});

  @override
  ConsumerState<MensajesNoEntendidosPantalla> createState() => _MensajesNoEntendidosState();
}

class _MensajesNoEntendidosState extends ConsumerState<MensajesNoEntendidosPantalla> {
  @override
  void initState() {
    super.initState();
    _releer();
  }

  /// Los pendientes que la app ya sabe leer se registran solos y salen de la lista.
  Future<void> _releer() async {
    final leidos = await ref.read(accionesAvisosProvider).releerPendientes();
    if (leidos == 0 || !mounted) return;
    mostrarAviso(context, 'La app ya sabe leer $leidos de estos mensajes. Búscalos en tu historial.');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final textos = Theme.of(context).textTheme;
    final avisos = ref.watch(avisosNoEntendidosProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: c.fondo,
        foregroundColor: c.texto,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text('Mensajes que no entendí', style: textos.titleLarge),
      ),
      body: SafeArea(
        child: AnchoMaximo(
          child: avisos.when(
            loading: () => const PantallaCargando(filas: 3),
            error: (error, _) => Center(
              child: EstadoVacio(
                icono: Icons.cloud_off_outlined,
                titulo: 'No pudimos cargar los mensajes',
                mensaje: 'Cierra la app y vuelve a abrirla.',
                textoBoton: 'Intentar de nuevo',
                alPresionar: () => ref.invalidate(avisosNoEntendidosProvider),
              ),
            ),
            data: (lista) => lista.isEmpty
                ? const Center(
                    child: EstadoVacio(
                      icono: Icons.mark_chat_read_outlined,
                      titulo: 'Nada pendiente',
                      mensaje: 'Cuando llegue un aviso de Yape o del banco con un monto y la app no sepa '
                          'leerlo, aparecerá aquí para que lo anotes tú.',
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(Espacio.pantalla, Espacio.s, Espacio.pantalla, Espacio.xxl),
                    children: [
                      Text(
                        'La app no registró estos avisos porque no reconoce su formato. Dile qué fue '
                        'cada uno. Nada se anota hasta que toques "Guardar".',
                        style: textos.bodyMedium,
                      ),
                      for (final aviso in lista) ...[
                        const SizedBox(height: Espacio.m),
                        _TarjetaAviso(aviso: aviso),
                      ],
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _TarjetaAviso extends ConsumerWidget {
  const _TarjetaAviso({required this.aviso});
  final AvisoNoEntendido aviso;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Theme.of(context).textTheme;
    final cuando = '${etiquetaDia(aviso.recibidoEn, DateTime.now())}, ${horaCorta(aviso.recibidoEn)}';
    final de = aviso.fuente?.etiqueta;
    // Solo si hay un único monto claro: de un texto con dos montos no se propone ninguno.
    final monto = leerMontoDeVoucher(aviso.texto).montoSeguro;
    void anotar(TipoMovimiento tipo) => context.push('/agregar', extra: AvisoPorAnotar(aviso, tipo));
    return Tarjeta(
      padding: const EdgeInsets.all(Espacio.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(de == null ? cuando : '$de · $cuando', style: textos.bodySmall),
          const SizedBox(height: Espacio.xs),
          SelectableText(aviso.texto, style: textos.bodyMedium),
          const SizedBox(height: Espacio.s),
          Text(monto == null ? '¿Qué fue?' : '¿Qué fue? Encontré ${formatoMonto(monto)}', style: textos.titleSmall),
          Wrap(
            spacing: Espacio.s,
            children: [
              TextButton.icon(
                onPressed: () => anotar(TipoMovimiento.gasto),
                icon: const Icon(Icons.arrow_downward_rounded),
                label: const Text('Gasté'),
              ),
              TextButton.icon(
                onPressed: () => anotar(TipoMovimiento.ingreso),
                icon: const Icon(Icons.arrow_upward_rounded),
                label: const Text('Recibí'),
              ),
              TextButton.icon(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: taparNumerosLargos(aviso.texto)));
                  if (!context.mounted) return;
                  mostrarAviso(
                    context,
                    'Copiado, con los números largos tapados. Cambia los nombres antes de compartirlo.',
                  );
                },
                icon: const Icon(Icons.copy_outlined),
                label: const Text('Copiar'),
              ),
              TextButton.icon(
                onPressed: () async {
                  final datos = ProviderScope.containerOf(context, listen: false);
                  await ref.read(registradorAvisosProvider).noEsUnPago(aviso.id);
                  datos.invalidate(avisosNoEntendidosProvider);
                  if (!context.mounted) return;
                  mostrarAviso(context, 'Mensaje descartado', tipo: TipoAviso.exito);
                },
                icon: const Icon(Icons.delete_outline),
                label: const Text('No es un pago'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
