// Qué hace: pruebas automáticas de los cálculos financieros (totales, categorías,
//           comparación de meses, disponible por día y tendencia).
// Lenguaje: Dart. Se ejecutan con: flutter test
import 'package:flutter_test/flutter_test.dart';
import 'package:yupanapay/datos/datos_ejemplo.dart';
import 'package:yupanapay/dominio/calculos.dart';
import 'package:yupanapay/dominio/modelos.dart';

Movimiento mov(String id, TipoMovimiento tipo, int centimos, String categoria, DateTime fecha) {
  return Movimiento(
    id: id,
    tipo: tipo,
    montoCentimos: centimos,
    categoriaId: categoria,
    fecha: fecha,
    metodo: MetodoPago.efectivo,
  );
}

void main() {
  const g = TipoMovimiento.gasto;
  const i = TipoMovimiento.ingreso;
  final hoy = DateTime(2026, 11, 13, 10);
  final lista = [
    mov('1', g, 1000, 'comida', DateTime(2026, 11, 13, 9)),
    mov('2', g, 2500, 'transporte', DateTime(2026, 11, 2)),
    mov('3', g, 500, 'comida', DateTime(2026, 11, 2)),
    mov('4', i, 100000, 'sueldo', DateTime(2026, 11, 1)),
    mov('5', g, 3000, 'comida', DateTime(2026, 10, 5)),
    mov('6', g, 4000, 'ocio', DateTime(2026, 10, 28)),
  ];

  test('totales de gastos e ingresos', () {
    expect(totalGastos(lista), 11000);
    expect(totalIngresos(lista), 100000);
  });

  test('delMes y entreFechas', () {
    expect(delMes(lista, hoy).length, 4);
    expect(entreFechas(lista, DateTime(2026, 11, 2), DateTime(2026, 11, 2)).length, 2);
    expect(entreFechas(lista, hoy, hoy).length, 1);
  });

  test('gasto por categoría y por día (no cuenta ingresos)', () {
    final porCategoria = gastoPorCategoria(delMes(lista, hoy));
    expect(porCategoria, {'comida': 1500, 'transporte': 2500});
    expect(gastoPorDia(lista)[DateTime(2026, 11, 2)], 3000);
  });

  test('días del mes, inicio de semana y disponible por día', () {
    expect(diasDelMes(DateTime(2026, 2, 10)), 28);
    expect(diasDelMes(DateTime(2028, 2, 10)), 29);
    expect(inicioDeSemana(hoy), DateTime(2026, 11, 9)); // lunes
    // Del 13 al 30 de noviembre quedan 18 días contando hoy.
    expect(disponiblePorDia(18000, hoy), 1000);
    expect(disponiblePorDia(-500, hoy), 0);
    // Apartando una parte del mes, el gasto diario baja.
    expect(disponiblePorDia(18000, hoy, apartarCentimos: 9000), 500);
    // Si lo que queda no alcanza para lo que se quiere guardar, no hay nada por día.
    expect(disponiblePorDia(18000, hoy, apartarCentimos: 18000), 0);
    expect(disponiblePorDia(18000, hoy, apartarCentimos: 25000), 0);
    // Un monto negativo por error no aumenta lo disponible.
    expect(disponiblePorDia(18000, hoy, apartarCentimos: -5000), 1000);
    // Los gastos fijos que faltan pagar también se descuentan antes de repartir.
    expect(disponiblePorDia(18000, hoy, porPagarCentimos: 9000), 500);
    expect(disponiblePorDia(18000, hoy, apartarCentimos: 4500, porPagarCentimos: 4500), 500);
    expect(disponiblePorDia(18000, hoy, porPagarCentimos: 20000), 0);
    expect(disponiblePorDia(18000, hoy, porPagarCentimos: -5000), 1000);
  });

  test('comparación del mes actual contra el anterior', () {
    final comp = compararMeses(lista, hoy);
    expect(comp.totalActual, 4000);
    expect(comp.totalAnterior, 7000);
    expect(comp.diferencia, -3000);
    expect(comp.porcentaje, closeTo(-42.86, 0.01));
    expect(comp.esParcial, isTrue);
    expect(comp.hayDosMeses, isTrue);
    expect(comp.mesAnterior, DateTime(2026, 10, 1));
  });

  test('comparación con el mismo número de días', () {
    final comp = compararMeses(lista, hoy, mismosDias: true);
    expect(comp.totalAnterior, 3000); // solo cuenta hasta el día 13 de octubre
  });

  test('comparación en enero mira diciembre del año anterior', () {
    final comp = compararMeses(const [], DateTime(2027, 1, 15));
    expect(comp.mesAnterior, DateTime(2026, 12, 1));
    expect(comp.hayDosMeses, isFalse);
    expect(comp.porcentaje, isNull);
  });

  test('línea de tendencia', () {
    final (sube, inicio) = lineaDeTendencia([1, 2, 3, 4]);
    expect(sube, closeTo(1, 0.0001));
    expect(inicio, closeTo(1, 0.0001));
    final (plana, _) = lineaDeTendencia([5, 5, 5]);
    expect(plana, closeTo(0, 0.0001));
    expect(lineaDeTendencia([]), (0.0, 0.0));
  });

  test('los datos de ejemplo cubren dos meses y tienen al menos 30 movimientos', () {
    final ejemplos = crearMovimientosEjemplo(hoy);
    expect(ejemplos.length, greaterThanOrEqualTo(30));
    expect(compararMeses(ejemplos, hoy).hayDosMeses, isTrue);
    expect(ejemplos.map((m) => m.id).toSet().length, ejemplos.length); // ids únicos
  });
}
