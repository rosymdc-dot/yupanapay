// Qué hace: pantalla de INICIO: saludo, tarjeta con lo gastado en el mes, mini resumen,
//           accesos rápidos y los últimos 5 movimientos.
// Lenguaje: Dart (Flutter).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/tema/app_colores.dart';
import '../../core/tema/app_medidas.dart';
import '../../core/utilidades/formato.dart';
import '../../dominio/calculos.dart';
import '../../dominio/modelos.dart';
import '../../dominio/planes.dart';
import '../componentes/didacticos.dart';
import '../componentes/esqueleto.dart';
import '../componentes/movimiento_widgets.dart';
import '../componentes/tarjeta.dart';
import '../componentes/tarjeta_ciclo.dart';
import '../componentes/tarjeta_copia.dart';
import '../estado/proveedores.dart';
import '../estado/proveedores_ciclo.dart';
import '../estado/proveedores_planes.dart';
import 'historial_pantalla.dart' show mostrarDetalleMovimiento;

class InicioPantalla extends ConsumerWidget {
  const InicioPantalla({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final movimientos = ref.watch(movimientosProvider);
    final categorias = ref.watch(categoriasProvider).asData?.value ?? const <Categoria>[];
    final nombre = ref.watch(ajustesProvider.select((a) => a.nombre));
    final apartar = ref.watch(ajustesProvider.select((a) => a.apartarAlMesCentimos));

    return Scaffold(
      body: SafeArea(
        child: AnchoMaximo(
          child: movimientos.when(
            loading: () => const PantallaCargando(),
            error: (error, _) => Center(
              child: EstadoVacio(
                icono: Icons.cloud_off_outlined,
                titulo: 'No pudimos cargar tus datos',
                mensaje: 'Cierra la app y vuelve a abrirla. Si sigue pasando, reinicia tu celular.',
                textoBoton: 'Intentar de nuevo',
                alPresionar: () => ref.invalidate(movimientosProvider),
              ),
            ),
            data: (lista) => _Contenido(nombre: nombre, movimientos: lista, categorias: categorias, apartar: apartar),
          ),
        ),
      ),
    );
  }
}

class _Contenido extends ConsumerWidget {
  const _Contenido({required this.nombre, required this.movimientos, required this.categorias, required this.apartar});

  final String nombre;
  final List<Movimiento> movimientos;
  final List<Categoria> categorias;

  /// Cuánto quiere la persona que le quede al terminar el mes, en céntimos (0 = nada).
  final int apartar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colores;
    final textos = Theme.of(context).textTheme;
    final hoy = DateTime.now();
    final gastosFijos = ref.watch(gastosFijosProvider).asData?.value ?? const <GastoFijo>[];

    // --- Cálculos del mes (toda la matemática vive en dominio/calculos.dart) ---
    final delMesActual = delMes(movimientos, hoy);
    final gastoMes = totalGastos(delMesActual);
    final ingresoMes = totalIngresos(delMesActual);
    final saldo = ingresoMes - gastoMes;
    final gastoHoy = totalGastos(entreFechas(movimientos, hoy, hoy));
    final gastoSemana = totalGastos(entreFechas(movimientos, inicioDeSemana(hoy), hoy));
    final porCategoria = gastoPorCategoria(delMesActual);
    String categoriaTop = 'Aún nada';
    if (porCategoria.isNotEmpty) {
      final mayor = porCategoria.entries.reduce((a, b) => a.value >= b.value ? a : b);
      categoriaTop = categoriaPorId(categorias, mayor.key).nombre;
    }
    // Los gastos fijos que faltan pagar este mes ya están comprometidos: se descuentan.
    final porPagar = gastosFijosPorPagar(gastosFijos, movimientos, hoy);
    final porDia = disponiblePorDia(saldo, hoy, apartarCentimos: apartar, porPagarCentimos: porPagar);
    // Con el saldo por ciclo encendido, el "Disponible por día" del mes daría otro número para
    // la misma pregunta: se muestra solo el del ciclo.
    final usaCiclo = ref.watch(resumenCicloProvider) != null;
    final porRevisar = movimientos.where((m) => m.porRevisar).length;
    final saludo = nombre.isEmpty ? '¡Hola! 👋' : '¡Hola, $nombre! 👋';

    return ListView(
      padding: const EdgeInsets.fromLTRB(Espacio.pantalla, Espacio.l, Espacio.pantalla, Espacio.xxl),
      children: [
        Text(saludo, style: textos.headlineSmall),
        const SizedBox(height: 2),
        Text('Así va tu dinero en ${nombreMes(hoy.month)}', style: textos.bodySmall),
        const SizedBox(height: Espacio.l),
        const AyudaPrimeraVez(
          seccion: 'inicio',
          titulo: 'Esta es tu pantalla de Inicio',
          texto: 'Aquí ves de un vistazo cuánto gastaste este mes y cuánto te queda. '
              'Para anotar un gasto o un ingreso, toca el botón morado "+" de abajo.',
        ),
        const TarjetaCiclo(),
        _TarjetaMes(gastoMes: gastoMes, ingresoMes: ingresoMes, saldo: usaCiclo ? null : saldo),
        TarjetaCopia(movimientos: movimientos),
        const _AvisoNoEntendidos(),
        if (movimientos.isEmpty)
          EstadoVacio(
            icono: Icons.receipt_long_outlined,
            titulo: 'Todavía no tienes movimientos',
            mensaje: 'Anota tu primer gasto y aquí verás en qué se va tu dinero. Solo toma unos segundos.',
            textoBoton: 'Agregar mi primer gasto',
            alPresionar: () => context.push('/agregar'),
          )
        else ...[
          if (porRevisar > 0) ...[
            const SizedBox(height: Espacio.m),
            _AvisoPorRevisar(cantidad: porRevisar),
          ],
          _AvisosDePlanes(movimientos: movimientos, categorias: categorias),
          const SizedBox(height: Espacio.m),
          Row(
            children: [
              Expanded(child: _MiniDato(icono: Icons.today_outlined, etiqueta: 'Hoy gastaste', valor: formatoMonto(gastoHoy))),
              const SizedBox(width: Espacio.m),
              Expanded(child: _MiniDato(icono: Icons.date_range_outlined, etiqueta: 'Esta semana', valor: formatoMonto(gastoSemana))),
            ],
          ),
          const SizedBox(height: Espacio.m),
          Row(
            children: [
              Expanded(child: _MiniDato(icono: Icons.emoji_events_outlined, etiqueta: 'Donde más gastas', valor: categoriaTop)),
              if (!usaCiclo) ...[
                const SizedBox(width: Espacio.m),
                Expanded(child: _MiniDato(icono: Icons.wb_sunny_outlined, etiqueta: 'Disponible por día', valor: formatoMonto(porDia))),
              ],
            ],
          ),
          if (apartar > 0 && !usaCiclo) ...[
            const SizedBox(height: Espacio.m),
            DatoDidactico(
              saldo - porPagar >= apartar
                  ? 'Para que te queden ${formatoMonto(apartar)} al terminar el mes, puedes gastar '
                      '${formatoMonto(porDia)} por día.'
                  : 'Te queda menos de los ${formatoMonto(apartar)} que quieres guardar este mes. '
                      'Lo ideal es no gastar más hasta tu próximo ingreso.',
            ),
          ],
          if (porPagar > 0 && !usaCiclo) ...[
            const SizedBox(height: Espacio.m),
            DatoDidactico(
              saldo >= porPagar
                  ? 'Tu "Disponible por día" ya descuenta ${formatoMonto(porPagar)} de gastos fijos '
                      'que te faltan pagar este mes.'
                  : 'Te faltan pagar ${formatoMonto(porPagar)} de gastos fijos este mes y lo que te '
                      'queda no alcanza. Por eso tu "Disponible por día" está en cero.',
            ),
          ],
          const SizedBox(height: Espacio.m),
          // Yape no manda notificación cuando TÚ pagas, así que esos gastos se anotan a
          // mano. Este botón abre el formulario con "Yape/Plin" ya elegido.
          Tarjeta(
            padding: const EdgeInsets.all(Espacio.m),
            etiquetaAccesible: 'Anotar un pago que hiciste con Yape',
            alTocar: () => context.push('/agregar', extra: MetodoPago.yapePlin),
            child: Row(
              children: [
                Icon(MetodoPago.yapePlin.icono, color: c.primarioTexto),
                const SizedBox(width: Espacio.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Pagué con Yape', style: textos.titleSmall),
                      Text('Anótalo en unos toques: Yape no avisa cuando tú pagas.', style: textos.bodySmall),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: c.textoSecundario),
              ],
            ),
          ),
          const TituloSeccion(
            'Accesos rápidos',
            accion: BotonInfo(
              titulo: 'Accesos rápidos',
              texto: 'Son atajos a herramientas que te ayudan a cuidar tu dinero: consejos hechos '
                  'para ti, tus pagos de todos los meses, límites de gasto y metas de ahorro.',
            ),
          ),
          Row(
            children: [
              Expanded(child: _Acceso(icono: Icons.lightbulb_outline, texto: 'Consejos', color: c.acento, ruta: '/proximamente/consejos')),
              const SizedBox(width: Espacio.m),
              Expanded(child: _Acceso(icono: Icons.event_repeat_outlined, texto: 'Gastos fijos', color: c.gasto, ruta: '/gastos-fijos')),
            ],
          ),
          const SizedBox(height: Espacio.m),
          Row(
            children: [
              Expanded(child: _Acceso(icono: Icons.speed_outlined, texto: 'Presupuestos', color: c.ingreso, ruta: '/presupuestos')),
              const SizedBox(width: Espacio.m),
              Expanded(child: _Acceso(icono: Icons.flag_outlined, texto: 'Metas', color: c.ahorro, ruta: '/metas')),
            ],
          ),
          TituloSeccion(
            'Últimos movimientos',
            accion: TextButton(
              onPressed: () => context.go('/historial'),
              child: const Text('Ver todo'),
            ),
          ),
          for (final m in movimientos.take(5))
            ItemMovimiento(
              movimiento: m,
              categoria: categoriaPorId(categorias, m.categoriaId),
              alTocar: () => mostrarDetalleMovimiento(context, m, categoriaPorId(categorias, m.categoriaId)),
            ),
        ],
      ],
    );
  }
}

/// Aviso de que hay movimientos que la app registró sola y falta revisar. Al tocarlo,
/// abre el Historial mostrando solo esos.
class _AvisoPorRevisar extends ConsumerWidget {
  const _AvisoPorRevisar({required this.cantidad});
  final int cantidad;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colores;
    final textos = Theme.of(context).textTheme;
    final titulo = cantidad == 1 ? 'Tienes 1 movimiento por revisar' : 'Tienes $cantidad movimientos por revisar';
    return Tarjeta(
      padding: const EdgeInsets.all(Espacio.m),
      etiquetaAccesible: '$titulo. Toca para verlos',
      alTocar: () {
        ref.read(soloPorRevisarProvider.notifier).state = true;
        context.go('/historial');
      },
      child: Row(
        children: [
          Icon(Icons.fact_check_outlined, color: c.primarioTexto),
          const SizedBox(width: Espacio.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo, style: textos.titleSmall),
                Text('Se registraron solos. Toca para ponerles categoría.', style: textos.bodySmall),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: c.textoSecundario),
        ],
      ),
    );
  }
}

/// Aviso de que llegaron mensajes de Yape o del banco que la app no supo leer. No se
/// dibuja nada si no hay ninguno.
/// Avisos de la Fase 4: gastos fijos que vencen pronto (o ya vencieron) y presupuestos que
/// están por pasarse o ya se pasaron. Si no hay nada que avisar, no ocupa espacio.
class _AvisosDePlanes extends ConsumerWidget {
  const _AvisosDePlanes({required this.movimientos, required this.categorias});

  final List<Movimiento> movimientos;
  final List<Categoria> categorias;

  /// Con cuántos días de anticipación se avisa de un gasto fijo.
  static const _diasDeAnticipacion = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colores;
    final hoy = DateTime.now();
    final gastos = ref.watch(gastosFijosProvider).asData?.value ?? const <GastoFijo>[];
    final presupuestos = ref.watch(presupuestosProvider).asData?.value ?? const <Presupuesto>[];

    final avisos = <({IconData icono, Color color, String titulo, String detalle, String ruta})>[];
    for (final gasto in gastos) {
      final estado = estadoDeGastoFijo(gasto, movimientos, hoy);
      final avisar = estado.situacion == SituacionGastoFijo.vencido ||
          estado.situacion == SituacionGastoFijo.venceHoy ||
          (estado.situacion == SituacionGastoFijo.porVencer && estado.dias <= _diasDeAnticipacion);
      if (!avisar) continue;
      avisos.add((
        icono: Icons.event_repeat_outlined,
        color: c.gastoTexto,
        titulo: '${gasto.nombre}: ${estado.texto.toLowerCase()}',
        detalle: '${formatoMonto(gasto.montoCentimos)} · toca para ver tus gastos fijos',
        ruta: '/gastos-fijos',
      ));
    }
    for (final presupuesto in presupuestos) {
      final avance = avanceDePresupuesto(presupuesto, movimientos, hoy);
      if (avance.nivel == NivelPresupuesto.bien) continue;
      final nombre = categoriaPorId(categorias, presupuesto.categoriaId).nombre;
      final pasado = avance.nivel == NivelPresupuesto.pasado;
      avisos.add((
        icono: Icons.speed_outlined,
        color: pasado ? c.gastoTexto : c.texto,
        titulo: pasado ? 'Pasaste tu presupuesto de $nombre' : 'Ya usaste el ${avance.porcentaje}% de tu presupuesto de $nombre',
        detalle: '${formatoMonto(avance.gastadoCentimos)} de ${formatoMonto(avance.limiteCentimos)} · toca para verlo',
        ruta: '/presupuestos',
      ));
    }
    if (avisos.isEmpty) return const SizedBox.shrink();
    final textos = Theme.of(context).textTheme;
    return Column(
      children: [
        // Como mucho tres, para no llenar la pantalla de avisos.
        for (final aviso in avisos.take(3))
          Padding(
            padding: const EdgeInsets.only(top: Espacio.m),
            child: Tarjeta(
              padding: const EdgeInsets.all(Espacio.m),
              etiquetaAccesible: aviso.titulo,
              alTocar: () => context.push(aviso.ruta),
              child: Row(
                children: [
                  Icon(aviso.icono, color: aviso.color),
                  const SizedBox(width: Espacio.m),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(aviso.titulo, style: textos.titleSmall),
                        Text(aviso.detalle, style: textos.bodySmall),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: c.textoSecundario),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _AvisoNoEntendidos extends ConsumerWidget {
  const _AvisoNoEntendidos();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cantidad = ref.watch(avisosNoEntendidosProvider).asData?.value.length ?? 0;
    if (cantidad == 0) return const SizedBox.shrink();
    final c = context.colores;
    final textos = Theme.of(context).textTheme;
    final titulo = cantidad == 1 ? 'Hay 1 mensaje que no entendí' : 'Hay $cantidad mensajes que no entendí';
    return Padding(
      padding: const EdgeInsets.only(top: Espacio.m),
      child: Tarjeta(
        padding: const EdgeInsets.all(Espacio.m),
        etiquetaAccesible: '$titulo. Toca para verlos',
        alTocar: () => context.push('/mensajes-no-entendidos'),
        child: Row(
          children: [
            Icon(Icons.help_outline, color: c.gastoTexto),
            const SizedBox(width: Espacio.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titulo, style: textos.titleSmall),
                  Text('No se registraron. Toca para anotarlos tú.', style: textos.bodySmall),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: c.textoSecundario),
          ],
        ),
      ),
    );
  }
}

/// Tarjeta principal en indigo: total gastado en el mes, ingresos y saldo.
class _TarjetaMes extends StatelessWidget {
  const _TarjetaMes({required this.gastoMes, required this.ingresoMes, required this.saldo});
  final int gastoMes;
  final int ingresoMes;
  /// Null = no se muestra: con el saldo por ciclo encendido, la cuenta del mes diría otra cosa.
  final int? saldo;

  @override
  Widget build(BuildContext context) {
    final saldo = this.saldo;
    final c = context.colores;
    final blancoSuave = Colors.white.withAlpha(225);
    return Tarjeta(
      color: c.primario,
      padding: const EdgeInsets.all(Espacio.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Gastaste este mes', style: TextStyle(color: blancoSuave, fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatoMonto(gastoMes),
              style: const TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.w800, height: 1.1),
            ),
          ),
          const SizedBox(height: Espacio.l),
          Container(height: 1, color: Colors.white.withAlpha(50)),
          const SizedBox(height: Espacio.m),
          Row(
            children: [
              Expanded(
                child: _DatoTarjeta(icono: Icons.arrow_upward_rounded, etiqueta: 'Ingresos', valor: formatoMonto(ingresoMes)),
              ),
              if (saldo != null)
                Expanded(
                  child: _DatoTarjeta(
                    icono: saldo >= 0 ? Icons.account_balance_wallet_outlined : Icons.warning_amber_rounded,
                    etiqueta: saldo >= 0 ? 'Te queda' : 'Te pasaste por',
                    valor: formatoMonto(saldo.abs()),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DatoTarjeta extends StatelessWidget {
  const _DatoTarjeta({required this.icono, required this.etiqueta, required this.valor});
  final IconData icono;
  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icono, color: Paleta.goldenPollen, size: 22),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(etiqueta, style: TextStyle(color: Colors.white.withAlpha(225), fontSize: 14)),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  valor,
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MiniDato extends StatelessWidget {
  const _MiniDato({required this.icono, required this.etiqueta, required this.valor});
  final IconData icono;
  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final textos = Theme.of(context).textTheme;
    return Tarjeta(
      padding: const EdgeInsets.all(Espacio.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, color: c.primarioTexto, size: 22),
          const SizedBox(height: 6),
          // La etiqueta se achica un poco si no entra, en vez de cortarse con "...".
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(etiqueta, style: textos.bodySmall, maxLines: 1),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(valor, style: textos.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}

class _Acceso extends StatelessWidget {
  const _Acceso({required this.icono, required this.texto, required this.color, required this.ruta});
  final IconData icono;
  final String texto;
  final Color color;
  final String ruta;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final oscuro = Theme.of(context).brightness == Brightness.dark;
    return Tarjeta(
      padding: const EdgeInsets.symmetric(horizontal: Espacio.m, vertical: Espacio.m),
      etiquetaAccesible: 'Abrir $texto',
      alTocar: () => context.push(ruta),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withAlpha(oscuro ? 80 : 50),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icono, color: c.texto, size: 22),
          ),
          const SizedBox(width: Espacio.s),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(texto, style: Theme.of(context).textTheme.titleSmall),
            ),
          ),
        ],
      ),
    );
  }
}
