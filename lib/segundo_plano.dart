// Qué hace: lo que la app hace SIN abrirse. Android la despierta un momento, anota los avisos
//           en espera y lo respondido en las notificaciones con las mismas reglas de siempre,
//           cierra la base de datos y avisa que terminó para que la apaguen. El correo lo lee
//           solo si la persona encendió "Revisar con la app cerrada".
// Lenguaje: Dart (Flutter).
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/utilidades/registro.dart';
import 'datos/base_de_datos/base_de_datos.dart';
import 'datos/base_de_datos/conexion_cifrada.dart';
import 'datos/puente_avisos.dart';
import 'datos/repositorio_preferencias.dart';
import 'ui/estado/proveedores.dart';

/// La llama MotorSinPantalla.kt por su nombre: no cambiarlo.
@pragma('vm:entry-point')
Future<void> revisarSinPantalla() async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  final puente = PuenteAvisosReal();
  final bd = BaseDeDatos(abrirConexionCifrada(soloSiExiste: true));
  try {
    // Si la persona abre la app, se deja a medias: la base deshace lo incompleto y la app
    // sigue desde la última marca guardada.
    await Future.any([revisarCon(bd, puente), puente.alPedirParar]);
  } catch (error) {
    registrarFalla('No se pudo revisar con la app cerrada', error);
  } finally {
    try {
      await bd.close();
    } catch (error) {
      registrarFalla('No se pudo cerrar la base de datos', error);
    }
    await puente.avisarQueTermine();
  }
}

/// Una revisión completa con esta base de datos y este puente. [mas] es para las pruebas.
Future<void> revisarCon(BaseDeDatos bd, PuenteAvisos puente, {List<Override> mas = const []}) async {
  final ajustes = Ajustes.desdeGuardado(await RepositorioPreferencias(bd).leerTodo());
  if (!ajustes.leerYape && !ajustes.leerBancoNacion) await _avisarNadaQueAnotar();
  final estado = ProviderContainer(
    overrides: [
      baseDeDatosProvider.overrideWithValue(bd),
      puenteAvisosProvider.overrideWithValue(puente),
      ajustesInicialesProvider.overrideWithValue(ajustes),
      ...mas,
    ],
  );
  try {
    final acciones = estado.read(accionesAvisosProvider);
    await acciones.recogerAvisosDelCelular();
    // Aquí también se llega por un Yape, un SMS o un botón tocado: eso no enciende el correo.
    if (ajustes.revisaConAppCerrada) await acciones.recogerCorreos(sinEspera: true);
  } finally {
    estado.dispose();
  }
}

/// Le dice a la parte nativa que Yape y el banco están apagados en Registro automático: hasta que
/// la persona abra la app, no hace falta despertarla por cada aviso.
Future<void> _avisarNadaQueAnotar() async {
  try {
    await const MethodChannel('pe.yupanapay/avisos').invokeMethod<void>('nadaQueAnotar');
  } catch (error) {
    registrarFalla('No se pudo avisar que no hay nada que anotar', error);
  }
}
