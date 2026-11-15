// Qué hace: TUTORIAL de 4 diapositivas deslizables (qué hace la app, cómo agregar un
//           movimiento, cómo ver estadísticas y cómo exportar a Excel).
// Lenguaje: Dart (Flutter).
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/tema/app_colores.dart';
import '../../core/tema/app_medidas.dart';
import '../componentes/botones.dart';
import '../componentes/didacticos.dart';
import '../componentes/tarjeta.dart';

const _diapositivas = <({IconData icono, String titulo, String texto})>[
  (
    icono: Icons.account_balance_wallet_outlined,
    titulo: 'Tu dinero, claro y ordenado',
    texto: 'YupanaPay guarda tus gastos e ingresos en tu celular y te muestra, en simple, a dónde se va tu plata.',
  ),
  (
    icono: Icons.add_circle_outline,
    titulo: 'Anota con el botón "+"',
    texto: 'Toca el botón morado del centro, escribe el monto, elige una categoría y listo. Menos de 10 segundos.',
  ),
  (
    icono: Icons.pie_chart_outline_rounded,
    titulo: 'Mira tus estadísticas',
    texto: 'En "Estadísticas" verás gráficos que puedes tocar: en qué gastas más y cómo va este mes frente al anterior.',
  ),
  (
    icono: Icons.file_download_outlined,
    titulo: 'Llévate todo a Excel',
    texto: 'Desde "Historial" o "Ajustes" puedes crear un archivo de Excel con tus movimientos cuando tú quieras.',
  ),
];

class TutorialPantalla extends StatefulWidget {
  const TutorialPantalla({super.key, this.desdeAjustes = false});

  /// True si se abrió desde Ajustes (al terminar, vuelve atrás en vez de ir a Inicio).
  final bool desdeAjustes;

  @override
  State<TutorialPantalla> createState() => _TutorialState();
}

class _TutorialState extends State<TutorialPantalla> {
  final _paginas = PageController();
  int _actual = 0;

  @override
  void dispose() {
    _paginas.dispose();
    super.dispose();
  }

  void _terminar() {
    if (widget.desdeAjustes) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  void _siguiente() {
    if (_actual == _diapositivas.length - 1) {
      _terminar();
    } else {
      _paginas.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final textos = Theme.of(context).textTheme;
    final ultima = _actual == _diapositivas.length - 1;
    return Scaffold(
      body: SafeArea(
        child: AnchoMaximo(
          child: Padding(
            padding: const EdgeInsets.all(Espacio.pantalla),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(onPressed: _terminar, child: const Text('Saltar')),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _paginas,
                    itemCount: _diapositivas.length,
                    onPageChanged: (i) => setState(() => _actual = i),
                    itemBuilder: (context, i) {
                      final d = _diapositivas[i];
                      return SingleChildScrollView(
                        child: Column(
                          children: [
                            const SizedBox(height: Espacio.xl),
                            Ilustracion(icono: d.icono, tamano: 190),
                            const SizedBox(height: Espacio.xxl),
                            Text(d.titulo, style: textos.headlineSmall, textAlign: TextAlign.center),
                            const SizedBox(height: Espacio.m),
                            Text(
                              d.texto,
                              style: textos.bodyLarge?.copyWith(color: c.textoSecundario),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                // Indicador de puntos
                Semantics(
                  label: 'Diapositiva ${_actual + 1} de ${_diapositivas.length}',
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < _diapositivas.length; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: i == _actual ? 26 : 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: i == _actual ? c.primarioTexto : c.borde,
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: Espacio.xl),
                BotonPrincipal(
                  texto: ultima ? '¡Empezar!' : 'Siguiente',
                  icono: ultima ? Icons.check_rounded : Icons.arrow_forward_rounded,
                  alPresionar: _siguiente,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
