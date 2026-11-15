// Qué hace: pruebas automáticas del formato de montos y fechas.
//           (Se llama widget_test.dart para reemplazar la prueba de ejemplo de Flutter.)
// Lenguaje: Dart. Se ejecutan con: flutter test
import 'package:flutter_test/flutter_test.dart';
import 'package:yupanapay/core/utilidades/formato.dart';
import 'package:yupanapay/dominio/modelos.dart';

void main() {
  group('formatoMonto', () {
    test('soles con dos decimales', () {
      expect(formatoMonto(2550), 'S/ 25.50');
      expect(formatoMonto(0), 'S/ 0.00');
      expect(formatoMonto(5), 'S/ 0.05');
    });

    test('separa los miles con coma', () {
      expect(formatoMonto(125050), 'S/ 1,250.50');
      expect(formatoMonto(100000000), 'S/ 1,000,000.00');
    });

    test('dólares y signos', () {
      expect(formatoMonto(1000, moneda: Moneda.dolares), r'US$ 10.00');
      expect(formatoMonto(-1200, conSigno: true), '-S/ 12.00');
      expect(formatoMonto(1200, conSigno: true), '+S/ 12.00');
    });
  });

  group('textoACentimos', () {
    test('acepta punto o coma', () {
      expect(textoACentimos('25.5'), 2550);
      expect(textoACentimos('25,50'), 2550);
      expect(textoACentimos('12'), 1200);
      expect(textoACentimos('0.1'), 10);
    });

    test('devuelve null si no es un número', () {
      expect(textoACentimos(''), isNull);
      expect(textoACentimos('abc'), isNull);
    });
  });

  group('fechas en español', () {
    final hoy = DateTime(2026, 11, 13, 15); // viernes

    test('Hoy, Ayer y fecha larga', () {
      expect(etiquetaDia(DateTime(2026, 11, 13, 8), hoy), 'Hoy');
      expect(etiquetaDia(DateTime(2026, 11, 12, 23), hoy), 'Ayer');
      expect(etiquetaDia(DateTime(2026, 11, 10), hoy), 'Martes 10 de noviembre');
    });

    test('fecha corta y hora', () {
      expect(fechaCorta(DateTime(2026, 11, 10)), '10 nov');
      expect(horaCorta(DateTime(2026, 11, 10, 9, 5)), '09:05');
    });
  });
}
