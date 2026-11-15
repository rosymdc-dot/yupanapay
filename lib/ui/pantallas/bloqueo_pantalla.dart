// Qué hace: BLOQUEO con PIN. Si la persona creó un PIN, esta pantalla tapa toda la app
//           al abrirla (y al volver después de un rato) hasta que escriba el PIN correcto
//           o ponga su huella. Si olvidó el PIN, puede quitarlo demostrando que es el
//           dueño del celular (con el bloqueo del propio teléfono).
// Lenguaje: Dart (Flutter + Riverpod).
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/tema/app_colores.dart';
import '../../core/tema/app_medidas.dart';
import '../../dominio/seguridad.dart';
import '../estado/proveedores.dart';

/// Tiempo fuera de la app después del cual se vuelve a pedir el PIN.
const _tiempoParaBloquear = Duration(minutes: 1);

/// Intentos fallidos seguidos antes de hacer esperar, y cuánto se espera.
const _intentosAntesDeEsperar = 5;
const _esperaTrasFallos = Duration(seconds: 30);

/// Envuelve toda la app. Muestra [child] solo cuando no hay PIN o ya se escribió bien.
class PuertaDeBloqueo extends ConsumerStatefulWidget {
  const PuertaDeBloqueo({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<PuertaDeBloqueo> createState() => _PuertaDeBloqueoState();
}

class _PuertaDeBloqueoState extends ConsumerState<PuertaDeBloqueo> with WidgetsBindingObserver {
  bool _desbloqueada = false;
  DateTime? _salioDeLaApp;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _salioDeLaApp ??= DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      final salio = _salioDeLaApp;
      _salioDeLaApp = null;
      if (salio != null && DateTime.now().difference(salio) >= _tiempoParaBloquear) {
        setState(() => _desbloqueada = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Si el PIN se acaba de crear en esta misma sesión, no se pide de inmediato.
    ref.listen(ajustesProvider.select((a) => a.tienePin), (antes, ahora) {
      if (antes == false && ahora) setState(() => _desbloqueada = true);
    });
    final tienePin = ref.watch(ajustesProvider.select((a) => a.tienePin));
    final bloqueada = tienePin && !_desbloqueada;

    return Stack(
      children: [
        // La app sigue "viva" debajo, pero no se ve ni se puede tocar mientras está bloqueada.
        Offstage(offstage: bloqueada, child: widget.child),
        if (bloqueada)
          BloqueoPantalla(alDesbloquear: () => setState(() => _desbloqueada = true)),
      ],
    );
  }
}

/// La pantalla que pide el PIN, con su propio teclado de números.
class BloqueoPantalla extends ConsumerStatefulWidget {
  const BloqueoPantalla({super.key, required this.alDesbloquear});
  final VoidCallback alDesbloquear;

  @override
  ConsumerState<BloqueoPantalla> createState() => _BloqueoState();
}

class _BloqueoState extends ConsumerState<BloqueoPantalla> {
  String _pin = '';
  String? _error;
  bool _comprobando = false;
  bool _mostrarAyuda = false;
  int _fallos = 0;
  int _segundosDeEspera = 0;
  Timer? _reloj;

  /// Si el celular tiene bloqueo de pantalla (para ofrecer "olvidé mi PIN"). Null = aún no se sabe.
  bool? _hayBloqueoDelCelular;

  @override
  void initState() {
    super.initState();
    // Si la persona eligió entrar con huella, se la pide apenas aparece esta pantalla.
    if (ref.read(ajustesProvider).usarHuella) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _entrarConHuella());
    }
  }

  @override
  void dispose() {
    _reloj?.cancel();
    super.dispose();
  }

  Future<void> _entrarConHuella() async {
    if (_comprobando || !mounted) return;
    setState(() => _comprobando = true);
    final servicio = ref.read(servicioBiometriaProvider);
    final correcto = await servicio.pedirHuella('Pon tu huella para entrar a YupanaPay');
    if (!mounted) return;
    if (correcto) {
      widget.alDesbloquear();
    } else {
      setState(() => _comprobando = false);
    }
  }

  Future<void> _alternarAyuda() async {
    setState(() => _mostrarAyuda = !_mostrarAyuda);
    if (_mostrarAyuda && _hayBloqueoDelCelular == null) {
      final hay = await ref.read(servicioBiometriaProvider).hayBloqueoDelCelular();
      if (mounted) setState(() => _hayBloqueoDelCelular = hay);
    }
  }

  /// "Olvidé mi PIN": si la persona demuestra que es la dueña del celular, se quita el PIN.
  Future<void> _quitarPinOlvidado() async {
    if (_comprobando) return;
    setState(() => _comprobando = true);
    final servicio = ref.read(servicioBiometriaProvider);
    final correcto = await servicio.pedirBloqueoDelCelular(
      'Confirma que eres tú para quitar el PIN de YupanaPay',
    );
    if (!mounted) return;
    if (correcto) {
      // Al quitar el PIN, la puerta de bloqueo se abre sola.
      await ref.read(ajustesProvider.notifier).quitarPin();
    } else {
      setState(() => _comprobando = false);
    }
  }

  bool get _enEspera => _segundosDeEspera > 0;

  void _tocarNumero(String numero) {
    if (_comprobando || _enEspera || _pin.length >= pinMaximo) return;
    setState(() {
      _pin += numero;
      _error = null;
    });
  }

  void _borrar() {
    if (_comprobando || _pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  Future<void> _entrar() async {
    if (_comprobando || _enEspera || _pin.length < pinMinimo) return;
    setState(() => _comprobando = true);
    final correcto = await ref.read(ajustesProvider.notifier).verificarPin(_pin);
    if (!mounted) return;
    if (correcto) {
      widget.alDesbloquear();
      return;
    }
    _fallos++;
    setState(() {
      _comprobando = false;
      _pin = '';
      _error = 'Ese no es tu PIN. Inténtalo otra vez.';
    });
    if (_fallos % _intentosAntesDeEsperar == 0) _empezarEspera();
  }

  void _empezarEspera() {
    setState(() => _segundosDeEspera = _esperaTrasFallos.inSeconds);
    _reloj?.cancel();
    _reloj = Timer.periodic(const Duration(seconds: 1), (reloj) {
      if (!mounted) return reloj.cancel();
      setState(() => _segundosDeEspera--);
      if (_segundosDeEspera <= 0) reloj.cancel();
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final textos = Theme.of(context).textTheme;
    final nombre = ref.watch(ajustesProvider.select((a) => a.nombre));
    final usarHuella = ref.watch(ajustesProvider.select((a) => a.usarHuella));

    final String mensaje;
    if (_enEspera) {
      mensaje = 'Demasiados intentos. Espera $_segundosDeEspera segundos.';
    } else {
      mensaje = _error ?? (usarHuella ? 'Pon tu huella o escribe tu PIN' : 'Escribe tu PIN para entrar');
    }

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Espacio.pantalla),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.lock_outline, size: 48, color: c.primarioTexto),
                  const SizedBox(height: Espacio.m),
                  Text(
                    nombre.isEmpty ? '¡Hola!' : '¡Hola, $nombre!',
                    style: textos.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: Espacio.s),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      mensaje,
                      style: textos.bodyLarge?.copyWith(
                        color: (_error != null || _enEspera) ? c.gastoTexto : c.textoSecundario,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: Espacio.xl),
                  // Puntitos: uno por cada número escrito (nunca se muestran los números).
                  Semantics(
                    label: 'Has escrito ${_pin.length} de hasta $pinMaximo números',
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < pinMaximo; i++)
                          Container(
                            width: 16,
                            height: 16,
                            margin: const EdgeInsets.symmetric(horizontal: 6),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: i < _pin.length ? c.primarioTexto : Colors.transparent,
                              border: Border.all(color: c.primarioTexto, width: 2),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Espacio.xl),
                  for (final fila in const [
                    ['1', '2', '3'],
                    ['4', '5', '6'],
                    ['7', '8', '9'],
                  ])
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [for (final n in fila) _Tecla(texto: n, alTocar: () => _tocarNumero(n))],
                    ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _Tecla(icono: Icons.backspace_outlined, etiqueta: 'Borrar', alTocar: _borrar),
                      _Tecla(texto: '0', alTocar: () => _tocarNumero('0')),
                      _Tecla(
                        icono: Icons.check_rounded,
                        etiqueta: 'Entrar',
                        destacada: true,
                        alTocar: (_pin.length >= pinMinimo && !_enEspera && !_comprobando) ? _entrar : null,
                      ),
                    ],
                  ),
                  const SizedBox(height: Espacio.m),
                  if (usarHuella)
                    TextButton.icon(
                      onPressed: _comprobando ? null : _entrarConHuella,
                      icon: const Icon(Icons.fingerprint),
                      label: const Text('Entrar con mi huella'),
                    ),
                  TextButton(
                    onPressed: _alternarAyuda,
                    child: const Text('¿Olvidaste tu PIN?'),
                  ),
                  if (_mostrarAyuda && _hayBloqueoDelCelular == true) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: Espacio.xs),
                      child: Text(
                        'Por seguridad, el PIN no se puede ver. Pero puedes quitarlo si confirmas que '
                        'eres tú con el bloqueo de tu celular (tu huella, patrón o clave del teléfono). '
                        'Tus movimientos no se borran. Luego crea un PIN nuevo en Ajustes > PIN.',
                        style: textos.bodyMedium?.copyWith(color: c.textoSecundario),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: _comprobando ? null : _quitarPinOlvidado,
                      icon: const Icon(Icons.lock_reset_outlined),
                      label: const Text('Quitar el PIN con el bloqueo de mi celular'),
                    ),
                  ],
                  if (_mostrarAyuda && _hayBloqueoDelCelular == false)
                    Padding(
                      padding: const EdgeInsets.only(top: Espacio.xs),
                      child: Text(
                        'Por seguridad, el PIN no se puede ver ni recuperar, y tu celular no tiene un '
                        'bloqueo de pantalla con el que confirmar que eres tú. La única salida es borrar '
                        'los datos de la app desde los Ajustes del celular (Aplicaciones > YupanaPay > '
                        'Almacenamiento), y eso borra tus movimientos.',
                        style: textos.bodyMedium?.copyWith(color: c.textoSecundario),
                        textAlign: TextAlign.center,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Un botón redondo del teclado de números.
class _Tecla extends StatelessWidget {
  const _Tecla({this.texto, this.icono, this.etiqueta, required this.alTocar, this.destacada = false});

  final String? texto;
  final IconData? icono;
  final String? etiqueta;
  final VoidCallback? alTocar;
  final bool destacada;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final textos = Theme.of(context).textTheme;
    final apagada = alTocar == null;
    final colorFondo = destacada ? (apagada ? c.borde : c.primario) : Colors.transparent;
    final colorContenido = destacada ? (apagada ? c.textoSecundario : c.sobrePrimario) : c.texto;

    return Padding(
      padding: const EdgeInsets.all(6),
      child: Semantics(
        button: true,
        enabled: !apagada,
        label: etiqueta ?? texto,
        excludeSemantics: true,
        child: Material(
          color: colorFondo,
          shape: CircleBorder(side: destacada ? BorderSide.none : BorderSide(color: c.borde, width: 1.5)),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: alTocar,
            child: SizedBox(
              width: 72,
              height: 72,
              child: Center(
                child: texto != null
                    ? Text(texto!, style: textos.headlineSmall?.copyWith(color: colorContenido))
                    : Icon(icono, color: colorContenido, size: 28),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
