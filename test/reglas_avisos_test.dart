// Qué hace: PRUEBAS de las reglas de la parte 2C: reconocer el nombre del dueño de la app,
//           no registrar dos veces el mismo aviso, unir el SMS del banco con la
//           notificación de Yape de un mismo envío, y guardar aparte lo que no se entiende.
//           Los mensajes tienen el formato real; los nombres son inventados.
// Lenguaje: Dart (flutter_test + Drift).
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yupanapay/datos/base_de_datos/base_de_datos.dart';
import 'package:yupanapay/datos/registrador_avisos.dart';
import 'package:yupanapay/datos/repositorio_drift.dart';
import 'package:yupanapay/dominio/calculos.dart';
import 'package:yupanapay/dominio/lectores_mensajes.dart';
import 'package:yupanapay/dominio/modelos.dart';
import 'package:yupanapay/dominio/reglas_avisos.dart';

const _yo = 'Ana Lucía Torres Ruiz';

// Mismo formato que los mensajes reales de Ismael.
const _yapeDeOtro = 'Luis Per* te envió un pago por S/ 22.1. El cód. de seguridad es: 556';
const _yapeMioDesdeBanco = 'Yape! ANA TORRES te envió un pago por S/ 4.00';
const _yapeDeOtroDesdeBanco = 'Yape! LUIS PEREZ te envió un pago por S/ 4.00';
const _bnRecibidaMia =
    'Has recibido una transferencia por S/ 24.00 de ANA LUCIA TORRES RUIZ desde BANCO DE CREDITO DEL PERU.';
const _bnRecibidaDeOtro =
    'Has recibido una transferencia por S/ 24.00 de LUIS PEREZ SOTO desde BANCO DE CREDITO DEL PERU.';
const _bnEnviada4 = 'Efectuaste un(a) Transf. a Contacto en/via  Banca Movil de S/ 4.00 el 15/11/2026 12:54:05. '
    'Si no reconoces la oper. llama al 5192000 Anexo 93120';
const _bnEnviada53 = 'Efectuaste un(a) Transf. a Contacto en/via  Banca Movil de S/ 53.00 el 08/11/2026 15:30:08. '
    'Si no reconoces la oper. llama al 5192000 Anexo 93120';

void main() {
  test('el monto del mensaje se saca de su seña guardada, y de una seña sin monto no se inventa', () {
    expect(montoDeSena('bn-enviada|400|2026-11-15T12:54:04.000'), 400);
    expect(montoDeSena('yape-codigo|LUIS PER*|2210|556'), 2210);
    expect(montoDeSena('correoBnTransferenciaEnviada|0796851|monto=400'), 400);
    expect(montoDeSena('|monto=2400'), 2400);
    expect(montoDeSena('correoBnTransferenciaEnviada|0796851'), isNull);
    expect(montoDeSena(null), isNull);
  });

  group('¿Es mi nombre?', () {
    test('lo reconoce aunque el banco lo escriba distinto', () {
      expect(esMiNombre('ANA LUCIA TORRES RUIZ', _yo), isTrue);
      expect(esMiNombre('ANA TORRES', _yo), isTrue);
      expect(esMiNombre('ana torres', _yo), isTrue);
      expect(esMiNombre('Ana Tor*', _yo), isTrue);
      expect(esMiNombre('ANA LUCÍA TORRES', 'ana lucia torres ruiz'), isTrue);
    });

    test('no confunde a otra persona, aunque comparta un apellido o un nombre', () {
      expect(esMiNombre('LUIS TORRES', _yo), isFalse);
      expect(esMiNombre('ANA PEREZ', _yo), isFalse);
      expect(esMiNombre('Mateo Tor*', _yo), isFalse);
      expect(esMiNombre('ANA LUCIA TORRES RUIZ GOMEZ', _yo), isFalse);
    });

    test('el banco corta el nombre a 30 letras: la última palabra puede quedar en dos', () {
      const largo = 'Ana Marcela Fernanda Torres Bravo';
      expect(esMiNombre('ANA MARCELA FERNANDA TORRES BR', largo), isTrue);
      expect(esMiNombre('ANA TORRES BR', largo), isFalse, reason: 'un nombre corto no viene cortado');
    });

    test('con una sola palabra no alcanza, y sin mi nombre guardado nunca coincide', () {
      expect(esMiNombre('ANA', _yo), isFalse);
      expect(esMiNombre('ANA TORRES', ''), isFalse);
      expect(esMiNombre('ANA TORRES', 'Ana'), isFalse);
      expect(esMiNombre('', _yo), isFalse);
    });
  });

  group('Registrador', () {
    late BaseDeDatos bd;
    late RegistradorAvisos registrador;
    final llegada = DateTime(2026, 11, 15, 12, 54, 30);

    setUp(() {
      bd = BaseDeDatos(NativeDatabase.memory());
      registrador = RegistradorAvisos(bd);
    });
    tearDown(() => bd.close());

    Future<ResultadoAviso> llega(String texto, {DateTime? cuando, String? idAndroid, FuenteAviso? fuente}) =>
        registrador.procesar(
          texto: texto,
          recibidoEn: cuando ?? llegada,
          idAndroid: idAndroid,
          fuente: fuente,
          miNombre: _yo,
        );
    Future<List<Movimiento>> movimientos() => RepositorioDrift(bd).obtenerMovimientos();

    test('un Yape de otra persona queda como ingreso "por revisar" y cuenta en los totales', () async {
      expect(await llega(_yapeDeOtro), ResultadoAviso.registrado);
      final m = (await movimientos()).single;
      expect(m.tipo, TipoMovimiento.ingreso);
      expect(m.montoCentimos, 2210);
      expect(m.porRevisar, isTrue);
      expect(m.entreMisCuentas, isFalse);
      expect(m.categoriaId, 'otros_ingresos');
      expect(m.metodo, MetodoPago.yapePlin);
      expect(m.origen, OrigenDato.notificacion);
      expect(m.nota, 'Yape de Luis Per*');
      expect(m.fecha, llegada);
      expect(totalIngresos(await movimientos()), 2210);
    });

    test('una transferencia enviada queda como gasto "por revisar", con la fecha del mensaje', () async {
      expect(await llega(_bnEnviada53), ResultadoAviso.registrado);
      final m = (await movimientos()).single;
      expect(m.tipo, TipoMovimiento.gasto);
      expect(m.montoCentimos, 5300);
      expect(m.fecha, DateTime(2026, 11, 8, 15, 30, 8));
      expect(m.categoriaId, 'otros');
      expect(m.metodo, MetodoPago.bancoNacion);
      expect(totalGastos(await movimientos()), 5300);
    });

    test('una transferencia recibida con mi nombre es "entre mis cuentas" y no cuenta', () async {
      expect(await llega(_bnRecibidaMia), ResultadoAviso.registradoEntreMisCuentas);
      final m = (await movimientos()).single;
      expect(m.entreMisCuentas, isTrue);
      expect(m.porRevisar, isTrue);
      expect(totalIngresos(await movimientos()), 0);
    });

    test('la misma transferencia, pero de otra persona, sí es ingreso', () async {
      expect(await llega(_bnRecibidaDeOtro), ResultadoAviso.registrado);
      expect(totalIngresos(await movimientos()), 2400);
    });

    test('sin mi nombre guardado, nada se marca "entre mis cuentas"', () async {
      final resultado = await registrador.procesar(texto: _bnRecibidaMia, recibidoEn: llegada);
      expect(resultado, ResultadoAviso.registrado);
    });

    group('de mi banco a mi Yape (dos avisos, un solo movimiento)', () {
      test('primero el SMS del banco y después Yape', () async {
        expect(await llega(_bnEnviada4), ResultadoAviso.registrado);
        expect(totalGastos(await movimientos()), 400, reason: 'mientras no llega su pareja, cuenta como gasto');
        expect(await llega(_yapeMioDesdeBanco), ResultadoAviso.unidoConOtro);
        final m = (await movimientos()).single;
        expect(m.entreMisCuentas, isTrue);
        expect(m.nota, notaBancoAYape);
        expect(totalGastos(await movimientos()), 0);
        expect(totalIngresos(await movimientos()), 0);
      });

      test('primero Yape y después el SMS del banco', () async {
        expect(await llega(_yapeMioDesdeBanco), ResultadoAviso.registradoEntreMisCuentas);
        expect(await llega(_bnEnviada4), ResultadoAviso.unidoConOtro);
        final m = (await movimientos()).single;
        expect(m.entreMisCuentas, isTrue);
        expect(m.nota, notaBancoAYape);
        expect(totalGastos(await movimientos()), 0);
      });

      test('si el Yape es de otra persona, no se une: son un gasto y un ingreso', () async {
        await llega(_bnEnviada4);
        expect(await llega(_yapeDeOtroDesdeBanco), ResultadoAviso.registrado);
        expect((await movimientos()).length, 2);
        expect(totalGastos(await movimientos()), 400);
        expect(totalIngresos(await movimientos()), 400);
      });

      test('si pasaron más de 5 minutos, no se une', () async {
        await llega(_bnEnviada4);
        final tarde = DateTime(2026, 11, 15, 13, 10);
        expect(await llega(_yapeMioDesdeBanco, cuando: tarde), ResultadoAviso.registradoEntreMisCuentas);
        expect((await movimientos()).length, 2);
        expect(totalGastos(await movimientos()), 400);
      });

      test('si el monto es distinto, no se une', () async {
        await llega(_bnEnviada53, cuando: DateTime(2026, 11, 8, 15, 30, 20));
        final resultado = await llega(_yapeMioDesdeBanco, cuando: DateTime(2026, 11, 8, 15, 30, 40));
        expect(resultado, ResultadoAviso.registradoEntreMisCuentas);
        expect((await movimientos()).length, 2);
      });

      test('dos envíos seguidos del mismo monto forman dos parejas, no una de tres', () async {
        const segundoEnvio = 'Efectuaste un(a) Transf. a Contacto en/via  Banca Movil de S/ 4.00 el 15/11/2026 12:55:40. '
            'Si no reconoces la oper. llama al 5192000 Anexo 93120';
        await llega(_bnEnviada4);
        expect(await llega(_yapeMioDesdeBanco, idAndroid: 'n1'), ResultadoAviso.unidoConOtro);
        await llega(segundoEnvio);
        expect(await llega(_yapeMioDesdeBanco, idAndroid: 'n2'), ResultadoAviso.unidoConOtro);
        final lista = await movimientos();
        expect(lista.length, 2);
        expect(lista.every((m) => m.entreMisCuentas), isTrue);
      });
    });

    group('repetidos', () {
      test('la misma transferencia enviada dos veces se registra una sola, aunque pase tiempo', () async {
        await llega(_bnEnviada53);
        expect(await llega(_bnEnviada53, cuando: llegada.add(const Duration(days: 3))), ResultadoAviso.repetido);
        expect((await movimientos()).length, 1);
      });

      test('el mismo Yape con código, dentro de una hora, se registra una sola vez', () async {
        await llega(_yapeDeOtro);
        expect(await llega(_yapeDeOtro, cuando: llegada.add(const Duration(minutes: 10))), ResultadoAviso.repetido);
        expect((await movimientos()).length, 1);
      });

      test('el mismo Yape con código, otro día, es otro pago', () async {
        await llega(_yapeDeOtro);
        expect(await llega(_yapeDeOtro, cuando: llegada.add(const Duration(days: 1))), ResultadoAviso.registrado);
        expect((await movimientos()).length, 2);
      });

      test('si Android entrega la misma notificación dos veces, se registra una sola', () async {
        expect(await llega(_bnRecibidaDeOtro, idAndroid: 'sms-1'), ResultadoAviso.registrado);
        expect(await llega(_bnRecibidaDeOtro, idAndroid: 'sms-1'), ResultadoAviso.repetido);
        expect((await movimientos()).length, 1);
      });

      test('dos avisos iguales sin hora ni código pueden ser dos pagos: se registran ambos', () async {
        expect(await llega(_bnRecibidaDeOtro, idAndroid: 'sms-1'), ResultadoAviso.registrado);
        expect(await llega(_bnRecibidaDeOtro, idAndroid: 'sms-2'), ResultadoAviso.registrado);
        final lista = await movimientos();
        expect(lista.length, 2);
        expect(lista.every((m) => m.porRevisar), isTrue);
      });
    });

    group('mensajes que no entendí', () {
      const raro = 'Efectuaste un(a) Retiro en/via Cajero de S/ 50.00 el 08/11/2026 15:30:08.';

      test('no se registra ningún movimiento y queda en la lista, con su texto', () async {
        expect(await llega(raro, fuente: FuenteAviso.bancoNacion), ResultadoAviso.noEntendido);
        expect(await movimientos(), isEmpty);
        final pendiente = (await registrador.noEntendidos()).single;
        expect(pendiente.texto, raro);
        expect(pendiente.fuente, FuenteAviso.bancoNacion);
        expect(pendiente.recibidoEn, llegada);
      });

      test('el mismo texto no se guarda dos veces', () async {
        await llega(raro);
        expect(await llega(raro), ResultadoAviso.noEntendidoRepetido);
        expect((await registrador.noEntendidos()).length, 1);
      });

      test('solo se guarda si trae un monto; una promoción con dos no pregunta', () async {
        for (final texto in [
          '¡Yapea y gana premios esta semana!',
          'Promo inventada: gana S/ 50.00 o S/ 20.00 este mes',
          'Promo inventada sin comisión: gana S/ 50 o S/ 20',
          'Promo inventada: envía a S/ 0',
        ]) {
          expect(await llega(texto), ResultadoAviso.ignorado, reason: texto);
        }
        expect(await bd.select(bd.avisos).get(), isEmpty);
      });

      test('un pago con saldo, comisión o descuento no se pierde aunque traiga dos montos', () async {
        final textos = [
          'Compra inventada por S/ 20.00. Saldo disponible S/ 480.00',
          'Retiro inventado de S/ 50.00, comisión S/ 3.50',
          'Pagaste S/ 20.00 con un descuento de S/ 5.00',
          'Compra inventada por S/ 20,50',
        ];
        for (final texto in textos) {
          expect(await llega(texto), ResultadoAviso.noEntendido, reason: texto);
        }
        expect(await registrador.noEntendidos(), hasLength(textos.length));
      });

      test('dos pagos iguales separados por más de unos minutos quedan los dos', () async {
        await llega(raro, idAndroid: 'n1');
        // Android lo vuelve a listar al reconectar: con el mismo id, o con otro id y la misma hora.
        expect(await llega(raro, idAndroid: 'n1'), ResultadoAviso.repetido);
        expect(await llega(raro, idAndroid: 'n1-otra-vez'), ResultadoAviso.noEntendidoRepetido);
        final despues = llegada.add(const Duration(minutes: 20));
        expect(await llega(raro, idAndroid: 'n2', cuando: despues), ResultadoAviso.noEntendido);
        expect(await llega(raro, idAndroid: 'n1', cuando: despues), ResultadoAviso.repetido);
        expect(await registrador.noEntendidos(), hasLength(2));
      });

      test('"No es un pago" se recuerda aunque llegue con otro id, sin guardar su texto', () async {
        await llega(raro, idAndroid: 'n1');
        await registrador.noEsUnPago((await registrador.noEntendidos()).single.id);
        final despues = llegada.add(const Duration(days: 2));
        expect(await llega(raro, idAndroid: 'n2', cuando: despues), ResultadoAviso.noEntendidoRepetido);
        expect(await registrador.noEntendidos(), isEmpty);
        final fila = (await bd.select(bd.avisos).get()).single;
        expect(fila.textoOriginal, isEmpty);
        expect(fila.sena, isNot(contains('50.00')));
      });

      test('lo que se anotó con Guardar, si vuelve a pasar otro día, sí se pregunta', () async {
        await llega(raro, idAndroid: 'n1');
        await registrador.descartar((await registrador.noEntendidos()).single.id);
        final despues = llegada.add(const Duration(days: 2));
        expect(await llega(raro, idAndroid: 'n2', cuando: despues), ResultadoAviso.noEntendido);
      });

      test('cuando ya existe el lector, el pendiente se registra y sale de la lista', () async {
        // Como si una versión anterior no los hubiera sabido leer.
        await llega(raro, idAndroid: 'n0');
        for (final (i, texto) in [_yapeDeOtro, _bnRecibidaMia].indexed) {
          await bd.into(bd.avisos).insert(AvisosCompanion.insert(
                id: 'viejo$i',
                idAndroid: Value('a$i'),
                textoOriginal: Value(texto),
                recibidoEn: llegada,
                reconocido: false,
              ));
        }
        expect(await registrador.releerPendientes(miNombre: _yo), 2);
        expect((await registrador.noEntendidos()).single.texto, raro);
        final lista = await movimientos();
        expect(lista.map((m) => m.montoCentimos), unorderedEquals([2210, 2400]));
        expect(lista.every((m) => m.porRevisar), isTrue);
        expect(lista.singleWhere((m) => m.montoCentimos == 2400).entreMisCuentas, isTrue);
        // No se registran otra vez: ni al releer ni si Android los vuelve a entregar.
        expect(await registrador.releerPendientes(miNombre: _yo), 0);
        expect(await llega(_bnRecibidaMia, idAndroid: 'a1'), ResultadoAviso.repetido);
      });

      test('al descartarlo sale de la lista y Android no lo puede volver a meter', () async {
        await llega(raro, idAndroid: 'sms-9');
        final pendiente = (await registrador.noEntendidos()).single;
        await registrador.descartar(pendiente.id);
        expect(await registrador.noEntendidos(), isEmpty);
        expect(await llega(raro, idAndroid: 'sms-9'), ResultadoAviso.repetido);
        expect(await registrador.noEntendidos(), isEmpty);
      });

      test('de los avisos que sí se entienden no se guarda el texto', () async {
        await llega(_yapeDeOtro);
        final filas = await bd.select(bd.avisos).get();
        expect(filas.single.textoOriginal, isEmpty);
        expect(filas.single.reconocido, isTrue);
      });
    });
  });

  test('una base de datos de la versión 2 se actualiza a la 3 sin perder movimientos', () async {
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
          cruda.execute(
            "INSERT INTO movimientos (id, tipo, monto_centimos, moneda, categoria_id, fecha, metodo, nota, origen, por_revisar) "
            "VALUES ('viejo', 'ingreso', 1000, 'soles', 'otros_ingresos', 1794000000, 'yapePlin', 'Prueba', 'notificacion', 1);",
          );
          cruda.execute('PRAGMA user_version = 2;');
        },
      ),
    );
    addTearDown(bd.close);
    final viejo = (await RepositorioDrift(bd).obtenerMovimientos()).single;
    expect(viejo.id, 'viejo');
    expect(viejo.porRevisar, isTrue);
    // La tabla nueva ya existe y se puede usar.
    final resultado = await RegistradorAvisos(bd).procesar(texto: _yapeDeOtro, recibidoEn: DateTime(2026, 11, 15));
    expect(resultado, ResultadoAviso.registrado);
    expect((await RepositorioDrift(bd).obtenerMovimientos()).length, 2);
  });
}
