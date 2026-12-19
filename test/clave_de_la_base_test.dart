// Qué hace: comprueba que la clave que abre los datos solo se crea en la primera
//           instalación y que nunca se reemplaza si ya hay datos guardados.
// Lenguaje: Dart (pruebas).
import 'package:flutter_test/flutter_test.dart';
import 'package:yupanapay/datos/almacen_seguro.dart';
import 'package:yupanapay/datos/base_de_datos/clave_de_la_base.dart';

/// Almacén de mentira. Anota cuántas veces se escribió en él.
class _AlmacenDeMentira implements AlmacenDeClave {
  _AlmacenDeMentira({this.clave, this.fallaAlLeer = false, this.guardaDeVerdad = true});
  String? clave;
  final bool fallaAlLeer;
  final bool guardaDeVerdad;
  int escrituras = 0;

  @override
  Future<String?> leer() async {
    if (fallaAlLeer) throw Exception('Keystore no responde');
    return clave;
  }

  @override
  Future<void> guardar(String nueva) async {
    escrituras++;
    if (guardaDeVerdad) clave = nueva;
  }
}

final _claveBuena = 'a1' * 32;

void main() {
  test('primera instalación: crea una clave de 64 caracteres y la guarda', () async {
    final almacen = _AlmacenDeMentira();
    final clave = await obtenerClaveDeLaBase(almacen: almacen, hayDatosGuardados: false);
    expect(clave, matches(RegExp(r'^[0-9a-f]{64}$')));
    expect(almacen.clave, clave);
    expect(almacen.escrituras, 1);
  });

  test('cada instalación tiene una clave distinta', () async {
    final una = await obtenerClaveDeLaBase(almacen: _AlmacenDeMentira(), hayDatosGuardados: false);
    final otra = await obtenerClaveDeLaBase(almacen: _AlmacenDeMentira(), hayDatosGuardados: false);
    expect(una, isNot(otra));
  });

  test('con datos y su clave: la devuelve igual y no escribe nada', () async {
    final almacen = _AlmacenDeMentira(clave: _claveBuena);
    expect(await obtenerClaveDeLaBase(almacen: almacen, hayDatosGuardados: true), _claveBuena);
    expect(almacen.escrituras, 0);
  });

  test('clave guardada pero todavía sin base (la app se cerró a la mitad): usa la misma', () async {
    final almacen = _AlmacenDeMentira(clave: _claveBuena);
    expect(await obtenerClaveDeLaBase(almacen: almacen, hayDatosGuardados: false), _claveBuena);
    expect(almacen.escrituras, 0);
  });

  test('con datos y sin clave: se detiene y NO escribe una nueva', () async {
    final almacen = _AlmacenDeMentira();
    await expectLater(
      obtenerClaveDeLaBase(almacen: almacen, hayDatosGuardados: true),
      throwsA(isA<ClaveNoDisponible>()),
    );
    expect(almacen.escrituras, 0);
  });

  test('con datos y la clave dañada: se detiene y NO la reemplaza', () async {
    final almacen = _AlmacenDeMentira(clave: 'abc');
    await expectLater(
      obtenerClaveDeLaBase(almacen: almacen, hayDatosGuardados: true),
      throwsA(isA<ClaveNoDisponible>()),
    );
    expect(almacen.clave, 'abc');
    expect(almacen.escrituras, 0);
  });

  test('si el almacén falla al leer, se detiene aunque parezca recién instalada', () async {
    final almacen = _AlmacenDeMentira(fallaAlLeer: true);
    await expectLater(obtenerClaveDeLaBase(almacen: almacen, hayDatosGuardados: false), throwsException);
    expect(almacen.escrituras, 0);
  });

  test('si el almacén no guardó la clave de verdad, se avisa antes de crear la base', () async {
    await expectLater(
      obtenerClaveDeLaBase(almacen: _AlmacenDeMentira(guardaDeVerdad: false), hayDatosGuardados: false),
      throwsA(isA<ClaveNoDisponible>()),
    );
  });

  test('el almacén seguro nunca borra los datos por una falla de lectura', () {
    expect(almacenSeguro.aOptions.toMap()['resetOnError'], 'false');
  });
}
