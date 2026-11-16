// Qué hace: arma el TEMA de Flutter (Material 3) con la paleta, la tipografía Nunito
//           y el estilo de los botones. Sirve para modo claro y modo oscuro.
// Lenguaje: Dart (Flutter).
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colores.dart';
import 'app_medidas.dart';

ThemeData construirTema(Brightness brillo, {bool usarNunito = true}) {
  final c = brillo == Brightness.light ? AppColores.claro : AppColores.oscuro;

  final esquema = ColorScheme.fromSeed(seedColor: Paleta.indigo, brightness: brillo).copyWith(
    primary: c.primario,
    onPrimary: c.sobrePrimario,
    secondary: c.ahorro,
    error: c.gasto,
    surface: c.fondo,
    onSurface: c.texto,
    surfaceTint: Colors.transparent,
  );

  // Tipografía: Nunito. Mínimo 14 px; cuerpo 16 px; montos grandes y en negrita.
  // Los archivos de la letra están en assets/google_fonts/; no se bajan de internet.
  // (usarNunito: false se usa en las pruebas automáticas, que traen su propia letra.)
  final letraBase = ThemeData(brightness: brillo).textTheme;
  final base = (usarNunito ? GoogleFonts.nunitoTextTheme(letraBase) : letraBase)
      .apply(bodyColor: c.texto, displayColor: c.texto);
  final textos = base.copyWith(
    displaySmall: base.displaySmall?.copyWith(fontSize: 38, fontWeight: FontWeight.w800, height: 1.1),
    headlineMedium: base.headlineMedium?.copyWith(fontSize: 28, fontWeight: FontWeight.w800),
    headlineSmall: base.headlineSmall?.copyWith(fontSize: 24, fontWeight: FontWeight.w800),
    titleLarge: base.titleLarge?.copyWith(fontSize: 20, fontWeight: FontWeight.w800),
    titleMedium: base.titleMedium?.copyWith(fontSize: 18, fontWeight: FontWeight.w700),
    titleSmall: base.titleSmall?.copyWith(fontSize: 16, fontWeight: FontWeight.w700),
    bodyLarge: base.bodyLarge?.copyWith(fontSize: 16, height: 1.4),
    bodyMedium: base.bodyMedium?.copyWith(fontSize: 16, height: 1.4),
    bodySmall: base.bodySmall?.copyWith(fontSize: 14, height: 1.35, color: c.textoSecundario),
    labelLarge: base.labelLarge?.copyWith(fontSize: 16, fontWeight: FontWeight.w700),
    labelMedium: base.labelMedium?.copyWith(fontSize: 14, fontWeight: FontWeight.w600),
    labelSmall: base.labelSmall?.copyWith(fontSize: 14, fontWeight: FontWeight.w600),
  );

  final formaBoton = RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radios.boton));

  return ThemeData(
    useMaterial3: true,
    brightness: brillo,
    colorScheme: esquema,
    scaffoldBackgroundColor: c.fondo,
    canvasColor: c.fondo,
    dividerColor: c.borde,
    textTheme: textos,
    extensions: <ThemeExtension<dynamic>>[c],
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: c.primario,
        foregroundColor: c.sobrePrimario,
        minimumSize: const Size(64, Tamano.altoBoton),
        shape: formaBoton,
        textStyle: textos.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: c.primarioTexto,
        minimumSize: const Size(64, Tamano.altoBoton),
        side: BorderSide(color: c.primarioTexto, width: 1.5),
        shape: formaBoton,
        textStyle: textos.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: c.primarioTexto,
        minimumSize: const Size(48, 48),
        textStyle: textos.labelLarge,
      ),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
