// Qué hace: PRUEBAS de las reglas para no cansar con preguntas: montos chicos, horas de
//           silencio (en hora de Lima), tope por hora, pagos seguidos, y qué regla gana
//           cuando se cumplen dos a la vez.
// Lenguaje: Dart (flutter_test).
import 'package:flutter_test/flutter_test.dart';
import 'package:yupanapay/dominio/antifatiga.dart';

/// Un momento en que en Lima son las [hora]:[minuto].
DateTime _enLima(int hora, [int minuto = 0]) => DateTime.utc(2026, 11, 10, hora + 5, minuto);

/// Decide sobre un gasto de 20.00 a la una de la tarde, salvo lo que se indique.
DecisionDeAviso _decidir({
  bool esGasto = true,
  int montoCentimos = 2000,
  DateTime? ahora,
  bool entreMisCuentas = false,
  int preguntasUltimaHora = 0,
  int pagosEnRafaga = 1,
  String? categoriaSegura,
  AjustesAntifatiga ajustes = const AjustesAntifatiga(),
}) =>
    decidirAviso(
      esGasto: esGasto,
      montoCentimos: montoCentimos,
      ahora: ahora ?? _enLima(13),
      entreMisCuentas: entreMisCuentas,
      preguntasUltimaHora: preguntasUltimaHora,
      pagosEnRafaga: pagosEnRafaga,
      categoriaSegura: categoriaSegura,
      ajustes: ajustes,
    );

/// De fábrica no hay silencio; estas pruebas comprueban que, si se pone, se respeta.
const _conSilencio = AjustesAntifatiga(silencioDesdeHora: 23, silencioHastaHora: 7);

/// Igual con el tope por hora.
const _conTope = AjustesAntifatiga(maximoPorHora: 4);

final _preguntar = isA<Preguntar>();
final _porRevisar = isA<DejarPorRevisar>();
Matcher _anotaSola(String id) => isA<AnotarSola>().having((d) => d.categoriaId, 'categoriaId', id);

void main() {
  group('Cada regla por separado', () {
    test('un gasto normal de día se pregunta', () {
      expect(_decidir(), _preguntar);
    });

    test('un ingreso nunca se pregunta', () {
      expect(_decidir(esGasto: false, montoCentimos: 110000), isA<NoAvisar>());
    });

    test('pasar dinero entre mis cuentas tampoco', () {
      expect(_decidir(entreMisCuentas: true), isA<NoAvisar>());
    });

    test('lo que la app ya sabe se anota solo', () {
      expect(_decidir(montoCentimos: 350, categoriaSegura: 'transporte'), _anotaSola('transporte'));
    });

    test('un monto chico queda por revisar', () {
      expect(_decidir(montoCentimos: 150), _porRevisar);
    });

    test('el límite del monto es exacto', () {
      expect(_decidir(montoCentimos: 500), _preguntar);
      expect(_decidir(montoCentimos: 499), _porRevisar);
    });

    test('de fábrica también pregunta de noche', () {
      for (final hora in [23, 0, 3, 6]) {
        expect(_decidir(ahora: _enLima(hora)), _preguntar, reason: 'a las $hora');
      }
    });

    test('con horas de silencio, de noche no se molesta', () {
      for (final hora in [23, 0, 3, 6]) {
        expect(_decidir(ahora: _enLima(hora), ajustes: _conSilencio), _porRevisar, reason: 'a las $hora');
      }
      expect(_decidir(ahora: _enLima(6, 59), ajustes: _conSilencio), _porRevisar);
    });

    test('a las siete ya se puede preguntar, y a las 22:59 todavía', () {
      expect(_decidir(ahora: _enLima(7), ajustes: _conSilencio), _preguntar);
      expect(_decidir(ahora: _enLima(22, 59), ajustes: _conSilencio), _preguntar);
      expect(_decidir(ahora: _enLima(22), ajustes: const AjustesAntifatiga(silencioDesdeHora: 22)), _porRevisar);
    });

    test('el silencio también funciona sin cruzar la medianoche', () {
      const siesta = AjustesAntifatiga(silencioDesdeHora: 13, silencioHastaHora: 15);
      expect(_decidir(ahora: _enLima(12), ajustes: siesta), _preguntar);
      expect(_decidir(ahora: _enLima(13), ajustes: siesta), _porRevisar);
      expect(_decidir(ahora: _enLima(14), ajustes: siesta), _porRevisar);
      expect(_decidir(ahora: _enLima(15), ajustes: siesta), _preguntar);
    });

    test('si empieza y termina a la misma hora, no hay silencio', () {
      const sinSilencio = AjustesAntifatiga(silencioDesdeHora: 0, silencioHastaHora: 0);
      for (final hora in [0, 3, 12, 23]) {
        expect(_decidir(ahora: _enLima(hora), ajustes: sinSilencio), _preguntar, reason: 'a las $hora');
      }
    });

    test('de fábrica no hay tope por hora', () {
      expect(_decidir(preguntasUltimaHora: 40), _preguntar);
    });

    test('con tope por hora, pasado el tope queda por revisar', () {
      expect(_decidir(preguntasUltimaHora: 3, ajustes: _conTope), _preguntar);
      expect(_decidir(preguntasUltimaHora: 4, ajustes: _conTope), _porRevisar);
    });

    test('tres pagos seguidos se juntan en un aviso', () {
      expect(_decidir(pagosEnRafaga: 2), _preguntar);
      expect(_decidir(pagosEnRafaga: 3), isA<AgruparPagos>());
    });

    test('los límites se pueden cambiar', () {
      const exigente = AjustesAntifatiga(montoMinimoCentimos: 2000, maximoPorHora: 1);
      expect(_decidir(montoCentimos: 1500, ajustes: exigente), _porRevisar);
      expect(_decidir(montoCentimos: 2500, preguntasUltimaHora: 1, ajustes: exigente), _porRevisar);
    });
  });

  group('Cuando se cumplen varias a la vez', () {
    test('un ingreso con todo en contra sigue sin avisarse', () {
      final decision = _decidir(
        esGasto: false,
        montoCentimos: 150,
        ahora: _enLima(2),
        preguntasUltimaHora: 9,
        pagosEnRafaga: 5,
        categoriaSegura: 'comida',
      );
      expect(decision, isA<NoAvisar>());
    });

    test('lo que la app ya sabe se anota aunque sea poco o de madrugada', () {
      expect(_decidir(montoCentimos: 150, ahora: _enLima(2), categoriaSegura: 'comida'), _anotaSola('comida'));
    });

    test('el monto chico, la noche y el tope ganan a los pagos seguidos', () {
      expect(_decidir(montoCentimos: 150, pagosEnRafaga: 5), _porRevisar);
      expect(_decidir(ahora: _enLima(2), pagosEnRafaga: 5, ajustes: _conSilencio), _porRevisar);
      expect(_decidir(preguntasUltimaHora: 4, pagosEnRafaga: 5, ajustes: _conTope), _porRevisar);
    });
  });

  group('Horas y ventanas de tiempo', () {
    test('la hora es la de Lima, aunque el momento venga en otra zona', () {
      expect(horaDeLima(DateTime.utc(2026, 11, 10, 4, 30)), 23);
      expect(horaDeLima(DateTime.utc(2026, 11, 10, 12)), 7);
      final instante = DateTime.utc(2026, 11, 10, 18);
      expect(horaDeLima(instante.toLocal()), horaDeLima(instante));
    });

    test('cuenta solo lo que cae dentro de la ventana', () {
      final ahora = _enLima(13);
      final momentos = [
        ahora,
        ahora.subtract(const Duration(minutes: 1)),
        ahora.subtract(ventanaDeRafaga),
        ahora.subtract(const Duration(minutes: 3)),
        ahora.add(const Duration(minutes: 1)),
      ];
      expect(cuantosRecientes(momentos, ahora, ventanaDeRafaga), 3);
      expect(cuantosRecientes(momentos, ahora, ventanaDePreguntas), 4);
      expect(cuantosRecientes(const [], ahora, ventanaDeRafaga), 0);
    });
  });
}
