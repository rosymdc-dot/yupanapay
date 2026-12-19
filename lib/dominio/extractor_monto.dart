// Qué hace: encuentra CUÁNTO SE PAGÓ dentro del texto que se leyó de la foto de un voucher
//           o una boleta. Ese texto viene lleno de números (fechas, horas, códigos,
//           celulares): aquí se descartan y se elige el monto. Si hay duda entre varios,
//           lo dice y devuelve las opciones. No lee la foto: solo recibe el texto.
// Lenguaje: Dart.
//
// REGLA: no se agrega una forma nueva de escribir un monto sin tener un voucher real de
// ejemplo. Por eso todavía NO se entiende un "S/" mal leído ("S1", "5/") ni un "S/" que
// quedó solo en su línea, lejos de una palabra como "Total".
import 'dart:convert';

/// Tope del texto a revisar. Una boleta larga tiene unas 3000 letras; más que esto no es un
/// voucher, y revisarlo entero haría esperar a la persona.
const largoMaximoDelVoucher = 10000;

/// Cuántos montos se ofrecen como máximo. Más opciones ya no ayudan a elegir.
const maximoDeCandidatos = 5;

/// Por qué creemos que un número es el monto pagado.
enum PistaMonto {
  /// Está junto a la palabra "Total" (o justo debajo).
  total,

  /// Está junto a otra palabra de pago: Importe, Monto, Pagaste, Yapeaste, A pagar.
  otraPalabra,

  /// No tiene una palabra de pago al lado; casi siempre solo lleva "S/".
  suelto,

  /// Está junto a "Subtotal": es una parte de lo pagado, no todo.
  subtotal,
}

/// Un número del voucher que podría ser lo que se pagó.
class CandidatoMonto {
  const CandidatoMonto({required this.centimos, required this.pista, this.dudoso = false});

  final int centimos;
  final PistaMonto pista;

  /// True si el número mismo no es claro: sin "S/" ni decimales ("TOTAL 3" puede ser una
  /// cantidad de productos), con coma en vez de punto ("24,50") o en dólares.
  final bool dudoso;
}

/// Lo que se entendió del voucher.
class LecturaVoucher {
  const LecturaVoucher({this.candidatos = const [], this.hayDuda = false});

  /// Los montos posibles, del más al menos probable y sin repetir. Vacía si no se encontró
  /// ninguno: nunca se inventa un cero.
  final List<CandidatoMonto> candidatos;

  /// True si conviene que la persona elija o confirme antes de usar el primero.
  final bool hayDuda;

  /// El monto más probable, haya duda o no. Null si no se encontró ninguno.
  int? get montoPropuesto => candidatos.isEmpty ? null : candidatos.first.centimos;

  /// El monto, solo si no hay duda.
  int? get montoSeguro => hayDuda ? null : montoPropuesto;
}

// ── Leer una cifra ──

/// "15", "15.5", "15.50", "1250.00" y también "1,250" o "1,250.00".
final _cifraConPunto = RegExp(r'^([1-9]\d{0,2}(?:,\d{3})+|\d{1,7})(?:\.(\d{1,2}))?$');

/// "15,5" y "15,50".
final _cifraConComaDecimal = RegExp(r'^(\d{1,7}),(\d{1,2})$');

/// Convierte una cifra ya separada del texto ("15.50") a céntimos. La usan el voucher y el
/// chat, para que los dos entiendan los números igual.
///
/// Cómo se decide qué es una COMA: se mira cuántas cifras la siguen.
/// - Tres justas: separa miles ("1,250" y "1,250.00" son mil doscientos cincuenta).
/// - Una o dos, al final: es decimal ("15,50"). Así escribe mucha gente a mano.
/// - Cualquier otra forma ("12,50,3", "1.250,00") no se entiende.
/// El PUNTO siempre es decimal: "1.250" no se entiende, porque no se sabe si son mil
/// doscientos cincuenta o uno con veinticinco.
///
/// Devuelve null si no se entiende, si es cero o si pasa de siete cifras enteras (ya sería
/// un celular o un código). [comaDecimal] avisa que la coma se tomó como decimal.
({int centimos, bool comaDecimal})? leerCifra(String cifra) {
  final conComa = _cifraConComaDecimal.firstMatch(cifra);
  final partes = conComa ?? _cifraConPunto.firstMatch(cifra);
  if (partes == null) return null;
  final soles = partes.group(1)!.replaceAll(',', '');
  if (soles.length > 7) return null;
  final decimales = (partes.group(2) ?? '').padRight(2, '0');
  final centimos = int.parse(soles) * 100 + int.parse(decimales);
  return centimos > 0 ? (centimos: centimos, comaDecimal: conComa != null) : null;
}

// ── Elegir el monto del voucher ──

/// Las palabras que anuncian lo pagado. Se buscan como palabra entera: si no, el apellido
/// "Montoya" parecería decir "Monto". Se permite "TOTALS/", que es "TOTAL S/" pegado.
final _palabrasDePago = RegExp(
  r'(?<![A-Z])(?:(SUB ?-? ?TOTAL(?:ES)?)|(TOTAL(?:ES)?)|IMPORTE|MONTO|PAGASTE|YAPEASTE|A PAGAR|TE COBRARON)'
  r'(?![A-Z](?!/))',
);

/// Renglones que hablan de dinero que NO se gastó. Sin esto, "Saldo disponible S/ 900.00"
/// ganaría por ser el número más grande.
final _palabrasDeSaldo = RegExp(r'(?<![A-Z])(?:SALDOS?|DISPONIBLES?|LINEA DE CREDITO|PUNTOS)(?![A-Z])');

/// Renglones que traen códigos o teléfonos: ahí un número sin "S/" ni decimales no es plata.
final _palabrasDeCodigo = RegExp(
  r'(?<![A-Z])(?:COD|CODIGO|OPERACION|OP|NRO|NUMERO|N[°º]|CELULAR|CEL|TELEFONO|TELF?|RUC|DNI|CUENTA|CTA|TARJETA)(?![A-Z])',
);

/// Números que nunca son plata y que, partidos en pedazos, lo parecerían.
final _noEsPlata = RegExp(
  // Fechas con el mes en letras: "17 oct. 2026", "17 de octubre del 2026", "oct 2026".
  r'(?:(?<![\d.,/]|S/\.? )\d{1,2}(?: DE)? )?(?<![A-Z])'
  r'(?:ENE(?:RO)?|FEB(?:RERO)?|MAR(?:ZO)?|ABR(?:IL)?|MAYO?|JUN(?:IO)?|JUL(?:IO)?|AGO(?:STO)?|'
  r'SEPT?(?:IEMBRE)?|SET(?:IEMBRE)?|OCT(?:UBRE)?|NOV(?:IEMBRE)?|DIC(?:IEMBRE)?)(?![A-Z])'
  r'\.?,?(?: DEL?)?(?: \d{4}(?![\d.,]))?'
  // Celulares separados por espacios: "987 654 321", "+51 987 654 321".
  r'|(?:\+?51 )?(?<!\d)9\d{2} \d{3} \d{3}(?!\d)'
  // Números tapados: "*** *** 321".
  r'|\*[* ]*\d{3,4}(?![\d.,])',
);

final _expCifra = RegExp(r'(S/\.? ?|(?:US)?\$ ?)?(\d[\d.,/:\-]*)');
final _renglonSoloMonto = RegExp(r'^(?:S/\.? ?|(?:US)?\$ ?)?\d[\d.,]*(?: SOLES)?$');
final _letra = RegExp(r'[A-Z]');
final _porcentaje = RegExp(r' ?%');
final _terminaEnDecimales = RegExp(r'[.,]\d{1,2}$');
final _soloCeros = RegExp(r'^[0.,]+$');

/// Lo que sigue a una cifra que el lector de fotos partió en dos: "1, 250.00", "24 .00".
final _sigueDecimal = RegExp(r' ?[.,] ?\d');
final _sigueMiles = RegExp(r' \d{3}(?!\d)');

/// Busca el monto pagado en el texto leído de un voucher.
///
/// El orden de confianza es: junto a "Total"; junto a otra palabra de pago; suelto con
/// "S/". Entre iguales va primero el MAYOR: si se confundiera el pago con una comisión
/// pequeña, la app diría que queda más dinero del que hay, y eso se nota tarde.
LecturaVoucher leerMontoDeVoucher(String? textoLeido) {
  var texto = textoLeido ?? '';
  final recortado = texto.length > largoMaximoDelVoucher;
  if (recortado) {
    texto = texto.substring(0, largoMaximoDelVoucher);
    // Se corta en un espacio, para no partir un número por la mitad.
    final espacio = texto.lastIndexOf(RegExp(r'\s'));
    if (espacio > 0) texto = texto.substring(0, espacio);
  }

  final busqueda = _Busqueda();
  final renglones = _renglonesUtiles(texto);
  for (var i = 0; i < renglones.length; i++) {
    _revisarRenglon(renglones[i], i + 1 < renglones.length ? renglones[i + 1] : null, busqueda);
  }
  return busqueda.resultado(recortado: recortado);
}

/// Los renglones en mayúsculas y sin tildes, ya sin los que hablan de saldos.
List<String> _renglonesUtiles(String texto) {
  final todos = const LineSplitter()
      .convert(texto)
      .map((r) => _mayusculasSinTildes(r).replaceAll(RegExp(r'\s+'), ' ').trim())
      .where((r) => r.isNotEmpty)
      .toList();
  final utiles = <String>[];
  for (var i = 0; i < todos.length; i++) {
    if (!_palabrasDeSaldo.hasMatch(todos[i])) {
      utiles.add(todos[i].replaceAll(_noEsPlata, ' · '));
      continue;
    }
    // "Saldo disponible" y su número pueden venir en dos renglones: se saltan los dos.
    final sinNumero = !todos[i].contains(RegExp(r'\d'));
    if (sinNumero && i + 1 < todos.length && _renglonSoloMonto.hasMatch(todos[i + 1])) i++;
  }
  return utiles;
}

void _revisarRenglon(String renglon, String? siguiente, _Busqueda busqueda) {
  final cifras = _cifrasDe(renglon);
  final palabras = _palabrasDePago.allMatches(renglon).toList();
  if (palabras.isEmpty) {
    cifras.where((c) => c.enSoles).forEach(busqueda.anotarSuelta);
    return;
  }

  // Cada palabra manda sobre los números que hay hasta la siguiente. Si no tiene ninguno
  // ("TOTAL A PAGAR S/ 24.00"), le pasa su pista a la que sigue.
  PistaMonto? pista;
  var hubo = false;
  for (var i = 0; i < palabras.length; i++) {
    pista = _masFuerte(pista, _pistaDe(palabras[i]));
    final hasta = i + 1 < palabras.length ? palabras[i + 1].start : renglon.length;
    final suyas = cifras.where((c) => c.inicio >= palabras[i].end && c.inicio < hasta).toList();
    if (suyas.isEmpty) continue;
    busqueda.anotarJuntoAPalabra(suyas, pista);
    hubo = true;
    pista = null;
  }

  // Los números de antes de la palabra no se sabe si son suyos.
  for (final c in cifras.where((c) => c.inicio < palabras.first.start)) {
    if (c.enSoles || (!hubo && c.conDecimales)) busqueda.anotarSuelta(c, dudosa: !hubo);
  }

  // La última palabra quedó sin número: en muchas boletas está en el renglón de abajo.
  if (pista == null || siguiente == null || _palabrasDePago.hasMatch(siguiente)) return;
  final deAbajo = _cifrasDe(siguiente);
  if (_renglonSoloMonto.hasMatch(siguiente)) {
    if (deAbajo.isNotEmpty) busqueda.anotarJuntoAPalabra(deAbajo, pista);
  } else {
    // Ese renglón dice algo más ("Comisión S/ 3.50"): el número puede ser de otra cosa.
    for (final c in deAbajo.where((c) => c.conMoneda || c.conDecimales)) {
      busqueda.anotarSuelta(c, dudosa: true);
    }
  }
}

PistaMonto _pistaDe(RegExpMatch palabra) {
  if (palabra.group(1) != null) return PistaMonto.subtotal;
  return palabra.group(2) != null ? PistaMonto.total : PistaMonto.otraPalabra;
}

PistaMonto _masFuerte(PistaMonto? a, PistaMonto b) => a != null && _nivel(a) <= _nivel(b) ? a : b;

/// Qué tan buena es una pista (0 es la mejor). Un subtotal vale lo mismo que un número
/// suelto: el total pudo quedar mal leído y estar entre los sueltos.
int _nivel(PistaMonto pista) => switch (pista) {
      PistaMonto.total => 0,
      PistaMonto.otraPalabra => 1,
      PistaMonto.suelto || PistaMonto.subtotal => 2,
    };

/// Un número del renglón que tiene forma de monto.
class _Cifra {
  const _Cifra({required this.inicio, required this.moneda, required this.escrita, this.leida});

  /// Dónde empieza dentro del renglón (contando su "S/").
  final int inicio;

  /// "S/", "S/.", "$", "US$" o vacío.
  final String moneda;
  final String escrita;

  /// Null si parecía un monto pero no se pudo leer bien, o si era cero.
  final ({int centimos, bool comaDecimal})? leida;

  bool get conMoneda => moneda.isNotEmpty;
  bool get enSoles => moneda.startsWith('S/');
  bool get conDecimales => _terminaEnDecimales.hasMatch(escrita);
  bool get esCero => _soloCeros.hasMatch(escrita);

  /// Un número pelado: puede ser una cantidad ("TOTAL 3 PRODUCTOS").
  bool get esEnteroPelado => !conMoneda && !conDecimales;
}

/// Los números de un renglón que pueden ser plata. Un número se toma ENTERO o se descarta:
/// recortarlo convertiría "1.250.00" en S/ 1 sin que nadie lo note.
List<_Cifra> _cifrasDe(String renglon) {
  final cifras = <_Cifra>[];
  final esDeCodigo = _palabrasDeCodigo.hasMatch(renglon);
  var saltarSiguiente = false;
  for (final m in _expCifra.allMatches(renglon)) {
    if (saltarSiguiente) {
      saltarSiguiente = false;
      continue;
    }
    final moneda = (m.group(1) ?? '').trim();
    final cruda = m.group(2)!;
    var largo = cruda.length;
    while ('.,:'.contains(cruda[largo - 1])) {
      largo--;
    }
    final escrita = cruda.substring(0, largo);
    final fin = m.end - (cruda.length - largo);
    if (_porcentaje.matchAsPrefix(renglon, fin) != null) continue;

    final antes = m.start == 0 || moneda.isNotEmpty ? '' : renglon[m.start - 1];
    final pegado = _letra.hasMatch(antes) ||
        (antes.isNotEmpty && '-./,'.contains(antes)) ||
        _letra.matchAsPrefix(renglon, fin) != null;
    final partido = _sigueDecimal.matchAsPrefix(renglon, fin) != null ||
        (moneda.isNotEmpty && !escrita.contains('.') && _sigueMiles.matchAsPrefix(renglon, fin) != null);
    saltarSiguiente = partido;

    final cifra = _Cifra(
      inicio: m.start,
      moneda: moneda,
      escrita: escrita,
      leida: pegado || partido ? null : leerCifra(escrita),
    );
    if (cifra.esEnteroPelado && (cifra.leida == null || esDeCodigo)) continue;
    cifras.add(cifra);
  }
  return cifras;
}

class _Hallado {
  const _Hallado(this.centimos, this.pista, {required this.dudoso, required this.esEnteroPelado});
  final int centimos;
  final PistaMonto pista;
  final bool dudoso;
  final bool esEnteroPelado;

  /// Negativo si este va antes que [otro].
  int compararCon(_Hallado otro) {
    final porNivel = _nivel(pista).compareTo(_nivel(otro.pista));
    if (porNivel != 0) return porNivel;
    if (esEnteroPelado != otro.esEnteroPelado) return esEnteroPelado ? 1 : -1;
    final porMonto = otro.centimos.compareTo(centimos);
    if (porMonto != 0) return porMonto;
    if (dudoso != otro.dudoso) return dudoso ? 1 : -1;
    return pista.index.compareTo(otro.pista.index);
  }
}

/// Va juntando lo que se encuentra en cada renglón.
class _Busqueda {
  /// El mejor hallazgo de cada monto: uno repetido cuenta una sola vez.
  final _porMonto = <int, _Hallado>{};

  /// Junto a una palabra de pago había un monto que no se pudo leer.
  bool _ilegibleJuntoAPalabra = false;

  /// Lo mismo, pero en un número con "S/" cualquiera.
  bool _ilegibleSuelto = false;

  /// El voucher dice "TOTAL 0.00" (por ejemplo, una boleta anulada).
  bool _totalEnCero = false;

  void anotarSuelta(_Cifra cifra, {bool dudosa = false}) {
    if (cifra.leida == null) {
      if (cifra.conMoneda && !cifra.esCero) _ilegibleSuelto = true;
      return;
    }
    _anotar(cifra, PistaMonto.suelto, dudosa: dudosa);
  }

  /// Las [cifras] que están junto a una palabra de pago. De todas, primero las que llevan
  /// "S/", después las que llevan decimales y al final los enteros pelados.
  void anotarJuntoAPalabra(List<_Cifra> cifras, PistaMonto pista) {
    if (cifras.any((c) => c.leida == null && !c.esCero)) _ilegibleJuntoAPalabra = true;
    if (pista == PistaMonto.total && cifras.any((c) => c.esCero)) _totalEnCero = true;
    final leidas = cifras.where((c) => c.leida != null).toList();
    var mejores = leidas.where((c) => c.conMoneda).toList();
    if (mejores.isEmpty) mejores = leidas.where((c) => c.conDecimales).toList();
    if (mejores.isEmpty) mejores = leidas;
    final hayVarios = mejores.map((c) => c.leida!.centimos).toSet().length > 1;
    for (final (i, cifra) in mejores.indexed) {
      _anotar(cifra, i == 0 ? pista : PistaMonto.suelto, dudosa: hayVarios);
    }
  }

  void _anotar(_Cifra cifra, PistaMonto pista, {required bool dudosa}) {
    final leida = cifra.leida!;
    final nuevo = _Hallado(
      leida.centimos,
      pista,
      dudoso: dudosa || leida.comaDecimal || cifra.esEnteroPelado || (cifra.conMoneda && !cifra.enSoles),
      esEnteroPelado: cifra.esEnteroPelado,
    );
    final anterior = _porMonto[leida.centimos];
    if (anterior == null || nuevo.compararCon(anterior) < 0) _porMonto[leida.centimos] = nuevo;
  }

  LecturaVoucher resultado({required bool recortado}) {
    if (_porMonto.isEmpty) return const LecturaVoucher();
    final orden = _porMonto.values.toList()..sort((a, b) => a.compararCon(b));
    final mejor = orden.first;
    final otros = orden.skip(1).where((h) => !h.esEnteroPelado);
    final esTotal = mejor.pista == PistaMonto.total;
    final hayDuda = recortado ||
        mejor.dudoso ||
        mejor.pista == PistaMonto.subtotal ||
        _ilegibleJuntoAPalabra ||
        otros.any((h) => _nivel(h.pista) == _nivel(mejor.pista)) ||
        // Sin un "Total" claro, cualquier cosa rara alcanza para preguntar.
        (!esTotal && (_ilegibleSuelto || _totalEnCero || otros.any((h) => h.centimos > mejor.centimos)));
    return LecturaVoucher(
      candidatos: [
        for (final h in orden.take(maximoDeCandidatos))
          CandidatoMonto(centimos: h.centimos, pista: h.pista, dudoso: h.dudoso),
      ],
      hayDuda: hayDuda,
    );
  }
}

/// Mayúsculas y sin tildes, para reconocer "Operación", "OPERACION" y "operación" igual.
String _mayusculasSinTildes(String texto) {
  const conTilde = 'ÁÉÍÓÚÜÑÀÈÌÒÙ';
  const sinTilde = 'AEIOUUNAEIOU';
  final limpio = StringBuffer();
  for (final letra in texto.toUpperCase().split('')) {
    final i = conTilde.indexOf(letra);
    limpio.write(i >= 0 ? sinTilde[i] : letra);
  }
  return limpio.toString();
}
