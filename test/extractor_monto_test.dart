// Qué hace: PRUEBAS del extractor de monto. Usan textos como los que devuelve el lector de
//           fotos (renglones sueltos, en el orden de la imagen) y comprueban que se elige
//           lo pagado, que no se confunde con fechas, códigos o celulares, y que cuando hay
//           duda se dice. Los nombres, códigos y celulares son inventados.
// Lenguaje: Dart (flutter_test).
import 'package:flutter_test/flutter_test.dart';
import 'package:yupanapay/dominio/extractor_monto.dart';

/// Arma el texto del voucher, un renglón por línea.
LecturaVoucher _leer(List<String> renglones) => leerMontoDeVoucher(renglones.join('\n'));

List<int> _montos(LecturaVoucher lectura) => [for (final c in lectura.candidatos) c.centimos];

void main() {
  group('Vouchers conocidos', () {
    test('constancia de Yape con el monto arriba', () {
      final l = _leer([
        '¡Yapeaste!',
        'S/ 24.00',
        'Carla M.',
        '17 oct. 2026 - 11:33 am',
        'Cod. de operación',
        '10000011',
      ]);
      expect(l.montoSeguro, 2400);
      expect(l.candidatos.single.pista, PistaMonto.otraPalabra);
    });

    test('boleta con el total al final', () {
      final l = _leer([
        'BODEGA EL EJEMPLO E.I.R.L.',
        'RUC 20000000001',
        'BOLETA DE VENTA ELECTRONICA',
        'B001-00000123',
        '2 GASEOSA 500ML 7.00',
        '1 PAN 1.50',
        'TOTAL S/ 8.50',
      ]);
      expect(l.montoSeguro, 850);
      expect(l.candidatos.single.pista, PistaMonto.total);
    });

    test('el monto está en el renglón de abajo de la palabra', () {
      final l = _leer(['POLLERIA EL EJEMPLO', 'IMPORTE TOTAL', 'S/ 32.00', 'Gracias por su compra']);
      expect(l.montoSeguro, 3200);
    });

    test('entre el total y sus partes gana el total', () {
      final l = _leer([
        'RESTAURANTE EL EJEMPLO',
        'SUB TOTAL S/ 20.34',
        'IGV 18% S/ 3.66',
        'TOTAL A PAGAR S/ 24.00',
      ]);
      expect(l.montoSeguro, 2400);
      expect(_montos(l), [2400, 2034, 366]);
    });

    test('sin palabra de pago se propone el mayor con "S/", pero con duda', () {
      final l = _leer(['Transferencia exitosa', 'S/ 150.00', 'Comisión S/ 3.50', 'Destino: BCP']);
      expect(l.montoPropuesto, 15000);
      expect(l.hayDuda, isTrue);
      expect(l.montoSeguro, isNull);
      expect(_montos(l), [15000, 350]);
    });

    test('un solo monto con "S/" no deja duda', () {
      expect(_leer(['Pago exitoso', 'S/ 45.00']).montoSeguro, 4500);
    });

    test('el saldo no se confunde con el pago', () {
      final l = _leer(['Pago exitoso', 'S/ 45.00', 'Saldo disponible S/ 912.40']);
      expect(l.montoSeguro, 4500);
      expect(_montos(l), [4500]);
    });

    test('monto con coma de miles', () {
      expect(_leer(['CONSTANCIA DE PAGO', 'IMPORTE S/ 1,250.00', 'Operación 10000022']).montoSeguro, 125000);
    });

    test('sin monto no hay candidatos, y nunca un cero', () {
      final l = _leer(['Banco de la Nación', 'Operación realizada', '17/10/2026 11:33:36', 'Cod. 10000011']);
      expect(l.candidatos, isEmpty);
      expect(l.montoPropuesto, isNull);
      expect(l.montoSeguro, isNull);
    });

    test('texto vacío o nulo', () {
      expect(leerMontoDeVoucher(null).montoPropuesto, isNull);
      expect(leerMontoDeVoucher('').montoPropuesto, isNull);
      expect(leerMontoDeVoucher('   \n  \n ').montoPropuesto, isNull);
    });

    test('una boleta anulada no es un gasto de cero', () {
      expect(_leer(['BOLETA ANULADA', 'TOTAL S/ 0.00']).candidatos, isEmpty);
      // Y si hay otro monto, no se da por seguro.
      expect(_leer(['S/ 24.00', 'TOTAL S/ 0.00']).hayDuda, isTrue);
    });
  });

  group('Lo que no es plata', () {
    test('una fecha con el mes en letras, debajo de la palabra de pago', () {
      // Leído a pedazos, "2026" ganaría como S/ 2026.00.
      final l = _leer(['¡Yapeaste!', '17 oct. 2026 - 11:33 am', 'S/ 24.00']);
      expect(l.montoSeguro, 2400);
      expect(_leer(['Monto pagado el 17 de octubre del 2026 S/ 24.00']).montoSeguro, 2400);
    });

    test('la fecha no se lleva los decimales del monto que tiene antes', () {
      expect(_leer(['TOTAL S/ 8.50 mar 17 oct']).montoSeguro, 850);
      expect(_leer(['TOTAL S/ 24 oct 2026']).montoSeguro, 2400);
    });

    test('celulares enteros, separados o tapados', () {
      for (final celular in ['900000001', '900 000 001', '+51 900 000 001', '*** *** 321']) {
        expect(_leer(['¡Yapeaste!', celular, 'S/ 24.00']).montoSeguro, 2400, reason: celular);
        expect(_leer(['¡Yapeaste!', celular]).candidatos, isEmpty, reason: celular);
      }
    });

    test('un código corto junto a una palabra de pago', () {
      expect(_leer(['MONTO DE LA OPERACION 123456', 'S/ 24.00']).montoSeguro, 2400);
      expect(_leer(['¡Yapeaste!', 'Cód. de seguridad 484']).candidatos, isEmpty);
      expect(_leer(['TOTAL B001 24.00']).montoSeguro, 2400);
    });

    test('el porcentaje de un impuesto', () {
      expect(_montos(_leer(['TOTAL IGV 18.00% 3.66'])), [366]);
    });

    test('un apellido que empieza como una palabra de pago', () {
      // "Montoya" no es "Monto": el número de abajo no es suyo.
      final l = _leer(['Para: Luis Montoya', '120', 'S/ 24.00']);
      expect(l.montoSeguro, 2400);
      expect(_montos(l), [2400]);
    });

    test('el saldo con su número en el renglón de abajo', () {
      final l = _leer(['Pago exitoso', 'S/ 45.00', 'Saldo disponible', 'S/ 912.40']);
      expect(_montos(l), [4500]);
      // Pero un total que viene después del saldo no se pierde.
      expect(_leer(['Saldo disponible', 'TOTAL S/ 24.00']).montoSeguro, 2400);
    });
  });

  group('Cuando hay varios números', () {
    test('el billete y el vuelto no le ganan al total', () {
      final l = _leer(['TOTAL S/ 24.00', 'MONTO RECIBIDO S/ 50.00', 'VUELTO S/ 26.00']);
      expect(l.montoSeguro, 2400);
      expect(_montos(l), [2400, 5000, 2600]);
    });

    test('todo en un solo renglón: cada palabra con su número', () {
      expect(_leer(['SUB TOTAL 20.34 IGV 3.66 TOTAL 24.00']).montoPropuesto, 2400);
      final l = _leer(['TOTAL S/ 24.00 EFECTIVO S/ 50.00']);
      expect(l.montoPropuesto, 2400);
      expect(l.hayDuda, isTrue);
    });

    test('la cantidad de productos no le gana al monto', () {
      expect(_leer(['TOTAL 30 PRODUCTOS S/ 24.00']).montoSeguro, 2400);
      expect(_leer(['TOTAL PRODUCTOS 30', 'TOTAL S/ 24.00']).montoSeguro, 2400);
    });

    test('un entero sin "S/" junto al total se propone con duda', () {
      final l = _leer(['TOTAL 24']);
      expect(l.montoPropuesto, 2400);
      expect(l.hayDuda, isTrue);
      expect(l.candidatos.single.dudoso, isTrue);
    });

    test('la comisión de abajo no se toma como lo pagado', () {
      final l = _leer(['Pagaste', 'Comisión S/ 3.50', 'S/ 150.00']);
      expect(l.montoPropuesto, 15000);
      expect(l.hayDuda, isTrue);
    });

    test('si solo se leyó el subtotal, hay duda', () {
      final l = _leer(['SUB TOTAL S/ 20.34', 'T0TAL S/ 24.00']);
      expect(_montos(l), [2400, 2034]);
      expect(l.hayDuda, isTrue);
      expect(_leer(['SUBTOTAL S/ 20.34']).hayDuda, isTrue);
    });

    test('dos totales distintos: el mayor primero, con duda', () {
      final l = _leer(['TOTAL S/ 20.00', 'TOTAL S/ 24.00']);
      expect(l.montoPropuesto, 2400);
      expect(l.hayDuda, isTrue);
    });

    test('un monto repetido cuenta una vez', () {
      final l = _leer(['S/ 24.00', 'MONTO S/ 24.00', 'TOTAL S/ 24.00']);
      expect(_montos(l), [2400]);
      expect(l.montoSeguro, 2400);
      expect(l.candidatos.single.pista, PistaMonto.total);
    });

    test('se ofrecen pocas opciones', () {
      final l = _leer([for (var i = 1; i <= 20; i++) 'S/ $i.00']);
      expect(l.candidatos, hasLength(maximoDeCandidatos));
      expect(l.montoPropuesto, 2000);
    });
  });

  group('Un número se lee entero o no se lee', () {
    test('mal escrito: no se recorta', () {
      for (final raro in ['S/ 1.250.00', 'S/ 24.000', 'S/ 24.50-', 'S/ -24.00', 'S/ 1.250,00']) {
        expect(_leer(['TOTAL $raro']).candidatos, isEmpty, reason: raro);
      }
    });

    test('partido por el lector de fotos: no se toma un pedazo', () {
      for (final raro in ['S/ 1, 250.00', 'S/ 24 .00', 'S/ 1 250.00']) {
        expect(_leer(['TOTAL $raro']).candidatos, isEmpty, reason: raro);
      }
    });

    test('si el total no se pudo leer, lo demás queda con duda', () {
      final l = _leer(['IMPORTE S/ 3.00', 'TOTAL S/ 1.250.00']);
      expect(l.montoPropuesto, 300);
      expect(l.hayDuda, isTrue);
    });

    test('coma en vez de punto: se lee, con duda', () {
      final l = _leer(['TOTAL S/ 24,50']);
      expect(l.montoPropuesto, 2450);
      expect(l.hayDuda, isTrue);
    });

    test('en dólares: se propone con duda', () {
      final l = _leer([r'TOTAL US$ 24.00']);
      expect(l.montoPropuesto, 2400);
      expect(l.hayDuda, isTrue);
    });

    test('pegado a la palabra o a los dos puntos', () {
      expect(_leer(['TOTAL:24.00']).montoSeguro, 2400);
      expect(_leer(['TOTALS/24.00']).montoSeguro, 2400);
      expect(_leer(['Total S/.24.00']).montoSeguro, 2400);
    });
  });

  group('"S/" mal leído o separado', () {
    test('"S/" al final del renglón del total y el número abajo', () {
      expect(_leer(['TOTAL S/', '24.00']).montoSeguro, 2400);
    });

    test('mal leído, pero junto a "Total": el monto igual se encuentra', () {
      expect(_leer(['TOTAL S1 24.00']).montoSeguro, 2400);
      expect(_leer(['TOTAL 5/ 24.00']).montoSeguro, 2400);
    });

    test('sin palabra de pago todavía no se reconoce: falta un voucher real', () {
      expect(_leer(['S/', '24.00']).candidatos, isEmpty);
      expect(_leer(['S1 24.00']).candidatos, isEmpty);
    });

    test('pegado al número no se inventa un monto más grande', () {
      // "S/24.00" leído como "S124.00" no son S/ 124.00.
      expect(_leer(['TOTAL S124.00']).candidatos, isEmpty);
    });
  });

  group('leerCifra', () {
    test('qué significa cada coma y cada punto', () {
      int? centimos(String cifra) => leerCifra(cifra)?.centimos;
      expect(centimos('15'), 1500);
      expect(centimos('15.5'), 1550);
      expect(centimos('15.50'), 1550);
      expect(centimos('15,50'), 1550);
      expect(centimos('15,5'), 1550);
      expect(centimos('1250.00'), 125000);
      expect(centimos('1,250'), 125000);
      expect(centimos('1,250.00'), 125000);
      expect(centimos('1,250,000.50'), 125000050);
      for (final rara in ['1.250', '1.250,00', '12,50,3', '1,25,000', '0,500', '', 'abc', '15 50']) {
        expect(centimos(rara), isNull, reason: rara);
      }
      expect(leerCifra('15,50')!.comaDecimal, isTrue);
      expect(leerCifra('1,250')!.comaDecimal, isFalse);
    });

    test('cero, negativo y demasiado grande no son montos', () {
      for (final cifra in ['0', '0.00', '0,00', '-15', '12345678', '99999999999999999999', '10,000,000']) {
        expect(leerCifra(cifra), isNull, reason: cifra);
      }
      expect(leerCifra('9999999.99')!.centimos, 999999999);
    });
  });

  group('Textos enormes', () {
    test('no se demora', () {
      final reloj = Stopwatch()..start();
      for (final pedazo in ['1,', '1.', 'S/ ', '9 ', '* ', 'TOTAL ', '1 ENE ', '123,456', '1,,,,', 'SUB ']) {
        leerMontoDeVoucher(pedazo * 100000);
        leerMontoDeVoucher('$pedazo\n' * 100000);
      }
      expect(reloj.elapsed, lessThan(const Duration(seconds: 5)));
    });

    test('si hubo que cortar el texto, el monto queda con duda y no se parte', () {
      // El corte cae dentro de "98765.00": ese número no debe aparecer a medias.
      final relleno = 'S/ 10.00\n'.padRight(largoMaximoDelVoucher - 6, 'x ');
      final l = leerMontoDeVoucher('${relleno.substring(0, largoMaximoDelVoucher - 6)}\nS/ 98765.00\nTOTAL S/ 50.00');
      expect(_montos(l), [1000]);
      expect(l.hayDuda, isTrue);
    });
  });
}
