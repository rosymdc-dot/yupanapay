// Qué hace: REGISTRA un aviso. Recibe el texto de una notificación, lo pasa por los
//           lectores y aplica las reglas: si está repetido no hace nada; si no se entiende
//           lo guarda en "Mensajes que no entendí"; si se entiende crea el movimiento
//           "por revisar" (marcado "entre mis cuentas" si el dinero viene del dueño), y si
//           es la otra mitad de una operación ya registrada, los une en uno solo. También
//           reconoce el correo de un pago con Yape que la persona ya había anotado a mano.
// Lenguaje: Dart (Drift).
import 'package:drift/drift.dart';

import '../dominio/lectores_mensajes.dart';
import '../dominio/misma_operacion.dart';
import '../dominio/modelos.dart';
import '../dominio/reglas_avisos.dart';
import 'texto_de_correo.dart';
import 'base_de_datos/base_de_datos.dart';

/// Qué pasó con un aviso.
enum ResultadoAviso {
  /// Se creó un movimiento "por revisar".
  registrado,

  /// Se creó un movimiento "por revisar" y "entre mis cuentas" (no cuenta en los totales).
  registradoEntreMisCuentas,

  /// Era la otra mitad de una operación ya registrada (banco + Yape): quedó un solo
  /// movimiento "entre mis cuentas".
  unidoConOtro,

  /// Ya se había procesado: no se hizo nada.
  repetido,

  /// Ningún lector lo entendió: se guardó en "Mensajes que no entendí".
  noEntendido,

  /// Ningún lector lo entendió y ya estaba guardado: no se hizo nada.
  noEntendidoRepetido,

  /// Era un correo que no es de una operación (publicidad, boletines…): se ignoró.
  ignorado,
}

/// Un aviso que la app no entendió y espera que la persona lo anote a mano.
class AvisoNoEntendido {
  const AvisoNoEntendido({required this.id, required this.texto, required this.recibidoEn, this.fuente});
  final String id;
  final String texto;
  final DateTime recibidoEn;
  final FuenteAviso? fuente;
}

class RegistradorAvisos {
  RegistradorAvisos(this._bd);
  final BaseDeDatos _bd;

  int _contador = 0;

  /// Un id nuevo: la hora exacta más un contador, por si llegan dos en el mismo instante.
  String _idNuevo(String prefijo) => '$prefijo${DateTime.now().microsecondsSinceEpoch}_${_contador++}';

  /// Procesa un aviso.
  /// - [texto]: lo que dice la notificación.
  /// - [fuente]: de qué app vino. Null = no se sabe (se prueban todos los lectores).
  /// - [recibidoEn]: cuándo llegó al celular.
  /// - [idAndroid]: identificador que Android le da a la notificación, si se tiene.
  /// - [miNombre]: nombre completo del dueño de la app (Ajustes), para reconocer sus cuentas.
  /// - [esCorreo]: true si el texto es el cuerpo de un correo (se usan los lectores de
  ///   correos). En ese caso [idAndroid] es el identificador del correo.
  Future<ResultadoAviso> procesar({
    required String texto,
    FuenteAviso? fuente,
    required DateTime recibidoEn,
    String? idAndroid,
    String miNombre = '',
    bool esCorreo = false,
  }) {
    // Un correo real de Yape o del banco tiene pocos miles de letras. Uno enorme no es una
    // operación: se corta para que leerlo no cueste tiempo ni memoria.
    if (texto.length > largoMaximoDeTextoDeCorreo) texto = texto.substring(0, largoMaximoDeTextoDeCorreo);
    // Todo junto: o se guarda completo, o no se guarda nada.
    return _bd.transaction(() async {
      // 1. ¿Android ya nos entregó esta misma notificación?
      if (idAndroid != null) {
        final ya = await (_bd.select(_bd.avisos)..where((a) => a.idAndroid.equals(idAndroid))).get();
        if (ya.isNotEmpty) return ResultadoAviso.repetido;
      }

      // 2. ¿Algún lector lo entiende?
      final aviso = esCorreo ? leerCorreo(texto) : leerAviso(texto, fuente: fuente);
      if (aviso == null) {
        // Un correo que no es de una operación no interesa: ni se guarda ni se avisa.
        if (esCorreo && !pareceCorreoDeOperacion(texto)) return ResultadoAviso.ignorado;
        var limpio = texto.trim();
        // De un correo (que es largo) se guarda solo el comienzo, en una sola línea.
        if (esCorreo) limpio = limpio.replaceAll(RegExp(r'\s+'), ' ');
        if (limpio.length > 1500) limpio = limpio.substring(0, 1500);
        final ya = await (_bd.select(_bd.avisos)
              ..where((a) => a.reconocido.equals(false) & a.textoOriginal.equals(limpio)))
            .get();
        if (ya.isNotEmpty) return ResultadoAviso.noEntendidoRepetido;
        await _bd.into(_bd.avisos).insert(
              AvisosCompanion.insert(
                id: _idNuevo('n'),
                idAndroid: Value(idAndroid),
                fuente: Value(fuente),
                textoOriginal: Value(limpio),
                recibidoEn: recibidoEn,
                reconocido: false,
              ),
            );
        return ResultadoAviso.noEntendido;
      }

      // 3. ¿Es un aviso que ya registramos? (misma seña)
      final sena = senaDeAviso(aviso);
      if (sena != null) {
        final iguales = await (_bd.select(_bd.avisos)..where((a) => a.sena.equals(sena.texto))).get();
        final vigencia = sena.vigencia;
        final repetido = iguales.any(
          (a) => vigencia == null || a.recibidoEn.difference(recibidoEn).abs() <= vigencia,
        );
        if (repetido) return ResultadoAviso.repetido;
      }

      final fecha = aviso.fecha ?? recibidoEn;
      final esMio = aviso.persona.isNotEmpty && esMiNombre(aviso.persona, miNombre);

      Future<void> anotarAviso(String movimientoId) => _bd.into(_bd.avisos).insert(
            AvisosCompanion.insert(
              id: _idNuevo('a'),
              idAndroid: Value(idAndroid),
              fuente: Value(aviso.fuente),
              formato: Value(aviso.formato),
              sena: Value(sena?.texto ?? ''),
              canal: Value(aviso.formato.canal),
              numeroOperacion: Value(aviso.numeroOperacion),
              operacionEn: Value(aviso.fecha),
              recibidoEn: recibidoEn,
              reconocido: true,
              movimientoId: Value(movimientoId),
            ),
          );

      // 4. ¿Es otra cara de una operación ya registrada? Enviar dinero desde mi banco
      //    genera hasta tres avisos: el SMS del banco, su correo y, si fue a mi propio Yape,
      //    la notificación de Yape ("recibiste", con mi nombre). Deben quedar como UN
      //    movimiento. Las reglas están en dominio/misma_operacion.dart.
      final pareja = await _buscarMismaOperacion(aviso, fecha, esMio: esMio);
      if (pareja != null && pareja.parecido == Parecido.misma) {
        await _juntar(pareja.movimiento, pareja.formatos, aviso, esMio: esMio);
        await anotarAviso(pareja.movimiento.id);
        return ResultadoAviso.unidoConOtro;
      }

      // 4b. ¿Es el correo de un pago con Yape que la persona ya anotó a mano ("Pagué con
      //     Yape")? Regla acordada con Ismael: mismo monto, el mismo día, y que haya
      //     EXACTAMENTE uno. Entonces no se crea otro gasto: el correo se anota junto al
      //     que ya existe, que conserva su categoría. Si hay más de uno, no se adivina.
      final aMano = await _anotadosAManoParecidos(aviso, fecha);
      if (aviso.formato == FormatoAviso.correoYapePagoEnviado) {
        final conYape = aMano.where((m) => m.metodo == MetodoPago.yapePlin).toList();
        if (conYape.length == 1) {
          final manual = conYape.single;
          // Lo único que se completa es a quién se le pagó, si la persona no lo escribió.
          if (manual.comercio.isEmpty && aviso.persona.isNotEmpty) {
            await (_bd.update(_bd.movimientos)..where((m) => m.id.equals(manual.id)))
                .write(MovimientosCompanion(comercio: Value(textoAcotado(aviso.persona))));
          }
          await anotarAviso(manual.id);
          return ResultadoAviso.unidoConOtro;
        }
      }

      // 5. Movimiento nuevo, "por revisar". Si se parece a otro pero no es seguro, se anota
      //    cuál, para preguntarle a la persona. Mientras tanto quedan los dos.
      final posibleCopiaDe = pareja?.movimiento.id ?? aMano.firstOrNull?.id;
      final id = _idNuevo('m');
      await _bd.into(_bd.movimientos).insert(
            MovimientosCompanion.insert(
              id: id,
              tipo: aviso.tipo,
              montoCentimos: aviso.montoCentimos,
              moneda: Moneda.soles, // los cuatro formatos conocidos vienen en soles ("S/")
              categoriaId: categoriaInicialDe(aviso.tipo),
              fecha: fecha,
              metodo: aviso.fuente.metodo,
              nota: Value(notaDeAviso(aviso, entreMisCuentas: esMio)),
              comercio: Value(textoAcotado(aviso.persona)),
              banco: Value(bancoDeMetodo(aviso.fuente.metodo)),
              origen: aviso.formato.esCorreo ? OrigenDato.correo : OrigenDato.notificacion,
              porRevisar: const Value(true),
              entreMisCuentas: Value(esMio),
              posibleCopiaDe: Value(posibleCopiaDe),
            ),
          );
      await anotarAviso(id);
      return esMio ? ResultadoAviso.registradoEntreMisCuentas : ResultadoAviso.registrado;
    });
  }

  /// Busca un movimiento con avisos que pueda ser la misma operación que [aviso]. Prefiere uno
  /// seguro sobre uno dudoso y, entre iguales, el más cercano en el tiempo.
  Future<({FilaMovimiento movimiento, Set<FormatoAviso?> formatos, Parecido parecido})?> _buscarMismaOperacion(
    AvisoLeido aviso,
    DateTime fecha, {
    required bool esMio,
  }) async {
    final nueva = CaraDeOperacion(
      fuente: aviso.fuente,
      formato: aviso.formato,
      canal: aviso.formato.canal,
      tipo: aviso.tipo,
      fecha: fecha,
      diceLaHora: aviso.fecha != null,
      numeroOperacion: aviso.numeroOperacion,
      esMio: esMio,
    );
    // Con un día de más a cada lado, por si la persona corrigió la fecha del movimiento.
    const margen = Duration(days: 1);
    final candidatos = await (_bd.select(_bd.movimientos)
          ..where((m) =>
              m.montoCentimos.equals(aviso.montoCentimos) &
              m.fecha.isBetweenValues(
                fecha.subtract(ventanaDeDuda + margen),
                fecha.add(ventanaDeDuda + margen),
              )))
        .get();
    candidatos.sort(
      (a, b) => a.fecha.difference(fecha).abs().compareTo(b.fecha.difference(fecha).abs()),
    );
    ({FilaMovimiento movimiento, Set<FormatoAviso?> formatos, Parecido parecido})? dudosa;
    for (final candidato in candidatos) {
      final avisos = await (_bd.select(_bd.avisos)..where((a) => a.movimientoId.equals(candidato.id))).get();
      // Los avisos anteriores a la Fase 3 no guardaron su formato: con ellos no se compara.
      if (avisos.any((a) => a.formato == null || a.fuente == null)) continue;
      final parecido = compararOperaciones(nueva, [
        for (final a in avisos)
          CaraDeOperacion(
            fuente: a.fuente!,
            formato: a.formato!,
            canal: a.canal ?? a.formato!.canal,
            // Al juntar banco y Yape queda el tipo del primero; el de cada aviso sale de aquí.
            tipo: a.formato!.tipo,
            // Antes de la versión 6 la hora del mensaje quedaba solo en el movimiento.
            fecha: a.operacionEn ?? (a.canal == null ? candidato.fecha : a.recibidoEn),
            diceLaHora: a.operacionEn != null || (a.canal == null && a.formato!.diceLaHora),
            numeroOperacion: a.numeroOperacion,
            esMio: candidato.entreMisCuentas,
          ),
      ]);
      if (parecido == Parecido.distinta) continue;
      final hallado = (movimiento: candidato, formatos: avisos.map((a) => a.formato).toSet(), parecido: parecido);
      if (parecido == Parecido.misma) return hallado;
      dudosa ??= hallado;
    }
    return dudosa;
  }

  /// Los movimientos anotados A MANO que podrían ser este mismo pago: mismo monto, tipo y día,
  /// con el método de ese banco (o el pago de una reserva, que se anota sin saber el método), y
  /// sin avisos ni otra duda pendiente. Del más cercano al más lejano en el tiempo.
  Future<List<FilaMovimiento>> _anotadosAManoParecidos(AvisoLeido aviso, DateTime fecha) async {
    final inicioDelDia = DateTime(fecha.year, fecha.month, fecha.day);
    final finDelDia = DateTime(fecha.year, fecha.month, fecha.day + 1).subtract(const Duration(seconds: 1));
    final candidatos = await (_bd.select(_bd.movimientos)
          ..where(
            (m) =>
                m.montoCentimos.equals(aviso.montoCentimos) &
                m.tipo.equalsValue(aviso.tipo) &
                m.origen.equalsValue(OrigenDato.manual) &
                m.fecha.isBetweenValues(inicioDelDia, finDelDia),
          ))
        .get();
    final libres = <FilaMovimiento>[];
    for (final candidato in candidatos) {
      final avisos = await (_bd.select(_bd.avisos)..where((a) => a.movimientoId.equals(candidato.id))).get();
      final dudas = await (_bd.select(_bd.movimientos)..where((m) => m.posibleCopiaDe.equals(candidato.id))).get();
      if (avisos.isNotEmpty || dudas.isNotEmpty) continue;
      if (candidato.metodo != aviso.fuente.metodo) {
        final reserva = await (_bd.select(_bd.reservas)..where((r) => r.movimientoId.equals(candidato.id))).get();
        if (reserva.isEmpty) continue;
      }
      libres.add(candidato);
    }
    libres.sort((a, b) => a.fecha.difference(fecha).abs().compareTo(b.fecha.difference(fecha).abs()));
    return libres;
  }

  /// Completa un movimiento ya registrado con lo que aporta otro aviso de la misma
  /// operación. Si la persona ya lo revisó, no se le cambia nada: solo se anota el aviso.
  Future<void> _juntar(
    FilaMovimiento movimiento,
    Set<FormatoAviso?> formatos,
    AvisoLeido aviso, {
    required bool esMio,
  }) async {
    if (!movimiento.porRevisar) return;
    final entreMisCuentas = movimiento.entreMisCuentas || esMio;
    final fueAYape = formatos.contains(FormatoAviso.yapeRecibidoDesdeBanco) ||
        aviso.formato == FormatoAviso.yapeRecibidoDesdeBanco ||
        aviso.bancoDeDestino.toUpperCase() == 'YAPE' ||
        movimiento.nota == notaBancoAYape;
    // El correo del banco es el único que dice a quién se le envió.
    final dicePersona = aviso.formato.esCorreo && aviso.persona.isNotEmpty;
    String? nota;
    if (entreMisCuentas) {
      nota = fueAYape ? notaBancoAYape : notaAOtraCuentaMia;
    } else if (dicePersona) {
      nota = notaDeAviso(aviso, entreMisCuentas: false);
    }
    await (_bd.update(_bd.movimientos)..where((m) => m.id.equals(movimiento.id))).write(
      MovimientosCompanion(
        entreMisCuentas: Value(entreMisCuentas),
        nota: nota == null ? const Value.absent() : Value(nota),
        comercio: dicePersona && movimiento.comercio.isEmpty ? Value(aviso.persona) : const Value.absent(),
      ),
    );
  }

  // ── Mensajes que no entendí ──

  /// Los avisos no entendidos, del más reciente al más antiguo.
  Future<List<AvisoNoEntendido>> noEntendidos() async {
    final filas = await (_bd.select(_bd.avisos)
          ..where((a) => a.reconocido.equals(false) & a.textoOriginal.equals('').not())
          ..orderBy([(a) => OrderingTerm.desc(a.recibidoEn)]))
        .get();
    return [
      for (final f in filas)
        AvisoNoEntendido(id: f.id, texto: f.textoOriginal, recibidoEn: f.recibidoEn, fuente: f.fuente),
    ];
  }

  /// Quita un aviso de "Mensajes que no entendí" (porque ya se anotó a mano o no importa).
  /// Se borra su texto, pero se recuerda que ya se procesó para no volver a mostrarlo si
  /// Android lo entrega otra vez.
  Future<void> descartar(String id) =>
      (_bd.update(_bd.avisos)..where((a) => a.id.equals(id))).write(const AvisosCompanion(textoOriginal: Value('')));
}
