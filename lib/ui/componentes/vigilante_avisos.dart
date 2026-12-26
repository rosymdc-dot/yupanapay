// Qué hace: pieza invisible que envuelve la app y RECOGE los avisos del celular (los de
//           Yape y del banco que guardó la parte nativa, y los correos) en tres momentos: al abrir la app,
//           al volver a ella, y en el instante en que llega uno con la app abierta.
// Lenguaje: Dart (Flutter).
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../datos/puente_avisos.dart';
import '../estado/proveedores.dart';
import '../estado/proveedores_ciclo.dart';

class VigilanteDeAvisos extends ConsumerStatefulWidget {
  const VigilanteDeAvisos({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<VigilanteDeAvisos> createState() => _VigilanteState();
}

class _VigilanteState extends ConsumerState<VigilanteDeAvisos> with WidgetsBindingObserver {
  StreamSubscription<void>? _llegadas;
  late final PuenteAvisos _puente;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _puente = ref.read(puenteAvisosProvider);
    _llegadas = _puente.alLlegarAvisos.listen((_) => _recoger());
    _puente.alPedirRevision = () => ref.read(accionesAvisosProvider).revisarTodo();
    // Si la persona pidió ocultar la app en capturas, se aplica al abrir.
    if (ref.read(ajustesProvider).ocultarCapturas) {
      unawaited(ref.read(puenteAvisosProvider).ocultarContenido(true));
    }
    // Al abrir la app: los mensajes que esta versión ya sabe leer, y después lo que haya llegado
    // mientras estaba cerrada. Los ajustes ya están: main.dart los lee antes de mostrar la app.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(ref.read(accionesAvisosProvider).releerPendientes().whenComplete(_recoger));
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _llegadas?.cancel();
    _puente.alPedirRevision = null;
    super.dispose();
  }

  /// Al volver a la app desde otra (por ejemplo, después de dar el permiso en los ajustes).
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Puede haber pasado la medianoche: el saldo de hoy se calcula otra vez.
      ref.invalidate(resumenCicloProvider);
      ref.invalidate(permisoDeAvisosProvider);
      ref.invalidate(sinRestriccionDeBateriaProvider);
      ref.invalidate(lecturaDeSmsProvider);
      _recoger();
    }
  }

  void _recoger() {
    if (!mounted) return;
    final acciones = ref.read(accionesAvisosProvider);
    unawaited(acciones.recogerAvisosDelCelular());
    // Los correos se miran solo si hay un correo conectado, y no dos veces en pocos segundos.
    unawaited(acciones.recogerCorreos());
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
