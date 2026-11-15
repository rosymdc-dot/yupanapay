// Qué hace: REGISTRA un aviso. Recibe el texto de una notificación, lo pasa por los
//           lectores y aplica las reglas: si está repetido no hace nada; si no se entiende
//           lo guarda en "Mensajes que no entendí"; si se entiende crea el movimiento
//           "por revisar" (marcado "entre mis cuentas" si el dinero viene del dueño), y si
//           es la otra mitad de una operación ya registrada, los une en uno solo.
// Lenguaje: Dart (Drift).
import 'package:drift/drift.dart';

import '../dominio/lectores_mensajes.dart';
import '../dominio/modelos.dart';
import '../dominio/reglas_avisos.dart';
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
  Future<ResultadoAviso> procesar({
    required String texto,
    FuenteAviso? fuente,
    required DateTime recibidoEn,
    String? idAndroid,
    String miNombre = '',
  }) {
    // Todo junto: o se guarda completo, o no se guarda nada.
    return _bd.transaction(() async {
      // 1. ¿Android ya nos entregó esta misma notificación?
      if (idAndroid != null) {
        final ya = await (_bd.select(_bd.avisos)..where((a) => a.idAndroid.equals(idAndroid))).get();
        if (ya.isNotEmpty) return ResultadoAviso.repetido;
      }

      // 2. ¿Algún lector lo entiende?
      final aviso = leerAviso(texto, fuente: fuente);
      if (aviso == null) {
        final limpio = texto.trim();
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
              sena: Value(sena?.texto ?? ''),
              recibidoEn: recibidoEn,
              reconocido: true,
              movimientoId: Value(movimientoId),
            ),
          );

      // 4. ¿Es la otra mitad de una operación ya registrada? Pasar dinero de mi banco a mi
      //    Yape genera dos avisos: el SMS del banco ("enviaste") y la notificación de Yape
      //    ("recibiste", con mi nombre). Deben quedar como UN movimiento entre mis cuentas.
      if (esLlegadaAYapeDesdeBanco(aviso) && esMio) {
        final salida = await _buscarPareja(
          tipo: TipoMovimiento.gasto,
          metodo: MetodoPago.bancoNacion,
          montoCentimos: aviso.montoCentimos,
          fecha: fecha,
          entreMisCuentas: false,
        );
        if (salida != null) {
          await _marcarComoBancoAYape(salida.id);
          await anotarAviso(salida.id);
          return ResultadoAviso.unidoConOtro;
        }
      }
      if (esSalidaDeMiBanco(aviso)) {
        final llegada = await _buscarPareja(
          tipo: TipoMovimiento.ingreso,
          metodo: MetodoPago.yapePlin,
          montoCentimos: aviso.montoCentimos,
          fecha: fecha,
          entreMisCuentas: true,
        );
        if (llegada != null) {
          await _marcarComoBancoAYape(llegada.id);
          await anotarAviso(llegada.id);
          return ResultadoAviso.unidoConOtro;
        }
      }

      // 5. Movimiento nuevo, "por revisar".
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
              comercio: Value(aviso.persona),
              banco: Value(bancoDeMetodo(aviso.fuente.metodo)),
              origen: OrigenDato.notificacion,
              porRevisar: const Value(true),
              entreMisCuentas: Value(esMio),
            ),
          );
      await anotarAviso(id);
      return esMio ? ResultadoAviso.registradoEntreMisCuentas : ResultadoAviso.registrado;
    });
  }

  /// Busca un movimiento registrado solo, del mismo monto y a pocos minutos, que todavía
  /// no se haya unido con otro aviso (es decir, que tenga un solo aviso anotado).
  Future<FilaMovimiento?> _buscarPareja({
    required TipoMovimiento tipo,
    required MetodoPago metodo,
    required int montoCentimos,
    required DateTime fecha,
    required bool entreMisCuentas,
  }) async {
    final candidatos = await (_bd.select(_bd.movimientos)
          ..where(
            (m) =>
                m.tipo.equalsValue(tipo) &
                m.metodo.equalsValue(metodo) &
                m.montoCentimos.equals(montoCentimos) &
                m.origen.equalsValue(OrigenDato.notificacion) &
                m.entreMisCuentas.equals(entreMisCuentas) &
                m.fecha.isBetweenValues(fecha.subtract(ventanaParaUnirAvisos), fecha.add(ventanaParaUnirAvisos)),
          )
          ..orderBy([(m) => OrderingTerm.desc(m.fecha)]))
        .get();
    for (final candidato in candidatos) {
      final avisos = await (_bd.select(_bd.avisos)..where((a) => a.movimientoId.equals(candidato.id))).get();
      if (avisos.length == 1) return candidato;
    }
    return null;
  }

  Future<void> _marcarComoBancoAYape(String movimientoId) =>
      (_bd.update(_bd.movimientos)..where((m) => m.id.equals(movimientoId))).write(
        const MovimientosCompanion(entreMisCuentas: Value(true), nota: Value(notaBancoAYape)),
      );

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
