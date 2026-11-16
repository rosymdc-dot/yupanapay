// Qué hace: BLOQUEO con PIN. Si la persona creó un PIN, esta pantalla tapa toda la app
//           al abrirla (y al volver después de un rato) hasta que escriba el PIN correcto
//           o ponga su huella. Si olvidó el PIN, puede quitarlo demostrando que es el
//           dueño del celular (con el bloqueo del propio teléfono). Tras varios intentos
//           fallidos hace esperar, cada vez más, y esa cuenta no se pierde al cerrar la app.
//           Si el PIN es de los antiguos (4 o 5 números), al entrar pide crear uno de 6.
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

/// En qué momento está la pantalla: pidiendo el PIN para entrar, o (si el PIN era de los
/// antiguos, de menos de 6 números) pidiendo crear el nuevo y luego repetirlo.
enum _Paso { entrar, crearNuevo, repetirNuevo }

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
  int _segundosDeEspera = 0;
  Timer? _reloj;
  _Paso _paso = _Paso.entrar;

  /// El PIN nuevo ya escrito una vez, mientras se pide repetirlo.
  String _pinNuevo = '';

  /// Si el celular tiene bloqueo de pantalla (para ofrecer "olvidé mi PIN"). Null = aún no se sabe.
  bool? _hayBloqueoDelCelular;

  @override
  void initState() {
    super.initState();
    // Si quedó una espera pendiente (aunque la app se haya cerrado), continúa.
    _seguirEspera();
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
      await ref.read(ajustesProvider.notifier).olvidarFallosDePin();
      if (!mounted) return;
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
    if (_comprobando || (_enEspera && _paso == _Paso.entrar) || _pin.length >= pinMaximo) return;
    setState(() {
      _pin += numero;
      _error = null;
    });
  }

  void _borrar() {
    if (_comprobando || _pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  /// ¿Ya se puede tocar el botón de aceptar? Para entrar basta el largo de un PIN antiguo;
  /// para crear el nuevo hacen falta exactamente los 6 números.
  bool get _sePuedeAceptar {
    if (_comprobando) return false;
    if (_paso == _Paso.entrar) return !_enEspera && _pin.length >= pinMinimo;
    return _pin.length == pinLargo;
  }

  Future<void> _aceptar() async {
    if (!_sePuedeAceptar) return;
    switch (_paso) {
      case _Paso.entrar:
        await _entrar();
      case _Paso.crearNuevo:
        setState(() {
          _pinNuevo = _pin;
          _pin = '';
          _error = null;
          _paso = _Paso.repetirNuevo;
        });
      case _Paso.repetirNuevo:
        await _guardarPinNuevo();
    }
  }

  Future<void> _entrar() async {
    final ajustes = ref.read(ajustesProvider.notifier);
    // Por si la espera se cumplió en otra pantalla: se vuelve a mirar lo guardado.
    if (esperaRestante(ref.read(ajustesProvider).pinBloqueadoHastaMs, DateTime.now()) > Duration.zero) {
      _seguirEspera();
      return;
    }
    setState(() => _comprobando = true);
    final escrito = _pin;
    final correcto = await ajustes.verificarPin(escrito);
    if (!mounted) return;
    if (correcto) {
      await ajustes.olvidarFallosDePin();
      if (!mounted) return;
      if (escrito.length < pinLargo) {
        // PIN antiguo (4 o 5 números): ya entró, pero antes de seguir crea uno de 6.
        // Si cierra la app aquí, su PIN antiguo sigue sirviendo y se le pedirá otra vez.
        setState(() {
          _comprobando = false;
          _pin = '';
          _error = null;
          _mostrarAyuda = false;
          _paso = _Paso.crearNuevo;
        });
        return;
      }
      widget.alDesbloquear();
      return;
    }
    await ajustes.anotarFalloDePin();
    if (!mounted) return;
    setState(() {
      _comprobando = false;
      _pin = '';
      _error = 'Ese no es tu PIN. Inténtalo otra vez.';
    });
    _seguirEspera();
  }

  Future<void> _guardarPinNuevo() async {
    if (_pin != _pinNuevo) {
      setState(() {
        _pin = '';
        _pinNuevo = '';
        _error = 'Los dos PIN no son iguales. Empecemos otra vez.';
        _paso = _Paso.crearNuevo;
      });
      return;
    }
    setState(() => _comprobando = true);
    await ref.read(ajustesProvider.notifier).definirPin(_pin);
    if (!mounted) return;
    widget.alDesbloquear();
  }

  /// Mira cuánta espera queda según lo guardado y, si queda, la va contando en pantalla.
  /// Se calcula con la hora del celular en cada segundo, no restando de uno en uno, para
  /// que salir y volver a la app no la acorte ni la alargue.
  void _seguirEspera() {
    int queda() =>
        (esperaRestante(ref.read(ajustesProvider).pinBloqueadoHastaMs, DateTime.now()).inMilliseconds / 1000).ceil();
    _reloj?.cancel();
    _segundosDeEspera = queda();
    if (_segundosDeEspera <= 0) return;
    _reloj = Timer.periodic(const Duration(seconds: 1), (reloj) {
      if (!mounted) return reloj.cancel();
      setState(() => _segundosDeEspera = queda());
      if (_segundosDeEspera <= 0) reloj.cancel();
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final textos = Theme.of(context).textTheme;
    final nombre = ref.watch(ajustesProvider.select((a) => a.nombre));
    final usarHuella = ref.watch(ajustesProvider.select((a) => a.usarHuella));

    final creando = _paso != _Paso.entrar;
    final esperando = _enEspera && !creando;
    final String mensaje;
    if (esperando) {
      mensaje = 'Demasiados intentos. Espera ${textoDeEspera(Duration(seconds: _segundosDeEspera))}.';
    } else if (_error != null) {
      mensaje = _error!;
    } else {
      mensaje = switch (_paso) {
        _Paso.entrar => usarHuella ? 'Pon tu huella o escribe tu PIN' : 'Escribe tu PIN para entrar',
        _Paso.crearNuevo => 'Para cuidarte mejor, ahora el PIN tiene $pinLargo números. Escribe tu PIN nuevo.',
        _Paso.repetirNuevo => 'Escribe otra vez tu PIN nuevo para confirmarlo.',
      };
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
                  Icon(creando ? Icons.lock_reset_outlined : Icons.lock_outline, size: 48, color: c.primarioTexto),
                  const SizedBox(height: Espacio.m),
                  Text(
                    creando ? 'Crea tu PIN nuevo' : (nombre.isEmpty ? '¡Hola!' : '¡Hola, $nombre!'),
                    style: textos.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: Espacio.s),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      mensaje,
                      style: textos.bodyLarge?.copyWith(
                        color: (_error != null || esperando) ? c.gastoTexto : c.textoSecundario,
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
                        etiqueta: creando ? 'Continuar' : 'Entrar',
                        destacada: true,
                        alTocar: _sePuedeAceptar ? _aceptar : null,
                      ),
                    ],
                  ),
                  const SizedBox(height: Espacio.m),
                  if (usarHuella && !creando)
                    TextButton.icon(
                      onPressed: _comprobando ? null : _entrarConHuella,
                      icon: const Icon(Icons.fingerprint),
                      label: const Text('Entrar con mi huella'),
                    ),
                  if (!creando)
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
