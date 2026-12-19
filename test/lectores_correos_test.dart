// Qué hace: PRUEBAS de los lectores de CORREOS (Fase 3). Usan los dos correos reales que
//           pegó Ismael (mismo formato exacto; nombres y números cambiados por inventados):
//           el de Yape "¡Acabas de yapear exitosamente!" y la constancia del Banco de la
//           Nación. Comprueban monto, fecha, beneficiario y número de operación, y que un
//           correo distinto NO se reconoce.
// Lenguaje: Dart (flutter_test).
import 'package:flutter_test/flutter_test.dart';
import 'package:yupanapay/dominio/lectores_mensajes.dart';
import 'package:yupanapay/dominio/modelos.dart';
import 'package:yupanapay/dominio/reglas_avisos.dart';

// Así se copia el correo de Yape desde Gmail (una etiqueta por línea).
const _correoYape = '''
¡Hola, ANA LUCIA TORRES R.!
¡Acabas de yapear exitosamente!
Monto de yapeo*  S/ 4.00
Yapero: ANA LUCIA TORRES R.
Tu número de celular: XXXXXXXXX447
Fecha y Hora de la operación: 15 noviembre 2026 - 12:54 p. m.
Celular del Beneficiario: XXXXXXXXX447
Nombre del Beneficiario: ANA TORRES R.
Nº de operación: 01234567
''';

// Así se copia la constancia del Banco de la Nación desde Gmail.
const _correoBn = '''
Su operación fue realizada con éxito
Canal empleado: App Banco de la Nación
Tipo de Operación: Transferencia a Contacto
Cuenta origen: Cuenta Ahorro XXXX
Banco Destino: YAPE
Celular Destino: XXXX
Nombre del Beneficiario: ANA LUCIA TORRES RUI
Importe transferido: S/ 4.00
Comisión Origen: Gratis
Comisión Destino: Gratis
ITF: S/ 0.00
Importe total cargado en cuenta origen: S/ 4.00
Fecha y hora de operación: 15/11/2026 12:54:04
Número de Transferencia: 000000000018013
Número de operación: 0796851
Medio de Seguridad: Clave Dinámica Digital
''';

void main() {
  group('Correo de Yape: pago que hiciste', () {
    test('lee monto, beneficiario, fecha y número de operación', () {
      final a = leerCorreo(_correoYape)!;
      expect(a.formato, FormatoAviso.correoYapePagoEnviado);
      expect(a.formato.esCorreo, isTrue);
      expect(a.fuente, FuenteAviso.yape);
      expect(a.tipo, TipoMovimiento.gasto);
      expect(a.montoCentimos, 400);
      expect(a.persona, 'ANA TORRES R.');
      expect(a.fecha, DateTime(2026, 11, 15, 12, 54));
      expect(a.numeroOperacion, '01234567');
    });

    test('la hora de reloj de 12 se convierte bien', () {
      DateTime? con(String hora) =>
          leerCorreo(_correoYape.replaceFirst('12:54 p. m.', hora))?.fecha;
      expect(con('1:05 p. m.'), DateTime(2026, 11, 15, 13, 5));
      expect(con('11:59 p. m.'), DateTime(2026, 11, 15, 23, 59));
      expect(con('12:10 a. m.'), DateTime(2026, 11, 15, 0, 10));
      expect(con('9:00 a. m.'), DateTime(2026, 11, 15, 9, 0));
    });

    test('funciona igual si todo llega en una sola línea, con texto después', () {
      final enUnaLinea = '${_correoYape.replaceAll('\n', ' ')} *Sujeto a los límites de tu cuenta.';
      final a = leerCorreo(enUnaLinea)!;
      expect(a.montoCentimos, 400);
      expect(a.persona, 'ANA TORRES R.');
      expect(a.numeroOperacion, '01234567');
    });

    test('si falta el monto, la fecha o el beneficiario, no se reconoce', () {
      expect(leerCorreo(_correoYape.replaceFirst('Monto de yapeo*  S/ 4.00\n', '')), isNull);
      expect(leerCorreo(_correoYape.replaceFirst('15 noviembre 2026', '31 febrero 2026')), isNull);
      expect(leerCorreo(_correoYape.replaceFirst('15 noviembre 2026', '15 noviembrx 2026')), isNull);
      expect(leerCorreo(_correoYape.replaceFirst('Nombre del Beneficiario: ANA TORRES R.\n', '')), isNull);
      expect(leerCorreo(_correoYape.replaceFirst('S/ 4.00', 'S/ 15,00')), isNull);
    });

    test('lee un monto con coma de miles', () {
      expect(leerCorreo(_correoYape.replaceFirst('S/ 4.00', 'S/ 1,500.00'))!.montoCentimos, 150000);
    });
  });

  group('Correo del Banco de la Nación: transferencia enviada', () {
    test('lee monto total, beneficiario, banco de destino, fecha y número de operación', () {
      final a = leerCorreo(_correoBn)!;
      expect(a.formato, FormatoAviso.correoBnTransferenciaEnviada);
      expect(a.fuente, FuenteAviso.bancoNacion);
      expect(a.tipo, TipoMovimiento.gasto);
      expect(a.montoCentimos, 400);
      expect(a.persona, 'ANA LUCIA TORRES RUI');
      expect(a.bancoDeDestino, 'YAPE');
      expect(a.fecha, DateTime(2026, 11, 15, 12, 54, 4));
      expect(a.numeroOperacion, '0796851');
    });

    test('se usa el total cargado (con comisiones), no solo el importe', () {
      final conComision = _correoBn
          .replaceFirst('Comisión Origen: Gratis', 'Comisión Origen: S/ 1.50')
          .replaceFirst('cuenta origen: S/ 4.00', 'cuenta origen: S/ 5.50');
      expect(leerCorreo(conComision)!.montoCentimos, 550);
    });

    test('funciona si las etiquetas vienen sin dos puntos y todo en una línea', () {
      // Así se ve en el resumen de Gmail: "Tipo de Operación Transferencia a Contacto".
      final sinPuntos = _correoBn.replaceAll(':', '').replaceAll('\n', ' ');
      // (al quitar todos los ":" también se rompe la hora, así que se repone)
      final a = leerCorreo(sinPuntos.replaceFirst('125404', '12:54:04'))!;
      expect(a.montoCentimos, 400);
      expect(a.bancoDeDestino, 'YAPE');
    });

    test('otro tipo de operación no se adivina', () {
      expect(leerCorreo(_correoBn.replaceFirst('Transferencia a Contacto', 'Pago de Servicios')), isNull);
    });

    test('si falta un dato importante, no se reconoce', () {
      expect(leerCorreo(_correoBn.replaceFirst('15/11/2026 12:54:04', '31/02/2026 12:54:04')), isNull);
      expect(leerCorreo(_correoBn.replaceFirst('Importe total cargado en cuenta origen: S/ 4.00\n', '')), isNull);
    });
  });

  group('Lo que no es un correo conocido', () {
    test('otros correos y textos no se reconocen', () {
      expect(leerCorreo(''), isNull);
      expect(leerCorreo('Hola, te escribo por la reunión de mañana.'), isNull);
      expect(leerCorreo('¡Acabas de yapear exitosamente!'), isNull);
      expect(leerCorreo('Su operación fue realizada con éxito'), isNull);
    });

    test('los avisos de notificación no pasan por los lectores de correo, ni al revés', () {
      expect(leerCorreo('Yape! ANA TORRES te envió un pago por S/ 4.00'), isNull);
      expect(leerAviso(_correoYape), isNull);
      expect(leerAviso(_correoBn), isNull);
    });

    test('la pantalla de prueba sí reconoce un correo pegado', () {
      expect(leerAvisoPegado(_correoYape)!.aviso.formato, FormatoAviso.correoYapePagoEnviado);
      expect(leerAvisoPegado(_correoBn)!.aviso.formato, FormatoAviso.correoBnTransferenciaEnviada);
    });
  });

  group('Reglas con los correos', () {
    const yo = 'Ana Lucía Torres Ruiz';

    test('reconoce mi nombre con una inicial al final y con el apellido cortado', () {
      expect(esMiNombre('ANA TORRES R.', yo), isTrue, reason: 'así lo escribe el correo de Yape');
      expect(esMiNombre('ANA LUCIA TORRES RUI', yo), isTrue, reason: 'el correo del banco corta el nombre');
      expect(esMiNombre('ANA LUCIA TORRES R.', yo), isTrue);
    });

    test('sigue sin confundir a otras personas', () {
      expect(esMiNombre('ANA TORRES G.', yo), isFalse);
      expect(esMiNombre('LUIS TORRES R.', yo), isFalse);
      expect(esMiNombre('ANA TORRES RAMOS', yo), isFalse);
      expect(esMiNombre('A. T.', yo), isFalse, reason: 'solo iniciales no alcanza');
      expect(esMiNombre('RUI TOR', yo), isFalse, reason: 'ninguna palabra calza entera');
    });

    test('la seña de un correo es su número de operación', () {
      final yape = leerCorreo(_correoYape)!;
      expect(senaDeAviso(yape)!.texto, 'correoYapePagoEnviado|01234567');
      expect(senaDeAviso(yape)!.vigencia, isNull);
      expect(senaDeAviso(leerCorreo(_correoBn)!)!.texto, 'correoBnTransferenciaEnviada|0796851');
    });

    test('la nota dice a quién fue', () {
      expect(notaDeAviso(leerCorreo(_correoYape)!, entreMisCuentas: false), 'Yape a ANA TORRES R.');
      expect(notaDeAviso(leerCorreo(_correoBn)!, entreMisCuentas: false), 'Transferencia a ANA LUCIA TORRES RUI');
    });
  });
}
