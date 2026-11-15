// Qué hace: define los TOKENS DE ESPACIADO, radios y tamaños mínimos de la app.
// Lenguaje: Dart (Flutter).

/// Espacios (en píxeles lógicos). Usar siempre estos valores, no números sueltos.
class Espacio {
  Espacio._();
  static const double xs = 4;
  static const double s = 8;
  static const double m = 12;
  static const double l = 16;
  static const double xl = 20;
  static const double xxl = 28;
  static const double pantalla = 20; // margen lateral de las pantallas
}

/// Radios de las esquinas redondeadas.
class Radios {
  Radios._();
  static const double chip = 24;
  static const double tarjeta = 16;
  static const double boton = 16;
  static const double campo = 14;
}

/// Tamaños mínimos para tocar cómodamente con el pulgar.
class Tamano {
  Tamano._();
  static const double altoBoton = 52; // mínimo pedido: 48
  static const double altoChip = 44;
  static const double anchoMaximo = 520; // en tablets, el contenido no se estira más que esto
}
