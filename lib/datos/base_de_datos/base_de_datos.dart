// Qué hace: define la BASE DE DATOS de la app (sus tablas) con Drift. Aquí se decide qué
//           columnas tiene cada tabla. El archivo base_de_datos.g.dart lo genera Drift solo
//           a partir de este; no se edita a mano.
// Lenguaje: Dart (Drift sobre SQLite).
import 'package:drift/drift.dart';

import '../../dominio/lectores_mensajes.dart';
import '../../dominio/modelos.dart';
import '../categorias_iniciales.dart';

part 'base_de_datos.g.dart';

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

@DriftDatabase(tables: [Movimientos, Categorias, Preferencias, Avisos, GastosFijos, Presupuestos, Metas])
class BaseDeDatos extends _$BaseDeDatos {
  BaseDeDatos(super.conexion);

  /// Número de versión de las tablas. Sube en 1 cada vez que se cambia una tabla.
  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        // Cuando la app se actualiza en un celular que ya tenía datos: se agregan las
        // columnas nuevas SIN borrar nada. Los movimientos que ya existían quedan como
        // "ya revisados" y "no son entre mis cuentas".
        onUpgrade: (m, desde, hasta) async {
          if (desde < 2) {
            await m.addColumn(movimientos, movimientos.porRevisar);
            await m.addColumn(movimientos, movimientos.entreMisCuentas);
          }
          // Versión 3 (parte 2C): tabla nueva para los avisos procesados.
          if (desde < 3) {
            await m.createTable(avisos);
          } else if (desde < 4) {
            // Versión 4 (Fase 3): se anota el formato de cada aviso. (Si la tabla se acaba
            // de crear en el paso anterior, ya trae esta columna.)
            await m.addColumn(avisos, avisos.formato);
          }
          // Versión 5 (Fase 4): tablas nuevas para gastos fijos, presupuestos y metas.
          if (desde < 5) {
            await m.createTable(gastosFijos);
            await m.createTable(presupuestos);
            await m.createTable(metas);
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
