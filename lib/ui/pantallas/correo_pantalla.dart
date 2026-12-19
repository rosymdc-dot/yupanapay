// Qué hace: pantalla "CORREO" (se abre desde Ajustes). Permite conectar una cuenta de Gmail
//           con una "contraseña de aplicación" para que la app lea SOLO los correos de Yape
//           y del Banco de la Nación. Explica qué hace y qué no, muestra si está conectado o
//           si Gmail ya no acepta la contraseña, y deja revisar ahora, reconectar o
//           desconectar.
// Lenguaje: Dart (Flutter).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/tema/app_colores.dart';
import '../../core/tema/app_medidas.dart';
import '../../datos/cliente_correo.dart';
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

  /// Los pasos y los campos para conectar (o reconectar) una cuenta.
  List<Widget> _formulario() => [
        const TituloSeccion('Cómo conectarlo'),
        const _Paso(numero: 1, texto: 'En tu cuenta de Google, activa la "Verificación en dos pasos" (en Seguridad).'),
        const _Paso(
          numero: 2,
          texto: 'Entra a myaccount.google.com/apppasswords, escribe un nombre (por ejemplo '
              '"YupanaPay") y toca "Crear". Google te mostrará una contraseña de 16 letras.',
        ),
        const _Paso(numero: 3, texto: 'Escribe aquí tu correo y esa contraseña, y toca "Conectar".'),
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
          'Tiene que ser la "contraseña de aplicación" que crea Google.',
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
                            conectado
                                ? ajustes.correoUsuario
                                : 'La app no lee ningún correo.',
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
              const TituloSeccion('¿Para qué sirve?'),
              Text(
                'Yape no manda notificación cuando TÚ pagas: solo envía un correo. Si conectas tu '
                'Gmail, la app anota solos esos pagos, y completa las transferencias del Banco de '
                'la Nación con el nombre de a quién le enviaste.',
                style: textos.bodyMedium,
              ),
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
              if (!conectado) ...[
                ..._formulario(),
              ] else ...[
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
                      : 'La app revisa tu correo sola cada vez que la abres o vuelves a ella (como '
                          'mucho cada 5 minutos). Con la app cerrada no lo revisa: lo hará al abrirla.',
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

class _Paso extends StatelessWidget {
  const _Paso({required this.numero, required this.texto});
  final int numero;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Espacio.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 28, child: Text('$numero.', style: textos.titleSmall)),
          Expanded(child: Text(texto, style: textos.bodyMedium)),
        ],
      ),
    );
  }
}
