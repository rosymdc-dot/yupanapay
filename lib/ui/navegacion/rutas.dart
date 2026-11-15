// Qué hace: define las RUTAS (qué pantalla se abre con cada dirección) usando go_router
//           y el "armazón" que mantiene fija la barra inferior.
// Lenguaje: Dart (Flutter).
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../dominio/modelos.dart';
import '../componentes/barra_navegacion.dart';
import '../pantallas/agregar_movimiento_pantalla.dart';
import '../pantallas/ajustes_pantalla.dart';
import '../pantallas/estadisticas_pantalla.dart';
import '../pantallas/historial_pantalla.dart';
import '../pantallas/inicio_pantalla.dart';
import '../pantallas/onboarding_pantalla.dart';
import '../pantallas/proximamente_pantalla.dart';
import '../pantallas/sistema_diseno_pantalla.dart';
import '../pantallas/tutorial_pantalla.dart';

final enrutador = GoRouter(
  // Fase 0: la bienvenida aparece cada vez que se abre la app porque aún no se guarda
  // nada en el celular. En la Fase 1 solo aparecerá la primera vez.
  initialLocation: '/bienvenida',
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
        return AgregarMovimientoPantalla(existente: extra is Movimiento ? extra : null);
      },
    ),
    GoRoute(
      path: '/proximamente/:seccion',
      builder: (context, state) =>
          ProximamentePantalla(seccion: state.pathParameters['seccion'] ?? ''),
    ),
    GoRoute(path: '/sistema-diseno', builder: (context, state) => const SistemaDisenoPantalla()),
  ],
);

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
