// Qué hace: BIENVENIDA de primer ingreso, en 5 pasos: nombre, moneda e ingreso, bancos,
//           PIN y huella, y explicación de permisos. Al terminar abre el tutorial.
// Lenguaje: Dart (Flutter).
//
// El nombre, la moneda, los bancos, el PIN y la huella se guardan de verdad. Los
// permisos ya es real: lleva a activar el acceso a notificaciones (Fase 2).
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/tema/app_colores.dart';
import '../../core/tema/app_medidas.dart';
import '../../core/utilidades/formato.dart';
import '../../dominio/modelos.dart';
import '../../dominio/seguridad.dart';
import '../componentes/botones.dart';
import '../componentes/campo_texto.dart';
import '../componentes/chips.dart';
import '../componentes/didacticos.dart';
import '../componentes/planes_widgets.dart';
import '../componentes/tarjeta.dart';
import '../estado/proveedores.dart';
import '../estado/proveedores_ciclo.dart';

const _bancosDisponibles = [
  'Banco de la Nación',
  'Cuenta DNI',
  'BCP',
  'Interbank',
  'BBVA',
  'Scotiabank',
  'Yape',
  'Plin',
];

class OnboardingPantalla extends ConsumerStatefulWidget {
  const OnboardingPantalla({super.key});

  @override
  ConsumerState<OnboardingPantalla> createState() => _OnboardingState();
}

class _OnboardingState extends ConsumerState<OnboardingPantalla> {
  static const _totalPasos = 5;
  final _paginas = PageController();
  int _paso = 0;

  final _nombre = TextEditingController();
  final _ingreso = TextEditingController();
  final _diaPago = TextEditingController();
  final _saldoHoy = TextEditingController();
  final _pin = TextEditingController();
  final _pinRepetido = TextEditingController();
  Moneda _moneda = Moneda.soles;
  final Set<String> _bancos = {'Banco de la Nación', 'Cuenta DNI'};
  bool _huella = false;

  /// Si el celular tiene una huella registrada (se consulta al abrir la bienvenida).
  bool _hayHuella = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    ref.read(servicioBiometriaProvider).hayHuellaRegistrada().then((hay) {
      if (mounted) setState(() => _hayHuella = hay);
    });
  }

  @override
  void dispose() {
    _paginas.dispose();
    _nombre.dispose();
    _ingreso.dispose();
    _diaPago.dispose();
    _saldoHoy.dispose();
    _pin.dispose();
    _pinRepetido.dispose();
    super.dispose();
  }

  /// Revisa el paso actual. Devuelve un mensaje si falta algo, o null si todo está bien.
  String? _validar() {
    switch (_paso) {
      case 0:
        if (_nombre.text.trim().isEmpty) return 'Escribe tu nombre para poder saludarte.';
      case 1:
        final dia = int.tryParse(_diaPago.text);
        if (_diaPago.text.isNotEmpty && (dia == null || dia < 1 || dia > 31)) {
          return 'El día de pago debe ser un número del 1 al 31.';
        }
      case 3:
        if (_pin.text.isNotEmpty || _pinRepetido.text.isNotEmpty) {
          final errorDePin = validarPinNuevo(_pin.text, _pinRepetido.text);
          if (errorDePin != null) return errorDePin;
        }
    }
    return null;
  }

  void _continuar() {
    final error = _validar();
    setState(() => _error = error);
    if (error != null) return;
    FocusScope.of(context).unfocus();
    if (_paso < _totalPasos - 1) {
      _paginas.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    } else {
      _terminar();
    }
  }

  void _atras() {
    setState(() => _error = null);
    _paginas.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
  }

  bool _guardando = false;

  /// Guarda todo en la base de datos cifrada y abre el tutorial.
  Future<void> _terminar() async {
    if (_guardando) return;
    setState(() => _guardando = true);
    final ajustes = ref.read(ajustesProvider.notifier);
    ajustes.cambiarNombre(_nombre.text);
    ajustes.guardarDatosIniciales(
      moneda: _moneda,
      ingresoMensualCentimos: textoACentimos(_ingreso.text),
      diaPago: int.tryParse(_diaPago.text),
      bancos: {..._bancos},
    );
    // Con el día de pago y lo que le queda hoy ya se puede calcular el saldo diario.
    final dia = int.tryParse(_diaPago.text);
    final saldo = textoACentimos(_saldoHoy.text);
    if (dia != null && saldo != null) {
      await ref.read(accionesCicloProvider).empezar(diaEsperado: dia, saldoCentimos: saldo);
    }
    // El PIN se guarda protegido (solo su huella matemática, nunca en texto simple).
    if (_pin.text.isNotEmpty) {
      await ajustes.definirPin(_pin.text);
      if (_huella && _hayHuella) await ajustes.cambiarUsarHuella(true);
    }
    await ajustes.marcarBienvenidaCompletada();
    if (!mounted) return;
    context.go('/tutorial');
  }

  /// "Saltar por ahora": entra a la app sin llenar nada. La bienvenida no vuelve a salir;
  /// el nombre y el PIN se pueden poner después en Ajustes.
  Future<void> _saltar() async {
    await ref.read(ajustesProvider.notifier).marcarBienvenidaCompletada();
    if (!mounted) return;
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final textos = Theme.of(context).textTheme;
    final ultimo = _paso == _totalPasos - 1;

    return Scaffold(
      body: SafeArea(
        child: AnchoMaximo(
          child: Padding(
            padding: const EdgeInsets.all(Espacio.pantalla),
            child: Column(
              children: [
                // Barra de avance + "Paso X de 5"
                Row(
                  children: [
                    if (_paso > 0)
                      IconButton(
                        tooltip: 'Volver al paso anterior',
                        onPressed: _atras,
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: (_paso + 1) / _totalPasos,
                          minHeight: 8,
                          backgroundColor: c.borde,
                          color: c.primarioTexto,
                        ),
                      ),
                    ),
                    const SizedBox(width: Espacio.m),
                    Text('Paso ${_paso + 1} de $_totalPasos', style: textos.bodySmall),
                  ],
                ),
                Expanded(
                  child: PageView(
                    controller: _paginas,
                    physics: const NeverScrollableScrollPhysics(),
                    onPageChanged: (i) => setState(() => _paso = i),
                    children: [
                      _pasoNombre(context),
                      _pasoMoneda(context),
                      _pasoBancos(context),
                      _pasoSeguridad(context),
                      _pasoPermisos(context),
                    ],
                  ),
                ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Espacio.s),
                    child: Row(
                      children: [
                        Icon(Icons.error_outline, color: c.gastoTexto, size: 20),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(_error!, style: TextStyle(color: c.gastoTexto, fontSize: 14)),
                        ),
                      ],
                    ),
                  ),
                BotonPrincipal(
                  texto: ultimo ? 'Terminar' : 'Continuar',
                  icono: ultimo ? Icons.check_rounded : Icons.arrow_forward_rounded,
                  alPresionar: _guardando ? null : _continuar,
                ),
                if (_paso == 0)
                  TextButton(
                    onPressed: _saltar,
                    child: const Text('Saltar por ahora'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _marco(BuildContext context, {required IconData icono, required String titulo, required String texto, required List<Widget> hijos}) {
    final textos = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: Espacio.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: Ilustracion(icono: icono, tamano: 110)),
          const SizedBox(height: Espacio.l),
          Text(titulo, style: textos.headlineSmall),
          const SizedBox(height: Espacio.xs),
          Text(texto, style: textos.bodyMedium?.copyWith(color: context.colores.textoSecundario)),
          const SizedBox(height: Espacio.xl),
          ...hijos,
        ],
      ),
    );
  }

  Widget _pasoNombre(BuildContext context) => _marco(
        context,
        icono: Icons.waving_hand_outlined,
        titulo: '¡Bienvenido a YupanaPay!',
        texto: 'Te ayudaremos a ordenar tu dinero paso a paso. Primero, ¿cómo te llamas?',
        hijos: [
          CampoTexto(
            controlador: _nombre,
            etiqueta: '¿Cómo te llamas?',
            pista: 'Escribe tu nombre',
            icono: Icons.person_outline,
            maximoCaracteres: 30,
            accionTeclado: TextInputAction.done,
          ),
          const SizedBox(height: Espacio.s),
          Text('Tu nombre se guarda solo en este celular.', style: Theme.of(context).textTheme.bodySmall),
        ],
      );

  Widget _pasoMoneda(BuildContext context) => _marco(
        context,
        icono: Icons.payments_outlined,
        titulo: 'Tu moneda y tus ingresos',
        texto: 'Elige la moneda que más usas. Lo demás es opcional y nos ayuda a darte mejores consejos.',
        hijos: [
          Wrap(
            spacing: Espacio.s,
            children: [
              ChipSeleccion(
                texto: 'Soles (S/)',
                seleccionado: _moneda == Moneda.soles,
                alTocar: () => setState(() => _moneda = Moneda.soles),
              ),
              ChipSeleccion(
                texto: r'Dólares (US$)',
                seleccionado: _moneda == Moneda.dolares,
                alTocar: () => setState(() => _moneda = Moneda.dolares),
              ),
            ],
          ),
          const SizedBox(height: Espacio.l),
          CampoTexto(
            controlador: _ingreso,
            etiqueta: 'Ingreso mensual aproximado (opcional)',
            pista: 'Ejemplo: 1500',
            icono: Icons.account_balance_wallet_outlined,
            teclado: const TextInputType.numberWithOptions(decimal: true),
            formatos: [FilteringTextInputFormatter.allow(RegExp(r'^\d{0,7}([.,]\d{0,2})?'))],
          ),
          const SizedBox(height: Espacio.m),
          CampoTexto(
            controlador: _diaPago,
            etiqueta: 'Día del mes en que te pagan (opcional)',
            pista: 'Un número del 1 al 31',
            icono: Icons.event_outlined,
            teclado: TextInputType.number,
            formatos: [FilteringTextInputFormatter.digitsOnly],
            maximoCaracteres: 2,
          ),
          const SizedBox(height: Espacio.m),
          CampoMonto(controlador: _saldoHoy, etiqueta: 'Cuánto te queda hoy, opcional'),
          const SizedBox(height: Espacio.s),
          Text(
            'Con tu día de pago y lo que te queda, Inicio te dirá cuánto puedes gastar cada día '
            'hasta el próximo depósito.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      );

  Widget _pasoBancos(BuildContext context) => _marco(
        context,
        icono: Icons.account_balance_outlined,
        titulo: '¿Qué bancos o billeteras usas?',
        texto: 'Toca los que uses. Ya marcamos Banco de la Nación y Cuenta DNI; puedes cambiarlos después.',
        hijos: [
          Wrap(
            spacing: Espacio.s,
            runSpacing: Espacio.s,
            children: [
              for (final banco in _bancosDisponibles)
                ChipSeleccion(
                  texto: banco,
                  seleccionado: _bancos.contains(banco),
                  alTocar: () => setState(() {
                    if (!_bancos.remove(banco)) _bancos.add(banco);
                  }),
                ),
            ],
          ),
        ],
      );

  Widget _pasoSeguridad(BuildContext context) => _marco(
        context,
        icono: Icons.lock_outline,
        titulo: 'Protege tu app',
        texto: 'Crea un PIN para que solo tú puedas abrir YupanaPay. Si prefieres, déjalo vacío y hazlo después.',
        hijos: [
          CampoTexto(
            controlador: _pin,
            etiqueta: 'Crea tu PIN (6 números)',
            icono: Icons.pin_outlined,
            oculto: true,
            teclado: TextInputType.number,
            formatos: [FilteringTextInputFormatter.digitsOnly],
            maximoCaracteres: 6,
          ),
          const SizedBox(height: Espacio.m),
          CampoTexto(
            controlador: _pinRepetido,
            etiqueta: 'Repite tu PIN',
            icono: Icons.pin_outlined,
            oculto: true,
            teclado: TextInputType.number,
            formatos: [FilteringTextInputFormatter.digitsOnly],
            maximoCaracteres: 6,
          ),
          const SizedBox(height: Espacio.s),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _huella && _hayHuella,
            onChanged: _hayHuella ? (valor) => setState(() => _huella = valor) : null,
            secondary: const Icon(Icons.fingerprint),
            title: const Text('Entrar también con mi huella'),
            subtitle: Text(
              _hayHuella
                  ? 'Solo se activa si creas un PIN'
                  : 'Tu celular no tiene una huella registrada. Podrás activarla después en Ajustes',
            ),
          ),
          const _NotaMuestra('Si olvidas tu PIN, podrás quitarlo confirmando que eres tú con el bloqueo de tu celular.'),
        ],
      );

  Widget _pasoPermisos(BuildContext context) {
    final c = context.colores;
    final textos = Theme.of(context).textTheme;
    final permisoDado = ref.watch(permisoDeAvisosProvider).asData?.value ?? false;
    return _marco(
      context,
      icono: Icons.verified_user_outlined,
      titulo: 'Que la app anote sola',
      texto: 'YupanaPay puede anotar tus ingresos y gastos sin que escribas nada. Es opcional: '
          'si prefieres anotar todo tú, sigue adelante y actívalo cuando quieras en Ajustes.',
      hijos: [
        Tarjeta(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.notifications_outlined, color: c.primarioTexto),
                  const SizedBox(width: Espacio.s),
                  Expanded(child: Text('Avisos de Yape y del Banco de la Nación', style: textos.titleSmall)),
                ],
              ),
              const SizedBox(height: Espacio.xs),
              Text(
                'Cuando te llega un Yape o un SMS del banco, la app lo anota. Para eso Android pide '
                'el permiso "acceso a notificaciones". La app solo se queda con los avisos de Yape y '
                'del banco: tus chats, correos y otros mensajes se descartan al instante.',
                style: textos.bodySmall,
              ),
              const SizedBox(height: Espacio.m),
              if (permisoDado)
                Row(
                  children: [
                    Icon(Icons.check_circle_outline, color: c.ingresoTexto),
                    const SizedBox(width: Espacio.s),
                    Expanded(child: Text('Activado', style: textos.titleSmall)),
                  ],
                )
              else
                BotonSecundario(
                  texto: 'Activar ahora',
                  icono: Icons.open_in_new_rounded,
                  alPresionar: () => ref.read(puenteAvisosProvider).abrirAjustesDelPermiso(),
                ),
              if (!permisoDado) ...[
                const SizedBox(height: Espacio.s),
                Text(
                  'Se abrirán los ajustes del celular: busca "YupanaPay" y enciende el interruptor.',
                  style: textos.bodySmall,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: Espacio.m),
        Tarjeta(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.mail_outline, color: c.primarioTexto),
                  const SizedBox(width: Espacio.s),
                  Expanded(child: Text('Pagos que haces con Yape (por correo)', style: textos.titleSmall)),
                ],
              ),
              const SizedBox(height: Espacio.xs),
              Text(
                'Yape no avisa en el celular cuando tú pagas: solo manda un correo. Si quieres que '
                'la app también anote esos pagos, conecta tu Gmail después, en Ajustes > Correo. '
                'Toma unos minutos y ahí se explica paso a paso.',
                style: textos.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(height: Espacio.m),
        const _NotaMuestra('La app no puede ver los SMS que ya tienes ni tus contactos, y nada sale de tu celular.'),
      ],
    );
  }
}

/// Nota amarilla que aclara qué parte es solo de muestra en la Fase 0.
class _NotaMuestra extends StatelessWidget {
  const _NotaMuestra(this.texto);
  final String texto;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    return Container(
      padding: const EdgeInsets.all(Espacio.m),
      decoration: BoxDecoration(color: c.acento, borderRadius: BorderRadius.circular(Radios.campo)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: c.sobreAcento),
          const SizedBox(width: Espacio.s),
          Expanded(
            child: Text(
              texto,
              style: TextStyle(color: c.sobreAcento, fontSize: 14, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
