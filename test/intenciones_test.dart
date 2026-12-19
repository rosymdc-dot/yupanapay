// Qué hace: PRUEBAS de lo que el chat entiende. Comprueban que cada frase da la intención
//           correcta, que el monto y la categoría salen bien, y sobre todo las frases
//           TRAMPA: "cuánto gasté en 5 días" tiene un número y no es un gasto.
// Lenguaje: Dart (flutter_test).
import 'package:flutter_test/flutter_test.dart';
import 'package:yupanapay/datos/categorias_iniciales.dart';
import 'package:yupanapay/dominio/intenciones.dart';

/// Una lista con nombres difíciles: con barra y con una "a" en medio.
const _categorias = [
  'Comida', 'Pasaje', 'Estudios', 'Casa/servicios', 'Salud', 'Ocio', //
  'Ropa/personal', 'Transferencia a familia', 'Otro',
];

Intencion _entender(String frase) => entenderFrase(frase, categorias: _categorias);
RegistrarGasto _gasto(String frase) => _entender(frase) as RegistrarGasto;
ConsultarGasto _consulta(String frase) => _entender(frase) as ConsultarGasto;
Corregir _correccion(String frase) => _entender(frase) as Corregir;
MotivoNoEntendida _motivo(String frase) => (_entender(frase) as NoEntendida).motivo;

/// Comprueba que todas las [frases] dan la intención [T].
void _todas<T extends Intencion>(String nombre, List<String> frases) {
  test(nombre, () {
    for (final frase in frases) {
      expect(_entender(frase), isA<T>(), reason: '"$frase"');
    }
  });
}

void main() {
  group('Cada frase con su intención:', () {
    _todas<RegistrarGasto>('registrar', [
      'gasté 5 en menú', '5 menu', 'pasaje 2.50', '10 soles copias', 's/ 12 taxi', //
      'menu 7', 'gaste 2,50 en pan', '20 recarga celular', '15 almuerzo', '15',
    ]);
    _todas<ConsultarGasto>('consultar', [
      'cuánto gasté hoy', 'cuanto gaste ayer', 'comida esta semana', 'este mes', 'en qué gasto más', //
      'cuanto llevo en comida esta semana', 'pasaje este mes', 'cuanto gaste en estudios', 'cuánto',
      '¿cuánto se me fue en pasajes?',
    ]);
    _todas<PuedoGastar>('puedo gastar', [
      '¿puedo gastar 15?', 'puedo gastar s/ 15.50 hoy', '¿me alcanza para 30?', 'puedo comprar algo de 40', //
    ]);
    _todas<VerSaldo>('saldo', [
      'cuanto puedo gastar hoy', 'me alcanza', 'cuanto me queda', 'saldo', 'mi saldo', '¿cuál es mi saldo?', //
      '¿puedo gastar?', 'disponible hoy',
    ]);
    _todas<VerPendientes>('pendientes', [
      'pendientes', 'que me falta', 'pendiente', '¿cuántos pendientes tengo?', 'por revisar', //
    ]);
    _todas<Deshacer>('deshacer', [
      'borra el último', 'deshacer', 'elimina el ultimo', 'quita el ultimo', 'Borra eso, por favor', //
    ]);
    _todas<Corregir>('corregir', [
      'el último fue pasaje', 'cambia el de 20 a comida', 'corrige el ultimo a ocio', //
    ]);
    _todas<PedirAyuda>('ayuda', ['ayuda', '?', '¿?', '¡Ayuda!']);
    _todas<NoEntendida>('no entendida', ['hola', 'gracias', '', '   ', '!!!', 'nosotros fuimos']);
  });

  group('Frases trampa', () {
    test('"cuánto gasté en 5 días" no anota un gasto de S/ 5', () {
      for (final frase in ['¿cuánto gasté en 5 días?', 'dime cuanto gaste en 5 dias', 'oye, cuanto llevo en 5 dias']) {
        final c = _consulta(frase);
        // "5 días" no es un periodo conocido: se usa hoy, pero avisando.
        expect(c.periodo, PeriodoConsulta.hoy, reason: frase);
        expect(c.periodoSupuesto, isTrue, reason: frase);
      }
      expect(_entender('gaste mucho en 5 dias'), isA<NoEntendida>());
    });

    test('"cuánto puedo gastar" pregunta por lo que queda, no por lo gastado', () {
      expect(_entender('cuanto puedo gastar'), isA<VerSaldo>());
      expect(_entender('cuanto puedo gastar en 5 dias'), isA<VerSaldo>());
      expect(_entender('cuanto gaste'), isA<ConsultarGasto>());
    });

    test('un producto que empieza como una orden no borra ni corrige nada', () {
      expect(_gasto('borrador 2.50').montoCentimos, 250);
      expect(_gasto('quitaesmalte 8').montoCentimos, 800);
      expect(_gasto('cambio de aceite 50').montoCentimos, 5000);
    });

    test('borrar algo que no se entiende no borra el último', () {
      for (final frase in ['borra la comida', 'elimina la categoria ocio', 'borra todo', 'borra los ultimos 3']) {
        expect(_entender(frase), isA<NoEntendida>(), reason: frase);
      }
    });

    test('una pregunta con monto no anota un gasto', () {
      expect(_entender('¿gasté 15 en comida?'), isA<NoEntendida>());
      expect(_entender('cuanto cuesta un dolar'), isA<NoEntendida>());
    });

    test('contar lo que se debe o se tiene no anota un gasto', () {
      for (final frase in ['debo 20 a Ana', 'tengo 20 soles', 'me falta pagar 50 de luz', 'no gasté 15']) {
        expect(_entender(frase), isA<NoEntendida>(), reason: frase);
      }
    });

    test('una categoría con monto anota; sin monto, pregunta', () {
      expect(_gasto('pasaje 2.50').montoCentimos, 250);
      expect(_consulta('pasaje esta semana').categoria, 'Pasaje');
    });

    test('lo que entró no se responde como gasto', () {
      expect(_entender('cuanto me pagaron este mes'), isA<NoEntendida>());
    });
  });

  group('Montos', () {
    test('como se escriben a mano', () {
      const casos = {
        '5 menu': 500,
        'menu 2.50': 250,
        'menu 2,50': 250,
        'menu 15.5': 1550,
        's/ 12 taxi': 1200,
        'S/.12 taxi': 1200,
        '10 soles copias': 1000,
        '15soles taxi': 1500,
        '0.50 caramelo': 50,
        'gasté 15.': 1500,
        'almuerzo - 15': 1500,
        'laptop 1,250': 125000,
        'laptop 1,250.50': 125050,
      };
      casos.forEach((frase, centimos) => expect(_gasto(frase).montoCentimos, centimos, reason: frase));
    });

    test('cero, negativo o mal escrito no es un gasto', () {
      for (final frase in ['0 menu', '0 comida', '-15 menu', 'laptop 1.250', '.50 caramelo', '15-20 taxi']) {
        expect(_motivo(frase), MotivoNoEntendida.montoNoClaro, reason: frase);
      }
    });

    test('con varios números gana el que está marcado como dinero', () {
      expect(_gasto('2 menus s/ 15').montoCentimos, 1500);
      expect(_gasto('2 s/ 15').montoCentimos, 1500);
      expect(_gasto('2 panes 3 soles').montoCentimos, 300);
      expect(_gasto('2 panes 3.50').montoCentimos, 350);
    });

    test('si no se sabe cuál es el monto, lo dice', () {
      for (final frase in [
        '2 panes 3', '2 x 5 soles', '3 cuadernos a 5 soles cada uno', '5 soles 50 pan', 'puedo gastar 15 o 20', //
      ]) {
        expect(_motivo(frase), MotivoNoEntendida.variosMontos, reason: frase);
      }
    });

    test('fechas, horas, medidas y códigos no son el monto', () {
      const casos = {
        '1/4 de pollo 18': 1800,
        'almuerzo 15/10 20 soles': 2000,
        'taxi 10:30 12': 1200,
        'menu 15 el 3 de octubre': 1500,
        '2 kilos de arroz 9': 900,
        '1.5 litros de leche 8': 800,
        'promo 2x1 pizza 40': 4000,
        '20% de descuento zapatillas 90': 9000,
        'recarga 900000001 10': 1000,
      };
      casos.forEach((frase, centimos) => expect(_gasto(frase).montoCentimos, centimos, reason: frase));
      expect(_entender('covid19'), isA<NoEntendida>());
      expect(_entender('900000001'), isA<NoEntendida>());
    });

    test('en otra moneda no se anota como soles', () {
      expect(_motivo('15 dolares audifonos'), MotivoNoEntendida.otraMoneda);
      expect(_motivo(r'$15 audifonos'), MotivoNoEntendida.otraMoneda);
      expect(_gasto('cambié dólares 380 soles').montoCentimos, 38000);
    });

    test('el texto queda sin el monto y como se escribió', () {
      const casos = {
        '5 menu': 'menu',
        'gaste 5 en menu': 'gaste en menu',
        '10 soles copias': 'copias',
        's/ 12 taxi': 'taxi',
        '¡15 Menú en Doña Ejemplo!': 'Menú en Doña Ejemplo',
        'Café, 5': 'Café',
        'almuerzo (15 soles) rico': 'almuerzo rico',
        '15': '',
      };
      casos.forEach((frase, texto) => expect(_gasto(frase).texto, texto, reason: frase));
    });

    test('puedo gastar: con su monto y su categoría', () {
      final p = _entender('¿Puedo gastar S/ 15.50 en comida?') as PuedoGastar;
      expect(p.montoCentimos, 1550);
      expect(p.categoria, 'Comida');
      expect((_entender('¿puedo gastar 15?') as PuedoGastar).categoria, isNull);
      expect(_motivo('¿puedo gastar 0?'), MotivoNoEntendida.montoNoClaro);
    });

    test('lo que parece un ingreso queda marcado', () {
      expect(_gasto('me pagaron 500').pareceIngreso, isTrue);
      expect(_gasto('recibí 50 de mi tía').pareceIngreso, isTrue);
      expect(_gasto('15 almuerzo').pareceIngreso, isFalse);
    });
  });

  group('Periodos', () {
    test('sale de la frase; si no lo dice, es hoy y se avisa', () {
      const casos = {
        'cuanto gaste hoy': PeriodoConsulta.hoy,
        'cuanto gaste ayer': PeriodoConsulta.ayer,
        'cuanto gaste esta semana': PeriodoConsulta.semana,
        'cuanto gaste la semana pasada': PeriodoConsulta.semanaPasada,
        'cuanto gaste este mes': PeriodoConsulta.mes,
        'cuanto gaste el mes pasado': PeriodoConsulta.mesPasado,
        '¿cuanto gaste hoy?': PeriodoConsulta.hoy,
        '¿cuanto gaste este mes?': PeriodoConsulta.mes,
      };
      casos.forEach((frase, periodo) {
        expect(_consulta(frase).periodo, periodo, reason: frase);
        expect(_consulta(frase).periodoSupuesto, isFalse, reason: frase);
      });
      for (final frase in ['cuanto gaste', 'cuanto gaste antes de ayer', 'cuanto gaste en el mes de octubre']) {
        expect(_consulta(frase).periodo, PeriodoConsulta.hoy, reason: frase);
        expect(_consulta(frase).periodoSupuesto, isTrue, reason: frase);
      }
    });

    test('un gasto de ayer lo dice', () {
      expect(_gasto('ayer 15 taxi').periodo, PeriodoConsulta.ayer);
      expect(_gasto('15 taxi').periodo, isNull);
    });

    test('en qué se gasta más se distingue de cuánto', () {
      expect(_consulta('¿en qué gasto más este mes?').porCategoria, isTrue);
      expect(_consulta('¿cuánto gasté este mes?').porCategoria, isFalse);
    });
  });

  group('Categorías', () {
    test('se devuelve como la escribió la persona', () {
      expect(_consulta('COMIDA esta semana').categoria, 'Comida');
      final c = entenderFrase('cuanto gaste en bano', categorias: ['Baño y Aseo']) as ConsultarGasto;
      expect(c.categoria, 'Baño y Aseo');
    });

    test('basta una palabra del nombre', () {
      expect(_consulta('casa este mes').categoria, 'Casa/servicios');
      expect(_consulta('servicios este mes').categoria, 'Casa/servicios');
    });

    test('una palabra corta como "a" o "de" no nombra una categoría', () {
      expect(_consulta('cuanto le di a Ana este mes').categoria, isNull);
      expect(_correccion('cambia el de 20 a viajes').categoria, isNull);
    });

    test('con las categorías iniciales de la app', () {
      final nombres = [for (final c in categoriasIniciales) c.nombre];
      String? categoria(String frase) => (entenderFrase(frase, categorias: nombres) as ConsultarGasto).categoria;
      expect(categoria('otros este mes'), 'Otros');
      expect(categoria('otros ingresos este mes'), 'Otros ingresos');
      expect(categoria('transporte ayer'), 'Transporte');
    });

    test('sin categorías igual funciona', () {
      final c = entenderFrase('comida esta semana') as ConsultarGasto;
      expect(c.categoria, isNull);
      expect(c.periodo, PeriodoConsulta.semana);
    });

    test('un gasto lleva su categoría solo si la frase nombra una', () {
      expect(_gasto('20 comida').categoria, 'Comida');
      expect(_gasto('20 almuerzo').categoria, isNull);
      expect(_gasto('20 comida y pasaje').categoria, isNull);
    });
  });

  group('Corregir y deshacer', () {
    test('la categoría nueva y de qué gasto se habla', () {
      final conMonto = _correccion('cambia el de 20 a comida');
      expect(conMonto.categoria, 'Comida');
      expect(conMonto.montoCentimos, 2000);
      final elUltimo = _correccion('el ultimo fue pasaje');
      expect(elUltimo.categoria, 'Pasaje');
      expect(elUltimo.montoCentimos, isNull);
      expect(_correccion('el ultimo fue transferencia a familia').categoria, 'Transferencia a familia');
    });

    test('de una categoría a otra: vale la segunda', () {
      expect(_correccion('cambia el de comida a ocio').categoria, 'Ocio');
      expect(_correccion('cambia el de ocio a comida').categoria, 'Comida');
      // "viajes" no existe: no se queda con la categoría anterior.
      expect(_correccion('cambia el de comida a viajes').categoria, isNull);
      expect(_correccion('el ultimo fue comida no ocio').categoria, isNull);
      expect(_correccion('el último no era comida').categoria, isNull);
    });

    test('cambiar un monto por otro todavía no se entiende', () {
      expect(_motivo('cambia el de 20 a 30'), MotivoNoEntendida.variosMontos);
    });

    test('borrar uno en particular no borra el último', () {
      expect((_entender('borra el de 20') as Deshacer).montoCentimos, 2000);
      expect((_entender('borra el último') as Deshacer).montoCentimos, isNull);
    });
  });

  group('Bordes', () {
    test('lo no entendido se devuelve tal como se escribió', () {
      expect((_entender('¿Qué tal, cómo vas?') as NoEntendida).frase, '¿Qué tal, cómo vas?');
    });

    test('tildes escritas como un signo aparte', () {
      expect(_entender('cua\u0301nto gaste\u0301 hoy'), isA<ConsultarGasto>());
      expect(_gasto('15 menu\u0301').montoCentimos, 1500);
    });

    test('una frase muy larga no se procesa, y ninguna se demora', () {
      final reloj = Stopwatch()..start();
      expect(_motivo('15 almuerzo ' * 100000), MotivoNoEntendida.muyLarga);
      for (final pedazo in ['1 ', '1,', 's/ ', '15 x ', 'mi ', 'ver ', ' ', 'cual gas ', '!', '¿?', 'ultimo ']) {
        _entender((pedazo * largoMaximoDeFrase).substring(0, largoMaximoDeFrase));
      }
      expect(reloj.elapsed, lessThan(const Duration(seconds: 2)));
    });

    test('cada motivo tiene una explicación', () {
      for (final motivo in MotivoNoEntendida.values) {
        expect(motivo.explicacion, isNotEmpty);
      }
    });
  });
}
