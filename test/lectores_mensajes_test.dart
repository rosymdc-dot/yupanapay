// Qué hace: PRUEBAS de los lectores de mensajes. Usan los mensajes reales que pegó Ismael
//           (mismo formato exacto; solo se cambiaron los nombres de personas por inventados)
//           y comprueban que se lee bien el monto, el tipo, la persona y la fecha, y que
//           un mensaje desconocido o apenas distinto NO se reconoce.
// Lenguaje: Dart (flutter_test).
import 'package:flutter_test/flutter_test.dart';
import 'package:yupanapay/dominio/lectores_mensajes.dart';
import 'package:yupanapay/dominio/modelos.dart';

void main() {
  group('Yape: pago recibido (con código de seguridad)', () {
    test('monto sin decimales', () {
      final a = leerAviso('Mateo Var* te envió un pago por S/ 10. El cód. de seguridad es: 184')!;
      expect(a.fuente, FuenteAviso.yape);
      expect(a.tipo, TipoMovimiento.ingreso);
      expect(a.montoCentimos, 1000);
      expect(a.persona, 'Mateo Var*');
      expect(a.codigoSeguridad, '184');
      expect(a.fecha, isNull);
    });

    test('monto con un solo decimal: 22.1 son S/ 22.10', () {
      final a = leerAviso('Luis Per* te envió un pago por S/ 22.1. El cód. de seguridad es: 556')!;
      expect(a.montoCentimos, 2210);
      expect(a.persona, 'Luis Per*');
    });

    test('monto con dos decimales', () {
      final a = leerAviso('Carla Men* te envió un pago por S/ 2.45. El cód. de seguridad es: 484')!;
      expect(a.montoCentimos, 245);
      expect(a.codigoSeguridad, '484');
    });
  });

  group('Yape: pago recibido desde un banco', () {
    test('lee monto y nombre', () {
      final a = leerAviso('Yape! ANA TORRES te envió un pago por S/ 4.00')!;
      expect(a.fuente, FuenteAviso.yape);
      expect(a.tipo, TipoMovimiento.ingreso);
      expect(a.montoCentimos, 400);
      expect(a.persona, 'ANA TORRES');
      expect(a.codigoSeguridad, isNull);
    });
  });

  group('Banco de la Nación: transferencia recibida', () {
    test('lee monto, persona y banco de origen', () {
      final a = leerAviso(
        'Has recibido una transferencia por S/ 24.00 de ANA LUCIA TORRES RUIZ desde BANCO DE CREDITO DEL PERU.',
      )!;
      expect(a.fuente, FuenteAviso.bancoNacion);
      expect(a.tipo, TipoMovimiento.ingreso);
      expect(a.montoCentimos, 2400);
      expect(a.persona, 'ANA LUCIA TORRES RUIZ');
      expect(a.bancoDeOrigen, 'BANCO DE CREDITO DEL PERU');
      expect(a.fecha, isNull);
    });

    test('un nombre que contiene " de " no confunde al lector', () {
      final a = leerAviso(
        'Has recibido una transferencia por S/ 4.00 de MARIA DE LOS ANGELES RUIZ desde BANCO DE CREDITO DEL PERU.',
      )!;
      expect(a.persona, 'MARIA DE LOS ANGELES RUIZ');
      expect(a.bancoDeOrigen, 'BANCO DE CREDITO DEL PERU');
    });
  });

  group('Banco de la Nación: transferencia enviada', () {
    // Los cinco ejemplos reales (este mensaje no trae nombres).
    const cola = 'Si no reconoces la oper. llama al 5192000 Anexo 93120';
    final ejemplos = {
      'Efectuaste un(a) Transf. a Contacto en/via  Banca Movil de S/ 53.00 el 08/11/2026 15:30:08. $cola':
          (5300, DateTime(2026, 11, 8, 15, 30, 8)),
      'Efectuaste un(a) Transf. a Contacto en/via  Banca Movil de S/ 20.00 el 11/11/2026 21:58:59. $cola':
          (2000, DateTime(2026, 11, 11, 21, 58, 59)),
      'Efectuaste un(a) Transf. a Contacto en/via  Banca Movil de S/ 30.00 el 11/11/2026 22:23:48. $cola':
          (3000, DateTime(2026, 11, 11, 22, 23, 48)),
      'Efectuaste un(a) Transf. a Contacto en/via  Banca Movil de S/ 4.00 el 15/11/2026 12:54:05. $cola':
          (400, DateTime(2026, 11, 15, 12, 54, 5)),
      'Efectuaste un(a) Transf. a Contacto en/via  Banca Movil de S/ 4.00 el 15/11/2026 15:29:07. $cola':
          (400, DateTime(2026, 11, 15, 15, 29, 7)),
    };

    test('lee monto y fecha de los cinco ejemplos; es un gasto sin destinatario', () {
      for (final ejemplo in ejemplos.entries) {
        final a = leerAviso(ejemplo.key)!;
        expect(a.fuente, FuenteAviso.bancoNacion);
        expect(a.tipo, TipoMovimiento.gasto);
        expect(a.montoCentimos, ejemplo.value.$1);
        expect(a.fecha, ejemplo.value.$2);
        expect(a.persona, isEmpty);
      }
    });

    test('lee la transferencia inmediata a otro banco (Interb. Inm)', () {
      final a = leerAviso(
        'Efectuaste un(a) Transf. Interb. Inm en/via  Banca Movil de S/ 45.00 el 02/11/2026 10:15:30. $cola',
      )!;
      expect(a.formato, FormatoAviso.bnTransferenciaEnviada);
      expect(a.tipo, TipoMovimiento.gasto);
      expect(a.montoCentimos, 4500);
      expect(a.fecha, DateTime(2026, 11, 2, 10, 15, 30));
    });

    test('una transferencia de un tipo que no hemos visto no se adivina', () {
      expect(
        leerAviso('Efectuaste un(a) Transf. Programada en/via  Banca Movil de S/ 45.00 el 02/11/2026 10:15:30. $cola'),
        isNull,
      );
    });

    test('una fecha que no existe no se reconoce', () {
      expect(
        leerAviso('Efectuaste un(a) Transf. a Contacto en/via  Banca Movil de S/ 4.00 el 31/02/2026 12:54:05. $cola'),
        isNull,
      );
    });
  });

  test('antes de copiar un mensaje se tapan los números largos, no los montos ni las fechas', () {
    expect(
      taparNumerosLargos('S/ 1,234.50 a 987 654 321, DNI 12345678, cta 191-12345678-0-12, 25-12-2026 19:07'),
      'S/ 1,234.50 a XXX XXX XXX, DNI XXXXXXXX, cta XXX-XXXXXXXX-0-12, 25-12-2026 19:07',
    );
  });

  group('Montos de mil soles o más', () {
    // El banco los escribe con coma: "S/ 1,000.00" (mensaje real, con el nombre cambiado).
    int? montoDe(String monto) => leerAviso(
          'Has recibido una transferencia por S/ $monto de ANA TORRES RUIZ desde BANCO DE CREDITO DEL PERU.',
        )?.montoCentimos;

    test('la coma de miles se lee y los céntimos quedan exactos', () {
      expect(montoDe('1,000.00'), 100000);
      expect(montoDe('12,345.67'), 1234567);
      expect(montoDe('1,234,567.89'), 123456789);
      expect(montoDe('1000.00'), 100000);
    });

    test('vale igual en los otros formatos', () {
      expect(leerAviso('Yape! ANA TORRES te envió un pago por S/ 1,500.00')!.montoCentimos, 150000);
      expect(
        leerAviso('Rosa Dia* te envió un pago por S/ 1,500.00. El cód. de seguridad es: 484')!.montoCentimos,
        150000,
      );
    });

    test('una coma mal puesta o dudosa se rechaza', () {
      for (final dudoso in ['1,00', '10,50', '1000,00', '1,0000.00', '01,000.00', '0,100.00', '1,000', '1,000.5', '1,,000.00', '1,000,.00']) {
        expect(montoDe(dudoso), isNull, reason: dudoso);
      }
    });
  });

  group('Lo que NO se debe reconocer', () {
    test('textos vacíos o que no son de un banco', () {
      expect(leerAviso(''), isNull);
      expect(leerAviso('   '), isNull);
      expect(leerAviso('Hola, ¿almorzamos mañana?'), isNull);
      expect(leerAviso('Tu código de verificación es 123456'), isNull);
    });

    test('mensajes parecidos pero con otro formato (no se adivina)', () {
      // Otra operación del banco que todavía no hemos visto de verdad.
      expect(
        leerAviso('Efectuaste un(a) Retiro en/via Cajero de S/ 50.00 el 08/11/2026 15:30:08. '
            'Si no reconoces la oper. llama al 5192000 Anexo 93120'),
        isNull,
      );
      // Texto de más al final.
      expect(leerAviso('Yape! ANA TORRES te envió un pago por S/ 4.00 y algo más'), isNull);
      // Monto cero o con tres decimales.
      expect(leerAviso('Yape! ANA TORRES te envió un pago por S/ 0.00'), isNull);
      expect(leerAviso('Yape! ANA TORRES te envió un pago por S/ 4.005'), isNull);
    });

    test('si se indica la fuente, no se usan los lectores de la otra', () {
      const yape = 'Yape! ANA TORRES te envió un pago por S/ 4.00';
      expect(leerAviso(yape, fuente: FuenteAviso.yape), isNotNull);
      expect(leerAviso(yape, fuente: FuenteAviso.bancoNacion), isNull);
    });
  });

  test('los espacios de más y los saltos de línea no estorban', () {
    final a = leerAviso('  Yape!  ANA TORRES te envió un pago\npor S/ 4.00  ')!;
    expect(a.montoCentimos, 400);
    expect(a.persona, 'ANA TORRES');
  });

  group('Texto pegado a mano (pantalla de prueba)', () {
    // Así lo pegó Ismael desde una captura: con la hora, el título y sin el espacio
    // después de "S/".
    const pegado = '8:57 p.m.\n\nConfirmación de Pago\n\nYape! ANA TORRES te envió un\npago por S/4.00';

    test('el monto se lee con o sin espacio después de "S/"', () {
      expect(leerAviso('Yape! ANA TORRES te envió un pago por S/4.00')!.montoCentimos, 400);
      expect(leerAviso('Luis Per* te envió un pago por S/5. El cód. de seguridad es: 916')!.montoCentimos, 500);
    });

    test('ignora la hora y el título, y avisa que sobraba texto', () {
      final encontrado = leerAvisoPegado(pegado)!;
      expect(encontrado.aviso.montoCentimos, 400);
      expect(encontrado.aviso.persona, 'ANA TORRES');
      expect(encontrado.fragmento, 'Yape! ANA TORRES te envió un pago por S/4.00');
      expect(encontrado.sobraTexto, isTrue);
    });

    test('si el texto ya venía limpio, no dice que sobraba nada', () {
      final encontrado = leerAvisoPegado('Yape! ANA TORRES te envió un pago por S/ 4.00')!;
      expect(encontrado.sobraTexto, isFalse);
    });

    test('si ninguna parte calza, sigue sin reconocerse', () {
      expect(leerAvisoPegado('8:57 p.m.\nConfirmación de Pago\nHola'), isNull);
      expect(leerAvisoPegado(''), isNull);
    });

    test('una notificación de verdad debe calzar entera: con texto de más no se reconoce', () {
      expect(leerAviso(pegado), isNull);
    });
  });
}
