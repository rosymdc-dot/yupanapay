// Qué hace: muestra el SISTEMA DE DISEÑO de YupanaPay en una sola pantalla: colores,
//           tipografía, espaciado y componentes base. Se abre desde Ajustes.
// Lenguaje: Dart (Flutter).
import 'package:flutter/material.dart';

import '../../core/tema/app_colores.dart';
import '../../core/tema/app_medidas.dart';
import '../../datos/datos_ejemplo.dart';
import '../componentes/avisos.dart';
import '../componentes/botones.dart';
import '../componentes/campo_texto.dart';
import '../componentes/chips.dart';
import '../componentes/didacticos.dart';
import '../componentes/esqueleto.dart';
import '../componentes/movimiento_widgets.dart';
import '../componentes/tarjeta.dart';

class SistemaDisenoPantalla extends StatefulWidget {
  const SistemaDisenoPantalla({super.key});

  @override
  State<SistemaDisenoPantalla> createState() => _SistemaDisenoState();
}

class _SistemaDisenoState extends State<SistemaDisenoPantalla> {
  final _campo = TextEditingController();
  bool _chip = true;

  @override
  void dispose() {
    _campo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final textos = Theme.of(context).textTheme;
    final ejemplos = crearMovimientosEjemplo(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        backgroundColor: c.fondo,
        foregroundColor: c.texto,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text('Sistema de diseño', style: textos.titleLarge),
      ),
      body: SafeArea(
        child: AnchoMaximo(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(Espacio.pantalla, 0, Espacio.pantalla, Espacio.xxl),
            children: [
              const TituloSeccion('Colores'),
              const _Muestra('indigo', '#540D6E', 'Principal: header, botón, títulos', Paleta.indigo),
              const _Muestra('watermelon', '#EE4266', 'Gastos, alertas y errores', Paleta.watermelon),
              const _Muestra('golden-pollen', '#FFD23F', 'Acentos e insignias (texto oscuro)', Paleta.goldenPollen),
              const _Muestra('turquoise', '#3BCEAC', 'Ahorro y metas', Paleta.turquoise),
              const _Muestra('jungle-green', '#0EAD69', 'Éxito e ingresos', Paleta.jungleGreen),
              const _Muestra('texto', '#2B2B2B', 'Texto principal', Paleta.texto),
              const _Muestra('texto-secundario', '#6B6B6B', 'Fechas y etiquetas (versión AA de #8A8A8A)', Paleta.textoSecundarioAA),
              const _Muestra('borde', '#ECECEC', 'Bordes y separadores', Paleta.borde),
              const SizedBox(height: Espacio.s),
              Text(
                'Para texto pequeño sobre blanco se usan versiones más oscuras de watermelon (#C81E45), '
                'jungle-green (#0A7A4B) y turquoise (#1B7F69), porque los tonos originales no llegan al contraste AA.',
                style: textos.bodySmall,
              ),

              const TituloSeccion('Tipografía (Nunito)'),
              Text('S/ 1,250.50', style: textos.displaySmall),
              Text('Título de pantalla · 24', style: textos.headlineSmall),
              Text('Título de tarjeta · 20', style: textos.titleLarge),
              Text('Subtítulo · 18', style: textos.titleMedium),
              Text('Cuerpo de texto · 16. Así se leen las explicaciones.', style: textos.bodyMedium),
              Text('Texto de apoyo · 14 (el más pequeño de la app)', style: textos.bodySmall),

              const TituloSeccion('Espaciado y esquinas'),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final (nombre, valor) in const [
                    ('xs', Espacio.xs),
                    ('s', Espacio.s),
                    ('m', Espacio.m),
                    ('l', Espacio.l),
                    ('xl', Espacio.xl),
                    ('xxl', Espacio.xxl),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(right: Espacio.m),
                      child: Column(
                        children: [
                          Container(width: valor, height: valor, color: c.primarioTexto),
                          const SizedBox(height: 4),
                          Text('$nombre\n${valor.toInt()}', style: textos.bodySmall, textAlign: TextAlign.center),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: Espacio.s),
              Text('Tarjetas y botones: esquinas de 16 px. Botones: 52 px de alto.', style: textos.bodySmall),

              const TituloSeccion('Botones'),
              BotonPrincipal(texto: 'Botón principal', icono: Icons.check_rounded, alPresionar: () {}),
              const SizedBox(height: Espacio.s),
              BotonSecundario(texto: 'Botón secundario', alPresionar: () {}),
              const SizedBox(height: Espacio.s),
              const BotonPrincipal(texto: 'Botón desactivado', alPresionar: null),

              const TituloSeccion('Chips'),
              Wrap(
                spacing: Espacio.s,
                runSpacing: Espacio.s,
                children: [
                  ChipSeleccion(texto: 'Tócame', seleccionado: _chip, alTocar: () => setState(() => _chip = !_chip)),
                  ChipSeleccion(texto: 'Con ícono', icono: Icons.payments_outlined, seleccionado: false, alTocar: () {}),
                ],
              ),

              const TituloSeccion('Campo de texto'),
              CampoTexto(controlador: _campo, etiqueta: '¿En qué gastaste?', pista: 'Ejemplo: almuerzo', icono: Icons.edit_note_outlined),

              const TituloSeccion('Tarjeta y fila de movimiento'),
              Tarjeta(
                child: Column(
                  children: [
                    for (final m in ejemplos.take(2))
                      ItemMovimiento(
                        movimiento: m,
                        categoria: categoriasEjemplo.firstWhere((cat) => cat.id == m.categoriaId),
                      ),
                  ],
                ),
              ),

              const TituloSeccion('Íconos de categoría'),
              Wrap(
                spacing: Espacio.m,
                runSpacing: Espacio.m,
                children: [
                  for (final cat in categoriasEjemplo)
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconoCategoria(categoria: cat),
                        const SizedBox(height: 4),
                        Text(cat.nombre, style: textos.bodySmall),
                      ],
                    ),
                ],
              ),

              const TituloSeccion('Avisos (toasts)'),
              Wrap(
                spacing: Espacio.s,
                runSpacing: Espacio.s,
                children: [
                  BotonSecundario(
                    texto: 'Éxito',
                    expandido: false,
                    alPresionar: () => mostrarAviso(context, '¡Gasto guardado!', tipo: TipoAviso.exito),
                  ),
                  BotonSecundario(
                    texto: 'Error',
                    expandido: false,
                    alPresionar: () => mostrarAviso(
                      context,
                      'No se pudo guardar. Revisa el monto e inténtalo otra vez.',
                      tipo: TipoAviso.error,
                    ),
                  ),
                  BotonSecundario(
                    texto: 'Información',
                    expandido: false,
                    alPresionar: () => mostrarAviso(context, 'Esto es un aviso informativo.'),
                  ),
                  BotonSecundario(
                    texto: 'Check animado',
                    expandido: false,
                    alPresionar: () => mostrarCheckGuardado(context),
                  ),
                ],
              ),

              const TituloSeccion('Dato didáctico y ayuda'),
              const DatoDidactico('Este mes gastaste 30% en comida. ¡Es tu categoría principal!'),
              const SizedBox(height: Espacio.m),
              const Row(
                children: [
                  Text('Botón de ayuda:'),
                  BotonInfo(titulo: 'Botón de ayuda', texto: 'Al tocarlo, explica esa parte de la pantalla en palabras simples.'),
                ],
              ),

              const TituloSeccion('Cargando (skeleton)'),
              const Esqueleto(alto: 70, radio: Radios.tarjeta),
              const SizedBox(height: Espacio.s),
              const Esqueleto(ancho: 180),

              const TituloSeccion('Estado vacío'),
              const Tarjeta(
                child: EstadoVacio(
                  icono: Icons.receipt_long_outlined,
                  titulo: 'Todavía no tienes movimientos',
                  mensaje: 'Así se ve una pantalla cuando aún no hay datos: te dice qué hacer.',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Muestra extends StatelessWidget {
  const _Muestra(this.nombre, this.hex, this.uso, this.color);
  final String nombre;
  final String hex;
  final String uso;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: Espacio.m),
      child: Row(
        children: [
          // El nombre va al lado (no encima del color) para que siempre se lea bien.
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(Radios.campo),
              border: Border.all(color: context.colores.borde),
            ),
          ),
          const SizedBox(width: Espacio.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$nombre · $hex', style: textos.titleSmall),
                Text(uso, style: textos.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
