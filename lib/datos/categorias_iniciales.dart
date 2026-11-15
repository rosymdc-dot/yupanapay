// Qué hace: las CATEGORÍAS con las que empieza la app la primera vez que se abre.
//           Se copian a la base de datos una sola vez; después el usuario manda.
// Lenguaje: Dart (Flutter).
import 'package:flutter/material.dart';

import '../dominio/modelos.dart';
import 'catalogo_iconos.dart';

/// Una categoría inicial, con el nombre corto de su ícono (ver catalogo_iconos.dart).
class CategoriaInicial {
  const CategoriaInicial(this.id, this.nombre, this.iconoClave, this.color, this.tipo);

  final String id;
  final String nombre;
  final String iconoClave;
  final Color color;
  final TipoMovimiento tipo;

  Categoria aCategoria() => Categoria(
        id: id,
        nombre: nombre,
        icono: iconoDeClave(iconoClave),
        color: color,
        tipo: tipo,
      );
}

const categoriasIniciales = <CategoriaInicial>[
  CategoriaInicial('comida', 'Comida', 'comida', Color(0xFFF28C38), TipoMovimiento.gasto),
  CategoriaInicial('transporte', 'Transporte', 'transporte', Color(0xFF3B82C4), TipoMovimiento.gasto),
  CategoriaInicial('estudios', 'Estudios', 'estudios', Color(0xFF540D6E), TipoMovimiento.gasto),
  CategoriaInicial('ocio', 'Ocio', 'ocio', Color(0xFF9B5DE5), TipoMovimiento.gasto),
  CategoriaInicial('hogar', 'Hogar', 'hogar', Color(0xFF3BCEAC), TipoMovimiento.gasto),
  CategoriaInicial('salud', 'Salud', 'salud', Color(0xFFEE4266), TipoMovimiento.gasto),
  CategoriaInicial('ropa', 'Ropa', 'ropa', Color(0xFFFFD23F), TipoMovimiento.gasto),
  CategoriaInicial('otros', 'Otros', 'otros', Color(0xFF8A8A8A), TipoMovimiento.gasto),
  CategoriaInicial('sueldo', 'Sueldo', 'sueldo', Color(0xFF0EAD69), TipoMovimiento.ingreso),
  CategoriaInicial('propina', 'Propina', 'regalo', Color(0xFF3BCEAC), TipoMovimiento.ingreso),
  CategoriaInicial('otros_ingresos', 'Otros ingresos', 'ahorro', Color(0xFF7FB069), TipoMovimiento.ingreso),
];
