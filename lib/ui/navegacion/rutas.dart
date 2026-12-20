// Qué hace: define las RUTAS (qué pantalla se abre con cada dirección) usando go_router
//           y el "armazón" que mantiene fija la barra inferior.
// Lenguaje: Dart (Flutter).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../dominio/modelos.dart';
import '../componentes/barra_navegacion.dart';
import '../estado/proveedores.dart';
import '../pantallas/agregar_movimiento_pantalla.dart';
import '../pantallas/ajustes_pantalla.dart';
import '../pantallas/categorias_pantalla.dart';
import '../pantallas/ciclo_pantalla.dart';
import '../pantallas/correo_pantalla.dart';
import '../pantallas/estadisticas_pantalla.dart';
import '../pantallas/gastos_fijos_pantalla.dart';
import '../pantallas/historial_pantalla.dart';
import '../pantallas/inicio_pantalla.dart';
import '../pantallas/mensajes_no_entendidos_pantalla.dart';
import '../pantallas/metas_pantalla.dart';
import '../pantallas/onboarding_pantalla.dart';
import '../pantallas/permisos_pantalla.dart';
import '../pantallas/presupuestos_pantalla.dart';
import '../pantallas/probar_lector_pantalla.dart';
import '../pantallas/proximamente_pantalla.dart';
import '../pantallas/seguridad_pantalla.dart';
import '../pantallas/sistema_diseno_pantalla.dart';
import '../pantallas/tutorial_pantalla.dart';

/// Crea las rutas. [mostrarBienvenida] decide con qué pantalla abre la app:
/// la bienvenida (solo la primera vez) o directamente Inicio.
GoRouter crearEnrutador({required bool mostrarBienvenida}) => GoRouter(
  initialLocation: mostrarBienvenida ? '/bienvenida' : '/',
  routes: [
    GoRoute(path: '/bienvenida', builder: (context, state) => const OnboardingPantalla()),
    GoRoute(
      path: '/tutorial',
      builder: (context, state) => TutorialPantalla(desdeAjustes: state.extra == true),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => Armazon(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [GoRoute(path: '/', builder: (context, state) => const InicioPantalla())],
        ),
        StatefulShellBranch(
          routes: [GoRoute(path: '/historial', builder: (context, state) => const HistorialPantalla())],
        ),
        StatefulShellBranch(
          routes: [GoRoute(path: '/estadisticas', builder: (context, state) => const EstadisticasPantalla())],
        ),
        StatefulShellBranch(
          routes: [GoRoute(path: '/ajustes', builder: (context, state) => const AjustesPantalla())],
        ),
      ],
    ),
    GoRoute(
      path: '/agregar',
      builder: (context, state) {
        final extra = state.extra;
        // Puede llegar un movimiento (para editarlo), un método de pago ya elegido o un mensaje
        // que la app no entendió.
        return AgregarMovimientoPantalla(
          existente: extra is Movimiento ? extra : null,
          metodoInicial: extra is MetodoPago ? extra : null,
          desdeAviso: extra is AvisoPorAnotar ? extra : null,
        );
      },
    ),
    GoRoute(
      path: '/proximamente/:seccion',
      builder: (context, state) =>
          ProximamentePantalla(seccion: state.pathParameters['seccion'] ?? ''),
    ),
    GoRoute(path: '/sistema-diseno', builder: (context, state) => const SistemaDisenoPantalla()),
    GoRoute(path: '/seguridad', builder: (context, state) => const SeguridadPantalla()),
    GoRoute(path: '/categorias', builder: (context, state) => const CategoriasPantalla()),
    GoRoute(path: '/ciclo', builder: (context, state) => const CicloPantalla()),
    GoRoute(path: '/gastos-fijos', builder: (context, state) => const GastosFijosPantalla()),
    GoRoute(path: '/presupuestos', builder: (context, state) => const PresupuestosPantalla()),
    GoRoute(path: '/metas', builder: (context, state) => const MetasPantalla()),
    GoRoute(path: '/mensajes-no-entendidos', builder: (context, state) => const MensajesNoEntendidosPantalla()),
    GoRoute(path: '/correo', builder: (context, state) => const CorreoPantalla()),
    GoRoute(path: '/permisos', builder: (context, state) => const PermisosPantalla()),
    GoRoute(path: '/probar-lector', builder: (context, state) => const ProbarLectorPantalla()),
  ],
);

/// Las rutas de la app. Se crean una sola vez, mirando si la bienvenida ya se completó.
final enrutadorProvider = Provider<GoRouter>((ref) {
  final enrutador = crearEnrutador(
    mostrarBienvenida: !ref.read(ajustesProvider).bienvenidaCompletada,
  );
  ref.onDispose(enrutador.dispose);
  return enrutador;
});

/// Marco común de las 4 pestañas: contenido arriba y barra inferior fija abajo.
class Armazon extends StatelessWidget {
  const Armazon({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: shell,
      bottomNavigationBar: BarraNavegacion(
        indice: shell.currentIndex,
        alCambiar: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
        alAgregar: () => context.push('/agregar'),
      ),
    );
  }
}
