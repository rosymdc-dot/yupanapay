// Qué hace: configura la app (tema claro/oscuro, idioma español, navegación y bloqueo con PIN).
// Lenguaje: Dart (Flutter).
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/tema/app_tema.dart';
import 'ui/estado/proveedores.dart';
import 'ui/navegacion/rutas.dart';
import 'ui/pantallas/bloqueo_pantalla.dart';

class YupanaPayApp extends ConsumerWidget {
  const YupanaPayApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final modoOscuro = ref.watch(ajustesProvider.select((a) => a.modoOscuro));
    return MaterialApp.router(
      title: 'YupanaPay',
      debugShowCheckedModeBanner: false,
      theme: construirTema(Brightness.light),
      darkTheme: construirTema(Brightness.dark),
      themeMode: modoOscuro ? ThemeMode.dark : ThemeMode.light,
      locale: const Locale('es'),
      supportedLocales: const [Locale('es')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: ref.watch(enrutadorProvider),
      // Si hay PIN, la pantalla de bloqueo se pone encima de toda la app.
      builder: (context, child) => PuertaDeBloqueo(child: child ?? const SizedBox.shrink()),
    );
  }
}
