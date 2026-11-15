// Qué hace: pantalla "Próximamente" para las secciones que se construyen en fases
//           siguientes. Explica qué hará cada una y en qué fase llega.
// Lenguaje: Dart (Flutter).
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/tema/app_colores.dart';
import '../../core/tema/app_medidas.dart';
import '../componentes/botones.dart';
import '../componentes/didacticos.dart';
import '../componentes/tarjeta.dart';

typedef _Info = ({String titulo, IconData icono, String descripcion, String fase});

const Map<String, _Info> _secciones = {
  'consejos': (
    titulo: 'Consejos',
    icono: Icons.lightbulb_outline,
    descripcion: 'Recomendaciones hechas con tus propios datos y dirigidas a ti por tu nombre: '
        'gastos hormiga, cuánto ahorrar y 2 o 3 acciones concretas cada semana.',
    fase: 'Fase 5',
  ),
  'gastos-fijos': (
    titulo: 'Gastos fijos',
    icono: Icons.event_repeat_outlined,
    descripcion: 'La app detectará sola tus pagos de todos los meses (alquiler, luz, suscripciones) '
        'y te recordará cuándo vencen.',
    fase: 'Fase 4',
  ),
  'presupuestos': (
    titulo: 'Presupuestos',
    icono: Icons.speed_outlined,
    descripcion: 'Pon un límite por categoría y mira una barra que se va llenando. '
        'Te avisaremos al llegar al 80% y al 100%.',
    fase: 'Fase 4',
  ),
  'metas': (
    titulo: 'Metas de ahorro',
    icono: Icons.flag_outlined,
    descripcion: 'Elige para qué quieres ahorrar, cuánto y para cuándo. '
        'Te diremos cuánto apartar cada mes.',
    fase: 'Fase 4',
  ),
  'categorias': (
    titulo: 'Categorías',
    icono: Icons.category_outlined,
    descripcion: 'Podrás crear, editar y eliminar categorías, eligiendo su ícono y su color.',
    fase: 'Fase 1',
  ),
  'permisos': (
    titulo: 'Fuentes de datos y permisos',
    icono: Icons.notifications_outlined,
    descripcion: 'Aquí verás qué permisos tiene la app (notificaciones, SMS, correo), '
        'para qué sirve cada uno, y podrás quitarlos cuando quieras.',
    fase: 'Fases 2 y 3',
  ),
  'parser': (
    titulo: 'Probar parser',
    icono: Icons.science_outlined,
    descripcion: 'Pegarás un mensaje de tu banco y verás qué datos lee la app: monto, fecha, comercio. '
        'Se construye con tus mensajes reales, sin inventar formatos.',
    fase: 'Fase 2',
  ),
  'seguridad': (
    titulo: 'PIN y huella',
    icono: Icons.lock_outline,
    descripcion: 'Bloquea la app con un PIN o con tu huella. Tus datos se guardarán cifrados en el celular.',
    fase: 'Fase 1',
  ),
  'respaldo': (
    titulo: 'Respaldo y restauración',
    icono: Icons.backup_outlined,
    descripcion: 'Guarda una copia cifrada de tus datos en un archivo y recupérala si cambias de celular. '
        'Sin nube obligatoria.',
    fase: 'Fase 1',
  ),
};

class ProximamentePantalla extends StatelessWidget {
  const ProximamentePantalla({super.key, required this.seccion});
  final String seccion;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final textos = Theme.of(context).textTheme;
    final info = _secciones[seccion] ??
        (
          titulo: 'Próximamente',
          icono: Icons.construction_outlined,
          descripcion: 'Esta sección todavía se está construyendo.',
          fase: 'Una fase siguiente',
        );
    return Scaffold(
      appBar: AppBar(
        backgroundColor: c.fondo,
        foregroundColor: c.texto,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(info.titulo, style: textos.titleLarge),
      ),
      body: SafeArea(
        child: AnchoMaximo(
          child: ListView(
            padding: const EdgeInsets.all(Espacio.pantalla),
            children: [
              const SizedBox(height: Espacio.xl),
              Center(child: Ilustracion(icono: info.icono, tamano: 160)),
              const SizedBox(height: Espacio.xl),
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(color: c.acento, borderRadius: BorderRadius.circular(Radios.chip)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.schedule_outlined, size: 18, color: c.sobreAcento),
                      const SizedBox(width: 6),
                      Text(
                        'Próximamente · ${info.fase}',
                        style: TextStyle(color: c.sobreAcento, fontSize: 14, fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: Espacio.l),
              Text(info.titulo, style: textos.headlineSmall, textAlign: TextAlign.center),
              const SizedBox(height: Espacio.s),
              Text(
                info.descripcion,
                style: textos.bodyMedium?.copyWith(color: c.textoSecundario),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: Espacio.xxl),
              BotonPrincipal(texto: 'Volver', icono: Icons.arrow_back_rounded, alPresionar: () => context.pop()),
            ],
          ),
        ),
      ),
    );
  }
}
