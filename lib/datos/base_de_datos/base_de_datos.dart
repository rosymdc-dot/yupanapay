// Qué hace: define la BASE DE DATOS de la app (sus tablas) con Drift. Aquí se decide qué
//           columnas tiene cada tabla. El archivo base_de_datos.g.dart lo genera Drift solo
//           a partir de este; no se edita a mano.
// Lenguaje: Dart (Drift sobre SQLite).
import 'package:drift/drift.dart';

import '../../dominio/calendario_ciclo.dart';
import '../../dominio/lectores_mensajes.dart';
import '../../dominio/modelos.dart';
import '../categorias_iniciales.dart';

part 'base_de_datos.g.dart';

/// Guarda un DÍA del calendario como texto ("2026-10-05") y no como un momento exacto. Un
/// momento se lee distinto si el celular cambia de zona horaria, y el ciclo se correría un día.
class _DiaComoTexto extends TypeConverter<DateTime, String> {
  const _DiaComoTexto();

  @override
  DateTime fromSql(String guardado) => DateTime.parse('${guardado}T00:00:00Z');

  @override
  String toSql(DateTime dia) => exigirDia(dia).toIso8601String().substring(0, 10);
}

/// Cada fila es un gasto o un ingreso.
@DataClassName('FilaMovimiento')
class Movimientos extends Table {
  TextColumn get id => text()();
  TextColumn get tipo => textEnum<TipoMovimiento>()();

  /// Monto en céntimos (S/ 25.50 = 2550).
  IntColumn get montoCentimos => integer()();
  TextColumn get moneda => textEnum<Moneda>()();
  TextColumn get categoriaId => text()();
  DateTimeColumn get fecha => dateTime()();
  TextColumn get metodo => textEnum<MetodoPago>()();
  TextColumn get nota => text().withDefault(const Constant(''))();
  TextColumn get comercio => text().withDefault(const Constant(''))();
  TextColumn get banco => text().nullable()();
  TextColumn get origen => textEnum<OrigenDato>()();
  BoolColumn get esGastoFijo => boolean().withDefault(const Constant(false))();

  /// La app lo registró sola y falta que la persona lo revise (Fase 2).
  BoolColumn get porRevisar => boolean().withDefault(const Constant(false))();

  /// Dinero pasado entre cuentas propias: no cuenta como gasto ni ingreso (Fase 2).
  BoolColumn get entreMisCuentas => boolean().withDefault(const Constant(false))();

  /// Quién puso la categoría: la persona o la app sola. Null en los movimientos anteriores a
  /// la versión 6 y en los que todavía nadie clasificó.
  TextColumn get categoriaPor => textEnum<QuienPusoCategoria>().nullable()();

  /// Si este movimiento podría ser una copia de otro y la app no está segura, aquí va el otro.
  /// Se quedan los dos hasta que la persona responda.
  TextColumn get posibleCopiaDe => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Cada fila es una categoría (Comida, Transporte, Sueldo...).
@DataClassName('FilaCategoria')
class Categorias extends Table {
  TextColumn get id => text()();
  TextColumn get nombre => text()();

  /// Nombre corto del ícono (ver datos/catalogo_iconos.dart).
  TextColumn get iconoClave => text()();

  /// Color en formato numérico ARGB (por ejemplo 0xFFF28C38).
  IntColumn get color => integer()();
  TextColumn get tipo => textEnum<TipoMovimiento>()();

  /// Posición en la que se muestra (0 = primera).
  IntColumn get orden => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Ajustes sueltos guardados como "clave = valor" (nombre, modo oscuro, etc.).
/// Se empieza a usar en la parte 1B.
@DataClassName('FilaPreferencia')
class Preferencias extends Table {
  TextColumn get clave => text()();
  TextColumn get valor => text()();

  @override
  Set<Column<Object>> get primaryKey => {clave};
}

/// Cada fila es un aviso (notificación o SMS) que la app ya procesó. Sirve para dos cosas:
/// no registrar dos veces el mismo aviso, y guardar los que no se entendieron para que la
/// persona los anote a mano. De los avisos entendidos NO se guarda el texto.
@DataClassName('FilaAviso')
class Avisos extends Table {
  TextColumn get id => text()();

  /// Identificador que le pone Android a la notificación (llega en la parte 2D). Null si
  /// el aviso se pegó a mano en la pantalla de prueba.
  TextColumn get idAndroid => text().nullable()();

  /// De qué app vino (Yape o Banco de la Nación). Null si no se sabe.
  TextColumn get fuente => textEnum<FuenteAviso>().nullable()();

  /// Qué formato de mensaje era (Yape con código, SMS de transferencia enviada, correo…).
  /// Sirve para saber qué avisos de una misma operación ya se juntaron. Null en los avisos
  /// no entendidos y en los anteriores a la Fase 3.
  TextColumn get formato => textEnum<FormatoAviso>().nullable()();

  /// La "seña" que hace único al aviso (ver dominio/reglas_avisos.dart). Vacía si no tiene.
  TextColumn get sena => text().withDefault(const Constant(''))();

  /// El texto del aviso, SOLO si no se entendió. Vacío en los demás.
  TextColumn get textoOriginal => text().withDefault(const Constant(''))();
  DateTimeColumn get recibidoEn => dateTime()();

  /// True si algún lector lo entendió.
  BoolColumn get reconocido => boolean()();

  /// El movimiento que se registró (o al que se unió) con este aviso.
  TextColumn get movimientoId => text().nullable()();

  /// Por dónde llegó: la app del banco, un SMS o un correo. Null en los avisos anteriores a
  /// la versión 6.
  TextColumn get canal => textEnum<CanalAviso>().nullable()();

  /// Número de operación, si el mensaje lo trae. Es la mejor señal para no repetir un pago.
  TextColumn get numeroOperacion => text().nullable()();

  /// Cuándo se hizo la operación SEGÚN EL MENSAJE. Null si no lo dice. No es lo mismo que
  /// [recibidoEn]: un correo puede llegar horas después del pago.
  DateTimeColumn get operacionEn => dateTime().nullable()();

  /// Cuándo se le preguntó a la persona por este aviso. Sirve para no preguntar dos veces ni
  /// demasiado seguido.
  DateTimeColumn get preguntadoEn => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Cada fila es un gasto fijo: un pago que se repite todos los meses (Fase 4).
@DataClassName('FilaGastoFijo')
class GastosFijos extends Table {
  TextColumn get id => text()();
  TextColumn get nombre => text()();
  IntColumn get montoCentimos => integer()();
  TextColumn get categoriaId => text()();

  /// Día del mes en que vence (1 a 31).
  IntColumn get diaDelMes => integer()();
  TextColumn get metodo => textEnum<MetodoPago>()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Cada fila es un presupuesto: el límite de gasto al mes de una categoría (Fase 4).
@DataClassName('FilaPresupuesto')
class Presupuestos extends Table {
  TextColumn get categoriaId => text()();
  IntColumn get limiteCentimos => integer()();

  @override
  Set<Column<Object>> get primaryKey => {categoriaId};
}

/// Cada fila es una meta de ahorro (Fase 4).
@DataClassName('FilaMeta')
class Metas extends Table {
  TextColumn get id => text()();
  TextColumn get nombre => text()();
  IntColumn get objetivoCentimos => integer()();
  IntColumn get ahorradoCentimos => integer().withDefault(const Constant(0))();

  /// Para cuándo se quiere cumplir. Null si no tiene fecha.
  DateTimeColumn get fechaLimite => dateTime().nullable()();
  DateTimeColumn get creadaEn => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Cada fila es un ciclo: el tiempo entre un depósito y el siguiente. Solo uno está abierto a
/// la vez (el que no tiene [cerradoEn]); los demás quedan para comparar.
///
/// No guarda cuánto se cobró: el depósito es un movimiento de ingreso, y tenerlo también aquí
/// haría contarlo dos veces.
@DataClassName('FilaCiclo')
class Ciclos extends Table {
  TextColumn get id => text()();

  /// Día en que entró la plata.
  TextColumn get inicio => text().map(const _DiaComoTexto())();

  /// Día en que se espera el siguiente depósito.
  TextColumn get proximoDeposito => text().map(const _DiaComoTexto())();

  /// Desde qué momento se cuenta, si el ciclo se configuró a medio camino.
  DateTimeColumn get cuentaDesde => dateTime().nullable()();

  /// La plata que ya había al empezar a contar.
  IntColumn get saldoInicialCentimos => integer().withDefault(const Constant(0))();
  DateTimeColumn get cerradoEn => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Cada fila es plata apartada para un gasto que ya se sabe que viene ("el cuarto, S/ 200").
@DataClassName('FilaReserva')
class Reservas extends Table {
  TextColumn get id => text()();
  TextColumn get cicloId => text()();
  TextColumn get nombre => text()();
  IntColumn get montoCentimos => integer()();

  /// Día en que se piensa pagar. Null si no se sabe.
  TextColumn get fecha => text().map(const _DiaComoTexto()).nullable()();

  /// True cuando ya se pagó (o ya no hace falta): deja de descontarse.
  BoolColumn get pagada => boolean().withDefault(const Constant(false))();

  /// El gasto real con el que se pagó. Null si no se pagó o si se marcó a mano.
  TextColumn get movimientoId => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Cada fila es una palabra que la PERSONA aceptó como regla ("gimnasio" es Salud). Las
/// palabras que la app ya trae no van aquí: están en dominio/clasificador/.
@DataClassName('FilaRegla')
class Reglas extends Table {
  TextColumn get palabra => text()();
  TextColumn get categoriaId => text()();
  DateTimeColumn get creadaEn => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {palabra};
}

/// Cada fila es una categoría que la PERSONA eligió para un movimiento. De aquí aprende la
/// app. Va una por movimiento: si cambia de idea, la nueva reemplaza a la anterior.
@DataClassName('FilaCorreccion')
class Correcciones extends Table {
  TextColumn get movimientoId => text()();
  TextColumn get categoriaId => text()();

  /// Lo que la persona escribió, sin las notas que arma la app.
  TextColumn get textoEscrito => text().nullable()();

  /// A quién se pagó.
  TextColumn get nombre => text().nullable()();
  DateTimeColumn get fecha => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {movimientoId};
}

@DriftDatabase(
  tables: [
    Movimientos, Categorias, Preferencias, Avisos, GastosFijos, Presupuestos, Metas, //
    Ciclos, Reservas, Reglas, Correcciones,
  ],
)
class BaseDeDatos extends _$BaseDeDatos {
  BaseDeDatos(super.conexion);

  /// Número de versión de las tablas. Sube en 1 cada vez que se cambia una tabla.
  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        // Cuando la app se actualiza en un celular que ya tenía datos: se agregan las
        // columnas nuevas SIN borrar nada. Los movimientos que ya existían quedan como
        // "ya revisados" y "no son entre mis cuentas".
        onUpgrade: (m, desde, hasta) async {
          // Si se instala una versión vieja de la app encima de una nueva, la base queda
          // marcada con el número viejo pero conserva lo nuevo, y al volver a actualizar estos
          // pasos se repiten. Por eso cada columna se agrega solo si falta (createTable ya no
          // hace nada si la tabla existe).
          Future<void> columna(TableInfo tabla, GeneratedColumn nueva) async {
            final hay = await customSelect('PRAGMA table_info("${tabla.actualTableName}")').get();
            if (!hay.any((c) => c.read<String>('name') == nueva.name)) await m.addColumn(tabla, nueva);
          }

          if (desde < 2) {
            await columna(movimientos, movimientos.porRevisar);
            await columna(movimientos, movimientos.entreMisCuentas);
          }
          // Versión 3 (parte 2C): tabla nueva para los avisos procesados.
          if (desde < 3) await m.createTable(avisos);
          // Versión 4 (Fase 3): se anota el formato de cada aviso.
          if (desde < 4) await columna(avisos, avisos.formato);
          // Versión 5 (Fase 4): tablas nuevas para gastos fijos, presupuestos y metas.
          if (desde < 5) {
            await m.createTable(gastosFijos);
            await m.createTable(presupuestos);
            await m.createTable(metas);
          }
          // Versión 6: ciclo de depósito, reservas, lo que aprende el clasificador, y más
          // datos de cada aviso para no repetir un pago. Solo agrega.
          if (desde < 6) {
            await m.createTable(ciclos);
            await m.createTable(reservas);
            await m.createTable(reglas);
            await m.createTable(correcciones);
            await columna(movimientos, movimientos.categoriaPor);
            await columna(movimientos, movimientos.posibleCopiaDe);
            await columna(avisos, avisos.canal);
            await columna(avisos, avisos.numeroOperacion);
            await columna(avisos, avisos.operacionEn);
            await columna(avisos, avisos.preguntadoEn);
          }
        },
        onCreate: (m) async {
          await m.createAll();
          // La primera vez, se copian las categorías iniciales.
          await batch((lote) {
            lote.insertAll(categorias, [
              for (var i = 0; i < categoriasIniciales.length; i++)
                CategoriasCompanion.insert(
                  id: categoriasIniciales[i].id,
                  nombre: categoriasIniciales[i].nombre,
                  iconoClave: categoriasIniciales[i].iconoClave,
                  color: categoriasIniciales[i].color.toARGB32(),
                  tipo: categoriasIniciales[i].tipo,
                  orden: Value(i),
                ),
            ]);
          });
        },
      );
}
