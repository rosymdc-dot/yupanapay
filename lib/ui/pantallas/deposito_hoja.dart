// Qué hace: hoja "YA ME DEPOSITARON". Confirma el depósito y empieza el ciclo siguiente. Si la
//           app ya había anotado ese ingreso sola, deja elegirlo para no contarlo dos veces.
// Lenguaje: Dart (Flutter).
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/tema/app_medidas.dart';
import '../../core/utilidades/formato.dart';
import '../../dominio/calendario_ciclo.dart';
import '../../dominio/ciclo.dart';
import '../../dominio/modelos.dart';
import '../componentes/avisos.dart';
import '../componentes/botones.dart';
import '../componentes/campo_texto.dart';
import '../componentes/chips.dart';
import '../componentes/planes_widgets.dart';
import '../estado/proveedores.dart';
import '../estado/proveedores_ciclo.dart';

Future<void> abrirHojaDeDeposito(BuildContext context) => abrirHojaDeEdicion(context, const _HojaDeposito());

class _HojaDeposito extends ConsumerStatefulWidget {
  const _HojaDeposito();

  @override
  ConsumerState<_HojaDeposito> createState() => _HojaDepositoState();
}

class _HojaDepositoState extends ConsumerState<_HojaDeposito> {
  final _monto = TextEditingController();
  final _dia = TextEditingController();
  ResumenCiclo? _resumen;
  List<Movimiento> _candidatos = const [];

  /// El ingreso ya anotado que es el depósito. Null = se anota uno nuevo.
  Movimiento? _elegido;
  late DateTime _fecha;
  MetodoPago _metodo = MetodoPago.bancoNacion;
  bool _sumar = false;
  bool _mantener = true;
  bool _trabajando = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final ajustes = ref.read(ajustesProvider);
    _fecha = ref.read(relojProvider)();
    _resumen = ref.read(resumenCicloProvider);
    final ciclo = _resumen?.ciclo;
    if (ciclo != null) {
      _candidatos = posiblesDepositos(ciclo, ref.read(movimientosProvider).valueOrNull ?? const []).take(3).toList();
    }
    _elegido = _candidatos.firstOrNull;
    final usual = ajustes.ingresoMensualCentimos;
    if (usual != null && usual > 0) _monto.text = centimosATextoEditable(usual);
    _dia.text = '${ajustes.diaPago ?? ciclo?.proximoDeposito.day ?? ''}';
  }

  @override
  void dispose() {
    _monto.dispose();
    _dia.dispose();
    super.dispose();
  }

  Future<void> _elegirFecha() async {
    final hoy = ref.read(relojProvider)();
    final inicio = _resumen?.ciclo.inicio ?? hoy.subtract(const Duration(days: 31));
    final elegida = await showDatePicker(
      context: context,
      initialDate: _fecha,
      firstDate: DateTime(inicio.year, inicio.month, inicio.day),
      lastDate: hoy,
      helpText: '¿Qué día llegó?',
      cancelText: 'Cancelar',
      confirmText: 'Listo',
    );
    if (elegida == null) return;
    setState(() => _fecha = mismoDia(elegida, hoy) ? hoy : DateTime(elegida.year, elegida.month, elegida.day, 12));
  }

  Future<void> _elegirMetodo() async {
    final elegido = await elegirOpcion<MetodoPago>(
      context,
      titulo: '¿Dónde lo recibiste?',
      opciones: [for (final m in MetodoPago.values) (m, m.etiqueta, m.icono)],
    );
    if (elegido != null) setState(() => _metodo = elegido);
  }

  Future<void> _guardar() async {
    final monto = textoACentimos(_monto.text);
    final dia = int.tryParse(_dia.text);
    final error = _elegido == null && (monto == null || monto <= 0)
        ? 'Escribe cuánto te depositaron.'
        : dia == null || dia < 1 || dia > 31
            ? 'Escribe el día del mes en que te depositan (del 1 al 31).'
            : null;
    setState(() => _error = error);
    if (error != null) return;
    setState(() => _trabajando = true);
    await ref.read(accionesCicloProvider).confirmarDeposito(
          yaAnotado: _elegido,
          montoCentimos: monto ?? 0,
          fecha: _fecha,
          metodo: _metodo,
          diaEsperado: dia!,
          sumarSobrante: _sumar,
          mantenerReservas: _mantener,
        );
    if (!mounted) return;
    Navigator.of(context).pop();
    mostrarAviso(context, '¡Listo! Empezó un ciclo nuevo.', tipo: TipoAviso.exito);
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final resumen = _resumen;
    final sobrante = resumen == null
        ? 0
        : sobranteAntesDe(
            diaDeLima(_elegido?.fecha ?? _fecha),
            ciclo: resumen.ciclo,
            movimientos: ref.watch(movimientosProvider).valueOrNull ?? const [],
          );
    final porPagar = (resumen?.reservas ?? const <Reserva>[])
        .where((r) => !r.pagada)
        .fold(0, (suma, r) => suma + r.montoCentimos);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Tu depósito', style: textos.titleLarge),
        const SizedBox(height: Espacio.m),
        if (_candidatos.isNotEmpty) ...[
          Text('¿Es uno de estos ingresos que ya están anotados?', style: textos.bodyMedium),
          const SizedBox(height: Espacio.s),
          Wrap(
            spacing: Espacio.s,
            runSpacing: Espacio.s,
            children: [
              for (final m in _candidatos)
                ChipSeleccion(
                  texto: '${formatoMonto(m.montoCentimos)} · ${fechaCorta(m.fecha)}',
                  seleccionado: _elegido?.id == m.id,
                  alTocar: () => setState(() => _elegido = m),
                ),
              ChipSeleccion(
                texto: 'Ninguno, anotarlo',
                seleccionado: _elegido == null,
                alTocar: () => setState(() => _elegido = null),
              ),
            ],
          ),
          const SizedBox(height: Espacio.m),
        ],
        if (_elegido == null) ...[
          CampoMonto(controlador: _monto, etiqueta: 'Cuánto te depositaron'),
          const SizedBox(height: Espacio.m),
          FilaDeEleccion(
            etiqueta: 'Qué día llegó',
            valor: etiquetaDia(_fecha, ref.read(relojProvider)()),
            icono: Icons.event_outlined,
            alTocar: _elegirFecha,
          ),
          const SizedBox(height: Espacio.m),
          FilaDeEleccion(
            etiqueta: 'Dónde lo recibiste',
            valor: _metodo.etiqueta,
            icono: _metodo.icono,
            alTocar: _elegirMetodo,
          ),
          const SizedBox(height: Espacio.m),
        ],
        CampoDiaDelMes(controlador: _dia),
        if (sobrante > 0)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _sumar,
            onChanged: (valor) => setState(() => _sumar = valor),
            title: Text('Sumar los ${formatoMonto(sobrante)} que te sobraron'),
            subtitle: const Text('Enciéndelo solo si todavía los tienes'),
          ),
        if (porPagar > 0)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _mantener,
            onChanged: (valor) => setState(() => _mantener = valor),
            title: Text('Seguir apartando ${formatoMonto(porPagar)}'),
            subtitle: const Text('Son las reservas que todavía no pagas'),
          ),
        ErrorDeFormulario(_error),
        const SizedBox(height: Espacio.l),
        BotonPrincipal(
          texto: 'Empezar ciclo nuevo',
          icono: Icons.check_rounded,
          alPresionar: _trabajando ? null : _guardar,
        ),
      ],
    );
  }
}

/// Campo para el día del mes en que llega el depósito.
class CampoDiaDelMes extends StatelessWidget {
  const CampoDiaDelMes({super.key, required this.controlador});
  final TextEditingController controlador;

  @override
  Widget build(BuildContext context) => CampoTexto(
        controlador: controlador,
        etiqueta: 'Día del mes en que te depositan',
        pista: 'Un número del 1 al 31',
        icono: Icons.event_repeat_outlined,
        teclado: TextInputType.number,
        formatos: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(2)],
      );
}
