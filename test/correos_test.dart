// Qué hace: PRUEBAS de las partes 3B y 3C, con un correo "de mentira". Comprueban que un
//           correo con diseño (HTML) se convierte a texto y se lee, que el correo del banco
//           se junta con su SMS (un solo movimiento), que no se registra dos veces, que la
//           publicidad se ignora, que solo cuentan los correos posteriores a conectar, y
//           que la pantalla de Correo conecta, avisa de una contraseña mala y desconecta.
//           (La conexión real con Gmail solo se puede probar con una cuenta de verdad.)
// Lenguaje: Dart (flutter_test + Drift).
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yupanapay/core/tema/app_tema.dart';
import 'package:yupanapay/datos/base_de_datos/base_de_datos.dart';
import 'package:yupanapay/datos/cliente_correo.dart';
import 'package:yupanapay/datos/registrador_avisos.dart';
import 'package:yupanapay/datos/repositorio_drift.dart';
import 'package:yupanapay/datos/texto_de_correo.dart';
import 'package:yupanapay/dominio/calculos.dart';
import 'package:yupanapay/dominio/lectores_mensajes.dart';
import 'package:yupanapay/dominio/modelos.dart';
import 'package:yupanapay/dominio/reglas_avisos.dart';
import 'package:yupanapay/ui/estado/proveedores.dart';
import 'package:yupanapay/ui/pantallas/correo_pantalla.dart';

const _yo = 'Ana Lucía Torres Ruiz';

String _correoBn({
  String beneficiario = 'LUIS PEREZ SOTO',
  String destino = 'BANCO DE CREDITO DEL PERU',
  String hora = '12:54:04',
  String operacion = '0796851',
  String tipo = 'Transferencia a Contacto',
}) =>
    '''
Su operación fue realizada con éxito
Canal empleado: App Banco de la Nación
Tipo de Operación: $tipo
Cuenta origen: Cuenta Ahorro XXXX
Banco Destino: $destino
Celular Destino: XXXX
Nombre del Beneficiario: $beneficiario
Importe transferido: S/ 4.00
Comisión Origen: Gratis
Comisión Destino: Gratis
ITF: S/ 0.00
Importe total cargado en cuenta origen: S/ 4.00
Fecha y hora de operación: 15/11/2026 $hora
Número de Transferencia: 000000000018013
Número de operación: $operacion
Medio de Seguridad: Clave Dinámica Digital
''';

const _correoYape = '''
¡Hola, ANA LUCIA TORRES R.!
¡Acabas de yapear exitosamente!
Monto de yapeo*  S/ 12.50
Yapero: ANA LUCIA TORRES R.
Tu número de celular: XXXXXXXXX447
Fecha y Hora de la operación: 15 noviembre 2026 - 6:20 p. m.
Celular del Beneficiario: XXXXXXXXX123
Nombre del Beneficiario: BODEGA DON PEPE
Nº de operación: 55667788
''';

const _smsEnviada = 'Efectuaste un(a) Transf. a Contacto en/via  Banca Movil de S/ 4.00 el 15/11/2026 12:54:05. '
    'Si no reconoces la oper. llama al 5192000 Anexo 93120';
const _yapeMio = 'Yape! ANA TORRES te envió un pago por S/ 4.00';

/// Hace de Gmail: tiene una lista de correos y una contraseña correcta.
class _GmailDePrueba implements ClienteCorreo {
  static const claveCorrecta = 'abcdefghijklmnop';
  final correos = <CorreoRecibido>[];
  bool sinInternet = false;
  int vecesQueBusco = 0;

  void _revisar(String clave) {
    if (sinInternet) throw const ErrorDeCorreo(FallaDeCorreo.sinConexion);
    if (clave.replaceAll(' ', '') != claveCorrecta) throw const ErrorDeCorreo(FallaDeCorreo.claveIncorrecta);
  }

  @override
  Future<void> probar({required String usuario, required String clave}) async => _revisar(clave);

  @override
  Future<List<CorreoRecibido>> buscar({
    required String usuario,
    required String clave,
    required DateTime desde,
  }) async {
    _revisar(clave);
    vecesQueBusco++;
    return [...correos];
  }
}

/// Guarda la contraseña en memoria (en el celular va al almacén cifrado).
class _AlmacenDePrueba implements AlmacenClaveCorreo {
  String? clave;
  @override
  Future<String?> leer() async => clave;
  @override
  Future<void> guardar(String nueva) async => clave = nueva;
  @override
  Future<void> borrar() async => clave = null;
}

void main() {
  group('Correo con diseño (HTML) a texto', () {
    test('una tabla de "etiqueta | valor" queda en renglones que el lector entiende', () {
      final filas = _correoBn(beneficiario: 'LUIS PEREZ SOTO').trim().split('\n').skip(1).map((linea) {
        final corte = linea.indexOf(': ');
        final etiqueta = linea.substring(0, corte + 1);
        final valor = linea.substring(corte + 2);
        return '<tr><td style="color:#333">$etiqueta</td><td><b>$valor</b></td></tr>';
      }).join('\r\n');
      final html = '<html><head><style>td{font-size:12px}</style></head><body>'
          '<!-- encabezado --><p>Su operaci&oacute;n fue realizada con &eacute;xito</p>'
          '<table>$filas</table></body></html>';
      final texto = htmlATexto(html.replaceAll('ó', '&oacute;').replaceAll('í', '&#237;').replaceAll('ú', '&#xFA;'));
      expect(texto, contains('Su operación fue realizada con éxito'));
      expect(texto, contains('Número de operación: 0796851'));
      expect(texto, isNot(contains('<')));
      expect(texto, isNot(contains('font-size')));
      final leido = leerCorreo(texto)!;
      expect(leido.montoCentimos, 400);
      expect(leido.persona, 'LUIS PEREZ SOTO');
      expect(leido.fecha, DateTime(2026, 11, 15, 12, 54, 4));
    });

    test('los espacios duros y los saltos <br> se ordenan', () {
      expect(htmlATexto('Monto&nbsp;de yapeo*&nbsp;&nbsp;S/ 4.00<br>Yapero: ANA<br/>'), 'Monto de yapeo* S/ 4.00\nYapero: ANA');
      expect(htmlATexto('a &amp; b &lt;c&gt; &desconocido;'), 'a & b <c> &desconocido;');
    });
  });

  group('Correos raros o enormes', () {
    test('un correo con diseño gigantesco se convierte rápido y queda recortado', () {
      final gigante = '<html><body>${'<div><b>hola &aacute; &#225; &#xE1;</b></div>' * 200000}</body></html>';
      expect(gigante.length > 5 * 1000 * 1000, isTrue);
      final reloj = Stopwatch()..start();
      final texto = htmlATexto(gigante);
      expect(reloj.elapsed < const Duration(seconds: 5), isTrue);
      expect(texto.length <= largoMaximoDeTextoDeCorreo, isTrue);
    });

    test('etiquetas sin cerrar, códigos de letra inventados y basura no hacen fallar', () {
      for (final raro in [
        '<<<<<<<<<<>>>>>>>',
        '<div <div <div <style>sin cerrar',
        '&#99999999999999999999; &#x110000; &#0; &#xD800; &noexiste; &',
        '<!-- comentario sin cerrar ${'x' * 5000}',
        String.fromCharCodes(List.filled(3000, 0)),
        '${'<' * 50000}${'>' * 50000}',
      ]) {
        expect(() => htmlATexto(raro), returnsNormally);
        expect(() => leerCorreo(htmlATexto(raro)), returnsNormally);
      }
    });

    test('un texto enorme no cuelga a los lectores ni al registro', () async {
      final bd = BaseDeDatos(NativeDatabase.memory());
      addTearDown(bd.close);
      final enorme = '${'Monto de yapeo* S/ 12.50 Nombre del Beneficiario: ' * 60000}fin';
      expect(enorme.length > 2 * 1000 * 1000, isTrue);
      final reloj = Stopwatch()..start();
      final resultado = await RegistradorAvisos(bd).procesar(
        texto: enorme,
        recibidoEn: DateTime(2026, 11, 15),
        idAndroid: 'gigante',
        esCorreo: true,
      );
      expect(reloj.elapsed < const Duration(seconds: 5), isTrue);
      expect(resultado, isNot(ResultadoAviso.registrado));
      expect(await RepositorioDrift(bd).obtenerMovimientos(), isEmpty);
    });

    test('solo se descargan los correos que no pasan del tope de tamaño', () {
      expect(
        idsDeCorreosLivianos([
          (uid: 1, peso: 40 * 1024),
          (uid: 2, peso: tamanoMaximoDeCorreo),
          (uid: 3, peso: tamanoMaximoDeCorreo + 1),
          (uid: 4, peso: 30 * 1024 * 1024),
          (uid: 5, peso: null),
          (uid: null, peso: 10),
        ]),
        [1, 2],
      );
    });

    test('el nombre que llega en un aviso se guarda recortado y sin saltos de línea', () async {
      final bd = BaseDeDatos(NativeDatabase.memory());
      addTearDown(bd.close);
      final repo = RepositorioDrift(bd);
      await repo.guardarMovimiento(Movimiento(
        id: 'largo',
        tipo: TipoMovimiento.gasto,
        montoCentimos: 100,
        categoriaId: 'comida',
        fecha: DateTime(2026, 11, 15),
        metodo: MetodoPago.efectivo,
        nota: 'a' * 5000,
        comercio: 'Bodega\nDon\tPepe ${'x' * 5000}',
      ));
      final guardado = (await repo.obtenerMovimientos()).single;
      expect(guardado.nota.length, largoMaximoDeTexto);
      expect(guardado.comercio.length, largoMaximoDeTexto);
      expect(guardado.comercio.startsWith('Bodega Don Pepe'), isTrue);
    });
  });

  group('Reglas: juntar el correo con los otros avisos', () {
    late BaseDeDatos bd;
    late RegistradorAvisos registrador;
    final llegada = DateTime(2026, 11, 15, 12, 54, 30);

    setUp(() {
      bd = BaseDeDatos(NativeDatabase.memory());
      registrador = RegistradorAvisos(bd);
    });
    tearDown(() => bd.close());

    Future<ResultadoAviso> sms(String texto, {DateTime? cuando}) =>
        registrador.procesar(texto: texto, recibidoEn: cuando ?? llegada, miNombre: _yo);
    Future<ResultadoAviso> correo(String texto, {String id = 'correo|1', DateTime? cuando}) =>
        registrador.procesar(texto: texto, recibidoEn: cuando ?? llegada, idAndroid: id, miNombre: _yo, esCorreo: true);
    Future<List<Movimiento>> movimientos() => RepositorioDrift(bd).obtenerMovimientos();

    test('SMS y después su correo: un solo gasto, que gana el nombre del beneficiario', () async {
      expect(await sms(_smsEnviada), ResultadoAviso.registrado);
      expect(await correo(_correoBn()), ResultadoAviso.unidoConOtro);
      final m = (await movimientos()).single;
      expect(m.tipo, TipoMovimiento.gasto);
      expect(m.comercio, 'LUIS PEREZ SOTO');
      expect(m.nota, 'Transferencia a LUIS PEREZ SOTO');
      expect(m.entreMisCuentas, isFalse);
      expect(totalGastos(await movimientos()), 400);
    });

    test('primero el correo y después el SMS: también queda uno solo', () async {
      expect(await correo(_correoBn()), ResultadoAviso.registrado);
      expect((await movimientos()).single.origen, OrigenDato.correo);
      expect(await sms(_smsEnviada), ResultadoAviso.unidoConOtro);
      expect((await movimientos()).length, 1);
      expect(totalGastos(await movimientos()), 400);
    });

    test('si el correo dice que el beneficiario soy yo, queda "entre mis cuentas"', () async {
      await sms(_smsEnviada);
      await correo(_correoBn(beneficiario: 'ANA LUCIA TORRES RUI', destino: 'YAPE'));
      final m = (await movimientos()).single;
      expect(m.entreMisCuentas, isTrue);
      expect(m.nota, notaBancoAYape);
      expect(totalGastos(await movimientos()), 0);
    });

    test('a otra cuenta mía que no es Yape: no cuenta, con su propia nota', () async {
      await sms(_smsEnviada);
      await correo(_correoBn(beneficiario: 'ANA LUCIA TORRES RUI'));
      expect((await movimientos()).single.nota, notaAOtraCuentaMia);
    });

    test('los tres avisos de un envío a mi Yape (SMS, Yape y correo) dan UN movimiento', () async {
      await sms(_smsEnviada);
      expect(await sms(_yapeMio), ResultadoAviso.unidoConOtro);
      expect(await correo(_correoBn(beneficiario: 'ANA LUCIA TORRES RUI', destino: 'YAPE')), ResultadoAviso.unidoConOtro);
      final lista = await movimientos();
      expect(lista.length, 1);
      expect(lista.single.entreMisCuentas, isTrue);
      expect(totalGastos(lista) + totalIngresos(lista), 0);
    });

    test('dos envíos del mismo monto: cada correo se junta con su propio SMS', () async {
      const segundoSms = 'Efectuaste un(a) Transf. a Contacto en/via  Banca Movil de S/ 4.00 el 15/11/2026 12:56:10. '
          'Si no reconoces la oper. llama al 5192000 Anexo 93120';
      await sms(_smsEnviada);
      await sms(segundoSms);
      // Llegan al revés a propósito: primero el correo del segundo envío.
      await correo(_correoBn(beneficiario: 'ROSA DIAZ', hora: '12:56:09', operacion: '222'), id: 'correo|2');
      await correo(_correoBn(beneficiario: 'LUIS PEREZ SOTO', operacion: '111'), id: 'correo|1');
      final lista = await movimientos();
      expect(lista.length, 2);
      expect(lista.firstWhere((m) => m.fecha.minute == 54).comercio, 'LUIS PEREZ SOTO');
      expect(lista.firstWhere((m) => m.fecha.minute == 56).comercio, 'ROSA DIAZ');
    });

    test('si ya revisé el movimiento, el correo no me cambia nada', () async {
      await sms(_smsEnviada);
      final repo = RepositorioDrift(bd);
      final mio = (await movimientos()).single;
      await repo.editarMovimiento(mio.copyWith(nota: 'Pasaje', categoriaId: 'transporte', porRevisar: false));
      expect(await correo(_correoBn()), ResultadoAviso.unidoConOtro);
      final m = (await movimientos()).single;
      expect(m.nota, 'Pasaje');
      expect(m.categoriaId, 'transporte');
    });

    test('el mismo correo dos veces, o con el mismo número de operación, no se repite', () async {
      await correo(_correoYape, id: 'correo|a');
      expect(await correo(_correoYape, id: 'correo|a'), ResultadoAviso.repetido);
      expect(await correo(_correoYape, id: 'correo|otro-id'), ResultadoAviso.repetido);
      expect((await movimientos()).length, 1);
    });

    test('el correo de Yape queda como gasto por revisar, con origen "correo"', () async {
      expect(await correo(_correoYape, cuando: DateTime(2026, 11, 15, 18, 21)), ResultadoAviso.registrado);
      final m = (await movimientos()).single;
      expect(m.tipo, TipoMovimiento.gasto);
      expect(m.montoCentimos, 1250);
      expect(m.metodo, MetodoPago.yapePlin);
      expect(m.origen, OrigenDato.correo);
      expect(m.fecha, DateTime(2026, 11, 15, 18, 20));
      expect(m.nota, 'Yape a BODEGA DON PEPE');
      expect(m.porRevisar, isTrue);
    });

    test('la publicidad se ignora; un correo de operación que no se entiende sí se avisa', () async {
      expect(await correo('¡Gana premios yapeando esta semana! Participa aquí.'), ResultadoAviso.ignorado);
      expect(await registrador.noEntendidos(), isEmpty);
      expect(await correo(_correoBn(tipo: 'Pago de Servicios'), id: 'correo|9'), ResultadoAviso.noEntendido);
      expect((await registrador.noEntendidos()).single.texto, contains('Pago de Servicios'));
      expect(await movimientos(), isEmpty);
    });
  });

  group('Pago con Yape anotado a mano y luego llega su correo', () {
    late BaseDeDatos bd;
    late RegistradorAvisos registrador;
    // El correo de ejemplo es de S/ 12.50, el 15 de noviembre a las 6:20 p. m.
    Movimiento manual(String id, {int centimos = 1250, int dia = 15, MetodoPago metodo = MetodoPago.yapePlin}) =>
        Movimiento(
          id: id,
          tipo: TipoMovimiento.gasto,
          montoCentimos: centimos,
          categoriaId: 'comida',
          fecha: DateTime(2026, 11, dia, 9),
          metodo: metodo,
        );
    Future<ResultadoAviso> llegaCorreo({String id = 'c1', String operacion = '55667788'}) => registrador.procesar(
          texto: _correoYape.replaceAll('55667788', operacion),
          recibidoEn: DateTime(2026, 11, 15, 18, 25),
          idAndroid: id,
          esCorreo: true,
        );

    setUp(() {
      bd = BaseDeDatos(NativeDatabase.memory());
      registrador = RegistradorAvisos(bd);
    });
    tearDown(() => bd.close());

    test('exactamente uno igual ese día: se juntan y se conserva la categoría', () async {
      final repo = RepositorioDrift(bd);
      await repo.guardarMovimiento(manual('m1'));
      expect(await llegaCorreo(), ResultadoAviso.unidoConOtro);
      final movimientos = await repo.obtenerMovimientos();
      expect(movimientos.length, 1);
      expect(movimientos.single.categoriaId, 'comida');
      expect(movimientos.single.porRevisar, isFalse);
      expect(movimientos.single.origen, OrigenDato.manual);
      // Como no se había escrito a quién se pagó, se completa con lo que dice el correo.
      expect(movimientos.single.comercio, 'BODEGA DON PEPE');
      // El mismo correo otra vez no cambia nada.
      expect(await llegaCorreo(id: 'c1'), ResultadoAviso.repetido);
      expect((await repo.obtenerMovimientos()).length, 1);
    });

    test('dos iguales ese día: no adivina, registra uno nuevo "por revisar"', () async {
      final repo = RepositorioDrift(bd);
      await repo.guardarMovimiento(manual('m1'));
      await repo.guardarMovimiento(manual('m2'));
      expect(await llegaCorreo(), ResultadoAviso.registrado);
      final movimientos = await repo.obtenerMovimientos();
      expect(movimientos.length, 3);
      expect(movimientos.where((m) => m.porRevisar).length, 1);
    });

    test('otro monto, otro día u otro método de pago: no se junta', () async {
      final repo = RepositorioDrift(bd);
      await repo.guardarMovimiento(manual('monto', centimos: 1300));
      await repo.guardarMovimiento(manual('dia', dia: 14));
      await repo.guardarMovimiento(manual('metodo', metodo: MetodoPago.efectivo));
      expect(await llegaCorreo(), ResultadoAviso.registrado);
      expect((await repo.obtenerMovimientos()).length, 4);
    });

    test('dos pagos iguales el mismo día, uno anotado a mano: el segundo correo crea otro', () async {
      final repo = RepositorioDrift(bd);
      await repo.guardarMovimiento(manual('m1'));
      expect(await llegaCorreo(), ResultadoAviso.unidoConOtro);
      expect(await llegaCorreo(id: 'c2', operacion: '55667799'), ResultadoAviso.registrado);
      expect((await repo.obtenerMovimientos()).length, 2);
    });
  });

  test('una base de datos de la versión 3 se actualiza a la 4 y sigue funcionando', () async {
    final bd = BaseDeDatos(
      NativeDatabase.memory(
        setup: (cruda) {
          cruda.execute('''
            CREATE TABLE movimientos (
              id TEXT NOT NULL, tipo TEXT NOT NULL, monto_centimos INTEGER NOT NULL,
              moneda TEXT NOT NULL, categoria_id TEXT NOT NULL, fecha INTEGER NOT NULL,
              metodo TEXT NOT NULL, nota TEXT NOT NULL DEFAULT '',
              comercio TEXT NOT NULL DEFAULT '', banco TEXT NULL, origen TEXT NOT NULL,
              es_gasto_fijo INTEGER NOT NULL DEFAULT 0 CHECK (es_gasto_fijo IN (0, 1)),
              por_revisar INTEGER NOT NULL DEFAULT 0 CHECK (por_revisar IN (0, 1)),
              entre_mis_cuentas INTEGER NOT NULL DEFAULT 0 CHECK (entre_mis_cuentas IN (0, 1)),
              PRIMARY KEY (id));
          ''');
          cruda.execute('''
            CREATE TABLE categorias (
              id TEXT NOT NULL, nombre TEXT NOT NULL, icono_clave TEXT NOT NULL,
              color INTEGER NOT NULL, tipo TEXT NOT NULL, orden INTEGER NOT NULL DEFAULT 0,
              PRIMARY KEY (id));
          ''');
          cruda.execute('CREATE TABLE preferencias (clave TEXT NOT NULL, valor TEXT NOT NULL, PRIMARY KEY (clave));');
          cruda.execute('''
            CREATE TABLE avisos (
              id TEXT NOT NULL, id_android TEXT NULL, fuente TEXT NULL,
              sena TEXT NOT NULL DEFAULT '', texto_original TEXT NOT NULL DEFAULT '',
              recibido_en INTEGER NOT NULL,
              reconocido INTEGER NOT NULL CHECK (reconocido IN (0, 1)),
              movimiento_id TEXT NULL, PRIMARY KEY (id));
          ''');
          cruda.execute(
            "INSERT INTO avisos (id, id_android, fuente, recibido_en, reconocido) "
            "VALUES ('viejo', 'n1', 'yape', 1794000000, 1);",
          );
          cruda.execute('PRAGMA user_version = 3;');
        },
      ),
    );
    addTearDown(bd.close);
    final registrador = RegistradorAvisos(bd);
    // El aviso anterior sigue recordado (no se registra otra vez)...
    final repetido = await registrador.procesar(
      texto: _yapeMio,
      recibidoEn: DateTime(2026, 11, 15),
      idAndroid: 'n1',
    );
    expect(repetido, ResultadoAviso.repetido);
    // ...y los nuevos ya guardan su formato.
    await registrador.procesar(texto: _correoYape, recibidoEn: DateTime(2026, 11, 15), idAndroid: 'c1', esCorreo: true);
    final filas = await bd.select(bd.avisos).get();
    expect(filas.firstWhere((a) => a.id == 'viejo').formato, isNull);
    expect(filas.firstWhere((a) => a.idAndroid == 'c1').formato, FormatoAviso.correoYapePagoEnviado);
  });

  group('Leer el correo conectado', () {
    late BaseDeDatos bd;
    late _GmailDePrueba gmail;
    late _AlmacenDePrueba almacen;
    late ProviderContainer app;

    setUp(() {
      bd = BaseDeDatos(NativeDatabase.memory());
      gmail = _GmailDePrueba();
      almacen = _AlmacenDePrueba();
      app = ProviderContainer(
        overrides: [
          baseDeDatosProvider.overrideWithValue(bd),
          clienteCorreoProvider.overrideWithValue(gmail),
          almacenClaveCorreoProvider.overrideWithValue(almacen),
          ajustesInicialesProvider.overrideWithValue(const Ajustes(nombreCompleto: _yo)),
        ],
      );
    });
    tearDown(() async {
      app.dispose();
      await bd.close();
    });

    CorreoRecibido llego(String id, String texto, DateTime fecha, {FuenteAviso fuente = FuenteAviso.yape}) =>
        CorreoRecibido(id: 'correo|$id', fuente: fuente, asunto: 'Constancia', textos: [texto], fecha: fecha);

    test('sin correo conectado no se busca nada', () async {
      expect(await app.read(accionesAvisosProvider).recogerCorreos(), isNull);
      expect(gmail.vecesQueBusco, 0);
    });

    test('con una contraseña mala no se conecta ni se guarda nada', () async {
      await expectLater(
        app.read(accionesAvisosProvider).conectarCorreo('ana@gmail.com', 'incorrecta'),
        throwsA(isA<ErrorDeCorreo>().having((e) => e.falla, 'falla', FallaDeCorreo.claveIncorrecta)),
      );
      expect(almacen.clave, isNull);
      expect(app.read(ajustesProvider).tieneCorreo, isFalse);
    });

    test('al conectar se guarda la contraseña aparte y solo cuentan los correos nuevos', () async {
      final acciones = app.read(accionesAvisosProvider);
      await acciones.conectarCorreo(' ana@gmail.com ', 'abcd efgh ijkl mnop');
      expect(almacen.clave, 'abcd efgh ijkl mnop');
      final ajustes = app.read(ajustesProvider);
      expect(ajustes.correoUsuario, 'ana@gmail.com');
      expect(ajustes.paraGuardar().values, isNot(contains('abcd efgh ijkl mnop')), reason: 'la contraseña no va en los ajustes');

      final ahora = DateTime.now();
      gmail.correos.add(llego('viejo', _correoYape, ahora.subtract(const Duration(hours: 3))));
      gmail.correos.add(llego('nuevo', _correoYape.replaceFirst('55667788', '99887766'), ahora.add(const Duration(minutes: 1))));
      expect(await acciones.recogerCorreos(), 1);
      final lista = await RepositorioDrift(bd).obtenerMovimientos();
      expect(lista.single.montoCentimos, 1250);

      // Enseguida no vuelve a consultar (espera 5 minutos), salvo que se pida.
      expect(await acciones.recogerCorreos(), isNull);
      expect(await acciones.recogerCorreos(aunqueSeaPronto: true), 0);
      expect(gmail.vecesQueBusco, 2);
    });

    test('de las dos versiones de un correo se usa la que el lector entiende', () async {
      final acciones = app.read(accionesAvisosProvider);
      await acciones.conectarCorreo('ana@gmail.com', 'abcdefghijklmnop');
      gmail.correos.add(CorreoRecibido(
        id: 'correo|x',
        fuente: FuenteAviso.yape,
        asunto: 'Yapeo',
        textos: ['Mira este correo en tu navegador.', _correoYape],
        fecha: DateTime.now().add(const Duration(minutes: 1)),
      ));
      expect(await acciones.recogerCorreos(), 1);
    });

    test('si apagué Yape en Registro automático, sus correos tampoco se anotan', () async {
      final acciones = app.read(accionesAvisosProvider);
      await acciones.conectarCorreo('ana@gmail.com', 'abcdefghijklmnop');
      await app.read(ajustesProvider.notifier).cambiarLeerFuente(FuenteAviso.yape, false);
      gmail.correos.add(llego('y', _correoYape, DateTime.now().add(const Duration(minutes: 1))));
      expect(await acciones.recogerCorreos(), 0);
      expect(await RepositorioDrift(bd).obtenerMovimientos(), isEmpty);
    });

    test('sin internet: al abrir la app falla en silencio; si lo pido yo, avisa', () async {
      final acciones = app.read(accionesAvisosProvider);
      await acciones.conectarCorreo('ana@gmail.com', 'abcdefghijklmnop');
      gmail.sinInternet = true;
      expect(await acciones.recogerCorreos(), isNull);
      await expectLater(
        acciones.recogerCorreos(aunqueSeaPronto: true),
        throwsA(isA<ErrorDeCorreo>().having((e) => e.falla, 'falla', FallaDeCorreo.sinConexion)),
      );
    });

    test('al desconectar se borra la contraseña y se deja de leer', () async {
      final acciones = app.read(accionesAvisosProvider);
      await acciones.conectarCorreo('ana@gmail.com', 'abcdefghijklmnop');
      await acciones.desconectarCorreo();
      expect(almacen.clave, isNull);
      expect(app.read(ajustesProvider).tieneCorreo, isFalse);
      expect(await acciones.recogerCorreos(aunqueSeaPronto: true), isNull);
    });
  });

  group('Pantalla de Correo', () {
    Future<void> esperar(WidgetTester tester) async {
      for (var i = 0; i < 6; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
        await tester.pump(const Duration(milliseconds: 300));
      }
    }

    Future<_AlmacenDePrueba> montar(WidgetTester tester, _GmailDePrueba gmail) async {
      tester.view.physicalSize = const Size(320, 640) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final bd = BaseDeDatos(NativeDatabase.memory());
      addTearDown(bd.close);
      final almacen = _AlmacenDePrueba();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            baseDeDatosProvider.overrideWithValue(bd),
            clienteCorreoProvider.overrideWithValue(gmail),
            almacenClaveCorreoProvider.overrideWithValue(almacen),
          ],
          child: MaterialApp(
            theme: construirTema(Brightness.light, usarNunito: false),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.3)),
              child: child!,
            ),
            home: const CorreoPantalla(),
          ),
        ),
      );
      await esperar(tester);
      expect(tester.takeException(), isNull);
      return almacen;
    }

    Future<void> escribirYConectar(WidgetTester tester, String clave) async {
      final lista = find.byType(Scrollable).first;
      await tester.dragUntilVisible(find.text('Tu correo de Gmail'), lista, const Offset(0, -200));
      await tester.enterText(find.byType(TextField).at(0), 'ana@gmail.com');
      await tester.enterText(find.byType(TextField).at(1), clave);
      await tester.pump();
      await tester.dragUntilVisible(find.text('Conectar'), lista, const Offset(0, -200));
      await tester.pump();
      await tester.tap(find.text('Conectar'));
      await esperar(tester);
      expect(tester.takeException(), isNull);
    }

    testWidgets('explica qué hace, y con una contraseña mala avisa en simple', (tester) async {
      final almacen = await montar(tester, _GmailDePrueba());
      expect(find.text('Sin conectar'), findsOneWidget);
      await escribirYConectar(tester, 'la de mi gmail');
      await tester.dragUntilVisible(
        find.textContaining('Gmail no aceptó'),
        find.byType(Scrollable).first,
        const Offset(0, 200),
      );
      expect(almacen.clave, isNull);
    });

    testWidgets('con la contraseña correcta queda conectado y se puede desconectar', (tester) async {
      final almacen = await montar(tester, _GmailDePrueba());
      await escribirYConectar(tester, 'abcd efgh ijkl mnop');
      final lista = find.byType(Scrollable).first;
      await tester.dragUntilVisible(find.text('Conectado'), lista, const Offset(0, 200));
      expect(find.text('ana@gmail.com'), findsOneWidget);
      expect(almacen.clave, isNotNull);
      await tester.dragUntilVisible(find.text('Desconectar'), lista, const Offset(0, -200));
      await tester.pump();
      await tester.tap(find.text('Desconectar'));
      await esperar(tester);
      expect(almacen.clave, isNull);
      expect(tester.takeException(), isNull);
    });
  });
}
