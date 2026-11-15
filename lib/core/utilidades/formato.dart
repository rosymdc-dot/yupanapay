// Qué hace: da formato a montos ("S/ 25.50") y fechas en español ("Lunes 10 de noviembre").
// Lenguaje: Dart.
import '../../dominio/modelos.dart';

const _meses = [
  'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
  'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre',
];
const _dias = ['Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado', 'Domingo'];

/// Moneda en la que la app muestra todos los montos. La elige la persona en la bienvenida
/// o en Ajustes; proveedores.dart la mantiene al día. La app maneja UNA sola moneda:
/// cambiarla cambia el símbolo, no convierte los montos.
Moneda monedaDeLaApp = Moneda.soles;

/// Símbolo de una moneda ("S/" o "US$"). Sin argumento, el de la moneda de la app.
String simboloMoneda([Moneda? moneda]) => (moneda ?? monedaDeLaApp) == Moneda.soles ? 'S/' : r'US$';

/// Convierte céntimos a texto: 2550 -> "S/ 25.50". Los montos se guardan en
/// céntimos (números enteros) para que las sumas de dinero sean exactas.
/// Si no se indica [moneda], usa la moneda de la app.
String formatoMonto(int centimos, {Moneda? moneda, bool conSigno = false}) {
  final negativo = centimos < 0;
  final absoluto = centimos.abs();
  final enteros = (absoluto ~/ 100).toString();
  final decimales = (absoluto % 100).toString().padLeft(2, '0');
  final conMiles = StringBuffer();
  for (var i = 0; i < enteros.length; i++) {
    if (i > 0 && (enteros.length - i) % 3 == 0) conMiles.write(',');
    conMiles.write(enteros[i]);
  }
  final simbolo = simboloMoneda(moneda);
  final signo = negativo ? '-' : (conSigno ? '+' : '');
  return '$signo$simbolo ${conMiles.toString()}.$decimales';
}

/// Convierte lo que escribe la persona ("25.5" o "25,50") a céntimos. Null si no es válido.
int? textoACentimos(String texto) {
  final limpio = texto.trim().replaceAll(',', '.');
  if (limpio.isEmpty) return null;
  final valor = double.tryParse(limpio);
  if (valor == null) return null;
  return (valor * 100).round();
}

/// Céntimos a texto simple para editar: 2550 -> "25.50".
String centimosATextoEditable(int centimos) =>
    '${centimos ~/ 100}.${(centimos % 100).toString().padLeft(2, '0')}';

DateTime soloFecha(DateTime f) => DateTime(f.year, f.month, f.day);

bool mismoDia(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

String nombreMes(int mes) => _meses[mes - 1];

String nombreMesMayuscula(int mes) {
  final m = _meses[mes - 1];
  return m[0].toUpperCase() + m.substring(1);
}

String nombreDia(DateTime f) => _dias[f.weekday - 1];

/// "Lunes 10 de noviembre"
String fechaLarga(DateTime f) => '${nombreDia(f)} ${f.day} de ${nombreMes(f.month)}';

/// "Hoy", "Ayer" o "Lunes 10 de noviembre"
String etiquetaDia(DateTime f, DateTime hoy) {
  final diferencia = soloFecha(hoy).difference(soloFecha(f)).inDays;
  if (diferencia == 0) return 'Hoy';
  if (diferencia == 1) return 'Ayer';
  return fechaLarga(f);
}

/// "10 nov"
String fechaCorta(DateTime f) => '${f.day} ${nombreMes(f.month).substring(0, 3)}';

/// "14:05"
String horaCorta(DateTime f) =>
    '${f.hour.toString().padLeft(2, '0')}:${f.minute.toString().padLeft(2, '0')}';
