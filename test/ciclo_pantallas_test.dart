// Qué hace: PRUEBAS de las pantallas del saldo por ciclo. Recorren lo que hace una persona:
//           empezar, apartar plata, pagarla, y confirmar el depósito, con la fecha "congelada".
//           También que quien no lo usa ve Inicio igual que antes.
// Lenguaje: Dart (flutter_test).
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yupanapay/core/tema/app_tema.dart';
import 'package:yupanapay/datos/base_de_datos/base_de_datos.dart';
import 'package:yupanapay/datos/repositorio_ciclo.dart';
import 'package:yupanapay/datos/repositorio_drift.dart';
import 'package:yupanapay/dominio/ciclo.dart';
import 'package:yupanapay/dominio/modelos.dart';
import 'package:yupanapay/ui/estado/proveedores.dart';
import 'package:yupanapay/ui/estado/proveedores_ciclo.dart';
import 'package:yupanapay/ui/pantallas/ciclo_pantalla.dart';
import 'package:yupanapay/ui/pantallas/inicio_pantalla.dart';

/// Mediodía de Lima.
DateTime _el(int dia, int mes) => DateTime.utc(2026, mes, dia, 17).toLocal();

Movimiento _mov(String id, TipoMovimiento tipo, int centimos, DateTime fecha) => Movimiento(
      id: id,
      tipo: tipo,
      montoCentimos: centimos,
      categoriaId: tipo == TipoMovimiento.gasto ? 'otros' : 'otros_ingresos',
      fecha: fecha,
      metodo: MetodoPago.efectivo,
    );

Future<void> _esperar(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    await tester.pump(const Duration(milliseconds: 300));
  }
}

Future<BaseDeDatos> _montar(
  WidgetTester tester,
  Widget pantalla, {
  required DateTime ahora,
  Future<void> Function(BaseDeDatos bd)? antes,
  Size tamano = const Size(1080, 2400),
  double letra = 1,
}) async {
  tester.view.physicalSize = tamano;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final bd = BaseDeDatos(NativeDatabase.memory());
  addTearDown(bd.close);
  if (antes != null) await tester.runAsync(() => antes(bd));
  await tester.pumpWidget(ProviderScope(
    overrides: [baseDeDatosProvider.overrideWithValue(bd), relojProvider.overrideWithValue(() => ahora)],
    child: MaterialApp(
      theme: construirTema(Brightness.light, usarNunito: false),
      locale: const Locale('es'),
      supportedLocales: const [Locale('es')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(letra)),
        child: child!,
      ),
      home: pantalla,
    ),
  ));
  await _esperar(tester);
  return bd;
}

Future<void> _tocar(WidgetTester tester, Finder que) async {
  await tester.ensureVisible(que);
  await tester.pump();
  await tester.tap(que);
  await _esperar(tester);
}

/// Un ciclo del 5 de octubre al 5 de noviembre con S/ 350 y S/ 100 gastados.
Future<void> _conCiclo(BaseDeDatos bd) async {
  final repo = RepositorioDrift(bd);
  await repo.guardarMovimiento(_mov('deposito', TipoMovimiento.ingreso, 35000, _el(5, 10)));
  await repo.guardarMovimiento(_mov('gasto', TipoMovimiento.gasto, 10000, _el(10, 10)));
  await RepositorioCiclo(bd)
      .abrir(Ciclo(inicio: DateTime.utc(2026, 10, 5), proximoDeposito: DateTime.utc(2026, 11, 5)));
}

void main() {
  testWidgets('empezar: pide los datos y calcula el saldo diario', (tester) async {
    await _montar(tester, const CicloPantalla(), ahora: _el(16, 10));
    await _tocar(tester, find.text('Empezar'));
    expect(find.textContaining('Escribe el día del mes'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), '5');
    await tester.enterText(find.byType(TextField).at(1), '200');
    await _tocar(tester, find.text('Empezar'));
    // Del 16 de octubre al 5 de noviembre hay 20 días: 200 / 20 = 10.
    expect(find.text('S/ 10.00'), findsOneWidget);
    expect(find.textContaining('para 20 días, hasta el depósito del 5 de noviembre'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('apartar plata baja el saldo; pagarla no lo cambia y se puede deshacer', (tester) async {
    final bd = await _montar(tester, const CicloPantalla(), ahora: _el(16, 10), antes: _conCiclo);
    expect(find.text('S/ 12.50'), findsOneWidget); // (350 − 100) / 20

    await _tocar(tester, find.text('Apartar plata'));
    await tester.enterText(find.byType(TextField).at(0), 'Almuerzo de fin de ciclo');
    await tester.enterText(find.byType(TextField).at(1), '50');
    await _tocar(tester, find.text('Guardar'));
    expect(find.text('S/ 10.00'), findsOneWidget); // (250 − 50) / 20

    await _tocar(tester, find.text('Ya lo pagué'));
    expect(find.text('S/ 10.00'), findsOneWidget); // se cuenta una sola vez
    var movimientos = (await tester.runAsync(RepositorioDrift(bd).obtenerMovimientos))!;
    expect(movimientos.firstWhere((m) => m.nota.startsWith('Almuerzo')).categoriaId, 'comida');

    await _tocar(tester, find.text('Deshacer'));
    expect(find.text('S/ 10.00'), findsOneWidget);
    movimientos = (await tester.runAsync(RepositorioDrift(bd).obtenerMovimientos))!;
    expect(movimientos, hasLength(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('pagar una reserva que ya estaba anotada como gasto no la anota otra vez', (tester) async {
    final bd = await _montar(tester, const CicloPantalla(), ahora: _el(16, 10), antes: (bd) async {
      await _conCiclo(bd);
      final repo = RepositorioCiclo(bd);
      await repo.guardarReserva((await repo.abierto())!.id, const Reserva(nombre: 'Cuarto', montoCentimos: 10000));
    });
    await _tocar(tester, find.text('Ya lo pagué'));
    expect(find.text('¿Es este gasto?'), findsOneWidget);
    await _tocar(tester, find.text('Sí, es ese'));
    expect(find.text('S/ 12.50'), findsOneWidget);
    expect(await tester.runAsync(RepositorioDrift(bd).obtenerMovimientos), hasLength(2));
  });

  testWidgets('el día del depósito pregunta, y confirmar abre el ciclo siguiente', (tester) async {
    final bd = await _montar(tester, const CicloPantalla(), ahora: _el(5, 11), antes: _conCiclo);
    expect(find.text('¿Ya te depositaron?'), findsOneWidget);
    expect(find.textContaining('te quedan S/ 250.00'), findsOneWidget);

    await _tocar(tester, find.text('Ya me depositaron'));
    await tester.enterText(find.byType(TextField).at(0), '350');
    await _tocar(tester, find.textContaining('Sumar los S/ 250.00'));
    await _tocar(tester, find.text('Empezar ciclo nuevo'));

    final ciclo = (await tester.runAsync(RepositorioCiclo(bd).abierto))!;
    expect(ciclo.inicio, DateTime.utc(2026, 11, 5));
    expect(ciclo.proximoDeposito, DateTime.utc(2026, 12, 5));
    expect(ciclo.saldoInicialCentimos, 25000);
    expect(find.text('S/ 20.00'), findsOneWidget); // (350 + 250) / 30
    expect(tester.takeException(), isNull);
  });

  testWidgets('si la app ya anotó el depósito sola, no se anota dos veces ni cuenta como sobrante', (tester) async {
    final bd = await _montar(tester, const CicloPantalla(), ahora: _el(5, 11), antes: (bd) async {
      await _conCiclo(bd);
      await RepositorioDrift(bd).guardarMovimiento(_mov('sms', TipoMovimiento.ingreso, 35000, _el(5, 11)));
    });
    await _tocar(tester, find.text('Ya me depositaron'));
    expect(find.textContaining('S/ 350.00 · 5 nov'), findsOneWidget);
    expect(find.textContaining('Sumar los S/ 250.00'), findsOneWidget);
    await _tocar(tester, find.text('Empezar ciclo nuevo'));
    expect(await tester.runAsync(RepositorioDrift(bd).obtenerMovimientos), hasLength(3));
    expect(find.text('S/ 11.66'), findsOneWidget); // 350 / 30, hacia abajo
  });

  testWidgets('Inicio: sin ciclo se ve igual que antes; con ciclo, un solo saldo por día', (tester) async {
    await _montar(tester, const InicioPantalla(), ahora: _el(16, 10), antes: (bd) async {
      await RepositorioDrift(bd).guardarMovimiento(_mov('g', TipoMovimiento.gasto, 500, _el(10, 10)));
    });
    expect(find.text('Hoy puedes gastar'), findsNothing);
    expect(find.text('Disponible por día'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());

    await _montar(tester, const InicioPantalla(), ahora: _el(16, 10), antes: _conCiclo);
    expect(find.text('Hoy puedes gastar'), findsOneWidget);
    expect(find.text('S/ 12.50'), findsOneWidget);
    expect(find.text('Disponible por día'), findsNothing);
    expect(find.text('Te queda'), findsNothing);
    expect(find.text('Te pasaste por'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pantalla pequeña, letra grande y montos enormes: nada se desborda', (tester) async {
    Future<void> datos(BaseDeDatos bd) async {
      final repo = RepositorioCiclo(bd);
      await RepositorioDrift(bd).guardarMovimiento(_mov('i', TipoMovimiento.ingreso, 999999999, _el(5, 10)));
      await repo.abrir(Ciclo(inicio: DateTime.utc(2026, 10, 5), proximoDeposito: DateTime.utc(2026, 11, 5)));
      await repo.guardarReserva(
        (await repo.abierto())!.id,
        Reserva(nombre: 'Mensualidad de la universidad', montoCentimos: 888888888, fecha: DateTime.utc(2026, 10, 30)),
      );
    }

    for (final ahora in [_el(16, 10), _el(6, 11)]) {
      for (final pantalla in const <Widget>[CicloPantalla(), InicioPantalla()]) {
        await _montar(tester, pantalla, ahora: ahora, antes: datos, tamano: const Size(960, 1700), letra: 1.6);
        expect(tester.takeException(), isNull, reason: '$pantalla $ahora');
        await tester.pumpWidget(const SizedBox());
      }
    }
  });
}
