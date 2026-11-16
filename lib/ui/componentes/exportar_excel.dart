// Qué hace: hoja para "Exportar a Excel": deja elegir el rango de fechas y qué hojas
//           incluir, crea el archivo y abre "Compartir" para guardarlo o enviarlo.
// Lenguaje: Dart (Flutter).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/tema/app_colores.dart';
import '../../core/tema/app_medidas.dart';
import '../../core/utilidades/formato.dart';
import '../../datos/exportador_excel.dart';
import '../estado/proveedores.dart';
import 'avisos.dart';
import 'botones.dart';
import 'chips.dart';
import '../../core/utilidades/registro.dart';

enum _Rango { todo, mes, anio, personalizado }

Future<void> mostrarExportarExcel(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: context.colores.superficie,
    builder: (_) => const _HojaExportar(),
  );
}

class _HojaExportar extends ConsumerStatefulWidget {
  const _HojaExportar();

  @override
  ConsumerState<_HojaExportar> createState() => _HojaExportarState();
}

class _HojaExportarState extends ConsumerState<_HojaExportar> {
  _Rango _rango = _Rango.mes;
  DateTimeRange? _personalizado;
  final Set<String> _hojas = {...hojasExcel};
  bool _trabajando = false;

  Future<void> _elegirFechas() async {
    final hoy = DateTime.now();
    final elegido = await showDateRangePicker(
      context: context,
      firstDate: DateTime(hoy.year - 5),
      lastDate: hoy,
      helpText: 'Elige desde y hasta qué día',
      saveText: 'Listo',
    );
    if (elegido != null) {
      setState(() {
        _personalizado = elegido;
        _rango = _Rango.personalizado;
      });
    }
  }

  Future<void> _exportar() async {
    final hoy = DateTime.now();
    final (DateTime desde, DateTime hasta) = switch (_rango) {
      _Rango.todo => (DateTime(2000), hoy),
      _Rango.mes => (DateTime(hoy.year, hoy.month, 1), hoy),
      _Rango.anio => (DateTime(hoy.year, 1, 1), hoy),
      _Rango.personalizado => (_personalizado?.start ?? hoy, _personalizado?.end ?? hoy),
    };
    setState(() => _trabajando = true);
    String? archivo;
    try {
      archivo = await ref.read(repositorioProvider).exportarExcel(desde: desde, hasta: hasta, hojas: _hojas);
    } catch (error) {
      registrarFalla('No se pudo crear el Excel', error);
      if (!mounted) return;
      setState(() => _trabajando = false);
      mostrarAviso(context, 'No pudimos crear el archivo. Inténtalo otra vez.', tipo: TipoAviso.error);
      return;
    }
    if (!mounted) return;
    if (archivo == null) {
      setState(() => _trabajando = false);
      mostrarAviso(context, 'No hay movimientos en esas fechas. Elige otro rango.');
      return;
    }
    Navigator.of(context).pop();
    // Abre el menú "Compartir" del celular: desde ahí se guarda en Archivos o en Drive, o
    // se envía por WhatsApp o correo.
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(archivo, mimeType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet')],
          subject: 'Mis movimientos de YupanaPay',
        ),
      );
    } catch (error) {
      registrarFalla('No se pudo abrir Compartir', error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colores;
    final textos = Theme.of(context).textTheme;
    final personalizado = _personalizado;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          Espacio.xl, 0, Espacio.xl, Espacio.xl + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Exportar a Excel', style: textos.titleLarge),
            const SizedBox(height: Espacio.xs),
            Text(
              'Crea un archivo de Excel con tus movimientos y abre "Compartir" para que lo guardes '
              'o lo envíes a donde quieras. Exportar no borra ni cambia nada en la app.',
              style: textos.bodySmall,
            ),
            const SizedBox(height: Espacio.l),
            Text('¿Qué fechas quieres incluir?', style: textos.titleSmall),
            const SizedBox(height: Espacio.s),
            Wrap(
              spacing: Espacio.s,
              runSpacing: Espacio.s,
              children: [
                ChipSeleccion(texto: 'Todo', seleccionado: _rango == _Rango.todo, alTocar: () => setState(() => _rango = _Rango.todo)),
                ChipSeleccion(texto: 'Este mes', seleccionado: _rango == _Rango.mes, alTocar: () => setState(() => _rango = _Rango.mes)),
                ChipSeleccion(texto: 'Este año', seleccionado: _rango == _Rango.anio, alTocar: () => setState(() => _rango = _Rango.anio)),
                ChipSeleccion(
                  texto: personalizado == null
                      ? 'Elegir fechas'
                      : '${fechaCorta(personalizado.start)} – ${fechaCorta(personalizado.end)}',
                  seleccionado: _rango == _Rango.personalizado,
                  icono: Icons.calendar_today_outlined,
                  alTocar: _elegirFechas,
                ),
              ],
            ),
            const SizedBox(height: Espacio.l),
            Text('¿Qué hojas quieres en el archivo?', style: textos.titleSmall),
            for (final hoja in hojasExcel)
              CheckboxListTile(
                value: _hojas.contains(hoja),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: c.primario,
                title: Text(hoja),
                onChanged: (marcado) => setState(() {
                  if (marcado ?? false) {
                    _hojas.add(hoja);
                  } else {
                    _hojas.remove(hoja);
                  }
                }),
              ),
            if (_hojas.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: Espacio.s),
                child: Text(
                  'Marca al menos una hoja para poder exportar.',
                  style: TextStyle(color: c.gastoTexto, fontSize: 14),
                ),
              ),
            const SizedBox(height: Espacio.s),
            // Dentro de la app los datos están cifrados; el archivo que sale, no.
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.lock_open_outlined, color: c.textoSecundario, size: 20),
                const SizedBox(width: Espacio.s),
                Expanded(
                  child: Text(
                    'Ojo: el archivo de Excel sale sin protección. Quien lo tenga puede abrirlo y ver '
                    'tus movimientos, sin PIN. Guárdalo o envíalo solo a donde confíes.',
                    style: textos.bodySmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: Espacio.m),
            BotonPrincipal(
              texto: _trabajando ? 'Preparando…' : 'Exportar',
              icono: Icons.file_download_outlined,
              alPresionar: _hojas.isEmpty || _trabajando ? null : _exportar,
            ),
          ],
        ),
      ),
    );
  }
}
