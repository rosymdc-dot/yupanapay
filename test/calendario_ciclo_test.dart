// Qué hace: PRUEBAS del calendario del ciclo: qué día es en Lima, cuándo cae el próximo
//           depósito y cuántos días faltan. Un error de un día no se ve en la pantalla, solo
//           hace que el saldo diario salga mal; por eso cada caso raro tiene su prueba.
// Lenguaje: Dart (flutter_test).
import 'package:flutter_test/flutter_test.dart';
import 'package:yupanapay/dominio/calendario_ciclo.dart';

/// Un día del calendario de Lima.
DateTime _dia(int anio, int mes, int dia) => DateTime.utc(anio, mes, dia);

/// Un momento según el reloj de Lima. Se arma en UTC (5 horas más) para que la prueba dé lo
/// mismo en una computadora de cualquier país.
DateTime _lima(int anio, int mes, int dia, [int hora = 0, int minuto = 0]) =>
    DateTime.utc(anio, mes, dia, hora + 5, minuto);

void main() {
  group('Próximo depósito', () {
    test('con día 31 cae en el último día de febrero', () {
      expect(proximoDeposito(_dia(2026, 1, 31), 31), _dia(2026, 2, 28));
    });

    test('con día 31 respeta el año bisiesto', () {
      expect(proximoDeposito(_dia(2028, 1, 31), 29), _dia(2028, 2, 29));
      expect(proximoDeposito(_dia(2028, 1, 31), 31), _dia(2028, 2, 29));
    });

    test('nunca se salta un mes', () {
      // El recorte de febrero al 28 no arrastra a marzo: vuelve al 31.
      final esperados = [
        _dia(2026, 1, 31),
        _dia(2026, 2, 28),
        _dia(2026, 3, 31),
        _dia(2026, 4, 30),
        _dia(2026, 5, 31),
        _dia(2026, 6, 30),
      ];
      var fecha = _dia(2025, 12, 31);
      for (final esperado in esperados) {
        fecha = proximoDeposito(fecha, 31);
        expect(fecha, esperado);
      }
    });

    test('siempre es posterior a la fecha dada', () {
      // Parado sobre el 5, el próximo es el 5 del otro mes, no hoy.
      expect(proximoDeposito(_dia(2026, 10, 5), 5), _dia(2026, 11, 5));
      expect(proximoDeposito(_dia(2026, 10, 6), 5), _dia(2026, 11, 5));
    });

    test('con un día normal a lo largo de varios meses', () {
      expect(proximoDeposito(_dia(2026, 10, 1), 5), _dia(2026, 10, 5));
      expect(proximoDeposito(_dia(2026, 10, 4), 5), _dia(2026, 10, 5));
      expect(proximoDeposito(_dia(2026, 10, 17), 5), _dia(2026, 11, 5));
    });

    test('cruza el cambio de año', () {
      expect(proximoDeposito(_dia(2026, 12, 10), 5), _dia(2027, 1, 5));
      expect(proximoDeposito(_dia(2026, 12, 5), 5), _dia(2027, 1, 5));
      expect(proximoDeposito(_dia(2026, 12, 31), 31), _dia(2027, 1, 31));
    });

    test('rechaza un día fuera de 1 a 31', () {
      for (final dia in [0, 32, -1]) {
        expect(() => proximoDeposito(_dia(2026, 10, 17), dia), throwsRangeError);
      }
    });

    test('acepta los extremos del rango', () {
      expect(proximoDeposito(_dia(2026, 10, 17), 1), _dia(2026, 11, 1));
      expect(proximoDeposito(_dia(2026, 10, 17), 31), _dia(2026, 10, 31));
    });

    test('fin de mes: con día 30 o 31, un mes de 30 días paga el 30', () {
      expect(proximoDeposito(_dia(2026, 11, 29), 31), _dia(2026, 11, 30));
      expect(proximoDeposito(_dia(2026, 11, 30), 31), _dia(2026, 12, 31));
      expect(proximoDeposito(_dia(2026, 11, 30), 30), _dia(2026, 12, 30));
    });
  });

  group('Depósito anterior', () {
    test('es el último que ya ocurrió', () {
      expect(depositoAnterior(_dia(2026, 10, 17), 5), _dia(2026, 10, 5));
      // El mismo día del depósito, el anterior es hoy.
      expect(depositoAnterior(_dia(2026, 10, 5), 5), _dia(2026, 10, 5));
      expect(depositoAnterior(_dia(2026, 10, 3), 5), _dia(2026, 9, 5));
    });

    test('con día 31 no se salta enero', () {
      expect(depositoAnterior(_dia(2026, 2, 15), 31), _dia(2026, 1, 31));
      expect(depositoAnterior(_dia(2026, 3, 1), 31), _dia(2026, 2, 28));
    });

    test('cruza el cambio de año hacia atrás', () {
      expect(depositoAnterior(_dia(2026, 1, 15), 31), _dia(2025, 12, 31));
    });

    test('también valida el día', () {
      expect(() => depositoAnterior(_dia(2026, 10, 17), 32), throwsRangeError);
    });

    test('en año bisiesto, el 1 de marzo el anterior es el 29 de febrero', () {
      expect(depositoAnterior(_dia(2028, 3, 1), 31), _dia(2028, 2, 29));
    });
  });

  group('Próximo depósito después de cobrar', () {
    test('un depósito adelantado no abre un ciclo de dos días', () {
      // Entró el 3 y se esperaba el 5: el del 5 es el que acaba de llegar.
      expect(proximoDepositoTrasCobrar(_dia(2026, 10, 3), 5), _dia(2026, 11, 5));
    });

    test('cobrar el día esperado, o con retraso, deja el siguiente para el otro mes', () {
      expect(proximoDepositoTrasCobrar(_dia(2026, 10, 5), 5), _dia(2026, 11, 5));
      expect(proximoDepositoTrasCobrar(_dia(2026, 10, 8), 5), _dia(2026, 11, 5));
    });

    test('más de una semana de adelanto ya es otro cobro', () {
      expect(proximoDepositoTrasCobrar(_dia(2026, 10, 1), 25), _dia(2026, 10, 25));
      // Justo 7 días antes todavía es el mismo depósito; 8 días antes, ya no.
      expect(proximoDepositoTrasCobrar(_dia(2026, 10, 18), 25), _dia(2026, 11, 25));
      expect(proximoDepositoTrasCobrar(_dia(2026, 10, 17), 25), _dia(2026, 10, 25));
    });

    test('el adelanto puede cruzar de mes y de año', () {
      expect(proximoDepositoTrasCobrar(_dia(2026, 10, 29), 1), _dia(2026, 12, 1));
      expect(proximoDepositoTrasCobrar(_dia(2026, 12, 30), 2), _dia(2027, 2, 2));
      // 7 días antes todavía es el mismo depósito; 8 días antes, ya no.
      expect(proximoDepositoTrasCobrar(_dia(2026, 10, 25), 1), _dia(2026, 12, 1));
      expect(proximoDepositoTrasCobrar(_dia(2026, 10, 24), 1), _dia(2026, 11, 1));
    });

    test('un cobro normal de fin de mes no se salta un mes', () {
      expect(proximoDepositoTrasCobrar(_dia(2026, 2, 28), 31), _dia(2026, 3, 31));
      expect(proximoDepositoTrasCobrar(_dia(2026, 10, 31), 30), _dia(2026, 11, 30));
      // Adelanto de lo del 31 de enero: el siguiente es el último día de febrero.
      expect(proximoDepositoTrasCobrar(_dia(2026, 1, 29), 31), _dia(2026, 2, 28));
    });

    test('con día 31 también respeta el último día del mes', () {
      expect(proximoDepositoTrasCobrar(_dia(2026, 1, 31), 31), _dia(2026, 2, 28));
      expect(proximoDepositoTrasCobrar(_dia(2028, 1, 31), 31), _dia(2028, 2, 29));
    });

    test('también valida el día', () {
      expect(() => proximoDepositoTrasCobrar(_dia(2026, 10, 17), 0), throwsRangeError);
    });
  });

  group('Días que faltan y días del ciclo', () {
    test('los días que faltan incluyen hoy y nunca bajan de 1', () {
      final ahora = _lima(2026, 10, 17, 10);
      expect(diasRestantes(ahora, _dia(2026, 10, 18)), 1); // entra mañana
      expect(diasRestantes(ahora, _dia(2026, 10, 17)), 1); // entra hoy
      expect(diasRestantes(ahora, _dia(2026, 10, 10)), 1); // ya debió entrar
      // 14 días para terminar octubre y 5 de noviembre.
      expect(diasRestantes(ahora, _dia(2026, 11, 5)), 19);
    });

    test('la hora no cambia los días que faltan; la medianoche de Lima sí', () {
      final deposito = _dia(2026, 11, 5);
      expect(diasRestantes(_lima(2026, 10, 17, 0, 1), deposito), 19);
      expect(diasRestantes(_lima(2026, 10, 17, 23, 59), deposito), 19);
      expect(diasRestantes(_lima(2026, 10, 18, 0, 1), deposito), 18);
    });

    test('los días del ciclo se cuentan de depósito a depósito', () {
      expect(diasDelCiclo(_dia(2026, 10, 5), _dia(2026, 11, 5)), 31);
      expect(diasDelCiclo(_dia(2026, 2, 5), _dia(2026, 3, 5)), 28);
      expect(diasDelCiclo(_dia(2028, 2, 5), _dia(2028, 3, 5)), 29); // bisiesto
      expect(diasDelCiclo(_dia(2026, 10, 5), _dia(2026, 10, 5)), 1); // nunca 0
    });

    test('del 31 de enero al depósito de febrero', () {
      expect(diasDelCiclo(_dia(2026, 1, 31), _dia(2026, 2, 28)), 28);
      expect(diasDelCiclo(_dia(2028, 1, 31), _dia(2028, 2, 29)), 29);
    });
  });

  group('Hora de Lima', () {
    test('un mismo momento es el mismo día en UTC, en otra zona o en la del celular', () {
      // Las 23:30 del 17 de octubre en Lima, escritas de cuatro maneras.
      final formas = [
        DateTime.parse('2026-10-17T23:30:00-05:00'),
        DateTime.parse('2026-10-18T04:30:00Z'),
        DateTime.parse('2026-10-18T13:30:00+09:00'), // Tokio
        DateTime.parse('2026-10-18T04:30:00Z').toLocal(),
      ];
      for (final momento in formas) {
        expect(diaDeLima(momento), _dia(2026, 10, 17));
        expect(diasRestantes(momento, _dia(2026, 11, 5)), 19);
      }
    });

    test('el día es el de Lima y no el de UTC', () {
      expect(diaDeLima(DateTime.parse('2026-10-18T04:59:59.999Z')), _dia(2026, 10, 17));
      // Un milisegundo después ya es medianoche en Lima.
      expect(diaDeLima(DateTime.parse('2026-10-18T05:00:00Z')), _dia(2026, 10, 18));
      expect(diaDeLima(DateTime.parse('2026-10-18T02:00:00Z')), _dia(2026, 10, 17));
    });

    test('el día empieza a la medianoche de Lima', () {
      final inicio = inicioDelDia(_dia(2026, 10, 18));
      expect(inicio, DateTime.parse('2026-10-18T05:00:00Z'));
      expect(diaDeLima(inicio), _dia(2026, 10, 18));
      expect(diaDeLima(inicio.subtract(const Duration(milliseconds: 1))), _dia(2026, 10, 17));
    });

    test('Lima está 5 horas detrás de UTC todo el año', () {
      expect(inicioDelDia(_dia(2026, 1, 15)), DateTime.parse('2026-01-15T05:00:00Z'));
      expect(inicioDelDia(_dia(2026, 7, 15)), DateTime.parse('2026-07-15T05:00:00Z'));
    });

    test('fin de mes, fin de año y 29 de febrero a las 23:59 de Lima', () {
      expect(diaDeLima(_lima(2026, 10, 31, 23, 59)), _dia(2026, 10, 31));
      expect(diaDeLima(_lima(2026, 12, 31, 23, 59)), _dia(2026, 12, 31));
      expect(diaDeLima(_lima(2028, 2, 29, 23, 59)), _dia(2028, 2, 29));
    });

    test('avisa si recibe un momento donde va un día', () {
      // Una hora cualquiera, o la medianoche del celular: las dos correrían la cuenta.
      expect(() => proximoDeposito(_lima(2026, 10, 17, 10), 5), throwsArgumentError);
      expect(() => proximoDeposito(DateTime(2026, 10, 17), 5), throwsArgumentError);
      expect(() => depositoAnterior(DateTime(2026, 10, 17), 5), throwsArgumentError);
      expect(() => proximoDepositoTrasCobrar(DateTime(2026, 10, 17), 5), throwsArgumentError);
      expect(() => diasRestantes(_lima(2026, 10, 17), DateTime(2026, 11, 5)), throwsArgumentError);
      expect(() => diasDelCiclo(DateTime(2026, 10, 5), _dia(2026, 11, 5)), throwsArgumentError);
      expect(() => inicioDelDia(DateTime(2026, 10, 17)), throwsArgumentError);
    });
  });
}
