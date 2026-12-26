// Qué hace: pantalla "REGISTRO AUTOMÁTICO" (se abre desde Ajustes). Explica el permiso de
//           "acceso a notificaciones": para qué sirve, qué lee la app y qué no. Muestra si
//           está activado y lleva a los ajustes del celular para activarlo o quitarlo. En la
//           versión que lo permite, también ofrece recibir el SMS del banco, y la pregunta
//           "¿En qué fue?" en una notificación con botones.
// Lenguaje: Dart (Flutter).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/tema/app_colores.dart';
import '../../core/tema/app_medidas.dart';
import '../../datos/puente_avisos.dart';
import '../../dominio/lectores_mensajes.dart';
import '../componentes/avisos.dart';
import '../componentes/botones.dart';
import '../componentes/didacticos.dart';
import '../componentes/tarjeta.dart';
import '../estado/proveedores.dart';

class PermisosPantalla extends ConsumerWidget {
  const PermisosPantalla({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colores;
    final textos = Theme.of(context).textTheme;
    final activo = ref.watch(permisoDeAvisosProvider).asData?.value ?? false;
    final ajustes = ref.watch(ajustesProvider);
    final lecturaDeSms = ref.watch(lecturaDeSmsProvider).asData?.value ?? LecturaDeSms.noDisponible;
    final sinAhorro = ref.watch(sinRestriccionDeBateriaProvider).asData?.value ?? false;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: c.fondo,
        foregroundColor: c.texto,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text('Registro automático', style: textos.titleLarge),
      ),
      body: SafeArea(
        child: AnchoMaximo(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(Espacio.pantalla, Espacio.s, Espacio.pantalla, Espacio.xxl),
            children: [
              Tarjeta(
                child: Row(
                  children: [
                    Icon(
                      activo ? Icons.check_circle_outline : Icons.notifications_off_outlined,
                      color: activo ? c.ingresoTexto : c.textoSecundario,
                      size: 32,
                    ),
                    const SizedBox(width: Espacio.m),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(activo ? 'Activado' : 'Desactivado', style: textos.titleMedium),
                          Text(
                            activo
                                ? 'La app anota sola tus avisos de Yape y del Banco de la Nación.'
                                : 'La app no lee ningún aviso. Todo lo anotas tú.',
                            style: textos.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const TituloSeccion('¿Para qué sirve?'),
              Text(
                'Cuando te llega un Yape o un SMS del Banco de la Nación, la app lo anota sola '
                'como ingreso o gasto "por revisar". Tú después solo le pones la categoría.',
                style: textos.bodyMedium,
              ),
              const TituloSeccion('¿Qué permiso pide?'),
              Text(
                'Se llama "acceso a notificaciones" y lo da Android, no la app. Android avisa que '
                'ese permiso deja ver todas las notificaciones del celular. Por eso es '
                'importante que sepas qué hace YupanaPay con él:',
                style: textos.bodyMedium,
              ),
              const SizedBox(height: Espacio.s),
              const _Punto(
                icono: Icons.check_rounded,
                texto: 'Solo se queda con dos avisos: los de la app Yape y los SMS del número '
                    '20705 (Banco de la Nación).',
              ),
              const _Punto(
                icono: Icons.block_rounded,
                texto: 'Todo lo demás (WhatsApp, correos, otros SMS, códigos de otras apps) se '
                    'descarta al instante: no se lee ni se guarda.',
              ),
              const _Punto(
                icono: Icons.phonelink_lock_outlined,
                texto: 'Nada sale de tu celular. La app no usa internet para esto y tus datos '
                    'se guardan cifrados.',
              ),
              const _Punto(
                icono: Icons.sms_failed_outlined,
                texto: 'Con este permiso no puede abrir tus SMS. Solo ve el aviso que la app '
                    'Mensajes muestra en pantalla.',
              ),
              const _Punto(
                icono: Icons.undo_rounded,
                texto: 'Puedes quitarlo cuando quieras desde aquí. Lo ya anotado no se borra.',
              ),
              const SizedBox(height: Espacio.l),
              BotonPrincipal(
                texto: activo ? 'Quitar el permiso en los ajustes' : 'Activar en los ajustes del celular',
                icono: Icons.open_in_new_rounded,
                alPresionar: () => ref.read(puenteAvisosProvider).abrirAjustesDelPermiso(),
              ),
              DatoDidactico(
                activo
                    ? 'Se abrirán los ajustes del celular. Busca "YupanaPay" y apaga el interruptor. '
                        'Al volver, esta pantalla se actualiza sola.'
                    : 'Se abrirán los ajustes del celular. Busca "YupanaPay", enciende el '
                        'interruptor y acepta el aviso de Android. Al volver, esta pantalla se '
                        'actualiza sola.',
              ),
              if (lecturaDeSms != LecturaDeSms.noDisponible) _SmsDelBanco(activa: lecturaDeSms == LecturaDeSms.activa),
              if (activo) ...[
                const TituloSeccion('¿Qué avisos anota?'),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: ajustes.leerYape,
                  onChanged: (valor) => ref.read(ajustesProvider.notifier).cambiarLeerFuente(FuenteAviso.yape, valor),
                  title: Text('Yape', style: textos.titleSmall),
                  subtitle: Text('Los pagos que recibes en Yape.', style: textos.bodySmall),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: ajustes.leerBancoNacion,
                  onChanged: (valor) =>
                      ref.read(ajustesProvider.notifier).cambiarLeerFuente(FuenteAviso.bancoNacion, valor),
                  title: Text('Banco de la Nación', style: textos.titleSmall),
                  subtitle: Text('Los SMS del 20705: transferencias recibidas y enviadas.', style: textos.bodySmall),
                ),
                Text(
                  'Si apagas uno, sus avisos se descartan: no se anotan ni se guardan.',
                  style: textos.bodySmall,
                ),
              ],
              // Encendida, se ve aunque falte el permiso: así siempre se puede apagar.
              if (activo || ajustes.preguntarEnNotificacion) _PreguntaEnNotificacion(conAcceso: activo),
              if (activo) ...[
                const TituloSeccion('Para que no deje de escuchar'),
                Text(
                  sinAhorro
                      ? 'Bien: tu celular no le aplica el ahorro de batería a YupanaPay, así que '
                          'no debería apagar la escucha de avisos.'
                      : 'Algunos celulares (como los Samsung) apagan las apps que no usas para '
                          'ahorrar batería, y entonces YupanaPay dejaría de anotar tus avisos. '
                          'Para evitarlo: toca el botón, entra a "Batería" y elige "Sin '
                          'restricciones". La app casi no gasta batería: solo espera avisos.',
                  style: textos.bodyMedium,
                ),
                if (!sinAhorro) ...[
                  const SizedBox(height: Espacio.m),
                  BotonSecundario(
                    texto: 'Abrir los ajustes de la app',
                    icono: Icons.battery_saver_outlined,
                    alPresionar: () => ref.read(puenteAvisosProvider).abrirAjustesDeLaApp(),
                  ),
                ],
                const DatoDidactico(
                  'Los avisos que llegan con la app cerrada se anotan en el momento. Si tu celular no '
                  'la deja trabajar, quedan guardados y se anotan cuando la abras. No se pierden.',
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Interruptor de la pregunta "¿En qué fue?" en una notificación. Al encenderlo, Android 13 o
/// más nuevo le pregunta a la persona si deja que la app muestre notificaciones.
class _PreguntaEnNotificacion extends ConsumerWidget {
  const _PreguntaEnNotificacion({required this.conAcceso});

  /// Si la app tiene el "acceso a notificaciones": con él sabe cuándo se bloquea el celular.
  final bool conAcceso;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Theme.of(context).textTheme;
    final activa = ref.watch(ajustesProvider.select((a) => a.preguntarEnNotificacion));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const TituloSeccion('Preguntar en qué fue'),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: activa,
          onChanged: (valor) async {
            if (valor && !await ref.read(puenteAvisosProvider).pedirPermisoDeNotificar()) {
              if (!context.mounted) return;
              mostrarAviso(
                context,
                'Android no deja que YupanaPay muestre notificaciones. Actívalas en '
                '"Abrir los ajustes de la app" > Notificaciones.',
              );
              return;
            }
            await ref.read(ajustesProvider.notifier).cambiarPreguntarEnNotificacion(valor);
          },
          title: Text('Preguntar "¿En qué fue?" tras un pago', style: textos.titleSmall),
          subtitle: Text(
            'Una notificación con botones como Comida o Pasaje. Respondes con un toque, sin abrir la app.',
            style: textos.bodySmall,
          ),
        ),
        _Punto(
          icono: Icons.lock_outline,
          texto: conAcceso
              ? 'Con el celular bloqueado solo dice "Tienes un pago por revisar", aunque en Android '
                  'hayas elegido mostrar todo el contenido. El monto, a quién pagaste y los botones '
                  'aparecen al desbloquear.'
              : 'Sin el acceso a notificaciones, la app no se entera de cuándo bloqueas el celular. Si '
                  'en Android elegiste mostrar todo el contenido, una pregunta que ya estaba en '
                  'pantalla puede seguir mostrando el monto. Activa el permiso para que lo tape.',
        ),
        const _Punto(
          icono: Icons.filter_alt_outlined,
          texto: 'No pregunta por pagos de menos de S/ 5: esos quedan "por revisar". Varios pagos '
              'en 2 minutos se juntan en un solo aviso.',
        ),
        if (activa) ...[
          const SizedBox(height: Espacio.s),
          Text(
            'En celulares HONOR y Huawei: toca el botón, entra a "Preguntas de tus pagos" y marca '
            '"Banners" y "Pantalla de bloqueo". Sin eso la pregunta llega, pero no salta ni se ve '
            'con el celular bloqueado.',
            style: textos.bodySmall,
          ),
          const SizedBox(height: Espacio.m),
          BotonSecundario(
            texto: 'Revisar cómo salen los avisos',
            icono: Icons.notifications_active_outlined,
            alPresionar: () => ref.read(puenteAvisosProvider).abrirAjustesDeNotificaciones(),
          ),
        ],
      ],
    );
  }
}

/// Explica y pide el permiso para recibir el SMS del banco. Solo aparece en la versión de la
/// app que lleva ese permiso, y viene apagado.
class _SmsDelBanco extends ConsumerWidget {
  const _SmsDelBanco({required this.activa});
  final bool activa;

  Future<void> _activar(BuildContext context, WidgetRef ref) async {
    final dado = await ref.read(puenteAvisosProvider).pedirPermisoDeSms();
    // Si la pantalla ya se cerró no hay nada que refrescar aquí: el vigilante lo hace al volver.
    if (!context.mounted) return;
    ref.invalidate(lecturaDeSmsProvider);
    if (dado) return;
    mostrarAviso(
      context,
      'No se activó. Si Android no te preguntó, abre los ajustes de la app, entra a "Permisos" y elige "SMS".',
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TituloSeccion(activa ? 'SMS del banco: activado' : 'SMS del banco: desactivado'),
        Text(
          'Los celulares nuevos ocultan el texto de algunos avisos del banco, y la app no puede '
          'anotarlos. Con este permiso, la app recibe el SMS cuando llega.',
          style: textos.bodyMedium,
        ),
        const SizedBox(height: Espacio.s),
        const _Punto(
          icono: Icons.check_rounded,
          texto: 'Primero mira quién lo envió. Si no es el 20705 (Banco de la Nación), lo descarta: '
              'no lo lee ni lo guarda.',
        ),
        const _Punto(
          icono: Icons.history_toggle_off_rounded,
          texto: 'No puede ver los SMS que ya tienes guardados, solo el que llega.',
        ),
        const SizedBox(height: Espacio.s),
        if (!activa) ...[
          BotonPrincipal(
            texto: 'Activar los SMS del banco',
            icono: Icons.sms_outlined,
            alPresionar: () => _activar(context, ref),
          ),
          const SizedBox(height: Espacio.s),
        ],
        BotonSecundario(
          texto: activa ? 'Quitar el permiso de SMS' : 'Abrir los permisos de la app',
          icono: Icons.open_in_new_rounded,
          alPresionar: () => ref.read(puenteAvisosProvider).abrirAjustesDeLaApp(),
        ),
        if (!activa)
          const DatoDidactico(
            'Si "SMS" aparece bloqueado: en "Información de la aplicación" toca los tres puntos '
            'de arriba y elige "Permitir ajustes restringidos". Android lo pide en las apps que '
            'no vienen de su tienda.',
          ),
      ],
    );
  }
}

class _Punto extends StatelessWidget {
  const _Punto({required this.icono, required this.texto});
  final IconData icono;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Espacio.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, color: c.primarioTexto, size: 22),
          const SizedBox(width: Espacio.m),
          Expanded(child: Text(texto, style: Theme.of(context).textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
