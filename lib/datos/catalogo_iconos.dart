// Qué hace: lista de ÍCONOS que puede tener una categoría. En la base de datos se guarda
//           solo el nombre corto del ícono (por ejemplo "comida") y aquí se convierte en
//           el dibujo. Así la app puede crecer sin romper los datos ya guardados.
// Lenguaje: Dart (Flutter).
import 'package:flutter/material.dart';

/// Nombre corto -> ícono. Para ofrecer un ícono nuevo, se agrega una línea aquí.
const Map<String, IconData> catalogoIconos = {
  'comida': Icons.restaurant_outlined,
  'transporte': Icons.directions_bus_outlined,
  'estudios': Icons.menu_book_outlined,
  'ocio': Icons.sports_esports_outlined,
  'hogar': Icons.home_outlined,
  'salud': Icons.medication_outlined,
  'ropa': Icons.checkroom_outlined,
  'otros': Icons.add_circle_outline,
  'sueldo': Icons.work_outline,
  'regalo': Icons.card_giftcard_outlined,
  'ahorro': Icons.savings_outlined,
  'cafe': Icons.local_cafe_outlined,
  'mercado': Icons.shopping_cart_outlined,
  'servicios': Icons.lightbulb_outline,
  'celular': Icons.smartphone_outlined,
  'internet': Icons.wifi_outlined,
  'mascota': Icons.pets_outlined,
  'deporte': Icons.fitness_center_outlined,
  'viaje': Icons.flight_outlined,
  'auto': Icons.directions_car_outlined,
  'belleza': Icons.content_cut_outlined,
  'familia': Icons.family_restroom_outlined,
  'negocio': Icons.storefront_outlined,
  'banco': Icons.account_balance_outlined,
};

/// Ícono que se muestra si el nombre guardado ya no existe en el catálogo.
const IconData iconoPorDefecto = Icons.help_outline;

/// Convierte el nombre guardado en la base de datos en su ícono.
IconData iconoDeClave(String clave) => catalogoIconos[clave] ?? iconoPorDefecto;

/// Busca el nombre corto de un ícono (lo contrario de [iconoDeClave]).
String claveDeIcono(IconData icono) {
  for (final entrada in catalogoIconos.entries) {
    if (entrada.value == icono) return entrada.key;
  }
  return 'otros';
}
