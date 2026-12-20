// Qué hace: lo que la app hace SIN abrirse. Android la despierta un momento, anota los avisos
//           en espera y los correos nuevos con las mismas reglas de siempre, cierra la base de
//           datos y avisa que terminó para que la apaguen.
// Lenguaje: Dart (Flutter).
import 'dart:ui';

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
  final guardado = await RepositorioPreferencias(bd).leerTodo();
  final estado = ProviderContainer(
    overrides: [
      baseDeDatosProvider.overrideWithValue(bd),
      puenteAvisosProvider.overrideWithValue(puente),
      ajustesInicialesProvider.overrideWithValue(Ajustes.desdeGuardado(guardado)),
      ...mas,
    ],
  );
  try {
    await estado.read(accionesAvisosProvider).revisarTodo();
  } finally {
    estado.dispose();
  }
}
