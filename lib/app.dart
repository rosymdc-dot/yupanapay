// Qué hace: configura la app (tema claro/oscuro, idioma español, navegación y bloqueo con PIN).
// Lenguaje: Dart (Flutter).
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/tema/app_tema.dart';
import 'ui/componentes/vigilante_avisos.dart';
import 'ui/estado/proveedores.dart';
import 'ui/navegacion/rutas.dart';
import 'ui/pantallas/bloqueo_pantalla.dart';

class YupanaPayApp extends ConsumerWidget {
  const YupanaPayApp({super.key, this.usarNunito = true});

  /// Solo las pruebas automáticas lo ponen en false (no tienen internet para bajar la letra).
  final bool usarNunito;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final modoOscuro = ref.watch(ajustesProvider.select((a) => a.modoOscuro));
    final moneda = ref.watch(ajustesProvider.select((a) => a.moneda));
    return MaterialApp.router(
      title: 'YupanaPay',
      debugShowCheckedModeBanner: false,
      theme: construirTema(Brightness.light, usarNunito: usarNunito),
      darkTheme: construirTema(Brightness.dark, usarNunito: usarNunito),
      themeMode: modoOscuro ? ThemeMode.dark : ThemeMode.light,
      locale: const Locale('es'),
      supportedLocales: const [Locale('es')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: ref.watch(enrutadorProvider),
      // Si hay PIN, la pantalla de bloqueo se pone encima de toda la app.
      // La "llave" con la moneda hace que, si cambias de moneda, todas las pantallas se
      // vuelvan a dibujar con el símbolo nuevo.
      builder: (context, child) => VigilanteDeAvisos(
        child: PuertaDeBloqueo(
          child: KeyedSubtree(key: ValueKey(moneda), child: child ?? const SizedBox.shrink()),
        ),
      ),
    );
  }
}
