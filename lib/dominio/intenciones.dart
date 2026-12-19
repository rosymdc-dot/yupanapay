// Qué hace: entiende lo que la persona ESCRIBE EN EL CHAT y dice qué quiere hacer: anotar un
//           gasto ("15 almuerzo"), saber cuánto gastó, preguntar si puede gastar algo, ver
//           lo que falta revisar, corregir, deshacer o pedir ayuda. Son reglas sobre texto:
//           funciona sin internet. No guarda nada; si no entiende, lo dice y no adivina.
// Lenguaje: Dart.
import 'extractor_monto.dart' show leerCifra;

/// Tope de una frase del chat. Un gasto o una pregunta caben de sobra; algo más largo es un
/// texto pegado por error.
const largoMaximoDeFrase = 300;

/// Los periodos por los que se puede preguntar.
enum PeriodoConsulta { hoy, ayer, semana, semanaPasada, mes, mesPasado }

extension PeriodoConsultaTexto on PeriodoConsulta {
  String get etiqueta => switch (this) {
        PeriodoConsulta.hoy => 'hoy',
        PeriodoConsulta.ayer => 'ayer',
        PeriodoConsulta.semana => 'esta semana',
        PeriodoConsulta.semanaPasada => 'la semana pasada',
        PeriodoConsulta.mes => 'este mes',
        PeriodoConsulta.mesPasado => 'el mes pasado',
      };
}

/// Lo que la persona quiso decir. Las categorías se devuelven con el nombre tal como se
/// recibió en la lista, para poder buscarlas después.
sealed class Intencion {
  const Intencion();
}

/// "15 almuerzo", "gasté 5 en menú", "pasaje 2.50".
class RegistrarGasto extends Intencion {
  const RegistrarGasto({
    required this.montoCentimos,
    required this.texto,
    this.categoria,
    this.periodo,
    this.pareceIngreso = false,
  });

  final int montoCentimos;

  /// La frase sin el monto, como se escribió. Vacía si solo se escribió el monto.
  final String texto;

  /// La categoría, solo si la frase nombra una ("20 comida"). Si es null, hay que
  /// averiguarla a partir del [texto].
  final String? categoria;

  /// Cuándo fue, si la frase lo dice ("ayer 15 taxi"). Null si no lo dice: es de hoy. Con
  /// "semana" o "mes" no se sabe el día exacto.
  final PeriodoConsulta? periodo;

  /// True si parece dinero que ENTRÓ ("me pagaron 500"). Conviene confirmarlo antes de
  /// guardarlo: anotado como gasto, restaría en vez de sumar.
  final bool pareceIngreso;
}

/// "¿cuánto gasté hoy?", "comida esta semana", "en qué gasto más".
class ConsultarGasto extends Intencion {
  const ConsultarGasto({
    required this.periodo,
    this.categoria,
    this.periodoSupuesto = false,
    this.porCategoria = false,
  });

  final PeriodoConsulta periodo;
  final String? categoria;

  /// True si la frase no dijo un periodo conocido ("en 5 días", o nada) y se tomó hoy. La
  /// respuesta debe decir de qué periodo habla.
  final bool periodoSupuesto;

  /// True si se pregunta EN QUÉ se gasta más, y no cuánto.
  final bool porCategoria;
}

/// "¿puedo gastar 15?", "¿me alcanza para 30?".
class PuedoGastar extends Intencion {
  const PuedoGastar({required this.montoCentimos, this.categoria});
  final int montoCentimos;
  final String? categoria;
}

/// "¿cuánto puedo gastar?", "me alcanza", "mi saldo".
class VerSaldo extends Intencion {
  const VerSaldo();
}

/// "pendientes", "¿qué me falta?", "por revisar".
class VerPendientes extends Intencion {
  const VerPendientes();
}

/// "el último fue pasaje", "cambia el de 20 a comida".
class Corregir extends Intencion {
  const Corregir({this.categoria, this.montoCentimos});

  /// La categoría NUEVA. Null si la frase no nombra una que exista, o nombra varias: hay
  /// que preguntar, no elegir por la persona.
  final String? categoria;

  /// De qué gasto habla ("el de 20"). Null si es el último.
  final int? montoCentimos;
}

/// "borra el último", "deshacer", "borra el de 20".
class Deshacer extends Intencion {
  const Deshacer({this.montoCentimos});

  /// De qué gasto habla ("el de 20"). Null si es el último.
  final int? montoCentimos;
}

/// "ayuda", "?".
class PedirAyuda extends Intencion {
  const PedirAyuda();
}

/// Por qué no se entendió, para poder explicarlo.
enum MotivoNoEntendida {
  /// No calza con nada de lo que el chat sabe hacer.
  sinPista,

  /// Hay un número que no se puede tomar como monto ("0", "-15", "1.250").
  montoNoClaro,

  /// Hay más de un número y no se sabe cuál es el monto ("2 panes 3").
  variosMontos,

  /// El monto está en otra moneda ("15 dólares").
  otraMoneda,

  /// Pasa de [largoMaximoDeFrase].
  muyLarga,
}

extension MotivoNoEntendidaTexto on MotivoNoEntendida {
  String get explicacion => switch (this) {
        MotivoNoEntendida.sinPista => 'No entendí esa frase. Prueba con "15 almuerzo" o "cuánto gasté hoy".',
        MotivoNoEntendida.montoNoClaro => 'No pude leer el monto. Prueba así: "15.50 almuerzo".',
        MotivoNoEntendida.variosMontos => 'Vi más de un número. Marca el monto con S/, por ejemplo: "2 panes S/ 3".',
        MotivoNoEntendida.otraMoneda => 'El monto parece estar en otra moneda. Escríbelo solo con el número.',
        MotivoNoEntendida.muyLarga => 'La frase es muy larga. Prueba con un gasto o una pregunta a la vez.',
      };
}

/// Todo lo que no se entendió.
class NoEntendida extends Intencion {
  const NoEntendida(this.frase, [this.motivo = MotivoNoEntendida.sinPista]);

  /// Lo que se escribió, sin cambios.
  final String frase;
  final MotivoNoEntendida motivo;
}

// ── Las reglas ──
//
// Se prueban sobre la frase en minúsculas, sin tildes y sin signos.

final _soloInterrogacion = RegExp(r'^[¿?\s]*\?[¿?\s]*$');
const _frasesDeAyuda = {'ayuda', 'ayudame', 'que puedes hacer', 'que puedo escribir'};

final _pendientes = RegExp(
  r'^(?:(?:ver|mis|los|hay|tengo|cuantos) )*pendientes?\b|\bpor revisar\b|\bque (?:me )?faltan?\b|\bme faltan?$',
);

final _puedoGastar = RegExp(r'\bpuedo (?:gastar|comprar|pagar)\b|\bme alcanza\b');
final _saldo = RegExp(
  r'\bme quedan?\b|\bcuanto tengo\b|^(?:(?:cual|cuanto) es )?(?:(?:ver|mi|el) )*(?:saldo|disponible)(?: hoy| por dia)?$',
);

/// Se piden palabras ENTERAS: con solo el comienzo, "borrador 2.50" (un útil escolar)
/// borraría el último gasto.
const _verbosDeBorrar = {
  'borra', 'borrar', 'borralo', 'borrame', 'deshacer', 'deshaz', 'elimina', 'eliminar', //
  'eliminalo', 'quita', 'quitar', 'quitalo',
};

/// Lo único que puede acompañar a "borra". Si dice otra cosa ("borra la comida"), no se
/// borra nada: equivocarse aquí hace perder un dato.
const _juntoABorrar = {
  'el', 'la', 'lo', 'ese', 'esa', 'eso', 'este', 'esta', 'esto', 'mi', 'ultimo', 'ultima', //
  'gasto', 'movimiento', 'registro', 'de', 'que', 'puse', 'anote', 'hice', 'por', 'favor', //
  's', 'sol', 'soles',
};

final _preguntaEnQue = RegExp(r'\ben que (?:gast|se me)|^cual(?:es)?\b.*\bgast');
final _preguntaCuanto = RegExp(r'\bcuant[oa]s?\b');
final _hablaDeGastar = RegExp(r'\b(?:gast\w*|llevo|pague|pagado|compre|se me (?:va|fue|ha))\b');
final _hablaDeIngreso = RegExp(
  r'\bme (?:pagaron|depositaron|dieron|yapearon|plinearon|transfirieron|enviaron|devolvieron)\b'
  r'|\b(?:recibi|cobre|gane|ingrese)\b|^ingresos?\b',
);

final _corregir = RegExp(
  r'^(?:(?:el|la|lo) ultim[oa]|cambia|cambialo|cambiar (?:el|la|lo)|corrige|corrigelo|corregir)\b',
);

/// Frases con monto que no cuentan un gasto ya hecho: "debo 20", "tengo 20 soles", "no gasté
/// 15", "me falta pagar 50". Anotarlas restaría dinero que no salió.
final _noEsGastoHecho = RegExp(
  r'\bme (?:faltan?|deben?)\b|^(?:no|tengo|debo|quiero|necesito|voy a)\b',
);

final _otraMoneda = RegExp(r'\$|€|\b(?:dolar|dolares|usd|euros?)\b');

/// Entiende una frase del chat. [categorias] son los nombres de las categorías de la
/// persona, como los escribió.
///
/// El ORDEN de las reglas es la prioridad, de la más específica a la más general: en
/// "¿cuánto gasté en 5 días?" hay un 5, pero la pregunta se reconoce antes de buscar un
/// gasto; y "borra el último" se revisa antes que "el último fue pasaje".
Intencion entenderFrase(String frase, {Iterable<String> categorias = const []}) {
  if (frase.length > largoMaximoDeFrase) return NoEntendida(frase, MotivoNoEntendida.muyLarga);
  if (_soloInterrogacion.hasMatch(frase)) return const PedirAyuda();

  // Las tildes sueltas (algunos teclados mandan "a" + "´") se quitan antes: así la versión
  // sin tildes tiene el mismo largo y cada letra está en el mismo lugar.
  final original = frase.replaceAll(RegExp('[\u0300-\u036f]'), '');
  final simple = _minusculasSinTildes(original);
  final palabras = _palabrasDe(simple);
  if (palabras.isEmpty) return NoEntendida(frase);
  final corrida = palabras.join(' ');

  final montos = _leerMontos(simple);
  final monto = montos.elegido;
  final sinMonto = NoEntendida(frase, montos.problema ?? MotivoNoEntendida.sinPista);
  final nombradas = _categoriasEn(palabras, categorias);
  final categoria = nombradas.isEmpty ? null : nombradas.first.nombre;
  final periodo = _periodoDe(corrida);

  ConsultarGasto consulta({bool porCategoria = false}) => ConsultarGasto(
        periodo: periodo ?? PeriodoConsulta.hoy,
        categoria: categoria,
        periodoSupuesto: periodo == null,
        porCategoria: porCategoria,
      );

  if (_frasesDeAyuda.contains(corrida)) return const PedirAyuda();
  if (_pendientes.hasMatch(corrida)) return const VerPendientes();

  // Antes que "cuánto gasté": "¿cuánto puedo gastar?" pregunta por lo que queda.
  if (_puedoGastar.hasMatch(corrida)) {
    if (corrida.contains('cuanto puedo') || !montos.hayNumero) return const VerSaldo();
    return monto == null ? sinMonto : PuedoGastar(montoCentimos: monto.centimos, categoria: categoria);
  }
  if (_saldo.hasMatch(corrida)) return const VerSaldo();

  if (_verbosDeBorrar.contains(palabras.first)) {
    final seEntiende = palabras.skip(1).every((p) => _juntoABorrar.contains(p) || _esNumero(p));
    if (!seEntiende || (montos.hayNumero && monto == null)) return sinMonto;
    return Deshacer(montoCentimos: monto?.centimos);
  }

  // Una pregunta nunca anota un gasto, aunque tenga un número.
  if (_preguntaEnQue.hasMatch(corrida)) return consulta(porCategoria: true);
  if (_preguntaCuanto.hasMatch(corrida)) {
    final deIngresos = _hablaDeIngreso.hasMatch(corrida) && categoria == null;
    final deGastos =
        _hablaDeGastar.hasMatch(corrida) || categoria != null || periodo != null || palabras.length == 1;
    return deGastos && !deIngresos ? consulta() : NoEntendida(frase);
  }

  if (_corregir.hasMatch(corrida)) {
    if (montos.hayNumero && monto == null) return sinMonto;
    return Corregir(categoria: _categoriaNueva(palabras, nombradas), montoCentimos: monto?.centimos);
  }

  if (!montos.hayNumero) {
    // Una categoría o un periodo sin monto son una pregunta: "comida esta semana", "ayer".
    final deIngresos = _hablaDeIngreso.hasMatch(corrida) && categoria == null;
    return (categoria != null || periodo != null) && !deIngresos ? consulta() : NoEntendida(frase);
  }

  if (frase.contains('?') || frase.contains('¿') || _noEsGastoHecho.hasMatch(corrida)) return NoEntendida(frase);
  if (monto == null) return sinMonto;
  if (!monto.enSoles && _otraMoneda.hasMatch(simple)) return NoEntendida(frase, MotivoNoEntendida.otraMoneda);
  return RegistrarGasto(
    montoCentimos: monto.centimos,
    texto: _sinElMonto(original, monto),
    categoria: nombradas.length == 1 ? categoria : null,
    periodo: periodo,
    pareceIngreso: _hablaDeIngreso.hasMatch(corrida),
  );
}

// ── Montos ──

class _Monto {
  const _Monto(this.centimos, this.inicio, this.fin, {required this.enSoles, required this.conDecimales});
  final int centimos;

  /// Desde dónde hasta dónde ocupa en la frase, con su "S/" o "soles".
  final int inicio;
  final int fin;
  final bool enSoles;
  final bool conDecimales;
}

/// Lo que se sacó de los números de la frase.
class _Montos {
  const _Montos({this.elegido, this.problema, required this.hayNumero});
  final _Monto? elegido;

  /// Por qué no se pudo elegir, si había algún número.
  final MotivoNoEntendida? problema;

  /// True si la frase tiene un número que pretende ser un monto, aunque no se entienda.
  /// Las fechas, las horas y cosas como "5 días" o "2 kilos" no cuentan.
  final bool hayNumero;
}

const _meses = 'enero|febrero|marzo|abril|mayo|junio|julio|agosto|setiembre|septiembre|octubre|noviembre|diciembre';

/// "15", "s/ 15", "s/.15", "15 soles", "15 s/".
final _expNumero = RegExp(r'(s/\.?\s*)?(\d[\d.,/:\-]*)(\s*(?:soles|sol|s/(?!\.?\s*\d))(?![a-z]))?');

/// Lo que viene después de un número que no es plata: "5 días", "20%", "2 kilos", "8 am",
/// "15 de octubre".
final _noEsMonto = RegExp(
  r'\s*(?:%|(?:dias?|semanas?|mes|meses|anos?|horas?|hrs?|minutos?|min|veces|vez|am|pm'
  r'|kg|kilos?|gr?|gramos|litros?|lt|l|ml|metros?|personas?'
  '|(?:de )?(?:$_meses))(?![a-z]))',
);

/// Frases donde hay que hacer una cuenta ("2 x 5 soles", "3 a 5 soles cada uno") o juntar
/// dos números ("5 soles 50"). No se adivina el resultado.
final _hayQueCalcular = RegExp(r'\d x (?:s/\.? ?)?\d|\d ?(?:soles|sol)(?: con)? \d|\bcada un[oa]\b|\bc/u\b');

final _letra = RegExp(r'[a-z]');
final _entreNumeros = RegExp(r'[/:]');
final _fechaConGuiones = RegExp(r'^\d{1,4}-\d{1,2}-\d{1,4}$');

/// Busca el monto de la frase. Si hay varios números gana el que está marcado con "S/" o
/// "soles"; si no hay marca, el único con decimales ("2 panes 3.50"). Con cualquier otra
/// mezcla no se elige: quedarse con el primero anotaría S/ 2 en "2 panes 3".
_Montos _leerMontos(String simple) {
  final montos = <_Monto>[];
  var hayMalEscrito = false;
  for (final m in _expNumero.allMatches(simple)) {
    final crudo = m.group(2)!;
    var largo = crudo.length;
    while ('.,:-/'.contains(crudo[largo - 1])) {
      largo--;
    }
    final numero = crudo.substring(0, largo);
    final enSoles = m.group(1) != null || m.group(3) != null;
    final finNumero = m.start + (m.group(1) ?? '').length + largo;
    final antes = m.group(1) != null || m.start == 0 ? ' ' : simple[m.start - 1];

    // Pegado a una letra es parte de un nombre: "covid19", "3x2", "500ml".
    if (_letra.hasMatch(antes)) continue;
    if (m.group(3) == null && _letra.matchAsPrefix(simple, finNumero) != null) continue;
    // Horas, fechas y fracciones: "10:30", "15/10", "1/4 de pollo".
    if (_entreNumeros.hasMatch(numero) || _fechaConGuiones.hasMatch(numero)) continue;
    if (!enSoles && _noEsMonto.matchAsPrefix(simple, finNumero) != null) continue;
    // Un celular o un DNI.
    if (!enSoles && _esNumero(numero) && numero.length > 7) continue;

    // "-15" y ".50" no se toman como montos. La coma o el punto pegados a la palabra de
    // antes ("almuerzo,15") solo separan.
    final esSigno = '-–−'.contains(antes);
    final esDecimalSuelto =
        '.,'.contains(antes) && (m.start < 2 || !_letra.hasMatch(simple[m.start - 2]));
    final leida = esSigno || esDecimalSuelto ? null : leerCifra(numero);
    if (leida == null) {
      hayMalEscrito = true;
      continue;
    }
    montos.add(_Monto(
      leida.centimos,
      m.start,
      m.group(3) == null ? finNumero : m.end,
      enSoles: enSoles,
      conDecimales: numero.contains('.') || leida.comaDecimal,
    ));
  }

  if (hayMalEscrito) return const _Montos(problema: MotivoNoEntendida.montoNoClaro, hayNumero: true);
  if (montos.isEmpty) return const _Montos(hayNumero: false);
  if (montos.length == 1) return _Montos(elegido: montos.single, hayNumero: true);
  var posibles = montos.where((m) => m.enSoles).toList();
  if (posibles.isEmpty) posibles = montos.where((m) => m.conDecimales).toList();
  if (posibles.length != 1 || _hayQueCalcular.hasMatch(simple)) {
    return const _Montos(problema: MotivoNoEntendida.variosMontos, hayNumero: true);
  }
  return _Montos(elegido: posibles.single, hayNumero: true);
}

/// La frase como se escribió (con sus tildes), sin el monto ni los signos que quedan en las
/// orillas: "¡15 menú!" queda en "menú".
String _sinElMonto(String original, _Monto monto) =>
    '${original.substring(0, monto.inicio)} ${original.substring(monto.fin)}'
        .replaceAll(RegExp(r'\(\s*\)'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceFirst(RegExp(r'^[ .,;:!¡\-]+'), '')
        .replaceFirst(RegExp(r'[ .,;:!¡\-]+$'), '');

// ── Periodos ──

final _periodoDesconocido = RegExp('\\bantes de ayer\\b|\\bfin de semana\\b|\\bhace\\b|\\bmes de (?:$_meses)\\b');

/// El periodo que nombra la frase, o null si no nombra uno conocido. "Antes de ayer" o
/// "hace un mes" llevan la palabra, pero piden otra cosa.
PeriodoConsulta? _periodoDe(String corrida) {
  if (_periodoDesconocido.hasMatch(corrida)) return null;
  final palabras = corrida.split(' ');
  if (palabras.contains('ayer')) return PeriodoConsulta.ayer;
  if (palabras.contains('semana')) {
    return RegExp(r'\bsemana (?:pasada|anterior)\b|\bpasada semana\b').hasMatch(corrida)
        ? PeriodoConsulta.semanaPasada
        : PeriodoConsulta.semana;
  }
  if (palabras.contains('mes')) {
    return RegExp(r'\bmes (?:pasado|anterior)\b|\bpasado mes\b').hasMatch(corrida)
        ? PeriodoConsulta.mesPasado
        : PeriodoConsulta.mes;
  }
  return palabras.contains('hoy') ? PeriodoConsulta.hoy : null;
}

// ── Categorías ──

/// Palabras que no distinguen una categoría de otra. Sin quitarlas, "cambia el de 20 a
/// viajes" calzaría con "Transferencia a familia" por la "a".
const _palabrasVacias = {
  'a', 'al', 'de', 'del', 'la', 'las', 'el', 'los', 'lo', 'en', 'y', 'o', 'e', 'u', 'para', //
  'por', 'con', 'sin', 'mi', 'mis', 'un', 'una', 'unos', 'unas', 'que', 'es', 'fue', 'me', //
  'se', 'gasto', 'gastos',
};

class _Nombrada {
  const _Nombrada(this.nombre, this.encontradas, this.completa, this.primera, this.ultima);
  final String nombre;
  final Set<String> encontradas;

  /// True si la frase dice todas las palabras del nombre.
  final bool completa;

  /// En qué lugar de la frase está su primera y su última palabra.
  final int primera;
  final int ultima;

  /// True si [otra] explica mejor las mismas palabras: en "otros este mes", "Otros" le gana
  /// a "Otros ingresos".
  bool cedeAnte(_Nombrada otra) =>
      otra.encontradas.containsAll(encontradas) &&
      (otra.encontradas.length > encontradas.length || (otra.completa && !completa));
}

/// Las categorías que nombra la frase, en el orden en que aparecen. Basta una palabra del
/// nombre ("casa" encuentra "Casa/servicios"), pero entera: "nosotros" no es "Otros".
List<_Nombrada> _categoriasEn(List<String> palabras, Iterable<String> categorias) {
  final nombradas = <_Nombrada>[];
  for (final nombre in categorias) {
    final suyas = _palabrasDe(_minusculasSinTildes(nombre))
        .where((p) => !_palabrasVacias.contains(p) && !_esNumero(p))
        .toSet();
    final encontradas = suyas.where(palabras.contains).toSet();
    if (encontradas.isEmpty) continue;
    nombradas.add(_Nombrada(
      nombre,
      encontradas,
      encontradas.length == suyas.length,
      palabras.indexWhere(encontradas.contains),
      palabras.lastIndexWhere(encontradas.contains),
    ));
  }
  final mejores = nombradas.where((n) => !nombradas.any(n.cedeAnte)).toList();
  // Con el lugar en la lista como desempate, para que el resultado sea siempre el mismo.
  final lugar = {for (final (i, n) in mejores.indexed) n: i};
  return mejores
    ..sort((a, b) {
      final porFrase = a.primera.compareTo(b.primera);
      return porFrase != 0 ? porFrase : lugar[a]!.compareTo(lugar[b]!);
    });
}

/// En una corrección, la categoría nueva es la que viene DESPUÉS de "a" o "fue": en "cambia
/// el de comida a ocio", comida es la anterior. Null si no queda exactamente una, o si la
/// frase niega algo ("el último no era comida").
String? _categoriaNueva(List<String> palabras, List<_Nombrada> nombradas) {
  if (palabras.contains('no')) return null;
  final marca = palabras.lastIndexWhere(const {'a', 'al', 'fue', 'era', 'es'}.contains);
  final nuevas = nombradas.where((n) => n.ultima > marca).toList();
  return nuevas.length == 1 ? nuevas.single.nombre : null;
}

// ── Texto ──

bool _esNumero(String palabra) => RegExp(r'^\d+$').hasMatch(palabra);

List<String> _palabrasDe(String simple) =>
    simple.split(RegExp(r'[^a-z0-9]+')).where((p) => p.isNotEmpty).toList();

/// Minúsculas, sin tildes y con la "ñ" como "n" (mucha gente escribe "bano"). Cada letra
/// sigue en su lugar: así se puede quitar el monto de la frase original.
String _minusculasSinTildes(String texto) {
  const conTilde = 'áéíóúüñàèìòù';
  const sinTilde = 'aeiouunaeiou';
  final limpio = StringBuffer();
  for (final letra in texto.split('')) {
    final minuscula = letra.toLowerCase();
    final i = minuscula.length == 1 ? conTilde.indexOf(minuscula) : -1;
    limpio.write(i >= 0 ? sinTilde[i] : (minuscula.length == 1 ? minuscula : letra));
  }
  return limpio.toString();
}
