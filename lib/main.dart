// Qué hace: punto de arranque de la app. Abre la base de datos cifrada, lee los ajustes
//           guardados (nombre, modo oscuro, PIN, si ya viste la bienvenida) y recién
//           entonces abre YupanaPay.
// Lenguaje: Dart (Flutter).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app.dart';
import 'datos/base_de_datos/base_de_datos.dart';
import 'datos/base_de_datos/conexion_cifrada.dart';
import 'datos/repositorio_preferencias.dart';
import 'ui/estado/proveedores.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // La letra Nunito va guardada dentro de la app (assets/google_fonts/). Con esto se
  // prohíbe bajarla de internet: la app solo usa internet para leer el correo.
  GoogleFonts.config.allowRuntimeFetching = false;

  // La base de datos se abre una sola vez aquí y la misma se usa en toda la app.
  final bd = BaseDeDatos(abrirConexionCifrada());
  try {
    final guardado = await RepositorioPreferencias(bd).leerTodo();
    runApp(
      ProviderScope(
        overrides: [
          baseDeDatosProvider.overrideWithValue(bd),
          ajustesInicialesProvider.overrideWithValue(Ajustes.desdeGuardado(guardado)),
        ],
        child: const YupanaPayApp(),
      ),
    );
  } catch (error) {
    // Si la base de datos no se puede abrir, se explica en vez de mostrar una pantalla en blanco.
    runApp(PantallaErrorArranque(detalle: '$error'));
  }
}

/// Pantalla simple que aparece solo si los datos guardados no se pueden abrir.
class PantallaErrorArranque extends StatelessWidget {
  const PantallaErrorArranque({super.key, required this.detalle});
  final String detalle;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Color(0xFFC81E45)),
                const SizedBox(height: 16),
                const Text(
                  'No pudimos abrir tus datos',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Cierra la app y vuelve a abrirla. Si sigue pasando, toma una captura de '
                  'esta pantalla para revisar qué ocurrió. Tus datos no se han borrado.',
                  style: TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 16),
                Text(detalle, style: const TextStyle(fontSize: 13, color: Color(0xFF6B6B6B))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
