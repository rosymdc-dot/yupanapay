// Qué hace: pantalla de SEGURIDAD (se abre desde Ajustes). Permite crear un PIN,
//           cambiarlo o quitarlo (pide el actual) y elegir si también se entra con huella.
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

  /// Si el celular tiene una huella registrada. Null = aún no se sabe.
  bool? _hayHuella;

  @override
  void initState() {
    super.initState();
    ref.read(servicioBiometriaProvider).hayHuellaRegistrada().then((hay) {
      if (mounted) setState(() => _hayHuella = hay);
    });
  }

  /// Activa o desactiva la entrada con huella. Para activarla hay que poner la huella.
  Future<void> _cambiarHuella(bool activar) async {
    final ajustes = ref.read(ajustesProvider.notifier);
    if (activar) {
      final correcto = await ref
          .read(servicioBiometriaProvider)
          .pedirHuella('Pon tu huella para activar la entrada con huella');
      if (!mounted) return;
      if (!correcto) {
        mostrarAviso(context, 'No se pudo comprobar tu huella. Inténtalo otra vez.', tipo: TipoAviso.error);
        return;
      }
    }
    await ajustes.cambiarUsarHuella(activar);
    if (!mounted) return;
    mostrarAviso(
      context,
      activar ? '¡Listo! Ahora también puedes entrar con tu huella.' : 'Entrada con huella desactivada.',
      tipo: TipoAviso.exito,
    );
  }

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
    final usarHuella = ref.watch(ajustesProvider.select((a) => a.usarHuella));
    final ocultarCapturas = ref.watch(ajustesProvider.select((a) => a.ocultarCapturas));

    return Scaffold(
      appBar: AppBar(title: const Text('PIN y huella')),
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
              _campoPin(_nuevo, tienePin ? 'PIN nuevo ($pinLargo números)' : 'Crea tu PIN ($pinLargo números)'),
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
              if (tienePin) ...[
                const SizedBox(height: Espacio.l),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: usarHuella && _hayHuella == true,
                  onChanged: (_hayHuella == true && !_trabajando) ? _cambiarHuella : null,
                  secondary: const Icon(Icons.fingerprint),
                  title: const Text('Entrar también con mi huella'),
                  subtitle: Text(
                    switch (_hayHuella) {
                      null => 'Revisando tu celular...',
                      true => 'Más rápido que escribir el PIN. El PIN sigue funcionando',
                      false => 'Tu celular no tiene una huella registrada. Regístrala en los Ajustes del celular',
                    },
                  ),
                ),
              ],
              const SizedBox(height: Espacio.l),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: ocultarCapturas,
                onChanged: _trabajando
                    ? null
                    : (activo) => ref.read(ajustesProvider.notifier).cambiarOcultarCapturas(activo),
                secondary: const Icon(Icons.visibility_off_outlined),
                title: const Text('Ocultar la app en capturas'),
                subtitle: const Text(
                  'Nadie podrá hacer capturas de pantalla de YupanaPay (tú tampoco) y no se verá '
                  'tu dinero en la lista de apps abiertas',
                ),
              ),
              const SizedBox(height: Espacio.l),
              const DatoDidactico(
                'Si olvidas tu PIN, podrás quitarlo desde la pantalla de bloqueo confirmando que eres tú '
                'con el bloqueo de tu celular (huella, patrón o clave del teléfono).',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
