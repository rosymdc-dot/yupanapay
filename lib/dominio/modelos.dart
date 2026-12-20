// Qué hace: define QUÉ ES un movimiento y una categoría (los "moldes" de los datos).
// Lenguaje: Dart. (Usa Color e IconData de Flutter solo para el ícono de la categoría.)
import 'package:flutter/material.dart';

enum TipoMovimiento { gasto, ingreso }

enum Moneda { soles, dolares }

enum MetodoPago { efectivo, tarjeta, yapePlin, bancoNacion, cuentaDni, otro }

/// De dónde vino el dato. En la Fase 0 todo es de ejemplo.
enum OrigenDato { manual, notificacion, sms, correo, importado }

/// Quién puso la categoría de un movimiento.
enum QuienPusoCategoria { persona, app }

extension MetodoPagoTexto on MetodoPago {
  String get etiqueta => switch (this) {
        MetodoPago.efectivo => 'Efectivo',
        MetodoPago.tarjeta => 'Tarjeta',
        MetodoPago.yapePlin => 'Yape/Plin',
        MetodoPago.bancoNacion => 'Banco de la Nación',
        MetodoPago.cuentaDni => 'Cuenta DNI',
        MetodoPago.otro => 'Otro',
      };

  IconData get icono => switch (this) {
        MetodoPago.efectivo => Icons.payments_outlined,
        MetodoPago.tarjeta => Icons.credit_card_outlined,
        MetodoPago.yapePlin => Icons.qr_code_2_outlined,
        MetodoPago.bancoNacion => Icons.account_balance_outlined,
        MetodoPago.cuentaDni => Icons.badge_outlined,
        MetodoPago.otro => Icons.more_horiz_outlined,
      };
}

extension OrigenDatoTexto on OrigenDato {
  String get etiqueta => switch (this) {
        OrigenDato.manual => 'Lo anotaste tú',
        OrigenDato.notificacion => 'Notificación del banco',
        OrigenDato.sms => 'Mensaje SMS',
        OrigenDato.correo => 'Correo del banco',
        OrigenDato.importado => 'Importado de un archivo',
      };

  IconData get icono => switch (this) {
        OrigenDato.manual => Icons.edit_outlined,
        OrigenDato.notificacion => Icons.notifications_outlined,
        OrigenDato.sms => Icons.sms_outlined,
        OrigenDato.correo => Icons.mail_outline,
        OrigenDato.importado => Icons.upload_file_outlined,
      };
}

@immutable
class Categoria {
  const Categoria({
    required this.id,
    required this.nombre,
    required this.icono,
    required this.color,
    required this.tipo,
  });

  final String id;
  final String nombre;
  final IconData icono;
  final Color color;
  final TipoMovimiento tipo;
}

@immutable
class Movimiento {
  const Movimiento({
    required this.id,
    required this.tipo,
    required this.montoCentimos,
    required this.categoriaId,
    required this.fecha,
    required this.metodo,
    this.moneda = Moneda.soles,
    this.nota = '',
    this.comercio = '',
    this.banco,
    this.origen = OrigenDato.manual,
    this.esGastoFijo = false,
    this.porRevisar = false,
    this.entreMisCuentas = false,
    this.posibleCopiaDe,
  });

  final String id;
  final TipoMovimiento tipo;

  /// Monto en céntimos (S/ 25.50 = 2550) para que las sumas sean exactas.
  final int montoCentimos;
  final Moneda moneda;
  final String categoriaId;
  final DateTime fecha;
  final MetodoPago metodo;
  final String nota;
  final String comercio;

  /// Banco o billetera (por ejemplo "Banco de la Nación"). Null si fue en efectivo.
  final String? banco;
  final OrigenDato origen;
  final bool esGastoFijo;

  /// True si la app lo registró sola (desde un aviso del banco) y la persona todavía no
  /// lo revisó para ponerle su categoría. Igual cuenta en los totales.
  final bool porRevisar;

  /// True si es dinero que la persona pasó entre sus propias cuentas (por ejemplo, de su
  /// banco a su Yape). Se ve en el historial, pero NO cuenta como gasto ni como ingreso.
  final bool entreMisCuentas;

  /// El id de otro movimiento que podría ser este mismo pago, si la app no está segura. Los dos
  /// cuentan hasta que la persona responda. Solo se lee: lo cambia RepositorioCopias.
  final String? posibleCopiaDe;

  bool get esGasto => tipo == TipoMovimiento.gasto;

  /// True si este movimiento suma en los totales y en "Disponible por día".
  bool get cuentaEnTotales => !entreMisCuentas;

  Movimiento copyWith({
    TipoMovimiento? tipo,
    int? montoCentimos,
    String? categoriaId,
    DateTime? fecha,
    MetodoPago? metodo,
    String? nota,
    bool? porRevisar,
    bool? entreMisCuentas,
  }) {
    return Movimiento(
      id: id,
      tipo: tipo ?? this.tipo,
      montoCentimos: montoCentimos ?? this.montoCentimos,
      moneda: moneda,
      categoriaId: categoriaId ?? this.categoriaId,
      fecha: fecha ?? this.fecha,
      metodo: metodo ?? this.metodo,
      nota: nota ?? this.nota,
      comercio: comercio,
      // Si cambia el método de pago, el banco se actualiza con él.
      banco: metodo == null ? banco : bancoDeMetodo(metodo),
      origen: origen,
      esGastoFijo: esGastoFijo,
      porRevisar: porRevisar ?? this.porRevisar,
      entreMisCuentas: entreMisCuentas ?? this.entreMisCuentas,
      posibleCopiaDe: posibleCopiaDe,
    );
  }
}

/// Banco que corresponde a cada método de pago (para los filtros y resúmenes).
String? bancoDeMetodo(MetodoPago metodo) => switch (metodo) {
      MetodoPago.bancoNacion => 'Banco de la Nación',
      MetodoPago.cuentaDni => 'Cuenta DNI',
      MetodoPago.yapePlin => 'Yape/Plin',
      _ => null,
    };

/// Lo más largo que puede ser un texto libre de un movimiento (la descripción o el nombre de
/// a quién se pagó). El formulario ya lo limita al escribir; este tope protege además lo que
/// llega desde un aviso o un correo, que no lo escribe la persona.
const largoMaximoDeTexto = 120;

/// Recorta [texto] a [largoMaximoDeTexto] y le quita saltos de línea y caracteres raros de
/// control, que no tienen sentido en una descripción.
String textoAcotado(String texto) {
  final limpio = texto.replaceAll(RegExp(r'[\u0000-\u001F\u007F]+'), ' ').trim();
  return limpio.length <= largoMaximoDeTexto ? limpio : limpio.substring(0, largoMaximoDeTexto);
}
