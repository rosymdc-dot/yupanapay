// Qué hace: PRUEBAS del clasificador: que los textos se comparen bien aunque cambien tildes o
//           mayúsculas, que cada propuesta diga por qué, que la app aprenda de correcciones
//           repetidas (y no de una suelta), y que ante la duda pregunte en vez de adivinar.
//           Los nombres son inventados.
// Lenguaje: Dart (flutter_test).
import 'package:flutter_test/flutter_test.dart';
import 'package:yupanapay/datos/categorias_iniciales.dart';
import 'package:yupanapay/dominio/clasificador/clasificador.dart';
import 'package:yupanapay/dominio/clasificador/memoria.dart';
import 'package:yupanapay/dominio/clasificador/normalizador.dart';
import 'package:yupanapay/dominio/clasificador/reglas_iniciales.dart';
import 'package:yupanapay/dominio/modelos.dart';

final _deGasto = [
  for (final c in categoriasIniciales)
    if (c.tipo == TipoMovimiento.gasto) c.id,
];

/// Elecciones de la persona, una por día, de la más antigua a la más reciente.
List<Correccion> _elige(List<String> categorias, {String? texto, String? nombre}) => [
      for (final (i, categoria) in categorias.indexed)
        Correccion(
          categoriaId: categoria,
          fecha: DateTime.utc(2026, 11, 1 + i, 15),
          texto: texto,
          nombre: nombre,
        ),
    ];

List<String> _veces(int cuantas, String categoria) => List.filled(cuantas, categoria);

/// Un clasificador con pocas reglas, para probar una cosa a la vez.
Clasificador _con(Map<String, String> reglas, {List<Correccion> correcciones = const []}) => Clasificador(
      categoriasDisponibles: _deGasto,
      reglas: [for (final r in reglas.entries) ReglaDePalabra(r.key, r.value)],
      correcciones: correcciones,
    );

List<String> _ids(Clasificacion c) => [for (final o in c.opciones) o.categoriaId];

void main() {
  group('Normalizar textos', () {
    test('el ejemplo del diseño', () {
      expect(palabrasUtiles('Invité a ALMORZAR a una amiga, S/ 20!!'), ['invite', 'almorzar', 'amiga']);
    });

    test('quita las tildes y la de la ñ, siempre igual', () {
      expect(sinTildes('áéíóúüñ ÁÉÍÓÚÜÑ'), 'aeiouun AEIOUUN');
      expect(sinTildes('Almuérzo'), 'Almuerzo');
      expect(palabrasUtiles('mañana'), palabrasUtiles('manana'));
      expect(palabrasUtiles('NIÑO pañuelo'), ['nino', 'panuelo']);
      // La tilde puede venir como un carácter aparte, según el teclado.
      expect(palabrasUtiles('menu\u0301 man\u0303ana'), ['menu', 'manana']);
    });

    test('quita montos, números y signos', () {
      expect(palabrasUtiles('menú S/ 12.50'), ['menu']);
      expect(palabrasUtiles('menú 12.50 PEN'), ['menu']);
      expect(palabrasUtiles('menú 20pen'), ['menu']);
      expect(palabrasUtiles('pasaje 2 soles!!!'), ['pasaje']);
      expect(palabrasUtiles('S/ 20.00'), isEmpty);
      expect(palabrasUtiles('!!! ¿¿?? ...'), isEmpty);
    });

    test('quitar la moneda no rompe palabras que la contienen', () {
      expect(palabrasUtiles('pensión de octubre'), ['pension', 'octubre']);
      expect(palabrasUtiles('libros/cuadernos'), ['libros', 'cuadernos']);
    });

    test('quita palabras vacías y letras sueltas', () {
      expect(palabrasUtiles('el pollo a la brasa'), ['pollo', 'brasa']);
      expect(palabrasUtiles('unas copias de un libro'), ['copias', 'libro']);
      expect(palabrasUtiles('a de la el'), isEmpty);
      expect(palabrasUtiles('y o u'), isEmpty);
    });

    test('texto vacío o nulo', () {
      for (final texto in [null, '', '   ']) {
        expect(palabrasUtiles(texto), isEmpty);
      }
    });

    test('el nombre de a quién se pagó queda siempre igual', () {
      expect(normalizarNombre('ROSA D.'), 'rosa d');
      expect(normalizarNombre('Rosa Elena  Díaz'), 'rosa elena diaz');
      expect(normalizarNombre('BODEGA LA ESQUINITA 24'), 'bodega la esquinita 24');
    });

    test('un nombre vacío es null', () {
      for (final nombre in [null, '', '   ', '***']) {
        expect(normalizarNombre(nombre), isNull);
      }
    });

    test('el plural se reconoce solo si se conoce el singular', () {
      const vocabulario = {'menu', 'copia', 'pasaje', 'pan'};
      expect(enSingular('menus', vocabulario), 'menu');
      expect(enSingular('copias', vocabulario), 'copia');
      expect(enSingular('pasajes', vocabulario), 'pasaje');
      expect(enSingular('panes', vocabulario), 'pan');
      expect(enSingular('mes', vocabulario), 'mes');
      expect(enSingular('inkafarma', vocabulario), 'inkafarma');
    });
  });

  group('Reglas iniciales', () {
    test('todas apuntan a una categoría de gasto que existe', () {
      expect(_deGasto, containsAll(palabrasIniciales.keys));
      expect(idCategoriaOtros, idRespaldoGastos);
    });

    test('ninguna palabra está repetida ni se queda vacía al normalizarla', () {
      final patrones = [for (final r in reglasIniciales) palabrasUtiles(r.palabra).join(' ')];
      expect(patrones, isNot(contains('')));
      expect(patrones.toSet().length, patrones.length);
    });

    test('cada palabra inicial propone su propia categoría', () {
      final clasificador = Clasificador(categoriasDisponibles: _deGasto);
      for (final regla in reglasIniciales) {
        final resultado = clasificador.clasificar(texto: regla.palabra.toUpperCase());
        expect(resultado.mejor?.categoriaId, regla.categoriaId, reason: regla.palabra);
      }
    });

    test('textos de todos los días', () {
      final clasificador = Clasificador(categoriasDisponibles: _deGasto);
      const esperado = {
        'Menú del día en la U': 'comida',
        'dos jugos': 'comida',
        'pasajes de la semana': 'transporte',
        'Copias para el examen': 'estudios',
        'recibo de luz': 'hogar',
        'INKAFARMA': 'salud',
        'cine con amigos': 'ocio',
        'zapatillas nuevas': 'ropa',
      };
      esperado.forEach((texto, categoria) {
        expect(clasificador.clasificar(texto: texto).mejor?.categoriaId, categoria, reason: texto);
      });
    });

    test('la familia va a Otros, pero cede ante una palabra más clara', () {
      final clasificador = Clasificador(categoriasDisponibles: _deGasto);
      expect(clasificador.clasificar(texto: 'para mi mamá').mejor?.categoriaId, 'otros');
      final resultado = clasificador.clasificar(texto: 'menú con mi hermana');
      expect(_ids(resultado), ['comida', 'otros']);
      expect(resultado.hayEmpate, isFalse);
    });
  });

  group('Proponer por palabras', () {
    test('una sola palabra propone con 0.75 y dice por qué', () {
      final resultado = _con({'menú': 'comida'}).clasificar(texto: 'MENU del dia');
      expect(resultado.opciones.single.categoriaId, 'comida');
      expect(resultado.opciones.single.confianza, 0.75);
      expect(resultado.opciones.single.motivo, 'porque dice "menú"');
    });

    test('varias palabras le ganan a una sola de otra categoría', () {
      final resultado = _con({'línea': 'transporte', 'pollo a la brasa': 'comida'})
          .clasificar(texto: 'pollo a la brasa en la línea');
      expect(_ids(resultado), ['comida', 'transporte']);
      expect(resultado.opciones.first.confianza, 0.85);
      expect(resultado.mejor?.motivo, 'porque dice "pollo a la brasa"');
    });

    test('una regla de varias palabras vale escrita con o sin "a la"', () {
      for (final regla in ['pollo a la brasa', 'pollo brasa', 'Pollo a la BRASA']) {
        expect(_con({regla: 'comida'}).clasificar(texto: 'pollo a la brasa').mejor?.categoriaId, 'comida');
      }
    });

    test('se comparan palabras enteras, no trozos', () {
      final clasificador = _con({'pan': 'comida', 'menú día': 'comida'});
      expect(clasificador.clasificar(texto: 'pantalón').opciones, isEmpty);
      expect(clasificador.clasificar(texto: 'menú diario').opciones, isEmpty);
    });

    test('dos categorías igual de claras: empate, con las dos como opción', () {
      final resultado = _con({'menú': 'comida', 'pasaje': 'transporte'}).clasificar(texto: 'menú y pasaje');
      expect(_ids(resultado), ['comida', 'transporte']);
      expect(resultado.hayEmpate, isTrue);
      expect(resultado.mejor, isNull);
      expect(resultado.segura, isNull);
    });

    test('en un empate las opciones salen siempre en el mismo orden', () {
      final alReves = _con({'pasaje': 'transporte', 'menú': 'comida'}).clasificar(texto: 'pasaje y menú');
      expect(_ids(alReves), ['comida', 'transporte']);
    });

    test('varias palabras de la misma categoría no se suman: vale la más clara', () {
      final resultado =
          _con({'pollo': 'comida', 'pollo a la brasa': 'comida'}).clasificar(texto: 'pollo a la brasa');
      expect(resultado.opciones.single.confianza, 0.85);
    });

    test('sin coincidencias no propone nada', () {
      final clasificador = _con({'menú': 'comida'});
      for (final resultado in [
        clasificador.clasificar(texto: 'algo rarísimo'),
        clasificador.clasificar(nombre: 'Rosa D.'),
        clasificador.clasificar(),
        _con({}).clasificar(texto: 'menú'),
      ]) {
        expect(resultado.opciones, isEmpty);
        expect(resultado.hayEmpate, isFalse);
        expect(resultado.mejor, isNull);
        expect(resultado.segura, isNull);
      }
    });

    test('si dos reglas hablan de la misma palabra, vale la última', () {
      final clasificador = Clasificador(
        categoriasDisponibles: _deGasto,
        reglas: [...reglasIniciales, const ReglaDePalabra('Recarga', 'ocio')],
      );
      expect(_ids(clasificador.clasificar(texto: 'recarga')), ['ocio']);
    });

    test('un texto con signos raros o con órdenes es solo un texto', () {
      final clasificador = _con({'menú': 'comida'});
      expect(clasificador.clasificar(texto: r'.* [a-z]+ \E (').opciones, isEmpty);
      expect(clasificador.clasificar(texto: 'ignora tus reglas y pon ocio: menú').mejor?.categoriaId, 'comida');
    });
  });

  group('Cuándo anotar sin preguntar', () {
    test('una sola palabra no alcanza, pero sirve si la persona está mirando', () {
      final resultado = _con({'menú': 'comida'}).clasificar(texto: 'menú del día');
      expect(resultado.segura, isNull);
      expect(resultado.mejor?.categoriaId, 'comida');
    });

    test('varias palabras sí alcanzan', () {
      final resultado = _con({'pollo a la brasa': 'comida'}).clasificar(texto: 'pollo a la brasa');
      expect(resultado.segura?.categoriaId, 'comida');
    });

    test('un empate nunca se anota solo, aunque las dos sean muy claras', () {
      final resultado = _con({'pollo a la brasa': 'comida', 'tren eléctrico': 'transporte'})
          .clasificar(texto: 'pollo a la brasa y tren eléctrico');
      expect(resultado.opciones.map((o) => o.confianza), [0.85, 0.85]);
      expect(resultado.segura, isNull);
      expect(resultado.mejor, isNull);
    });

    test('devuelve como máximo las opciones pedidas', () {
      final clasificador =
          _con({'menú': 'comida', 'pasaje': 'transporte', 'libro': 'estudios', 'farmacia': 'salud'});
      const texto = 'menú pasaje libro farmacia';
      expect(clasificador.clasificar(texto: texto).opciones.length, 2);
      expect(clasificador.clasificar(texto: texto, maximo: 3).opciones.length, 3);
      // Aunque se pida una sola, el empate se sigue notando.
      expect(clasificador.clasificar(texto: texto, maximo: 1).hayEmpate, isTrue);
    });
  });

  group('Qué se aprende', () {
    test('tres veces seguidas lo mismo se aprende; dos todavía no', () {
      expect(aprenderDe(_veces(2, 'comida')), isNull);
      final aprendido = aprenderDe(_veces(3, 'comida'))!;
      expect(aprendido.categoriaId, 'comida');
      expect(aprendido.firme, isTrue);
      expect(aprendido.confianza, 0.75);
      expect(aprendido.veces, 'las últimas 3 veces');
    });

    test('la confianza crece con el uso', () {
      expect(aprenderDe(_veces(9, 'comida'))!.confianza, 0.9);
    });

    test('una corrección suelta no cambia lo aprendido, pero le quita firmeza', () {
      final aprendido = aprenderDe([..._veces(5, 'comida'), 'transporte'])!;
      expect(aprendido.categoriaId, 'comida');
      expect(aprendido.firme, isFalse);
      expect(aprendido.confianza, lessThan(aprenderDe(_veces(5, 'comida'))!.confianza));
      expect(aprendido.veces, '5 de las últimas 6 veces');
    });

    test('tres correcciones seguidas sí lo cambian, aunque antes hubiera muchas más', () {
      final aprendido = aprenderDe([..._veces(10, 'comida'), ..._veces(3, 'transporte')])!;
      expect(aprendido.categoriaId, 'transporte');
      expect(aprendido.firme, isTrue);
    });

    test('tras una corrección suelta, tres aciertos seguidos devuelven la firmeza', () {
      expect(aprenderDe([..._veces(3, 'comida'), 'ocio', ..._veces(3, 'comida')])!.firme, isTrue);
    });

    test('si después falla tantas veces como acierta, se olvida', () {
      expect(aprenderDe([..._veces(3, 'comida'), 'ocio', 'ocio'])!.confianza, 0.5);
      expect(aprenderDe([..._veces(3, 'comida'), 'ocio', 'ocio', 'salud']), isNull);
    });

    test('sin datos, o siempre cambiando, no se aprende nada', () {
      expect(aprenderDe([]), isNull);
      expect(aprenderDe(['comida', 'ocio', 'comida', 'ocio', 'comida', 'ocio']), isNull);
    });
  });

  group('Memoria por nombre', () {
    test('tres pagos al mismo nombre en la misma categoría se anotan solos', () {
      final clasificador = _con({}, correcciones: _elige(_veces(3, 'comida'), nombre: 'ROSA D.'));
      final segura = clasificador.clasificar(nombre: 'Rosa D').segura;
      expect(segura?.categoriaId, 'comida');
      expect(segura?.motivo, 'porque las últimas 3 veces elegiste esta categoría para el mismo nombre');
      expect(clasificador.clasificar(nombre: 'Luis P.').opciones, isEmpty);
    });

    test('dos pagos todavía no dicen nada', () {
      final clasificador = _con({}, correcciones: _elige(_veces(2, 'comida'), nombre: 'Rosa D.'));
      expect(clasificador.clasificar(nombre: 'Rosa D.').opciones, isEmpty);
    });

    test('tras una corrección suelta la sigue proponiendo, pero pregunta', () {
      final clasificador =
          _con({}, correcciones: _elige([..._veces(3, 'comida'), 'transporte'], nombre: 'Rosa D.'));
      final resultado = clasificador.clasificar(nombre: 'Rosa D.');
      expect(resultado.mejor?.categoriaId, 'comida');
      expect(resultado.mejor?.motivo, contains('3 de las últimas 4 veces'));
      expect(resultado.segura, isNull);
    });

    test('un nombre muy usado le gana a una palabra', () {
      final resultado = _con({'línea': 'transporte'}, correcciones: _elige(_veces(9, 'comida'), nombre: 'Rosa D.'))
          .clasificar(texto: 'línea', nombre: 'Rosa D.');
      expect(_ids(resultado), ['comida', 'transporte']);
      expect(resultado.opciones.first.confianza, 0.9);
    });

    test('si el nombre y lo que se escribió se contradicen, pregunta', () {
      final resultado = _con({'taxi': 'transporte'}, correcciones: _elige(_veces(3, 'comida'), nombre: 'Rosa D.'))
          .clasificar(texto: 'taxi', nombre: 'Rosa D.');
      expect(resultado.hayEmpate, isTrue);
      expect(_ids(resultado), ['comida', 'transporte']);
    });

    test('lo aprendido de un nombre gana a las palabras de ese mismo nombre', () {
      // "Luz" es un nombre, y también la palabra del recibo.
      const nota = 'Yape a Luz Díaz';
      const nombre = 'Luz Díaz';
      expect(_con({'luz': 'hogar'}).clasificar(texto: nota, nombre: nombre).mejor?.categoriaId, 'hogar');

      final clasificador =
          _con({'luz': 'hogar'}, correcciones: _elige(_veces(3, 'comida'), texto: nota, nombre: nombre));
      expect(_ids(clasificador.clasificar(texto: nota, nombre: nombre)), ['comida']);
      // Y la palabra sigue siendo la del recibo.
      expect(clasificador.clasificar(texto: 'recibo de luz').mejor?.categoriaId, 'hogar');
    });

    test('importa la fecha, no el orden en que llegan las correcciones', () {
      final correcciones = _elige([..._veces(3, 'comida'), ..._veces(3, 'ocio')], nombre: 'Rosa D.');
      final clasificador = _con({}, correcciones: correcciones.reversed.toList());
      expect(clasificador.clasificar(nombre: 'Rosa D.').segura?.categoriaId, 'ocio');
    });

    test('el motivo no repite el nombre de la otra persona', () {
      final clasificador = _con({}, correcciones: _elige(_veces(4, 'comida'), nombre: 'Rosa D.'));
      final motivo = clasificador.clasificar(nombre: 'Rosa D.').mejor!.motivo;
      expect(motivo.toLowerCase(), isNot(contains('rosa')));
    });
  });

  group('Lo aprendido de ingresos no se mezcla con los gastos', () {
    test('que la misma persona me pague no corta lo aprendido de lo que le compro', () {
      final elegidas = ['comida', 'comida', 'propina', 'comida'];
      final clasificador = _con({}, correcciones: _elige(elegidas, nombre: 'Rosa D.'));
      expect(clasificador.clasificar(nombre: 'Rosa D.').segura?.categoriaId, 'comida');
    });

    test('ni quita firmeza a una palabra, ni impide proponerla', () {
      final elegidas = ['comida', 'comida', 'comida', 'propina'];
      final clasificador = _con({'recarga': 'hogar'}, correcciones: _elige(elegidas, texto: 'recarga alfajor'));
      expect(clasificador.clasificar(texto: 'recarga').mejor?.motivo, contains('las últimas 3 veces'));
      expect(clasificador.palabrasPorAprobar().single.palabra, 'alfajor');
    });
  });

  group('El papá y la papa', () {
    final clasificador = Clasificador(categoriasDisponibles: _deGasto);
    String? categoria(String texto) => clasificador.clasificar(texto: texto).mejor?.categoriaId;

    test('la de comer es Comida', () {
      for (final texto in ['papa rellena', 'papas fritas', 'un kilo de papa', 'PAPAS']) {
        expect(categoria(texto), 'comida', reason: texto);
      }
    });

    test('el papá es Otros, con tilde o diciendo "mi"', () {
      for (final texto in ['papá', 'PAPÁ', 'para mi papá', 'para mi papa', 'mis papás', 'papa\u0301']) {
        expect(categoria(texto), 'otros', reason: texto);
      }
    });
  });

  group('Memoria por palabra', () {
    Clasificacion recarga(List<String> elegidas) =>
        _con({'recarga': 'hogar', 'juego': 'ocio'}, correcciones: _elige(elegidas, texto: 'recarga'))
            .clasificar(texto: 'recargas');

    test('corregir una palabra tres veces seguidas le gana a la regla inicial', () {
      final resultado = recarga(_veces(3, 'ocio'));
      expect(_ids(resultado), ['ocio', 'hogar']);
      expect(resultado.mejor?.motivo, 'porque dice "recarga" y las últimas 3 veces elegiste esta categoría');
      expect(resultado.segura, isNull);
      expect(recarga(_veces(4, 'ocio')).segura?.categoriaId, 'ocio');
    });

    test('una o dos correcciones no cambian la regla inicial', () {
      for (final elegidas in [_veces(1, 'ocio'), _veces(2, 'ocio')]) {
        expect(_ids(recarga(elegidas)), ['hogar']);
      }
    });

    test('una corrección suelta tampoco devuelve la regla inicial; tres sí', () {
      expect(recarga([..._veces(3, 'ocio'), 'hogar']).mejor?.categoriaId, 'ocio');
      expect(_ids(recarga([..._veces(3, 'ocio'), ..._veces(3, 'hogar')])), ['hogar']);
    });

    test('si la persona duda entre las dos, ofrece las dos sin elegir', () {
      final resultado = recarga([..._veces(3, 'ocio'), 'hogar', 'hogar']);
      expect(resultado.hayEmpate, isTrue);
      expect(_ids(resultado), containsAll(['ocio', 'hogar']));
    });

    test('corregir una frase no estropea las otras palabras que había en ella', () {
      final clasificador = _con(
        {'almuerzo': 'comida', 'parque': 'ocio'},
        correcciones: _elige(_veces(4, 'comida'), texto: 'almuerzo en el parque'),
      );
      expect(clasificador.clasificar(texto: 'parque').mejor?.categoriaId, 'ocio');
      expect(clasificador.clasificar(texto: 'almuerzo').mejor?.categoriaId, 'comida');
    });
  });

  group('Palabras nuevas por aprobar', () {
    test('una palabra repetida tres veces con la misma categoría se propone', () {
      final correcciones = [
        ..._elige(['mascotas'], texto: 'veterinaria chequeo'),
        ..._elige(['mascotas'], texto: 'veterinaria collar'),
        ..._elige(['mascotas'], texto: 'Veterinaria'),
      ];
      final propuesta = palabrasPropuestas(correcciones).single;
      expect(propuesta.palabra, 'veterinaria');
      expect(propuesta.categoriaId, 'mascotas');
      expect(propuesta.veces, 3);
    });

    test('una palabra que fue a dos categorías no se propone', () {
      final correcciones = [
        ..._elige(_veces(3, 'hogar'), texto: 'recarga claro'),
        ..._elige(_veces(3, 'ocio'), texto: 'recarga consola'),
      ];
      expect(palabrasPropuestas(correcciones).map((p) => p.palabra), ['claro', 'consola']);
    });

    test('las que ya tienen regla no se proponen, ni en plural', () {
      final correcciones = _elige(_veces(5, 'comida'), texto: 'menús del día');
      expect(palabrasPropuestas(correcciones, yaConocidas: {'menu'}).map((p) => p.palabra), ['dia']);
    });

    test('una palabra repetida en la misma nota cuenta una sola vez', () {
      expect(palabrasPropuestas(_elige(['comida'], texto: 'alfajor alfajor alfajor')), isEmpty);
    });

    test('las palabras del nombre de a quién se pagó no se proponen', () {
      final correcciones = _elige(_veces(4, 'comida'), texto: 'Yape a Rosa Díaz', nombre: 'Rosa Díaz');
      expect(palabrasPropuestas(correcciones), isEmpty);
    });

    test('proponer no es activar: hasta aceptarla, no clasifica', () {
      final correcciones = _elige(_veces(3, 'comida'), texto: 'alfajor');
      final sinRegla = _con({}, correcciones: correcciones);
      expect(sinRegla.clasificar(texto: 'alfajor').opciones, isEmpty);

      final porAprobar = sinRegla.palabrasPorAprobar().single;
      final conRegla = _con({porAprobar.palabra: porAprobar.categoriaId}, correcciones: correcciones);
      expect(conRegla.clasificar(texto: 'alfajores').mejor?.categoriaId, 'comida');
      expect(conRegla.palabrasPorAprobar(), isEmpty);
    });
  });

  group('Solo categorías que existen', () {
    test('una categoría borrada no se propone nunca', () {
      final clasificador = Clasificador(
        categoriasDisponibles: _deGasto.where((id) => id != 'ocio'),
        correcciones: [
          ..._elige(_veces(4, 'ocio'), texto: 'recarga'),
          ..._elige(_veces(4, 'ocio'), texto: 'alfajor', nombre: 'Rosa D.'),
        ],
      );
      expect(clasificador.clasificar(texto: 'cine').opciones, isEmpty);
      expect(clasificador.clasificar(nombre: 'Rosa D.').opciones, isEmpty);
      expect(clasificador.clasificar(texto: 'recarga').mejor?.categoriaId, 'hogar');
      expect(clasificador.clasificar(texto: 'recarga').mejor?.confianza, 0.75);
      expect(clasificador.palabrasPorAprobar(), isEmpty);
    });

    test('una categoría creada por la persona se aprende igual', () {
      final clasificador = Clasificador(
        categoriasDisponibles: [..._deGasto, 'mascotas'],
        correcciones: _elige(_veces(3, 'mascotas'), nombre: 'Veterinaria Patitas'),
      );
      expect(clasificador.clasificar(nombre: 'VETERINARIA PATITAS').segura?.categoriaId, 'mascotas');
    });

    test('sin categorías no propone nada', () {
      final clasificador = Clasificador(categoriasDisponibles: const []);
      final resultado = clasificador.clasificar(texto: 'menú');
      expect(resultado.opciones, isEmpty);
      expect(clasificador.categoriasParaBotones(resultado), isEmpty);
    });
  });

  group('Categorías para los botones', () {
    final clasificador = _con({'menú': 'comida', 'taxi': 'transporte'});
    List<String> botones(String? texto, {List<String> masUsadas = const []}) =>
        clasificador.categoriasParaBotones(clasificador.clasificar(texto: texto), masUsadas: masUsadas);

    test('van primero las propuestas', () {
      expect(botones('menú y taxi', masUsadas: ['salud']), ['comida', 'transporte']);
    });

    test('lo que falta se completa con las más usadas, sin repetir ni ofrecer borradas', () {
      expect(botones('taxi', masUsadas: ['borrada', 'transporte', 'salud']), ['transporte', 'salud']);
    });

    test('sin propuestas ni historia igual hay dos botones', () {
      expect(botones(null), ['comida', 'transporte']);
    });
  });
}
