// Qué hace: pantalla de AJUSTES: tu nombre, categorías, fuentes de datos y permisos,
//           seguridad, exportar a Excel, respaldo, modo oscuro, tutorial e información.
// Lenguaje: Dart (Flutter).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/tema/app_colores.dart';
import '../../core/tema/app_medidas.dart';
import '../../core/utilidades/formato.dart';
import '../../datos/categorias_iniciales.dart';
import '../../dominio/modelos.dart';
import '../componentes/avisos.dart';
import '../componentes/campo_texto.dart';
import '../componentes/didacticos.dart';
import '../componentes/exportar_excel.dart';
import '../componentes/tarjeta.dart';
import '../estado/proveedores.dart';

class AjustesPantalla extends ConsumerWidget {
  const AjustesPantalla({super.key});

  /// Pide el nombre completo, que sirve para reconocer el dinero entre cuentas propias.
  Future<void> _editarNombreCompleto(BuildContext context, WidgetRef ref, String actual) async {
    final controlador = TextEditingController(text: actual);
    final nuevo = await showDialog<String>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: const Text('Tu nombre completo'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Escríbelo con todos tus nombres y apellidos, como sale en tu DNI. Cuando un '
              'aviso de Yape o del banco diga que el dinero viene de ti, la app sabrá que es '
              'dinero entre tus cuentas y no lo contará como ingreso.',
            ),
            const SizedBox(height: Espacio.m),
            CampoTexto(
              controlador: controlador,
              etiqueta: 'Nombres y apellidos',
              pista: 'Ejemplo: Ana Lucía Torres Ruiz',
              icono: Icons.badge_outlined,
              maximoCaracteres: 80,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(contexto).pop(), child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.of(contexto).pop(controlador.text),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    if (nuevo == null || !context.mounted) return;
    final palabras = nuevo.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).length;
    if (palabras == 1) {
      mostrarAviso(
        context,
        'Escribe al menos un nombre y un apellido, o déjalo vacío para no usarlo.',
        tipo: TipoAviso.error,
      );
      return;
    }
    await ref.read(ajustesProvider.notifier).cambiarNombreCompleto(nuevo);
    if (!context.mounted) return;
    mostrarAviso(
      context,
      palabras == 0 ? 'Listo. La app ya no buscará tu nombre en los avisos' : '¡Listo! Nombre completo guardado',
      tipo: TipoAviso.exito,
    );
  }

  Future<void> _editarNombre(BuildContext context, WidgetRef ref, String actual) async {
    final controlador = TextEditingController(text: actual);
    final nuevo = await showDialog<String>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: const Text('¿Cómo te llamas?'),
        content: CampoTexto(
          controlador: controlador,
          etiqueta: 'Tu nombre',
          pista: 'Ejemplo: Ana',
          icono: Icons.person_outline,
          maximoCaracteres: 30,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(contexto).pop(), child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.of(contexto).pop(controlador.text),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    if (nuevo == null || !context.mounted) return;
    if (nuevo.trim().isEmpty) {
      mostrarAviso(
        context,
        'El nombre no puede quedar vacío. Escribe al menos una letra.',
        tipo: TipoAviso.error,
      );
      return;
    }
    ref.read(ajustesProvider.notifier).cambiarNombre(nuevo);
    mostrarAviso(context, '¡Listo! Te llamaremos ${nuevo.trim()}', tipo: TipoAviso.exito);
  }

  Future<void> _editarApartar(BuildContext context, WidgetRef ref, int actual) async {
    final controlador = TextEditingController(text: actual > 0 ? centimosATextoEditable(actual) : '');
    final escrito = await showDialog<String>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: const Text('¿Cuánto quieres guardar cada mes?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Es lo que quieres que te quede al terminar el mes. Lo descontamos antes de '
              'calcular cuánto puedes gastar por día. Déjalo vacío si no quieres apartar nada.',
            ),
            const SizedBox(height: Espacio.m),
            CampoTexto(
              controlador: controlador,
              etiqueta: 'Monto en ${simboloMoneda()}',
              pista: 'Ejemplo: 200',
              icono: Icons.savings_outlined,
              teclado: const TextInputType.numberWithOptions(decimal: true),
              maximoCaracteres: 10,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(contexto).pop(), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.of(contexto).pop(controlador.text), child: const Text('Guardar')),
        ],
      ),
    );
    if (escrito == null || !context.mounted) return;
    final centimos = escrito.trim().isEmpty ? 0 : textoACentimos(escrito);
    if (centimos == null || centimos < 0) {
      mostrarAviso(context, 'Escribe solo un número, por ejemplo 200 o 150.50.', tipo: TipoAviso.error);
      return;
    }
    await ref.read(ajustesProvider.notifier).cambiarApartarAlMes(centimos);
    if (!context.mounted) return;
    mostrarAviso(
      context,
      centimos == 0
          ? 'Listo. Ya no apartamos nada al calcular tu gasto por día.'
          : '¡Listo! Apartaremos ${formatoMonto(centimos)} cada mes al calcular tu gasto por día.',
      tipo: TipoAviso.exito,
    );
  }

  Future<void> _elegirMoneda(BuildContext context, WidgetRef ref, Moneda actual) async {
    final elegida = await showDialog<Moneda>(
      context: context,
      builder: (contexto) => SimpleDialog(
        title: const Text('¿Qué moneda usas?'),
        children: [
          for (final moneda in Moneda.values)
            SimpleDialogOption(
              onPressed: () => Navigator.of(contexto).pop(moneda),
              child: Row(
                children: [
                  Icon(moneda == actual ? Icons.radio_button_checked : Icons.radio_button_unchecked),
                  const SizedBox(width: Espacio.m),
                  Text(_nombreMoneda(moneda), style: Theme.of(contexto).textTheme.bodyLarge),
                ],
              ),
            ),
          const Padding(
            padding: EdgeInsets.fromLTRB(24, Espacio.s, 24, 0),
            child: Text('Solo cambia el símbolo que ves. No convierte los montos que ya anotaste.'),
          ),
        ],
      ),
    );
    if (elegida == null || elegida == actual || !context.mounted) return;
    await ref.read(ajustesProvider.notifier).cambiarMoneda(elegida);
    if (!context.mounted) return;
    mostrarAviso(context, '¡Listo! Ahora verás tus montos en ${_nombreMoneda(elegida)}.', tipo: TipoAviso.exito);
  }

  static String _nombreMoneda(Moneda moneda) => moneda == Moneda.soles ? 'Soles (S/)' : r'Dólares (US$)';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ajustes = ref.watch(ajustesProvider);
    final textos = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: AnchoMaximo(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(Espacio.pantalla, Espacio.l, Espacio.pantalla, Espacio.xxl),
            children: [
              Text('Ajustes', style: textos.headlineSmall),
              const SizedBox(height: Espacio.m),
              const AyudaPrimeraVez(
                seccion: 'ajustes',
                titulo: 'Aquí personalizas la app',
                texto: 'Cambia tu nombre, activa el modo oscuro, exporta tus datos a Excel o vuelve a ver el tutorial.',
              ),
              const _Grupo('Tus datos'),
              _Fila(
                icono: Icons.person_outline,
                titulo: 'Tu nombre',
                detalle: ajustes.nombre.isEmpty ? 'Toca para escribirlo' : ajustes.nombre,
                alTocar: () => _editarNombre(context, ref, ajustes.nombre),
              ),
              _Fila(
                icono: Icons.payments_outlined,
                titulo: 'Moneda',
                detalle: _nombreMoneda(ajustes.moneda),
                alTocar: () => _elegirMoneda(context, ref, ajustes.moneda),
              ),
              _Fila(
                icono: Icons.savings_outlined,
                titulo: 'Guardar cada mes',
                detalle: ajustes.apartarAlMesCentimos > 0
                    ? 'Quieres que te queden ${formatoMonto(ajustes.apartarAlMesCentimos)} al terminar el mes'
                    : 'Toca para decir cuánto quieres que te quede al terminar el mes',
                alTocar: () => _editarApartar(context, ref, ajustes.apartarAlMesCentimos),
              ),
              _Fila(
                icono: Icons.category_outlined,
                titulo: 'Categorías',
                detalle: 'Crear, editar o eliminar, con su ícono y color',
                alTocar: () => context.push('/categorias'),
              ),
              const _Grupo('Captura automática'),
              _Fila(
                icono: Icons.badge_outlined,
                titulo: 'Tu nombre completo',
                detalle: ajustes.nombreCompleto.isEmpty
                    ? 'Toca para escribirlo. Sirve para reconocer el dinero entre tus cuentas'
                    : ajustes.nombreCompleto,
                alTocar: () => _editarNombreCompleto(context, ref, ajustes.nombreCompleto),
              ),
              _Fila(
                icono: Icons.help_outline,
                titulo: 'Mensajes que no entendí',
                detalle: switch (ref.watch(avisosNoEntendidosProvider).asData?.value.length ?? 0) {
                  0 => 'Nada pendiente',
                  1 => 'Hay 1 por anotar a mano',
                  final n => 'Hay $n por anotar a mano',
                },
                alTocar: () => context.push('/mensajes-no-entendidos'),
              ),
              _Fila(
                icono: Icons.notifications_outlined,
                titulo: 'Registro automático',
                detalle: (ref.watch(permisoDeAvisosProvider).asData?.value ?? false)
                    ? 'Activado. La app anota sola tus avisos de Yape y del Banco de la Nación'
                    : 'Desactivado. Toca para ver qué permiso pide y activarlo',
                alTocar: () => context.push('/permisos'),
              ),
              _Fila(
                icono: Icons.science_outlined,
                titulo: 'Probar lector de mensajes',
                detalle: 'Pega un mensaje de Yape o del banco y mira qué datos se leen',
                alTocar: () => context.push('/probar-lector'),
              ),
              // TEMPORAL (Fase 2, parte 2A): sirve para probar la marca "por revisar" antes
              // de que la app lea notificaciones. Se quita en la parte 2F.
              _Fila(
                icono: Icons.bug_report_outlined,
                titulo: 'Prueba: crear un movimiento "por revisar"',
                detalle: 'Temporal. Crea un ingreso de prueba de ${formatoMonto(1000)}, como si lo hubiera registrado la app sola',
                alTocar: () async {
                  await ref.read(movimientosProvider.notifier).guardar(
                        Movimiento(
                          id: 'prueba${DateTime.now().microsecondsSinceEpoch}',
                          tipo: TipoMovimiento.ingreso,
                          montoCentimos: 1000,
                          moneda: monedaDeLaApp,
                          categoriaId: idRespaldoIngresos,
                          fecha: DateTime.now(),
                          metodo: MetodoPago.yapePlin,
                          nota: 'Prueba de la Fase 2',
                          banco: bancoDeMetodo(MetodoPago.yapePlin),
                          origen: OrigenDato.notificacion,
                          porRevisar: true,
                        ),
                      );
                  if (!context.mounted) return;
                  mostrarAviso(context, 'Listo. Míralo en Inicio o en Historial', tipo: TipoAviso.exito);
                },
              ),
              const _Grupo('Seguridad'),
              _Fila(
                icono: Icons.lock_outline,
                titulo: 'PIN y huella',
                detalle: !ajustes.tienePin
                    ? 'Desactivado. Toca para crear un PIN'
                    : ajustes.usarHuella
                        ? 'Activado. La app pide tu huella o tu PIN al abrir'
                        : 'Activado. La app pide tu PIN al abrir',
                alTocar: () => context.push('/seguridad'),
              ),
              const _Grupo('Tus datos fuera de la app'),
              _Fila(
                icono: Icons.file_download_outlined,
                titulo: 'Exportar a Excel',
                detalle: 'Crea un archivo con tus movimientos para guardarlo o compartirlo. No borra nada',
                alTocar: () => mostrarExportarExcel(context),
              ),
              _Fila(
                icono: Icons.backup_outlined,
                titulo: 'Respaldo y restauración',
                detalle: 'Guarda una copia cifrada por si cambias de celular',
                alTocar: () => context.push('/proximamente/respaldo'),
              ),
              const _Grupo('Apariencia y ayuda'),
              _Fila(
                icono: Icons.dark_mode_outlined,
                titulo: 'Modo oscuro',
                detalle: ajustes.modoOscuro ? 'Activado' : 'Desactivado',
                final_: Switch(
                  value: ajustes.modoOscuro,
                  onChanged: (valor) => ref.read(ajustesProvider.notifier).cambiarModoOscuro(valor),
                ),
                alTocar: () => ref.read(ajustesProvider.notifier).cambiarModoOscuro(!ajustes.modoOscuro),
              ),
              _Fila(
                icono: Icons.school_outlined,
                titulo: 'Ver el tutorial otra vez',
                detalle: 'Un repaso rápido de cómo usar la app',
                alTocar: () => context.push('/tutorial', extra: true),
              ),
              _Fila(
                icono: Icons.palette_outlined,
                titulo: 'Sistema de diseño',
                detalle: 'Colores, letras y componentes de YupanaPay',
                alTocar: () => context.push('/sistema-diseno'),
              ),
              _Fila(
                icono: Icons.info_outline,
                titulo: 'Información de la app',
                detalle: 'YupanaPay 0.2.0 · Fase 1 (tus datos se guardan cifrados)',
                alTocar: () => showAboutDialog(
                  context: context,
                  applicationName: 'YupanaPay',
                  applicationVersion: '0.2.0 · Fase 1',
                  children: const [
                    Text(
                      'Tu dinero, claro y ordenado.\n\n'
                      'Lo que anotas se guarda solo en tu celular, en un archivo cifrado. '
                      'No se envía a ningún servidor ni necesita cuenta.\n\n'
                      'Todavía es de muestra: la foto del comprobante.',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Grupo extends StatelessWidget {
  const _Grupo(this.texto);
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: Espacio.xl, bottom: Espacio.xs),
      child: Semantics(
        header: true,
        child: Text(
          texto,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(color: context.colores.textoSecundario),
        ),
      ),
    );
  }
}

class _Fila extends StatelessWidget {
  const _Fila({
    required this.icono,
    required this.titulo,
    required this.detalle,
    required this.alTocar,
    this.final_,
  });

  final IconData icono;
  final String titulo;
  final String detalle;
  final VoidCallback alTocar;

  /// Lo que va a la derecha (por defecto, una flechita).
  final Widget? final_;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final textos = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: Espacio.s),
      child: Tarjeta(
        padding: const EdgeInsets.symmetric(horizontal: Espacio.l, vertical: Espacio.m),
        alTocar: alTocar,
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: c.primario.withAlpha(24),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icono, color: c.primarioTexto),
            ),
            const SizedBox(width: Espacio.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titulo, style: textos.titleSmall),
                  Text(detalle, style: textos.bodySmall),
                ],
              ),
            ),
            const SizedBox(width: Espacio.s),
            final_ ?? Icon(Icons.chevron_right_rounded, color: c.decorativo),
          ],
        ),
      ),
    );
  }
}
