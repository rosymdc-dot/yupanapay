// Qué hace: PRUEBAS de lo que la persona escribe al responder "¿En qué fue?": cuándo un número
//           es el monto y cuándo no, y que el nombre de una categoría se reconozca aunque venga
//           con otras palabras. Los datos son inventados.
// Lenguaje: Dart (flutter_test).
import 'package:flutter/painting.dart' show Color;
import 'package:flutter_test/flutter_test.dart';
import 'package:yupanapay/datos/categorias_iniciales.dart';
import 'package:yupanapay/dominio/clasificador/clasificador.dart';
import 'package:yupanapay/dominio/modelos.dart';
import 'package:yupanapay/dominio/respuesta_escrita.dart';

void main() {
  test('es el monto si tiene dos decimales, "S/" o "soles"', () {
    const esperado = {
      '18.50 almuerzo': 1850,
      'almuerzo 18,50': 1850,
      'S/ 18 almuerzo': 1800,
      's/.18.5 almuerzo': 1850,
      'almuerzo 18 soles': 1800,
      '18.50': 1850,
      'Almuerzo: 18.50.': 1850,
      'cuarto 1,250.00': 125000,
    };
    esperado.forEach((texto, centimos) => expect(montoDeLoEscrito(texto), centimos, reason: texto));
  });

  test('no se cambia el monto si no está claro', () {
    const dudosos = [
      '', 'almuerzo', '2 panes', '18 almuerzo', '18.5 almuerzo', '3 panes a 1.50', '2 panes 3.50', '2 panes S/ 3', '3 y 4.5', '500.00ml agua 3', //
      '10.00 y 5.00', '2 x 3.50', 'debo 20.00', 'me devolvieron 5.00', '18.50 dólares', '¿18.50?', '0.00 pan',
    ];
    for (final texto in dudosos) {
      expect(montoDeLoEscrito(texto), isNull, reason: texto);
    }
  });

  group('La categoría', () {
    final categorias = [
      for (final c in categoriasIniciales)
        if (c.tipo == TipoMovimiento.gasto) c.aCategoria(),
      const CategoriaInicial('casa', 'Comida de casa', 'comida', Color(0xFF7FB069), TipoMovimiento.gasto)
          .aCategoria(),
    ];
    final clasificador = Clasificador(categoriasDisponibles: categorias.map((c) => c.id));
    String? categoria(String texto) =>
        categoriaDeLoEscrito(texto, clasificador: clasificador, categorias: categorias);

    test('se reconoce por su nombre aunque venga con otras palabras', () {
      expect(categoria('comida con Ana'), 'comida');
      expect(categoria('18.50 salud'), 'salud');
      expect(categoria('para el TRANSPORTE de hoy'), 'transporte');
      expect(categoria('comida en el cine'), 'comida', reason: 'el nombre pesa más que una palabra suelta');
      expect(categoria('comida de casa rica'), 'casa', reason: 'el nombre más largo es más preciso');
    });

    test('solo cuentan palabras enteras, y "otros" no le gana a una pista', () {
      expect(categoria('comidas'), isNull);
      expect(categoria('otros pasajes'), 'transporte');
      expect(categoria('otros'), 'otros');
    });
  });
}

