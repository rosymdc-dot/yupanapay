// Qué hace: define los TOKENS DE COLOR de YupanaPay (modo claro y modo oscuro).
//           Todas las pantallas leen los colores desde aquí con `context.colores`.
// Lenguaje: Dart (Flutter).
import 'package:flutter/material.dart';

/// Paleta base pedida para la app (valores exactos).
class Paleta {
  Paleta._();
  static const indigo = Color(0xFF540D6E);
  static const watermelon = Color(0xFFEE4266);
  static const goldenPollen = Color(0xFFFFD23F);
  static const turquoise = Color(0xFF3BCEAC);
  static const jungleGreen = Color(0xFF0EAD69);
  static const fondo = Color(0xFFFFFFFF);
  static const texto = Color(0xFF2B2B2B);
  static const textoSecundario = Color(0xFF8A8A8A);
  static const borde = Color(0xFFECECEC);

  // Variantes más oscuras, SOLO para texto pequeño sobre fondo blanco.
  // Los colores originales no alcanzan el contraste WCAG AA (4.5:1) como texto:
  // watermelon 3.75, jungle-green 2.92, turquoise 1.98, texto-secundario 3.45.
  static const watermelonTexto = Color(0xFFC81E45); // 5.63:1
  static const jungleGreenTexto = Color(0xFF0A7A4B); // 5.39:1
  static const turquoiseTexto = Color(0xFF1B7F69); // 4.90:1
  static const textoSecundarioAA = Color(0xFF6B6B6B); // 5.33:1
}

/// Colores "con significado" (semánticos). Cambian solos entre claro y oscuro.
@immutable
class AppColores extends ThemeExtension<AppColores> {
  const AppColores({
    required this.fondo,
    required this.superficie,
    required this.borde,
    required this.texto,
    required this.textoSecundario,
    required this.decorativo,
    required this.primario,
    required this.sobrePrimario,
    required this.primarioTexto,
    required this.gasto,
    required this.gastoTexto,
    required this.ingreso,
    required this.ingresoTexto,
    required this.ahorro,
    required this.ahorroTexto,
    required this.acento,
    required this.sobreAcento,
  });

  final Color fondo; // fondo de toda la app
  final Color superficie; // tarjetas
  final Color borde; // bordes y separadores
  final Color texto; // texto principal
  final Color textoSecundario; // fechas, etiquetas (cumple AA)
  final Color decorativo; // gris original #8a8a8a: íconos y adornos, no texto
  final Color primario; // relleno principal (header, botón, tarjeta de Inicio)
  final Color sobrePrimario; // texto encima del relleno principal
  final Color primarioTexto; // títulos destacados sobre el fondo
  final Color gasto; // relleno de egresos / alertas
  final Color gastoTexto; // texto de egresos
  final Color ingreso; // relleno de ingresos / éxito
  final Color ingresoTexto; // texto de ingresos
  final Color ahorro; // relleno de ahorro y metas
  final Color ahorroTexto; // texto de ahorro
  final Color acento; // golden-pollen: insignias y datos a destacar
  final Color sobreAcento; // texto encima de golden-pollen (siempre oscuro)

  static const claro = AppColores(
    fondo: Paleta.fondo,
    superficie: Paleta.fondo,
    borde: Paleta.borde,
    texto: Paleta.texto,
    textoSecundario: Paleta.textoSecundarioAA,
    decorativo: Paleta.textoSecundario,
    primario: Paleta.indigo,
    sobrePrimario: Colors.white,
    primarioTexto: Paleta.indigo,
    gasto: Paleta.watermelon,
    gastoTexto: Paleta.watermelonTexto,
    ingreso: Paleta.jungleGreen,
    ingresoTexto: Paleta.jungleGreenTexto,
    ahorro: Paleta.turquoise,
    ahorroTexto: Paleta.turquoiseTexto,
    acento: Paleta.goldenPollen,
    sobreAcento: Paleta.texto,
  );

  static const oscuro = AppColores(
    fondo: Color(0xFF14101A),
    superficie: Color(0xFF1F1826),
    borde: Color(0xFF33283D),
    texto: Color(0xFFF3EEF6),
    textoSecundario: Color(0xFFB5ABBD),
    decorativo: Color(0xFF8A8A8A),
    primario: Color(0xFF7A2B99),
    sobrePrimario: Colors.white,
    primarioTexto: Color(0xFFD9A6EE),
    gasto: Paleta.watermelon,
    gastoTexto: Color(0xFFFF6B88),
    ingreso: Paleta.jungleGreen,
    ingresoTexto: Color(0xFF3DD68C),
    ahorro: Paleta.turquoise,
    ahorroTexto: Paleta.turquoise,
    acento: Paleta.goldenPollen,
    sobreAcento: Paleta.texto,
  );

  @override
  AppColores copyWith() => this;

  @override
  AppColores lerp(ThemeExtension<AppColores>? other, double t) {
    if (other is! AppColores) return this;
    return t < 0.5 ? this : other;
  }
}

/// Atajo: `context.colores.primario`.
extension ColoresDelContexto on BuildContext {
  AppColores get colores => Theme.of(this).extension<AppColores>() ?? AppColores.claro;
}
