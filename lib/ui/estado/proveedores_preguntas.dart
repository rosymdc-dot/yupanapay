// Qué hace: después de registrar pagos detectados, pregunta "¿En qué fue?" en una
//           notificación con botones (o anota sola la categoría si ya se sabe), respetando
//           las reglas antifatiga. También anota lo que la persona respondió desde la
//           notificación, sin abrir la app, aprende de esa elección y le confirma cómo quedó y
//           cuánto le queda por día, con un botón "Corregir".
// Lenguaje: Dart.
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utilidades/formato.dart';
import '../../core/utilidades/registro.dart';
import '../../datos/base_de_datos/base_de_datos.dart';
import '../../datos/puente_avisos.dart';
import '../../dominio/antifatiga.dart';
import '../../dominio/calculos.dart';
import '../../dominio/ciclo.dart';
import '../../dominio/clasificador/clasificador.dart';
import '../../dominio/modelos.dart';
import '../../dominio/planes.dart';
import '../../dominio/reglas_avisos.dart';
import '../../dominio/respuesta_escrita.dart';
import 'proveedores.dart';
import 'proveedores_ciclo.dart';
import 'proveedores_planes.dart';

/// Solo se pregunta por pagos de las últimas horas: uno de ayer ya no se recuerda bien.
const antiguedadParaPreguntar = Duration(hours: 6);

/// Id de la notificación que junta varios pagos seguidos.
const idDePagosJuntos = 'pagos_juntos';

/// Dónde se guarda a qué movimientos ya se les preguntó y cuándo (para el tope por hora).
const _kPreguntasHechas = 'preguntas_hechas';

/// Cuántas preguntas hechas se recuerdan. Basta con cubrir la última hora.
const _maximoRecordadas = 40;

final preguntasProvider = Provider<PreguntasDeGastos>(PreguntasDeGastos.new);

/// La nota del movimiento con lo que la persona escribió en la notificación al final. Si ya
/// está (la app se cerró antes de terminar y lo repite), la nota queda igual.
String notaConLoEscrito(String nota, String escrito) {
  final agregado = textoAcotado('$marcaDeLoEscrito${escrito.trim()}');
  if (' · $nota · '.contains(' · $agregado · ')) return nota;
  return textoAcotado(nota.isEmpty ? agregado : '$nota · $agregado');
}

class PreguntasDeGastos {
  PreguntasDeGastos(this._ref);
  final Ref _ref;

  BaseDeDatos get _bd => _ref.read(baseDeDatosProvider);
  PuenteAvisos get _puente => _ref.read(puenteAvisosProvider);

  /// Las tareas de esta clase van de una en una: un aviso nuevo y una respuesta tocada pueden
  /// llegar casi a la vez, y las dos leen y escriben lo mismo.
  Future<void> _fila = Future.value();

  Future<T> _enFila<T>(Future<T> Function() tarea) {
    final resultado = _fila.then((_) => tarea());
    _fila = resultado.then((_) {}, onError: (_) {});
    return resultado;
  }

  // ── Preguntar ──

  /// Pregunta por los pagos nuevos "por revisar" a los que todavía no se les preguntó.
  /// No hace nada si la persona no lo activó o Android no deja mostrar notificaciones.
  Future<void> preguntarPorNuevos({DateTime? ahora}) => _enFila(() => _preguntarPorNuevos(ahora));

  Future<void> _preguntarPorNuevos(DateTime? ahora) async {
    try {
      if (!_ref.read(ajustesProvider).preguntarEnNotificacion) return;
      if (!await _puente.puedeNotificar()) return;
      final momento = ahora ?? DateTime.now();
      final hechas = await _leerHechas();
      // Todos los gastos recientes cuentan para saber si hubo una ráfaga, aunque ya se hayan
      // respondido; preguntar, solo se pregunta por los que siguen "por revisar". Lo que podría
      // ser la copia de otro pago no es un pago más: eso se resuelve en Inicio.
      final recientes = await (_bd.select(_bd.movimientos)
            ..where((m) =>
                m.tipo.equalsValue(TipoMovimiento.gasto) &
                m.posibleCopiaDe.isNull() &
                m.fecha.isBiggerThanValue(momento.subtract(antiguedadParaPreguntar))))
          .get();
      final nuevos = recientes.where((f) => f.porRevisar && !hechas.containsKey(f.id)).toList()
        ..sort((a, b) => a.fecha.compareTo(b.fecha));
      if (nuevos.isEmpty) return;

      final clasificador = await _ref.read(clasificadorProvider(TipoMovimiento.gasto).future);
      final nombreDe = await _nombresDeCategorias();
      final fechasDePagos = recientes.where((f) => !f.entreMisCuentas).map((f) => f.fecha).toList();
      // Las preguntas se muestran al final: si el tercer pago seguido las junta, las dos
      // primeras ya no llegan a sonar.
      final porPreguntar = <String, PreguntaDeGasto>{};
      var hayAgrupados = false;

      // Lo hecho se guarda aunque algo falle a la mitad: así no se pregunta dos veces.
      try {
        for (final fila in nuevos) {
          final preguntasUltimaHora = porPreguntar.length +
              cuantosRecientes(
                  hechas.values.where((h) => h.pregunto).map((h) => h.cuando), momento, ventanaDePreguntas);
          // Para anotar sin preguntar solo vale lo que la persona ya eligió para este nombre. Lo
          // que dice el nombre del negocio ("INKAFARMA") sirve únicamente para los botones.
          final decision = decidirAviso(
            esGasto: fila.tipo == TipoMovimiento.gasto,
            montoCentimos: fila.montoCentimos,
            ahora: momento,
            entreMisCuentas: fila.entreMisCuentas,
            preguntasUltimaHora: preguntasUltimaHora,
            pagosEnRafaga: cuantosRecientes(fechasDePagos, fila.fecha, ventanaDeRafaga),
            categoriaSegura: clasificador.clasificar(nombre: fila.comercio).segura?.categoriaId,
          );
          switch (decision) {
            case Preguntar():
              porPreguntar[fila.id] = _preguntaPor(fila, clasificador, nombreDe);
              continue; // se anota como hecha al mostrarla
            case AnotarSola(:final categoriaId):
              // Solo se avisa si de verdad se anotó (si la persona ya lo revisó, no).
              if (await _anotar(fila.id, categoriaId, aprender: false)) {
                await _puente.mostrarPregunta(
                  PreguntaDeGasto(
                    id: fila.id,
                    titulo: 'Anotado en ${nombreDe[categoriaId] ?? categoriaId}',
                    texto: '${formatoMonto(fila.montoCentimos)}${_aQuien(fila)}. Si no es eso, cámbialo en la app.',
                    silenciosa: true,
                  ),
                );
              }
            case AgruparPagos():
              hayAgrupados = true;
              // El resumen reemplaza a las preguntas de los otros pagos seguidos, salvo a las
              // que ya se respondieron.
              for (final otra in recientes) {
                if (!otra.porRevisar || cuantosRecientes([otra.fecha], fila.fecha, ventanaDeRafaga) == 0) continue;
                if (porPreguntar.remove(otra.id) != null) {
                  hechas[otra.id] = (cuando: momento, pregunto: false);
                } else if ((hechas[otra.id]?.pregunto ?? false) && !otra.nota.contains(marcaDeLoEscrito)) {
                  await _puente.quitarPregunta(otra.id);
                }
              }
            case DejarPorRevisar() || NoAvisar():
              break;
          }
          hechas[fila.id] = (cuando: momento, pregunto: false);
        }
      } finally {
        for (final pregunta in porPreguntar.values) {
          await _puente.mostrarPregunta(pregunta);
          hechas[pregunta.id] = (cuando: momento, pregunto: true);
        }
        await _guardarHechas(hechas);
      }
      if (hayAgrupados) {
        await _puente.mostrarPregunta(
          const PreguntaDeGasto(
            id: idDePagosJuntos,
            titulo: 'Tienes pagos por revisar',
            texto: 'Hiciste varios pagos seguidos. Ábrelos en la app para decir en qué fueron.',
          ),
        );
      }
      _ref.invalidate(movimientosProvider);
    } catch (error) {
      registrarFalla('No se pudo preguntar por los pagos nuevos', error);
    }
  }

  /// La pregunta "¿En qué fue?" de un pago. Al [repetir] no suena y no ofrece la categoría
  /// [rechazada], que es la que la persona quiere cambiar.
  PreguntaDeGasto _preguntaPor(
    FilaMovimiento fila,
    Clasificador clasificador,
    Map<String, String> nombreDe, {
    bool repetir = false,
    String? rechazada,
  }) {
    final clasificacion = clasificador.clasificar(texto: fila.comercio, nombre: fila.comercio);
    final botones = clasificador
        .categoriasParaBotones(clasificacion, cuantas: 3)
        .where((id) => id != rechazada)
        .take(2);
    return PreguntaDeGasto(
      id: fila.id,
      titulo: '¿En qué fue?',
      texto: 'Pagaste ${formatoMonto(fila.montoCentimos)}${_aQuien(fila)}',
      botones: [for (final id in botones) BotonDeCategoria(id: id, nombre: nombreDe[id] ?? id)],
      escribir: true,
      silenciosa: repetir,
    );
  }

  static String _aQuien(FilaMovimiento fila) => fila.comercio.isEmpty ? '' : ' a ${fila.comercio}';

  Future<Map<String, String>> _nombresDeCategorias() async =>
      {for (final c in await _ref.read(categoriasProvider.future)) c.id: c.nombre};

  /// Quita de la barra la notificación de un movimiento que la persona revisó o borró en la app.
  /// Si ya no queda ninguno por revisar, quita también la que junta varios pagos.
  Future<void> quitarAviso(String movimientoId) => _enFila(() async {
        try {
          await _puente.quitarPregunta(movimientoId);
          final queda = await (_bd.select(_bd.movimientos)
                ..where((m) => m.porRevisar.equals(true) & m.tipo.equalsValue(TipoMovimiento.gasto))
                ..limit(1))
              .get();
          if (queda.isEmpty) await _puente.quitarPregunta(idDePagosJuntos);
        } catch (error) {
          registrarFalla('No se pudo quitar el aviso de un pago', error);
        }
      });

  /// Quita las preguntas de pagos que resultaron ser dinero entre mis cuentas: se preguntó al
  /// llegar el aviso del banco, y el de Yape (o el correo) que lo aclara llegó después.
  Future<void> quitarLasDeMisCuentas() => _enFila(() async {
        try {
          final hechas = await _leerHechas();
          final preguntadas = [for (final h in hechas.entries) if (h.value.pregunto) h.key];
          final mias = await (_bd.select(_bd.movimientos)
                ..where((m) => m.entreMisCuentas.equals(true) & m.id.isIn(preguntadas)))
              .get();
          for (final fila in mias) {
            await _puente.quitarPregunta(fila.id);
          }
        } catch (error) {
          registrarFalla('No se pudieron quitar las preguntas de más', error);
        }
      });

  // ── Lo que la persona respondió ──

  /// Anota lo que la persona respondió en las notificaciones y le confirma cómo quedó. Devuelve
  /// cuántas se anotaron.
  Future<int> anotarRespuestas() => _enFila(_anotarRespuestas);

  Future<int> _anotarRespuestas() async {
    try {
      final respuestas = await _puente.leerRespuestas();
      if (respuestas.isEmpty) return 0;
      var anotadas = 0;
      final montoAnterior = <String, int>{};
      final rechazada = <String, String?>{};
      for (final r in respuestas) {
        if (r.corregir) {
          rechazada[r.movimientoId] = await _devolverAPorRevisar(r.movimientoId);
          continue;
        }
        var categoriaId = r.categoriaId;
        if (categoriaId.isEmpty && r.texto.isNotEmpty) {
          final clasificador = await _ref.read(clasificadorProvider(TipoMovimiento.gasto).future);
          final categorias = await _ref.read(categoriasProvider.future);
          categoriaId = categoriaDeLoEscrito(
                r.texto,
                clasificador: clasificador,
                categorias: categorias.where((c) => c.tipo == TipoMovimiento.gasto).toList(),
              ) ??
              '';
        }
        final antes = await _leer(r.movimientoId);
        if (antes != null) montoAnterior.putIfAbsent(antes.id, () => antes.montoCentimos);
        // Un botón tocado es seguro. Lo escrito se clasifica solo y queda "por revisar" para
        // confirmarlo en la app; lo escrito se guarda en la nota para recordar en qué fue.
        if (await _anotar(
          r.movimientoId,
          categoriaId,
          aprender: true,
          texto: r.texto,
          montoCentimos: montoDeLoEscrito(r.texto),
          quedaPorRevisar: r.texto.isNotEmpty,
        )) {
          anotadas++;
        }
      }
      _ref.invalidate(movimientosProvider);
      // Cuenta la última respuesta de cada movimiento. Va antes de borrarlas: si la app se cierra
      // aquí, se repite todo y queda igual.
      final ultima = {for (final r in respuestas) r.movimientoId: r};
      for (final r in ultima.values) {
        await _mostrarComoQuedo(
          r,
          montoAnterior: montoAnterior[r.movimientoId],
          rechazada: rechazada[r.movimientoId],
        );
      }
      await _puente.quitarRespuestas([for (final r in respuestas) r.id]);
      return anotadas;
    } catch (error) {
      registrarFalla('No se pudieron anotar las respuestas de las notificaciones', error);
      return 0;
    }
  }

  Future<FilaMovimiento?> _leer(String movimientoId) =>
      (_bd.select(_bd.movimientos)..where((m) => m.id.equals(movimientoId))).getSingleOrNull();

  /// Pone la categoría (y lo escrito, en la nota) a un movimiento que sigue "por revisar".
  /// Devuelve false si ya no existe, si la persona ya lo revisó en la app (lo de la app
  /// manda) o si no hay nada que anotar. Con [montoCentimos] corrige también el monto, y con
  /// [quedaPorRevisar] conserva la marca.
  Future<bool> _anotar(
    String movimientoId,
    String categoriaId, {
    required bool aprender,
    String texto = '',
    int? montoCentimos,
    bool quedaPorRevisar = false,
  }) async {
    final fila = await _leer(movimientoId);
    if (fila == null || !fila.porRevisar) return false;
    final categorias = await _ref.read(categoriasProvider.future);
    final existe = categorias.any((c) => c.id == categoriaId && c.tipo == fila.tipo);
    if (!existe && texto.isEmpty) return false;
    await (_bd.update(_bd.movimientos)..where((m) => m.id.equals(movimientoId))).write(
      MovimientosCompanion(
        categoriaId: existe ? Value(categoriaId) : const Value.absent(),
        montoCentimos: Value.absentIfNull(montoCentimos),
        porRevisar: Value(quedaPorRevisar),
        nota: texto.isEmpty ? const Value.absent() : Value(notaConLoEscrito(fila.nota, texto)),
      ),
    );
    if (aprender && existe && !fila.entreMisCuentas) {
      final movimiento =
          (await _ref.read(repositorioProvider).obtenerMovimientos()).where((m) => m.id == movimientoId).firstOrNull;
      if (movimiento != null) {
        await _ref.read(repositorioAprendizajeProvider).anotarEleccion(movimiento, textoEscrito: texto);
        _ref.invalidate(clasificadorProvider);
      }
    }
    return true;
  }

  /// La persona tocó "Corregir": el movimiento vuelve a "por revisar" y sin categoría elegida, y
  /// se olvida lo que se aprendió de esa respuesta, porque no era. Lo que escribió sigue en la
  /// nota. Devuelve la categoría que tenía.
  Future<String?> _devolverAPorRevisar(String movimientoId) async {
    final fila = await _leer(movimientoId);
    if (fila == null) return null;
    await (_bd.update(_bd.movimientos)..where((m) => m.id.equals(movimientoId))).write(
      MovimientosCompanion(porRevisar: const Value(true), categoriaId: Value(categoriaInicialDe(fila.tipo))),
    );
    await (_bd.delete(_bd.correcciones)..where((c) => c.movimientoId.equals(movimientoId))).go();
    _ref.invalidate(clasificadorProvider);
    return fila.categoriaId;
  }

  /// Cambia la notificación respondida por lo que toca ahora: la confirmación, otra vez la
  /// pregunta (si tocó "Corregir" o no se pudo anotar), o nada si el movimiento ya no existe.
  /// Que esto falle no deshace lo anotado.
  Future<void> _mostrarComoQuedo(RespuestaEnNotificacion respuesta, {int? montoAnterior, String? rechazada}) async {
    try {
      _ref.read(ajustesProvider); // sin pantalla nadie los leyó aún, y dicen en qué moneda va el monto
      final fila = await _leer(respuesta.movimientoId);
      if (fila == null) return await _puente.quitarPregunta(respuesta.movimientoId);
      final nombreDe = await _nombresDeCategorias();
      if (respuesta.corregir || (fila.porRevisar && respuesta.texto.isEmpty)) {
        final clasificador = await _ref.read(clasificadorProvider(TipoMovimiento.gasto).future);
        await _puente.mostrarPregunta(_preguntaPor(fila, clasificador, nombreDe, repetir: true, rechazada: rechazada));
        return;
      }
      // Si lo escrito no dio ninguna pista, la categoría que tiene no la puso nadie.
      final sinPista = fila.porRevisar && !await _seAprendioDe(fila.id);
      final saldo = await _saldoPorDia();
      await _puente.mostrarPregunta(
        PreguntaDeGasto(
          id: fila.id,
          titulo: sinPista ? 'Anotado, falta la categoría' : 'Anotado en ${nombreDe[fila.categoriaId] ?? fila.categoriaId}',
          texto: [
            if (saldo != null) saldo,
            if (montoAnterior != null && montoAnterior != fila.montoCentimos)
              'Monto corregido: ${formatoMonto(fila.montoCentimos)}.',
            if (fila.porRevisar) 'Queda por revisar en la app.',
          ].join(' '),
          silenciosa: true,
          confirmacion: true,
        ),
      );
    } catch (error) {
      registrarFalla('No se pudo confirmar la respuesta', error);
      // Ya está anotado. Sin esto se quedaría en la barra diciendo "Se está anotando…".
      await _puente.quitarPregunta(respuesta.movimientoId);
    }
  }

  /// True si la categoría de este movimiento salió de una respuesta de la persona.
  Future<bool> _seAprendioDe(String movimientoId) async =>
      await (_bd.select(_bd.correcciones)..where((c) => c.movimientoId.equals(movimientoId))).getSingleOrNull() !=
      null;

  /// "Te quedan S/ 12.00 por día.", el mismo número que muestra Inicio. Null si todavía no hay
  /// ningún ingreso anotado: un cero se leería como "no te queda nada".
  Future<String?> _saldoPorDia() async {
    final movimientos = await _ref.read(movimientosProvider.future);
    final gastosFijos = await _ref.read(gastosFijosProvider.future);
    await _ref.read(cicloProvider.future);
    final apartar = _ref.read(ajustesProvider).apartarAlMesCentimos;
    final resumen = _ref.read(resumenCicloProvider);
    if (resumen != null) {
      return switch (resumen.resultado) {
        CicloActivo(ingresoCentimos: 0) || SinCiclo() => null,
        CicloActivo(:final saldoDiarioCentimos) => 'Te quedan ${formatoMonto(saldoDiarioCentimos)} por día.',
        DepositoPendiente(:final disponibleCentimos) =>
          'Te quedan ${formatoMonto(disponibleCentimos)} mientras llega tu depósito.',
      };
    }
    final hoy = _ref.read(relojProvider)();
    final delMesActual = delMes(movimientos, hoy);
    final ingresos = totalIngresos(delMesActual);
    if (ingresos == 0) return null;
    final porDia = disponiblePorDia(
      ingresos - totalGastos(delMesActual),
      hoy,
      apartarCentimos: apartar,
      porPagarCentimos: gastosFijosPorPagar(gastosFijos, movimientos, hoy),
    );
    return 'Te quedan ${formatoMonto(porDia)} por día.';
  }

  // ── A qué movimientos ya se les preguntó ──

  Future<Map<String, ({DateTime cuando, bool pregunto})>> _leerHechas() async {
    final guardado = (await _ref.read(repositorioPreferenciasProvider).leerTodo())[_kPreguntasHechas];
    final hechas = <String, ({DateTime cuando, bool pregunto})>{};
    if (guardado == null) return hechas;
    try {
      for (final h in jsonDecode(guardado) as List<Object?>) {
        if (h is! Map) continue;
        final id = h['id'];
        final ms = h['ms'];
        if (id is String && ms is int) {
          hechas[id] = (cuando: DateTime.fromMillisecondsSinceEpoch(ms), pregunto: h['p'] == true);
        }
      }
    } catch (_) {
      // Si se dañó, se empieza de cero: lo peor es volver a preguntar por un pago.
    }
    return hechas;
  }

  Future<void> _guardarHechas(Map<String, ({DateTime cuando, bool pregunto})> hechas) async {
    final ordenadas = hechas.entries.toList()..sort((a, b) => b.value.cuando.compareTo(a.value.cuando));
    final lista = [
      for (final e in ordenadas.take(_maximoRecordadas))
        {'id': e.key, 'ms': e.value.cuando.millisecondsSinceEpoch, 'p': e.value.pregunto},
    ];
    await _ref.read(repositorioPreferenciasProvider).guardar({_kPreguntasHechas: jsonEncode(lista)});
  }
}
