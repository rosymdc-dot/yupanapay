// Qué hace: pantalla para PROBAR LOS LECTORES de mensajes. Pegas el texto de un aviso de
//           Yape o del Banco de la Nación y muestra qué datos entendió la app. No guarda
//           nada: ni el mensaje ni un movimiento.
// Lenguaje: Dart (Flutter).
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/tema/app_colores.dart';
import '../../core/tema/app_medidas.dart';
import '../../core/utilidades/formato.dart';
import '../../dominio/lectores_mensajes.dart';
import '../../dominio/modelos.dart';
import '../componentes/botones.dart';
import '../componentes/tarjeta.dart';

class ProbarLectorPantalla extends StatefulWidget {
  const ProbarLectorPantalla({super.key});

  @override
  State<ProbarLectorPantalla> createState() => _ProbarLectorState();
}

class _ProbarLectorState extends State<ProbarLectorPantalla> {
  final _texto = TextEditingController();

  /// True cuando ya se tocó "Leer mensaje" (para mostrar el resultado).
  bool _leyo = false;
  AvisoPegado? _resultado;

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  void _leer() {
    FocusScope.of(context).unfocus();
    setState(() {
      _leyo = true;
      _resultado = leerAvisoPegado(_texto.text);
    });
  }

  Future<void> _pegar() async {
    final copiado = await Clipboard.getData(Clipboard.kTextPlain);
    final texto = copiado?.text ?? '';
    if (texto.isEmpty) return;
    setState(() {
      _texto.text = texto;
      _leyo = false;
    });
  }

  void _borrar() => setState(() {
        _texto.clear();
        _leyo = false;
        });

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final textos = Theme.of(context).textTheme;
    final hayTexto = _texto.text.trim().isNotEmpty;
    OutlineInputBorder borde(Color color, [double ancho = 1.5]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(Radios.campo),
          borderSide: BorderSide(color: color, width: ancho),
        );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: c.fondo,
        foregroundColor: c.texto,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text('Probar lector de mensajes', style: textos.titleLarge),
      ),
      body: SafeArea(
        child: AnchoMaximo(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(Espacio.pantalla, Espacio.s, Espacio.pantalla, Espacio.xxl),
            children: [
              Text(
                'Pega aquí el texto de una notificación de Yape, de un SMS del Banco de la Nación '
                'o de uno de sus correos, y mira qué entiende la app. Aquí no se guarda nada.',
                style: textos.bodyMedium,
              ),
              const SizedBox(height: Espacio.l),
              TextField(
                controller: _texto,
                minLines: 4,
                maxLines: 8,
                maxLength: 3000,
                style: TextStyle(fontSize: 16, color: c.texto),
                onChanged: (_) => setState(() => _leyo = false),
                decoration: InputDecoration(
                  labelText: 'Texto del mensaje',
                  alignLabelWithHint: true,
                  hintText: 'Ejemplo: Yape! … te envió un pago por S/ 4.00',
                  counterText: '',
                  labelStyle: TextStyle(color: c.textoSecundario, fontSize: 16),
                  hintStyle: TextStyle(color: c.textoSecundario, fontSize: 16),
                  filled: true,
                  fillColor: c.superficie,
                  contentPadding: const EdgeInsets.all(16),
                  enabledBorder: borde(c.borde),
                  focusedBorder: borde(c.primarioTexto, 2),
                ),
              ),
              const SizedBox(height: Espacio.m),
              Row(
                children: [
                  Expanded(
                    child: BotonSecundario(texto: 'Pegar', icono: Icons.content_paste_outlined, alPresionar: _pegar),
                  ),
                  const SizedBox(width: Espacio.m),
                  Expanded(
                    child: BotonSecundario(
                      texto: 'Borrar',
                      icono: Icons.backspace_outlined,
                      alPresionar: hayTexto ? _borrar : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Espacio.m),
              BotonPrincipal(
                texto: 'Leer mensaje',
                icono: Icons.search_rounded,
                alPresionar: hayTexto ? _leer : null,
              ),
              if (_leyo) ...[
                const SizedBox(height: Espacio.l),
                if (_resultado == null) const _NoReconocido() else _Reconocido(aviso: _resultado!.aviso),
                if (_resultado?.sobraTexto ?? false) ...[
                  const SizedBox(height: Espacio.s),
                  Text(
                    'Lo que pegaste traía texto de más (como la hora o el título). Lo ignoré y leí solo esto: '
                    '"${_resultado!.fragmento}"',
                    style: textos.bodySmall,
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _NoReconocido extends StatelessWidget {
  const _NoReconocido();

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final textos = Theme.of(context).textTheme;
    return Tarjeta(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.help_outline, color: c.gastoTexto),
              const SizedBox(width: Espacio.s),
              Expanded(child: Text('No reconozco este mensaje', style: textos.titleMedium)),
            ],
          ),
          const SizedBox(height: Espacio.s),
          Text(
            'No calza con ninguno de los formatos que la app conoce, así que no lo registraría: '
            'te avisaría para que lo anotes tú. Revisa que esté copiado completo y tal como llegó.',
            style: textos.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _Reconocido extends StatelessWidget {
  const _Reconocido({required this.aviso});
  final AvisoLeido aviso;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final textos = Theme.of(context).textTheme;
    final esIngreso = aviso.tipo == TipoMovimiento.ingreso;
    final fecha = aviso.fecha;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Tarjeta(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.check_circle_outline, color: c.ingresoTexto),
                  const SizedBox(width: Espacio.s),
                  Expanded(child: Text('Mensaje reconocido', style: textos.titleMedium)),
                ],
              ),
              const SizedBox(height: Espacio.s),
              _Dato('Formato', aviso.formato.etiqueta),
              _Dato('Tipo', esIngreso ? 'Ingreso (recibiste dinero)' : 'Gasto (salió dinero)'),
              _Dato('Monto', formatoMonto(aviso.montoCentimos)),
              _Dato(
                esIngreso ? 'Quién te lo envió' : 'A quién se lo enviaste',
                aviso.persona.isEmpty ? 'El mensaje no lo dice' : aviso.persona,
              ),
              if (aviso.bancoDeOrigen.isNotEmpty) _Dato('Desde qué banco', aviso.bancoDeOrigen),
              if (aviso.bancoDeDestino.isNotEmpty) _Dato('A qué banco o billetera', aviso.bancoDeDestino),
              _Dato(
                'Fecha y hora',
                fecha == null
                    ? 'El mensaje no la trae: se usará el momento en que llegue'
                    : '${fechaLarga(fecha)} de ${fecha.year}, ${horaCorta(fecha)}',
              ),
              _Dato('Método de pago', aviso.fuente.metodo.etiqueta),
              if (aviso.codigoSeguridad != null) _Dato('Código de seguridad', aviso.codigoSeguridad!),
              if (aviso.numeroOperacion != null) _Dato('Número de operación', aviso.numeroOperacion!),
            ],
          ),
        ),
      ],
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato(this.etiqueta, this.valor);
  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Espacio.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(etiqueta, style: textos.bodySmall),
          Text(valor, style: textos.titleSmall),
        ],
      ),
    );
  }
}
