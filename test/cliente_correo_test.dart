// Qué hace: PRUEBAS de cómo se piden los correos al servidor: la búsqueda para cualquier
//           cantidad de remitentes, la marca de avance, la lectura por tandas sin perder
//           ninguno y la diferencia entre "contraseña rechazada" y "sin internet". También
//           prueba el buzón de verdad contra un servidor de correo de mentira que corre en
//           esta misma computadora: no se conecta a Gmail.
// Lenguaje: Dart (flutter_test).
import 'dart:convert';
import 'dart:io';

import 'package:enough_mail/enough_mail.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yupanapay/datos/cliente_correo.dart';
import 'package:yupanapay/datos/texto_de_correo.dart';
import 'package:yupanapay/dominio/lectores_mensajes.dart';

final _desde = DateTime(2026, 11, 5, 14, 30);
const _remitentes = ['uno@ejemplo.pe', 'dos@ejemplo.pe'];

/// Un buzón de mentira con correos numerados. Como los servidores de verdad, a "UID n:*"
/// responde siempre al menos con el último correo, aunque su número sea menor que n.
class _Buzon implements BuzonDeCorreo {
  _Buzon(this.uids, {this.validez = 7, this.gigantes = const {}, this.rotos = const {}});

  final List<int> uids;
  final Set<int> gigantes;
  final Set<int> rotos;
  @override
  final int validez;
  @override
  String get nombre => 'Todos';

  final criterios = <String>[];
  final bajados = <int>[];

  @override
  Future<List<int>> buscar(String criterio) async {
    criterios.add(criterio);
    final inicio = int.tryParse(RegExp(r'^UID (\d+):\*').firstMatch(criterio)?.group(1) ?? '') ?? 0;
    final hallados = uids.where((uid) => uid >= inicio).toList();
    return hallados.isEmpty && uids.isNotEmpty ? [uids.last] : hallados;
  }

  @override
  Future<List<({int? uid, int? peso})>> pesos(List<int> pedidos) async =>
      [for (final uid in pedidos) (uid: uid, peso: gigantes.contains(uid) ? tamanoMaximoDeCorreo + 1 : 900)];

  @override
  Future<List<CorreoRecibido>> bajar(List<int> pedidos) async {
    bajados.addAll(pedidos);
    return [
      for (final uid in pedidos)
        if (!rotos.contains(uid))
          CorreoRecibido(
            id: 'correo|$uid',
            fuente: FuenteAviso.yape,
            asunto: '',
            textos: const ['hola'],
            fecha: _desde.add(Duration(minutes: uid)),
          ),
    ];
  }
}

Future<List<TandaDeCorreos>> _leer(_Buzon buzon, {MarcaDeCorreo? marca}) =>
    tandasDeCorreo(buzon, remitentes: _remitentes, desde: _desde, marca: marca).toList();

MarcaDeCorreo _marca(int uid, {int validez = 7, String buzon = 'Todos'}) =>
    MarcaDeCorreo(buzon: buzon, validez: validez, uid: uid);

void main() {
  group('Búsqueda', () {
    test('con un remitente no lleva OR; con más, se anidan de dos en dos', () {
      String? criterio(List<String> lista) => criterioDeBusqueda(lista, desde: _desde);
      expect(criterio(['a@x.pe']), 'FROM "a@x.pe" SINCE 5-Nov-2026');
      expect(criterio(['a@x.pe', 'b@x.pe']), 'OR FROM "a@x.pe" FROM "b@x.pe" SINCE 5-Nov-2026');
      expect(
        criterio(['a@x.pe', 'b@x.pe', 'c@x.pe', 'd@x.pe']),
        'OR FROM "a@x.pe" OR FROM "b@x.pe" OR FROM "c@x.pe" FROM "d@x.pe" SINCE 5-Nov-2026',
      );
    });

    test('con cero remitentes no se busca nada', () async {
      expect(criterioDeBusqueda(const [], desde: _desde), isNull);
      final buzon = _Buzon([1, 2]);
      expect(await tandasDeCorreo(buzon, remitentes: const [], desde: _desde).toList(), isEmpty);
      expect(buzon.criterios, isEmpty);
    });

    test('con marca pide solo los números mayores', () {
      expect(criterioDeBusqueda(['a@x.pe'], desde: _desde, despuesDe: 41), 'UID 42:* FROM "a@x.pe" SINCE 5-Nov-2026');
    });

    test('una dirección con comillas, espacios, barras o saltos de línea se deja fuera', () {
      const malas = [
        'a"@x.pe',
        'a@x.pe" ALL FROM "b@x.pe',
        'a b@x.pe',
        r'a\@x.pe',
        'a@x.pe\r\nA1 DELETE INBOX',
        'a@x.pe\n',
        '{3}@x.pe',
        'sinarroba',
        '',
      ];
      for (final mala in malas) {
        expect(esDireccionSegura(mala), isFalse, reason: jsonEncode(mala));
        expect(criterioDeBusqueda([mala, 'b@x.pe'], desde: _desde), 'FROM "b@x.pe" SINCE 5-Nov-2026');
      }
      expect(criterioDeBusqueda(malas, desde: _desde), isNull);
    });

    test('todos los remitentes de la app son direcciones seguras, y se buscan todos', () {
      final criterio = criterioDeBusqueda(remitentesDeCorreo.keys, desde: _desde)!;
      for (final direccion in remitentesDeCorreo.keys) {
        expect(esDireccionSegura(direccion), isTrue);
        expect(direccion, direccion.toLowerCase(), reason: 'se compara en minúsculas');
        expect(criterio, contains('FROM "$direccion"'));
      }
    });
  });

  group('Marca de avance', () {
    test('se guarda como texto y se vuelve a leer igual', () {
      final leida = MarcaDeCorreo.desdeTexto(_marca(41, buzon: '[Gmail]/Todos | raro').texto)!;
      expect((leida.buzon, leida.validez, leida.uid), ('[Gmail]/Todos | raro', 7, 41));
    });

    test('vacía o mal escrita equivale a no tener marca', () {
      for (final texto in ['', '7', '7|41', '7|41|', 'x|41|Todos', '7|-1|Todos', '7|99999999999999999999|Todos']) {
        expect(MarcaDeCorreo.desdeTexto(texto), isNull, reason: texto);
      }
    });
  });

  group('Lectura por tandas', () {
    test('con 100 pendientes llegan los 100, del más antiguo al más nuevo', () async {
      final buzon = _Buzon([for (var i = 100; i >= 1; i--) i]); // el servidor no promete orden
      final tandas = await _leer(buzon);
      expect(tandas.length, (100 / correosPorTanda).ceil());
      expect([for (final t in tandas) ...t.correos.map((c) => c.id)], [for (var i = 1; i <= 100; i++) 'correo|$i']);
      expect(tandas.first.marca.uid, correosPorTanda);
      expect(tandas.last.marca.texto, '7|100|Todos');
    });

    test('con marca solo se bajan los posteriores', () async {
      final buzon = _Buzon([10, 20, 30, 40]);
      final tandas = await _leer(buzon, marca: _marca(20));
      expect(buzon.criterios.single, startsWith('UID 21:* '));
      expect(buzon.bajados, [30, 40]);
      expect(tandas.single.marca.uid, 40);
    });

    test('si no hay nada nuevo, el último correo que el servidor repite no se baja', () async {
      final buzon = _Buzon([10, 20]);
      expect(await _leer(buzon, marca: _marca(20)), isEmpty);
      expect(buzon.bajados, isEmpty);
    });

    test('si cambió la numeración o el buzón, la marca no sirve y se empieza de nuevo', () async {
      for (final vieja in [_marca(20, validez: 6), _marca(20, buzon: 'INBOX')]) {
        final buzon = _Buzon([1, 2, 3]);
        final tandas = await _leer(buzon, marca: vieja);
        expect(buzon.criterios.single, isNot(contains('UID')));
        expect(buzon.bajados, [1, 2, 3]);
        expect(tandas.single.marca.texto, '7|3|Todos');
      }
      // Si el servidor no dice la numeración, no se confía en ninguna marca.
      final mudo = _Buzon([1, 2], validez: 0);
      await _leer(mudo, marca: _marca(2, validez: 0));
      expect(mudo.bajados, [1, 2]);
    });

    test('los gigantes no se bajan y los rotos se cuentan, pero la marca pasa por encima', () async {
      final buzon = _Buzon([1, 2, 3, 4], gigantes: {4}, rotos: {2});
      final tanda = (await _leer(buzon)).single;
      expect(buzon.bajados, [1, 2, 3]);
      expect(tanda.correos.map((c) => c.id), ['correo|1', 'correo|3']);
      expect((tanda.gigantes, tanda.descartados, tanda.marca.uid), (1, 1, 4));

      final soloGigantes = _Buzon([5], gigantes: {5});
      expect((await _leer(soloGigantes)).single.marca.uid, 5);
      expect(soloGigantes.bajados, isEmpty);
    });
  });

  test('solo lo que dice Gmail cuenta como contraseña rechazada; un corte, no', () {
    for (final mensaje in [
      '[AUTHENTICATIONFAILED] Invalid credentials (Failure)',
      '[ALERT] Application-specific password required: https://support.google.com/... (Failure)',
    ]) {
      expect(fallaSegunElServidor(mensaje), FallaDeCorreo.claveIncorrecta);
    }
    for (final mensaje in [
      'connection lost: SocketException: Software caused connection abort',
      'timeout',
      'no server greeting received from servidor:993 within 0:00:20',
    ]) {
      expect(fallaSegunElServidor(mensaje), FallaDeCorreo.sinConexion);
    }
    for (final mensaje in ['[ALERT] Too many simultaneous connections. (Failure)', '[UNAVAILABLE] Temporary error', '']) {
      expect(fallaSegunElServidor(mensaje), FallaDeCorreo.otro);
    }
  });

  test('si Android falla al leer la contraseña guardada, se responde "no hay" sin reventar', () async {
    final mensajero = TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
    const canal = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
    final pedidos = <String>[];
    mensajero.setMockMethodCallHandler(canal, (llamada) async {
      pedidos.add(llamada.method);
      throw PlatformException(code: 'falla del almacén');
    });
    addTearDown(() => mensajero.setMockMethodCallHandler(canal, null));
    expect(await AlmacenClaveCorreoSeguro().leer(), isNull);
    expect(pedidos, ['read'], reason: 'una falla al leer no debe borrar nada');
  });

  group('Buzón de verdad contra un servidor de mentira en esta computadora', () {
    late ServerSocket servidor;
    late ImapClient cliente;
    final ordenes = <String>[];

    String correo(String de, String cuerpo, {String id = ''}) => [
          'From: Constancias <$de>',
          'Subject: Constancia',
          'Date: Thu, 05 Nov 2026 20:00:00 +0000',
          if (id.isNotEmpty) 'Message-ID: $id',
          'Content-Type: text/plain; charset=utf-8',
          '',
          cuerpo,
        ].join('\r\n');

    setUp(() async {
      ordenes.clear();
      final correos = {
        3: correo('notificaciones@yape.pe', 'primero', id: '<uno@ejemplo>'),
        8: correo('notificaciones@yape.pe.ejemplo.com', 'se hace pasar por Yape', id: '<dos@ejemplo>'),
        9: correo('BancaMovil_BN@bn.com.pe', 'tercero'),
      };
      servidor = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      servidor.listen((conexion) {
        conexion.write('* OK listo\r\n');
        utf8.decoder.bind(conexion).transform(const LineSplitter()).listen((linea) {
          final corte = linea.indexOf(' ');
          final etiqueta = linea.substring(0, corte);
          final orden = linea.substring(corte + 1);
          ordenes.add(orden);
          var respuesta = '';
          var cierre = 'OK hecho';
          if (orden.startsWith('LOGIN')) {
            if (orden.contains('anulada')) cierre = 'NO [AUTHENTICATIONFAILED] Invalid credentials (Failure)';
            if (orden.contains('corte')) {
              conexion.destroy();
              return;
            }
          } else if (orden.startsWith('LIST')) {
            respuesta = '* LIST (\\HasNoChildren) "/" "INBOX"\r\n'
                '* LIST (\\All \\HasNoChildren) "/" "[Gmail]/Todos"\r\n';
          } else if (orden.startsWith('EXAMINE')) {
            respuesta = '* 3 EXISTS\r\n* OK [UIDVALIDITY 77] ok\r\n* OK [UIDNEXT 10] ok\r\n';
            cierre = 'OK [READ-ONLY] hecho';
          } else if (orden.startsWith('UID SEARCH')) {
            respuesta = '* SEARCH 9 3 8\r\n';
          } else if (orden.contains('RFC822.SIZE')) {
            respuesta = [
              for (final (i, e) in correos.entries.indexed)
                '* ${i + 1} FETCH (UID ${e.key} RFC822.SIZE ${e.value.length})\r\n',
            ].join();
          } else if (orden.contains('BODY.PEEK[]')) {
            respuesta = [
              for (final (i, e) in correos.entries.indexed)
                '* ${i + 1} FETCH (UID ${e.key} BODY[] {${e.value.length}}\r\n${e.value})\r\n',
            ].join();
          }
          conexion.write('$respuesta$etiqueta $cierre\r\n');
        }, onError: (_) {});
      });
      cliente = ImapClient(defaultResponseTimeout: const Duration(seconds: 5));
      await cliente.connectToServer('127.0.0.1', servidor.port, isSecure: false);
    });
    tearDown(() async {
      await cliente.disconnect();
      await servidor.close();
    });

    test('abre solo lectura, no marca como leído y trae solo los remitentes exactos', () async {
      await cliente.login('ejemplo@gmail.com', 'de-prueba');
      final buzon = await BuzonImap.abrir(cliente);
      final tanda = (await tandasDeCorreo(buzon, remitentes: remitentesDeCorreo.keys, desde: _desde).toList()).single;

      expect(tanda.marca.texto, '77|9|[Gmail]/Todos');
      expect(tanda.correos.map((c) => (c.id, c.fuente)).toSet(), {
        ('correo|<uno@ejemplo>', FuenteAviso.yape),
        ('correo|uid-9', FuenteAviso.bancoNacion),
      });
      expect(tanda.descartados, 1, reason: 'el que se hacía pasar por Yape');

      expect(ordenes.where((o) => o.startsWith('EXAMINE')).length, 1);
      expect(ordenes.where((o) => RegExp(r'^(SELECT|UID STORE|STORE|APPEND|EXPUNGE)|[^K]\[\]').hasMatch(o)), isEmpty);
      expect(ordenes.singleWhere((o) => o.startsWith('UID SEARCH')),
          'UID SEARCH OR FROM "notificaciones@yape.pe" FROM "bancamovil_bn@bn.com.pe" SINCE 5-Nov-2026');
    });

    test('una contraseña anulada y un corte se distinguen con lo que responde el servidor', () async {
      Future<FallaDeCorreo> fallaAlEntrar(String clave) async {
        try {
          await cliente.login('ejemplo@gmail.com', clave);
        } on ImapException catch (error) {
          return fallaSegunElServidor(error.message ?? '');
        }
        fail('debía fallar');
      }

      expect(await fallaAlEntrar('anulada'), FallaDeCorreo.claveIncorrecta);
      expect(await fallaAlEntrar('corte'), FallaDeCorreo.sinConexion);
    });
  });
}
