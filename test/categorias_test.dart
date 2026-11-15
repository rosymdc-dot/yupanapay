// Qué hace: PRUEBAS de las categorías. Comprueban que se pueden crear, editar y eliminar,
//           que al eliminar una sus movimientos pasan a "Otros" (no se borran), que no se
//           aceptan nombres vacíos o repetidos, y que la pantalla de Categorías funciona.
// Lenguaje: Dart (flutter_test).
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yupanapay/core/tema/app_tema.dart';
import 'package:yupanapay/datos/base_de_datos/base_de_datos.dart';
import 'package:yupanapay/datos/catalogo_iconos.dart';
import 'package:yupanapay/datos/categorias_iniciales.dart';
import 'package:yupanapay/datos/repositorio_drift.dart';
import 'package:yupanapay/dominio/modelos.dart';
import 'package:yupanapay/ui/estado/proveedores.dart';
import 'package:yupanapay/ui/pantallas/categorias_pantalla.dart';

Movimiento _gasto(String id, String categoriaId) => Movimiento(
      id: id,
      tipo: TipoMovimiento.gasto,
      montoCentimos: 1000,
      categoriaId: categoriaId,
      fecha: DateTime(2026, 11, 10),
      metodo: MetodoPago.efectivo,
    );

void main() {
  group('Categorías en la base de datos', () {
    late BaseDeDatos bd;
    late RepositorioDrift repo;

    setUp(() {
      bd = BaseDeDatos(NativeDatabase.memory());
      repo = RepositorioDrift(bd);
    });
    tearDown(() => bd.close());

    test('una categoría nueva se guarda al final, con su ícono y color', () async {
      await repo.guardarCategoria(Categoria(
        id: 'cat_mascotas',
        nombre: 'Mascotas',
        icono: iconoDeClave('mascota'),
        color: coloresDeCategoria[3],
        tipo: TipoMovimiento.gasto,
      ));
      final todas = await repo.obtenerCategorias();
      expect(todas.length, categoriasIniciales.length + 1);
      expect(todas.last.id, 'cat_mascotas');
      expect(todas.last.nombre, 'Mascotas');
      expect(todas.last.icono, iconoDeClave('mascota'));
      expect(todas.last.color.toARGB32(), coloresDeCategoria[3].toARGB32());
      expect(todas.last.tipo, TipoMovimiento.gasto);
    });

    test('editar cambia nombre, ícono y color, pero no la posición ni el tipo', () async {
      final antes = await repo.obtenerCategorias();
      final comida = antes.firstWhere((c) => c.id == 'comida');
      await repo.guardarCategoria(Categoria(
        id: 'comida',
        nombre: 'Comida y bebida',
        icono: iconoDeClave('cafe'),
        color: coloresDeCategoria[0],
        tipo: TipoMovimiento.ingreso, // se ignora: el tipo no cambia
      ));
      final despues = await repo.obtenerCategorias();
      expect(despues.map((c) => c.id), antes.map((c) => c.id));
      final editada = despues.firstWhere((c) => c.id == 'comida');
      expect(editada.nombre, 'Comida y bebida');
      expect(editada.icono, iconoDeClave('cafe'));
      expect(editada.tipo, comida.tipo);
    });

    test('al eliminar una categoría, sus movimientos pasan a Otros y no se pierde ninguno', () async {
      await repo.guardarMovimiento(_gasto('a', 'ocio'));
      await repo.guardarMovimiento(_gasto('b', 'ocio'));
      await repo.guardarMovimiento(_gasto('c', 'comida'));

      await repo.eliminarCategoria('ocio', moverA: idRespaldoPara(TipoMovimiento.gasto));

      final categorias = await repo.obtenerCategorias();
      expect(categorias.any((c) => c.id == 'ocio'), isFalse);
      final movimientos = await repo.obtenerMovimientos();
      expect(movimientos.length, 3);
      expect(movimientos.firstWhere((m) => m.id == 'a').categoriaId, 'otros');
      expect(movimientos.firstWhere((m) => m.id == 'b').categoriaId, 'otros');
      expect(movimientos.firstWhere((m) => m.id == 'c').categoriaId, 'comida');
    });

    test('todos los íconos del catálogo se guardan y se recuperan iguales', () async {
      for (final entrada in catalogoIconos.entries) {
        expect(claveDeIcono(entrada.value), entrada.key);
        expect(iconoDeClave(entrada.key), entrada.value);
      }
    });
  });

  group('Reglas de las categorías', () {
    final otras = [for (final c in categoriasIniciales) c.aCategoria()];

    test('nombre vacío, muy largo o repetido se rechaza con un mensaje claro', () {
      expect(validarNombreCategoria('   ', otras), contains('Escribe un nombre'));
      expect(validarNombreCategoria('a' * 21, otras), contains('como máximo'));
      expect(validarNombreCategoria(' comida ', otras), contains('Ya tienes'));
      expect(validarNombreCategoria('Mascotas', otras), isNull);
    });

    test('las categorías de respaldo existen y son las que no se pueden eliminar', () {
      expect(esCategoriaDeRespaldo('otros'), isTrue);
      expect(esCategoriaDeRespaldo('otros_ingresos'), isTrue);
      expect(esCategoriaDeRespaldo('comida'), isFalse);
      expect(categoriasIniciales.any((c) => c.id == idRespaldoPara(TipoMovimiento.gasto) && c.tipo == TipoMovimiento.gasto), isTrue);
      expect(categoriasIniciales.any((c) => c.id == idRespaldoPara(TipoMovimiento.ingreso) && c.tipo == TipoMovimiento.ingreso), isTrue);
    });
  });

  group('Pantalla de Categorías', () {
    Future<void> esperar(WidgetTester tester) async {
      for (var i = 0; i < 8; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
        await tester.pump(const Duration(milliseconds: 300));
      }
    }

    Future<BaseDeDatos> montar(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final bd = BaseDeDatos(NativeDatabase.memory());
      addTearDown(bd.close);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [baseDeDatosProvider.overrideWithValue(bd)],
          child: MaterialApp(
            theme: construirTema(Brightness.light, usarNunito: false),
            locale: const Locale('es'),
            supportedLocales: const [Locale('es')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: const CategoriasPantalla(),
          ),
        ),
      );
      await esperar(tester);
      return bd;
    }

    testWidgets('muestra las de gastos y, al cambiar de pestaña, las de ingresos', (tester) async {
      await montar(tester);
      expect(find.text('Comida'), findsOneWidget);
      expect(find.text('Sueldo'), findsNothing);
      await tester.tap(find.text('Ingresos'));
      await esperar(tester);
      expect(find.text('Sueldo'), findsOneWidget);
      expect(find.text('Comida'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('crear una categoría: aparece en la lista y queda guardada', (tester) async {
      final bd = await montar(tester);
      await tester.scrollUntilVisible(find.text('Nueva categoría de gasto'), 200);
      await tester.tap(find.text('Nueva categoría de gasto'));
      await esperar(tester);

      // Sin nombre no deja guardar.
      await tester.scrollUntilVisible(find.text('Crear categoría'), 200, scrollable: find.byType(Scrollable).last);
      await tester.tap(find.text('Crear categoría'));
      await esperar(tester);
      expect(find.text('Escribe un nombre para la categoría.'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Mascotas');
      await tester.scrollUntilVisible(find.text('Crear categoría'), 200, scrollable: find.byType(Scrollable).last);
      await tester.tap(find.text('Crear categoría'));
      await esperar(tester);

      expect(find.text('Mascotas'), findsOneWidget);
      final guardadas = await tester.runAsync(() => RepositorioDrift(bd).obtenerCategorias());
      expect(guardadas!.last.nombre, 'Mascotas');
      expect(guardadas.last.tipo, TipoMovimiento.gasto);
      expect(tester.takeException(), isNull);
    });

    testWidgets('eliminar una categoría con movimientos: avisa y los pasa a Otros', (tester) async {
      final bd = await montar(tester);
      final repo = RepositorioDrift(bd);
      await tester.runAsync(() => repo.guardarMovimiento(_gasto('a', 'ropa')));

      await tester.tap(find.text('Ropa'));
      await esperar(tester);
      await tester.scrollUntilVisible(find.text('Eliminar categoría'), 200, scrollable: find.byType(Scrollable).last);
      await tester.tap(find.text('Eliminar categoría'));
      await esperar(tester);
      expect(find.textContaining('pasará a la categoría "Otros"'), findsOneWidget);
      await tester.tap(find.text('Sí, eliminar'));
      await esperar(tester);

      expect(find.text('Ropa'), findsNothing);
      final movimientos = await tester.runAsync(repo.obtenerMovimientos);
      expect(movimientos!.single.categoriaId, 'otros');
      expect(tester.takeException(), isNull);
    });

    testWidgets('la categoría Otros no ofrece eliminarse', (tester) async {
      await montar(tester);
      await tester.scrollUntilVisible(find.text('Otros'), 200);
      await tester.tap(find.text('Otros'));
      await esperar(tester);
      expect(find.text('Eliminar categoría'), findsNothing);
      expect(find.textContaining('no se puede eliminar'), findsOneWidget);
    });
  });
}
