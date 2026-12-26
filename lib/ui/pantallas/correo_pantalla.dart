// Qué hace: pantalla "CORREO" (se abre desde Ajustes). Permite conectar una cuenta de Gmail
//           con una "contraseña de aplicación" para que la app lea SOLO los correos de Yape
//           y del Banco de la Nación. Explica qué hace y qué no, muestra si está conectado o
//           si Gmail ya no acepta la contraseña, y deja revisar ahora, reconectar o
//           desconectar.
// Lenguaje: Dart (Flutter).
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/tema/app_colores.dart';
import '../../core/tema/app_medidas.dart';
import '../../core/utilidades/formato.dart';
import '../../datos/cliente_correo.dart';
import '../../datos/puente_avisos.dart';
import '../componentes/avisos.dart';
import '../componentes/botones.dart';
import '../componentes/campo_texto.dart';
import '../componentes/didacticos.dart';
import '../componentes/tarjeta.dart';
import '../estado/proveedores.dart';

/// Explica en simple por qué falló la conexión con el correo.
String explicarFallaDeCorreo(FallaDeCorreo falla) => switch (falla) {
      FallaDeCorreo.claveIncorrecta =>
        'Gmail no aceptó el correo o la contraseña. Revisa que sea una "contraseña de '
            'aplicación" (16 letras), no la contraseña con la que entras a Gmail.',
      FallaDeCorreo.sinConexion => 'No se pudo llegar a Gmail. Revisa tu internet e inténtalo otra vez.',
      FallaDeCorreo.otro => 'No se pudo leer el correo. Inténtalo otra vez en un momento.',
    };

class CorreoPantalla extends ConsumerStatefulWidget {
  const CorreoPantalla({super.key});

  @override
  ConsumerState<CorreoPantalla> createState() => _CorreoState();
}

class _CorreoState extends ConsumerState<CorreoPantalla> {
  final _usuario = TextEditingController();
  final _clave = TextEditingController();
  bool _ocupado = false;

  /// True cuando la persona tocó "Reconectar" y se le muestran los campos.
  bool _reconectando = false;
  String? _error;

  @override
  void dispose() {
    _usuario.dispose();
    _clave.dispose();
    super.dispose();
  }

  bool get _puedeConectar =>
      !_ocupado && _usuario.text.trim().contains('@') && _clave.text.replaceAll(' ', '').length >= 8;

  Future<void> _conectar() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _ocupado = true;
      _error = null;
    });
    try {
      await ref.read(accionesAvisosProvider).conectarCorreo(_usuario.text, _clave.text);
      _clave.clear();
      _reconectando = false;
      if (!mounted) return;
      mostrarAviso(context, '¡Correo conectado!', tipo: TipoAviso.exito);
    } on ErrorDeCorreo catch (error) {
      if (mounted) setState(() => _error = explicarFallaDeCorreo(error.falla));
    } catch (_) {
      if (mounted) setState(() => _error = explicarFallaDeCorreo(FallaDeCorreo.otro));
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  Future<void> _revisarAhora() async {
    setState(() {
      _ocupado = true;
      _error = null;
    });
    try {
      final nuevos = await ref.read(accionesAvisosProvider).recogerCorreos(aunqueSeaPronto: true);
      if (!mounted) return;
      final mensaje = switch (nuevos) {
        null => 'No se pudo revisar ahora. Inténtalo en un momento.',
        0 => 'No hay movimientos nuevos en tu correo.',
        1 => 'Se anotó 1 movimiento nuevo. Míralo en Inicio.',
        _ => 'Se anotaron $nuevos movimientos nuevos. Míralos en Inicio.',
      };
      mostrarAviso(context, mensaje, tipo: nuevos == null ? TipoAviso.informacion : TipoAviso.exito);
    } on ErrorDeCorreo catch (error) {
      if (mounted) setState(() => _error = explicarFallaDeCorreo(error.falla));
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  /// Muestra los campos para escribir una contraseña nueva, con el correo ya puesto.
  void _reconectar() => setState(() {
        _usuario.text = ref.read(ajustesProvider).correoUsuario;
        _reconectando = true;
        _error = null;
      });

  Future<void> _desconectar() async {
    await ref.read(accionesAvisosProvider).desconectarCorreo();
    if (!mounted) return;
    setState(() {
      _reconectando = false;
      _error = null;
    });
    mostrarAviso(context, 'Correo desconectado. La contraseña se borró del celular.', tipo: TipoAviso.exito);
  }

  Future<void> _abrir(PaginaDeGoogle pagina) async {
    final abrio = await ref.read(puenteAvisosProvider).abrirPagina(pagina);
    if (abrio || !mounted) return;
    mostrarAviso(context, 'No se pudo abrir el navegador. Entra a myaccount.google.com.');
  }

  Future<void> _pegarClave() async {
    final copiado = (await Clipboard.getData(Clipboard.kTextPlain))?.text?.trim() ?? '';
    if (!mounted) return;
    if (copiado.isEmpty) {
      mostrarAviso(context, 'Primero copia las 16 letras que te dio Google.');
      return;
    }
    setState(() => _clave.text = copiado);
  }

  /// El interruptor para revisar con la app cerrada, y cuándo fue la última revisión.
  Widget _conAppCerrada(Ajustes ajustes) {
    final textos = Theme.of(context).textTheme;
    final revisado = DateTime.fromMillisecondsSinceEpoch(ajustes.correoRevisadoMs);
    // Sin este permiso Android no le dice a la app cuándo se enciende la pantalla ni cuándo
    // llega un correo: queda la revisión de cada 30 minutos.
    final conAcceso = ref.watch(permisoDeAvisosProvider).valueOrNull ?? false;
    final conAhorro = !(ref.watch(sinRestriccionDeBateriaProvider).valueOrNull ?? true);
    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: ajustes.correoConAppCerrada,
            onChanged: ref.read(ajustesProvider.notifier).cambiarCorreoConAppCerrada,
            title: Text('Revisar con la app cerrada', style: textos.titleSmall),
            subtitle: Text('Anota tus pagos aunque no abras la app.', style: textos.bodySmall),
          ),
          const SizedBox(height: Espacio.s),
          Text(
            ajustes.correoRevisadoMs == 0
                ? 'Última revisión: todavía ninguna.'
                : 'Última revisión: ${etiquetaDia(revisado, DateTime.now()).toLowerCase()}, ${horaCorta(revisado)}.',
            style: textos.bodyMedium,
          ),
          _Punto(
            icono: Icons.battery_saver_outlined,
            texto: conAcceso
                ? 'Batería y datos: con la pantalla encendida revisa cada minuto (no con el ahorro de '
                    'batería ni sin internet), y también cuando llega un correo, un Yape o un SMS del banco. Con la '
                    'pantalla apagada, cada 30 minutos o más. Cada revisión dura unos segundos.'
                : 'Batería y datos: revisa cada 30 minutos o más, y cada revisión dura unos segundos. Para '
                    'que revise cada minuto con la pantalla encendida, y apenas llega un correo o un Yape, falta '
                    'el permiso "acceso a notificaciones".',
          ),
          if (!conAcceso)
            TextButton.icon(
              // Lleva a la pantalla que explica qué lee la app con ese permiso, no directo a Android.
              onPressed: () => context.push('/permisos'),
              icon: const Icon(Icons.notifications_active_outlined),
              label: const Text('Ver el permiso'),
            ),
          const _Punto(
            icono: Icons.data_usage_outlined,
            texto: 'Internet: solo trae los correos nuevos de Yape y del banco. Sin conexión, no se despierta.',
          ),
          if (ajustes.correoConAppCerrada) ...[
            const SizedBox(height: Espacio.s),
            Text(
              'En celulares HONOR o Huawei: Ajustes > Batería > Inicio de aplicaciones > YupanaPay, y activa '
              'los tres interruptores. Si deja de anotar después de actualizar la app, reinicia el celular. '
              'Para que la app se entere al instante, en Gmail entra a Ajustes > tu cuenta > Notificaciones '
              'y elige avisar de todos los correos: con "solo prioridad alta", los de Yape no avisan.',
              style: textos.bodySmall,
            ),
          ],
          if (ajustes.correoConAppCerrada && conAhorro) ...[
            const SizedBox(height: Espacio.s),
            Text(
              'Tu celular le aplica ahorro de batería a YupanaPay y puede atrasar la revisión. Si no se '
              'anota nada con la app cerrada, entra a "Batería" y permite que trabaje en segundo plano.',
              style: textos.bodySmall,
            ),
            TextButton.icon(
              onPressed: ref.read(puenteAvisosProvider).abrirAjustesDeLaApp,
              icon: const Icon(Icons.open_in_new_rounded),
              label: const Text('Abrir los ajustes de la app'),
            ),
          ],
        ],
    );
  }

  /// Los pasos y los campos para conectar (o reconectar) una cuenta.
  List<Widget> _formulario() => [
        const TituloSeccion('Conéctalo en 3 pasos'),
        Text(
          'Vas a crear una contraseña aparte, solo para YupanaPay. Es como darle una copia de la llave: '
          'tu contraseña de siempre no se comparte, y puedes anular la copia cuando quieras.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: Espacio.m),
        _Paso(
          numero: 1,
          titulo: 'Activa la verificación en dos pasos',
          texto: 'Google la pide antes de darte la contraseña aparte. Si ya la tienes, pasa al paso 2.',
          boton: 'Abrir verificación',
          alPresionar: () => _abrir(PaginaDeGoogle.verificacionEnDosPasos),
        ),
        _Paso(
          numero: 2,
          titulo: 'Crea la contraseña',
          texto: 'Escribe el nombre "YupanaPay" y toca "Crear". Google te mostrará 16 letras una sola vez: '
              'cópialas antes de cerrar esa página.',
          boton: 'Abrir contraseñas de Google',
          alPresionar: () => _abrir(PaginaDeGoogle.contrasenasDeAplicacion),
        ),
        _Paso(
          numero: 3,
          titulo: 'Vuelve aquí y pégala',
          texto: 'Escribe tu Gmail, toca "Pegar las 16 letras" y después "Conectar".',
          boton: 'Pegar las 16 letras',
          icono: Icons.content_paste_outlined,
          alPresionar: _pegarClave,
        ),
        const SizedBox(height: Espacio.m),
        CampoTexto(
          controlador: _usuario,
          etiqueta: 'Tu correo de Gmail',
          pista: 'tucorreo@gmail.com',
          icono: Icons.alternate_email,
          teclado: TextInputType.emailAddress,
          alCambiar: (_) => setState(() {}),
        ),
        const SizedBox(height: Espacio.m),
        CampoTexto(
          controlador: _clave,
          etiqueta: 'Contraseña de aplicación',
          pista: '16 letras, como abcd efgh ijkl mnop',
          icono: Icons.key_outlined,
          oculto: true,
          alCambiar: (_) => setState(() {}),
        ),
        const SizedBox(height: Espacio.l),
        BotonPrincipal(
          texto: _ocupado ? 'Conectando…' : 'Conectar',
          icono: Icons.link_rounded,
          alPresionar: _puedeConectar ? _conectar : null,
        ),
        const DatoDidactico(
          'No escribas aquí la contraseña con la que entras a Gmail: no va a funcionar. '
          'Tiene que ser la "contraseña de aplicación" que crea Google. Si Google dice que esa opción no '
          'está disponible, revisa el paso 1. Las cuentas de una universidad o empresa pueden no permitirla.',
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final textos = Theme.of(context).textTheme;
    final ajustes = ref.watch(ajustesProvider);
    final conectado = ajustes.tieneCorreo;
    final rechazada = conectado && ajustes.correoClaveRechazada;
    final (icono, color, titulo) = rechazada
        ? (Icons.error_outline, c.gastoTexto, 'Gmail ya no acepta la contraseña')
        : conectado
            ? (Icons.mark_email_read_outlined, c.ingresoTexto, 'Conectado')
            : (Icons.mail_outline, c.textoSecundario, 'Sin conectar');

    return Scaffold(
      appBar: AppBar(
        backgroundColor: c.fondo,
        foregroundColor: c.texto,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text('Correo', style: textos.titleLarge),
      ),
      body: SafeArea(
        child: AnchoMaximo(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(Espacio.pantalla, Espacio.s, Espacio.pantalla, Espacio.xxl),
            children: [
              Tarjeta(
                child: Row(
                  children: [
                    Icon(icono, color: color, size: 32),
                    const SizedBox(width: Espacio.m),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(titulo, style: textos.titleMedium),
                          Text(
                            conectado ? ajustes.correoUsuario : 'La app no lee ningún correo.',
                            style: textos.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: Espacio.m),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.error_outline, color: c.gastoTexto),
                    const SizedBox(width: Espacio.s),
                    Expanded(child: Text(_error!, style: TextStyle(color: c.gastoTexto, fontSize: 15))),
                  ],
                ),
              ],
              if (rechazada) ...[
                const SizedBox(height: Espacio.m),
                Text(
                  'Suele pasar al borrar la contraseña de aplicación o al cambiar la de tu cuenta '
                  'de Google. Lo que ya está anotado sigue en tu celular. Si reconectas esta misma '
                  'cuenta, la app también anota lo que llegó mientras tanto.',
                  style: textos.bodyMedium,
                ),
                const SizedBox(height: Espacio.l),
                if (_reconectando)
                  ..._formulario()
                else
                  BotonPrincipal(
                    texto: 'Reconectar',
                    icono: Icons.link_rounded,
                    alPresionar: _ocupado ? null : _reconectar,
                  ),
              ],
              if (conectado && !rechazada) ...[
                const SizedBox(height: Espacio.m),
                _conAppCerrada(ajustes),
              ],
              const TituloSeccion('¿Para qué sirve?'),
              Text(
                'Yape no manda notificación cuando TÚ pagas: solo envía un correo. Si conectas tu '
                'Gmail, la app anota solos esos pagos, y completa las transferencias del Banco de '
                'la Nación con el nombre de a quién le enviaste.',
                style: textos.bodyMedium,
              ),
              if (!conectado) ..._formulario(),
              const TituloSeccion('¿Qué hace la app con tu correo?'),
              const _Punto(
                icono: Icons.check_rounded,
                texto: 'Solo busca los correos de Yape (notificaciones@yape.pe) y del Banco de la '
                    'Nación (BancaMovil_BN@bn.com.pe). Los demás no los trae ni los abre.',
              ),
              const _Punto(
                icono: Icons.visibility_outlined,
                texto: 'Solo lee. No borra, no mueve, no envía nada y no marca correos como leídos.',
              ),
              const _Punto(
                icono: Icons.schedule_outlined,
                texto: 'Solo cuenta los correos que lleguen desde que lo conectas. Los anteriores '
                    'no se anotan.',
              ),
              const _Punto(
                icono: Icons.wifi_outlined,
                texto: 'Para esto la app usa internet, y solo para esto. Tus movimientos siguen '
                    'guardados únicamente en tu celular.',
              ),
              const _Punto(
                icono: Icons.key_outlined,
                texto: 'La contraseña se guarda cifrada en tu celular. Ojo: una contraseña de '
                    'aplicación da acceso a todo tu correo, por eso créala solo para YupanaPay y '
                    'bórrala desde tu cuenta de Google si dejas de usar la app.',
              ),
              if (conectado) ...[
                const SizedBox(height: Espacio.l),
                BotonPrincipal(
                  texto: _ocupado ? 'Revisando…' : 'Revisar el correo ahora',
                  icono: Icons.refresh_rounded,
                  alPresionar: _ocupado ? null : _revisarAhora,
                ),
                const SizedBox(height: Espacio.m),
                BotonSecundario(
                  texto: 'Desconectar',
                  icono: Icons.link_off_rounded,
                  alPresionar: _ocupado ? null : _desconectar,
                ),
                DatoDidactico(
                  rechazada
                      ? 'Mientras Gmail no acepte la contraseña, la app no revisa tu correo sola. '
                          'Puedes reconectar o tocar "Revisar el correo ahora" para probar otra vez.'
                      : 'La app también revisa tu correo cada vez que la abres o vuelves a ella.',
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Punto extends StatelessWidget {
  const _Punto({required this.icono, required this.texto});
  final IconData icono;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Espacio.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, color: context.colores.primarioTexto, size: 22),
          const SizedBox(width: Espacio.m),
          Expanded(child: Text(texto, style: Theme.of(context).textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

/// Un paso numerado con su explicación y el botón que lo hace.
class _Paso extends StatelessWidget {
  const _Paso({
    required this.numero,
    required this.titulo,
    required this.texto,
    required this.boton,
    required this.alPresionar,
    this.icono = Icons.open_in_new_rounded,
  });
  final int numero;
  final String titulo;
  final String texto;
  final String boton;
  final IconData icono;
  final VoidCallback alPresionar;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Espacio.s),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$numero. $titulo', style: textos.titleSmall),
          const SizedBox(height: Espacio.xs),
          Text(texto, style: textos.bodyMedium),
          const SizedBox(height: Espacio.s),
          BotonSecundario(texto: boton, icono: icono, alPresionar: alPresionar),
        ],
      ),
    );
  }
}
