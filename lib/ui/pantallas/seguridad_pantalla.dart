// Qué hace: pantalla de SEGURIDAD (se abre desde Ajustes). Permite crear un PIN,
//           cambiarlo o quitarlo. Para cambiarlo o quitarlo hay que escribir el actual.
// Lenguaje: Dart (Flutter + Riverpod).
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/tema/app_colores.dart';
import '../../core/tema/app_medidas.dart';
import '../../dominio/seguridad.dart';
import '../componentes/avisos.dart';
import '../componentes/botones.dart';
import '../componentes/campo_texto.dart';
import '../componentes/didacticos.dart';
import '../componentes/tarjeta.dart';
import '../estado/proveedores.dart';

class SeguridadPantalla extends ConsumerStatefulWidget {
  const SeguridadPantalla({super.key});

  @override
  ConsumerState<SeguridadPantalla> createState() => _SeguridadState();
}

class _SeguridadState extends ConsumerState<SeguridadPantalla> {
  final _actual = TextEditingController();
  final _nuevo = TextEditingController();
  final _repetido = TextEditingController();
  String? _errorActual;
  String? _errorNuevo;
  bool _trabajando = false;

  @override
  void dispose() {
    _actual.dispose();
    _nuevo.dispose();
    _repetido.dispose();
    super.dispose();
  }

  void _limpiar() {
    _actual.clear();
    _nuevo.clear();
    _repetido.clear();
  }

  /// Comprueba el PIN actual (si lo hay). Devuelve true si se puede seguir.
  Future<bool> _actualCorrecto() async {
    final ajustes = ref.read(ajustesProvider);
    if (!ajustes.tienePin) return true;
    final correcto = await ref.read(ajustesProvider.notifier).verificarPin(_actual.text);
    if (!correcto && mounted) {
      setState(() => _errorActual = 'Ese no es tu PIN actual. Revísalo e inténtalo otra vez.');
    }
    return correcto;
  }

  Future<void> _guardar() async {
    final error = validarPinNuevo(_nuevo.text, _repetido.text);
    setState(() {
      _errorActual = null;
      _errorNuevo = error;
    });
    if (error != null) return;

    FocusScope.of(context).unfocus();
    setState(() => _trabajando = true);
    final teniaPin = ref.read(ajustesProvider).tienePin;
    if (await _actualCorrecto()) {
      await ref.read(ajustesProvider.notifier).definirPin(_nuevo.text);
      if (!mounted) return;
      _limpiar();
      mostrarAviso(
        context,
        teniaPin ? '¡Listo! Tu PIN cambió.' : '¡Listo! Desde ahora la app pedirá tu PIN al abrir.',
        tipo: TipoAviso.exito,
      );
    }
    if (mounted) setState(() => _trabajando = false);
  }

  Future<void> _quitar() async {
    setState(() {
      _errorActual = null;
      _errorNuevo = null;
    });
    FocusScope.of(context).unfocus();
    setState(() => _trabajando = true);
    if (await _actualCorrecto()) {
      await ref.read(ajustesProvider.notifier).quitarPin();
      if (!mounted) return;
      _limpiar();
      mostrarAviso(context, 'PIN quitado. La app ya no lo pedirá al abrir.', tipo: TipoAviso.exito);
    }
    if (mounted) setState(() => _trabajando = false);
  }

  CampoTexto _campoPin(TextEditingController controlador, String etiqueta, {String? error}) => CampoTexto(
        controlador: controlador,
        etiqueta: etiqueta,
        icono: Icons.pin_outlined,
        oculto: true,
        teclado: TextInputType.number,
        formatos: [FilteringTextInputFormatter.digitsOnly],
        maximoCaracteres: pinMaximo,
        error: error,
      );

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final textos = Theme.of(context).textTheme;
    final tienePin = ref.watch(ajustesProvider.select((a) => a.tienePin));

    return Scaffold(
      appBar: AppBar(title: const Text('PIN')),
      body: SafeArea(
        child: AnchoMaximo(
          child: ListView(
            padding: const EdgeInsets.all(Espacio.pantalla),
            children: [
              Row(
                children: [
                  Icon(
                    tienePin ? Icons.lock_outline : Icons.lock_open_outlined,
                    color: tienePin ? c.ingresoTexto : c.textoSecundario,
                  ),
                  const SizedBox(width: Espacio.s),
                  Expanded(
                    child: Text(
                      tienePin ? 'Tu app está protegida con PIN' : 'Tu app no tiene PIN',
                      style: textos.titleMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Espacio.s),
              Text(
                tienePin
                    ? 'YupanaPay pide tu PIN al abrirla y al volver después de un minuto fuera.'
                    : 'Con un PIN, solo tú podrás abrir YupanaPay aunque alguien más tenga tu celular.',
                style: textos.bodyMedium?.copyWith(color: c.textoSecundario),
              ),
              const SizedBox(height: Espacio.l),
              if (tienePin) ...[
                _campoPin(_actual, 'Tu PIN actual', error: _errorActual),
                const SizedBox(height: Espacio.m),
              ],
              _campoPin(_nuevo, tienePin ? 'PIN nuevo ($pinMinimo a $pinMaximo números)' : 'Crea tu PIN ($pinMinimo a $pinMaximo números)'),
              const SizedBox(height: Espacio.m),
              _campoPin(_repetido, tienePin ? 'Repite el PIN nuevo' : 'Repite tu PIN', error: _errorNuevo),
              const SizedBox(height: Espacio.l),
              BotonPrincipal(
                texto: tienePin ? 'Cambiar PIN' : 'Crear PIN',
                icono: Icons.check_rounded,
                alPresionar: _trabajando ? null : _guardar,
              ),
              if (tienePin) ...[
                const SizedBox(height: Espacio.s),
                BotonSecundario(
                  texto: 'Quitar PIN',
                  icono: Icons.lock_open_outlined,
                  alPresionar: _trabajando ? null : _quitar,
                ),
              ],
              const SizedBox(height: Espacio.l),
              const DatoDidactico(
                'Anota tu PIN en un lugar seguro. Por seguridad no se puede ver ni recuperar: '
                'si lo olvidas, habría que borrar los datos de la app.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
