// Qué hace: guarda el ESTADO de la app con Riverpod (movimientos, categorías y ajustes)
//           y avisa a las pantallas cuando algo cambia para que se redibujen.
// Lenguaje: Dart (Flutter + Riverpod).
import 'dart:async';

import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utilidades/formato.dart';
import '../../datos/base_de_datos/base_de_datos.dart';
import '../../datos/base_de_datos/conexion_cifrada.dart';
import '../../datos/cliente_correo.dart';
import '../../datos/puente_avisos.dart';
import '../../datos/registrador_avisos.dart';
import '../../datos/repositorio_aprendizaje.dart';
import '../../datos/repositorio_drift.dart';
import '../../datos/repositorio_finanzas.dart';
import '../../datos/repositorio_preferencias.dart';
import '../../datos/servicio_biometria.dart';
import '../../dominio/clasificador/clasificador.dart';
import '../../dominio/lectores_mensajes.dart';
import '../../dominio/modelos.dart';
import '../../dominio/reglas_avisos.dart';
import '../../dominio/seguridad.dart';
import '../../core/utilidades/registro.dart';
import 'proveedores_preguntas.dart';
import 'proveedores_ciclo.dart';

/// La base de datos cifrada del celular. Se abre una sola vez y se cierra al salir.
final baseDeDatosProvider = Provider<BaseDeDatos>((ref) {
  final bd = BaseDeDatos(abrirConexionCifrada());
  ref.onDispose(bd.close);
  return bd;
});

/// De dónde salen los datos de toda la app. Desde la Fase 1 es la base de datos real
/// (antes era RepositorioEjemplo, con datos de muestra en memoria).
final repositorioProvider = Provider<RepositorioFinanzas>(
  (ref) => RepositorioDrift(ref.watch(baseDeDatosProvider)),
);

class MovimientosNotifier extends AsyncNotifier<List<Movimiento>> {
  RepositorioFinanzas get _repo => ref.read(repositorioProvider);

  @override
  Future<List<Movimiento>> build() => _repo.obtenerMovimientos();

  Future<void> _recargar() async {
    state = AsyncData(await _repo.obtenerMovimientos());
  }

  Future<void> guardar(Movimiento movimiento) async {
    await _repo.guardarMovimiento(movimiento);
    await _recargar();
  }

  Future<void> editar(Movimiento movimiento) async {
    await _repo.editarMovimiento(movimiento);
    if (!movimiento.porRevisar) _quitarAviso(movimiento.id);
    await _recargar();
  }

  Future<void> eliminar(String id) async {
    await _repo.eliminarMovimiento(id);
    _quitarAviso(id);
    await _recargar();
  }

  /// Lo que se resolvió en la app ya no se pregunta en la barra. No se espera: la pantalla no
  /// depende de eso.
  void _quitarAviso(String id) => unawaited(ref.read(preguntasProvider).quitarAviso(id));
}

final movimientosProvider =
    AsyncNotifierProvider<MovimientosNotifier, List<Movimiento>>(MovimientosNotifier.new);

/// True cuando el Historial debe mostrar solo los movimientos "por revisar" (los que la
/// app registró sola). Inicio lo enciende al tocar el aviso "Tienes movimientos por revisar".
final soloPorRevisarProvider = StateProvider<bool>((ref) => false);

/// El puente con la parte nativa (Kotlin) que escucha las notificaciones.
final puenteAvisosProvider = Provider<PuenteAvisos>((ref) => PuenteAvisosReal());

/// True si la persona le dio a YupanaPay el "acceso a notificaciones" del celular.
final permisoDeAvisosProvider = FutureProvider<bool>(
  (ref) => ref.watch(puenteAvisosProvider).tienePermiso(),
);

/// True si el celular no le aplica el ahorro de batería a YupanaPay.
final sinRestriccionDeBateriaProvider = FutureProvider<bool>(
  (ref) => ref.watch(puenteAvisosProvider).sinRestriccionDeBateria(),
);

/// Si la app puede recibir el SMS del banco en el momento en que llega.
final lecturaDeSmsProvider = FutureProvider<LecturaDeSms>(
  (ref) => ref.watch(puenteAvisosProvider).lecturaDeSms(),
);

/// El que se conecta al correo (Gmail) para traer los correos de Yape y del banco.
final clienteCorreoProvider = Provider<ClienteCorreo>((ref) => ClienteCorreoGmail());

/// Dónde se guarda, cifrada, la contraseña de aplicación del correo.
final almacenClaveCorreoProvider = Provider<AlmacenClaveCorreo>((ref) => AlmacenClaveCorreoSeguro());

/// El que registra los avisos (notificaciones) aplicando las reglas de la Fase 2.
final registradorAvisosProvider = Provider<RegistradorAvisos>(
  (ref) => RegistradorAvisos(ref.watch(baseDeDatosProvider)),
);

/// Los avisos que la app no entendió y esperan que la persona los anote a mano.
final avisosNoEntendidosProvider = FutureProvider<List<AvisoNoEntendido>>(
  (ref) => ref.watch(registradorAvisosProvider).noEntendidos(),
);

/// Acciones sobre los avisos. Después de cada una se vuelven a leer los datos, para que
/// todas las pantallas muestren lo mismo.
class AccionesAvisos {
  AccionesAvisos(this._ref);
  final Ref _ref;

  /// Procesa un aviso como si acabara de llegar al celular.
  Future<ResultadoAviso> procesar(String texto, {FuenteAviso? fuente, String? idAndroid}) async {
    final resultado = await _ref.read(registradorAvisosProvider).procesar(
          texto: texto,
          fuente: fuente,
          recibidoEn: DateTime.now(),
          idAndroid: idAndroid,
          miNombre: _ref.read(ajustesProvider).nombreCompleto,
        );
    _ref.invalidate(movimientosProvider);
    _ref.invalidate(avisosNoEntendidosProvider);
    return resultado;
  }

  /// Vuelve a leer los "Mensajes que no entendí": una versión nueva de la app puede traer el
  /// lector que les faltaba. Devuelve cuántos se registraron.
  Future<int> releerPendientes() async {
    try {
      final leidos = await _ref
          .read(registradorAvisosProvider)
          .releerPendientes(miNombre: _ref.read(ajustesProvider).nombreCompleto);
      if (leidos > 0) {
        _ref.invalidate(movimientosProvider);
        _ref.invalidate(avisosNoEntendidosProvider);
      }
      return leidos;
    } catch (error) {
      registrarFalla('No se pudieron volver a leer los mensajes pendientes', error);
      return 0;
    }
  }

  bool _recogiendo = false;
  bool _llegaronMas = false;

  /// Recoge los avisos que la parte nativa tiene en espera (notificaciones de Yape y SMS del
  /// banco) y los registra con las reglas. Devuelve cuántos movimientos nuevos se crearon.
  /// Si se llama mientras ya está recogiendo, da otra vuelta al terminar.
  Future<int> recogerAvisosDelCelular() async {
    // Primero lo que la persona respondió en las notificaciones (si respondió algo). Va antes
    // de la guardia: una respuesta no debe esperar a que llegue otro aviso.
    await _ref.read(preguntasProvider).anotarRespuestas();
    if (_recogiendo) {
      _llegaronMas = true;
      return 0;
    }
    _recogiendo = true;
    var nuevos = 0;
    var huboCambios = false;
    var unidos = false;
    try {
      do {
        _llegaronMas = false;
        final puente = _ref.read(puenteAvisosProvider);
        final enEspera = await puente.leerAvisos();
        if (enEspera.isEmpty) break;
        // Del más antiguo al más reciente, para que las reglas vean el orden real.
        enEspera.sort((a, b) => a.recibidoEn.compareTo(b.recibidoEn));
        final registrador = _ref.read(registradorAvisosProvider);
        final ajustes = _ref.read(ajustesProvider);
        final miNombre = ajustes.nombreCompleto;
        final listos = <String>[];
        for (final aviso in enEspera) {
          // Si la persona apagó esta fuente en Registro automático, el aviso se descarta
          // sin registrarlo ni guardarlo.
          final encendida = switch (aviso.fuente) {
            FuenteAviso.yape => ajustes.leerYape,
            FuenteAviso.bancoNacion => ajustes.leerBancoNacion,
          };
          if (!encendida) {
            listos.add(aviso.id);
            continue;
          }
          final resultado = await registrador.procesar(
            texto: aviso.texto,
            fuente: aviso.fuente,
            recibidoEn: aviso.recibidoEn,
            idAndroid: aviso.id,
            miNombre: miNombre,
          );
          listos.add(aviso.id);
          if (resultado != ResultadoAviso.repetido && resultado != ResultadoAviso.noEntendidoRepetido) {
            huboCambios = true;
          }
          if (resultado == ResultadoAviso.registrado || resultado == ResultadoAviso.registradoEntreMisCuentas) {
            nuevos++;
          }
          if (resultado == ResultadoAviso.unidoConOtro) unidos = true;
        }
        // Solo después de guardarlos se borran de la espera: si algo falla a la mitad, se
        // vuelven a leer la próxima vez y el registrador descarta los que ya tenía.
        await puente.quitarAvisos(listos);
      } while (_llegaronMas);
    } catch (error) {
      registrarFalla('No se pudieron registrar los avisos del celular', error);
    } finally {
      _recogiendo = false;
    }
    if (huboCambios) {
      _ref.invalidate(movimientosProvider);
      _ref.invalidate(avisosNoEntendidosProvider);
    }
    if (unidos) await _ref.read(preguntasProvider).quitarLasDeMisCuentas();
    if (nuevos > 0) await _ref.read(preguntasProvider).preguntarPorNuevos();
    return nuevos;
  }

  /// Una revisión completa: primero los avisos en espera y después el correo. La piden los
  /// avisos que llegan con la app atrás o cerrada, así que no espera: el correo del pago puede
  /// acabar de llegar (quien la pide ya deja unos segundos entre una y otra).
  Future<void> revisarTodo() async {
    await recogerAvisosDelCelular();
    await recogerCorreos(sinEspera: true);
    // Leer el correo tarda: lo que la persona respondió mientras tanto se anota ahora.
    await _ref.read(preguntasProvider).anotarRespuestas();
  }

  bool _leyendoCorreo = false;
  DateTime? _ultimaLecturaDeCorreo;

  /// Cambia cada vez que se conecta o desconecta un correo. Así una lectura que ya estaba en
  /// marcha nota que su conexión es vieja y no guarda nada suyo en la nueva.
  int _conexionDeCorreo = 0;

  /// Conecta un correo: primero comprueba que se puede entrar; si sí, guarda la contraseña
  /// cifrada y anota el correo. Lanza [ErrorDeCorreo] si no se pudo entrar.
  ///
  /// Si es la MISMA cuenta que ya estaba (se reconecta con otra contraseña), se sigue leyendo
  /// desde donde se quedó: lo que llegó mientras tanto no se pierde.
  Future<void> conectarCorreo(String usuario, String clave) async {
    await _ref.read(clienteCorreoProvider).probar(usuario: usuario, clave: clave);
    _conexionDeCorreo++;
    await _ref.read(almacenClaveCorreoProvider).guardar(clave);
    final anterior = _ref.read(ajustesProvider).correoUsuario;
    final ajustes = _ref.read(ajustesProvider.notifier);
    if (anterior.toLowerCase() == usuario.trim().toLowerCase()) {
      await ajustes.anotarClaveDeCorreo(rechazada: false);
    } else {
      await ajustes.cambiarCorreo(usuario, desde: DateTime.now());
    }
    _ultimaLecturaDeCorreo = null;
  }

  /// Desconecta el correo y borra su contraseña del celular. Lo ya anotado no se borra.
  Future<void> desconectarCorreo() async {
    _conexionDeCorreo++;
    await _ref.read(almacenClaveCorreoProvider).borrar();
    await _ref.read(ajustesProvider.notifier).cambiarCorreo('');
  }

  /// Trae los correos nuevos de Yape y del banco y los registra con las reglas. Devuelve
  /// cuántos movimientos nuevos se crearon, o null si no se leyó (no hay correo conectado,
  /// ya se estaba leyendo, o no se pidió [aunqueSeaPronto] y se leyó hace muy poco o Gmail
  /// rechazó la contraseña la última vez).
  /// Lanza [ErrorDeCorreo] solo si se pidió [aunqueSeaPronto]; si no, falla en silencio.
  ///
  /// Los correos llegan por tandas. La marca de avance se guarda DESPUÉS de registrar cada
  /// tanda: si algo se corta a la mitad, la próxima vez se repite solo esa tanda, y el
  /// registrador ignora los que ya tenía. Si falla la base de datos, también se detiene ahí.
  Future<int?> recogerCorreos({bool aunqueSeaPronto = false, bool sinEspera = false}) async {
    final ajustes = _ref.read(ajustesProvider);
    if (!ajustes.tieneCorreo || _leyendoCorreo) return null;
    // Insistir solo con una contraseña que Gmail ya rechazó puede hacer que bloquee la
    // cuenta. Se vuelve a intentar únicamente si la persona lo pide.
    if (ajustes.correoClaveRechazada && !aunqueSeaPronto) return null;
    final ultima = _ultimaLecturaDeCorreo;
    // Solo frena el ir y volver seguido: quien paga y abre la app tiene que ver su pago.
    final ahora = _ref.read(relojProvider)();
    if (!aunqueSeaPronto && !sinEspera && ultima != null && ahora.difference(ultima) < const Duration(seconds: 20)) {
      return null;
    }
    _leyendoCorreo = true;
    final conexion = _conexionDeCorreo;
    // False si mientras se leía la persona desconectó el correo, lo conectó otra vez o movió
    // un interruptor. Entonces se deja de leer sin tocar la marca: la próxima lectura sigue.
    bool sigueIgual() {
      final ahora = _ref.read(ajustesProvider);
      return conexion == _conexionDeCorreo &&
          ahora.leerYape == ajustes.leerYape &&
          ahora.leerBancoNacion == ajustes.leerBancoNacion;
    }

    var nuevos = 0;
    var huboCambios = false;
    var unidos = false;
    try {
      final clave = await _ref.read(almacenClaveCorreoProvider).leer();
      if (clave == null || clave.isEmpty) return null;
      // Resumen para el registro técnico: solo cantidades, nunca lo que dicen los correos.
      final resumen = <String, int>{};
      void contar(String que, [int cuantos = 1]) {
        if (cuantos > 0) resumen[que] = (resumen[que] ?? 0) + cuantos;
      }

      await _ref.read(clienteCorreoProvider).conBuzon(
            usuario: ajustes.correoUsuario,
            clave: clave,
            tarea: (buzon) async {
              final guardados = _ref.read(ajustesProvider.notifier);
              // Si se llegó hasta aquí, Gmail aceptó la contraseña.
              if (conexion == _conexionDeCorreo) await guardados.anotarClaveDeCorreo(rechazada: false);
              final tandas = tandasDeCorreo(
                buzon,
                remitentes: remitentesDeCorreo.keys,
                desde: DateTime.fromMillisecondsSinceEpoch(ajustes.correoDesdeMs),
                marca: MarcaDeCorreo.desdeTexto(ajustes.correoMarca),
              );
              await for (final tanda in tandas) {
                if (!sigueIgual()) break;
                contar('muy pesados', tanda.gigantes);
                contar('descartados', tanda.descartados);
                for (final correo in tanda.correos) {
                  final resultado = await _registrarCorreo(correo, ajustes, contar);
                  if (resultado == ResultadoAviso.registrado ||
                      resultado == ResultadoAviso.registradoEntreMisCuentas) {
                    nuevos++;
                  }
                  if (resultado == ResultadoAviso.unidoConOtro) unidos = true;
                  if (resultado != null &&
                      resultado != ResultadoAviso.repetido &&
                      resultado != ResultadoAviso.noEntendidoRepetido &&
                      resultado != ResultadoAviso.ignorado) {
                    huboCambios = true;
                  }
                }
                if (!sigueIgual()) break;
                await guardados.guardarMarcaDeCorreo(tanda.marca);
              }
            },
          );
      if (sigueIgual()) {
        _ultimaLecturaDeCorreo = _ref.read(relojProvider)();
        await _ref.read(ajustesProvider.notifier).anotarRevisionDeCorreo();
      }
      debugPrint('Correo revisado. $resumen');
    } on ErrorDeCorreo catch (error) {
      registrarFalla('No se pudo leer el correo', error);
      // Solo cuenta como contraseña rechazada si Gmail lo dijo, y de la conexión actual. La
      // falta de internet no cambia nada.
      if (error.falla == FallaDeCorreo.claveIncorrecta && conexion == _conexionDeCorreo) {
        await _ref.read(ajustesProvider.notifier).anotarClaveDeCorreo(rechazada: true);
      }
      if (aunqueSeaPronto) rethrow;
      return null;
    } catch (error) {
      registrarFalla('No se pudieron registrar los correos', error);
      if (aunqueSeaPronto) throw const ErrorDeCorreo(FallaDeCorreo.otro);
      return null;
    } finally {
      _leyendoCorreo = false;
      if (huboCambios) {
        _ref.invalidate(movimientosProvider);
        _ref.invalidate(avisosNoEntendidosProvider);
      }
      // También si la lectura se cortó: lo ya registrado no vuelve a salir como nuevo.
      if (unidos) await _ref.read(preguntasProvider).quitarLasDeMisCuentas();
      if (nuevos > 0) await _ref.read(preguntasProvider).preguntarPorNuevos();
    }
    return nuevos;
  }

  /// Registra un correo con las reglas. Devuelve null si no toca anotarlo: llegó antes de
  /// conectar, o la persona apagó esa fuente en Registro automático.
  Future<ResultadoAviso?> _registrarCorreo(
    CorreoRecibido correo,
    Ajustes ajustes,
    void Function(String que) contar,
  ) async {
    // El servidor busca por día completo: aquí se dejan fuera los de ese día que llegaron
    // antes de conectar.
    if (correo.fecha.isBefore(DateTime.fromMillisecondsSinceEpoch(ajustes.correoDesdeMs))) {
      // No se anota, pero se apunta si el lector lo habría entendido: sirve para saber
      // si los lectores calzan con los correos reales.
      final entendido = correo.textos.any((version) => leerCorreo(version) != null);
      final deOperacion = correo.textos.any(pareceCorreoDeOperacion);
      contar('anteriores a conectar (${correo.fuente.name}, '
          '${entendido ? 'el lector lo entiende' : deOperacion ? 'es de operación y NO se entiende' : 'no es de operación'}, '
          '${correo.textos.length} versiones)');
      return null;
    }
    final encendida = switch (correo.fuente) {
      FuenteAviso.yape => ajustes.leerYape,
      FuenteAviso.bancoNacion => ajustes.leerBancoNacion,
    };
    // La marca pasa por encima de estos, pero no se pierden: al encender la fuente la marca
    // se olvida (ver `cambiarLeerFuente`) y se vuelven a leer.
    if (!encendida) {
      contar('${correo.fuente.name}: apagado');
      return null;
    }
    // De las versiones del correo (simple y "con diseño") se usa la que el lector entienda.
    var texto = correo.textos.first;
    for (final version in correo.textos) {
      if (leerCorreo(version) != null) {
        texto = version;
        break;
      }
    }
    final resultado = await _ref.read(registradorAvisosProvider).procesar(
          texto: texto,
          fuente: correo.fuente,
          recibidoEn: correo.fecha,
          idAndroid: correo.id,
          miNombre: ajustes.nombreCompleto,
          esCorreo: true,
        );
    contar('${correo.fuente.name}: ${resultado.name}');
    return resultado;
  }

  /// Quita un aviso de "Mensajes que no entendí".
  Future<void> descartar(String id) async {
    await _ref.read(registradorAvisosProvider).descartar(id);
    _ref.invalidate(avisosNoEntendidosProvider);
  }
}

/// Guarda y lee las categorías que la persona eligió, para proponerlas después.
final repositorioAprendizajeProvider = Provider<RepositorioAprendizaje>(
  (ref) => RepositorioAprendizaje(ref.watch(baseDeDatosProvider)),
);

/// El que propone categorías de gasto o de ingreso, con lo que la persona ya le enseñó. Se arma
/// de nuevo cada vez que se abre "Agregar", para que no use lo aprendido antes.
final clasificadorProvider = FutureProvider.autoDispose.family<Clasificador, TipoMovimiento>((ref, tipo) async {
  final categorias = await ref.watch(categoriasProvider.future);
  return Clasificador(
    categoriasDisponibles: categorias.where((c) => c.tipo == tipo).map((c) => c.id),
    correcciones: await ref.watch(repositorioAprendizajeProvider).correcciones(),
  );
});

final accionesAvisosProvider = Provider<AccionesAvisos>(AccionesAvisos.new);

final categoriasProvider = FutureProvider<List<Categoria>>(
  (ref) => ref.read(repositorioProvider).obtenerCategorias(),
);

/// Acciones sobre las categorías. Después de cada cambio se vuelven a leer de la base de
/// datos, para que todas las pantallas muestren lo mismo.
class AccionesCategorias {
  AccionesCategorias(this._ref);
  final Ref _ref;

  Future<void> guardar(Categoria categoria) async {
    await _ref.read(repositorioProvider).guardarCategoria(categoria);
    _ref.invalidate(categoriasProvider);
  }

  /// Elimina la categoría y pasa sus movimientos a [moverA].
  Future<void> eliminar(String id, {required String moverA}) async {
    await _ref.read(repositorioProvider).eliminarCategoria(id, moverA: moverA);
    _ref.invalidate(categoriasProvider);
    _ref.invalidate(movimientosProvider);
  }
}

final accionesCategoriasProvider = Provider<AccionesCategorias>(AccionesCategorias.new);

/// Busca una categoría por su id. Si no existe, devuelve una genérica.
Categoria categoriaPorId(List<Categoria> categorias, String id) {
  for (final c in categorias) {
    if (c.id == id) return c;
  }
  return Categoria(
    id: id,
    nombre: 'Sin categoría',
    icono: Icons.help_outline,
    color: const Color(0xFF8A8A8A),
    tipo: TipoMovimiento.gasto,
  );
}

/// Lee y escribe los ajustes en la base de datos cifrada.
final repositorioPreferenciasProvider = Provider<RepositorioPreferencias>(
  (ref) => RepositorioPreferencias(ref.watch(baseDeDatosProvider)),
);

/// Acceso al lector de huella y al bloqueo del celular.
final servicioBiometriaProvider = Provider<ServicioBiometria>((ref) => ServicioBiometriaReal());

/// Datos personales y preferencias. Se guardan en la base de datos cifrada y se leen
/// una vez al abrir la app (ver main.dart).
@immutable
class Ajustes {
  const Ajustes({
    this.nombre = '',
    this.nombreCompleto = '',
    this.leerYape = true,
    this.leerBancoNacion = true,
    this.correoUsuario = '',
    this.correoDesdeMs = 0,
    this.correoMarca = '',
    this.correoClaveRechazada = false,
    this.correoConAppCerrada = false,
    this.correoRevisadoMs = 0,
    this.preguntarEnNotificacion = false,
    this.modoOscuro = false,
    this.moneda = Moneda.soles,
    this.ingresoMensualCentimos,
    this.diaPago,
    this.bancos = const {'Banco de la Nación', 'Cuenta DNI'},
    this.ayudasVistas = const {},
    this.bienvenidaCompletada = false,
    this.pinSal,
    this.pinHuella,
    this.pinVueltas,
    this.pinFallos = 0,
    this.pinBloqueadoHastaMs = 0,
    this.ocultarCapturas = false,
    this.usarHuella = false,
    this.apartarAlMesCentimos = 0,
  });

  final String nombre;

  /// Nombre completo, como aparece en los avisos del banco. Sirve para reconocer el dinero
  /// que la persona pasa entre sus propias cuentas.
  final String nombreCompleto;

  /// Si la app anota sola los avisos de Yape, y los del Banco de la Nación. Solo valen si
  /// además está dado el permiso de notificaciones del celular.
  final bool leerYape;
  final bool leerBancoNacion;

  /// Dirección de Gmail conectada para leer los correos de Yape y del banco. Vacía = no hay
  /// correo conectado. (La contraseña NO va aquí: se guarda en el almacén cifrado.)
  final String correoUsuario;

  /// Desde cuándo se leen correos (el momento en que se conectó), en milisegundos. Los
  /// correos anteriores no se registran.
  final int correoDesdeMs;

  /// Hasta qué correo se leyó (el texto de una [MarcaDeCorreo]). Vacía = todavía ninguno: se
  /// lee todo desde [correoDesdeMs].
  final String correoMarca;

  /// True si la última vez Gmail no aceptó la contraseña guardada (por ejemplo, porque la
  /// persona la anuló). Mientras tanto la app no revisa el correo sola.
  final bool correoClaveRechazada;

  /// True si la persona quiere que el correo se revise aunque la app esté cerrada.
  final bool correoConAppCerrada;

  /// Cuándo se revisó el correo por última vez, en milisegundos (0 = nunca).
  final int correoRevisadoMs;

  /// True si la persona quiere que, tras un pago detectado, la app pregunte "¿En qué fue?"
  /// en una notificación con botones.
  final bool preguntarEnNotificacion;

  bool get tieneCorreo => correoUsuario.isNotEmpty;

  /// Si toca revisar con la app cerrada. Con la contraseña rechazada no se insiste: Gmail
  /// podría bloquear la cuenta.
  bool get revisaConAppCerrada => correoConAppCerrada && tieneCorreo && !correoClaveRechazada;
  final bool modoOscuro;
  final Moneda moneda;
  final int? ingresoMensualCentimos;
  final int? diaPago;
  final Set<String> bancos;

  /// Secciones cuya explicación inicial ("ⓘ") ya fue leída.
  final Set<String> ayudasVistas;

  /// True cuando la persona ya pasó (o saltó) la bienvenida. Así no vuelve a aparecer.
  final bool bienvenidaCompletada;

  /// Datos para comprobar el PIN (nunca el PIN mismo). Null si no hay PIN.
  final String? pinSal;
  final String? pinHuella;

  /// Con cuántas vueltas se calculó la huella del PIN. Null = un PIN de antes de que este
  /// número se guardara (ver `vueltasDeAntes`).
  final int? pinVueltas;

  /// Intentos fallidos seguidos en la pantalla de bloqueo. Se guarda para que cerrar y
  /// abrir la app no reinicie la cuenta.
  final int pinFallos;

  /// Hasta cuándo hay que esperar para intentar otra vez (0 = sin espera).
  final int pinBloqueadoHastaMs;

  /// True si la persona pidió ocultar la app en capturas y en "apps recientes". Apagado
  /// de fábrica. No depende del PIN.
  final bool ocultarCapturas;

  /// True si la persona eligió entrar también con su huella (solo vale si hay PIN).
  final bool usarHuella;

  /// Cuánto quiere la persona que le quede al terminar el mes (0 = no aparta nada).
  final int apartarAlMesCentimos;

  bool get tienePin => pinSal != null && pinHuella != null;

  Ajustes copyWith({
    String? nombre,
    String? nombreCompleto,
    bool? leerYape,
    bool? leerBancoNacion,
    String? correoUsuario,
    int? correoDesdeMs,
    String? correoMarca,
    bool? correoClaveRechazada,
    bool? correoConAppCerrada,
    int? correoRevisadoMs,
    bool? preguntarEnNotificacion,
    bool? modoOscuro,
    Moneda? moneda,
    int? ingresoMensualCentimos,
    int? diaPago,
    Set<String>? bancos,
    Set<String>? ayudasVistas,
    bool? bienvenidaCompletada,
    String? pinSal,
    String? pinHuella,
    int? pinVueltas,
    int? pinFallos,
    int? pinBloqueadoHastaMs,
    bool? ocultarCapturas,
    bool? usarHuella,
    int? apartarAlMesCentimos,
  }) {
    return Ajustes(
      nombre: nombre ?? this.nombre,
      nombreCompleto: nombreCompleto ?? this.nombreCompleto,
      leerYape: leerYape ?? this.leerYape,
      leerBancoNacion: leerBancoNacion ?? this.leerBancoNacion,
      correoUsuario: correoUsuario ?? this.correoUsuario,
      correoDesdeMs: correoDesdeMs ?? this.correoDesdeMs,
      correoMarca: correoMarca ?? this.correoMarca,
      correoClaveRechazada: correoClaveRechazada ?? this.correoClaveRechazada,
      correoConAppCerrada: correoConAppCerrada ?? this.correoConAppCerrada,
      correoRevisadoMs: correoRevisadoMs ?? this.correoRevisadoMs,
      preguntarEnNotificacion: preguntarEnNotificacion ?? this.preguntarEnNotificacion,
      modoOscuro: modoOscuro ?? this.modoOscuro,
      moneda: moneda ?? this.moneda,
      ingresoMensualCentimos: ingresoMensualCentimos ?? this.ingresoMensualCentimos,
      diaPago: diaPago ?? this.diaPago,
      bancos: bancos ?? this.bancos,
      ayudasVistas: ayudasVistas ?? this.ayudasVistas,
      bienvenidaCompletada: bienvenidaCompletada ?? this.bienvenidaCompletada,
      pinSal: pinSal ?? this.pinSal,
      pinHuella: pinHuella ?? this.pinHuella,
      pinVueltas: pinVueltas ?? this.pinVueltas,
      pinFallos: pinFallos ?? this.pinFallos,
      pinBloqueadoHastaMs: pinBloqueadoHastaMs ?? this.pinBloqueadoHastaMs,
      ocultarCapturas: ocultarCapturas ?? this.ocultarCapturas,
      usarHuella: usarHuella ?? this.usarHuella,
      apartarAlMesCentimos: apartarAlMesCentimos ?? this.apartarAlMesCentimos,
    );
  }

  /// Copia de estos ajustes pero sin PIN (y, por lo tanto, sin entrada con huella).
  Ajustes sinPin() => Ajustes(
        nombre: nombre,
        nombreCompleto: nombreCompleto,
        leerYape: leerYape,
        leerBancoNacion: leerBancoNacion,
        correoUsuario: correoUsuario,
        correoDesdeMs: correoDesdeMs,
        correoMarca: correoMarca,
        correoClaveRechazada: correoClaveRechazada,
        correoConAppCerrada: correoConAppCerrada,
        correoRevisadoMs: correoRevisadoMs,
        preguntarEnNotificacion: preguntarEnNotificacion,
        modoOscuro: modoOscuro,
        moneda: moneda,
        ingresoMensualCentimos: ingresoMensualCentimos,
        diaPago: diaPago,
        bancos: bancos,
        ayudasVistas: ayudasVistas,
        bienvenidaCompletada: bienvenidaCompletada,
        apartarAlMesCentimos: apartarAlMesCentimos,
        ocultarCapturas: ocultarCapturas,
      );

  // ── Nombres con los que cada dato se guarda en la base de datos ──
  static const _kNombre = 'nombre';
  static const _kNombreCompleto = 'nombre_completo';
  static const _kLeerYape = 'leer_yape';
  static const _kLeerBancoNacion = 'leer_banco_nacion';
  static const _kCorreoUsuario = 'correo_usuario';
  static const _kCorreoDesde = 'correo_desde_ms';
  static const _kCorreoMarca = 'correo_marca';
  static const _kCorreoClaveRechazada = 'correo_clave_rechazada';
  static const _kCorreoConAppCerrada = 'correo_con_app_cerrada';
  static const _kCorreoRevisado = 'correo_revisado_ms';
  static const _kPreguntarEnNotificacion = 'preguntar_en_notificacion';
  static const _kModoOscuro = 'modo_oscuro';
  static const _kMoneda = 'moneda';
  static const _kIngreso = 'ingreso_mensual_centimos';
  static const _kDiaPago = 'dia_pago';
  static const _kBancos = 'bancos';
  static const _kAyudas = 'ayudas_vistas';
  static const _kBienvenida = 'bienvenida_completada';
  static const _kPinSal = 'pin_sal';
  static const _kPinHuella = 'pin_huella';
  static const _kPinVueltas = 'pin_vueltas';
  static const _kPinFallos = 'pin_fallos';
  static const _kPinBloqueadoHasta = 'pin_bloqueado_hasta_ms';
  static const _kOcultarCapturas = 'ocultar_capturas';
  static const _kUsarHuella = 'usar_huella';
  static const _kApartar = 'apartar_al_mes_centimos';
  static const _separador = '|';

  /// Arma los ajustes a partir de lo guardado. Lo que falte toma su valor inicial.
  factory Ajustes.desdeGuardado(Map<String, String> g) {
    Set<String> lista(String clave, Set<String> siFalta) {
      final texto = g[clave];
      if (texto == null) return siFalta;
      return texto.split(_separador).where((x) => x.isNotEmpty).toSet();
    }

    const base = Ajustes();
    return Ajustes(
      nombre: g[_kNombre] ?? '',
      nombreCompleto: g[_kNombreCompleto] ?? '',
      // Si nunca se guardó, vale "sí": lo que manda de verdad es el permiso del celular.
      leerYape: g[_kLeerYape] != '0',
      leerBancoNacion: g[_kLeerBancoNacion] != '0',
      correoUsuario: g[_kCorreoUsuario] ?? '',
      correoDesdeMs: int.tryParse(g[_kCorreoDesde] ?? '') ?? 0,
      // Quien actualiza desde una versión anterior no tiene estos dos: empieza sin marca (se
      // repasa desde que conectó, y lo ya registrado se ignora) y sin fallo.
      correoMarca: g[_kCorreoMarca] ?? '',
      correoClaveRechazada: g[_kCorreoClaveRechazada] == '1',
      correoConAppCerrada: g[_kCorreoConAppCerrada] == '1',
      correoRevisadoMs: int.tryParse(g[_kCorreoRevisado] ?? '') ?? 0,
      preguntarEnNotificacion: g[_kPreguntarEnNotificacion] == '1',
      modoOscuro: g[_kModoOscuro] == '1',
      moneda: Moneda.values.asNameMap()[g[_kMoneda]] ?? Moneda.soles,
      ingresoMensualCentimos: int.tryParse(g[_kIngreso] ?? ''),
      diaPago: int.tryParse(g[_kDiaPago] ?? ''),
      bancos: lista(_kBancos, base.bancos),
      ayudasVistas: lista(_kAyudas, base.ayudasVistas),
      bienvenidaCompletada: g[_kBienvenida] == '1',
      pinSal: g[_kPinSal],
      pinHuella: g[_kPinHuella],
      pinVueltas: int.tryParse(g[_kPinVueltas] ?? ''),
      pinFallos: int.tryParse(g[_kPinFallos] ?? '') ?? 0,
      pinBloqueadoHastaMs: int.tryParse(g[_kPinBloqueadoHasta] ?? '') ?? 0,
      ocultarCapturas: g[_kOcultarCapturas] == '1',
      usarHuella: g[_kUsarHuella] == '1',
      apartarAlMesCentimos: int.tryParse(g[_kApartar] ?? '') ?? 0,
    );
  }

  /// Convierte los ajustes en pares "clave = valor" para guardarlos (null = borrar).
  Map<String, String?> paraGuardar() => {
        _kNombre: nombre,
        _kNombreCompleto: nombreCompleto,
        _kLeerYape: leerYape ? '1' : '0',
        _kLeerBancoNacion: leerBancoNacion ? '1' : '0',
        _kCorreoUsuario: correoUsuario,
        _kCorreoDesde: correoDesdeMs.toString(),
        _kCorreoMarca: correoMarca.isEmpty ? null : correoMarca,
        _kCorreoClaveRechazada: correoClaveRechazada ? '1' : null,
        _kCorreoConAppCerrada: correoConAppCerrada ? '1' : '0',
        _kCorreoRevisado: correoRevisadoMs.toString(),
        _kPreguntarEnNotificacion: preguntarEnNotificacion ? '1' : '0',
        _kModoOscuro: modoOscuro ? '1' : '0',
        _kMoneda: moneda.name,
        _kIngreso: ingresoMensualCentimos?.toString(),
        _kDiaPago: diaPago?.toString(),
        _kBancos: bancos.join(_separador),
        _kAyudas: ayudasVistas.join(_separador),
        _kBienvenida: bienvenidaCompletada ? '1' : '0',
        _kPinSal: pinSal,
        _kPinHuella: pinHuella,
        _kPinVueltas: pinVueltas?.toString(),
        _kPinFallos: pinFallos.toString(),
        _kPinBloqueadoHasta: pinBloqueadoHastaMs.toString(),
        _kOcultarCapturas: ocultarCapturas ? '1' : '0',
        _kUsarHuella: usarHuella ? '1' : '0',
        _kApartar: apartarAlMesCentimos.toString(),
      };
}

/// Ajustes leídos de la base de datos al abrir la app. main.dart pone aquí lo guardado;
/// si nadie lo hace (por ejemplo en las pruebas), se usan los valores iniciales.
final ajustesInicialesProvider = Provider<Ajustes>((ref) => const Ajustes());

class AjustesNotifier extends Notifier<Ajustes> {
  @override
  Ajustes build() {
    final iniciales = ref.watch(ajustesInicialesProvider);
    monedaDeLaApp = iniciales.moneda; // con qué símbolo se muestran los montos
    return iniciales;
  }

  /// Cambia los ajustes en pantalla y los guarda en la base de datos.
  Future<void> _aplicar(Ajustes nuevos) async {
    final antes = state;
    state = nuevos;
    monedaDeLaApp = nuevos.moneda;
    try {
      await ref.read(repositorioPreferenciasProvider).guardar(nuevos.paraGuardar());
      // Un solo lugar para conectar, desconectar, mover el interruptor o una contraseña anulada.
      if (antes.revisaConAppCerrada != nuevos.revisaConAppCerrada) {
        await ref.read(puenteAvisosProvider).programarCorreo(nuevos.revisaConAppCerrada);
      }
    } catch (error) {
      registrarFalla('No se pudieron guardar los ajustes', error);
    }
  }

  void cambiarNombre(String nombre) => unawaited(_aplicar(state.copyWith(nombre: nombre.trim())));

  /// Cambia el nombre completo (el que aparece en los avisos del banco).
  Future<void> cambiarNombreCompleto(String nombre) =>
      _aplicar(state.copyWith(nombreCompleto: nombre.trim().replaceAll(RegExp(r'\s+'), ' ')));

  /// Anota qué correo quedó conectado y desde cuándo se leen sus correos. Con '' se desconecta.
  /// La marca de avance y el fallo de contraseña eran de la cuenta anterior: se borran.
  Future<void> cambiarCorreo(String usuario, {DateTime? desde}) => _aplicar(
        state.copyWith(
          correoUsuario: usuario.trim(),
          correoDesdeMs: desde?.millisecondsSinceEpoch ?? 0,
          correoMarca: '',
          correoClaveRechazada: false,
          correoRevisadoMs: 0,
        ),
      );

  /// Guarda hasta qué correo se leyó. Se llama DESPUÉS de registrar los correos.
  Future<void> guardarMarcaDeCorreo(MarcaDeCorreo marca) => _aplicar(state.copyWith(correoMarca: marca.texto));

  /// Enciende o apaga la revisión del correo con la app cerrada.
  Future<void> cambiarCorreoConAppCerrada(bool activo) => _aplicar(state.copyWith(correoConAppCerrada: activo));

  /// Enciende o apaga la pregunta "¿En qué fue?" en una notificación.
  Future<void> cambiarPreguntarEnNotificacion(bool activo) =>
      _aplicar(state.copyWith(preguntarEnNotificacion: activo));

  /// Anota que el correo se acaba de revisar.
  Future<void> anotarRevisionDeCorreo() =>
      _aplicar(state.copyWith(correoRevisadoMs: DateTime.now().millisecondsSinceEpoch));

  /// Anota si Gmail rechazó la contraseña guardada, o si ya la acepta.
  Future<void> anotarClaveDeCorreo({required bool rechazada}) async {
    if (state.correoClaveRechazada == rechazada) return;
    await _aplicar(state.copyWith(correoClaveRechazada: rechazada));
  }

  /// Enciende o apaga el registro automático de una fuente (Yape o Banco de la Nación).
  ///
  /// Al encenderla se olvida la marca del correo, para volver a leer desde que se conectó:
  /// así se recuperan los correos que llegaron mientras estaba apagada. Los que ya se habían
  /// registrado no se repiten.
  Future<void> cambiarLeerFuente(FuenteAviso fuente, bool activo) {
    final estaba = switch (fuente) {
      FuenteAviso.yape => state.leerYape,
      FuenteAviso.bancoNacion => state.leerBancoNacion,
    };
    final marca = activo && !estaba ? '' : null; // null = la marca queda como está
    return _aplicar(switch (fuente) {
      FuenteAviso.yape => state.copyWith(leerYape: activo, correoMarca: marca),
      FuenteAviso.bancoNacion => state.copyWith(leerBancoNacion: activo, correoMarca: marca),
    });
  }

  /// Cambia el día del mes en que se espera el depósito (1 a 31).
  Future<void> cambiarDiaPago(int dia) => _aplicar(state.copyWith(diaPago: dia));

  /// Cambia cuánto se quiere guardar cada mes (0 = nada).
  Future<void> cambiarApartarAlMes(int centimos) =>
      _aplicar(state.copyWith(apartarAlMesCentimos: centimos < 0 ? 0 : centimos));

  /// Cambia la moneda de la app. Solo cambia el símbolo; no convierte montos.
  Future<void> cambiarMoneda(Moneda moneda) => _aplicar(state.copyWith(moneda: moneda));

  void cambiarModoOscuro(bool activo) => unawaited(_aplicar(state.copyWith(modoOscuro: activo)));

  void guardarDatosIniciales({
    required Moneda moneda,
    int? ingresoMensualCentimos,
    int? diaPago,
    required Set<String> bancos,
  }) {
    unawaited(_aplicar(state.copyWith(
      moneda: moneda,
      ingresoMensualCentimos: ingresoMensualCentimos,
      diaPago: diaPago,
      bancos: bancos,
    )));
  }

  void marcarAyudaVista(String seccion) =>
      unawaited(_aplicar(state.copyWith(ayudasVistas: {...state.ayudasVistas, seccion})));

  /// Deja anotado que la bienvenida ya se vio, para que no vuelva a aparecer.
  Future<void> marcarBienvenidaCompletada() => _aplicar(state.copyWith(bienvenidaCompletada: true));

  /// Crea o reemplaza el PIN. Solo se guarda su huella, nunca el PIN.
  /// Un PIN recién creado empieza sin fallos ni esperas.
  Future<void> definirPin(String pin) async {
    final sal = crearSal();
    final huella = await compute(huellaParaCompute, (pin: pin, sal: sal));
    await _aplicar(state.copyWith(
      pinSal: sal,
      pinHuella: huella,
      pinVueltas: vueltasActuales,
      pinFallos: 0,
      pinBloqueadoHastaMs: 0,
    ));
  }

  /// Devuelve true si el PIN escrito es el correcto. Un PIN guardado con el número de
  /// vueltas de antes se sigue comprobando con ese número.
  Future<bool> verificarPin(String pin) async {
    final sal = state.pinSal;
    final huella = state.pinHuella;
    if (sal == null || huella == null) return true;
    return compute(comprobarPin, (pin: pin, sal: sal, huella: huella, vueltas: state.pinVueltas));
  }

  /// Anota un intento fallido en la pantalla de bloqueo. Si con este se completa una tanda,
  /// deja guardado hasta cuándo hay que esperar. Devuelve cuánto se espera (cero = nada).
  Future<Duration> anotarFalloDePin() async {
    final fallos = state.pinFallos + 1;
    final espera = esperaTrasFallos(fallos);
    await _aplicar(state.copyWith(
      pinFallos: fallos,
      pinBloqueadoHastaMs:
          espera == Duration.zero ? state.pinBloqueadoHastaMs : DateTime.now().add(espera).millisecondsSinceEpoch,
    ));
    return espera;
  }

  /// Borra la cuenta de fallos (se llama al entrar bien, con PIN o con huella).
  Future<void> olvidarFallosDePin() async {
    if (state.pinFallos == 0 && state.pinBloqueadoHastaMs == 0) return;
    await _aplicar(state.copyWith(pinFallos: 0, pinBloqueadoHastaMs: 0));
  }

  /// Enciende o apaga el ocultar la app en capturas y en "apps recientes".
  Future<void> cambiarOcultarCapturas(bool activo) async {
    await _aplicar(state.copyWith(ocultarCapturas: activo));
    await ref.read(puenteAvisosProvider).ocultarContenido(activo);
  }

  /// Activa o desactiva la entrada con huella.
  Future<void> cambiarUsarHuella(bool activo) => _aplicar(state.copyWith(usarHuella: activo));

  /// Quita el PIN: la app deja de pedirlo al abrir.
  Future<void> quitarPin() => _aplicar(state.sinPin());
}

final ajustesProvider = NotifierProvider<AjustesNotifier, Ajustes>(AjustesNotifier.new);
