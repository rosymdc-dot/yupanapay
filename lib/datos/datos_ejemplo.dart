// Qué hace: crea las categorías y unos 34 movimientos FICTICIOS para ver la app funcionando.
//           Las fechas se calculan hacia atrás desde hoy, así siempre hay datos de dos meses.
// Lenguaje: Dart.
import 'package:flutter/material.dart';

import '../dominio/modelos.dart';

const categoriasEjemplo = <Categoria>[
  Categoria(id: 'comida', nombre: 'Comida', icono: Icons.restaurant_outlined, color: Color(0xFFF28C38), tipo: TipoMovimiento.gasto),
  Categoria(id: 'transporte', nombre: 'Transporte', icono: Icons.directions_bus_outlined, color: Color(0xFF3B82C4), tipo: TipoMovimiento.gasto),
  Categoria(id: 'estudios', nombre: 'Estudios', icono: Icons.menu_book_outlined, color: Color(0xFF540D6E), tipo: TipoMovimiento.gasto),
  Categoria(id: 'ocio', nombre: 'Ocio', icono: Icons.sports_esports_outlined, color: Color(0xFF9B5DE5), tipo: TipoMovimiento.gasto),
  Categoria(id: 'hogar', nombre: 'Hogar', icono: Icons.home_outlined, color: Color(0xFF3BCEAC), tipo: TipoMovimiento.gasto),
  Categoria(id: 'salud', nombre: 'Salud', icono: Icons.medication_outlined, color: Color(0xFFEE4266), tipo: TipoMovimiento.gasto),
  Categoria(id: 'ropa', nombre: 'Ropa', icono: Icons.checkroom_outlined, color: Color(0xFFFFD23F), tipo: TipoMovimiento.gasto),
  Categoria(id: 'otros', nombre: 'Otros', icono: Icons.add_circle_outline, color: Color(0xFF8A8A8A), tipo: TipoMovimiento.gasto),
  Categoria(id: 'sueldo', nombre: 'Sueldo', icono: Icons.work_outline, color: Color(0xFF0EAD69), tipo: TipoMovimiento.ingreso),
  Categoria(id: 'propina', nombre: 'Propina', icono: Icons.card_giftcard_outlined, color: Color(0xFF3BCEAC), tipo: TipoMovimiento.ingreso),
  Categoria(id: 'otros_ingresos', nombre: 'Otros ingresos', icono: Icons.savings_outlined, color: Color(0xFF7FB069), tipo: TipoMovimiento.ingreso),
];

/// Atajo interno para escribir cada movimiento de ejemplo en una línea.
Movimiento _m(
  DateTime hoy,
  int n,
  int diasAtras,
  int hora,
  int minuto,
  TipoMovimiento tipo,
  int centimos,
  String categoria,
  MetodoPago metodo,
  String nota, {
  String comercio = '',
  OrigenDato origen = OrigenDato.manual,
  bool fijo = false,
}) {
  final dia = DateTime(hoy.year, hoy.month, hoy.day).subtract(Duration(days: diasAtras));
  return Movimiento(
    id: 'ej$n',
    tipo: tipo,
    montoCentimos: centimos,
    categoriaId: categoria,
    fecha: DateTime(dia.year, dia.month, dia.day, hora, minuto),
    metodo: metodo,
    nota: nota,
    comercio: comercio,
    banco: bancoDeMetodo(metodo),
    origen: origen,
    esGastoFijo: fijo,
  );
}

List<Movimiento> crearMovimientosEjemplo(DateTime hoy) {
  const g = TipoMovimiento.gasto;
  const i = TipoMovimiento.ingreso;
  return [
    _m(hoy, 1, 0, 8, 10, g, 250, 'transporte', MetodoPago.efectivo, 'Pasaje a la universidad'),
    _m(hoy, 2, 0, 13, 5, g, 1200, 'comida', MetodoPago.yapePlin, 'Menú del día', comercio: 'Restaurante Doña Julia', origen: OrigenDato.notificacion),
    _m(hoy, 3, 1, 18, 40, g, 850, 'comida', MetodoPago.efectivo, 'Pan y fruta'),
    _m(hoy, 4, 1, 20, 15, g, 2990, 'ocio', MetodoPago.tarjeta, 'Suscripción de música', comercio: 'Música en línea', origen: OrigenDato.correo, fijo: true),
    _m(hoy, 5, 2, 7, 50, g, 500, 'transporte', MetodoPago.efectivo, 'Pasajes ida y vuelta'),
    _m(hoy, 6, 2, 12, 30, g, 1500, 'comida', MetodoPago.cuentaDni, 'Almuerzo', comercio: 'Cafetería central', origen: OrigenDato.sms),
    _m(hoy, 7, 3, 16, 0, g, 4500, 'estudios', MetodoPago.bancoNacion, 'Copias y anillado', comercio: 'Librería Minerva', origen: OrigenDato.sms),
    _m(hoy, 8, 4, 19, 20, g, 3800, 'salud', MetodoPago.yapePlin, 'Pastillas para la gripe', comercio: 'Botica del barrio', origen: OrigenDato.notificacion),
    _m(hoy, 9, 5, 21, 0, g, 2600, 'ocio', MetodoPago.yapePlin, 'Cine con amigos', origen: OrigenDato.notificacion),
    _m(hoy, 10, 6, 11, 15, g, 7990, 'ropa', MetodoPago.tarjeta, 'Polo y medias', comercio: 'Tienda de ropa'),
    _m(hoy, 11, 6, 9, 0, i, 5000, 'propina', MetodoPago.yapePlin, 'Propina de mi tía', origen: OrigenDato.notificacion),
    _m(hoy, 12, 7, 13, 10, g, 1350, 'comida', MetodoPago.efectivo, 'Menú'),
    _m(hoy, 13, 8, 10, 30, g, 6500, 'hogar', MetodoPago.bancoNacion, 'Recibo de luz', comercio: 'Servicio de luz', origen: OrigenDato.correo, fijo: true),
    _m(hoy, 14, 9, 17, 45, g, 900, 'otros', MetodoPago.efectivo, 'Recarga de celular'),
    _m(hoy, 15, 10, 8, 0, i, 150000, 'sueldo', MetodoPago.bancoNacion, 'Pago del mes', comercio: 'Mi trabajo', origen: OrigenDato.sms),
    _m(hoy, 16, 10, 14, 0, g, 45000, 'hogar', MetodoPago.bancoNacion, 'Alquiler del cuarto', origen: OrigenDato.sms, fijo: true),
    _m(hoy, 17, 11, 12, 50, g, 1800, 'comida', MetodoPago.yapePlin, 'Pollo a la brasa (mi parte)', origen: OrigenDato.notificacion),
    _m(hoy, 18, 12, 7, 40, g, 250, 'transporte', MetodoPago.efectivo, 'Pasaje'),
    // De aquí hacia abajo, casi todo cae en el mes anterior.
    _m(hoy, 19, 16, 13, 0, g, 1400, 'comida', MetodoPago.efectivo, 'Menú'),
    _m(hoy, 20, 19, 18, 30, g, 3500, 'estudios', MetodoPago.cuentaDni, 'Separata del curso', origen: OrigenDato.sms),
    _m(hoy, 21, 22, 20, 0, g, 5500, 'ocio', MetodoPago.yapePlin, 'Salida del sábado', origen: OrigenDato.notificacion),
    _m(hoy, 22, 25, 12, 40, g, 2200, 'comida', MetodoPago.yapePlin, 'Almuerzo con compañeros', origen: OrigenDato.notificacion),
    _m(hoy, 23, 28, 9, 15, g, 1000, 'transporte', MetodoPago.efectivo, 'Taxi compartido'),
    _m(hoy, 24, 31, 20, 15, g, 2990, 'ocio', MetodoPago.tarjeta, 'Suscripción de música', comercio: 'Música en línea', origen: OrigenDato.correo, fijo: true),
    _m(hoy, 25, 33, 15, 0, g, 12000, 'ropa', MetodoPago.tarjeta, 'Zapatillas', comercio: 'Tienda de deportes'),
    _m(hoy, 26, 35, 13, 20, g, 1600, 'comida', MetodoPago.efectivo, 'Menú y refresco'),
    _m(hoy, 27, 38, 10, 30, g, 7200, 'hogar', MetodoPago.bancoNacion, 'Recibo de luz', comercio: 'Servicio de luz', origen: OrigenDato.correo, fijo: true),
    _m(hoy, 28, 40, 8, 0, i, 150000, 'sueldo', MetodoPago.bancoNacion, 'Pago del mes', comercio: 'Mi trabajo', origen: OrigenDato.sms),
    _m(hoy, 29, 40, 14, 0, g, 45000, 'hogar', MetodoPago.bancoNacion, 'Alquiler del cuarto', origen: OrigenDato.sms, fijo: true),
    _m(hoy, 30, 42, 19, 0, g, 6000, 'salud', MetodoPago.efectivo, 'Consulta en el dentista'),
    _m(hoy, 31, 44, 12, 0, g, 9500, 'comida', MetodoPago.cuentaDni, 'Compras del mercado', origen: OrigenDato.sms),
    _m(hoy, 32, 46, 17, 30, g, 8000, 'estudios', MetodoPago.bancoNacion, 'Libro de consulta', comercio: 'Librería Minerva', origen: OrigenDato.sms),
    _m(hoy, 33, 48, 11, 0, i, 8000, 'otros_ingresos', MetodoPago.yapePlin, 'Venta de libros usados', origen: OrigenDato.notificacion),
    _m(hoy, 34, 50, 7, 45, g, 750, 'transporte', MetodoPago.efectivo, 'Pasajes'),
  ];
}
