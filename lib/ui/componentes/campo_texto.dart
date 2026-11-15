// Qué hace: campo de texto base (input) con etiqueta, pista y mensaje de error.
// Lenguaje: Dart (Flutter).
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/tema/app_colores.dart';
import '../../core/tema/app_medidas.dart';

class CampoTexto extends StatelessWidget {
  const CampoTexto({
    super.key,
    required this.controlador,
    required this.etiqueta,
    this.pista,
    this.icono,
    this.error,
    this.teclado,
    this.formatos,
    this.oculto = false,
    this.alCambiar,
    this.maximoCaracteres,
    this.accionTeclado,
  });

  final TextEditingController controlador;
  final String etiqueta;
  final String? pista;
  final IconData? icono;
  final String? error;
  final TextInputType? teclado;
  final List<TextInputFormatter>? formatos;
  final bool oculto;
  final ValueChanged<String>? alCambiar;
  final int? maximoCaracteres;
  final TextInputAction? accionTeclado;

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    OutlineInputBorder borde(Color color, [double ancho = 1.5]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(Radios.campo),
          borderSide: BorderSide(color: color, width: ancho),
        );
    return TextField(
      controller: controlador,
      keyboardType: teclado,
      inputFormatters: formatos,
      obscureText: oculto,
      onChanged: alCambiar,
      maxLength: maximoCaracteres,
      textInputAction: accionTeclado,
      style: TextStyle(fontSize: 16, color: c.texto),
      decoration: InputDecoration(
        labelText: etiqueta,
        hintText: pista,
        errorText: error,
        errorMaxLines: 3,
        counterText: '',
        prefixIcon: icono == null ? null : Icon(icono, color: c.decorativo),
        labelStyle: TextStyle(color: c.textoSecundario, fontSize: 16),
        hintStyle: TextStyle(color: c.textoSecundario, fontSize: 16),
        errorStyle: TextStyle(color: c.gastoTexto, fontSize: 14),
        filled: true,
        fillColor: c.superficie,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        enabledBorder: borde(c.borde),
        focusedBorder: borde(c.primarioTexto, 2),
        errorBorder: borde(c.gastoTexto),
        focusedErrorBorder: borde(c.gastoTexto, 2),
      ),
    );
  }
}
