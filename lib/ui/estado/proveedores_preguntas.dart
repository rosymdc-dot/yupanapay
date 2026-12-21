// Qué hace: después de registrar pagos detectados, pregunta "¿En qué fue?" en una
//           notificación con botones (o anota sola la categoría si ya se sabe), respetando
//           las reglas antifatiga. También anota lo que la persona respondió desde la
//           notificación, sin abrir la app, y aprende de esa elección.
// Lenguaje: Dart.
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utilidades/formato.dart';
import '../../core/utilidades/registro.dart';
import '../../datos/base_de_datos/base_de_datos.dart';
import '../../datos/puente_avisos.dart';
import '../../dominio/antifatiga.dart';
import '../../dominio/modelos.dart';
import '../../dominio/respuesta_escrita.dart';
import 'proveedores.dart';

/// Solo se pregunta por pagos de las últimas horas: uno de ayer ya no se recuerda bien.
const antiguedadParaPreguntar = Duration(hours: 6);

/// Id de la notificación que junta varios pagos seguidos.
const idDePagosJuntos = 'pagos_juntos';

/// Dónde se guarda a qué movimientos ya se les preguntó y cuándo (para el tope por hora).
const _kPreguntasHechas = 'preguntas_hechas';

/// Cuántas preguntas hechas se recuerdan. Basta con cubrir la última hora.
const _maximoRecordadas = 40;

final preguntasProvider = Provider<PreguntasDeGastos>(PreguntasDeGastos.new);

/// La nota del movimiento con lo que la persona escribió en la notificación al final.
String notaConLoEscrito(String nota, String escrito) {
  final agregado = 'Escribiste: ${escrito.trim()}';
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
      // respondido; preguntar, solo se pregunta por los que siguen "por revisar".
      final recientes = await (_bd.select(_bd.movimientos)
            ..where((m) =>
                m.tipo.equalsValue(TipoMovimiento.gasto) &
                m.fecha.isBiggerThanValue(momento.subtract(antiguedadParaPreguntar))))
          .get();
      final nuevos = recientes.where((f) => f.porRevisar && !hechas.containsKey(f.id)).toList()
        ..sort((a, b) => a.fecha.compareTo(b.fecha));
      if (nuevos.isEmpty) return;

      final clasificador = await _ref.read(clasificadorProvider(TipoMovimiento.gasto).future);
      final categorias = await _ref.read(categoriasProvider.future);
      final nombreDe = {for (final c in categorias) c.id: c.nombre};
      final fechasDePagos = recientes.where((f) => !f.entreMisCuentas).map((f) => f.fecha).toList();
      var agrupados = 0;

      // Lo hecho se guarda aunque algo falle a la mitad: así no se pregunta dos veces.
      try {
        for (final fila in nuevos) {
          final preguntasUltimaHora = cuantosRecientes(
              hechas.values.where((h) => h.pregunto).map((h) => h.cuando), momento, ventanaDePreguntas);
          final clasificacion = clasificador.clasificar(nombre: fila.comercio);
          final decision = decidirAviso(
            esGasto: fila.tipo == TipoMovimiento.gasto,
            montoCentimos: fila.montoCentimos,
            ahora: momento,
            entreMisCuentas: fila.entreMisCuentas,
            preguntasUltimaHora: preguntasUltimaHora,
            pagosEnRafaga: cuantosRecientes(fechasDePagos, fila.fecha, ventanaDeRafaga),
            categoriaSegura: clasificacion.segura?.categoriaId,
          );
          final monto = formatoMonto(fila.montoCentimos);
          final aQuien = fila.comercio.isEmpty ? '' : ' a ${fila.comercio}';
          var pregunto = false;
          switch (decision) {
            case Preguntar():
              final botones = clasificador.categoriasParaBotones(clasificacion);
              await _puente.mostrarPregunta(
                PreguntaDeGasto(
                  id: fila.id,
                  titulo: '¿En qué fue?',
                  texto: 'Pagaste $monto$aQuien',
                  botones: [
                    for (final id in botones) BotonDeCategoria(id: id, nombre: nombreDe[id] ?? id),
                  ],
                  escribir: true,
                ),
              );
              pregunto = true;
            case AnotarSola(:final categoriaId):
              // Solo se avisa si de verdad se anotó (si la persona ya lo revisó, no).
              if (await _anotar(fila.id, categoriaId, aprender: false)) {
                await _puente.mostrarPregunta(
                  PreguntaDeGasto(
                    id: fila.id,
                    titulo: 'Anotado en ${nombreDe[categoriaId] ?? categoriaId}',
                    texto: '$monto$aQuien. Si no es eso, cámbialo en la app.',
                    silenciosa: true,
                  ),
                );
              }
            case AgruparPagos():
              agrupados++;
            case DejarPorRevisar() || NoAvisar():
              break;
          }
          hechas[fila.id] = (cuando: momento, pregunto: pregunto);
        }
      } finally {
        await _guardarHechas(hechas);
      }
      if (agrupados > 0) {
        await _puente.mostrarPregunta(
          PreguntaDeGasto(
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

  /// Anota lo que la persona respondió en las notificaciones. Devuelve cuántas se anotaron.
  Future<int> anotarRespuestas() => _enFila(_anotarRespuestas);

  Future<int> _anotarRespuestas() async {
    try {
      final respuestas = await _puente.leerRespuestas();
      if (respuestas.isEmpty) return 0;
      var anotadas = 0;
      final listas = <String>[];
      for (final r in respuestas) {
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
        // Un botón tocado es seguro. Lo escrito se clasifica solo y queda "por revisar" para
        // confirmarlo en la app; lo escrito se guarda en la nota para recordar en qué fue.
        if (await _anotar(
          r.movimientoId,
          categoriaId,
          aprender: true,
          texto: r.texto,
          quedaPorRevisar: r.texto.isNotEmpty,
        )) {
          anotadas++;
        }
        listas.add(r.id);
      }
      await _puente.quitarRespuestas(listas);
      if (anotadas > 0) _ref.invalidate(movimientosProvider);
      return anotadas;
    } catch (error) {
      registrarFalla('No se pudieron anotar las respuestas de las notificaciones', error);
      return 0;
    }
  }

  /// Pone la categoría (y lo escrito, en la nota) a un movimiento que sigue "por revisar".
  /// Devuelve false si ya no existe, si la persona ya lo revisó en la app (lo de la app
  /// manda) o si no hay nada que anotar. Con [quedaPorRevisar] conserva la marca.
  Future<bool> _anotar(
    String movimientoId,
    String categoriaId, {
    required bool aprender,
    String texto = '',
    bool quedaPorRevisar = false,
  }) async {
    final fila = await (_bd.select(_bd.movimientos)..where((m) => m.id.equals(movimientoId))).getSingleOrNull();
    if (fila == null || !fila.porRevisar) return false;
    final categorias = await _ref.read(categoriasProvider.future);
    final existe = categorias.any((c) => c.id == categoriaId && c.tipo == fila.tipo);
    if (!existe && texto.isEmpty) return false;
    await (_bd.update(_bd.movimientos)..where((m) => m.id.equals(movimientoId))).write(
      MovimientosCompanion(
        categoriaId: existe ? Value(categoriaId) : const Value.absent(),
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
