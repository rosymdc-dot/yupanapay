// Qué hace: guarda el ESTADO de la app con Riverpod (movimientos, categorías y ajustes)
//           y avisa a las pantallas cuando algo cambia para que se redibujen.
// Lenguaje: Dart (Flutter + Riverpod).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../datos/base_de_datos/base_de_datos.dart';
import '../../datos/base_de_datos/conexion_cifrada.dart';
import '../../datos/repositorio_drift.dart';
import '../../datos/repositorio_finanzas.dart';
import '../../dominio/modelos.dart';

/// La base de datos cifrada del celular. Se abre una sola vez y se cierra al salir.
final baseDeDatosProvider = Provider<BaseDeDatos>((ref) {
  final bd = BaseDeDatos(abrirConexionCifrada());
  ref.onDispose(bd.close);
  return bd;
});

/// De dónde salen los datos de toda la app. Desde la Fase 1 es la base de datos real
/// (antes era RepositorioEjemplo, con datos de muestra en memoria).
final repositorioProvider = Provider<RepositorioFinanzas>(
  (ref) => RepositorioDrift(ref.watch(baseDeDatosProvider)),
);

class MovimientosNotifier extends AsyncNotifier<List<Movimiento>> {
  RepositorioFinanzas get _repo => ref.read(repositorioProvider);

  @override
  Future<List<Movimiento>> build() => _repo.obtenerMovimientos();

  Future<void> _recargar() async {
    state = AsyncData(await _repo.obtenerMovimientos());
  }

  Future<void> guardar(Movimiento movimiento) async {
    await _repo.guardarMovimiento(movimiento);
    await _recargar();
  }

  Future<void> editar(Movimiento movimiento) async {
    await _repo.editarMovimiento(movimiento);
    await _recargar();
  }

  Future<void> eliminar(String id) async {
    await _repo.eliminarMovimiento(id);
    await _recargar();
  }
}

final movimientosProvider =
    AsyncNotifierProvider<MovimientosNotifier, List<Movimiento>>(MovimientosNotifier.new);

final categoriasProvider = FutureProvider<List<Categoria>>(
  (ref) => ref.read(repositorioProvider).obtenerCategorias(),
);

/// Busca una categoría por su id. Si no existe, devuelve una genérica.
Categoria categoriaPorId(List<Categoria> categorias, String id) {
  for (final c in categorias) {
    if (c.id == id) return c;
  }
  return Categoria(
    id: id,
    nombre: 'Sin categoría',
    icono: Icons.help_outline,
    color: const Color(0xFF8A8A8A),
    tipo: TipoMovimiento.gasto,
  );
}

/// Datos personales y preferencias. En la Fase 0 viven en memoria;
/// en la Fase 1 se guardarán en la base de datos cifrada.
@immutable
class Ajustes {
  const Ajustes({
    this.nombre = '',
    this.modoOscuro = false,
    this.moneda = Moneda.soles,
    this.ingresoMensualCentimos,
    this.diaPago,
    this.bancos = const {'Banco de la Nación', 'Cuenta DNI'},
    this.ayudasVistas = const {},
  });

  final String nombre;
  final bool modoOscuro;
  final Moneda moneda;
  final int? ingresoMensualCentimos;
  final int? diaPago;
  final Set<String> bancos;

  /// Secciones cuya explicación inicial ("ⓘ") ya fue leída.
  final Set<String> ayudasVistas;

  Ajustes copyWith({
    String? nombre,
    bool? modoOscuro,
    Moneda? moneda,
    int? ingresoMensualCentimos,
    int? diaPago,
    Set<String>? bancos,
    Set<String>? ayudasVistas,
  }) {
    return Ajustes(
      nombre: nombre ?? this.nombre,
      modoOscuro: modoOscuro ?? this.modoOscuro,
      moneda: moneda ?? this.moneda,
      ingresoMensualCentimos: ingresoMensualCentimos ?? this.ingresoMensualCentimos,
      diaPago: diaPago ?? this.diaPago,
      bancos: bancos ?? this.bancos,
      ayudasVistas: ayudasVistas ?? this.ayudasVistas,
    );
  }
}

class AjustesNotifier extends Notifier<Ajustes> {
  @override
  Ajustes build() => const Ajustes();

  void cambiarNombre(String nombre) => state = state.copyWith(nombre: nombre.trim());

  void cambiarModoOscuro(bool activo) => state = state.copyWith(modoOscuro: activo);

  void guardarDatosIniciales({
    required Moneda moneda,
    int? ingresoMensualCentimos,
    int? diaPago,
    required Set<String> bancos,
  }) {
    state = state.copyWith(
      moneda: moneda,
      ingresoMensualCentimos: ingresoMensualCentimos,
      diaPago: diaPago,
      bancos: bancos,
    );
  }

  void marcarAyudaVista(String seccion) =>
      state = state.copyWith(ayudasVistas: {...state.ayudasVistas, seccion});
}

final ajustesProvider = NotifierProvider<AjustesNotifier, Ajustes>(AjustesNotifier.new);
