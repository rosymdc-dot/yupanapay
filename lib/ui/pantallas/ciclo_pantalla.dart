// Qué hace: pantalla "HASTA MI PRÓXIMO DEPÓSITO". Explica de dónde sale el saldo diario, y deja
//           apartar plata, marcar lo apartado como pagado, confirmar un depósito, cambiar su
//           fecha o dejar de usarlo. Si no hay ciclo, pide los dos datos para empezar.
// Lenguaje: Dart (Flutter).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/tema/app_colores.dart';
import '../../core/tema/app_medidas.dart';
import '../../core/utilidades/formato.dart';
import '../../dominio/ciclo.dart';
import '../componentes/avisos.dart';
import '../componentes/botones.dart';
import '../componentes/campo_texto.dart';
import '../componentes/didacticos.dart';
import '../componentes/planes_widgets.dart';
import '../componentes/tarjeta.dart';
import '../componentes/tarjeta_ciclo.dart';
import '../estado/proveedores.dart';
import '../estado/proveedores_ciclo.dart';
import 'deposito_hoja.dart';

/// "5 de noviembre", para los días del ciclo (no llevan hora).
String _dia(DateTime dia) => '${dia.day} de ${nombreMes(dia.month)}';

class CicloPantalla extends ConsumerWidget {
  const CicloPantalla({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final guardado = ref.watch(cicloProvider);
    final resumen = ref.watch(resumenCicloProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Hasta mi próximo depósito')),
      body: SafeArea(
        child: AnchoMaximo(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(Espacio.pantalla, Espacio.m, Espacio.pantalla, Espacio.xxl),
            children: [
              if (guardado.hasError)
                const Text('No pudimos leer tu ciclo. Cierra y vuelve a abrir la app.')
              else if (resumen != null)
                _EnCurso(resumen: resumen)
              else if (guardado.hasValue && guardado.value == null)
                const _Empezar()
              else
                const Center(child: CircularProgressIndicator()),
            ],
          ),
        ),
      ),
    );
  }
}

/// Los dos datos que hacen falta para empezar.
class _Empezar extends ConsumerStatefulWidget {
  const _Empezar();

  @override
  ConsumerState<_Empezar> createState() => _EmpezarState();
}

class _EmpezarState extends ConsumerState<_Empezar> {
  late final _dia = TextEditingController(text: '${ref.read(ajustesProvider).diaPago ?? ''}');
  final _saldo = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _dia.dispose();
    _saldo.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    final dia = int.tryParse(_dia.text);
    final saldo = textoACentimos(_saldo.text);
    final error = dia == null || dia < 1 || dia > 31
        ? 'Escribe el día del mes en que te depositan (del 1 al 31).'
        : saldo == null
            ? 'Escribe cuánto te queda hoy. Si no te queda nada, escribe 0.'
            : null;
    setState(() => _error = error);
    if (error != null) return;
    await ref.read(accionesCicloProvider).empezar(diaEsperado: dia!, saldoCentimos: saldo!);
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Center(child: Ilustracion(icono: Icons.calendar_month_outlined, tamano: 110)),
        const SizedBox(height: Espacio.l),
        Text('¿Cuánto puedes gastar hoy?', style: textos.headlineSmall),
        const SizedBox(height: Espacio.xs),
        Text(
          'Si recibes tu beca, sueldo o propina una vez al mes, la app reparte lo que te queda '
          'entre los días que faltan para el siguiente depósito.',
          style: textos.bodyMedium,
        ),
        const SizedBox(height: Espacio.xl),
        CampoDiaDelMes(controlador: _dia),
        const SizedBox(height: Espacio.m),
        CampoMonto(controlador: _saldo, etiqueta: 'Cuánto te queda hoy'),
        ErrorDeFormulario(_error),
        const DatoDidactico(
          'Suma lo que tienes en el banco, en Yape y en efectivo. Desde ahora, cada gasto que '
          'anotes se descuenta de ahí.',
        ),
        const SizedBox(height: Espacio.l),
        BotonPrincipal(texto: 'Empezar', icono: Icons.check_rounded, alPresionar: _guardar),
      ],
    );
  }
}

class _EnCurso extends ConsumerWidget {
  const _EnCurso({required this.resumen});
  final ResumenCiclo resumen;

  Future<void> _cambiarFecha(BuildContext context, WidgetRef ref) async {
    final esperado = resumen.ciclo.proximoDeposito;
    final hoy = ref.read(relojProvider)();
    final manana = DateTime(hoy.year, hoy.month, hoy.day + 1);
    final actual = DateTime(esperado.year, esperado.month, esperado.day);
    final elegida = await showDatePicker(
      context: context,
      initialDate: actual.isBefore(manana) ? manana : actual,
      firstDate: manana,
      lastDate: DateTime(hoy.year, hoy.month + 3, hoy.day),
      helpText: '¿Cuándo llega tu próximo depósito?',
      cancelText: 'Cancelar',
      confirmText: 'Listo',
    );
    if (elegida == null) return;
    await ref
        .read(accionesCicloProvider)
        .cambiarProximoDeposito(resumen.ciclo.id, DateTime.utc(elegida.year, elegida.month, elegida.day));
  }

  Future<void> _dejar(BuildContext context, WidgetRef ref) async {
    final seguro = await confirmarQuitar(
      context,
      titulo: '¿Dejar de usar el saldo diario?',
      texto: 'Se quitará de Inicio y lo que apartaste dejará de verse. Tus movimientos siguen en el Historial.',
    );
    if (seguro) await ref.read(accionesCicloProvider).dejarDeUsar();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resultado = resumen.resultado;
    void editar([Reserva? reserva]) =>
        abrirHojaDeEdicion(context, _EditorReserva(cicloId: resumen.ciclo.id, existente: reserva));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Tarjeta(padding: const EdgeInsets.all(Espacio.xl), child: SaldoDelCiclo(resumen: resumen)),
        if (resultado is CicloActivo) ...[
          const TituloSeccion('De dónde sale'),
          _Linea('Lo que tenías y lo que entró', formatoMonto(resultado.ingresoCentimos)),
          _Linea('Lo que gastaste', formatoMonto(-resultado.gastadoCentimos)),
          _Linea('Lo que apartaste', formatoMonto(-resultado.reservadoCentimos)),
          const Divider(),
          _Linea('Te queda', formatoMonto(resultado.disponibleCentimos), fuerte: true),
          _Linea('Días que faltan, contando hoy', '${resultado.diasRestantes}'),
        ],
        const TituloSeccion('Plata apartada'),
        if (resumen.reservas.isEmpty && resumen.gastosFijos.isEmpty && resumen.ahorroCentimos == 0)
          Text(
            'Aparta lo que ya sabes que vas a pagar, como el cuarto o un viaje. Así el saldo de '
            'cada día no lo cuenta como libre.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        for (final reserva in resumen.reservas) _FilaReserva(reserva: reserva, alEditar: () => editar(reserva)),
        for (final (:gasto, :vence) in resumen.gastosFijos)
          _Apartado(
            icono: Icons.event_repeat_outlined,
            titulo: gasto.nombre,
            detalle: '${formatoMonto(gasto.montoCentimos)} · gasto fijo, vence el ${_dia(vence)}',
            alTocar: () => context.push('/gastos-fijos'),
          ),
        if (resumen.ahorroCentimos > 0)
          _Apartado(
            icono: Icons.savings_outlined,
            titulo: 'Lo que quieres guardar',
            detalle: '${formatoMonto(resumen.ahorroCentimos)} · se cambia en Ajustes',
          ),
        const SizedBox(height: Espacio.m),
        BotonSecundario(texto: 'Apartar plata', icono: Icons.add_rounded, alPresionar: editar),
        const TituloSeccion('Tu depósito'),
        if (resultado is CicloActivo) ...[
          BotonSecundario(
            texto: 'Ya me depositaron',
            icono: Icons.check_rounded,
            alPresionar: () => abrirHojaDeDeposito(context),
          ),
          const SizedBox(height: Espacio.s),
        ],
        BotonSecundario(
          texto: 'Cambiar la fecha',
          icono: Icons.event_outlined,
          alPresionar: () => _cambiarFecha(context, ref),
        ),
        const SizedBox(height: Espacio.m),
        Center(
          child: TextButton(
            onPressed: () => _dejar(context, ref),
            child: const Text('Dejar de usar el saldo diario'),
          ),
        ),
      ],
    );
  }
}

class _Linea extends StatelessWidget {
  const _Linea(this.etiqueta, this.valor, {this.fuerte = false});
  final String etiqueta;
  final String valor;
  final bool fuerte;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final estilo = fuerte ? textos.titleMedium : textos.bodyLarge;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Espacio.xs),
      child: Row(
        children: [
          Expanded(flex: 3, child: Text(etiqueta, style: estilo)),
          const SizedBox(width: Espacio.m),
          Expanded(
            flex: 2,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(valor, style: estilo),
            ),
          ),
        ],
      ),
    );
  }
}

/// Una fila de plata apartada.
class _Apartado extends StatelessWidget {
  const _Apartado({required this.icono, required this.titulo, required this.detalle, this.alTocar, this.accion});
  final IconData icono;
  final String titulo;
  final String detalle;
  final VoidCallback? alTocar;
  final Widget? accion;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: Espacio.s),
      child: Tarjeta(
        padding: const EdgeInsets.all(Espacio.m),
        alTocar: alTocar,
        child: Row(
          children: [
            Icon(icono, color: context.colores.primarioTexto),
            const SizedBox(width: Espacio.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titulo, style: textos.titleSmall),
                  Text(detalle, style: textos.bodySmall),
                  if (accion != null) Align(alignment: Alignment.centerRight, child: accion),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilaReserva extends ConsumerWidget {
  const _FilaReserva({required this.reserva, required this.alEditar});
  final Reserva reserva;
  final VoidCallback alEditar;

  Future<void> _pagar(BuildContext context, WidgetRef ref) async {
    final acciones = ref.read(accionesCicloProvider);
    var usar = acciones.posiblePago(reserva);
    if (usar != null) {
      final gasto = usar;
      final esEse = await showDialog<bool>(
        context: context,
        builder: (contexto) => AlertDialog(
          title: const Text('¿Es este gasto?'),
          content: Text('Ya hay un gasto de ${formatoMonto(gasto.montoCentimos)} del '
              '${fechaCorta(gasto.fecha)}. Si es el mismo, no lo anotamos otra vez.'),
          actions: [
            TextButton(onPressed: () => Navigator.of(contexto).pop(false), child: const Text('No, anotar otro')),
            TextButton(onPressed: () => Navigator.of(contexto).pop(true), child: const Text('Sí, es ese')),
          ],
        ),
      );
      if (esEse == null) return;
      if (!esEse) usar = null;
    }
    await acciones.pagarReserva(reserva, yaAnotado: usar);
    if (!context.mounted) return;
    mostrarAviso(
      context,
      usar == null ? 'Anotamos ${reserva.nombre} como gasto de hoy.' : '${reserva.nombre} quedó como pagado.',
      tipo: TipoAviso.exito,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fecha = reserva.fecha;
    return _Apartado(
      icono: reserva.pagada ? Icons.check_circle_outline : Icons.lock_clock_outlined,
      titulo: reserva.nombre,
      detalle: [
        formatoMonto(reserva.montoCentimos),
        if (reserva.pagada) 'pagado' else if (fecha != null) 'para el ${_dia(fecha)}',
      ].join(' · '),
      alTocar: reserva.pagada ? null : alEditar,
      accion: reserva.pagada
          ? TextButton(
              onPressed: () => ref.read(accionesCicloProvider).deshacerPago(reserva),
              child: const Text('Deshacer'),
            )
          : TextButton(onPressed: () => _pagar(context, ref), child: const Text('Ya lo pagué')),
    );
  }
}

/// Formulario para apartar plata o cambiar una reserva.
class _EditorReserva extends ConsumerStatefulWidget {
  const _EditorReserva({required this.cicloId, this.existente});
  final String cicloId;
  final Reserva? existente;

  @override
  ConsumerState<_EditorReserva> createState() => _EditorReservaState();
}

class _EditorReservaState extends ConsumerState<_EditorReserva> {
  late final _nombre = TextEditingController(text: widget.existente?.nombre ?? '');
  late final _monto = TextEditingController(
    text: widget.existente == null ? '' : centimosATextoEditable(widget.existente!.montoCentimos),
  );
  late DateTime? _fecha = widget.existente?.fecha;
  bool _trabajando = false;
  String? _error;

  @override
  void dispose() {
    _nombre.dispose();
    _monto.dispose();
    super.dispose();
  }

  Future<void> _elegirFecha() async {
    final hoy = ref.read(relojProvider)();
    final elegida = await showDatePicker(
      context: context,
      initialDate: hoy,
      firstDate: hoy,
      lastDate: DateTime(hoy.year, hoy.month + 3, hoy.day),
      helpText: '¿Cuándo lo vas a pagar?',
      cancelText: 'Cancelar',
      confirmText: 'Listo',
    );
    if (elegida != null) setState(() => _fecha = DateTime.utc(elegida.year, elegida.month, elegida.day));
  }

  Future<void> _guardar() async {
    final monto = textoACentimos(_monto.text);
    final error = _nombre.text.trim().isEmpty
        ? 'Escribe para qué es, por ejemplo "Cuarto".'
        : monto == null || monto <= 0
            ? 'Escribe cuánto quieres apartar, mayor que cero.'
            : null;
    setState(() {
      _error = error;
      _trabajando = error == null;
    });
    if (error != null) return;
    await ref.read(accionesCicloProvider).guardarReserva(
          widget.cicloId,
          Reserva(id: widget.existente?.id ?? '', nombre: _nombre.text.trim(), montoCentimos: monto!, fecha: _fecha),
        );
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _eliminar() async {
    final seguro = await confirmarQuitar(
      context,
      titulo: '¿Eliminar "${widget.existente!.nombre}"?',
      texto: 'Esa plata vuelve a contar como libre.',
    );
    if (!seguro) return;
    await ref.read(accionesCicloProvider).eliminarReserva(widget.existente!.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final fecha = _fecha;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.existente == null ? 'Nueva reserva' : 'Editar reserva',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: Espacio.l),
        CampoTexto(
          controlador: _nombre,
          etiqueta: 'Para qué es',
          pista: 'Ejemplo: Cuarto',
          icono: Icons.label_outline,
          maximoCaracteres: 30,
        ),
        const SizedBox(height: Espacio.m),
        CampoMonto(controlador: _monto, etiqueta: 'Cuánto'),
        const SizedBox(height: Espacio.m),
        FilaDeEleccion(
          etiqueta: 'Cuándo lo pagas (opcional)',
          valor: fecha == null ? 'Sin fecha' : _dia(fecha),
          icono: Icons.event_outlined,
          alTocar: _elegirFecha,
        ),
        ErrorDeFormulario(_error),
        const SizedBox(height: Espacio.l),
        BotonPrincipal(
          texto: 'Guardar',
          icono: Icons.check_rounded,
          alPresionar: _trabajando ? null : _guardar,
        ),
        if (widget.existente != null)
          Center(child: TextButton(onPressed: _eliminar, child: const Text('Eliminar'))),
      ],
    );
  }
}
