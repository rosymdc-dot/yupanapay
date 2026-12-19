// Qué hace: PROPONE la categoría de un movimiento y dice por qué. Usa dos cosas: las reglas de
//           palabras ("menú" es Comida) y lo que la persona ya corrigió. No usa internet ni
//           inteligencia artificial. No guarda nada: recibe los datos y responde.
// Lenguaje: Dart.
import 'memoria.dart';
import 'normalizador.dart';
import 'reglas_iniciales.dart';

/// Confianza de una regla de varias palabras ("pollo a la brasa"): es más precisa.
const confianzaVariasPalabras = 0.85;

/// Confianza de una regla de una sola palabra ("menú").
const confianzaUnaPalabra = 0.75;

/// Confianza de una regla inicial que cede ante cualquier otra señal. Son dos casos: la que
/// la persona ya corrigió varias veces, y la que apunta a "Otros", que no dice gran cosa.
const confianzaQueCede = 0.50;

/// Desde aquí una propuesta por palabras se puede anotar sin preguntar.
const confianzaParaAnotarSola = 0.80;

/// Una categoría propuesta para un movimiento.
class Propuesta {
  const Propuesta({
    required this.categoriaId,
    required this.confianza,
    required this.motivo,
    required this.sinPreguntar,
  });

  final String categoriaId;

  /// De 0 a 1. Sirve para ordenar las propuestas.
  final double confianza;

  /// Por qué se propone, para mostrarlo tal cual: `porque dice "menú"`. No repite el nombre de
  /// a quién se pagó, que es un dato de otra persona.
  final String motivo;

  /// True si es tan clara que se podría anotar sin preguntar. Antes de usarla hay que
  /// descartar un empate: para eso está [Clasificacion.segura].
  final bool sinPreguntar;
}

/// La respuesta del clasificador.
class Clasificacion {
  const Clasificacion({required this.opciones, required this.hayEmpate});

  /// Las mejores propuestas, la más clara primero. Vacía si la app no tiene idea.
  final List<Propuesta> opciones;

  /// True si las dos primeras son igual de claras: la app no sabe cuál es.
  final bool hayEmpate;

  /// La propuesta para cuando la persona está mirando y puede cambiarla en el momento.
  /// Null si no hay ninguna o si hay empate: adivinar haría perder la confianza en la app.
  Propuesta? get mejor => hayEmpate || opciones.isEmpty ? null : opciones.first;

  /// La propuesta que se puede anotar SIN preguntar, o null si hay que preguntar.
  Propuesta? get segura => mejor?.sinPreguntar == true ? mejor : null;
}

/// Propone categorías con las reglas y las correcciones que recibe al crearse. Si cambia
/// alguna, se crea otro.
class Clasificador {
  /// [categoriasDisponibles]: los identificadores que existen hoy, del mismo tipo que el
  /// movimiento (gasto o ingreso). Nunca se propone una que no esté aquí.
  ///
  /// [reglas]: todas las que valen; si no se indican, las iniciales. Si dos hablan de la misma
  /// palabra vale la última, así que las de la persona van después de las iniciales.
  ///
  /// [correcciones]: todo lo que la persona eligió, en cualquier orden.
  Clasificador({
    required Iterable<String> categoriasDisponibles,
    Iterable<ReglaDePalabra>? reglas,
    Iterable<Correccion> correcciones = const [],
  })  : _disponibles = categoriasDisponibles.toSet().toList(),
        _correcciones = correcciones.toList() {
    final porPatron = <String, _Regla>{};
    for (final regla in reglas ?? reglasIniciales) {
      final palabras = palabrasUtiles(regla.palabra);
      if (palabras.isEmpty || !_disponibles.contains(regla.categoriaId)) continue;
      porPatron[palabras.join(' ')] = _Regla(regla, palabras);
      _vocabulario.addAll(palabras);
    }
    // Las de varias palabras van primero para que su motivo, más claro, sea el que se muestre.
    _reglas = [
      ...porPatron.values.where((r) => r.esDeVarias),
      ...porPatron.values.where((r) => !r.esDeVarias),
    ];

    // De la más antigua a la más reciente. Con la misma fecha se respeta el orden en que
    // llegaron (`sort` de Dart no lo garantiza, por eso se compara también la posición).
    final enOrden = _correcciones.indexed.toList()
      ..sort((a, b) {
        final porFecha = a.$2.fecha.compareTo(b.$2.fecha);
        return porFecha != 0 ? porFecha : a.$1.compareTo(b.$1);
      });
    _historia = [
      for (final (_, c) in enOrden)
        (
          nombre: normalizarNombre(c.nombre),
          // Sin las palabras del nombre: si pagarle a "Luz Díaz" fue Comida, lo que se aprende
          // es sobre ella, no sobre la palabra "luz".
          frase: _frase(c.texto, sinLasDe: c.nombre),
          categoriaId: c.categoriaId,
        ),
    ];
  }

  final List<String> _disponibles;
  final List<Correccion> _correcciones;
  final _vocabulario = <String>{};
  late final List<_Regla> _reglas;
  late final List<({String? nombre, String frase, String categoriaId})> _historia;

  /// Propone hasta [maximo] categorías para un movimiento.
  ///
  /// [texto] es lo que la persona escribió o el nombre del negocio. [nombre] es a quién se
  /// pagó. No conviene pasar como [texto] las notas que arma la app ("Yape a Luz Díaz"): un
  /// nombre propio puede parecer una palabra conocida, como la luz de la casa.
  Clasificacion clasificar({String? texto, String? nombre, int maximo = 2}) {
    final porNombre = _aprendidoDelNombre(nombre);
    final candidatas = [
      if (porNombre != null)
        Propuesta(
          categoriaId: porNombre.categoriaId,
          confianza: porNombre.confianza,
          motivo: 'porque ${porNombre.veces} elegiste esta categoría para el mismo nombre',
          sinPreguntar: porNombre.firme,
        ),
      // Si ya se sabe qué es este nombre, sus palabras no vuelven a opinar por su cuenta.
      ..._porPalabras(_frase(texto, sinLasDe: porNombre == null ? null : nombre)),
    ];

    // Varias señales pueden apuntar a la misma categoría: vale la más clara, no se suman.
    final mejores = <String, Propuesta>{};
    for (final propuesta in candidatas) {
      final anterior = mejores[propuesta.categoriaId];
      if (anterior == null || propuesta.confianza > anterior.confianza) {
        mejores[propuesta.categoriaId] = propuesta;
      }
    }
    // A igual confianza, el orden de las categorías: así la respuesta es siempre la misma.
    final ordenadas = mejores.values.toList()
      ..sort((a, b) {
        final porConfianza = b.confianza.compareTo(a.confianza);
        if (porConfianza != 0) return porConfianza;
        return _disponibles.indexOf(a.categoriaId).compareTo(_disponibles.indexOf(b.categoriaId));
      });
    return Clasificacion(
      opciones: ordenadas.take(maximo).toList(),
      hayEmpate: ordenadas.length > 1 && ordenadas[0].confianza == ordenadas[1].confianza,
    );
  }

  /// Las categorías para poner como botones: primero las propuestas y, si faltan, las que la
  /// persona más usa y luego las demás. Así siempre hay qué tocar.
  List<String> categoriasParaBotones(
    Clasificacion clasificacion, {
    Iterable<String> masUsadas = const [],
    int cuantas = 2,
  }) =>
      <String>{
        ...clasificacion.opciones.map((o) => o.categoriaId),
        ...masUsadas.where(_disponibles.contains),
        ..._disponibles,
      }.take(cuantas).toList();

  /// Palabras nuevas que se le pueden ofrecer a la persona como regla (ver [palabrasPropuestas]).
  List<PalabraPropuesta> palabrasPorAprobar() => palabrasPropuestas(_correcciones, yaConocidas: _vocabulario)
      .where((p) => _disponibles.contains(p.categoriaId))
      .toList();

  Aprendido? _aprendidoDelNombre(String? nombre) {
    final buscado = normalizarNombre(nombre);
    if (buscado == null) return null;
    return _siExiste(aprenderDe([
      for (final c in _historia)
        if (c.nombre == buscado) c.categoriaId,
    ]));
  }

  Iterable<Propuesta> _porPalabras(String frase) sync* {
    for (final regla in _reglas.where((r) => r.estaEn(frase))) {
      final corregida = _correccionDe(regla);
      if (corregida != null) {
        yield Propuesta(
          categoriaId: corregida.categoriaId,
          confianza: corregida.confianza,
          motivo: 'porque dice "${regla.palabra}" y ${corregida.veces} elegiste esta categoría',
          sinPreguntar: corregida.firme && corregida.confianza >= confianzaParaAnotarSola,
        );
      }
      final confianza = corregida != null || regla.categoriaId == idCategoriaOtros
          ? confianzaQueCede
          : regla.esDeVarias
              ? confianzaVariasPalabras
              : confianzaUnaPalabra;
      yield Propuesta(
        categoriaId: regla.categoriaId,
        confianza: confianza,
        motivo: 'porque dice "${regla.palabra}"',
        sinPreguntar: confianza >= confianzaParaAnotarSola,
      );
    }
  }

  /// La categoría que la persona prefiere para la palabra de [regla], si no es la de la regla.
  Aprendido? _correccionDe(_Regla regla) {
    final aprendido = _siExiste(aprenderDe([
      for (final c in _historia)
        if (regla.estaEn(c.frase) && !_loExplicaOtra(regla, c.frase, c.categoriaId)) c.categoriaId,
    ]));
    return aprendido?.categoriaId == regla.categoriaId ? null : aprendido;
  }

  /// True si la categoría elegida se debe a otra palabra de la frase. En "almuerzo en el
  /// parque" → Comida, la razón es "almuerzo"; "parque" no tiene por qué dejar de ser Ocio.
  bool _loExplicaOtra(_Regla regla, String frase, String elegida) =>
      regla.categoriaId != elegida && _reglas.any((r) => r.categoriaId == elegida && r.estaEn(frase));

  /// Descarta lo aprendido sobre una categoría que la persona ya borró.
  Aprendido? _siExiste(Aprendido? aprendido) =>
      _disponibles.contains(aprendido?.categoriaId) ? aprendido : null;

  /// Las palabras útiles de [texto] entre espacios, listas para buscar una regla dentro.
  String _frase(String? texto, {String? sinLasDe}) {
    final fuera = palabrasUtiles(sinLasDe).toSet();
    final palabras = palabrasUtiles(texto).where((p) => !fuera.contains(p));
    return ' ${palabras.map((p) => enSingular(p, _vocabulario)).join(' ')} ';
  }
}

/// Una regla con sus palabras ya normalizadas.
class _Regla {
  _Regla(ReglaDePalabra regla, List<String> palabras)
      : palabra = regla.palabra,
        categoriaId = regla.categoriaId,
        esDeVarias = palabras.length > 1,
        _patron = ' ${palabras.join(' ')} ';

  final String palabra;
  final String categoriaId;
  final bool esDeVarias;

  /// Con un espacio a cada lado, para que "pan" no se encuentre dentro de "pantalón".
  final String _patron;

  bool estaEn(String frase) => frase.contains(_patron);
}
