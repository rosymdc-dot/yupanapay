// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'base_de_datos.dart';

// ignore_for_file: type=lint
class $MovimientosTable extends Movimientos
    with TableInfo<$MovimientosTable, FilaMovimiento> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MovimientosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  late final GeneratedColumnWithTypeConverter<TipoMovimiento, String> tipo =
      GeneratedColumn<String>('tipo', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<TipoMovimiento>($MovimientosTable.$convertertipo);
  static const VerificationMeta _montoCentimosMeta =
      const VerificationMeta('montoCentimos');
  @override
  late final GeneratedColumn<int> montoCentimos = GeneratedColumn<int>(
      'monto_centimos', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  late final GeneratedColumnWithTypeConverter<Moneda, String> moneda =
      GeneratedColumn<String>('moneda', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<Moneda>($MovimientosTable.$convertermoneda);
  static const VerificationMeta _categoriaIdMeta =
      const VerificationMeta('categoriaId');
  @override
  late final GeneratedColumn<String> categoriaId = GeneratedColumn<String>(
      'categoria_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  @override
  late final GeneratedColumn<DateTime> fecha = GeneratedColumn<DateTime>(
      'fecha', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  late final GeneratedColumnWithTypeConverter<MetodoPago, String> metodo =
      GeneratedColumn<String>('metodo', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<MetodoPago>($MovimientosTable.$convertermetodo);
  static const VerificationMeta _notaMeta = const VerificationMeta('nota');
  @override
  late final GeneratedColumn<String> nota = GeneratedColumn<String>(
      'nota', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _comercioMeta =
      const VerificationMeta('comercio');
  @override
  late final GeneratedColumn<String> comercio = GeneratedColumn<String>(
      'comercio', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _bancoMeta = const VerificationMeta('banco');
  @override
  late final GeneratedColumn<String> banco = GeneratedColumn<String>(
      'banco', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  late final GeneratedColumnWithTypeConverter<OrigenDato, String> origen =
      GeneratedColumn<String>('origen', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<OrigenDato>($MovimientosTable.$converterorigen);
  static const VerificationMeta _esGastoFijoMeta =
      const VerificationMeta('esGastoFijo');
  @override
  late final GeneratedColumn<bool> esGastoFijo = GeneratedColumn<bool>(
      'es_gasto_fijo', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("es_gasto_fijo" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _porRevisarMeta =
      const VerificationMeta('porRevisar');
  @override
  late final GeneratedColumn<bool> porRevisar = GeneratedColumn<bool>(
      'por_revisar', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("por_revisar" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _entreMisCuentasMeta =
      const VerificationMeta('entreMisCuentas');
  @override
  late final GeneratedColumn<bool> entreMisCuentas = GeneratedColumn<bool>(
      'entre_mis_cuentas', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("entre_mis_cuentas" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        tipo,
        montoCentimos,
        moneda,
        categoriaId,
        fecha,
        metodo,
        nota,
        comercio,
        banco,
        origen,
        esGastoFijo,
        porRevisar,
        entreMisCuentas
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'movimientos';
  @override
  VerificationContext validateIntegrity(Insertable<FilaMovimiento> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('monto_centimos')) {
      context.handle(
          _montoCentimosMeta,
          montoCentimos.isAcceptableOrUnknown(
              data['monto_centimos']!, _montoCentimosMeta));
    } else if (isInserting) {
      context.missing(_montoCentimosMeta);
    }
    if (data.containsKey('categoria_id')) {
      context.handle(
          _categoriaIdMeta,
          categoriaId.isAcceptableOrUnknown(
              data['categoria_id']!, _categoriaIdMeta));
    } else if (isInserting) {
      context.missing(_categoriaIdMeta);
    }
    if (data.containsKey('fecha')) {
      context.handle(
          _fechaMeta, fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta));
    } else if (isInserting) {
      context.missing(_fechaMeta);
    }
    if (data.containsKey('nota')) {
      context.handle(
          _notaMeta, nota.isAcceptableOrUnknown(data['nota']!, _notaMeta));
    }
    if (data.containsKey('comercio')) {
      context.handle(_comercioMeta,
          comercio.isAcceptableOrUnknown(data['comercio']!, _comercioMeta));
    }
    if (data.containsKey('banco')) {
      context.handle(
          _bancoMeta, banco.isAcceptableOrUnknown(data['banco']!, _bancoMeta));
    }
    if (data.containsKey('es_gasto_fijo')) {
      context.handle(
          _esGastoFijoMeta,
          esGastoFijo.isAcceptableOrUnknown(
              data['es_gasto_fijo']!, _esGastoFijoMeta));
    }
    if (data.containsKey('por_revisar')) {
      context.handle(
          _porRevisarMeta,
          porRevisar.isAcceptableOrUnknown(
              data['por_revisar']!, _porRevisarMeta));
    }
    if (data.containsKey('entre_mis_cuentas')) {
      context.handle(
          _entreMisCuentasMeta,
          entreMisCuentas.isAcceptableOrUnknown(
              data['entre_mis_cuentas']!, _entreMisCuentasMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FilaMovimiento map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FilaMovimiento(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      tipo: $MovimientosTable.$convertertipo.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}tipo'])!),
      montoCentimos: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}monto_centimos'])!,
      moneda: $MovimientosTable.$convertermoneda.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}moneda'])!),
      categoriaId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}categoria_id'])!,
      fecha: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}fecha'])!,
      metodo: $MovimientosTable.$convertermetodo.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}metodo'])!),
      nota: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}nota'])!,
      comercio: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}comercio'])!,
      banco: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}banco']),
      origen: $MovimientosTable.$converterorigen.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}origen'])!),
      esGastoFijo: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}es_gasto_fijo'])!,
      porRevisar: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}por_revisar'])!,
      entreMisCuentas: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}entre_mis_cuentas'])!,
    );
  }

  @override
  $MovimientosTable createAlias(String alias) {
    return $MovimientosTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TipoMovimiento, String, String> $convertertipo =
      const EnumNameConverter<TipoMovimiento>(TipoMovimiento.values);
  static JsonTypeConverter2<Moneda, String, String> $convertermoneda =
      const EnumNameConverter<Moneda>(Moneda.values);
  static JsonTypeConverter2<MetodoPago, String, String> $convertermetodo =
      const EnumNameConverter<MetodoPago>(MetodoPago.values);
  static JsonTypeConverter2<OrigenDato, String, String> $converterorigen =
      const EnumNameConverter<OrigenDato>(OrigenDato.values);
}

class FilaMovimiento extends DataClass implements Insertable<FilaMovimiento> {
  final String id;
  final TipoMovimiento tipo;

  /// Monto en céntimos (S/ 25.50 = 2550).
  final int montoCentimos;
  final Moneda moneda;
  final String categoriaId;
  final DateTime fecha;
  final MetodoPago metodo;
  final String nota;
  final String comercio;
  final String? banco;
  final OrigenDato origen;
  final bool esGastoFijo;

  /// La app lo registró sola y falta que la persona lo revise (Fase 2).
  final bool porRevisar;

  /// Dinero pasado entre cuentas propias: no cuenta como gasto ni ingreso (Fase 2).
  final bool entreMisCuentas;
  const FilaMovimiento(
      {required this.id,
      required this.tipo,
      required this.montoCentimos,
      required this.moneda,
      required this.categoriaId,
      required this.fecha,
      required this.metodo,
      required this.nota,
      required this.comercio,
      this.banco,
      required this.origen,
      required this.esGastoFijo,
      required this.porRevisar,
      required this.entreMisCuentas});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['tipo'] =
          Variable<String>($MovimientosTable.$convertertipo.toSql(tipo));
    }
    map['monto_centimos'] = Variable<int>(montoCentimos);
    {
      map['moneda'] =
          Variable<String>($MovimientosTable.$convertermoneda.toSql(moneda));
    }
    map['categoria_id'] = Variable<String>(categoriaId);
    map['fecha'] = Variable<DateTime>(fecha);
    {
      map['metodo'] =
          Variable<String>($MovimientosTable.$convertermetodo.toSql(metodo));
    }
    map['nota'] = Variable<String>(nota);
    map['comercio'] = Variable<String>(comercio);
    if (!nullToAbsent || banco != null) {
      map['banco'] = Variable<String>(banco);
    }
    {
      map['origen'] =
          Variable<String>($MovimientosTable.$converterorigen.toSql(origen));
    }
    map['es_gasto_fijo'] = Variable<bool>(esGastoFijo);
    map['por_revisar'] = Variable<bool>(porRevisar);
    map['entre_mis_cuentas'] = Variable<bool>(entreMisCuentas);
    return map;
  }

  MovimientosCompanion toCompanion(bool nullToAbsent) {
    return MovimientosCompanion(
      id: Value(id),
      tipo: Value(tipo),
      montoCentimos: Value(montoCentimos),
      moneda: Value(moneda),
      categoriaId: Value(categoriaId),
      fecha: Value(fecha),
      metodo: Value(metodo),
      nota: Value(nota),
      comercio: Value(comercio),
      banco:
          banco == null && nullToAbsent ? const Value.absent() : Value(banco),
      origen: Value(origen),
      esGastoFijo: Value(esGastoFijo),
      porRevisar: Value(porRevisar),
      entreMisCuentas: Value(entreMisCuentas),
    );
  }

  factory FilaMovimiento.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FilaMovimiento(
      id: serializer.fromJson<String>(json['id']),
      tipo: $MovimientosTable.$convertertipo
          .fromJson(serializer.fromJson<String>(json['tipo'])),
      montoCentimos: serializer.fromJson<int>(json['montoCentimos']),
      moneda: $MovimientosTable.$convertermoneda
          .fromJson(serializer.fromJson<String>(json['moneda'])),
      categoriaId: serializer.fromJson<String>(json['categoriaId']),
      fecha: serializer.fromJson<DateTime>(json['fecha']),
      metodo: $MovimientosTable.$convertermetodo
          .fromJson(serializer.fromJson<String>(json['metodo'])),
      nota: serializer.fromJson<String>(json['nota']),
      comercio: serializer.fromJson<String>(json['comercio']),
      banco: serializer.fromJson<String?>(json['banco']),
      origen: $MovimientosTable.$converterorigen
          .fromJson(serializer.fromJson<String>(json['origen'])),
      esGastoFijo: serializer.fromJson<bool>(json['esGastoFijo']),
      porRevisar: serializer.fromJson<bool>(json['porRevisar']),
      entreMisCuentas: serializer.fromJson<bool>(json['entreMisCuentas']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'tipo': serializer
          .toJson<String>($MovimientosTable.$convertertipo.toJson(tipo)),
      'montoCentimos': serializer.toJson<int>(montoCentimos),
      'moneda': serializer
          .toJson<String>($MovimientosTable.$convertermoneda.toJson(moneda)),
      'categoriaId': serializer.toJson<String>(categoriaId),
      'fecha': serializer.toJson<DateTime>(fecha),
      'metodo': serializer
          .toJson<String>($MovimientosTable.$convertermetodo.toJson(metodo)),
      'nota': serializer.toJson<String>(nota),
      'comercio': serializer.toJson<String>(comercio),
      'banco': serializer.toJson<String?>(banco),
      'origen': serializer
          .toJson<String>($MovimientosTable.$converterorigen.toJson(origen)),
      'esGastoFijo': serializer.toJson<bool>(esGastoFijo),
      'porRevisar': serializer.toJson<bool>(porRevisar),
      'entreMisCuentas': serializer.toJson<bool>(entreMisCuentas),
    };
  }

  FilaMovimiento copyWith(
          {String? id,
          TipoMovimiento? tipo,
          int? montoCentimos,
          Moneda? moneda,
          String? categoriaId,
          DateTime? fecha,
          MetodoPago? metodo,
          String? nota,
          String? comercio,
          Value<String?> banco = const Value.absent(),
          OrigenDato? origen,
          bool? esGastoFijo,
          bool? porRevisar,
          bool? entreMisCuentas}) =>
      FilaMovimiento(
        id: id ?? this.id,
        tipo: tipo ?? this.tipo,
        montoCentimos: montoCentimos ?? this.montoCentimos,
        moneda: moneda ?? this.moneda,
        categoriaId: categoriaId ?? this.categoriaId,
        fecha: fecha ?? this.fecha,
        metodo: metodo ?? this.metodo,
        nota: nota ?? this.nota,
        comercio: comercio ?? this.comercio,
        banco: banco.present ? banco.value : this.banco,
        origen: origen ?? this.origen,
        esGastoFijo: esGastoFijo ?? this.esGastoFijo,
        porRevisar: porRevisar ?? this.porRevisar,
        entreMisCuentas: entreMisCuentas ?? this.entreMisCuentas,
      );
  FilaMovimiento copyWithCompanion(MovimientosCompanion data) {
    return FilaMovimiento(
      id: data.id.present ? data.id.value : this.id,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      montoCentimos: data.montoCentimos.present
          ? data.montoCentimos.value
          : this.montoCentimos,
      moneda: data.moneda.present ? data.moneda.value : this.moneda,
      categoriaId:
          data.categoriaId.present ? data.categoriaId.value : this.categoriaId,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
      metodo: data.metodo.present ? data.metodo.value : this.metodo,
      nota: data.nota.present ? data.nota.value : this.nota,
      comercio: data.comercio.present ? data.comercio.value : this.comercio,
      banco: data.banco.present ? data.banco.value : this.banco,
      origen: data.origen.present ? data.origen.value : this.origen,
      esGastoFijo:
          data.esGastoFijo.present ? data.esGastoFijo.value : this.esGastoFijo,
      porRevisar:
          data.porRevisar.present ? data.porRevisar.value : this.porRevisar,
      entreMisCuentas: data.entreMisCuentas.present
          ? data.entreMisCuentas.value
          : this.entreMisCuentas,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FilaMovimiento(')
          ..write('id: $id, ')
          ..write('tipo: $tipo, ')
          ..write('montoCentimos: $montoCentimos, ')
          ..write('moneda: $moneda, ')
          ..write('categoriaId: $categoriaId, ')
          ..write('fecha: $fecha, ')
          ..write('metodo: $metodo, ')
          ..write('nota: $nota, ')
          ..write('comercio: $comercio, ')
          ..write('banco: $banco, ')
          ..write('origen: $origen, ')
          ..write('esGastoFijo: $esGastoFijo, ')
          ..write('porRevisar: $porRevisar, ')
          ..write('entreMisCuentas: $entreMisCuentas')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      tipo,
      montoCentimos,
      moneda,
      categoriaId,
      fecha,
      metodo,
      nota,
      comercio,
      banco,
      origen,
      esGastoFijo,
      porRevisar,
      entreMisCuentas);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FilaMovimiento &&
          other.id == this.id &&
          other.tipo == this.tipo &&
          other.montoCentimos == this.montoCentimos &&
          other.moneda == this.moneda &&
          other.categoriaId == this.categoriaId &&
          other.fecha == this.fecha &&
          other.metodo == this.metodo &&
          other.nota == this.nota &&
          other.comercio == this.comercio &&
          other.banco == this.banco &&
          other.origen == this.origen &&
          other.esGastoFijo == this.esGastoFijo &&
          other.porRevisar == this.porRevisar &&
          other.entreMisCuentas == this.entreMisCuentas);
}

class MovimientosCompanion extends UpdateCompanion<FilaMovimiento> {
  final Value<String> id;
  final Value<TipoMovimiento> tipo;
  final Value<int> montoCentimos;
  final Value<Moneda> moneda;
  final Value<String> categoriaId;
  final Value<DateTime> fecha;
  final Value<MetodoPago> metodo;
  final Value<String> nota;
  final Value<String> comercio;
  final Value<String?> banco;
  final Value<OrigenDato> origen;
  final Value<bool> esGastoFijo;
  final Value<bool> porRevisar;
  final Value<bool> entreMisCuentas;
  final Value<int> rowid;
  const MovimientosCompanion({
    this.id = const Value.absent(),
    this.tipo = const Value.absent(),
    this.montoCentimos = const Value.absent(),
    this.moneda = const Value.absent(),
    this.categoriaId = const Value.absent(),
    this.fecha = const Value.absent(),
    this.metodo = const Value.absent(),
    this.nota = const Value.absent(),
    this.comercio = const Value.absent(),
    this.banco = const Value.absent(),
    this.origen = const Value.absent(),
    this.esGastoFijo = const Value.absent(),
    this.porRevisar = const Value.absent(),
    this.entreMisCuentas = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MovimientosCompanion.insert({
    required String id,
    required TipoMovimiento tipo,
    required int montoCentimos,
    required Moneda moneda,
    required String categoriaId,
    required DateTime fecha,
    required MetodoPago metodo,
    this.nota = const Value.absent(),
    this.comercio = const Value.absent(),
    this.banco = const Value.absent(),
    required OrigenDato origen,
    this.esGastoFijo = const Value.absent(),
    this.porRevisar = const Value.absent(),
    this.entreMisCuentas = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        tipo = Value(tipo),
        montoCentimos = Value(montoCentimos),
        moneda = Value(moneda),
        categoriaId = Value(categoriaId),
        fecha = Value(fecha),
        metodo = Value(metodo),
        origen = Value(origen);
  static Insertable<FilaMovimiento> custom({
    Expression<String>? id,
    Expression<String>? tipo,
    Expression<int>? montoCentimos,
    Expression<String>? moneda,
    Expression<String>? categoriaId,
    Expression<DateTime>? fecha,
    Expression<String>? metodo,
    Expression<String>? nota,
    Expression<String>? comercio,
    Expression<String>? banco,
    Expression<String>? origen,
    Expression<bool>? esGastoFijo,
    Expression<bool>? porRevisar,
    Expression<bool>? entreMisCuentas,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tipo != null) 'tipo': tipo,
      if (montoCentimos != null) 'monto_centimos': montoCentimos,
      if (moneda != null) 'moneda': moneda,
      if (categoriaId != null) 'categoria_id': categoriaId,
      if (fecha != null) 'fecha': fecha,
      if (metodo != null) 'metodo': metodo,
      if (nota != null) 'nota': nota,
      if (comercio != null) 'comercio': comercio,
      if (banco != null) 'banco': banco,
      if (origen != null) 'origen': origen,
      if (esGastoFijo != null) 'es_gasto_fijo': esGastoFijo,
      if (porRevisar != null) 'por_revisar': porRevisar,
      if (entreMisCuentas != null) 'entre_mis_cuentas': entreMisCuentas,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MovimientosCompanion copyWith(
      {Value<String>? id,
      Value<TipoMovimiento>? tipo,
      Value<int>? montoCentimos,
      Value<Moneda>? moneda,
      Value<String>? categoriaId,
      Value<DateTime>? fecha,
      Value<MetodoPago>? metodo,
      Value<String>? nota,
      Value<String>? comercio,
      Value<String?>? banco,
      Value<OrigenDato>? origen,
      Value<bool>? esGastoFijo,
      Value<bool>? porRevisar,
      Value<bool>? entreMisCuentas,
      Value<int>? rowid}) {
    return MovimientosCompanion(
      id: id ?? this.id,
      tipo: tipo ?? this.tipo,
      montoCentimos: montoCentimos ?? this.montoCentimos,
      moneda: moneda ?? this.moneda,
      categoriaId: categoriaId ?? this.categoriaId,
      fecha: fecha ?? this.fecha,
      metodo: metodo ?? this.metodo,
      nota: nota ?? this.nota,
      comercio: comercio ?? this.comercio,
      banco: banco ?? this.banco,
      origen: origen ?? this.origen,
      esGastoFijo: esGastoFijo ?? this.esGastoFijo,
      porRevisar: porRevisar ?? this.porRevisar,
      entreMisCuentas: entreMisCuentas ?? this.entreMisCuentas,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (tipo.present) {
      map['tipo'] =
          Variable<String>($MovimientosTable.$convertertipo.toSql(tipo.value));
    }
    if (montoCentimos.present) {
      map['monto_centimos'] = Variable<int>(montoCentimos.value);
    }
    if (moneda.present) {
      map['moneda'] = Variable<String>(
          $MovimientosTable.$convertermoneda.toSql(moneda.value));
    }
    if (categoriaId.present) {
      map['categoria_id'] = Variable<String>(categoriaId.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<DateTime>(fecha.value);
    }
    if (metodo.present) {
      map['metodo'] = Variable<String>(
          $MovimientosTable.$convertermetodo.toSql(metodo.value));
    }
    if (nota.present) {
      map['nota'] = Variable<String>(nota.value);
    }
    if (comercio.present) {
      map['comercio'] = Variable<String>(comercio.value);
    }
    if (banco.present) {
      map['banco'] = Variable<String>(banco.value);
    }
    if (origen.present) {
      map['origen'] = Variable<String>(
          $MovimientosTable.$converterorigen.toSql(origen.value));
    }
    if (esGastoFijo.present) {
      map['es_gasto_fijo'] = Variable<bool>(esGastoFijo.value);
    }
    if (porRevisar.present) {
      map['por_revisar'] = Variable<bool>(porRevisar.value);
    }
    if (entreMisCuentas.present) {
      map['entre_mis_cuentas'] = Variable<bool>(entreMisCuentas.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MovimientosCompanion(')
          ..write('id: $id, ')
          ..write('tipo: $tipo, ')
          ..write('montoCentimos: $montoCentimos, ')
          ..write('moneda: $moneda, ')
          ..write('categoriaId: $categoriaId, ')
          ..write('fecha: $fecha, ')
          ..write('metodo: $metodo, ')
          ..write('nota: $nota, ')
          ..write('comercio: $comercio, ')
          ..write('banco: $banco, ')
          ..write('origen: $origen, ')
          ..write('esGastoFijo: $esGastoFijo, ')
          ..write('porRevisar: $porRevisar, ')
          ..write('entreMisCuentas: $entreMisCuentas, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CategoriasTable extends Categorias
    with TableInfo<$CategoriasTable, FilaCategoria> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
      'nombre', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _iconoClaveMeta =
      const VerificationMeta('iconoClave');
  @override
  late final GeneratedColumn<String> iconoClave = GeneratedColumn<String>(
      'icono_clave', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
      'color', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  late final GeneratedColumnWithTypeConverter<TipoMovimiento, String> tipo =
      GeneratedColumn<String>('tipo', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<TipoMovimiento>($CategoriasTable.$convertertipo);
  static const VerificationMeta _ordenMeta = const VerificationMeta('orden');
  @override
  late final GeneratedColumn<int> orden = GeneratedColumn<int>(
      'orden', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  @override
  List<GeneratedColumn> get $columns =>
      [id, nombre, iconoClave, color, tipo, orden];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categorias';
  @override
  VerificationContext validateIntegrity(Insertable<FilaCategoria> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('nombre')) {
      context.handle(_nombreMeta,
          nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta));
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('icono_clave')) {
      context.handle(
          _iconoClaveMeta,
          iconoClave.isAcceptableOrUnknown(
              data['icono_clave']!, _iconoClaveMeta));
    } else if (isInserting) {
      context.missing(_iconoClaveMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
          _colorMeta, color.isAcceptableOrUnknown(data['color']!, _colorMeta));
    } else if (isInserting) {
      context.missing(_colorMeta);
    }
    if (data.containsKey('orden')) {
      context.handle(
          _ordenMeta, orden.isAcceptableOrUnknown(data['orden']!, _ordenMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FilaCategoria map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FilaCategoria(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      nombre: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}nombre'])!,
      iconoClave: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}icono_clave'])!,
      color: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}color'])!,
      tipo: $CategoriasTable.$convertertipo.fromSql(attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}tipo'])!),
      orden: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}orden'])!,
    );
  }

  @override
  $CategoriasTable createAlias(String alias) {
    return $CategoriasTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TipoMovimiento, String, String> $convertertipo =
      const EnumNameConverter<TipoMovimiento>(TipoMovimiento.values);
}

class FilaCategoria extends DataClass implements Insertable<FilaCategoria> {
  final String id;
  final String nombre;

  /// Nombre corto del ícono (ver datos/catalogo_iconos.dart).
  final String iconoClave;

  /// Color en formato numérico ARGB (por ejemplo 0xFFF28C38).
  final int color;
  final TipoMovimiento tipo;

  /// Posición en la que se muestra (0 = primera).
  final int orden;
  const FilaCategoria(
      {required this.id,
      required this.nombre,
      required this.iconoClave,
      required this.color,
      required this.tipo,
      required this.orden});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['nombre'] = Variable<String>(nombre);
    map['icono_clave'] = Variable<String>(iconoClave);
    map['color'] = Variable<int>(color);
    {
      map['tipo'] =
          Variable<String>($CategoriasTable.$convertertipo.toSql(tipo));
    }
    map['orden'] = Variable<int>(orden);
    return map;
  }

  CategoriasCompanion toCompanion(bool nullToAbsent) {
    return CategoriasCompanion(
      id: Value(id),
      nombre: Value(nombre),
      iconoClave: Value(iconoClave),
      color: Value(color),
      tipo: Value(tipo),
      orden: Value(orden),
    );
  }

  factory FilaCategoria.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FilaCategoria(
      id: serializer.fromJson<String>(json['id']),
      nombre: serializer.fromJson<String>(json['nombre']),
      iconoClave: serializer.fromJson<String>(json['iconoClave']),
      color: serializer.fromJson<int>(json['color']),
      tipo: $CategoriasTable.$convertertipo
          .fromJson(serializer.fromJson<String>(json['tipo'])),
      orden: serializer.fromJson<int>(json['orden']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nombre': serializer.toJson<String>(nombre),
      'iconoClave': serializer.toJson<String>(iconoClave),
      'color': serializer.toJson<int>(color),
      'tipo': serializer
          .toJson<String>($CategoriasTable.$convertertipo.toJson(tipo)),
      'orden': serializer.toJson<int>(orden),
    };
  }

  FilaCategoria copyWith(
          {String? id,
          String? nombre,
          String? iconoClave,
          int? color,
          TipoMovimiento? tipo,
          int? orden}) =>
      FilaCategoria(
        id: id ?? this.id,
        nombre: nombre ?? this.nombre,
        iconoClave: iconoClave ?? this.iconoClave,
        color: color ?? this.color,
        tipo: tipo ?? this.tipo,
        orden: orden ?? this.orden,
      );
  FilaCategoria copyWithCompanion(CategoriasCompanion data) {
    return FilaCategoria(
      id: data.id.present ? data.id.value : this.id,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      iconoClave:
          data.iconoClave.present ? data.iconoClave.value : this.iconoClave,
      color: data.color.present ? data.color.value : this.color,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      orden: data.orden.present ? data.orden.value : this.orden,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FilaCategoria(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('iconoClave: $iconoClave, ')
          ..write('color: $color, ')
          ..write('tipo: $tipo, ')
          ..write('orden: $orden')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nombre, iconoClave, color, tipo, orden);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FilaCategoria &&
          other.id == this.id &&
          other.nombre == this.nombre &&
          other.iconoClave == this.iconoClave &&
          other.color == this.color &&
          other.tipo == this.tipo &&
          other.orden == this.orden);
}

class CategoriasCompanion extends UpdateCompanion<FilaCategoria> {
  final Value<String> id;
  final Value<String> nombre;
  final Value<String> iconoClave;
  final Value<int> color;
  final Value<TipoMovimiento> tipo;
  final Value<int> orden;
  final Value<int> rowid;
  const CategoriasCompanion({
    this.id = const Value.absent(),
    this.nombre = const Value.absent(),
    this.iconoClave = const Value.absent(),
    this.color = const Value.absent(),
    this.tipo = const Value.absent(),
    this.orden = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriasCompanion.insert({
    required String id,
    required String nombre,
    required String iconoClave,
    required int color,
    required TipoMovimiento tipo,
    this.orden = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        nombre = Value(nombre),
        iconoClave = Value(iconoClave),
        color = Value(color),
        tipo = Value(tipo);
  static Insertable<FilaCategoria> custom({
    Expression<String>? id,
    Expression<String>? nombre,
    Expression<String>? iconoClave,
    Expression<int>? color,
    Expression<String>? tipo,
    Expression<int>? orden,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nombre != null) 'nombre': nombre,
      if (iconoClave != null) 'icono_clave': iconoClave,
      if (color != null) 'color': color,
      if (tipo != null) 'tipo': tipo,
      if (orden != null) 'orden': orden,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriasCompanion copyWith(
      {Value<String>? id,
      Value<String>? nombre,
      Value<String>? iconoClave,
      Value<int>? color,
      Value<TipoMovimiento>? tipo,
      Value<int>? orden,
      Value<int>? rowid}) {
    return CategoriasCompanion(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      iconoClave: iconoClave ?? this.iconoClave,
      color: color ?? this.color,
      tipo: tipo ?? this.tipo,
      orden: orden ?? this.orden,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (iconoClave.present) {
      map['icono_clave'] = Variable<String>(iconoClave.value);
    }
    if (color.present) {
      map['color'] = Variable<int>(color.value);
    }
    if (tipo.present) {
      map['tipo'] =
          Variable<String>($CategoriasTable.$convertertipo.toSql(tipo.value));
    }
    if (orden.present) {
      map['orden'] = Variable<int>(orden.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriasCompanion(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('iconoClave: $iconoClave, ')
          ..write('color: $color, ')
          ..write('tipo: $tipo, ')
          ..write('orden: $orden, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PreferenciasTable extends Preferencias
    with TableInfo<$PreferenciasTable, FilaPreferencia> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PreferenciasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _claveMeta = const VerificationMeta('clave');
  @override
  late final GeneratedColumn<String> clave = GeneratedColumn<String>(
      'clave', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _valorMeta = const VerificationMeta('valor');
  @override
  late final GeneratedColumn<String> valor = GeneratedColumn<String>(
      'valor', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [clave, valor];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'preferencias';
  @override
  VerificationContext validateIntegrity(Insertable<FilaPreferencia> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('clave')) {
      context.handle(
          _claveMeta, clave.isAcceptableOrUnknown(data['clave']!, _claveMeta));
    } else if (isInserting) {
      context.missing(_claveMeta);
    }
    if (data.containsKey('valor')) {
      context.handle(
          _valorMeta, valor.isAcceptableOrUnknown(data['valor']!, _valorMeta));
    } else if (isInserting) {
      context.missing(_valorMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {clave};
  @override
  FilaPreferencia map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FilaPreferencia(
      clave: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}clave'])!,
      valor: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}valor'])!,
    );
  }

  @override
  $PreferenciasTable createAlias(String alias) {
    return $PreferenciasTable(attachedDatabase, alias);
  }
}

class FilaPreferencia extends DataClass implements Insertable<FilaPreferencia> {
  final String clave;
  final String valor;
  const FilaPreferencia({required this.clave, required this.valor});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['clave'] = Variable<String>(clave);
    map['valor'] = Variable<String>(valor);
    return map;
  }

  PreferenciasCompanion toCompanion(bool nullToAbsent) {
    return PreferenciasCompanion(
      clave: Value(clave),
      valor: Value(valor),
    );
  }

  factory FilaPreferencia.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FilaPreferencia(
      clave: serializer.fromJson<String>(json['clave']),
      valor: serializer.fromJson<String>(json['valor']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'clave': serializer.toJson<String>(clave),
      'valor': serializer.toJson<String>(valor),
    };
  }

  FilaPreferencia copyWith({String? clave, String? valor}) => FilaPreferencia(
        clave: clave ?? this.clave,
        valor: valor ?? this.valor,
      );
  FilaPreferencia copyWithCompanion(PreferenciasCompanion data) {
    return FilaPreferencia(
      clave: data.clave.present ? data.clave.value : this.clave,
      valor: data.valor.present ? data.valor.value : this.valor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FilaPreferencia(')
          ..write('clave: $clave, ')
          ..write('valor: $valor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(clave, valor);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FilaPreferencia &&
          other.clave == this.clave &&
          other.valor == this.valor);
}

class PreferenciasCompanion extends UpdateCompanion<FilaPreferencia> {
  final Value<String> clave;
  final Value<String> valor;
  final Value<int> rowid;
  const PreferenciasCompanion({
    this.clave = const Value.absent(),
    this.valor = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PreferenciasCompanion.insert({
    required String clave,
    required String valor,
    this.rowid = const Value.absent(),
  })  : clave = Value(clave),
        valor = Value(valor);
  static Insertable<FilaPreferencia> custom({
    Expression<String>? clave,
    Expression<String>? valor,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (clave != null) 'clave': clave,
      if (valor != null) 'valor': valor,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PreferenciasCompanion copyWith(
      {Value<String>? clave, Value<String>? valor, Value<int>? rowid}) {
    return PreferenciasCompanion(
      clave: clave ?? this.clave,
      valor: valor ?? this.valor,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (clave.present) {
      map['clave'] = Variable<String>(clave.value);
    }
    if (valor.present) {
      map['valor'] = Variable<String>(valor.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PreferenciasCompanion(')
          ..write('clave: $clave, ')
          ..write('valor: $valor, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AvisosTable extends Avisos with TableInfo<$AvisosTable, FilaAviso> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AvisosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _idAndroidMeta =
      const VerificationMeta('idAndroid');
  @override
  late final GeneratedColumn<String> idAndroid = GeneratedColumn<String>(
      'id_android', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  late final GeneratedColumnWithTypeConverter<FuenteAviso?, String> fuente =
      GeneratedColumn<String>('fuente', aliasedName, true,
              type: DriftSqlType.string, requiredDuringInsert: false)
          .withConverter<FuenteAviso?>($AvisosTable.$converterfuenten);
  @override
  late final GeneratedColumnWithTypeConverter<FormatoAviso?, String> formato =
      GeneratedColumn<String>('formato', aliasedName, true,
              type: DriftSqlType.string, requiredDuringInsert: false)
          .withConverter<FormatoAviso?>($AvisosTable.$converterformaton);
  static const VerificationMeta _senaMeta = const VerificationMeta('sena');
  @override
  late final GeneratedColumn<String> sena = GeneratedColumn<String>(
      'sena', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _textoOriginalMeta =
      const VerificationMeta('textoOriginal');
  @override
  late final GeneratedColumn<String> textoOriginal = GeneratedColumn<String>(
      'texto_original', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _recibidoEnMeta =
      const VerificationMeta('recibidoEn');
  @override
  late final GeneratedColumn<DateTime> recibidoEn = GeneratedColumn<DateTime>(
      'recibido_en', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _reconocidoMeta =
      const VerificationMeta('reconocido');
  @override
  late final GeneratedColumn<bool> reconocido = GeneratedColumn<bool>(
      'reconocido', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("reconocido" IN (0, 1))'));
  static const VerificationMeta _movimientoIdMeta =
      const VerificationMeta('movimientoId');
  @override
  late final GeneratedColumn<String> movimientoId = GeneratedColumn<String>(
      'movimiento_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        idAndroid,
        fuente,
        formato,
        sena,
        textoOriginal,
        recibidoEn,
        reconocido,
        movimientoId
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'avisos';
  @override
  VerificationContext validateIntegrity(Insertable<FilaAviso> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('id_android')) {
      context.handle(_idAndroidMeta,
          idAndroid.isAcceptableOrUnknown(data['id_android']!, _idAndroidMeta));
    }
    if (data.containsKey('sena')) {
      context.handle(
          _senaMeta, sena.isAcceptableOrUnknown(data['sena']!, _senaMeta));
    }
    if (data.containsKey('texto_original')) {
      context.handle(
          _textoOriginalMeta,
          textoOriginal.isAcceptableOrUnknown(
              data['texto_original']!, _textoOriginalMeta));
    }
    if (data.containsKey('recibido_en')) {
      context.handle(
          _recibidoEnMeta,
          recibidoEn.isAcceptableOrUnknown(
              data['recibido_en']!, _recibidoEnMeta));
    } else if (isInserting) {
      context.missing(_recibidoEnMeta);
    }
    if (data.containsKey('reconocido')) {
      context.handle(
          _reconocidoMeta,
          reconocido.isAcceptableOrUnknown(
              data['reconocido']!, _reconocidoMeta));
    } else if (isInserting) {
      context.missing(_reconocidoMeta);
    }
    if (data.containsKey('movimiento_id')) {
      context.handle(
          _movimientoIdMeta,
          movimientoId.isAcceptableOrUnknown(
              data['movimiento_id']!, _movimientoIdMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FilaAviso map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FilaAviso(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      idAndroid: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id_android']),
      fuente: $AvisosTable.$converterfuenten.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}fuente'])),
      formato: $AvisosTable.$converterformaton.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}formato'])),
      sena: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sena'])!,
      textoOriginal: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}texto_original'])!,
      recibidoEn: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}recibido_en'])!,
      reconocido: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}reconocido'])!,
      movimientoId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}movimiento_id']),
    );
  }

  @override
  $AvisosTable createAlias(String alias) {
    return $AvisosTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<FuenteAviso, String, String> $converterfuente =
      const EnumNameConverter<FuenteAviso>(FuenteAviso.values);
  static JsonTypeConverter2<FuenteAviso?, String?, String?> $converterfuenten =
      JsonTypeConverter2.asNullable($converterfuente);
  static JsonTypeConverter2<FormatoAviso, String, String> $converterformato =
      const EnumNameConverter<FormatoAviso>(FormatoAviso.values);
  static JsonTypeConverter2<FormatoAviso?, String?, String?>
      $converterformaton = JsonTypeConverter2.asNullable($converterformato);
}

class FilaAviso extends DataClass implements Insertable<FilaAviso> {
  final String id;

  /// Identificador que le pone Android a la notificación (llega en la parte 2D). Null si
  /// el aviso se pegó a mano en la pantalla de prueba.
  final String? idAndroid;

  /// De qué app vino (Yape o Banco de la Nación). Null si no se sabe.
  final FuenteAviso? fuente;

  /// Qué formato de mensaje era (Yape con código, SMS de transferencia enviada, correo…).
  /// Sirve para saber qué avisos de una misma operación ya se juntaron. Null en los avisos
  /// no entendidos y en los anteriores a la Fase 3.
  final FormatoAviso? formato;

  /// La "seña" que hace único al aviso (ver dominio/reglas_avisos.dart). Vacía si no tiene.
  final String sena;

  /// El texto del aviso, SOLO si no se entendió. Vacío en los demás.
  final String textoOriginal;
  final DateTime recibidoEn;

  /// True si algún lector lo entendió.
  final bool reconocido;

  /// El movimiento que se registró (o al que se unió) con este aviso.
  final String? movimientoId;
  const FilaAviso(
      {required this.id,
      this.idAndroid,
      this.fuente,
      this.formato,
      required this.sena,
      required this.textoOriginal,
      required this.recibidoEn,
      required this.reconocido,
      this.movimientoId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || idAndroid != null) {
      map['id_android'] = Variable<String>(idAndroid);
    }
    if (!nullToAbsent || fuente != null) {
      map['fuente'] =
          Variable<String>($AvisosTable.$converterfuenten.toSql(fuente));
    }
    if (!nullToAbsent || formato != null) {
      map['formato'] =
          Variable<String>($AvisosTable.$converterformaton.toSql(formato));
    }
    map['sena'] = Variable<String>(sena);
    map['texto_original'] = Variable<String>(textoOriginal);
    map['recibido_en'] = Variable<DateTime>(recibidoEn);
    map['reconocido'] = Variable<bool>(reconocido);
    if (!nullToAbsent || movimientoId != null) {
      map['movimiento_id'] = Variable<String>(movimientoId);
    }
    return map;
  }

  AvisosCompanion toCompanion(bool nullToAbsent) {
    return AvisosCompanion(
      id: Value(id),
      idAndroid: idAndroid == null && nullToAbsent
          ? const Value.absent()
          : Value(idAndroid),
      fuente:
          fuente == null && nullToAbsent ? const Value.absent() : Value(fuente),
      formato: formato == null && nullToAbsent
          ? const Value.absent()
          : Value(formato),
      sena: Value(sena),
      textoOriginal: Value(textoOriginal),
      recibidoEn: Value(recibidoEn),
      reconocido: Value(reconocido),
      movimientoId: movimientoId == null && nullToAbsent
          ? const Value.absent()
          : Value(movimientoId),
    );
  }

  factory FilaAviso.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FilaAviso(
      id: serializer.fromJson<String>(json['id']),
      idAndroid: serializer.fromJson<String?>(json['idAndroid']),
      fuente: $AvisosTable.$converterfuenten
          .fromJson(serializer.fromJson<String?>(json['fuente'])),
      formato: $AvisosTable.$converterformaton
          .fromJson(serializer.fromJson<String?>(json['formato'])),
      sena: serializer.fromJson<String>(json['sena']),
      textoOriginal: serializer.fromJson<String>(json['textoOriginal']),
      recibidoEn: serializer.fromJson<DateTime>(json['recibidoEn']),
      reconocido: serializer.fromJson<bool>(json['reconocido']),
      movimientoId: serializer.fromJson<String?>(json['movimientoId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'idAndroid': serializer.toJson<String?>(idAndroid),
      'fuente': serializer
          .toJson<String?>($AvisosTable.$converterfuenten.toJson(fuente)),
      'formato': serializer
          .toJson<String?>($AvisosTable.$converterformaton.toJson(formato)),
      'sena': serializer.toJson<String>(sena),
      'textoOriginal': serializer.toJson<String>(textoOriginal),
      'recibidoEn': serializer.toJson<DateTime>(recibidoEn),
      'reconocido': serializer.toJson<bool>(reconocido),
      'movimientoId': serializer.toJson<String?>(movimientoId),
    };
  }

  FilaAviso copyWith(
          {String? id,
          Value<String?> idAndroid = const Value.absent(),
          Value<FuenteAviso?> fuente = const Value.absent(),
          Value<FormatoAviso?> formato = const Value.absent(),
          String? sena,
          String? textoOriginal,
          DateTime? recibidoEn,
          bool? reconocido,
          Value<String?> movimientoId = const Value.absent()}) =>
      FilaAviso(
        id: id ?? this.id,
        idAndroid: idAndroid.present ? idAndroid.value : this.idAndroid,
        fuente: fuente.present ? fuente.value : this.fuente,
        formato: formato.present ? formato.value : this.formato,
        sena: sena ?? this.sena,
        textoOriginal: textoOriginal ?? this.textoOriginal,
        recibidoEn: recibidoEn ?? this.recibidoEn,
        reconocido: reconocido ?? this.reconocido,
        movimientoId:
            movimientoId.present ? movimientoId.value : this.movimientoId,
      );
  FilaAviso copyWithCompanion(AvisosCompanion data) {
    return FilaAviso(
      id: data.id.present ? data.id.value : this.id,
      idAndroid: data.idAndroid.present ? data.idAndroid.value : this.idAndroid,
      fuente: data.fuente.present ? data.fuente.value : this.fuente,
      formato: data.formato.present ? data.formato.value : this.formato,
      sena: data.sena.present ? data.sena.value : this.sena,
      textoOriginal: data.textoOriginal.present
          ? data.textoOriginal.value
          : this.textoOriginal,
      recibidoEn:
          data.recibidoEn.present ? data.recibidoEn.value : this.recibidoEn,
      reconocido:
          data.reconocido.present ? data.reconocido.value : this.reconocido,
      movimientoId: data.movimientoId.present
          ? data.movimientoId.value
          : this.movimientoId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FilaAviso(')
          ..write('id: $id, ')
          ..write('idAndroid: $idAndroid, ')
          ..write('fuente: $fuente, ')
          ..write('formato: $formato, ')
          ..write('sena: $sena, ')
          ..write('textoOriginal: $textoOriginal, ')
          ..write('recibidoEn: $recibidoEn, ')
          ..write('reconocido: $reconocido, ')
          ..write('movimientoId: $movimientoId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, idAndroid, fuente, formato, sena,
      textoOriginal, recibidoEn, reconocido, movimientoId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FilaAviso &&
          other.id == this.id &&
          other.idAndroid == this.idAndroid &&
          other.fuente == this.fuente &&
          other.formato == this.formato &&
          other.sena == this.sena &&
          other.textoOriginal == this.textoOriginal &&
          other.recibidoEn == this.recibidoEn &&
          other.reconocido == this.reconocido &&
          other.movimientoId == this.movimientoId);
}

class AvisosCompanion extends UpdateCompanion<FilaAviso> {
  final Value<String> id;
  final Value<String?> idAndroid;
  final Value<FuenteAviso?> fuente;
  final Value<FormatoAviso?> formato;
  final Value<String> sena;
  final Value<String> textoOriginal;
  final Value<DateTime> recibidoEn;
  final Value<bool> reconocido;
  final Value<String?> movimientoId;
  final Value<int> rowid;
  const AvisosCompanion({
    this.id = const Value.absent(),
    this.idAndroid = const Value.absent(),
    this.fuente = const Value.absent(),
    this.formato = const Value.absent(),
    this.sena = const Value.absent(),
    this.textoOriginal = const Value.absent(),
    this.recibidoEn = const Value.absent(),
    this.reconocido = const Value.absent(),
    this.movimientoId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AvisosCompanion.insert({
    required String id,
    this.idAndroid = const Value.absent(),
    this.fuente = const Value.absent(),
    this.formato = const Value.absent(),
    this.sena = const Value.absent(),
    this.textoOriginal = const Value.absent(),
    required DateTime recibidoEn,
    required bool reconocido,
    this.movimientoId = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        recibidoEn = Value(recibidoEn),
        reconocido = Value(reconocido);
  static Insertable<FilaAviso> custom({
    Expression<String>? id,
    Expression<String>? idAndroid,
    Expression<String>? fuente,
    Expression<String>? formato,
    Expression<String>? sena,
    Expression<String>? textoOriginal,
    Expression<DateTime>? recibidoEn,
    Expression<bool>? reconocido,
    Expression<String>? movimientoId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (idAndroid != null) 'id_android': idAndroid,
      if (fuente != null) 'fuente': fuente,
      if (formato != null) 'formato': formato,
      if (sena != null) 'sena': sena,
      if (textoOriginal != null) 'texto_original': textoOriginal,
      if (recibidoEn != null) 'recibido_en': recibidoEn,
      if (reconocido != null) 'reconocido': reconocido,
      if (movimientoId != null) 'movimiento_id': movimientoId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AvisosCompanion copyWith(
      {Value<String>? id,
      Value<String?>? idAndroid,
      Value<FuenteAviso?>? fuente,
      Value<FormatoAviso?>? formato,
      Value<String>? sena,
      Value<String>? textoOriginal,
      Value<DateTime>? recibidoEn,
      Value<bool>? reconocido,
      Value<String?>? movimientoId,
      Value<int>? rowid}) {
    return AvisosCompanion(
      id: id ?? this.id,
      idAndroid: idAndroid ?? this.idAndroid,
      fuente: fuente ?? this.fuente,
      formato: formato ?? this.formato,
      sena: sena ?? this.sena,
      textoOriginal: textoOriginal ?? this.textoOriginal,
      recibidoEn: recibidoEn ?? this.recibidoEn,
      reconocido: reconocido ?? this.reconocido,
      movimientoId: movimientoId ?? this.movimientoId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (idAndroid.present) {
      map['id_android'] = Variable<String>(idAndroid.value);
    }
    if (fuente.present) {
      map['fuente'] =
          Variable<String>($AvisosTable.$converterfuenten.toSql(fuente.value));
    }
    if (formato.present) {
      map['formato'] = Variable<String>(
          $AvisosTable.$converterformaton.toSql(formato.value));
    }
    if (sena.present) {
      map['sena'] = Variable<String>(sena.value);
    }
    if (textoOriginal.present) {
      map['texto_original'] = Variable<String>(textoOriginal.value);
    }
    if (recibidoEn.present) {
      map['recibido_en'] = Variable<DateTime>(recibidoEn.value);
    }
    if (reconocido.present) {
      map['reconocido'] = Variable<bool>(reconocido.value);
    }
    if (movimientoId.present) {
      map['movimiento_id'] = Variable<String>(movimientoId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AvisosCompanion(')
          ..write('id: $id, ')
          ..write('idAndroid: $idAndroid, ')
          ..write('fuente: $fuente, ')
          ..write('formato: $formato, ')
          ..write('sena: $sena, ')
          ..write('textoOriginal: $textoOriginal, ')
          ..write('recibidoEn: $recibidoEn, ')
          ..write('reconocido: $reconocido, ')
          ..write('movimientoId: $movimientoId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GastosFijosTable extends GastosFijos
    with TableInfo<$GastosFijosTable, FilaGastoFijo> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GastosFijosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
      'nombre', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _montoCentimosMeta =
      const VerificationMeta('montoCentimos');
  @override
  late final GeneratedColumn<int> montoCentimos = GeneratedColumn<int>(
      'monto_centimos', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _categoriaIdMeta =
      const VerificationMeta('categoriaId');
  @override
  late final GeneratedColumn<String> categoriaId = GeneratedColumn<String>(
      'categoria_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _diaDelMesMeta =
      const VerificationMeta('diaDelMes');
  @override
  late final GeneratedColumn<int> diaDelMes = GeneratedColumn<int>(
      'dia_del_mes', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  late final GeneratedColumnWithTypeConverter<MetodoPago, String> metodo =
      GeneratedColumn<String>('metodo', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<MetodoPago>($GastosFijosTable.$convertermetodo);
  @override
  List<GeneratedColumn> get $columns =>
      [id, nombre, montoCentimos, categoriaId, diaDelMes, metodo];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'gastos_fijos';
  @override
  VerificationContext validateIntegrity(Insertable<FilaGastoFijo> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('nombre')) {
      context.handle(_nombreMeta,
          nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta));
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('monto_centimos')) {
      context.handle(
          _montoCentimosMeta,
          montoCentimos.isAcceptableOrUnknown(
              data['monto_centimos']!, _montoCentimosMeta));
    } else if (isInserting) {
      context.missing(_montoCentimosMeta);
    }
    if (data.containsKey('categoria_id')) {
      context.handle(
          _categoriaIdMeta,
          categoriaId.isAcceptableOrUnknown(
              data['categoria_id']!, _categoriaIdMeta));
    } else if (isInserting) {
      context.missing(_categoriaIdMeta);
    }
    if (data.containsKey('dia_del_mes')) {
      context.handle(
          _diaDelMesMeta,
          diaDelMes.isAcceptableOrUnknown(
              data['dia_del_mes']!, _diaDelMesMeta));
    } else if (isInserting) {
      context.missing(_diaDelMesMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FilaGastoFijo map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FilaGastoFijo(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      nombre: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}nombre'])!,
      montoCentimos: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}monto_centimos'])!,
      categoriaId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}categoria_id'])!,
      diaDelMes: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}dia_del_mes'])!,
      metodo: $GastosFijosTable.$convertermetodo.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}metodo'])!),
    );
  }

  @override
  $GastosFijosTable createAlias(String alias) {
    return $GastosFijosTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<MetodoPago, String, String> $convertermetodo =
      const EnumNameConverter<MetodoPago>(MetodoPago.values);
}

class FilaGastoFijo extends DataClass implements Insertable<FilaGastoFijo> {
  final String id;
  final String nombre;
  final int montoCentimos;
  final String categoriaId;

  /// Día del mes en que vence (1 a 31).
  final int diaDelMes;
  final MetodoPago metodo;
  const FilaGastoFijo(
      {required this.id,
      required this.nombre,
      required this.montoCentimos,
      required this.categoriaId,
      required this.diaDelMes,
      required this.metodo});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['nombre'] = Variable<String>(nombre);
    map['monto_centimos'] = Variable<int>(montoCentimos);
    map['categoria_id'] = Variable<String>(categoriaId);
    map['dia_del_mes'] = Variable<int>(diaDelMes);
    {
      map['metodo'] =
          Variable<String>($GastosFijosTable.$convertermetodo.toSql(metodo));
    }
    return map;
  }

  GastosFijosCompanion toCompanion(bool nullToAbsent) {
    return GastosFijosCompanion(
      id: Value(id),
      nombre: Value(nombre),
      montoCentimos: Value(montoCentimos),
      categoriaId: Value(categoriaId),
      diaDelMes: Value(diaDelMes),
      metodo: Value(metodo),
    );
  }

  factory FilaGastoFijo.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FilaGastoFijo(
      id: serializer.fromJson<String>(json['id']),
      nombre: serializer.fromJson<String>(json['nombre']),
      montoCentimos: serializer.fromJson<int>(json['montoCentimos']),
      categoriaId: serializer.fromJson<String>(json['categoriaId']),
      diaDelMes: serializer.fromJson<int>(json['diaDelMes']),
      metodo: $GastosFijosTable.$convertermetodo
          .fromJson(serializer.fromJson<String>(json['metodo'])),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nombre': serializer.toJson<String>(nombre),
      'montoCentimos': serializer.toJson<int>(montoCentimos),
      'categoriaId': serializer.toJson<String>(categoriaId),
      'diaDelMes': serializer.toJson<int>(diaDelMes),
      'metodo': serializer
          .toJson<String>($GastosFijosTable.$convertermetodo.toJson(metodo)),
    };
  }

  FilaGastoFijo copyWith(
          {String? id,
          String? nombre,
          int? montoCentimos,
          String? categoriaId,
          int? diaDelMes,
          MetodoPago? metodo}) =>
      FilaGastoFijo(
        id: id ?? this.id,
        nombre: nombre ?? this.nombre,
        montoCentimos: montoCentimos ?? this.montoCentimos,
        categoriaId: categoriaId ?? this.categoriaId,
        diaDelMes: diaDelMes ?? this.diaDelMes,
        metodo: metodo ?? this.metodo,
      );
  FilaGastoFijo copyWithCompanion(GastosFijosCompanion data) {
    return FilaGastoFijo(
      id: data.id.present ? data.id.value : this.id,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      montoCentimos: data.montoCentimos.present
          ? data.montoCentimos.value
          : this.montoCentimos,
      categoriaId:
          data.categoriaId.present ? data.categoriaId.value : this.categoriaId,
      diaDelMes: data.diaDelMes.present ? data.diaDelMes.value : this.diaDelMes,
      metodo: data.metodo.present ? data.metodo.value : this.metodo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FilaGastoFijo(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('montoCentimos: $montoCentimos, ')
          ..write('categoriaId: $categoriaId, ')
          ..write('diaDelMes: $diaDelMes, ')
          ..write('metodo: $metodo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, nombre, montoCentimos, categoriaId, diaDelMes, metodo);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FilaGastoFijo &&
          other.id == this.id &&
          other.nombre == this.nombre &&
          other.montoCentimos == this.montoCentimos &&
          other.categoriaId == this.categoriaId &&
          other.diaDelMes == this.diaDelMes &&
          other.metodo == this.metodo);
}

class GastosFijosCompanion extends UpdateCompanion<FilaGastoFijo> {
  final Value<String> id;
  final Value<String> nombre;
  final Value<int> montoCentimos;
  final Value<String> categoriaId;
  final Value<int> diaDelMes;
  final Value<MetodoPago> metodo;
  final Value<int> rowid;
  const GastosFijosCompanion({
    this.id = const Value.absent(),
    this.nombre = const Value.absent(),
    this.montoCentimos = const Value.absent(),
    this.categoriaId = const Value.absent(),
    this.diaDelMes = const Value.absent(),
    this.metodo = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GastosFijosCompanion.insert({
    required String id,
    required String nombre,
    required int montoCentimos,
    required String categoriaId,
    required int diaDelMes,
    required MetodoPago metodo,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        nombre = Value(nombre),
        montoCentimos = Value(montoCentimos),
        categoriaId = Value(categoriaId),
        diaDelMes = Value(diaDelMes),
        metodo = Value(metodo);
  static Insertable<FilaGastoFijo> custom({
    Expression<String>? id,
    Expression<String>? nombre,
    Expression<int>? montoCentimos,
    Expression<String>? categoriaId,
    Expression<int>? diaDelMes,
    Expression<String>? metodo,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nombre != null) 'nombre': nombre,
      if (montoCentimos != null) 'monto_centimos': montoCentimos,
      if (categoriaId != null) 'categoria_id': categoriaId,
      if (diaDelMes != null) 'dia_del_mes': diaDelMes,
      if (metodo != null) 'metodo': metodo,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GastosFijosCompanion copyWith(
      {Value<String>? id,
      Value<String>? nombre,
      Value<int>? montoCentimos,
      Value<String>? categoriaId,
      Value<int>? diaDelMes,
      Value<MetodoPago>? metodo,
      Value<int>? rowid}) {
    return GastosFijosCompanion(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      montoCentimos: montoCentimos ?? this.montoCentimos,
      categoriaId: categoriaId ?? this.categoriaId,
      diaDelMes: diaDelMes ?? this.diaDelMes,
      metodo: metodo ?? this.metodo,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (montoCentimos.present) {
      map['monto_centimos'] = Variable<int>(montoCentimos.value);
    }
    if (categoriaId.present) {
      map['categoria_id'] = Variable<String>(categoriaId.value);
    }
    if (diaDelMes.present) {
      map['dia_del_mes'] = Variable<int>(diaDelMes.value);
    }
    if (metodo.present) {
      map['metodo'] = Variable<String>(
          $GastosFijosTable.$convertermetodo.toSql(metodo.value));
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GastosFijosCompanion(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('montoCentimos: $montoCentimos, ')
          ..write('categoriaId: $categoriaId, ')
          ..write('diaDelMes: $diaDelMes, ')
          ..write('metodo: $metodo, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PresupuestosTable extends Presupuestos
    with TableInfo<$PresupuestosTable, FilaPresupuesto> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PresupuestosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _categoriaIdMeta =
      const VerificationMeta('categoriaId');
  @override
  late final GeneratedColumn<String> categoriaId = GeneratedColumn<String>(
      'categoria_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _limiteCentimosMeta =
      const VerificationMeta('limiteCentimos');
  @override
  late final GeneratedColumn<int> limiteCentimos = GeneratedColumn<int>(
      'limite_centimos', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [categoriaId, limiteCentimos];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'presupuestos';
  @override
  VerificationContext validateIntegrity(Insertable<FilaPresupuesto> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('categoria_id')) {
      context.handle(
          _categoriaIdMeta,
          categoriaId.isAcceptableOrUnknown(
              data['categoria_id']!, _categoriaIdMeta));
    } else if (isInserting) {
      context.missing(_categoriaIdMeta);
    }
    if (data.containsKey('limite_centimos')) {
      context.handle(
          _limiteCentimosMeta,
          limiteCentimos.isAcceptableOrUnknown(
              data['limite_centimos']!, _limiteCentimosMeta));
    } else if (isInserting) {
      context.missing(_limiteCentimosMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {categoriaId};
  @override
  FilaPresupuesto map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FilaPresupuesto(
      categoriaId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}categoria_id'])!,
      limiteCentimos: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}limite_centimos'])!,
    );
  }

  @override
  $PresupuestosTable createAlias(String alias) {
    return $PresupuestosTable(attachedDatabase, alias);
  }
}

class FilaPresupuesto extends DataClass implements Insertable<FilaPresupuesto> {
  final String categoriaId;
  final int limiteCentimos;
  const FilaPresupuesto(
      {required this.categoriaId, required this.limiteCentimos});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['categoria_id'] = Variable<String>(categoriaId);
    map['limite_centimos'] = Variable<int>(limiteCentimos);
    return map;
  }

  PresupuestosCompanion toCompanion(bool nullToAbsent) {
    return PresupuestosCompanion(
      categoriaId: Value(categoriaId),
      limiteCentimos: Value(limiteCentimos),
    );
  }

  factory FilaPresupuesto.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FilaPresupuesto(
      categoriaId: serializer.fromJson<String>(json['categoriaId']),
      limiteCentimos: serializer.fromJson<int>(json['limiteCentimos']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'categoriaId': serializer.toJson<String>(categoriaId),
      'limiteCentimos': serializer.toJson<int>(limiteCentimos),
    };
  }

  FilaPresupuesto copyWith({String? categoriaId, int? limiteCentimos}) =>
      FilaPresupuesto(
        categoriaId: categoriaId ?? this.categoriaId,
        limiteCentimos: limiteCentimos ?? this.limiteCentimos,
      );
  FilaPresupuesto copyWithCompanion(PresupuestosCompanion data) {
    return FilaPresupuesto(
      categoriaId:
          data.categoriaId.present ? data.categoriaId.value : this.categoriaId,
      limiteCentimos: data.limiteCentimos.present
          ? data.limiteCentimos.value
          : this.limiteCentimos,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FilaPresupuesto(')
          ..write('categoriaId: $categoriaId, ')
          ..write('limiteCentimos: $limiteCentimos')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(categoriaId, limiteCentimos);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FilaPresupuesto &&
          other.categoriaId == this.categoriaId &&
          other.limiteCentimos == this.limiteCentimos);
}

class PresupuestosCompanion extends UpdateCompanion<FilaPresupuesto> {
  final Value<String> categoriaId;
  final Value<int> limiteCentimos;
  final Value<int> rowid;
  const PresupuestosCompanion({
    this.categoriaId = const Value.absent(),
    this.limiteCentimos = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PresupuestosCompanion.insert({
    required String categoriaId,
    required int limiteCentimos,
    this.rowid = const Value.absent(),
  })  : categoriaId = Value(categoriaId),
        limiteCentimos = Value(limiteCentimos);
  static Insertable<FilaPresupuesto> custom({
    Expression<String>? categoriaId,
    Expression<int>? limiteCentimos,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (categoriaId != null) 'categoria_id': categoriaId,
      if (limiteCentimos != null) 'limite_centimos': limiteCentimos,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PresupuestosCompanion copyWith(
      {Value<String>? categoriaId,
      Value<int>? limiteCentimos,
      Value<int>? rowid}) {
    return PresupuestosCompanion(
      categoriaId: categoriaId ?? this.categoriaId,
      limiteCentimos: limiteCentimos ?? this.limiteCentimos,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (categoriaId.present) {
      map['categoria_id'] = Variable<String>(categoriaId.value);
    }
    if (limiteCentimos.present) {
      map['limite_centimos'] = Variable<int>(limiteCentimos.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PresupuestosCompanion(')
          ..write('categoriaId: $categoriaId, ')
          ..write('limiteCentimos: $limiteCentimos, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MetasTable extends Metas with TableInfo<$MetasTable, FilaMeta> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MetasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
      'nombre', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _objetivoCentimosMeta =
      const VerificationMeta('objetivoCentimos');
  @override
  late final GeneratedColumn<int> objetivoCentimos = GeneratedColumn<int>(
      'objetivo_centimos', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _ahorradoCentimosMeta =
      const VerificationMeta('ahorradoCentimos');
  @override
  late final GeneratedColumn<int> ahorradoCentimos = GeneratedColumn<int>(
      'ahorrado_centimos', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _fechaLimiteMeta =
      const VerificationMeta('fechaLimite');
  @override
  late final GeneratedColumn<DateTime> fechaLimite = GeneratedColumn<DateTime>(
      'fecha_limite', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _creadaEnMeta =
      const VerificationMeta('creadaEn');
  @override
  late final GeneratedColumn<DateTime> creadaEn = GeneratedColumn<DateTime>(
      'creada_en', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, nombre, objetivoCentimos, ahorradoCentimos, fechaLimite, creadaEn];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'metas';
  @override
  VerificationContext validateIntegrity(Insertable<FilaMeta> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('nombre')) {
      context.handle(_nombreMeta,
          nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta));
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('objetivo_centimos')) {
      context.handle(
          _objetivoCentimosMeta,
          objetivoCentimos.isAcceptableOrUnknown(
              data['objetivo_centimos']!, _objetivoCentimosMeta));
    } else if (isInserting) {
      context.missing(_objetivoCentimosMeta);
    }
    if (data.containsKey('ahorrado_centimos')) {
      context.handle(
          _ahorradoCentimosMeta,
          ahorradoCentimos.isAcceptableOrUnknown(
              data['ahorrado_centimos']!, _ahorradoCentimosMeta));
    }
    if (data.containsKey('fecha_limite')) {
      context.handle(
          _fechaLimiteMeta,
          fechaLimite.isAcceptableOrUnknown(
              data['fecha_limite']!, _fechaLimiteMeta));
    }
    if (data.containsKey('creada_en')) {
      context.handle(_creadaEnMeta,
          creadaEn.isAcceptableOrUnknown(data['creada_en']!, _creadaEnMeta));
    } else if (isInserting) {
      context.missing(_creadaEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FilaMeta map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FilaMeta(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      nombre: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}nombre'])!,
      objetivoCentimos: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}objetivo_centimos'])!,
      ahorradoCentimos: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}ahorrado_centimos'])!,
      fechaLimite: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}fecha_limite']),
      creadaEn: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}creada_en'])!,
    );
  }

  @override
  $MetasTable createAlias(String alias) {
    return $MetasTable(attachedDatabase, alias);
  }
}

class FilaMeta extends DataClass implements Insertable<FilaMeta> {
  final String id;
  final String nombre;
  final int objetivoCentimos;
  final int ahorradoCentimos;

  /// Para cuándo se quiere cumplir. Null si no tiene fecha.
  final DateTime? fechaLimite;
  final DateTime creadaEn;
  const FilaMeta(
      {required this.id,
      required this.nombre,
      required this.objetivoCentimos,
      required this.ahorradoCentimos,
      this.fechaLimite,
      required this.creadaEn});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['nombre'] = Variable<String>(nombre);
    map['objetivo_centimos'] = Variable<int>(objetivoCentimos);
    map['ahorrado_centimos'] = Variable<int>(ahorradoCentimos);
    if (!nullToAbsent || fechaLimite != null) {
      map['fecha_limite'] = Variable<DateTime>(fechaLimite);
    }
    map['creada_en'] = Variable<DateTime>(creadaEn);
    return map;
  }

  MetasCompanion toCompanion(bool nullToAbsent) {
    return MetasCompanion(
      id: Value(id),
      nombre: Value(nombre),
      objetivoCentimos: Value(objetivoCentimos),
      ahorradoCentimos: Value(ahorradoCentimos),
      fechaLimite: fechaLimite == null && nullToAbsent
          ? const Value.absent()
          : Value(fechaLimite),
      creadaEn: Value(creadaEn),
    );
  }

  factory FilaMeta.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FilaMeta(
      id: serializer.fromJson<String>(json['id']),
      nombre: serializer.fromJson<String>(json['nombre']),
      objetivoCentimos: serializer.fromJson<int>(json['objetivoCentimos']),
      ahorradoCentimos: serializer.fromJson<int>(json['ahorradoCentimos']),
      fechaLimite: serializer.fromJson<DateTime?>(json['fechaLimite']),
      creadaEn: serializer.fromJson<DateTime>(json['creadaEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nombre': serializer.toJson<String>(nombre),
      'objetivoCentimos': serializer.toJson<int>(objetivoCentimos),
      'ahorradoCentimos': serializer.toJson<int>(ahorradoCentimos),
      'fechaLimite': serializer.toJson<DateTime?>(fechaLimite),
      'creadaEn': serializer.toJson<DateTime>(creadaEn),
    };
  }

  FilaMeta copyWith(
          {String? id,
          String? nombre,
          int? objetivoCentimos,
          int? ahorradoCentimos,
          Value<DateTime?> fechaLimite = const Value.absent(),
          DateTime? creadaEn}) =>
      FilaMeta(
        id: id ?? this.id,
        nombre: nombre ?? this.nombre,
        objetivoCentimos: objetivoCentimos ?? this.objetivoCentimos,
        ahorradoCentimos: ahorradoCentimos ?? this.ahorradoCentimos,
        fechaLimite: fechaLimite.present ? fechaLimite.value : this.fechaLimite,
        creadaEn: creadaEn ?? this.creadaEn,
      );
  FilaMeta copyWithCompanion(MetasCompanion data) {
    return FilaMeta(
      id: data.id.present ? data.id.value : this.id,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      objetivoCentimos: data.objetivoCentimos.present
          ? data.objetivoCentimos.value
          : this.objetivoCentimos,
      ahorradoCentimos: data.ahorradoCentimos.present
          ? data.ahorradoCentimos.value
          : this.ahorradoCentimos,
      fechaLimite:
          data.fechaLimite.present ? data.fechaLimite.value : this.fechaLimite,
      creadaEn: data.creadaEn.present ? data.creadaEn.value : this.creadaEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FilaMeta(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('objetivoCentimos: $objetivoCentimos, ')
          ..write('ahorradoCentimos: $ahorradoCentimos, ')
          ..write('fechaLimite: $fechaLimite, ')
          ..write('creadaEn: $creadaEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, nombre, objetivoCentimos, ahorradoCentimos, fechaLimite, creadaEn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FilaMeta &&
          other.id == this.id &&
          other.nombre == this.nombre &&
          other.objetivoCentimos == this.objetivoCentimos &&
          other.ahorradoCentimos == this.ahorradoCentimos &&
          other.fechaLimite == this.fechaLimite &&
          other.creadaEn == this.creadaEn);
}

class MetasCompanion extends UpdateCompanion<FilaMeta> {
  final Value<String> id;
  final Value<String> nombre;
  final Value<int> objetivoCentimos;
  final Value<int> ahorradoCentimos;
  final Value<DateTime?> fechaLimite;
  final Value<DateTime> creadaEn;
  final Value<int> rowid;
  const MetasCompanion({
    this.id = const Value.absent(),
    this.nombre = const Value.absent(),
    this.objetivoCentimos = const Value.absent(),
    this.ahorradoCentimos = const Value.absent(),
    this.fechaLimite = const Value.absent(),
    this.creadaEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MetasCompanion.insert({
    required String id,
    required String nombre,
    required int objetivoCentimos,
    this.ahorradoCentimos = const Value.absent(),
    this.fechaLimite = const Value.absent(),
    required DateTime creadaEn,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        nombre = Value(nombre),
        objetivoCentimos = Value(objetivoCentimos),
        creadaEn = Value(creadaEn);
  static Insertable<FilaMeta> custom({
    Expression<String>? id,
    Expression<String>? nombre,
    Expression<int>? objetivoCentimos,
    Expression<int>? ahorradoCentimos,
    Expression<DateTime>? fechaLimite,
    Expression<DateTime>? creadaEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nombre != null) 'nombre': nombre,
      if (objetivoCentimos != null) 'objetivo_centimos': objetivoCentimos,
      if (ahorradoCentimos != null) 'ahorrado_centimos': ahorradoCentimos,
      if (fechaLimite != null) 'fecha_limite': fechaLimite,
      if (creadaEn != null) 'creada_en': creadaEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MetasCompanion copyWith(
      {Value<String>? id,
      Value<String>? nombre,
      Value<int>? objetivoCentimos,
      Value<int>? ahorradoCentimos,
      Value<DateTime?>? fechaLimite,
      Value<DateTime>? creadaEn,
      Value<int>? rowid}) {
    return MetasCompanion(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      objetivoCentimos: objetivoCentimos ?? this.objetivoCentimos,
      ahorradoCentimos: ahorradoCentimos ?? this.ahorradoCentimos,
      fechaLimite: fechaLimite ?? this.fechaLimite,
      creadaEn: creadaEn ?? this.creadaEn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (objetivoCentimos.present) {
      map['objetivo_centimos'] = Variable<int>(objetivoCentimos.value);
    }
    if (ahorradoCentimos.present) {
      map['ahorrado_centimos'] = Variable<int>(ahorradoCentimos.value);
    }
    if (fechaLimite.present) {
      map['fecha_limite'] = Variable<DateTime>(fechaLimite.value);
    }
    if (creadaEn.present) {
      map['creada_en'] = Variable<DateTime>(creadaEn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MetasCompanion(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('objetivoCentimos: $objetivoCentimos, ')
          ..write('ahorradoCentimos: $ahorradoCentimos, ')
          ..write('fechaLimite: $fechaLimite, ')
          ..write('creadaEn: $creadaEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$BaseDeDatos extends GeneratedDatabase {
  _$BaseDeDatos(QueryExecutor e) : super(e);
  $BaseDeDatosManager get managers => $BaseDeDatosManager(this);
  late final $MovimientosTable movimientos = $MovimientosTable(this);
  late final $CategoriasTable categorias = $CategoriasTable(this);
  late final $PreferenciasTable preferencias = $PreferenciasTable(this);
  late final $AvisosTable avisos = $AvisosTable(this);
  late final $GastosFijosTable gastosFijos = $GastosFijosTable(this);
  late final $PresupuestosTable presupuestos = $PresupuestosTable(this);
  late final $MetasTable metas = $MetasTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        movimientos,
        categorias,
        preferencias,
        avisos,
        gastosFijos,
        presupuestos,
        metas
      ];
}

typedef $$MovimientosTableCreateCompanionBuilder = MovimientosCompanion
    Function({
  required String id,
  required TipoMovimiento tipo,
  required int montoCentimos,
  required Moneda moneda,
  required String categoriaId,
  required DateTime fecha,
  required MetodoPago metodo,
  Value<String> nota,
  Value<String> comercio,
  Value<String?> banco,
  required OrigenDato origen,
  Value<bool> esGastoFijo,
  Value<bool> porRevisar,
  Value<bool> entreMisCuentas,
  Value<int> rowid,
});
typedef $$MovimientosTableUpdateCompanionBuilder = MovimientosCompanion
    Function({
  Value<String> id,
  Value<TipoMovimiento> tipo,
  Value<int> montoCentimos,
  Value<Moneda> moneda,
  Value<String> categoriaId,
  Value<DateTime> fecha,
  Value<MetodoPago> metodo,
  Value<String> nota,
  Value<String> comercio,
  Value<String?> banco,
  Value<OrigenDato> origen,
  Value<bool> esGastoFijo,
  Value<bool> porRevisar,
  Value<bool> entreMisCuentas,
  Value<int> rowid,
});

class $$MovimientosTableFilterComposer
    extends Composer<_$BaseDeDatos, $MovimientosTable> {
  $$MovimientosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<TipoMovimiento, TipoMovimiento, String>
      get tipo => $composableBuilder(
          column: $table.tipo,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get montoCentimos => $composableBuilder(
      column: $table.montoCentimos, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Moneda, Moneda, String> get moneda =>
      $composableBuilder(
          column: $table.moneda,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get categoriaId => $composableBuilder(
      column: $table.categoriaId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get fecha => $composableBuilder(
      column: $table.fecha, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<MetodoPago, MetodoPago, String> get metodo =>
      $composableBuilder(
          column: $table.metodo,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get nota => $composableBuilder(
      column: $table.nota, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get comercio => $composableBuilder(
      column: $table.comercio, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get banco => $composableBuilder(
      column: $table.banco, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<OrigenDato, OrigenDato, String> get origen =>
      $composableBuilder(
          column: $table.origen,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<bool> get esGastoFijo => $composableBuilder(
      column: $table.esGastoFijo, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get porRevisar => $composableBuilder(
      column: $table.porRevisar, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get entreMisCuentas => $composableBuilder(
      column: $table.entreMisCuentas,
      builder: (column) => ColumnFilters(column));
}

class $$MovimientosTableOrderingComposer
    extends Composer<_$BaseDeDatos, $MovimientosTable> {
  $$MovimientosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tipo => $composableBuilder(
      column: $table.tipo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get montoCentimos => $composableBuilder(
      column: $table.montoCentimos,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get moneda => $composableBuilder(
      column: $table.moneda, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get categoriaId => $composableBuilder(
      column: $table.categoriaId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get fecha => $composableBuilder(
      column: $table.fecha, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get metodo => $composableBuilder(
      column: $table.metodo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nota => $composableBuilder(
      column: $table.nota, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get comercio => $composableBuilder(
      column: $table.comercio, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get banco => $composableBuilder(
      column: $table.banco, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get origen => $composableBuilder(
      column: $table.origen, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get esGastoFijo => $composableBuilder(
      column: $table.esGastoFijo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get porRevisar => $composableBuilder(
      column: $table.porRevisar, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get entreMisCuentas => $composableBuilder(
      column: $table.entreMisCuentas,
      builder: (column) => ColumnOrderings(column));
}

class $$MovimientosTableAnnotationComposer
    extends Composer<_$BaseDeDatos, $MovimientosTable> {
  $$MovimientosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TipoMovimiento, String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<int> get montoCentimos => $composableBuilder(
      column: $table.montoCentimos, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Moneda, String> get moneda =>
      $composableBuilder(column: $table.moneda, builder: (column) => column);

  GeneratedColumn<String> get categoriaId => $composableBuilder(
      column: $table.categoriaId, builder: (column) => column);

  GeneratedColumn<DateTime> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MetodoPago, String> get metodo =>
      $composableBuilder(column: $table.metodo, builder: (column) => column);

  GeneratedColumn<String> get nota =>
      $composableBuilder(column: $table.nota, builder: (column) => column);

  GeneratedColumn<String> get comercio =>
      $composableBuilder(column: $table.comercio, builder: (column) => column);

  GeneratedColumn<String> get banco =>
      $composableBuilder(column: $table.banco, builder: (column) => column);

  GeneratedColumnWithTypeConverter<OrigenDato, String> get origen =>
      $composableBuilder(column: $table.origen, builder: (column) => column);

  GeneratedColumn<bool> get esGastoFijo => $composableBuilder(
      column: $table.esGastoFijo, builder: (column) => column);

  GeneratedColumn<bool> get porRevisar => $composableBuilder(
      column: $table.porRevisar, builder: (column) => column);

  GeneratedColumn<bool> get entreMisCuentas => $composableBuilder(
      column: $table.entreMisCuentas, builder: (column) => column);
}

class $$MovimientosTableTableManager extends RootTableManager<
    _$BaseDeDatos,
    $MovimientosTable,
    FilaMovimiento,
    $$MovimientosTableFilterComposer,
    $$MovimientosTableOrderingComposer,
    $$MovimientosTableAnnotationComposer,
    $$MovimientosTableCreateCompanionBuilder,
    $$MovimientosTableUpdateCompanionBuilder,
    (
      FilaMovimiento,
      BaseReferences<_$BaseDeDatos, $MovimientosTable, FilaMovimiento>
    ),
    FilaMovimiento,
    PrefetchHooks Function()> {
  $$MovimientosTableTableManager(_$BaseDeDatos db, $MovimientosTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MovimientosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MovimientosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MovimientosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<TipoMovimiento> tipo = const Value.absent(),
            Value<int> montoCentimos = const Value.absent(),
            Value<Moneda> moneda = const Value.absent(),
            Value<String> categoriaId = const Value.absent(),
            Value<DateTime> fecha = const Value.absent(),
            Value<MetodoPago> metodo = const Value.absent(),
            Value<String> nota = const Value.absent(),
            Value<String> comercio = const Value.absent(),
            Value<String?> banco = const Value.absent(),
            Value<OrigenDato> origen = const Value.absent(),
            Value<bool> esGastoFijo = const Value.absent(),
            Value<bool> porRevisar = const Value.absent(),
            Value<bool> entreMisCuentas = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              MovimientosCompanion(
            id: id,
            tipo: tipo,
            montoCentimos: montoCentimos,
            moneda: moneda,
            categoriaId: categoriaId,
            fecha: fecha,
            metodo: metodo,
            nota: nota,
            comercio: comercio,
            banco: banco,
            origen: origen,
            esGastoFijo: esGastoFijo,
            porRevisar: porRevisar,
            entreMisCuentas: entreMisCuentas,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required TipoMovimiento tipo,
            required int montoCentimos,
            required Moneda moneda,
            required String categoriaId,
            required DateTime fecha,
            required MetodoPago metodo,
            Value<String> nota = const Value.absent(),
            Value<String> comercio = const Value.absent(),
            Value<String?> banco = const Value.absent(),
            required OrigenDato origen,
            Value<bool> esGastoFijo = const Value.absent(),
            Value<bool> porRevisar = const Value.absent(),
            Value<bool> entreMisCuentas = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              MovimientosCompanion.insert(
            id: id,
            tipo: tipo,
            montoCentimos: montoCentimos,
            moneda: moneda,
            categoriaId: categoriaId,
            fecha: fecha,
            metodo: metodo,
            nota: nota,
            comercio: comercio,
            banco: banco,
            origen: origen,
            esGastoFijo: esGastoFijo,
            porRevisar: porRevisar,
            entreMisCuentas: entreMisCuentas,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$MovimientosTable, FilaMovimiento>(table),
                    BaseReferences<_$BaseDeDatos, $MovimientosTable,
                        FilaMovimiento>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$MovimientosTableProcessedTableManager = ProcessedTableManager<
    _$BaseDeDatos,
    $MovimientosTable,
    FilaMovimiento,
    $$MovimientosTableFilterComposer,
    $$MovimientosTableOrderingComposer,
    $$MovimientosTableAnnotationComposer,
    $$MovimientosTableCreateCompanionBuilder,
    $$MovimientosTableUpdateCompanionBuilder,
    (
      FilaMovimiento,
      BaseReferences<_$BaseDeDatos, $MovimientosTable, FilaMovimiento>
    ),
    FilaMovimiento,
    PrefetchHooks Function()>;
typedef $$CategoriasTableCreateCompanionBuilder = CategoriasCompanion Function({
  required String id,
  required String nombre,
  required String iconoClave,
  required int color,
  required TipoMovimiento tipo,
  Value<int> orden,
  Value<int> rowid,
});
typedef $$CategoriasTableUpdateCompanionBuilder = CategoriasCompanion Function({
  Value<String> id,
  Value<String> nombre,
  Value<String> iconoClave,
  Value<int> color,
  Value<TipoMovimiento> tipo,
  Value<int> orden,
  Value<int> rowid,
});

class $$CategoriasTableFilterComposer
    extends Composer<_$BaseDeDatos, $CategoriasTable> {
  $$CategoriasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nombre => $composableBuilder(
      column: $table.nombre, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get iconoClave => $composableBuilder(
      column: $table.iconoClave, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get color => $composableBuilder(
      column: $table.color, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<TipoMovimiento, TipoMovimiento, String>
      get tipo => $composableBuilder(
          column: $table.tipo,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get orden => $composableBuilder(
      column: $table.orden, builder: (column) => ColumnFilters(column));
}

class $$CategoriasTableOrderingComposer
    extends Composer<_$BaseDeDatos, $CategoriasTable> {
  $$CategoriasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nombre => $composableBuilder(
      column: $table.nombre, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get iconoClave => $composableBuilder(
      column: $table.iconoClave, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get color => $composableBuilder(
      column: $table.color, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tipo => $composableBuilder(
      column: $table.tipo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get orden => $composableBuilder(
      column: $table.orden, builder: (column) => ColumnOrderings(column));
}

class $$CategoriasTableAnnotationComposer
    extends Composer<_$BaseDeDatos, $CategoriasTable> {
  $$CategoriasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get iconoClave => $composableBuilder(
      column: $table.iconoClave, builder: (column) => column);

  GeneratedColumn<int> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TipoMovimiento, String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<int> get orden =>
      $composableBuilder(column: $table.orden, builder: (column) => column);
}

class $$CategoriasTableTableManager extends RootTableManager<
    _$BaseDeDatos,
    $CategoriasTable,
    FilaCategoria,
    $$CategoriasTableFilterComposer,
    $$CategoriasTableOrderingComposer,
    $$CategoriasTableAnnotationComposer,
    $$CategoriasTableCreateCompanionBuilder,
    $$CategoriasTableUpdateCompanionBuilder,
    (
      FilaCategoria,
      BaseReferences<_$BaseDeDatos, $CategoriasTable, FilaCategoria>
    ),
    FilaCategoria,
    PrefetchHooks Function()> {
  $$CategoriasTableTableManager(_$BaseDeDatos db, $CategoriasTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> nombre = const Value.absent(),
            Value<String> iconoClave = const Value.absent(),
            Value<int> color = const Value.absent(),
            Value<TipoMovimiento> tipo = const Value.absent(),
            Value<int> orden = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CategoriasCompanion(
            id: id,
            nombre: nombre,
            iconoClave: iconoClave,
            color: color,
            tipo: tipo,
            orden: orden,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String nombre,
            required String iconoClave,
            required int color,
            required TipoMovimiento tipo,
            Value<int> orden = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CategoriasCompanion.insert(
            id: id,
            nombre: nombre,
            iconoClave: iconoClave,
            color: color,
            tipo: tipo,
            orden: orden,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$CategoriasTable, FilaCategoria>(table),
                    BaseReferences<_$BaseDeDatos, $CategoriasTable,
                        FilaCategoria>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CategoriasTableProcessedTableManager = ProcessedTableManager<
    _$BaseDeDatos,
    $CategoriasTable,
    FilaCategoria,
    $$CategoriasTableFilterComposer,
    $$CategoriasTableOrderingComposer,
    $$CategoriasTableAnnotationComposer,
    $$CategoriasTableCreateCompanionBuilder,
    $$CategoriasTableUpdateCompanionBuilder,
    (
      FilaCategoria,
      BaseReferences<_$BaseDeDatos, $CategoriasTable, FilaCategoria>
    ),
    FilaCategoria,
    PrefetchHooks Function()>;
typedef $$PreferenciasTableCreateCompanionBuilder = PreferenciasCompanion
    Function({
  required String clave,
  required String valor,
  Value<int> rowid,
});
typedef $$PreferenciasTableUpdateCompanionBuilder = PreferenciasCompanion
    Function({
  Value<String> clave,
  Value<String> valor,
  Value<int> rowid,
});

class $$PreferenciasTableFilterComposer
    extends Composer<_$BaseDeDatos, $PreferenciasTable> {
  $$PreferenciasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get clave => $composableBuilder(
      column: $table.clave, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get valor => $composableBuilder(
      column: $table.valor, builder: (column) => ColumnFilters(column));
}

class $$PreferenciasTableOrderingComposer
    extends Composer<_$BaseDeDatos, $PreferenciasTable> {
  $$PreferenciasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get clave => $composableBuilder(
      column: $table.clave, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get valor => $composableBuilder(
      column: $table.valor, builder: (column) => ColumnOrderings(column));
}

class $$PreferenciasTableAnnotationComposer
    extends Composer<_$BaseDeDatos, $PreferenciasTable> {
  $$PreferenciasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get clave =>
      $composableBuilder(column: $table.clave, builder: (column) => column);

  GeneratedColumn<String> get valor =>
      $composableBuilder(column: $table.valor, builder: (column) => column);
}

class $$PreferenciasTableTableManager extends RootTableManager<
    _$BaseDeDatos,
    $PreferenciasTable,
    FilaPreferencia,
    $$PreferenciasTableFilterComposer,
    $$PreferenciasTableOrderingComposer,
    $$PreferenciasTableAnnotationComposer,
    $$PreferenciasTableCreateCompanionBuilder,
    $$PreferenciasTableUpdateCompanionBuilder,
    (
      FilaPreferencia,
      BaseReferences<_$BaseDeDatos, $PreferenciasTable, FilaPreferencia>
    ),
    FilaPreferencia,
    PrefetchHooks Function()> {
  $$PreferenciasTableTableManager(_$BaseDeDatos db, $PreferenciasTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PreferenciasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PreferenciasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PreferenciasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> clave = const Value.absent(),
            Value<String> valor = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PreferenciasCompanion(
            clave: clave,
            valor: valor,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String clave,
            required String valor,
            Value<int> rowid = const Value.absent(),
          }) =>
              PreferenciasCompanion.insert(
            clave: clave,
            valor: valor,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$PreferenciasTable, FilaPreferencia>(table),
                    BaseReferences<_$BaseDeDatos, $PreferenciasTable,
                        FilaPreferencia>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$PreferenciasTableProcessedTableManager = ProcessedTableManager<
    _$BaseDeDatos,
    $PreferenciasTable,
    FilaPreferencia,
    $$PreferenciasTableFilterComposer,
    $$PreferenciasTableOrderingComposer,
    $$PreferenciasTableAnnotationComposer,
    $$PreferenciasTableCreateCompanionBuilder,
    $$PreferenciasTableUpdateCompanionBuilder,
    (
      FilaPreferencia,
      BaseReferences<_$BaseDeDatos, $PreferenciasTable, FilaPreferencia>
    ),
    FilaPreferencia,
    PrefetchHooks Function()>;
typedef $$AvisosTableCreateCompanionBuilder = AvisosCompanion Function({
  required String id,
  Value<String?> idAndroid,
  Value<FuenteAviso?> fuente,
  Value<FormatoAviso?> formato,
  Value<String> sena,
  Value<String> textoOriginal,
  required DateTime recibidoEn,
  required bool reconocido,
  Value<String?> movimientoId,
  Value<int> rowid,
});
typedef $$AvisosTableUpdateCompanionBuilder = AvisosCompanion Function({
  Value<String> id,
  Value<String?> idAndroid,
  Value<FuenteAviso?> fuente,
  Value<FormatoAviso?> formato,
  Value<String> sena,
  Value<String> textoOriginal,
  Value<DateTime> recibidoEn,
  Value<bool> reconocido,
  Value<String?> movimientoId,
  Value<int> rowid,
});

class $$AvisosTableFilterComposer
    extends Composer<_$BaseDeDatos, $AvisosTable> {
  $$AvisosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get idAndroid => $composableBuilder(
      column: $table.idAndroid, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<FuenteAviso?, FuenteAviso, String>
      get fuente => $composableBuilder(
          column: $table.fuente,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<FormatoAviso?, FormatoAviso, String>
      get formato => $composableBuilder(
          column: $table.formato,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get sena => $composableBuilder(
      column: $table.sena, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get textoOriginal => $composableBuilder(
      column: $table.textoOriginal, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get recibidoEn => $composableBuilder(
      column: $table.recibidoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get reconocido => $composableBuilder(
      column: $table.reconocido, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get movimientoId => $composableBuilder(
      column: $table.movimientoId, builder: (column) => ColumnFilters(column));
}

class $$AvisosTableOrderingComposer
    extends Composer<_$BaseDeDatos, $AvisosTable> {
  $$AvisosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get idAndroid => $composableBuilder(
      column: $table.idAndroid, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fuente => $composableBuilder(
      column: $table.fuente, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get formato => $composableBuilder(
      column: $table.formato, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sena => $composableBuilder(
      column: $table.sena, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get textoOriginal => $composableBuilder(
      column: $table.textoOriginal,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get recibidoEn => $composableBuilder(
      column: $table.recibidoEn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get reconocido => $composableBuilder(
      column: $table.reconocido, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get movimientoId => $composableBuilder(
      column: $table.movimientoId,
      builder: (column) => ColumnOrderings(column));
}

class $$AvisosTableAnnotationComposer
    extends Composer<_$BaseDeDatos, $AvisosTable> {
  $$AvisosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get idAndroid =>
      $composableBuilder(column: $table.idAndroid, builder: (column) => column);

  GeneratedColumnWithTypeConverter<FuenteAviso?, String> get fuente =>
      $composableBuilder(column: $table.fuente, builder: (column) => column);

  GeneratedColumnWithTypeConverter<FormatoAviso?, String> get formato =>
      $composableBuilder(column: $table.formato, builder: (column) => column);

  GeneratedColumn<String> get sena =>
      $composableBuilder(column: $table.sena, builder: (column) => column);

  GeneratedColumn<String> get textoOriginal => $composableBuilder(
      column: $table.textoOriginal, builder: (column) => column);

  GeneratedColumn<DateTime> get recibidoEn => $composableBuilder(
      column: $table.recibidoEn, builder: (column) => column);

  GeneratedColumn<bool> get reconocido => $composableBuilder(
      column: $table.reconocido, builder: (column) => column);

  GeneratedColumn<String> get movimientoId => $composableBuilder(
      column: $table.movimientoId, builder: (column) => column);
}

class $$AvisosTableTableManager extends RootTableManager<
    _$BaseDeDatos,
    $AvisosTable,
    FilaAviso,
    $$AvisosTableFilterComposer,
    $$AvisosTableOrderingComposer,
    $$AvisosTableAnnotationComposer,
    $$AvisosTableCreateCompanionBuilder,
    $$AvisosTableUpdateCompanionBuilder,
    (FilaAviso, BaseReferences<_$BaseDeDatos, $AvisosTable, FilaAviso>),
    FilaAviso,
    PrefetchHooks Function()> {
  $$AvisosTableTableManager(_$BaseDeDatos db, $AvisosTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AvisosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AvisosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AvisosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String?> idAndroid = const Value.absent(),
            Value<FuenteAviso?> fuente = const Value.absent(),
            Value<FormatoAviso?> formato = const Value.absent(),
            Value<String> sena = const Value.absent(),
            Value<String> textoOriginal = const Value.absent(),
            Value<DateTime> recibidoEn = const Value.absent(),
            Value<bool> reconocido = const Value.absent(),
            Value<String?> movimientoId = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AvisosCompanion(
            id: id,
            idAndroid: idAndroid,
            fuente: fuente,
            formato: formato,
            sena: sena,
            textoOriginal: textoOriginal,
            recibidoEn: recibidoEn,
            reconocido: reconocido,
            movimientoId: movimientoId,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            Value<String?> idAndroid = const Value.absent(),
            Value<FuenteAviso?> fuente = const Value.absent(),
            Value<FormatoAviso?> formato = const Value.absent(),
            Value<String> sena = const Value.absent(),
            Value<String> textoOriginal = const Value.absent(),
            required DateTime recibidoEn,
            required bool reconocido,
            Value<String?> movimientoId = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AvisosCompanion.insert(
            id: id,
            idAndroid: idAndroid,
            fuente: fuente,
            formato: formato,
            sena: sena,
            textoOriginal: textoOriginal,
            recibidoEn: recibidoEn,
            reconocido: reconocido,
            movimientoId: movimientoId,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$AvisosTable, FilaAviso>(table),
                    BaseReferences<_$BaseDeDatos, $AvisosTable, FilaAviso>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AvisosTableProcessedTableManager = ProcessedTableManager<
    _$BaseDeDatos,
    $AvisosTable,
    FilaAviso,
    $$AvisosTableFilterComposer,
    $$AvisosTableOrderingComposer,
    $$AvisosTableAnnotationComposer,
    $$AvisosTableCreateCompanionBuilder,
    $$AvisosTableUpdateCompanionBuilder,
    (FilaAviso, BaseReferences<_$BaseDeDatos, $AvisosTable, FilaAviso>),
    FilaAviso,
    PrefetchHooks Function()>;
typedef $$GastosFijosTableCreateCompanionBuilder = GastosFijosCompanion
    Function({
  required String id,
  required String nombre,
  required int montoCentimos,
  required String categoriaId,
  required int diaDelMes,
  required MetodoPago metodo,
  Value<int> rowid,
});
typedef $$GastosFijosTableUpdateCompanionBuilder = GastosFijosCompanion
    Function({
  Value<String> id,
  Value<String> nombre,
  Value<int> montoCentimos,
  Value<String> categoriaId,
  Value<int> diaDelMes,
  Value<MetodoPago> metodo,
  Value<int> rowid,
});

class $$GastosFijosTableFilterComposer
    extends Composer<_$BaseDeDatos, $GastosFijosTable> {
  $$GastosFijosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nombre => $composableBuilder(
      column: $table.nombre, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get montoCentimos => $composableBuilder(
      column: $table.montoCentimos, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get categoriaId => $composableBuilder(
      column: $table.categoriaId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get diaDelMes => $composableBuilder(
      column: $table.diaDelMes, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<MetodoPago, MetodoPago, String> get metodo =>
      $composableBuilder(
          column: $table.metodo,
          builder: (column) => ColumnWithTypeConverterFilters(column));
}

class $$GastosFijosTableOrderingComposer
    extends Composer<_$BaseDeDatos, $GastosFijosTable> {
  $$GastosFijosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nombre => $composableBuilder(
      column: $table.nombre, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get montoCentimos => $composableBuilder(
      column: $table.montoCentimos,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get categoriaId => $composableBuilder(
      column: $table.categoriaId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get diaDelMes => $composableBuilder(
      column: $table.diaDelMes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get metodo => $composableBuilder(
      column: $table.metodo, builder: (column) => ColumnOrderings(column));
}

class $$GastosFijosTableAnnotationComposer
    extends Composer<_$BaseDeDatos, $GastosFijosTable> {
  $$GastosFijosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<int> get montoCentimos => $composableBuilder(
      column: $table.montoCentimos, builder: (column) => column);

  GeneratedColumn<String> get categoriaId => $composableBuilder(
      column: $table.categoriaId, builder: (column) => column);

  GeneratedColumn<int> get diaDelMes =>
      $composableBuilder(column: $table.diaDelMes, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MetodoPago, String> get metodo =>
      $composableBuilder(column: $table.metodo, builder: (column) => column);
}

class $$GastosFijosTableTableManager extends RootTableManager<
    _$BaseDeDatos,
    $GastosFijosTable,
    FilaGastoFijo,
    $$GastosFijosTableFilterComposer,
    $$GastosFijosTableOrderingComposer,
    $$GastosFijosTableAnnotationComposer,
    $$GastosFijosTableCreateCompanionBuilder,
    $$GastosFijosTableUpdateCompanionBuilder,
    (
      FilaGastoFijo,
      BaseReferences<_$BaseDeDatos, $GastosFijosTable, FilaGastoFijo>
    ),
    FilaGastoFijo,
    PrefetchHooks Function()> {
  $$GastosFijosTableTableManager(_$BaseDeDatos db, $GastosFijosTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GastosFijosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GastosFijosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GastosFijosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> nombre = const Value.absent(),
            Value<int> montoCentimos = const Value.absent(),
            Value<String> categoriaId = const Value.absent(),
            Value<int> diaDelMes = const Value.absent(),
            Value<MetodoPago> metodo = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              GastosFijosCompanion(
            id: id,
            nombre: nombre,
            montoCentimos: montoCentimos,
            categoriaId: categoriaId,
            diaDelMes: diaDelMes,
            metodo: metodo,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String nombre,
            required int montoCentimos,
            required String categoriaId,
            required int diaDelMes,
            required MetodoPago metodo,
            Value<int> rowid = const Value.absent(),
          }) =>
              GastosFijosCompanion.insert(
            id: id,
            nombre: nombre,
            montoCentimos: montoCentimos,
            categoriaId: categoriaId,
            diaDelMes: diaDelMes,
            metodo: metodo,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$GastosFijosTable, FilaGastoFijo>(table),
                    BaseReferences<_$BaseDeDatos, $GastosFijosTable,
                        FilaGastoFijo>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$GastosFijosTableProcessedTableManager = ProcessedTableManager<
    _$BaseDeDatos,
    $GastosFijosTable,
    FilaGastoFijo,
    $$GastosFijosTableFilterComposer,
    $$GastosFijosTableOrderingComposer,
    $$GastosFijosTableAnnotationComposer,
    $$GastosFijosTableCreateCompanionBuilder,
    $$GastosFijosTableUpdateCompanionBuilder,
    (
      FilaGastoFijo,
      BaseReferences<_$BaseDeDatos, $GastosFijosTable, FilaGastoFijo>
    ),
    FilaGastoFijo,
    PrefetchHooks Function()>;
typedef $$PresupuestosTableCreateCompanionBuilder = PresupuestosCompanion
    Function({
  required String categoriaId,
  required int limiteCentimos,
  Value<int> rowid,
});
typedef $$PresupuestosTableUpdateCompanionBuilder = PresupuestosCompanion
    Function({
  Value<String> categoriaId,
  Value<int> limiteCentimos,
  Value<int> rowid,
});

class $$PresupuestosTableFilterComposer
    extends Composer<_$BaseDeDatos, $PresupuestosTable> {
  $$PresupuestosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get categoriaId => $composableBuilder(
      column: $table.categoriaId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get limiteCentimos => $composableBuilder(
      column: $table.limiteCentimos,
      builder: (column) => ColumnFilters(column));
}

class $$PresupuestosTableOrderingComposer
    extends Composer<_$BaseDeDatos, $PresupuestosTable> {
  $$PresupuestosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get categoriaId => $composableBuilder(
      column: $table.categoriaId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get limiteCentimos => $composableBuilder(
      column: $table.limiteCentimos,
      builder: (column) => ColumnOrderings(column));
}

class $$PresupuestosTableAnnotationComposer
    extends Composer<_$BaseDeDatos, $PresupuestosTable> {
  $$PresupuestosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get categoriaId => $composableBuilder(
      column: $table.categoriaId, builder: (column) => column);

  GeneratedColumn<int> get limiteCentimos => $composableBuilder(
      column: $table.limiteCentimos, builder: (column) => column);
}

class $$PresupuestosTableTableManager extends RootTableManager<
    _$BaseDeDatos,
    $PresupuestosTable,
    FilaPresupuesto,
    $$PresupuestosTableFilterComposer,
    $$PresupuestosTableOrderingComposer,
    $$PresupuestosTableAnnotationComposer,
    $$PresupuestosTableCreateCompanionBuilder,
    $$PresupuestosTableUpdateCompanionBuilder,
    (
      FilaPresupuesto,
      BaseReferences<_$BaseDeDatos, $PresupuestosTable, FilaPresupuesto>
    ),
    FilaPresupuesto,
    PrefetchHooks Function()> {
  $$PresupuestosTableTableManager(_$BaseDeDatos db, $PresupuestosTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PresupuestosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PresupuestosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PresupuestosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> categoriaId = const Value.absent(),
            Value<int> limiteCentimos = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PresupuestosCompanion(
            categoriaId: categoriaId,
            limiteCentimos: limiteCentimos,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String categoriaId,
            required int limiteCentimos,
            Value<int> rowid = const Value.absent(),
          }) =>
              PresupuestosCompanion.insert(
            categoriaId: categoriaId,
            limiteCentimos: limiteCentimos,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$PresupuestosTable, FilaPresupuesto>(table),
                    BaseReferences<_$BaseDeDatos, $PresupuestosTable,
                        FilaPresupuesto>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$PresupuestosTableProcessedTableManager = ProcessedTableManager<
    _$BaseDeDatos,
    $PresupuestosTable,
    FilaPresupuesto,
    $$PresupuestosTableFilterComposer,
    $$PresupuestosTableOrderingComposer,
    $$PresupuestosTableAnnotationComposer,
    $$PresupuestosTableCreateCompanionBuilder,
    $$PresupuestosTableUpdateCompanionBuilder,
    (
      FilaPresupuesto,
      BaseReferences<_$BaseDeDatos, $PresupuestosTable, FilaPresupuesto>
    ),
    FilaPresupuesto,
    PrefetchHooks Function()>;
typedef $$MetasTableCreateCompanionBuilder = MetasCompanion Function({
  required String id,
  required String nombre,
  required int objetivoCentimos,
  Value<int> ahorradoCentimos,
  Value<DateTime?> fechaLimite,
  required DateTime creadaEn,
  Value<int> rowid,
});
typedef $$MetasTableUpdateCompanionBuilder = MetasCompanion Function({
  Value<String> id,
  Value<String> nombre,
  Value<int> objetivoCentimos,
  Value<int> ahorradoCentimos,
  Value<DateTime?> fechaLimite,
  Value<DateTime> creadaEn,
  Value<int> rowid,
});

class $$MetasTableFilterComposer extends Composer<_$BaseDeDatos, $MetasTable> {
  $$MetasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nombre => $composableBuilder(
      column: $table.nombre, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get objetivoCentimos => $composableBuilder(
      column: $table.objetivoCentimos,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get ahorradoCentimos => $composableBuilder(
      column: $table.ahorradoCentimos,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get fechaLimite => $composableBuilder(
      column: $table.fechaLimite, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get creadaEn => $composableBuilder(
      column: $table.creadaEn, builder: (column) => ColumnFilters(column));
}

class $$MetasTableOrderingComposer
    extends Composer<_$BaseDeDatos, $MetasTable> {
  $$MetasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nombre => $composableBuilder(
      column: $table.nombre, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get objetivoCentimos => $composableBuilder(
      column: $table.objetivoCentimos,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get ahorradoCentimos => $composableBuilder(
      column: $table.ahorradoCentimos,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get fechaLimite => $composableBuilder(
      column: $table.fechaLimite, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get creadaEn => $composableBuilder(
      column: $table.creadaEn, builder: (column) => ColumnOrderings(column));
}

class $$MetasTableAnnotationComposer
    extends Composer<_$BaseDeDatos, $MetasTable> {
  $$MetasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<int> get objetivoCentimos => $composableBuilder(
      column: $table.objetivoCentimos, builder: (column) => column);

  GeneratedColumn<int> get ahorradoCentimos => $composableBuilder(
      column: $table.ahorradoCentimos, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaLimite => $composableBuilder(
      column: $table.fechaLimite, builder: (column) => column);

  GeneratedColumn<DateTime> get creadaEn =>
      $composableBuilder(column: $table.creadaEn, builder: (column) => column);
}

class $$MetasTableTableManager extends RootTableManager<
    _$BaseDeDatos,
    $MetasTable,
    FilaMeta,
    $$MetasTableFilterComposer,
    $$MetasTableOrderingComposer,
    $$MetasTableAnnotationComposer,
    $$MetasTableCreateCompanionBuilder,
    $$MetasTableUpdateCompanionBuilder,
    (FilaMeta, BaseReferences<_$BaseDeDatos, $MetasTable, FilaMeta>),
    FilaMeta,
    PrefetchHooks Function()> {
  $$MetasTableTableManager(_$BaseDeDatos db, $MetasTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MetasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MetasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MetasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> nombre = const Value.absent(),
            Value<int> objetivoCentimos = const Value.absent(),
            Value<int> ahorradoCentimos = const Value.absent(),
            Value<DateTime?> fechaLimite = const Value.absent(),
            Value<DateTime> creadaEn = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              MetasCompanion(
            id: id,
            nombre: nombre,
            objetivoCentimos: objetivoCentimos,
            ahorradoCentimos: ahorradoCentimos,
            fechaLimite: fechaLimite,
            creadaEn: creadaEn,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String nombre,
            required int objetivoCentimos,
            Value<int> ahorradoCentimos = const Value.absent(),
            Value<DateTime?> fechaLimite = const Value.absent(),
            required DateTime creadaEn,
            Value<int> rowid = const Value.absent(),
          }) =>
              MetasCompanion.insert(
            id: id,
            nombre: nombre,
            objetivoCentimos: objetivoCentimos,
            ahorradoCentimos: ahorradoCentimos,
            fechaLimite: fechaLimite,
            creadaEn: creadaEn,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$MetasTable, FilaMeta>(table),
                    BaseReferences<_$BaseDeDatos, $MetasTable, FilaMeta>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$MetasTableProcessedTableManager = ProcessedTableManager<
    _$BaseDeDatos,
    $MetasTable,
    FilaMeta,
    $$MetasTableFilterComposer,
    $$MetasTableOrderingComposer,
    $$MetasTableAnnotationComposer,
    $$MetasTableCreateCompanionBuilder,
    $$MetasTableUpdateCompanionBuilder,
    (FilaMeta, BaseReferences<_$BaseDeDatos, $MetasTable, FilaMeta>),
    FilaMeta,
    PrefetchHooks Function()>;

class $BaseDeDatosManager {
  final _$BaseDeDatos _db;
  $BaseDeDatosManager(this._db);
  $$MovimientosTableTableManager get movimientos =>
      $$MovimientosTableTableManager(_db, _db.movimientos);
  $$CategoriasTableTableManager get categorias =>
      $$CategoriasTableTableManager(_db, _db.categorias);
  $$PreferenciasTableTableManager get preferencias =>
      $$PreferenciasTableTableManager(_db, _db.preferencias);
  $$AvisosTableTableManager get avisos =>
      $$AvisosTableTableManager(_db, _db.avisos);
  $$GastosFijosTableTableManager get gastosFijos =>
      $$GastosFijosTableTableManager(_db, _db.gastosFijos);
  $$PresupuestosTableTableManager get presupuestos =>
      $$PresupuestosTableTableManager(_db, _db.presupuestos);
  $$MetasTableTableManager get metas =>
      $$MetasTableTableManager(_db, _db.metas);
}
