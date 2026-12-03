// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $TreksTable extends Treks with TableInfo<$TreksTable, TrekRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TreksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _routeIdMeta = const VerificationMeta(
    'routeId',
  );
  @override
  late final GeneratedColumn<String> routeId = GeneratedColumn<String>(
    'route_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _walkedMetersMeta = const VerificationMeta(
    'walkedMeters',
  );
  @override
  late final GeneratedColumn<double> walkedMeters = GeneratedColumn<double>(
    'walked_meters',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _focusSecondsTotalMeta = const VerificationMeta(
    'focusSecondsTotal',
  );
  @override
  late final GeneratedColumn<double> focusSecondsTotal =
      GeneratedColumn<double>(
        'focus_seconds_total',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _distractionCountMeta = const VerificationMeta(
    'distractionCount',
  );
  @override
  late final GeneratedColumn<int> distractionCount = GeneratedColumn<int>(
    'distraction_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _abandonCountMeta = const VerificationMeta(
    'abandonCount',
  );
  @override
  late final GeneratedColumn<int> abandonCount = GeneratedColumn<int>(
    'abandon_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<String> startedAt = GeneratedColumn<String>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _finishedAtMeta = const VerificationMeta(
    'finishedAt',
  );
  @override
  late final GeneratedColumn<String> finishedAt = GeneratedColumn<String>(
    'finished_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hitMilestoneIndicesMeta =
      const VerificationMeta('hitMilestoneIndices');
  @override
  late final GeneratedColumn<String> hitMilestoneIndices =
      GeneratedColumn<String>(
        'hit_milestone_indices',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    routeId,
    status,
    walkedMeters,
    focusSecondsTotal,
    distractionCount,
    abandonCount,
    startedAt,
    updatedAt,
    finishedAt,
    hitMilestoneIndices,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'treks';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrekRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('route_id')) {
      context.handle(
        _routeIdMeta,
        routeId.isAcceptableOrUnknown(data['route_id']!, _routeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routeIdMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('walked_meters')) {
      context.handle(
        _walkedMetersMeta,
        walkedMeters.isAcceptableOrUnknown(
          data['walked_meters']!,
          _walkedMetersMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_walkedMetersMeta);
    }
    if (data.containsKey('focus_seconds_total')) {
      context.handle(
        _focusSecondsTotalMeta,
        focusSecondsTotal.isAcceptableOrUnknown(
          data['focus_seconds_total']!,
          _focusSecondsTotalMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_focusSecondsTotalMeta);
    }
    if (data.containsKey('distraction_count')) {
      context.handle(
        _distractionCountMeta,
        distractionCount.isAcceptableOrUnknown(
          data['distraction_count']!,
          _distractionCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_distractionCountMeta);
    }
    if (data.containsKey('abandon_count')) {
      context.handle(
        _abandonCountMeta,
        abandonCount.isAcceptableOrUnknown(
          data['abandon_count']!,
          _abandonCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_abandonCountMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('finished_at')) {
      context.handle(
        _finishedAtMeta,
        finishedAt.isAcceptableOrUnknown(data['finished_at']!, _finishedAtMeta),
      );
    }
    if (data.containsKey('hit_milestone_indices')) {
      context.handle(
        _hitMilestoneIndicesMeta,
        hitMilestoneIndices.isAcceptableOrUnknown(
          data['hit_milestone_indices']!,
          _hitMilestoneIndicesMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TrekRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrekRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      routeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}route_id'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      walkedMeters: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}walked_meters'],
      )!,
      focusSecondsTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}focus_seconds_total'],
      )!,
      distractionCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}distraction_count'],
      )!,
      abandonCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}abandon_count'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}started_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
      finishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}finished_at'],
      ),
      hitMilestoneIndices: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hit_milestone_indices'],
      )!,
    );
  }

  @override
  $TreksTable createAlias(String alias) {
    return $TreksTable(attachedDatabase, alias);
  }
}

class TrekRow extends DataClass implements Insertable<TrekRow> {
  final String id;
  final String routeId;
  final String status;
  final double walkedMeters;
  final double focusSecondsTotal;
  final int distractionCount;
  final int abandonCount;
  final String startedAt;
  final String updatedAt;
  final String? finishedAt;
  final String hitMilestoneIndices;
  const TrekRow({
    required this.id,
    required this.routeId,
    required this.status,
    required this.walkedMeters,
    required this.focusSecondsTotal,
    required this.distractionCount,
    required this.abandonCount,
    required this.startedAt,
    required this.updatedAt,
    this.finishedAt,
    required this.hitMilestoneIndices,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['route_id'] = Variable<String>(routeId);
    map['status'] = Variable<String>(status);
    map['walked_meters'] = Variable<double>(walkedMeters);
    map['focus_seconds_total'] = Variable<double>(focusSecondsTotal);
    map['distraction_count'] = Variable<int>(distractionCount);
    map['abandon_count'] = Variable<int>(abandonCount);
    map['started_at'] = Variable<String>(startedAt);
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || finishedAt != null) {
      map['finished_at'] = Variable<String>(finishedAt);
    }
    map['hit_milestone_indices'] = Variable<String>(hitMilestoneIndices);
    return map;
  }

  TreksCompanion toCompanion(bool nullToAbsent) {
    return TreksCompanion(
      id: Value(id),
      routeId: Value(routeId),
      status: Value(status),
      walkedMeters: Value(walkedMeters),
      focusSecondsTotal: Value(focusSecondsTotal),
      distractionCount: Value(distractionCount),
      abandonCount: Value(abandonCount),
      startedAt: Value(startedAt),
      updatedAt: Value(updatedAt),
      finishedAt: finishedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(finishedAt),
      hitMilestoneIndices: Value(hitMilestoneIndices),
    );
  }

  factory TrekRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrekRow(
      id: serializer.fromJson<String>(json['id']),
      routeId: serializer.fromJson<String>(json['routeId']),
      status: serializer.fromJson<String>(json['status']),
      walkedMeters: serializer.fromJson<double>(json['walkedMeters']),
      focusSecondsTotal: serializer.fromJson<double>(json['focusSecondsTotal']),
      distractionCount: serializer.fromJson<int>(json['distractionCount']),
      abandonCount: serializer.fromJson<int>(json['abandonCount']),
      startedAt: serializer.fromJson<String>(json['startedAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      finishedAt: serializer.fromJson<String?>(json['finishedAt']),
      hitMilestoneIndices: serializer.fromJson<String>(
        json['hitMilestoneIndices'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'routeId': serializer.toJson<String>(routeId),
      'status': serializer.toJson<String>(status),
      'walkedMeters': serializer.toJson<double>(walkedMeters),
      'focusSecondsTotal': serializer.toJson<double>(focusSecondsTotal),
      'distractionCount': serializer.toJson<int>(distractionCount),
      'abandonCount': serializer.toJson<int>(abandonCount),
      'startedAt': serializer.toJson<String>(startedAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'finishedAt': serializer.toJson<String?>(finishedAt),
      'hitMilestoneIndices': serializer.toJson<String>(hitMilestoneIndices),
    };
  }

  TrekRow copyWith({
    String? id,
    String? routeId,
    String? status,
    double? walkedMeters,
    double? focusSecondsTotal,
    int? distractionCount,
    int? abandonCount,
    String? startedAt,
    String? updatedAt,
    Value<String?> finishedAt = const Value.absent(),
    String? hitMilestoneIndices,
  }) => TrekRow(
    id: id ?? this.id,
    routeId: routeId ?? this.routeId,
    status: status ?? this.status,
    walkedMeters: walkedMeters ?? this.walkedMeters,
    focusSecondsTotal: focusSecondsTotal ?? this.focusSecondsTotal,
    distractionCount: distractionCount ?? this.distractionCount,
    abandonCount: abandonCount ?? this.abandonCount,
    startedAt: startedAt ?? this.startedAt,
    updatedAt: updatedAt ?? this.updatedAt,
    finishedAt: finishedAt.present ? finishedAt.value : this.finishedAt,
    hitMilestoneIndices: hitMilestoneIndices ?? this.hitMilestoneIndices,
  );
  TrekRow copyWithCompanion(TreksCompanion data) {
    return TrekRow(
      id: data.id.present ? data.id.value : this.id,
      routeId: data.routeId.present ? data.routeId.value : this.routeId,
      status: data.status.present ? data.status.value : this.status,
      walkedMeters: data.walkedMeters.present
          ? data.walkedMeters.value
          : this.walkedMeters,
      focusSecondsTotal: data.focusSecondsTotal.present
          ? data.focusSecondsTotal.value
          : this.focusSecondsTotal,
      distractionCount: data.distractionCount.present
          ? data.distractionCount.value
          : this.distractionCount,
      abandonCount: data.abandonCount.present
          ? data.abandonCount.value
          : this.abandonCount,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      finishedAt: data.finishedAt.present
          ? data.finishedAt.value
          : this.finishedAt,
      hitMilestoneIndices: data.hitMilestoneIndices.present
          ? data.hitMilestoneIndices.value
          : this.hitMilestoneIndices,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrekRow(')
          ..write('id: $id, ')
          ..write('routeId: $routeId, ')
          ..write('status: $status, ')
          ..write('walkedMeters: $walkedMeters, ')
          ..write('focusSecondsTotal: $focusSecondsTotal, ')
          ..write('distractionCount: $distractionCount, ')
          ..write('abandonCount: $abandonCount, ')
          ..write('startedAt: $startedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('hitMilestoneIndices: $hitMilestoneIndices')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    routeId,
    status,
    walkedMeters,
    focusSecondsTotal,
    distractionCount,
    abandonCount,
    startedAt,
    updatedAt,
    finishedAt,
    hitMilestoneIndices,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrekRow &&
          other.id == this.id &&
          other.routeId == this.routeId &&
          other.status == this.status &&
          other.walkedMeters == this.walkedMeters &&
          other.focusSecondsTotal == this.focusSecondsTotal &&
          other.distractionCount == this.distractionCount &&
          other.abandonCount == this.abandonCount &&
          other.startedAt == this.startedAt &&
          other.updatedAt == this.updatedAt &&
          other.finishedAt == this.finishedAt &&
          other.hitMilestoneIndices == this.hitMilestoneIndices);
}

class TreksCompanion extends UpdateCompanion<TrekRow> {
  final Value<String> id;
  final Value<String> routeId;
  final Value<String> status;
  final Value<double> walkedMeters;
  final Value<double> focusSecondsTotal;
  final Value<int> distractionCount;
  final Value<int> abandonCount;
  final Value<String> startedAt;
  final Value<String> updatedAt;
  final Value<String?> finishedAt;
  final Value<String> hitMilestoneIndices;
  final Value<int> rowid;
  const TreksCompanion({
    this.id = const Value.absent(),
    this.routeId = const Value.absent(),
    this.status = const Value.absent(),
    this.walkedMeters = const Value.absent(),
    this.focusSecondsTotal = const Value.absent(),
    this.distractionCount = const Value.absent(),
    this.abandonCount = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.finishedAt = const Value.absent(),
    this.hitMilestoneIndices = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TreksCompanion.insert({
    required String id,
    required String routeId,
    required String status,
    required double walkedMeters,
    required double focusSecondsTotal,
    required int distractionCount,
    required int abandonCount,
    required String startedAt,
    required String updatedAt,
    this.finishedAt = const Value.absent(),
    this.hitMilestoneIndices = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       routeId = Value(routeId),
       status = Value(status),
       walkedMeters = Value(walkedMeters),
       focusSecondsTotal = Value(focusSecondsTotal),
       distractionCount = Value(distractionCount),
       abandonCount = Value(abandonCount),
       startedAt = Value(startedAt),
       updatedAt = Value(updatedAt);
  static Insertable<TrekRow> custom({
    Expression<String>? id,
    Expression<String>? routeId,
    Expression<String>? status,
    Expression<double>? walkedMeters,
    Expression<double>? focusSecondsTotal,
    Expression<int>? distractionCount,
    Expression<int>? abandonCount,
    Expression<String>? startedAt,
    Expression<String>? updatedAt,
    Expression<String>? finishedAt,
    Expression<String>? hitMilestoneIndices,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (routeId != null) 'route_id': routeId,
      if (status != null) 'status': status,
      if (walkedMeters != null) 'walked_meters': walkedMeters,
      if (focusSecondsTotal != null) 'focus_seconds_total': focusSecondsTotal,
      if (distractionCount != null) 'distraction_count': distractionCount,
      if (abandonCount != null) 'abandon_count': abandonCount,
      if (startedAt != null) 'started_at': startedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (finishedAt != null) 'finished_at': finishedAt,
      if (hitMilestoneIndices != null)
        'hit_milestone_indices': hitMilestoneIndices,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TreksCompanion copyWith({
    Value<String>? id,
    Value<String>? routeId,
    Value<String>? status,
    Value<double>? walkedMeters,
    Value<double>? focusSecondsTotal,
    Value<int>? distractionCount,
    Value<int>? abandonCount,
    Value<String>? startedAt,
    Value<String>? updatedAt,
    Value<String?>? finishedAt,
    Value<String>? hitMilestoneIndices,
    Value<int>? rowid,
  }) {
    return TreksCompanion(
      id: id ?? this.id,
      routeId: routeId ?? this.routeId,
      status: status ?? this.status,
      walkedMeters: walkedMeters ?? this.walkedMeters,
      focusSecondsTotal: focusSecondsTotal ?? this.focusSecondsTotal,
      distractionCount: distractionCount ?? this.distractionCount,
      abandonCount: abandonCount ?? this.abandonCount,
      startedAt: startedAt ?? this.startedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      finishedAt: finishedAt ?? this.finishedAt,
      hitMilestoneIndices: hitMilestoneIndices ?? this.hitMilestoneIndices,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (routeId.present) {
      map['route_id'] = Variable<String>(routeId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (walkedMeters.present) {
      map['walked_meters'] = Variable<double>(walkedMeters.value);
    }
    if (focusSecondsTotal.present) {
      map['focus_seconds_total'] = Variable<double>(focusSecondsTotal.value);
    }
    if (distractionCount.present) {
      map['distraction_count'] = Variable<int>(distractionCount.value);
    }
    if (abandonCount.present) {
      map['abandon_count'] = Variable<int>(abandonCount.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<String>(startedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (finishedAt.present) {
      map['finished_at'] = Variable<String>(finishedAt.value);
    }
    if (hitMilestoneIndices.present) {
      map['hit_milestone_indices'] = Variable<String>(
        hitMilestoneIndices.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TreksCompanion(')
          ..write('id: $id, ')
          ..write('routeId: $routeId, ')
          ..write('status: $status, ')
          ..write('walkedMeters: $walkedMeters, ')
          ..write('focusSecondsTotal: $focusSecondsTotal, ')
          ..write('distractionCount: $distractionCount, ')
          ..write('abandonCount: $abandonCount, ')
          ..write('startedAt: $startedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('hitMilestoneIndices: $hitMilestoneIndices, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FocusSessionsTable extends FocusSessions
    with TableInfo<$FocusSessionsTable, FocusSessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FocusSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _trekIdMeta = const VerificationMeta('trekId');
  @override
  late final GeneratedColumn<String> trekId = GeneratedColumn<String>(
    'trek_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _routeIdMeta = const VerificationMeta(
    'routeId',
  );
  @override
  late final GeneratedColumn<String> routeId = GeneratedColumn<String>(
    'route_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<String> startedAt = GeneratedColumn<String>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<String> endedAt = GeneratedColumn<String>(
    'ended_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _effectiveSecondsMeta = const VerificationMeta(
    'effectiveSeconds',
  );
  @override
  late final GeneratedColumn<double> effectiveSeconds = GeneratedColumn<double>(
    'effective_seconds',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _metersEarnedMeta = const VerificationMeta(
    'metersEarned',
  );
  @override
  late final GeneratedColumn<double> metersEarned = GeneratedColumn<double>(
    'meters_earned',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pauseSecondsMeta = const VerificationMeta(
    'pauseSeconds',
  );
  @override
  late final GeneratedColumn<double> pauseSeconds = GeneratedColumn<double>(
    'pause_seconds',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _distractSecondsMeta = const VerificationMeta(
    'distractSeconds',
  );
  @override
  late final GeneratedColumn<double> distractSeconds = GeneratedColumn<double>(
    'distract_seconds',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _distractCountMeta = const VerificationMeta(
    'distractCount',
  );
  @override
  late final GeneratedColumn<int> distractCount = GeneratedColumn<int>(
    'distract_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _convertRateMeta = const VerificationMeta(
    'convertRate',
  );
  @override
  late final GeneratedColumn<int> convertRate = GeneratedColumn<int>(
    'convert_rate',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tagIdMeta = const VerificationMeta('tagId');
  @override
  late final GeneratedColumn<String> tagId = GeneratedColumn<String>(
    'tag_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _timerModeMeta = const VerificationMeta(
    'timerMode',
  );
  @override
  late final GeneratedColumn<String> timerMode = GeneratedColumn<String>(
    'timer_mode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _plannedSecondsMeta = const VerificationMeta(
    'plannedSeconds',
  );
  @override
  late final GeneratedColumn<double> plannedSeconds = GeneratedColumn<double>(
    'planned_seconds',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    trekId,
    routeId,
    startedAt,
    endedAt,
    effectiveSeconds,
    metersEarned,
    pauseSeconds,
    distractSeconds,
    distractCount,
    convertRate,
    tagId,
    timerMode,
    plannedSeconds,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'focus_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<FocusSessionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('trek_id')) {
      context.handle(
        _trekIdMeta,
        trekId.isAcceptableOrUnknown(data['trek_id']!, _trekIdMeta),
      );
    } else if (isInserting) {
      context.missing(_trekIdMeta);
    }
    if (data.containsKey('route_id')) {
      context.handle(
        _routeIdMeta,
        routeId.isAcceptableOrUnknown(data['route_id']!, _routeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routeIdMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_endedAtMeta);
    }
    if (data.containsKey('effective_seconds')) {
      context.handle(
        _effectiveSecondsMeta,
        effectiveSeconds.isAcceptableOrUnknown(
          data['effective_seconds']!,
          _effectiveSecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_effectiveSecondsMeta);
    }
    if (data.containsKey('meters_earned')) {
      context.handle(
        _metersEarnedMeta,
        metersEarned.isAcceptableOrUnknown(
          data['meters_earned']!,
          _metersEarnedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_metersEarnedMeta);
    }
    if (data.containsKey('pause_seconds')) {
      context.handle(
        _pauseSecondsMeta,
        pauseSeconds.isAcceptableOrUnknown(
          data['pause_seconds']!,
          _pauseSecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_pauseSecondsMeta);
    }
    if (data.containsKey('distract_seconds')) {
      context.handle(
        _distractSecondsMeta,
        distractSeconds.isAcceptableOrUnknown(
          data['distract_seconds']!,
          _distractSecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_distractSecondsMeta);
    }
    if (data.containsKey('distract_count')) {
      context.handle(
        _distractCountMeta,
        distractCount.isAcceptableOrUnknown(
          data['distract_count']!,
          _distractCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_distractCountMeta);
    }
    if (data.containsKey('convert_rate')) {
      context.handle(
        _convertRateMeta,
        convertRate.isAcceptableOrUnknown(
          data['convert_rate']!,
          _convertRateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_convertRateMeta);
    }
    if (data.containsKey('tag_id')) {
      context.handle(
        _tagIdMeta,
        tagId.isAcceptableOrUnknown(data['tag_id']!, _tagIdMeta),
      );
    }
    if (data.containsKey('timer_mode')) {
      context.handle(
        _timerModeMeta,
        timerMode.isAcceptableOrUnknown(data['timer_mode']!, _timerModeMeta),
      );
    }
    if (data.containsKey('planned_seconds')) {
      context.handle(
        _plannedSecondsMeta,
        plannedSeconds.isAcceptableOrUnknown(
          data['planned_seconds']!,
          _plannedSecondsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FocusSessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FocusSessionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      trekId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trek_id'],
      )!,
      routeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}route_id'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}started_at'],
      )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ended_at'],
      )!,
      effectiveSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}effective_seconds'],
      )!,
      metersEarned: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}meters_earned'],
      )!,
      pauseSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}pause_seconds'],
      )!,
      distractSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}distract_seconds'],
      )!,
      distractCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}distract_count'],
      )!,
      convertRate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}convert_rate'],
      )!,
      tagId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tag_id'],
      ),
      timerMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}timer_mode'],
      ),
      plannedSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}planned_seconds'],
      ),
    );
  }

  @override
  $FocusSessionsTable createAlias(String alias) {
    return $FocusSessionsTable(attachedDatabase, alias);
  }
}

class FocusSessionRow extends DataClass implements Insertable<FocusSessionRow> {
  final String id;
  final String trekId;
  final String routeId;
  final String startedAt;
  final String endedAt;
  final double effectiveSeconds;
  final double metersEarned;
  final double pauseSeconds;
  final double distractSeconds;
  final int distractCount;
  final int convertRate;
  final String? tagId;
  final String? timerMode;
  final double? plannedSeconds;
  const FocusSessionRow({
    required this.id,
    required this.trekId,
    required this.routeId,
    required this.startedAt,
    required this.endedAt,
    required this.effectiveSeconds,
    required this.metersEarned,
    required this.pauseSeconds,
    required this.distractSeconds,
    required this.distractCount,
    required this.convertRate,
    this.tagId,
    this.timerMode,
    this.plannedSeconds,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['trek_id'] = Variable<String>(trekId);
    map['route_id'] = Variable<String>(routeId);
    map['started_at'] = Variable<String>(startedAt);
    map['ended_at'] = Variable<String>(endedAt);
    map['effective_seconds'] = Variable<double>(effectiveSeconds);
    map['meters_earned'] = Variable<double>(metersEarned);
    map['pause_seconds'] = Variable<double>(pauseSeconds);
    map['distract_seconds'] = Variable<double>(distractSeconds);
    map['distract_count'] = Variable<int>(distractCount);
    map['convert_rate'] = Variable<int>(convertRate);
    if (!nullToAbsent || tagId != null) {
      map['tag_id'] = Variable<String>(tagId);
    }
    if (!nullToAbsent || timerMode != null) {
      map['timer_mode'] = Variable<String>(timerMode);
    }
    if (!nullToAbsent || plannedSeconds != null) {
      map['planned_seconds'] = Variable<double>(plannedSeconds);
    }
    return map;
  }

  FocusSessionsCompanion toCompanion(bool nullToAbsent) {
    return FocusSessionsCompanion(
      id: Value(id),
      trekId: Value(trekId),
      routeId: Value(routeId),
      startedAt: Value(startedAt),
      endedAt: Value(endedAt),
      effectiveSeconds: Value(effectiveSeconds),
      metersEarned: Value(metersEarned),
      pauseSeconds: Value(pauseSeconds),
      distractSeconds: Value(distractSeconds),
      distractCount: Value(distractCount),
      convertRate: Value(convertRate),
      tagId: tagId == null && nullToAbsent
          ? const Value.absent()
          : Value(tagId),
      timerMode: timerMode == null && nullToAbsent
          ? const Value.absent()
          : Value(timerMode),
      plannedSeconds: plannedSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(plannedSeconds),
    );
  }

  factory FocusSessionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FocusSessionRow(
      id: serializer.fromJson<String>(json['id']),
      trekId: serializer.fromJson<String>(json['trekId']),
      routeId: serializer.fromJson<String>(json['routeId']),
      startedAt: serializer.fromJson<String>(json['startedAt']),
      endedAt: serializer.fromJson<String>(json['endedAt']),
      effectiveSeconds: serializer.fromJson<double>(json['effectiveSeconds']),
      metersEarned: serializer.fromJson<double>(json['metersEarned']),
      pauseSeconds: serializer.fromJson<double>(json['pauseSeconds']),
      distractSeconds: serializer.fromJson<double>(json['distractSeconds']),
      distractCount: serializer.fromJson<int>(json['distractCount']),
      convertRate: serializer.fromJson<int>(json['convertRate']),
      tagId: serializer.fromJson<String?>(json['tagId']),
      timerMode: serializer.fromJson<String?>(json['timerMode']),
      plannedSeconds: serializer.fromJson<double?>(json['plannedSeconds']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'trekId': serializer.toJson<String>(trekId),
      'routeId': serializer.toJson<String>(routeId),
      'startedAt': serializer.toJson<String>(startedAt),
      'endedAt': serializer.toJson<String>(endedAt),
      'effectiveSeconds': serializer.toJson<double>(effectiveSeconds),
      'metersEarned': serializer.toJson<double>(metersEarned),
      'pauseSeconds': serializer.toJson<double>(pauseSeconds),
      'distractSeconds': serializer.toJson<double>(distractSeconds),
      'distractCount': serializer.toJson<int>(distractCount),
      'convertRate': serializer.toJson<int>(convertRate),
      'tagId': serializer.toJson<String?>(tagId),
      'timerMode': serializer.toJson<String?>(timerMode),
      'plannedSeconds': serializer.toJson<double?>(plannedSeconds),
    };
  }

  FocusSessionRow copyWith({
    String? id,
    String? trekId,
    String? routeId,
    String? startedAt,
    String? endedAt,
    double? effectiveSeconds,
    double? metersEarned,
    double? pauseSeconds,
    double? distractSeconds,
    int? distractCount,
    int? convertRate,
    Value<String?> tagId = const Value.absent(),
    Value<String?> timerMode = const Value.absent(),
    Value<double?> plannedSeconds = const Value.absent(),
  }) => FocusSessionRow(
    id: id ?? this.id,
    trekId: trekId ?? this.trekId,
    routeId: routeId ?? this.routeId,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt ?? this.endedAt,
    effectiveSeconds: effectiveSeconds ?? this.effectiveSeconds,
    metersEarned: metersEarned ?? this.metersEarned,
    pauseSeconds: pauseSeconds ?? this.pauseSeconds,
    distractSeconds: distractSeconds ?? this.distractSeconds,
    distractCount: distractCount ?? this.distractCount,
    convertRate: convertRate ?? this.convertRate,
    tagId: tagId.present ? tagId.value : this.tagId,
    timerMode: timerMode.present ? timerMode.value : this.timerMode,
    plannedSeconds: plannedSeconds.present
        ? plannedSeconds.value
        : this.plannedSeconds,
  );
  FocusSessionRow copyWithCompanion(FocusSessionsCompanion data) {
    return FocusSessionRow(
      id: data.id.present ? data.id.value : this.id,
      trekId: data.trekId.present ? data.trekId.value : this.trekId,
      routeId: data.routeId.present ? data.routeId.value : this.routeId,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      effectiveSeconds: data.effectiveSeconds.present
          ? data.effectiveSeconds.value
          : this.effectiveSeconds,
      metersEarned: data.metersEarned.present
          ? data.metersEarned.value
          : this.metersEarned,
      pauseSeconds: data.pauseSeconds.present
          ? data.pauseSeconds.value
          : this.pauseSeconds,
      distractSeconds: data.distractSeconds.present
          ? data.distractSeconds.value
          : this.distractSeconds,
      distractCount: data.distractCount.present
          ? data.distractCount.value
          : this.distractCount,
      convertRate: data.convertRate.present
          ? data.convertRate.value
          : this.convertRate,
      tagId: data.tagId.present ? data.tagId.value : this.tagId,
      timerMode: data.timerMode.present ? data.timerMode.value : this.timerMode,
      plannedSeconds: data.plannedSeconds.present
          ? data.plannedSeconds.value
          : this.plannedSeconds,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FocusSessionRow(')
          ..write('id: $id, ')
          ..write('trekId: $trekId, ')
          ..write('routeId: $routeId, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('effectiveSeconds: $effectiveSeconds, ')
          ..write('metersEarned: $metersEarned, ')
          ..write('pauseSeconds: $pauseSeconds, ')
          ..write('distractSeconds: $distractSeconds, ')
          ..write('distractCount: $distractCount, ')
          ..write('convertRate: $convertRate, ')
          ..write('tagId: $tagId, ')
          ..write('timerMode: $timerMode, ')
          ..write('plannedSeconds: $plannedSeconds')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    trekId,
    routeId,
    startedAt,
    endedAt,
    effectiveSeconds,
    metersEarned,
    pauseSeconds,
    distractSeconds,
    distractCount,
    convertRate,
    tagId,
    timerMode,
    plannedSeconds,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FocusSessionRow &&
          other.id == this.id &&
          other.trekId == this.trekId &&
          other.routeId == this.routeId &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.effectiveSeconds == this.effectiveSeconds &&
          other.metersEarned == this.metersEarned &&
          other.pauseSeconds == this.pauseSeconds &&
          other.distractSeconds == this.distractSeconds &&
          other.distractCount == this.distractCount &&
          other.convertRate == this.convertRate &&
          other.tagId == this.tagId &&
          other.timerMode == this.timerMode &&
          other.plannedSeconds == this.plannedSeconds);
}

class FocusSessionsCompanion extends UpdateCompanion<FocusSessionRow> {
  final Value<String> id;
  final Value<String> trekId;
  final Value<String> routeId;
  final Value<String> startedAt;
  final Value<String> endedAt;
  final Value<double> effectiveSeconds;
  final Value<double> metersEarned;
  final Value<double> pauseSeconds;
  final Value<double> distractSeconds;
  final Value<int> distractCount;
  final Value<int> convertRate;
  final Value<String?> tagId;
  final Value<String?> timerMode;
  final Value<double?> plannedSeconds;
  final Value<int> rowid;
  const FocusSessionsCompanion({
    this.id = const Value.absent(),
    this.trekId = const Value.absent(),
    this.routeId = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.effectiveSeconds = const Value.absent(),
    this.metersEarned = const Value.absent(),
    this.pauseSeconds = const Value.absent(),
    this.distractSeconds = const Value.absent(),
    this.distractCount = const Value.absent(),
    this.convertRate = const Value.absent(),
    this.tagId = const Value.absent(),
    this.timerMode = const Value.absent(),
    this.plannedSeconds = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FocusSessionsCompanion.insert({
    required String id,
    required String trekId,
    required String routeId,
    required String startedAt,
    required String endedAt,
    required double effectiveSeconds,
    required double metersEarned,
    required double pauseSeconds,
    required double distractSeconds,
    required int distractCount,
    required int convertRate,
    this.tagId = const Value.absent(),
    this.timerMode = const Value.absent(),
    this.plannedSeconds = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       trekId = Value(trekId),
       routeId = Value(routeId),
       startedAt = Value(startedAt),
       endedAt = Value(endedAt),
       effectiveSeconds = Value(effectiveSeconds),
       metersEarned = Value(metersEarned),
       pauseSeconds = Value(pauseSeconds),
       distractSeconds = Value(distractSeconds),
       distractCount = Value(distractCount),
       convertRate = Value(convertRate);
  static Insertable<FocusSessionRow> custom({
    Expression<String>? id,
    Expression<String>? trekId,
    Expression<String>? routeId,
    Expression<String>? startedAt,
    Expression<String>? endedAt,
    Expression<double>? effectiveSeconds,
    Expression<double>? metersEarned,
    Expression<double>? pauseSeconds,
    Expression<double>? distractSeconds,
    Expression<int>? distractCount,
    Expression<int>? convertRate,
    Expression<String>? tagId,
    Expression<String>? timerMode,
    Expression<double>? plannedSeconds,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (trekId != null) 'trek_id': trekId,
      if (routeId != null) 'route_id': routeId,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (effectiveSeconds != null) 'effective_seconds': effectiveSeconds,
      if (metersEarned != null) 'meters_earned': metersEarned,
      if (pauseSeconds != null) 'pause_seconds': pauseSeconds,
      if (distractSeconds != null) 'distract_seconds': distractSeconds,
      if (distractCount != null) 'distract_count': distractCount,
      if (convertRate != null) 'convert_rate': convertRate,
      if (tagId != null) 'tag_id': tagId,
      if (timerMode != null) 'timer_mode': timerMode,
      if (plannedSeconds != null) 'planned_seconds': plannedSeconds,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FocusSessionsCompanion copyWith({
    Value<String>? id,
    Value<String>? trekId,
    Value<String>? routeId,
    Value<String>? startedAt,
    Value<String>? endedAt,
    Value<double>? effectiveSeconds,
    Value<double>? metersEarned,
    Value<double>? pauseSeconds,
    Value<double>? distractSeconds,
    Value<int>? distractCount,
    Value<int>? convertRate,
    Value<String?>? tagId,
    Value<String?>? timerMode,
    Value<double?>? plannedSeconds,
    Value<int>? rowid,
  }) {
    return FocusSessionsCompanion(
      id: id ?? this.id,
      trekId: trekId ?? this.trekId,
      routeId: routeId ?? this.routeId,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      effectiveSeconds: effectiveSeconds ?? this.effectiveSeconds,
      metersEarned: metersEarned ?? this.metersEarned,
      pauseSeconds: pauseSeconds ?? this.pauseSeconds,
      distractSeconds: distractSeconds ?? this.distractSeconds,
      distractCount: distractCount ?? this.distractCount,
      convertRate: convertRate ?? this.convertRate,
      tagId: tagId ?? this.tagId,
      timerMode: timerMode ?? this.timerMode,
      plannedSeconds: plannedSeconds ?? this.plannedSeconds,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (trekId.present) {
      map['trek_id'] = Variable<String>(trekId.value);
    }
    if (routeId.present) {
      map['route_id'] = Variable<String>(routeId.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<String>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<String>(endedAt.value);
    }
    if (effectiveSeconds.present) {
      map['effective_seconds'] = Variable<double>(effectiveSeconds.value);
    }
    if (metersEarned.present) {
      map['meters_earned'] = Variable<double>(metersEarned.value);
    }
    if (pauseSeconds.present) {
      map['pause_seconds'] = Variable<double>(pauseSeconds.value);
    }
    if (distractSeconds.present) {
      map['distract_seconds'] = Variable<double>(distractSeconds.value);
    }
    if (distractCount.present) {
      map['distract_count'] = Variable<int>(distractCount.value);
    }
    if (convertRate.present) {
      map['convert_rate'] = Variable<int>(convertRate.value);
    }
    if (tagId.present) {
      map['tag_id'] = Variable<String>(tagId.value);
    }
    if (timerMode.present) {
      map['timer_mode'] = Variable<String>(timerMode.value);
    }
    if (plannedSeconds.present) {
      map['planned_seconds'] = Variable<double>(plannedSeconds.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FocusSessionsCompanion(')
          ..write('id: $id, ')
          ..write('trekId: $trekId, ')
          ..write('routeId: $routeId, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('effectiveSeconds: $effectiveSeconds, ')
          ..write('metersEarned: $metersEarned, ')
          ..write('pauseSeconds: $pauseSeconds, ')
          ..write('distractSeconds: $distractSeconds, ')
          ..write('distractCount: $distractCount, ')
          ..write('convertRate: $convertRate, ')
          ..write('tagId: $tagId, ')
          ..write('timerMode: $timerMode, ')
          ..write('plannedSeconds: $plannedSeconds, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $JournalEntriesTable extends JournalEntries
    with TableInfo<$JournalEntriesTable, JournalEntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $JournalEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _routeIdMeta = const VerificationMeta(
    'routeId',
  );
  @override
  late final GeneratedColumn<String> routeId = GeneratedColumn<String>(
    'route_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _moodMeta = const VerificationMeta('mood');
  @override
  late final GeneratedColumn<String> mood = GeneratedColumn<String>(
    'mood',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weatherMeta = const VerificationMeta(
    'weather',
  );
  @override
  late final GeneratedColumn<String> weather = GeneratedColumn<String>(
    'weather',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _locationLabelMeta = const VerificationMeta(
    'locationLabel',
  );
  @override
  late final GeneratedColumn<String> locationLabel = GeneratedColumn<String>(
    'location_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _elevationMMeta = const VerificationMeta(
    'elevationM',
  );
  @override
  late final GeneratedColumn<double> elevationM = GeneratedColumn<double>(
    'elevation_m',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isAutoGeneratedMeta = const VerificationMeta(
    'isAutoGenerated',
  );
  @override
  late final GeneratedColumn<bool> isAutoGenerated = GeneratedColumn<bool>(
    'is_auto_generated',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_auto_generated" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    routeId,
    title,
    content,
    mood,
    weather,
    createdAt,
    locationLabel,
    elevationM,
    sessionId,
    isAutoGenerated,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'journal_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<JournalEntryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('route_id')) {
      context.handle(
        _routeIdMeta,
        routeId.isAcceptableOrUnknown(data['route_id']!, _routeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routeIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('mood')) {
      context.handle(
        _moodMeta,
        mood.isAcceptableOrUnknown(data['mood']!, _moodMeta),
      );
    } else if (isInserting) {
      context.missing(_moodMeta);
    }
    if (data.containsKey('weather')) {
      context.handle(
        _weatherMeta,
        weather.isAcceptableOrUnknown(data['weather']!, _weatherMeta),
      );
    } else if (isInserting) {
      context.missing(_weatherMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('location_label')) {
      context.handle(
        _locationLabelMeta,
        locationLabel.isAcceptableOrUnknown(
          data['location_label']!,
          _locationLabelMeta,
        ),
      );
    }
    if (data.containsKey('elevation_m')) {
      context.handle(
        _elevationMMeta,
        elevationM.isAcceptableOrUnknown(data['elevation_m']!, _elevationMMeta),
      );
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    }
    if (data.containsKey('is_auto_generated')) {
      context.handle(
        _isAutoGeneratedMeta,
        isAutoGenerated.isAcceptableOrUnknown(
          data['is_auto_generated']!,
          _isAutoGeneratedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  JournalEntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return JournalEntryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      routeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}route_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      mood: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mood'],
      )!,
      weather: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}weather'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      locationLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location_label'],
      ),
      elevationM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}elevation_m'],
      ),
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      ),
      isAutoGenerated: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_auto_generated'],
      )!,
    );
  }

  @override
  $JournalEntriesTable createAlias(String alias) {
    return $JournalEntriesTable(attachedDatabase, alias);
  }
}

class JournalEntryRow extends DataClass implements Insertable<JournalEntryRow> {
  final String id;
  final String routeId;
  final String title;
  final String content;
  final String mood;
  final String weather;
  final String createdAt;
  final String? locationLabel;
  final double? elevationM;
  final String? sessionId;
  final bool isAutoGenerated;
  const JournalEntryRow({
    required this.id,
    required this.routeId,
    required this.title,
    required this.content,
    required this.mood,
    required this.weather,
    required this.createdAt,
    this.locationLabel,
    this.elevationM,
    this.sessionId,
    required this.isAutoGenerated,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['route_id'] = Variable<String>(routeId);
    map['title'] = Variable<String>(title);
    map['content'] = Variable<String>(content);
    map['mood'] = Variable<String>(mood);
    map['weather'] = Variable<String>(weather);
    map['created_at'] = Variable<String>(createdAt);
    if (!nullToAbsent || locationLabel != null) {
      map['location_label'] = Variable<String>(locationLabel);
    }
    if (!nullToAbsent || elevationM != null) {
      map['elevation_m'] = Variable<double>(elevationM);
    }
    if (!nullToAbsent || sessionId != null) {
      map['session_id'] = Variable<String>(sessionId);
    }
    map['is_auto_generated'] = Variable<bool>(isAutoGenerated);
    return map;
  }

  JournalEntriesCompanion toCompanion(bool nullToAbsent) {
    return JournalEntriesCompanion(
      id: Value(id),
      routeId: Value(routeId),
      title: Value(title),
      content: Value(content),
      mood: Value(mood),
      weather: Value(weather),
      createdAt: Value(createdAt),
      locationLabel: locationLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(locationLabel),
      elevationM: elevationM == null && nullToAbsent
          ? const Value.absent()
          : Value(elevationM),
      sessionId: sessionId == null && nullToAbsent
          ? const Value.absent()
          : Value(sessionId),
      isAutoGenerated: Value(isAutoGenerated),
    );
  }

  factory JournalEntryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return JournalEntryRow(
      id: serializer.fromJson<String>(json['id']),
      routeId: serializer.fromJson<String>(json['routeId']),
      title: serializer.fromJson<String>(json['title']),
      content: serializer.fromJson<String>(json['content']),
      mood: serializer.fromJson<String>(json['mood']),
      weather: serializer.fromJson<String>(json['weather']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      locationLabel: serializer.fromJson<String?>(json['locationLabel']),
      elevationM: serializer.fromJson<double?>(json['elevationM']),
      sessionId: serializer.fromJson<String?>(json['sessionId']),
      isAutoGenerated: serializer.fromJson<bool>(json['isAutoGenerated']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'routeId': serializer.toJson<String>(routeId),
      'title': serializer.toJson<String>(title),
      'content': serializer.toJson<String>(content),
      'mood': serializer.toJson<String>(mood),
      'weather': serializer.toJson<String>(weather),
      'createdAt': serializer.toJson<String>(createdAt),
      'locationLabel': serializer.toJson<String?>(locationLabel),
      'elevationM': serializer.toJson<double?>(elevationM),
      'sessionId': serializer.toJson<String?>(sessionId),
      'isAutoGenerated': serializer.toJson<bool>(isAutoGenerated),
    };
  }

  JournalEntryRow copyWith({
    String? id,
    String? routeId,
    String? title,
    String? content,
    String? mood,
    String? weather,
    String? createdAt,
    Value<String?> locationLabel = const Value.absent(),
    Value<double?> elevationM = const Value.absent(),
    Value<String?> sessionId = const Value.absent(),
    bool? isAutoGenerated,
  }) => JournalEntryRow(
    id: id ?? this.id,
    routeId: routeId ?? this.routeId,
    title: title ?? this.title,
    content: content ?? this.content,
    mood: mood ?? this.mood,
    weather: weather ?? this.weather,
    createdAt: createdAt ?? this.createdAt,
    locationLabel: locationLabel.present
        ? locationLabel.value
        : this.locationLabel,
    elevationM: elevationM.present ? elevationM.value : this.elevationM,
    sessionId: sessionId.present ? sessionId.value : this.sessionId,
    isAutoGenerated: isAutoGenerated ?? this.isAutoGenerated,
  );
  JournalEntryRow copyWithCompanion(JournalEntriesCompanion data) {
    return JournalEntryRow(
      id: data.id.present ? data.id.value : this.id,
      routeId: data.routeId.present ? data.routeId.value : this.routeId,
      title: data.title.present ? data.title.value : this.title,
      content: data.content.present ? data.content.value : this.content,
      mood: data.mood.present ? data.mood.value : this.mood,
      weather: data.weather.present ? data.weather.value : this.weather,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      locationLabel: data.locationLabel.present
          ? data.locationLabel.value
          : this.locationLabel,
      elevationM: data.elevationM.present
          ? data.elevationM.value
          : this.elevationM,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      isAutoGenerated: data.isAutoGenerated.present
          ? data.isAutoGenerated.value
          : this.isAutoGenerated,
    );
  }

  @override
  String toString() {
    return (StringBuffer('JournalEntryRow(')
          ..write('id: $id, ')
          ..write('routeId: $routeId, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('mood: $mood, ')
          ..write('weather: $weather, ')
          ..write('createdAt: $createdAt, ')
          ..write('locationLabel: $locationLabel, ')
          ..write('elevationM: $elevationM, ')
          ..write('sessionId: $sessionId, ')
          ..write('isAutoGenerated: $isAutoGenerated')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    routeId,
    title,
    content,
    mood,
    weather,
    createdAt,
    locationLabel,
    elevationM,
    sessionId,
    isAutoGenerated,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is JournalEntryRow &&
          other.id == this.id &&
          other.routeId == this.routeId &&
          other.title == this.title &&
          other.content == this.content &&
          other.mood == this.mood &&
          other.weather == this.weather &&
          other.createdAt == this.createdAt &&
          other.locationLabel == this.locationLabel &&
          other.elevationM == this.elevationM &&
          other.sessionId == this.sessionId &&
          other.isAutoGenerated == this.isAutoGenerated);
}

class JournalEntriesCompanion extends UpdateCompanion<JournalEntryRow> {
  final Value<String> id;
  final Value<String> routeId;
  final Value<String> title;
  final Value<String> content;
  final Value<String> mood;
  final Value<String> weather;
  final Value<String> createdAt;
  final Value<String?> locationLabel;
  final Value<double?> elevationM;
  final Value<String?> sessionId;
  final Value<bool> isAutoGenerated;
  final Value<int> rowid;
  const JournalEntriesCompanion({
    this.id = const Value.absent(),
    this.routeId = const Value.absent(),
    this.title = const Value.absent(),
    this.content = const Value.absent(),
    this.mood = const Value.absent(),
    this.weather = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.locationLabel = const Value.absent(),
    this.elevationM = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.isAutoGenerated = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  JournalEntriesCompanion.insert({
    required String id,
    required String routeId,
    required String title,
    required String content,
    required String mood,
    required String weather,
    required String createdAt,
    this.locationLabel = const Value.absent(),
    this.elevationM = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.isAutoGenerated = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       routeId = Value(routeId),
       title = Value(title),
       content = Value(content),
       mood = Value(mood),
       weather = Value(weather),
       createdAt = Value(createdAt);
  static Insertable<JournalEntryRow> custom({
    Expression<String>? id,
    Expression<String>? routeId,
    Expression<String>? title,
    Expression<String>? content,
    Expression<String>? mood,
    Expression<String>? weather,
    Expression<String>? createdAt,
    Expression<String>? locationLabel,
    Expression<double>? elevationM,
    Expression<String>? sessionId,
    Expression<bool>? isAutoGenerated,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (routeId != null) 'route_id': routeId,
      if (title != null) 'title': title,
      if (content != null) 'content': content,
      if (mood != null) 'mood': mood,
      if (weather != null) 'weather': weather,
      if (createdAt != null) 'created_at': createdAt,
      if (locationLabel != null) 'location_label': locationLabel,
      if (elevationM != null) 'elevation_m': elevationM,
      if (sessionId != null) 'session_id': sessionId,
      if (isAutoGenerated != null) 'is_auto_generated': isAutoGenerated,
      if (rowid != null) 'rowid': rowid,
    });
  }

  JournalEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? routeId,
    Value<String>? title,
    Value<String>? content,
    Value<String>? mood,
    Value<String>? weather,
    Value<String>? createdAt,
    Value<String?>? locationLabel,
    Value<double?>? elevationM,
    Value<String?>? sessionId,
    Value<bool>? isAutoGenerated,
    Value<int>? rowid,
  }) {
    return JournalEntriesCompanion(
      id: id ?? this.id,
      routeId: routeId ?? this.routeId,
      title: title ?? this.title,
      content: content ?? this.content,
      mood: mood ?? this.mood,
      weather: weather ?? this.weather,
      createdAt: createdAt ?? this.createdAt,
      locationLabel: locationLabel ?? this.locationLabel,
      elevationM: elevationM ?? this.elevationM,
      sessionId: sessionId ?? this.sessionId,
      isAutoGenerated: isAutoGenerated ?? this.isAutoGenerated,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (routeId.present) {
      map['route_id'] = Variable<String>(routeId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (mood.present) {
      map['mood'] = Variable<String>(mood.value);
    }
    if (weather.present) {
      map['weather'] = Variable<String>(weather.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (locationLabel.present) {
      map['location_label'] = Variable<String>(locationLabel.value);
    }
    if (elevationM.present) {
      map['elevation_m'] = Variable<double>(elevationM.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (isAutoGenerated.present) {
      map['is_auto_generated'] = Variable<bool>(isAutoGenerated.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JournalEntriesCompanion(')
          ..write('id: $id, ')
          ..write('routeId: $routeId, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('mood: $mood, ')
          ..write('weather: $weather, ')
          ..write('createdAt: $createdAt, ')
          ..write('locationLabel: $locationLabel, ')
          ..write('elevationM: $elevationM, ')
          ..write('sessionId: $sessionId, ')
          ..write('isAutoGenerated: $isAutoGenerated, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TripPhotosTable extends TripPhotos
    with TableInfo<$TripPhotosTable, TripPhotoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TripPhotosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _routeIdMeta = const VerificationMeta(
    'routeId',
  );
  @override
  late final GeneratedColumn<String> routeId = GeneratedColumn<String>(
    'route_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imageUrlMeta = const VerificationMeta(
    'imageUrl',
  );
  @override
  late final GeneratedColumn<String> imageUrl = GeneratedColumn<String>(
    'image_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _captionMeta = const VerificationMeta(
    'caption',
  );
  @override
  late final GeneratedColumn<String> caption = GeneratedColumn<String>(
    'caption',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _locationLabelMeta = const VerificationMeta(
    'locationLabel',
  );
  @override
  late final GeneratedColumn<String> locationLabel = GeneratedColumn<String>(
    'location_label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _takenAtMeta = const VerificationMeta(
    'takenAt',
  );
  @override
  late final GeneratedColumn<String> takenAt = GeneratedColumn<String>(
    'taken_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _elevationMMeta = const VerificationMeta(
    'elevationM',
  );
  @override
  late final GeneratedColumn<double> elevationM = GeneratedColumn<double>(
    'elevation_m',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isAutoGeneratedMeta = const VerificationMeta(
    'isAutoGenerated',
  );
  @override
  late final GeneratedColumn<bool> isAutoGenerated = GeneratedColumn<bool>(
    'is_auto_generated',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_auto_generated" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    routeId,
    imageUrl,
    caption,
    locationLabel,
    takenAt,
    elevationM,
    sessionId,
    isAutoGenerated,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trip_photos';
  @override
  VerificationContext validateIntegrity(
    Insertable<TripPhotoRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('route_id')) {
      context.handle(
        _routeIdMeta,
        routeId.isAcceptableOrUnknown(data['route_id']!, _routeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routeIdMeta);
    }
    if (data.containsKey('image_url')) {
      context.handle(
        _imageUrlMeta,
        imageUrl.isAcceptableOrUnknown(data['image_url']!, _imageUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_imageUrlMeta);
    }
    if (data.containsKey('caption')) {
      context.handle(
        _captionMeta,
        caption.isAcceptableOrUnknown(data['caption']!, _captionMeta),
      );
    } else if (isInserting) {
      context.missing(_captionMeta);
    }
    if (data.containsKey('location_label')) {
      context.handle(
        _locationLabelMeta,
        locationLabel.isAcceptableOrUnknown(
          data['location_label']!,
          _locationLabelMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_locationLabelMeta);
    }
    if (data.containsKey('taken_at')) {
      context.handle(
        _takenAtMeta,
        takenAt.isAcceptableOrUnknown(data['taken_at']!, _takenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_takenAtMeta);
    }
    if (data.containsKey('elevation_m')) {
      context.handle(
        _elevationMMeta,
        elevationM.isAcceptableOrUnknown(data['elevation_m']!, _elevationMMeta),
      );
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    }
    if (data.containsKey('is_auto_generated')) {
      context.handle(
        _isAutoGeneratedMeta,
        isAutoGenerated.isAcceptableOrUnknown(
          data['is_auto_generated']!,
          _isAutoGeneratedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TripPhotoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TripPhotoRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      routeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}route_id'],
      )!,
      imageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_url'],
      )!,
      caption: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}caption'],
      )!,
      locationLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location_label'],
      )!,
      takenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}taken_at'],
      )!,
      elevationM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}elevation_m'],
      ),
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      ),
      isAutoGenerated: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_auto_generated'],
      )!,
    );
  }

  @override
  $TripPhotosTable createAlias(String alias) {
    return $TripPhotosTable(attachedDatabase, alias);
  }
}

class TripPhotoRow extends DataClass implements Insertable<TripPhotoRow> {
  final String id;
  final String routeId;
  final String imageUrl;
  final String caption;
  final String locationLabel;
  final String takenAt;
  final double? elevationM;
  final String? sessionId;
  final bool isAutoGenerated;
  const TripPhotoRow({
    required this.id,
    required this.routeId,
    required this.imageUrl,
    required this.caption,
    required this.locationLabel,
    required this.takenAt,
    this.elevationM,
    this.sessionId,
    required this.isAutoGenerated,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['route_id'] = Variable<String>(routeId);
    map['image_url'] = Variable<String>(imageUrl);
    map['caption'] = Variable<String>(caption);
    map['location_label'] = Variable<String>(locationLabel);
    map['taken_at'] = Variable<String>(takenAt);
    if (!nullToAbsent || elevationM != null) {
      map['elevation_m'] = Variable<double>(elevationM);
    }
    if (!nullToAbsent || sessionId != null) {
      map['session_id'] = Variable<String>(sessionId);
    }
    map['is_auto_generated'] = Variable<bool>(isAutoGenerated);
    return map;
  }

  TripPhotosCompanion toCompanion(bool nullToAbsent) {
    return TripPhotosCompanion(
      id: Value(id),
      routeId: Value(routeId),
      imageUrl: Value(imageUrl),
      caption: Value(caption),
      locationLabel: Value(locationLabel),
      takenAt: Value(takenAt),
      elevationM: elevationM == null && nullToAbsent
          ? const Value.absent()
          : Value(elevationM),
      sessionId: sessionId == null && nullToAbsent
          ? const Value.absent()
          : Value(sessionId),
      isAutoGenerated: Value(isAutoGenerated),
    );
  }

  factory TripPhotoRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TripPhotoRow(
      id: serializer.fromJson<String>(json['id']),
      routeId: serializer.fromJson<String>(json['routeId']),
      imageUrl: serializer.fromJson<String>(json['imageUrl']),
      caption: serializer.fromJson<String>(json['caption']),
      locationLabel: serializer.fromJson<String>(json['locationLabel']),
      takenAt: serializer.fromJson<String>(json['takenAt']),
      elevationM: serializer.fromJson<double?>(json['elevationM']),
      sessionId: serializer.fromJson<String?>(json['sessionId']),
      isAutoGenerated: serializer.fromJson<bool>(json['isAutoGenerated']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'routeId': serializer.toJson<String>(routeId),
      'imageUrl': serializer.toJson<String>(imageUrl),
      'caption': serializer.toJson<String>(caption),
      'locationLabel': serializer.toJson<String>(locationLabel),
      'takenAt': serializer.toJson<String>(takenAt),
      'elevationM': serializer.toJson<double?>(elevationM),
      'sessionId': serializer.toJson<String?>(sessionId),
      'isAutoGenerated': serializer.toJson<bool>(isAutoGenerated),
    };
  }

  TripPhotoRow copyWith({
    String? id,
    String? routeId,
    String? imageUrl,
    String? caption,
    String? locationLabel,
    String? takenAt,
    Value<double?> elevationM = const Value.absent(),
    Value<String?> sessionId = const Value.absent(),
    bool? isAutoGenerated,
  }) => TripPhotoRow(
    id: id ?? this.id,
    routeId: routeId ?? this.routeId,
    imageUrl: imageUrl ?? this.imageUrl,
    caption: caption ?? this.caption,
    locationLabel: locationLabel ?? this.locationLabel,
    takenAt: takenAt ?? this.takenAt,
    elevationM: elevationM.present ? elevationM.value : this.elevationM,
    sessionId: sessionId.present ? sessionId.value : this.sessionId,
    isAutoGenerated: isAutoGenerated ?? this.isAutoGenerated,
  );
  TripPhotoRow copyWithCompanion(TripPhotosCompanion data) {
    return TripPhotoRow(
      id: data.id.present ? data.id.value : this.id,
      routeId: data.routeId.present ? data.routeId.value : this.routeId,
      imageUrl: data.imageUrl.present ? data.imageUrl.value : this.imageUrl,
      caption: data.caption.present ? data.caption.value : this.caption,
      locationLabel: data.locationLabel.present
          ? data.locationLabel.value
          : this.locationLabel,
      takenAt: data.takenAt.present ? data.takenAt.value : this.takenAt,
      elevationM: data.elevationM.present
          ? data.elevationM.value
          : this.elevationM,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      isAutoGenerated: data.isAutoGenerated.present
          ? data.isAutoGenerated.value
          : this.isAutoGenerated,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TripPhotoRow(')
          ..write('id: $id, ')
          ..write('routeId: $routeId, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('caption: $caption, ')
          ..write('locationLabel: $locationLabel, ')
          ..write('takenAt: $takenAt, ')
          ..write('elevationM: $elevationM, ')
          ..write('sessionId: $sessionId, ')
          ..write('isAutoGenerated: $isAutoGenerated')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    routeId,
    imageUrl,
    caption,
    locationLabel,
    takenAt,
    elevationM,
    sessionId,
    isAutoGenerated,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TripPhotoRow &&
          other.id == this.id &&
          other.routeId == this.routeId &&
          other.imageUrl == this.imageUrl &&
          other.caption == this.caption &&
          other.locationLabel == this.locationLabel &&
          other.takenAt == this.takenAt &&
          other.elevationM == this.elevationM &&
          other.sessionId == this.sessionId &&
          other.isAutoGenerated == this.isAutoGenerated);
}

class TripPhotosCompanion extends UpdateCompanion<TripPhotoRow> {
  final Value<String> id;
  final Value<String> routeId;
  final Value<String> imageUrl;
  final Value<String> caption;
  final Value<String> locationLabel;
  final Value<String> takenAt;
  final Value<double?> elevationM;
  final Value<String?> sessionId;
  final Value<bool> isAutoGenerated;
  final Value<int> rowid;
  const TripPhotosCompanion({
    this.id = const Value.absent(),
    this.routeId = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.caption = const Value.absent(),
    this.locationLabel = const Value.absent(),
    this.takenAt = const Value.absent(),
    this.elevationM = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.isAutoGenerated = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TripPhotosCompanion.insert({
    required String id,
    required String routeId,
    required String imageUrl,
    required String caption,
    required String locationLabel,
    required String takenAt,
    this.elevationM = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.isAutoGenerated = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       routeId = Value(routeId),
       imageUrl = Value(imageUrl),
       caption = Value(caption),
       locationLabel = Value(locationLabel),
       takenAt = Value(takenAt);
  static Insertable<TripPhotoRow> custom({
    Expression<String>? id,
    Expression<String>? routeId,
    Expression<String>? imageUrl,
    Expression<String>? caption,
    Expression<String>? locationLabel,
    Expression<String>? takenAt,
    Expression<double>? elevationM,
    Expression<String>? sessionId,
    Expression<bool>? isAutoGenerated,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (routeId != null) 'route_id': routeId,
      if (imageUrl != null) 'image_url': imageUrl,
      if (caption != null) 'caption': caption,
      if (locationLabel != null) 'location_label': locationLabel,
      if (takenAt != null) 'taken_at': takenAt,
      if (elevationM != null) 'elevation_m': elevationM,
      if (sessionId != null) 'session_id': sessionId,
      if (isAutoGenerated != null) 'is_auto_generated': isAutoGenerated,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TripPhotosCompanion copyWith({
    Value<String>? id,
    Value<String>? routeId,
    Value<String>? imageUrl,
    Value<String>? caption,
    Value<String>? locationLabel,
    Value<String>? takenAt,
    Value<double?>? elevationM,
    Value<String?>? sessionId,
    Value<bool>? isAutoGenerated,
    Value<int>? rowid,
  }) {
    return TripPhotosCompanion(
      id: id ?? this.id,
      routeId: routeId ?? this.routeId,
      imageUrl: imageUrl ?? this.imageUrl,
      caption: caption ?? this.caption,
      locationLabel: locationLabel ?? this.locationLabel,
      takenAt: takenAt ?? this.takenAt,
      elevationM: elevationM ?? this.elevationM,
      sessionId: sessionId ?? this.sessionId,
      isAutoGenerated: isAutoGenerated ?? this.isAutoGenerated,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (routeId.present) {
      map['route_id'] = Variable<String>(routeId.value);
    }
    if (imageUrl.present) {
      map['image_url'] = Variable<String>(imageUrl.value);
    }
    if (caption.present) {
      map['caption'] = Variable<String>(caption.value);
    }
    if (locationLabel.present) {
      map['location_label'] = Variable<String>(locationLabel.value);
    }
    if (takenAt.present) {
      map['taken_at'] = Variable<String>(takenAt.value);
    }
    if (elevationM.present) {
      map['elevation_m'] = Variable<double>(elevationM.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (isAutoGenerated.present) {
      map['is_auto_generated'] = Variable<bool>(isAutoGenerated.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TripPhotosCompanion(')
          ..write('id: $id, ')
          ..write('routeId: $routeId, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('caption: $caption, ')
          ..write('locationLabel: $locationLabel, ')
          ..write('takenAt: $takenAt, ')
          ..write('elevationM: $elevationM, ')
          ..write('sessionId: $sessionId, ')
          ..write('isAutoGenerated: $isAutoGenerated, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UnlockedEncountersTable extends UnlockedEncounters
    with TableInfo<$UnlockedEncountersTable, UnlockedEncounterRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UnlockedEncountersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _encounterIdMeta = const VerificationMeta(
    'encounterId',
  );
  @override
  late final GeneratedColumn<String> encounterId = GeneratedColumn<String>(
    'encounter_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _routeIdMeta = const VerificationMeta(
    'routeId',
  );
  @override
  late final GeneratedColumn<String> routeId = GeneratedColumn<String>(
    'route_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _obtainedAtMeta = const VerificationMeta(
    'obtainedAt',
  );
  @override
  late final GeneratedColumn<String> obtainedAt = GeneratedColumn<String>(
    'obtained_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _focusSecondsAtUnlockMeta =
      const VerificationMeta('focusSecondsAtUnlock');
  @override
  late final GeneratedColumn<double> focusSecondsAtUnlock =
      GeneratedColumn<double>(
        'focus_seconds_at_unlock',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: true,
      );
  @override
  List<GeneratedColumn> get $columns => [
    encounterId,
    routeId,
    obtainedAt,
    focusSecondsAtUnlock,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'unlocked_encounters';
  @override
  VerificationContext validateIntegrity(
    Insertable<UnlockedEncounterRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('encounter_id')) {
      context.handle(
        _encounterIdMeta,
        encounterId.isAcceptableOrUnknown(
          data['encounter_id']!,
          _encounterIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_encounterIdMeta);
    }
    if (data.containsKey('route_id')) {
      context.handle(
        _routeIdMeta,
        routeId.isAcceptableOrUnknown(data['route_id']!, _routeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routeIdMeta);
    }
    if (data.containsKey('obtained_at')) {
      context.handle(
        _obtainedAtMeta,
        obtainedAt.isAcceptableOrUnknown(data['obtained_at']!, _obtainedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_obtainedAtMeta);
    }
    if (data.containsKey('focus_seconds_at_unlock')) {
      context.handle(
        _focusSecondsAtUnlockMeta,
        focusSecondsAtUnlock.isAcceptableOrUnknown(
          data['focus_seconds_at_unlock']!,
          _focusSecondsAtUnlockMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_focusSecondsAtUnlockMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {encounterId};
  @override
  UnlockedEncounterRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UnlockedEncounterRow(
      encounterId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}encounter_id'],
      )!,
      routeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}route_id'],
      )!,
      obtainedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}obtained_at'],
      )!,
      focusSecondsAtUnlock: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}focus_seconds_at_unlock'],
      )!,
    );
  }

  @override
  $UnlockedEncountersTable createAlias(String alias) {
    return $UnlockedEncountersTable(attachedDatabase, alias);
  }
}

class UnlockedEncounterRow extends DataClass
    implements Insertable<UnlockedEncounterRow> {
  final String encounterId;
  final String routeId;
  final String obtainedAt;
  final double focusSecondsAtUnlock;
  const UnlockedEncounterRow({
    required this.encounterId,
    required this.routeId,
    required this.obtainedAt,
    required this.focusSecondsAtUnlock,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['encounter_id'] = Variable<String>(encounterId);
    map['route_id'] = Variable<String>(routeId);
    map['obtained_at'] = Variable<String>(obtainedAt);
    map['focus_seconds_at_unlock'] = Variable<double>(focusSecondsAtUnlock);
    return map;
  }

  UnlockedEncountersCompanion toCompanion(bool nullToAbsent) {
    return UnlockedEncountersCompanion(
      encounterId: Value(encounterId),
      routeId: Value(routeId),
      obtainedAt: Value(obtainedAt),
      focusSecondsAtUnlock: Value(focusSecondsAtUnlock),
    );
  }

  factory UnlockedEncounterRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UnlockedEncounterRow(
      encounterId: serializer.fromJson<String>(json['encounterId']),
      routeId: serializer.fromJson<String>(json['routeId']),
      obtainedAt: serializer.fromJson<String>(json['obtainedAt']),
      focusSecondsAtUnlock: serializer.fromJson<double>(
        json['focusSecondsAtUnlock'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'encounterId': serializer.toJson<String>(encounterId),
      'routeId': serializer.toJson<String>(routeId),
      'obtainedAt': serializer.toJson<String>(obtainedAt),
      'focusSecondsAtUnlock': serializer.toJson<double>(focusSecondsAtUnlock),
    };
  }

  UnlockedEncounterRow copyWith({
    String? encounterId,
    String? routeId,
    String? obtainedAt,
    double? focusSecondsAtUnlock,
  }) => UnlockedEncounterRow(
    encounterId: encounterId ?? this.encounterId,
    routeId: routeId ?? this.routeId,
    obtainedAt: obtainedAt ?? this.obtainedAt,
    focusSecondsAtUnlock: focusSecondsAtUnlock ?? this.focusSecondsAtUnlock,
  );
  UnlockedEncounterRow copyWithCompanion(UnlockedEncountersCompanion data) {
    return UnlockedEncounterRow(
      encounterId: data.encounterId.present
          ? data.encounterId.value
          : this.encounterId,
      routeId: data.routeId.present ? data.routeId.value : this.routeId,
      obtainedAt: data.obtainedAt.present
          ? data.obtainedAt.value
          : this.obtainedAt,
      focusSecondsAtUnlock: data.focusSecondsAtUnlock.present
          ? data.focusSecondsAtUnlock.value
          : this.focusSecondsAtUnlock,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UnlockedEncounterRow(')
          ..write('encounterId: $encounterId, ')
          ..write('routeId: $routeId, ')
          ..write('obtainedAt: $obtainedAt, ')
          ..write('focusSecondsAtUnlock: $focusSecondsAtUnlock')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(encounterId, routeId, obtainedAt, focusSecondsAtUnlock);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UnlockedEncounterRow &&
          other.encounterId == this.encounterId &&
          other.routeId == this.routeId &&
          other.obtainedAt == this.obtainedAt &&
          other.focusSecondsAtUnlock == this.focusSecondsAtUnlock);
}

class UnlockedEncountersCompanion
    extends UpdateCompanion<UnlockedEncounterRow> {
  final Value<String> encounterId;
  final Value<String> routeId;
  final Value<String> obtainedAt;
  final Value<double> focusSecondsAtUnlock;
  final Value<int> rowid;
  const UnlockedEncountersCompanion({
    this.encounterId = const Value.absent(),
    this.routeId = const Value.absent(),
    this.obtainedAt = const Value.absent(),
    this.focusSecondsAtUnlock = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UnlockedEncountersCompanion.insert({
    required String encounterId,
    required String routeId,
    required String obtainedAt,
    required double focusSecondsAtUnlock,
    this.rowid = const Value.absent(),
  }) : encounterId = Value(encounterId),
       routeId = Value(routeId),
       obtainedAt = Value(obtainedAt),
       focusSecondsAtUnlock = Value(focusSecondsAtUnlock);
  static Insertable<UnlockedEncounterRow> custom({
    Expression<String>? encounterId,
    Expression<String>? routeId,
    Expression<String>? obtainedAt,
    Expression<double>? focusSecondsAtUnlock,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (encounterId != null) 'encounter_id': encounterId,
      if (routeId != null) 'route_id': routeId,
      if (obtainedAt != null) 'obtained_at': obtainedAt,
      if (focusSecondsAtUnlock != null)
        'focus_seconds_at_unlock': focusSecondsAtUnlock,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UnlockedEncountersCompanion copyWith({
    Value<String>? encounterId,
    Value<String>? routeId,
    Value<String>? obtainedAt,
    Value<double>? focusSecondsAtUnlock,
    Value<int>? rowid,
  }) {
    return UnlockedEncountersCompanion(
      encounterId: encounterId ?? this.encounterId,
      routeId: routeId ?? this.routeId,
      obtainedAt: obtainedAt ?? this.obtainedAt,
      focusSecondsAtUnlock: focusSecondsAtUnlock ?? this.focusSecondsAtUnlock,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (encounterId.present) {
      map['encounter_id'] = Variable<String>(encounterId.value);
    }
    if (routeId.present) {
      map['route_id'] = Variable<String>(routeId.value);
    }
    if (obtainedAt.present) {
      map['obtained_at'] = Variable<String>(obtainedAt.value);
    }
    if (focusSecondsAtUnlock.present) {
      map['focus_seconds_at_unlock'] = Variable<double>(
        focusSecondsAtUnlock.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UnlockedEncountersCompanion(')
          ..write('encounterId: $encounterId, ')
          ..write('routeId: $routeId, ')
          ..write('obtainedAt: $obtainedAt, ')
          ..write('focusSecondsAtUnlock: $focusSecondsAtUnlock, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FocusTagsTable extends FocusTags
    with TableInfo<$FocusTagsTable, FocusTagRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FocusTagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconKeyMeta = const VerificationMeta(
    'iconKey',
  );
  @override
  late final GeneratedColumn<String> iconKey = GeneratedColumn<String>(
    'icon_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isCustomMeta = const VerificationMeta(
    'isCustom',
  );
  @override
  late final GeneratedColumn<bool> isCustom = GeneratedColumn<bool>(
    'is_custom',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_custom" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    iconKey,
    isCustom,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'focus_tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<FocusTagRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('icon_key')) {
      context.handle(
        _iconKeyMeta,
        iconKey.isAcceptableOrUnknown(data['icon_key']!, _iconKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_iconKeyMeta);
    }
    if (data.containsKey('is_custom')) {
      context.handle(
        _isCustomMeta,
        isCustom.isAcceptableOrUnknown(data['is_custom']!, _isCustomMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FocusTagRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FocusTagRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      iconKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon_key'],
      )!,
      isCustom: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_custom'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $FocusTagsTable createAlias(String alias) {
    return $FocusTagsTable(attachedDatabase, alias);
  }
}

class FocusTagRow extends DataClass implements Insertable<FocusTagRow> {
  final String id;
  final String name;
  final String iconKey;
  final bool isCustom;
  final int sortOrder;
  const FocusTagRow({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.isCustom,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['icon_key'] = Variable<String>(iconKey);
    map['is_custom'] = Variable<bool>(isCustom);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  FocusTagsCompanion toCompanion(bool nullToAbsent) {
    return FocusTagsCompanion(
      id: Value(id),
      name: Value(name),
      iconKey: Value(iconKey),
      isCustom: Value(isCustom),
      sortOrder: Value(sortOrder),
    );
  }

  factory FocusTagRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FocusTagRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      iconKey: serializer.fromJson<String>(json['iconKey']),
      isCustom: serializer.fromJson<bool>(json['isCustom']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'iconKey': serializer.toJson<String>(iconKey),
      'isCustom': serializer.toJson<bool>(isCustom),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  FocusTagRow copyWith({
    String? id,
    String? name,
    String? iconKey,
    bool? isCustom,
    int? sortOrder,
  }) => FocusTagRow(
    id: id ?? this.id,
    name: name ?? this.name,
    iconKey: iconKey ?? this.iconKey,
    isCustom: isCustom ?? this.isCustom,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  FocusTagRow copyWithCompanion(FocusTagsCompanion data) {
    return FocusTagRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      iconKey: data.iconKey.present ? data.iconKey.value : this.iconKey,
      isCustom: data.isCustom.present ? data.isCustom.value : this.isCustom,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FocusTagRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('iconKey: $iconKey, ')
          ..write('isCustom: $isCustom, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, iconKey, isCustom, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FocusTagRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.iconKey == this.iconKey &&
          other.isCustom == this.isCustom &&
          other.sortOrder == this.sortOrder);
}

class FocusTagsCompanion extends UpdateCompanion<FocusTagRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> iconKey;
  final Value<bool> isCustom;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const FocusTagsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.iconKey = const Value.absent(),
    this.isCustom = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FocusTagsCompanion.insert({
    required String id,
    required String name,
    required String iconKey,
    this.isCustom = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       iconKey = Value(iconKey);
  static Insertable<FocusTagRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? iconKey,
    Expression<bool>? isCustom,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (iconKey != null) 'icon_key': iconKey,
      if (isCustom != null) 'is_custom': isCustom,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FocusTagsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? iconKey,
    Value<bool>? isCustom,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return FocusTagsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      iconKey: iconKey ?? this.iconKey,
      isCustom: isCustom ?? this.isCustom,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (iconKey.present) {
      map['icon_key'] = Variable<String>(iconKey.value);
    }
    if (isCustom.present) {
      map['is_custom'] = Variable<bool>(isCustom.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FocusTagsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('iconKey: $iconKey, ')
          ..write('isCustom: $isCustom, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UnlockedRoutesTable extends UnlockedRoutes
    with TableInfo<$UnlockedRoutesTable, UnlockedRouteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UnlockedRoutesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _routeIdMeta = const VerificationMeta(
    'routeId',
  );
  @override
  late final GeneratedColumn<String> routeId = GeneratedColumn<String>(
    'route_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [routeId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'unlocked_routes';
  @override
  VerificationContext validateIntegrity(
    Insertable<UnlockedRouteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('route_id')) {
      context.handle(
        _routeIdMeta,
        routeId.isAcceptableOrUnknown(data['route_id']!, _routeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routeIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {routeId};
  @override
  UnlockedRouteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UnlockedRouteRow(
      routeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}route_id'],
      )!,
    );
  }

  @override
  $UnlockedRoutesTable createAlias(String alias) {
    return $UnlockedRoutesTable(attachedDatabase, alias);
  }
}

class UnlockedRouteRow extends DataClass
    implements Insertable<UnlockedRouteRow> {
  final String routeId;
  const UnlockedRouteRow({required this.routeId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['route_id'] = Variable<String>(routeId);
    return map;
  }

  UnlockedRoutesCompanion toCompanion(bool nullToAbsent) {
    return UnlockedRoutesCompanion(routeId: Value(routeId));
  }

  factory UnlockedRouteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UnlockedRouteRow(
      routeId: serializer.fromJson<String>(json['routeId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'routeId': serializer.toJson<String>(routeId)};
  }

  UnlockedRouteRow copyWith({String? routeId}) =>
      UnlockedRouteRow(routeId: routeId ?? this.routeId);
  UnlockedRouteRow copyWithCompanion(UnlockedRoutesCompanion data) {
    return UnlockedRouteRow(
      routeId: data.routeId.present ? data.routeId.value : this.routeId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UnlockedRouteRow(')
          ..write('routeId: $routeId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => routeId.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UnlockedRouteRow && other.routeId == this.routeId);
}

class UnlockedRoutesCompanion extends UpdateCompanion<UnlockedRouteRow> {
  final Value<String> routeId;
  final Value<int> rowid;
  const UnlockedRoutesCompanion({
    this.routeId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UnlockedRoutesCompanion.insert({
    required String routeId,
    this.rowid = const Value.absent(),
  }) : routeId = Value(routeId);
  static Insertable<UnlockedRouteRow> custom({
    Expression<String>? routeId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (routeId != null) 'route_id': routeId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UnlockedRoutesCompanion copyWith({
    Value<String>? routeId,
    Value<int>? rowid,
  }) {
    return UnlockedRoutesCompanion(
      routeId: routeId ?? this.routeId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (routeId.present) {
      map['route_id'] = Variable<String>(routeId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UnlockedRoutesCompanion(')
          ..write('routeId: $routeId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SouvenirsTable extends Souvenirs
    with TableInfo<$SouvenirsTable, SouvenirRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SouvenirsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _souvenirIdMeta = const VerificationMeta(
    'souvenirId',
  );
  @override
  late final GeneratedColumn<String> souvenirId = GeneratedColumn<String>(
    'souvenir_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [souvenirId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'souvenirs';
  @override
  VerificationContext validateIntegrity(
    Insertable<SouvenirRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('souvenir_id')) {
      context.handle(
        _souvenirIdMeta,
        souvenirId.isAcceptableOrUnknown(data['souvenir_id']!, _souvenirIdMeta),
      );
    } else if (isInserting) {
      context.missing(_souvenirIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {souvenirId};
  @override
  SouvenirRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SouvenirRow(
      souvenirId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}souvenir_id'],
      )!,
    );
  }

  @override
  $SouvenirsTable createAlias(String alias) {
    return $SouvenirsTable(attachedDatabase, alias);
  }
}

class SouvenirRow extends DataClass implements Insertable<SouvenirRow> {
  final String souvenirId;
  const SouvenirRow({required this.souvenirId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['souvenir_id'] = Variable<String>(souvenirId);
    return map;
  }

  SouvenirsCompanion toCompanion(bool nullToAbsent) {
    return SouvenirsCompanion(souvenirId: Value(souvenirId));
  }

  factory SouvenirRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SouvenirRow(
      souvenirId: serializer.fromJson<String>(json['souvenirId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'souvenirId': serializer.toJson<String>(souvenirId),
    };
  }

  SouvenirRow copyWith({String? souvenirId}) =>
      SouvenirRow(souvenirId: souvenirId ?? this.souvenirId);
  SouvenirRow copyWithCompanion(SouvenirsCompanion data) {
    return SouvenirRow(
      souvenirId: data.souvenirId.present
          ? data.souvenirId.value
          : this.souvenirId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SouvenirRow(')
          ..write('souvenirId: $souvenirId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => souvenirId.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SouvenirRow && other.souvenirId == this.souvenirId);
}

class SouvenirsCompanion extends UpdateCompanion<SouvenirRow> {
  final Value<String> souvenirId;
  final Value<int> rowid;
  const SouvenirsCompanion({
    this.souvenirId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SouvenirsCompanion.insert({
    required String souvenirId,
    this.rowid = const Value.absent(),
  }) : souvenirId = Value(souvenirId);
  static Insertable<SouvenirRow> custom({
    Expression<String>? souvenirId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (souvenirId != null) 'souvenir_id': souvenirId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SouvenirsCompanion copyWith({Value<String>? souvenirId, Value<int>? rowid}) {
    return SouvenirsCompanion(
      souvenirId: souvenirId ?? this.souvenirId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (souvenirId.present) {
      map['souvenir_id'] = Variable<String>(souvenirId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SouvenirsCompanion(')
          ..write('souvenirId: $souvenirId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _themeMeta = const VerificationMeta('theme');
  @override
  late final GeneratedColumn<String> theme = GeneratedColumn<String>(
    'theme',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('light'),
  );
  static const VerificationMeta _mapStyleMeta = const VerificationMeta(
    'mapStyle',
  );
  @override
  late final GeneratedColumn<String> mapStyle = GeneratedColumn<String>(
    'map_style',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('auto'),
  );
  static const VerificationMeta _convertRateMeta = const VerificationMeta(
    'convertRate',
  );
  @override
  late final GeneratedColumn<int> convertRate = GeneratedColumn<int>(
    'convert_rate',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(100),
  );
  static const VerificationMeta _dailyGoalMinutesMeta = const VerificationMeta(
    'dailyGoalMinutes',
  );
  @override
  late final GeneratedColumn<int> dailyGoalMinutes = GeneratedColumn<int>(
    'daily_goal_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(60),
  );
  static const VerificationMeta _graceSecondsMeta = const VerificationMeta(
    'graceSeconds',
  );
  @override
  late final GeneratedColumn<int> graceSeconds = GeneratedColumn<int>(
    'grace_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(20),
  );
  static const VerificationMeta _lockScreenCountsAsDistractionMeta =
      const VerificationMeta('lockScreenCountsAsDistraction');
  @override
  late final GeneratedColumn<bool> lockScreenCountsAsDistraction =
      GeneratedColumn<bool>(
        'lock_screen_counts_as_distraction',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("lock_screen_counts_as_distraction" IN (0, 1))',
        ),
        defaultValue: const Constant(true),
      );
  static const VerificationMeta _focusModeSyncMeta = const VerificationMeta(
    'focusModeSync',
  );
  @override
  late final GeneratedColumn<bool> focusModeSync = GeneratedColumn<bool>(
    'focus_mode_sync',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("focus_mode_sync" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _scheduleEnabledMeta = const VerificationMeta(
    'scheduleEnabled',
  );
  @override
  late final GeneratedColumn<bool> scheduleEnabled = GeneratedColumn<bool>(
    'schedule_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("schedule_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _animationQualityMeta = const VerificationMeta(
    'animationQuality',
  );
  @override
  late final GeneratedColumn<String> animationQuality = GeneratedColumn<String>(
    'animation_quality',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('high'),
  );
  static const VerificationMeta _nicknameMeta = const VerificationMeta(
    'nickname',
  );
  @override
  late final GeneratedColumn<String> nickname = GeneratedColumn<String>(
    'nickname',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('山行者'),
  );
  static const VerificationMeta _cloudSyncedEmailMeta = const VerificationMeta(
    'cloudSyncedEmail',
  );
  @override
  late final GeneratedColumn<String> cloudSyncedEmail = GeneratedColumn<String>(
    'cloud_synced_email',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastSyncedAtMeta = const VerificationMeta(
    'lastSyncedAt',
  );
  @override
  late final GeneratedColumn<String> lastSyncedAt = GeneratedColumn<String>(
    'last_synced_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _screenAlwaysOnMeta = const VerificationMeta(
    'screenAlwaysOn',
  );
  @override
  late final GeneratedColumn<bool> screenAlwaysOn = GeneratedColumn<bool>(
    'screen_always_on',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("screen_always_on" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    theme,
    mapStyle,
    convertRate,
    dailyGoalMinutes,
    graceSeconds,
    lockScreenCountsAsDistraction,
    focusModeSync,
    scheduleEnabled,
    animationQuality,
    nickname,
    cloudSyncedEmail,
    lastSyncedAt,
    screenAlwaysOn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('theme')) {
      context.handle(
        _themeMeta,
        theme.isAcceptableOrUnknown(data['theme']!, _themeMeta),
      );
    }
    if (data.containsKey('map_style')) {
      context.handle(
        _mapStyleMeta,
        mapStyle.isAcceptableOrUnknown(data['map_style']!, _mapStyleMeta),
      );
    }
    if (data.containsKey('convert_rate')) {
      context.handle(
        _convertRateMeta,
        convertRate.isAcceptableOrUnknown(
          data['convert_rate']!,
          _convertRateMeta,
        ),
      );
    }
    if (data.containsKey('daily_goal_minutes')) {
      context.handle(
        _dailyGoalMinutesMeta,
        dailyGoalMinutes.isAcceptableOrUnknown(
          data['daily_goal_minutes']!,
          _dailyGoalMinutesMeta,
        ),
      );
    }
    if (data.containsKey('grace_seconds')) {
      context.handle(
        _graceSecondsMeta,
        graceSeconds.isAcceptableOrUnknown(
          data['grace_seconds']!,
          _graceSecondsMeta,
        ),
      );
    }
    if (data.containsKey('lock_screen_counts_as_distraction')) {
      context.handle(
        _lockScreenCountsAsDistractionMeta,
        lockScreenCountsAsDistraction.isAcceptableOrUnknown(
          data['lock_screen_counts_as_distraction']!,
          _lockScreenCountsAsDistractionMeta,
        ),
      );
    }
    if (data.containsKey('focus_mode_sync')) {
      context.handle(
        _focusModeSyncMeta,
        focusModeSync.isAcceptableOrUnknown(
          data['focus_mode_sync']!,
          _focusModeSyncMeta,
        ),
      );
    }
    if (data.containsKey('schedule_enabled')) {
      context.handle(
        _scheduleEnabledMeta,
        scheduleEnabled.isAcceptableOrUnknown(
          data['schedule_enabled']!,
          _scheduleEnabledMeta,
        ),
      );
    }
    if (data.containsKey('animation_quality')) {
      context.handle(
        _animationQualityMeta,
        animationQuality.isAcceptableOrUnknown(
          data['animation_quality']!,
          _animationQualityMeta,
        ),
      );
    }
    if (data.containsKey('nickname')) {
      context.handle(
        _nicknameMeta,
        nickname.isAcceptableOrUnknown(data['nickname']!, _nicknameMeta),
      );
    }
    if (data.containsKey('cloud_synced_email')) {
      context.handle(
        _cloudSyncedEmailMeta,
        cloudSyncedEmail.isAcceptableOrUnknown(
          data['cloud_synced_email']!,
          _cloudSyncedEmailMeta,
        ),
      );
    }
    if (data.containsKey('last_synced_at')) {
      context.handle(
        _lastSyncedAtMeta,
        lastSyncedAt.isAcceptableOrUnknown(
          data['last_synced_at']!,
          _lastSyncedAtMeta,
        ),
      );
    }
    if (data.containsKey('screen_always_on')) {
      context.handle(
        _screenAlwaysOnMeta,
        screenAlwaysOn.isAcceptableOrUnknown(
          data['screen_always_on']!,
          _screenAlwaysOnMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppSettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingsRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      theme: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme'],
      )!,
      mapStyle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}map_style'],
      )!,
      convertRate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}convert_rate'],
      )!,
      dailyGoalMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_goal_minutes'],
      )!,
      graceSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}grace_seconds'],
      )!,
      lockScreenCountsAsDistraction: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}lock_screen_counts_as_distraction'],
      )!,
      focusModeSync: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}focus_mode_sync'],
      )!,
      scheduleEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}schedule_enabled'],
      )!,
      animationQuality: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}animation_quality'],
      )!,
      nickname: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nickname'],
      )!,
      cloudSyncedEmail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cloud_synced_email'],
      ),
      lastSyncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_synced_at'],
      ),
      screenAlwaysOn: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}screen_always_on'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSettingsRow extends DataClass implements Insertable<AppSettingsRow> {
  final int id;
  final String theme;
  final String mapStyle;
  final int convertRate;
  final int dailyGoalMinutes;
  final int graceSeconds;
  final bool lockScreenCountsAsDistraction;
  final bool focusModeSync;

  /// 课表提醒总开关（本期只存不调度）。
  final bool scheduleEnabled;
  final String animationQuality;
  final String nickname;
  final String? cloudSyncedEmail;
  final String? lastSyncedAt;

  /// 移动端新增：专注时屏幕常亮（schema v2 引入）。
  final bool screenAlwaysOn;
  const AppSettingsRow({
    required this.id,
    required this.theme,
    required this.mapStyle,
    required this.convertRate,
    required this.dailyGoalMinutes,
    required this.graceSeconds,
    required this.lockScreenCountsAsDistraction,
    required this.focusModeSync,
    required this.scheduleEnabled,
    required this.animationQuality,
    required this.nickname,
    this.cloudSyncedEmail,
    this.lastSyncedAt,
    required this.screenAlwaysOn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['theme'] = Variable<String>(theme);
    map['map_style'] = Variable<String>(mapStyle);
    map['convert_rate'] = Variable<int>(convertRate);
    map['daily_goal_minutes'] = Variable<int>(dailyGoalMinutes);
    map['grace_seconds'] = Variable<int>(graceSeconds);
    map['lock_screen_counts_as_distraction'] = Variable<bool>(
      lockScreenCountsAsDistraction,
    );
    map['focus_mode_sync'] = Variable<bool>(focusModeSync);
    map['schedule_enabled'] = Variable<bool>(scheduleEnabled);
    map['animation_quality'] = Variable<String>(animationQuality);
    map['nickname'] = Variable<String>(nickname);
    if (!nullToAbsent || cloudSyncedEmail != null) {
      map['cloud_synced_email'] = Variable<String>(cloudSyncedEmail);
    }
    if (!nullToAbsent || lastSyncedAt != null) {
      map['last_synced_at'] = Variable<String>(lastSyncedAt);
    }
    map['screen_always_on'] = Variable<bool>(screenAlwaysOn);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      id: Value(id),
      theme: Value(theme),
      mapStyle: Value(mapStyle),
      convertRate: Value(convertRate),
      dailyGoalMinutes: Value(dailyGoalMinutes),
      graceSeconds: Value(graceSeconds),
      lockScreenCountsAsDistraction: Value(lockScreenCountsAsDistraction),
      focusModeSync: Value(focusModeSync),
      scheduleEnabled: Value(scheduleEnabled),
      animationQuality: Value(animationQuality),
      nickname: Value(nickname),
      cloudSyncedEmail: cloudSyncedEmail == null && nullToAbsent
          ? const Value.absent()
          : Value(cloudSyncedEmail),
      lastSyncedAt: lastSyncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncedAt),
      screenAlwaysOn: Value(screenAlwaysOn),
    );
  }

  factory AppSettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingsRow(
      id: serializer.fromJson<int>(json['id']),
      theme: serializer.fromJson<String>(json['theme']),
      mapStyle: serializer.fromJson<String>(json['mapStyle']),
      convertRate: serializer.fromJson<int>(json['convertRate']),
      dailyGoalMinutes: serializer.fromJson<int>(json['dailyGoalMinutes']),
      graceSeconds: serializer.fromJson<int>(json['graceSeconds']),
      lockScreenCountsAsDistraction: serializer.fromJson<bool>(
        json['lockScreenCountsAsDistraction'],
      ),
      focusModeSync: serializer.fromJson<bool>(json['focusModeSync']),
      scheduleEnabled: serializer.fromJson<bool>(json['scheduleEnabled']),
      animationQuality: serializer.fromJson<String>(json['animationQuality']),
      nickname: serializer.fromJson<String>(json['nickname']),
      cloudSyncedEmail: serializer.fromJson<String?>(json['cloudSyncedEmail']),
      lastSyncedAt: serializer.fromJson<String?>(json['lastSyncedAt']),
      screenAlwaysOn: serializer.fromJson<bool>(json['screenAlwaysOn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'theme': serializer.toJson<String>(theme),
      'mapStyle': serializer.toJson<String>(mapStyle),
      'convertRate': serializer.toJson<int>(convertRate),
      'dailyGoalMinutes': serializer.toJson<int>(dailyGoalMinutes),
      'graceSeconds': serializer.toJson<int>(graceSeconds),
      'lockScreenCountsAsDistraction': serializer.toJson<bool>(
        lockScreenCountsAsDistraction,
      ),
      'focusModeSync': serializer.toJson<bool>(focusModeSync),
      'scheduleEnabled': serializer.toJson<bool>(scheduleEnabled),
      'animationQuality': serializer.toJson<String>(animationQuality),
      'nickname': serializer.toJson<String>(nickname),
      'cloudSyncedEmail': serializer.toJson<String?>(cloudSyncedEmail),
      'lastSyncedAt': serializer.toJson<String?>(lastSyncedAt),
      'screenAlwaysOn': serializer.toJson<bool>(screenAlwaysOn),
    };
  }

  AppSettingsRow copyWith({
    int? id,
    String? theme,
    String? mapStyle,
    int? convertRate,
    int? dailyGoalMinutes,
    int? graceSeconds,
    bool? lockScreenCountsAsDistraction,
    bool? focusModeSync,
    bool? scheduleEnabled,
    String? animationQuality,
    String? nickname,
    Value<String?> cloudSyncedEmail = const Value.absent(),
    Value<String?> lastSyncedAt = const Value.absent(),
    bool? screenAlwaysOn,
  }) => AppSettingsRow(
    id: id ?? this.id,
    theme: theme ?? this.theme,
    mapStyle: mapStyle ?? this.mapStyle,
    convertRate: convertRate ?? this.convertRate,
    dailyGoalMinutes: dailyGoalMinutes ?? this.dailyGoalMinutes,
    graceSeconds: graceSeconds ?? this.graceSeconds,
    lockScreenCountsAsDistraction:
        lockScreenCountsAsDistraction ?? this.lockScreenCountsAsDistraction,
    focusModeSync: focusModeSync ?? this.focusModeSync,
    scheduleEnabled: scheduleEnabled ?? this.scheduleEnabled,
    animationQuality: animationQuality ?? this.animationQuality,
    nickname: nickname ?? this.nickname,
    cloudSyncedEmail: cloudSyncedEmail.present
        ? cloudSyncedEmail.value
        : this.cloudSyncedEmail,
    lastSyncedAt: lastSyncedAt.present ? lastSyncedAt.value : this.lastSyncedAt,
    screenAlwaysOn: screenAlwaysOn ?? this.screenAlwaysOn,
  );
  AppSettingsRow copyWithCompanion(AppSettingsCompanion data) {
    return AppSettingsRow(
      id: data.id.present ? data.id.value : this.id,
      theme: data.theme.present ? data.theme.value : this.theme,
      mapStyle: data.mapStyle.present ? data.mapStyle.value : this.mapStyle,
      convertRate: data.convertRate.present
          ? data.convertRate.value
          : this.convertRate,
      dailyGoalMinutes: data.dailyGoalMinutes.present
          ? data.dailyGoalMinutes.value
          : this.dailyGoalMinutes,
      graceSeconds: data.graceSeconds.present
          ? data.graceSeconds.value
          : this.graceSeconds,
      lockScreenCountsAsDistraction: data.lockScreenCountsAsDistraction.present
          ? data.lockScreenCountsAsDistraction.value
          : this.lockScreenCountsAsDistraction,
      focusModeSync: data.focusModeSync.present
          ? data.focusModeSync.value
          : this.focusModeSync,
      scheduleEnabled: data.scheduleEnabled.present
          ? data.scheduleEnabled.value
          : this.scheduleEnabled,
      animationQuality: data.animationQuality.present
          ? data.animationQuality.value
          : this.animationQuality,
      nickname: data.nickname.present ? data.nickname.value : this.nickname,
      cloudSyncedEmail: data.cloudSyncedEmail.present
          ? data.cloudSyncedEmail.value
          : this.cloudSyncedEmail,
      lastSyncedAt: data.lastSyncedAt.present
          ? data.lastSyncedAt.value
          : this.lastSyncedAt,
      screenAlwaysOn: data.screenAlwaysOn.present
          ? data.screenAlwaysOn.value
          : this.screenAlwaysOn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsRow(')
          ..write('id: $id, ')
          ..write('theme: $theme, ')
          ..write('mapStyle: $mapStyle, ')
          ..write('convertRate: $convertRate, ')
          ..write('dailyGoalMinutes: $dailyGoalMinutes, ')
          ..write('graceSeconds: $graceSeconds, ')
          ..write(
            'lockScreenCountsAsDistraction: $lockScreenCountsAsDistraction, ',
          )
          ..write('focusModeSync: $focusModeSync, ')
          ..write('scheduleEnabled: $scheduleEnabled, ')
          ..write('animationQuality: $animationQuality, ')
          ..write('nickname: $nickname, ')
          ..write('cloudSyncedEmail: $cloudSyncedEmail, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('screenAlwaysOn: $screenAlwaysOn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    theme,
    mapStyle,
    convertRate,
    dailyGoalMinutes,
    graceSeconds,
    lockScreenCountsAsDistraction,
    focusModeSync,
    scheduleEnabled,
    animationQuality,
    nickname,
    cloudSyncedEmail,
    lastSyncedAt,
    screenAlwaysOn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingsRow &&
          other.id == this.id &&
          other.theme == this.theme &&
          other.mapStyle == this.mapStyle &&
          other.convertRate == this.convertRate &&
          other.dailyGoalMinutes == this.dailyGoalMinutes &&
          other.graceSeconds == this.graceSeconds &&
          other.lockScreenCountsAsDistraction ==
              this.lockScreenCountsAsDistraction &&
          other.focusModeSync == this.focusModeSync &&
          other.scheduleEnabled == this.scheduleEnabled &&
          other.animationQuality == this.animationQuality &&
          other.nickname == this.nickname &&
          other.cloudSyncedEmail == this.cloudSyncedEmail &&
          other.lastSyncedAt == this.lastSyncedAt &&
          other.screenAlwaysOn == this.screenAlwaysOn);
}

class AppSettingsCompanion extends UpdateCompanion<AppSettingsRow> {
  final Value<int> id;
  final Value<String> theme;
  final Value<String> mapStyle;
  final Value<int> convertRate;
  final Value<int> dailyGoalMinutes;
  final Value<int> graceSeconds;
  final Value<bool> lockScreenCountsAsDistraction;
  final Value<bool> focusModeSync;
  final Value<bool> scheduleEnabled;
  final Value<String> animationQuality;
  final Value<String> nickname;
  final Value<String?> cloudSyncedEmail;
  final Value<String?> lastSyncedAt;
  final Value<bool> screenAlwaysOn;
  const AppSettingsCompanion({
    this.id = const Value.absent(),
    this.theme = const Value.absent(),
    this.mapStyle = const Value.absent(),
    this.convertRate = const Value.absent(),
    this.dailyGoalMinutes = const Value.absent(),
    this.graceSeconds = const Value.absent(),
    this.lockScreenCountsAsDistraction = const Value.absent(),
    this.focusModeSync = const Value.absent(),
    this.scheduleEnabled = const Value.absent(),
    this.animationQuality = const Value.absent(),
    this.nickname = const Value.absent(),
    this.cloudSyncedEmail = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.screenAlwaysOn = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    this.id = const Value.absent(),
    this.theme = const Value.absent(),
    this.mapStyle = const Value.absent(),
    this.convertRate = const Value.absent(),
    this.dailyGoalMinutes = const Value.absent(),
    this.graceSeconds = const Value.absent(),
    this.lockScreenCountsAsDistraction = const Value.absent(),
    this.focusModeSync = const Value.absent(),
    this.scheduleEnabled = const Value.absent(),
    this.animationQuality = const Value.absent(),
    this.nickname = const Value.absent(),
    this.cloudSyncedEmail = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.screenAlwaysOn = const Value.absent(),
  });
  static Insertable<AppSettingsRow> custom({
    Expression<int>? id,
    Expression<String>? theme,
    Expression<String>? mapStyle,
    Expression<int>? convertRate,
    Expression<int>? dailyGoalMinutes,
    Expression<int>? graceSeconds,
    Expression<bool>? lockScreenCountsAsDistraction,
    Expression<bool>? focusModeSync,
    Expression<bool>? scheduleEnabled,
    Expression<String>? animationQuality,
    Expression<String>? nickname,
    Expression<String>? cloudSyncedEmail,
    Expression<String>? lastSyncedAt,
    Expression<bool>? screenAlwaysOn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (theme != null) 'theme': theme,
      if (mapStyle != null) 'map_style': mapStyle,
      if (convertRate != null) 'convert_rate': convertRate,
      if (dailyGoalMinutes != null) 'daily_goal_minutes': dailyGoalMinutes,
      if (graceSeconds != null) 'grace_seconds': graceSeconds,
      if (lockScreenCountsAsDistraction != null)
        'lock_screen_counts_as_distraction': lockScreenCountsAsDistraction,
      if (focusModeSync != null) 'focus_mode_sync': focusModeSync,
      if (scheduleEnabled != null) 'schedule_enabled': scheduleEnabled,
      if (animationQuality != null) 'animation_quality': animationQuality,
      if (nickname != null) 'nickname': nickname,
      if (cloudSyncedEmail != null) 'cloud_synced_email': cloudSyncedEmail,
      if (lastSyncedAt != null) 'last_synced_at': lastSyncedAt,
      if (screenAlwaysOn != null) 'screen_always_on': screenAlwaysOn,
    });
  }

  AppSettingsCompanion copyWith({
    Value<int>? id,
    Value<String>? theme,
    Value<String>? mapStyle,
    Value<int>? convertRate,
    Value<int>? dailyGoalMinutes,
    Value<int>? graceSeconds,
    Value<bool>? lockScreenCountsAsDistraction,
    Value<bool>? focusModeSync,
    Value<bool>? scheduleEnabled,
    Value<String>? animationQuality,
    Value<String>? nickname,
    Value<String?>? cloudSyncedEmail,
    Value<String?>? lastSyncedAt,
    Value<bool>? screenAlwaysOn,
  }) {
    return AppSettingsCompanion(
      id: id ?? this.id,
      theme: theme ?? this.theme,
      mapStyle: mapStyle ?? this.mapStyle,
      convertRate: convertRate ?? this.convertRate,
      dailyGoalMinutes: dailyGoalMinutes ?? this.dailyGoalMinutes,
      graceSeconds: graceSeconds ?? this.graceSeconds,
      lockScreenCountsAsDistraction:
          lockScreenCountsAsDistraction ?? this.lockScreenCountsAsDistraction,
      focusModeSync: focusModeSync ?? this.focusModeSync,
      scheduleEnabled: scheduleEnabled ?? this.scheduleEnabled,
      animationQuality: animationQuality ?? this.animationQuality,
      nickname: nickname ?? this.nickname,
      cloudSyncedEmail: cloudSyncedEmail ?? this.cloudSyncedEmail,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      screenAlwaysOn: screenAlwaysOn ?? this.screenAlwaysOn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (theme.present) {
      map['theme'] = Variable<String>(theme.value);
    }
    if (mapStyle.present) {
      map['map_style'] = Variable<String>(mapStyle.value);
    }
    if (convertRate.present) {
      map['convert_rate'] = Variable<int>(convertRate.value);
    }
    if (dailyGoalMinutes.present) {
      map['daily_goal_minutes'] = Variable<int>(dailyGoalMinutes.value);
    }
    if (graceSeconds.present) {
      map['grace_seconds'] = Variable<int>(graceSeconds.value);
    }
    if (lockScreenCountsAsDistraction.present) {
      map['lock_screen_counts_as_distraction'] = Variable<bool>(
        lockScreenCountsAsDistraction.value,
      );
    }
    if (focusModeSync.present) {
      map['focus_mode_sync'] = Variable<bool>(focusModeSync.value);
    }
    if (scheduleEnabled.present) {
      map['schedule_enabled'] = Variable<bool>(scheduleEnabled.value);
    }
    if (animationQuality.present) {
      map['animation_quality'] = Variable<String>(animationQuality.value);
    }
    if (nickname.present) {
      map['nickname'] = Variable<String>(nickname.value);
    }
    if (cloudSyncedEmail.present) {
      map['cloud_synced_email'] = Variable<String>(cloudSyncedEmail.value);
    }
    if (lastSyncedAt.present) {
      map['last_synced_at'] = Variable<String>(lastSyncedAt.value);
    }
    if (screenAlwaysOn.present) {
      map['screen_always_on'] = Variable<bool>(screenAlwaysOn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('id: $id, ')
          ..write('theme: $theme, ')
          ..write('mapStyle: $mapStyle, ')
          ..write('convertRate: $convertRate, ')
          ..write('dailyGoalMinutes: $dailyGoalMinutes, ')
          ..write('graceSeconds: $graceSeconds, ')
          ..write(
            'lockScreenCountsAsDistraction: $lockScreenCountsAsDistraction, ',
          )
          ..write('focusModeSync: $focusModeSync, ')
          ..write('scheduleEnabled: $scheduleEnabled, ')
          ..write('animationQuality: $animationQuality, ')
          ..write('nickname: $nickname, ')
          ..write('cloudSyncedEmail: $cloudSyncedEmail, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('screenAlwaysOn: $screenAlwaysOn')
          ..write(')'))
        .toString();
  }
}

class $AppStateTable extends AppState
    with TableInfo<$AppStateTable, AppStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppStateTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _hasSeenOnboardingMeta = const VerificationMeta(
    'hasSeenOnboarding',
  );
  @override
  late final GeneratedColumn<bool> hasSeenOnboarding = GeneratedColumn<bool>(
    'has_seen_onboarding',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_seen_onboarding" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isProMeta = const VerificationMeta('isPro');
  @override
  late final GeneratedColumn<bool> isPro = GeneratedColumn<bool>(
    'is_pro',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_pro" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _streakDaysMeta = const VerificationMeta(
    'streakDays',
  );
  @override
  late final GeneratedColumn<int> streakDays = GeneratedColumn<int>(
    'streak_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastActiveDateMeta = const VerificationMeta(
    'lastActiveDate',
  );
  @override
  late final GeneratedColumn<String> lastActiveDate = GeneratedColumn<String>(
    'last_active_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _lastTagIdMeta = const VerificationMeta(
    'lastTagId',
  );
  @override
  late final GeneratedColumn<String> lastTagId = GeneratedColumn<String>(
    'last_tag_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('tag-work'),
  );
  static const VerificationMeta _lastTimerModeMeta = const VerificationMeta(
    'lastTimerMode',
  );
  @override
  late final GeneratedColumn<String> lastTimerMode = GeneratedColumn<String>(
    'last_timer_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('countdown'),
  );
  static const VerificationMeta _activeFocusSnapshotMeta =
      const VerificationMeta('activeFocusSnapshot');
  @override
  late final GeneratedColumn<String> activeFocusSnapshot =
      GeneratedColumn<String>(
        'active_focus_snapshot',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _planStartedJsonMeta = const VerificationMeta(
    'planStartedJson',
  );
  @override
  late final GeneratedColumn<String> planStartedJson = GeneratedColumn<String>(
    'plan_started_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    hasSeenOnboarding,
    isPro,
    streakDays,
    lastActiveDate,
    lastTagId,
    lastTimerMode,
    activeFocusSnapshot,
    planStartedJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_state';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppStateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('has_seen_onboarding')) {
      context.handle(
        _hasSeenOnboardingMeta,
        hasSeenOnboarding.isAcceptableOrUnknown(
          data['has_seen_onboarding']!,
          _hasSeenOnboardingMeta,
        ),
      );
    }
    if (data.containsKey('is_pro')) {
      context.handle(
        _isProMeta,
        isPro.isAcceptableOrUnknown(data['is_pro']!, _isProMeta),
      );
    }
    if (data.containsKey('streak_days')) {
      context.handle(
        _streakDaysMeta,
        streakDays.isAcceptableOrUnknown(data['streak_days']!, _streakDaysMeta),
      );
    }
    if (data.containsKey('last_active_date')) {
      context.handle(
        _lastActiveDateMeta,
        lastActiveDate.isAcceptableOrUnknown(
          data['last_active_date']!,
          _lastActiveDateMeta,
        ),
      );
    }
    if (data.containsKey('last_tag_id')) {
      context.handle(
        _lastTagIdMeta,
        lastTagId.isAcceptableOrUnknown(data['last_tag_id']!, _lastTagIdMeta),
      );
    }
    if (data.containsKey('last_timer_mode')) {
      context.handle(
        _lastTimerModeMeta,
        lastTimerMode.isAcceptableOrUnknown(
          data['last_timer_mode']!,
          _lastTimerModeMeta,
        ),
      );
    }
    if (data.containsKey('active_focus_snapshot')) {
      context.handle(
        _activeFocusSnapshotMeta,
        activeFocusSnapshot.isAcceptableOrUnknown(
          data['active_focus_snapshot']!,
          _activeFocusSnapshotMeta,
        ),
      );
    }
    if (data.containsKey('plan_started_json')) {
      context.handle(
        _planStartedJsonMeta,
        planStartedJson.isAcceptableOrUnknown(
          data['plan_started_json']!,
          _planStartedJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppStateRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      hasSeenOnboarding: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_seen_onboarding'],
      )!,
      isPro: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_pro'],
      )!,
      streakDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}streak_days'],
      )!,
      lastActiveDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_active_date'],
      )!,
      lastTagId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_tag_id'],
      )!,
      lastTimerMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_timer_mode'],
      )!,
      activeFocusSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}active_focus_snapshot'],
      ),
      planStartedJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_started_json'],
      )!,
    );
  }

  @override
  $AppStateTable createAlias(String alias) {
    return $AppStateTable(attachedDatabase, alias);
  }
}

class AppStateRow extends DataClass implements Insertable<AppStateRow> {
  final int id;
  final bool hasSeenOnboarding;
  final bool isPro;
  final int streakDays;
  final String lastActiveDate;
  final String lastTagId;
  final String lastTimerMode;

  /// JSON 化的 `ActiveFocusSnapshot`。
  final String? activeFocusSnapshot;

  /// JSON：课表条目「当天已出发」记录（`blockId -> yyyy-MM-dd`），提醒抑制用。
  final String planStartedJson;
  const AppStateRow({
    required this.id,
    required this.hasSeenOnboarding,
    required this.isPro,
    required this.streakDays,
    required this.lastActiveDate,
    required this.lastTagId,
    required this.lastTimerMode,
    this.activeFocusSnapshot,
    required this.planStartedJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['has_seen_onboarding'] = Variable<bool>(hasSeenOnboarding);
    map['is_pro'] = Variable<bool>(isPro);
    map['streak_days'] = Variable<int>(streakDays);
    map['last_active_date'] = Variable<String>(lastActiveDate);
    map['last_tag_id'] = Variable<String>(lastTagId);
    map['last_timer_mode'] = Variable<String>(lastTimerMode);
    if (!nullToAbsent || activeFocusSnapshot != null) {
      map['active_focus_snapshot'] = Variable<String>(activeFocusSnapshot);
    }
    map['plan_started_json'] = Variable<String>(planStartedJson);
    return map;
  }

  AppStateCompanion toCompanion(bool nullToAbsent) {
    return AppStateCompanion(
      id: Value(id),
      hasSeenOnboarding: Value(hasSeenOnboarding),
      isPro: Value(isPro),
      streakDays: Value(streakDays),
      lastActiveDate: Value(lastActiveDate),
      lastTagId: Value(lastTagId),
      lastTimerMode: Value(lastTimerMode),
      activeFocusSnapshot: activeFocusSnapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(activeFocusSnapshot),
      planStartedJson: Value(planStartedJson),
    );
  }

  factory AppStateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppStateRow(
      id: serializer.fromJson<int>(json['id']),
      hasSeenOnboarding: serializer.fromJson<bool>(json['hasSeenOnboarding']),
      isPro: serializer.fromJson<bool>(json['isPro']),
      streakDays: serializer.fromJson<int>(json['streakDays']),
      lastActiveDate: serializer.fromJson<String>(json['lastActiveDate']),
      lastTagId: serializer.fromJson<String>(json['lastTagId']),
      lastTimerMode: serializer.fromJson<String>(json['lastTimerMode']),
      activeFocusSnapshot: serializer.fromJson<String?>(
        json['activeFocusSnapshot'],
      ),
      planStartedJson: serializer.fromJson<String>(json['planStartedJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'hasSeenOnboarding': serializer.toJson<bool>(hasSeenOnboarding),
      'isPro': serializer.toJson<bool>(isPro),
      'streakDays': serializer.toJson<int>(streakDays),
      'lastActiveDate': serializer.toJson<String>(lastActiveDate),
      'lastTagId': serializer.toJson<String>(lastTagId),
      'lastTimerMode': serializer.toJson<String>(lastTimerMode),
      'activeFocusSnapshot': serializer.toJson<String?>(activeFocusSnapshot),
      'planStartedJson': serializer.toJson<String>(planStartedJson),
    };
  }

  AppStateRow copyWith({
    int? id,
    bool? hasSeenOnboarding,
    bool? isPro,
    int? streakDays,
    String? lastActiveDate,
    String? lastTagId,
    String? lastTimerMode,
    Value<String?> activeFocusSnapshot = const Value.absent(),
    String? planStartedJson,
  }) => AppStateRow(
    id: id ?? this.id,
    hasSeenOnboarding: hasSeenOnboarding ?? this.hasSeenOnboarding,
    isPro: isPro ?? this.isPro,
    streakDays: streakDays ?? this.streakDays,
    lastActiveDate: lastActiveDate ?? this.lastActiveDate,
    lastTagId: lastTagId ?? this.lastTagId,
    lastTimerMode: lastTimerMode ?? this.lastTimerMode,
    activeFocusSnapshot: activeFocusSnapshot.present
        ? activeFocusSnapshot.value
        : this.activeFocusSnapshot,
    planStartedJson: planStartedJson ?? this.planStartedJson,
  );
  AppStateRow copyWithCompanion(AppStateCompanion data) {
    return AppStateRow(
      id: data.id.present ? data.id.value : this.id,
      hasSeenOnboarding: data.hasSeenOnboarding.present
          ? data.hasSeenOnboarding.value
          : this.hasSeenOnboarding,
      isPro: data.isPro.present ? data.isPro.value : this.isPro,
      streakDays: data.streakDays.present
          ? data.streakDays.value
          : this.streakDays,
      lastActiveDate: data.lastActiveDate.present
          ? data.lastActiveDate.value
          : this.lastActiveDate,
      lastTagId: data.lastTagId.present ? data.lastTagId.value : this.lastTagId,
      lastTimerMode: data.lastTimerMode.present
          ? data.lastTimerMode.value
          : this.lastTimerMode,
      activeFocusSnapshot: data.activeFocusSnapshot.present
          ? data.activeFocusSnapshot.value
          : this.activeFocusSnapshot,
      planStartedJson: data.planStartedJson.present
          ? data.planStartedJson.value
          : this.planStartedJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppStateRow(')
          ..write('id: $id, ')
          ..write('hasSeenOnboarding: $hasSeenOnboarding, ')
          ..write('isPro: $isPro, ')
          ..write('streakDays: $streakDays, ')
          ..write('lastActiveDate: $lastActiveDate, ')
          ..write('lastTagId: $lastTagId, ')
          ..write('lastTimerMode: $lastTimerMode, ')
          ..write('activeFocusSnapshot: $activeFocusSnapshot, ')
          ..write('planStartedJson: $planStartedJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    hasSeenOnboarding,
    isPro,
    streakDays,
    lastActiveDate,
    lastTagId,
    lastTimerMode,
    activeFocusSnapshot,
    planStartedJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppStateRow &&
          other.id == this.id &&
          other.hasSeenOnboarding == this.hasSeenOnboarding &&
          other.isPro == this.isPro &&
          other.streakDays == this.streakDays &&
          other.lastActiveDate == this.lastActiveDate &&
          other.lastTagId == this.lastTagId &&
          other.lastTimerMode == this.lastTimerMode &&
          other.activeFocusSnapshot == this.activeFocusSnapshot &&
          other.planStartedJson == this.planStartedJson);
}

class AppStateCompanion extends UpdateCompanion<AppStateRow> {
  final Value<int> id;
  final Value<bool> hasSeenOnboarding;
  final Value<bool> isPro;
  final Value<int> streakDays;
  final Value<String> lastActiveDate;
  final Value<String> lastTagId;
  final Value<String> lastTimerMode;
  final Value<String?> activeFocusSnapshot;
  final Value<String> planStartedJson;
  const AppStateCompanion({
    this.id = const Value.absent(),
    this.hasSeenOnboarding = const Value.absent(),
    this.isPro = const Value.absent(),
    this.streakDays = const Value.absent(),
    this.lastActiveDate = const Value.absent(),
    this.lastTagId = const Value.absent(),
    this.lastTimerMode = const Value.absent(),
    this.activeFocusSnapshot = const Value.absent(),
    this.planStartedJson = const Value.absent(),
  });
  AppStateCompanion.insert({
    this.id = const Value.absent(),
    this.hasSeenOnboarding = const Value.absent(),
    this.isPro = const Value.absent(),
    this.streakDays = const Value.absent(),
    this.lastActiveDate = const Value.absent(),
    this.lastTagId = const Value.absent(),
    this.lastTimerMode = const Value.absent(),
    this.activeFocusSnapshot = const Value.absent(),
    this.planStartedJson = const Value.absent(),
  });
  static Insertable<AppStateRow> custom({
    Expression<int>? id,
    Expression<bool>? hasSeenOnboarding,
    Expression<bool>? isPro,
    Expression<int>? streakDays,
    Expression<String>? lastActiveDate,
    Expression<String>? lastTagId,
    Expression<String>? lastTimerMode,
    Expression<String>? activeFocusSnapshot,
    Expression<String>? planStartedJson,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (hasSeenOnboarding != null) 'has_seen_onboarding': hasSeenOnboarding,
      if (isPro != null) 'is_pro': isPro,
      if (streakDays != null) 'streak_days': streakDays,
      if (lastActiveDate != null) 'last_active_date': lastActiveDate,
      if (lastTagId != null) 'last_tag_id': lastTagId,
      if (lastTimerMode != null) 'last_timer_mode': lastTimerMode,
      if (activeFocusSnapshot != null)
        'active_focus_snapshot': activeFocusSnapshot,
      if (planStartedJson != null) 'plan_started_json': planStartedJson,
    });
  }

  AppStateCompanion copyWith({
    Value<int>? id,
    Value<bool>? hasSeenOnboarding,
    Value<bool>? isPro,
    Value<int>? streakDays,
    Value<String>? lastActiveDate,
    Value<String>? lastTagId,
    Value<String>? lastTimerMode,
    Value<String?>? activeFocusSnapshot,
    Value<String>? planStartedJson,
  }) {
    return AppStateCompanion(
      id: id ?? this.id,
      hasSeenOnboarding: hasSeenOnboarding ?? this.hasSeenOnboarding,
      isPro: isPro ?? this.isPro,
      streakDays: streakDays ?? this.streakDays,
      lastActiveDate: lastActiveDate ?? this.lastActiveDate,
      lastTagId: lastTagId ?? this.lastTagId,
      lastTimerMode: lastTimerMode ?? this.lastTimerMode,
      activeFocusSnapshot: activeFocusSnapshot ?? this.activeFocusSnapshot,
      planStartedJson: planStartedJson ?? this.planStartedJson,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (hasSeenOnboarding.present) {
      map['has_seen_onboarding'] = Variable<bool>(hasSeenOnboarding.value);
    }
    if (isPro.present) {
      map['is_pro'] = Variable<bool>(isPro.value);
    }
    if (streakDays.present) {
      map['streak_days'] = Variable<int>(streakDays.value);
    }
    if (lastActiveDate.present) {
      map['last_active_date'] = Variable<String>(lastActiveDate.value);
    }
    if (lastTagId.present) {
      map['last_tag_id'] = Variable<String>(lastTagId.value);
    }
    if (lastTimerMode.present) {
      map['last_timer_mode'] = Variable<String>(lastTimerMode.value);
    }
    if (activeFocusSnapshot.present) {
      map['active_focus_snapshot'] = Variable<String>(
        activeFocusSnapshot.value,
      );
    }
    if (planStartedJson.present) {
      map['plan_started_json'] = Variable<String>(planStartedJson.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppStateCompanion(')
          ..write('id: $id, ')
          ..write('hasSeenOnboarding: $hasSeenOnboarding, ')
          ..write('isPro: $isPro, ')
          ..write('streakDays: $streakDays, ')
          ..write('lastActiveDate: $lastActiveDate, ')
          ..write('lastTagId: $lastTagId, ')
          ..write('lastTimerMode: $lastTimerMode, ')
          ..write('activeFocusSnapshot: $activeFocusSnapshot, ')
          ..write('planStartedJson: $planStartedJson')
          ..write(')'))
        .toString();
  }
}

class $CozyProfilesTable extends CozyProfiles
    with TableInfo<$CozyProfilesTable, CozyProfileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CozyProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _coinsMeta = const VerificationMeta('coins');
  @override
  late final GeneratedColumn<int> coins = GeneratedColumn<int>(
    'coins',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(2400),
  );
  static const VerificationMeta _hatIdMeta = const VerificationMeta('hatId');
  @override
  late final GeneratedColumn<String> hatId = GeneratedColumn<String>(
    'hat_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('none'),
  );
  static const VerificationMeta _hairIdMeta = const VerificationMeta('hairId');
  @override
  late final GeneratedColumn<String> hairId = GeneratedColumn<String>(
    'hair_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('bob_brown'),
  );
  static const VerificationMeta _topColorIdMeta = const VerificationMeta(
    'topColorId',
  );
  @override
  late final GeneratedColumn<String> topColorId = GeneratedColumn<String>(
    'top_color_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('coral'),
  );
  static const VerificationMeta _bottomColorIdMeta = const VerificationMeta(
    'bottomColorId',
  );
  @override
  late final GeneratedColumn<String> bottomColorId = GeneratedColumn<String>(
    'bottom_color_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('denim'),
  );
  static const VerificationMeta _unopenedChestsMeta = const VerificationMeta(
    'unopenedChests',
  );
  @override
  late final GeneratedColumn<int> unopenedChests = GeneratedColumn<int>(
    'unopened_chests',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(3),
  );
  static const VerificationMeta _lastDailyBonusDateMeta =
      const VerificationMeta('lastDailyBonusDate');
  @override
  late final GeneratedColumn<String> lastDailyBonusDate =
      GeneratedColumn<String>(
        'last_daily_bonus_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _seedVersionMeta = const VerificationMeta(
    'seedVersion',
  );
  @override
  late final GeneratedColumn<int> seedVersion = GeneratedColumn<int>(
    'seed_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    coins,
    hatId,
    hairId,
    topColorId,
    bottomColorId,
    unopenedChests,
    lastDailyBonusDate,
    seedVersion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cozy_profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<CozyProfileRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('coins')) {
      context.handle(
        _coinsMeta,
        coins.isAcceptableOrUnknown(data['coins']!, _coinsMeta),
      );
    }
    if (data.containsKey('hat_id')) {
      context.handle(
        _hatIdMeta,
        hatId.isAcceptableOrUnknown(data['hat_id']!, _hatIdMeta),
      );
    }
    if (data.containsKey('hair_id')) {
      context.handle(
        _hairIdMeta,
        hairId.isAcceptableOrUnknown(data['hair_id']!, _hairIdMeta),
      );
    }
    if (data.containsKey('top_color_id')) {
      context.handle(
        _topColorIdMeta,
        topColorId.isAcceptableOrUnknown(
          data['top_color_id']!,
          _topColorIdMeta,
        ),
      );
    }
    if (data.containsKey('bottom_color_id')) {
      context.handle(
        _bottomColorIdMeta,
        bottomColorId.isAcceptableOrUnknown(
          data['bottom_color_id']!,
          _bottomColorIdMeta,
        ),
      );
    }
    if (data.containsKey('unopened_chests')) {
      context.handle(
        _unopenedChestsMeta,
        unopenedChests.isAcceptableOrUnknown(
          data['unopened_chests']!,
          _unopenedChestsMeta,
        ),
      );
    }
    if (data.containsKey('last_daily_bonus_date')) {
      context.handle(
        _lastDailyBonusDateMeta,
        lastDailyBonusDate.isAcceptableOrUnknown(
          data['last_daily_bonus_date']!,
          _lastDailyBonusDateMeta,
        ),
      );
    }
    if (data.containsKey('seed_version')) {
      context.handle(
        _seedVersionMeta,
        seedVersion.isAcceptableOrUnknown(
          data['seed_version']!,
          _seedVersionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CozyProfileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CozyProfileRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      coins: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}coins'],
      )!,
      hatId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hat_id'],
      )!,
      hairId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hair_id'],
      )!,
      topColorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}top_color_id'],
      )!,
      bottomColorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bottom_color_id'],
      )!,
      unopenedChests: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unopened_chests'],
      )!,
      lastDailyBonusDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_daily_bonus_date'],
      ),
      seedVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seed_version'],
      )!,
    );
  }

  @override
  $CozyProfilesTable createAlias(String alias) {
    return $CozyProfilesTable(attachedDatabase, alias);
  }
}

class CozyProfileRow extends DataClass implements Insertable<CozyProfileRow> {
  final int id;
  final int coins;
  final String hatId;
  final String hairId;
  final String topColorId;
  final String bottomColorId;
  final int unopenedChests;
  final String? lastDailyBonusDate;
  final int seedVersion;
  const CozyProfileRow({
    required this.id,
    required this.coins,
    required this.hatId,
    required this.hairId,
    required this.topColorId,
    required this.bottomColorId,
    required this.unopenedChests,
    this.lastDailyBonusDate,
    required this.seedVersion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['coins'] = Variable<int>(coins);
    map['hat_id'] = Variable<String>(hatId);
    map['hair_id'] = Variable<String>(hairId);
    map['top_color_id'] = Variable<String>(topColorId);
    map['bottom_color_id'] = Variable<String>(bottomColorId);
    map['unopened_chests'] = Variable<int>(unopenedChests);
    if (!nullToAbsent || lastDailyBonusDate != null) {
      map['last_daily_bonus_date'] = Variable<String>(lastDailyBonusDate);
    }
    map['seed_version'] = Variable<int>(seedVersion);
    return map;
  }

  CozyProfilesCompanion toCompanion(bool nullToAbsent) {
    return CozyProfilesCompanion(
      id: Value(id),
      coins: Value(coins),
      hatId: Value(hatId),
      hairId: Value(hairId),
      topColorId: Value(topColorId),
      bottomColorId: Value(bottomColorId),
      unopenedChests: Value(unopenedChests),
      lastDailyBonusDate: lastDailyBonusDate == null && nullToAbsent
          ? const Value.absent()
          : Value(lastDailyBonusDate),
      seedVersion: Value(seedVersion),
    );
  }

  factory CozyProfileRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CozyProfileRow(
      id: serializer.fromJson<int>(json['id']),
      coins: serializer.fromJson<int>(json['coins']),
      hatId: serializer.fromJson<String>(json['hatId']),
      hairId: serializer.fromJson<String>(json['hairId']),
      topColorId: serializer.fromJson<String>(json['topColorId']),
      bottomColorId: serializer.fromJson<String>(json['bottomColorId']),
      unopenedChests: serializer.fromJson<int>(json['unopenedChests']),
      lastDailyBonusDate: serializer.fromJson<String?>(
        json['lastDailyBonusDate'],
      ),
      seedVersion: serializer.fromJson<int>(json['seedVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'coins': serializer.toJson<int>(coins),
      'hatId': serializer.toJson<String>(hatId),
      'hairId': serializer.toJson<String>(hairId),
      'topColorId': serializer.toJson<String>(topColorId),
      'bottomColorId': serializer.toJson<String>(bottomColorId),
      'unopenedChests': serializer.toJson<int>(unopenedChests),
      'lastDailyBonusDate': serializer.toJson<String?>(lastDailyBonusDate),
      'seedVersion': serializer.toJson<int>(seedVersion),
    };
  }

  CozyProfileRow copyWith({
    int? id,
    int? coins,
    String? hatId,
    String? hairId,
    String? topColorId,
    String? bottomColorId,
    int? unopenedChests,
    Value<String?> lastDailyBonusDate = const Value.absent(),
    int? seedVersion,
  }) => CozyProfileRow(
    id: id ?? this.id,
    coins: coins ?? this.coins,
    hatId: hatId ?? this.hatId,
    hairId: hairId ?? this.hairId,
    topColorId: topColorId ?? this.topColorId,
    bottomColorId: bottomColorId ?? this.bottomColorId,
    unopenedChests: unopenedChests ?? this.unopenedChests,
    lastDailyBonusDate: lastDailyBonusDate.present
        ? lastDailyBonusDate.value
        : this.lastDailyBonusDate,
    seedVersion: seedVersion ?? this.seedVersion,
  );
  CozyProfileRow copyWithCompanion(CozyProfilesCompanion data) {
    return CozyProfileRow(
      id: data.id.present ? data.id.value : this.id,
      coins: data.coins.present ? data.coins.value : this.coins,
      hatId: data.hatId.present ? data.hatId.value : this.hatId,
      hairId: data.hairId.present ? data.hairId.value : this.hairId,
      topColorId: data.topColorId.present
          ? data.topColorId.value
          : this.topColorId,
      bottomColorId: data.bottomColorId.present
          ? data.bottomColorId.value
          : this.bottomColorId,
      unopenedChests: data.unopenedChests.present
          ? data.unopenedChests.value
          : this.unopenedChests,
      lastDailyBonusDate: data.lastDailyBonusDate.present
          ? data.lastDailyBonusDate.value
          : this.lastDailyBonusDate,
      seedVersion: data.seedVersion.present
          ? data.seedVersion.value
          : this.seedVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CozyProfileRow(')
          ..write('id: $id, ')
          ..write('coins: $coins, ')
          ..write('hatId: $hatId, ')
          ..write('hairId: $hairId, ')
          ..write('topColorId: $topColorId, ')
          ..write('bottomColorId: $bottomColorId, ')
          ..write('unopenedChests: $unopenedChests, ')
          ..write('lastDailyBonusDate: $lastDailyBonusDate, ')
          ..write('seedVersion: $seedVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    coins,
    hatId,
    hairId,
    topColorId,
    bottomColorId,
    unopenedChests,
    lastDailyBonusDate,
    seedVersion,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CozyProfileRow &&
          other.id == this.id &&
          other.coins == this.coins &&
          other.hatId == this.hatId &&
          other.hairId == this.hairId &&
          other.topColorId == this.topColorId &&
          other.bottomColorId == this.bottomColorId &&
          other.unopenedChests == this.unopenedChests &&
          other.lastDailyBonusDate == this.lastDailyBonusDate &&
          other.seedVersion == this.seedVersion);
}

class CozyProfilesCompanion extends UpdateCompanion<CozyProfileRow> {
  final Value<int> id;
  final Value<int> coins;
  final Value<String> hatId;
  final Value<String> hairId;
  final Value<String> topColorId;
  final Value<String> bottomColorId;
  final Value<int> unopenedChests;
  final Value<String?> lastDailyBonusDate;
  final Value<int> seedVersion;
  const CozyProfilesCompanion({
    this.id = const Value.absent(),
    this.coins = const Value.absent(),
    this.hatId = const Value.absent(),
    this.hairId = const Value.absent(),
    this.topColorId = const Value.absent(),
    this.bottomColorId = const Value.absent(),
    this.unopenedChests = const Value.absent(),
    this.lastDailyBonusDate = const Value.absent(),
    this.seedVersion = const Value.absent(),
  });
  CozyProfilesCompanion.insert({
    this.id = const Value.absent(),
    this.coins = const Value.absent(),
    this.hatId = const Value.absent(),
    this.hairId = const Value.absent(),
    this.topColorId = const Value.absent(),
    this.bottomColorId = const Value.absent(),
    this.unopenedChests = const Value.absent(),
    this.lastDailyBonusDate = const Value.absent(),
    this.seedVersion = const Value.absent(),
  });
  static Insertable<CozyProfileRow> custom({
    Expression<int>? id,
    Expression<int>? coins,
    Expression<String>? hatId,
    Expression<String>? hairId,
    Expression<String>? topColorId,
    Expression<String>? bottomColorId,
    Expression<int>? unopenedChests,
    Expression<String>? lastDailyBonusDate,
    Expression<int>? seedVersion,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (coins != null) 'coins': coins,
      if (hatId != null) 'hat_id': hatId,
      if (hairId != null) 'hair_id': hairId,
      if (topColorId != null) 'top_color_id': topColorId,
      if (bottomColorId != null) 'bottom_color_id': bottomColorId,
      if (unopenedChests != null) 'unopened_chests': unopenedChests,
      if (lastDailyBonusDate != null)
        'last_daily_bonus_date': lastDailyBonusDate,
      if (seedVersion != null) 'seed_version': seedVersion,
    });
  }

  CozyProfilesCompanion copyWith({
    Value<int>? id,
    Value<int>? coins,
    Value<String>? hatId,
    Value<String>? hairId,
    Value<String>? topColorId,
    Value<String>? bottomColorId,
    Value<int>? unopenedChests,
    Value<String?>? lastDailyBonusDate,
    Value<int>? seedVersion,
  }) {
    return CozyProfilesCompanion(
      id: id ?? this.id,
      coins: coins ?? this.coins,
      hatId: hatId ?? this.hatId,
      hairId: hairId ?? this.hairId,
      topColorId: topColorId ?? this.topColorId,
      bottomColorId: bottomColorId ?? this.bottomColorId,
      unopenedChests: unopenedChests ?? this.unopenedChests,
      lastDailyBonusDate: lastDailyBonusDate ?? this.lastDailyBonusDate,
      seedVersion: seedVersion ?? this.seedVersion,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (coins.present) {
      map['coins'] = Variable<int>(coins.value);
    }
    if (hatId.present) {
      map['hat_id'] = Variable<String>(hatId.value);
    }
    if (hairId.present) {
      map['hair_id'] = Variable<String>(hairId.value);
    }
    if (topColorId.present) {
      map['top_color_id'] = Variable<String>(topColorId.value);
    }
    if (bottomColorId.present) {
      map['bottom_color_id'] = Variable<String>(bottomColorId.value);
    }
    if (unopenedChests.present) {
      map['unopened_chests'] = Variable<int>(unopenedChests.value);
    }
    if (lastDailyBonusDate.present) {
      map['last_daily_bonus_date'] = Variable<String>(lastDailyBonusDate.value);
    }
    if (seedVersion.present) {
      map['seed_version'] = Variable<int>(seedVersion.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CozyProfilesCompanion(')
          ..write('id: $id, ')
          ..write('coins: $coins, ')
          ..write('hatId: $hatId, ')
          ..write('hairId: $hairId, ')
          ..write('topColorId: $topColorId, ')
          ..write('bottomColorId: $bottomColorId, ')
          ..write('unopenedChests: $unopenedChests, ')
          ..write('lastDailyBonusDate: $lastDailyBonusDate, ')
          ..write('seedVersion: $seedVersion')
          ..write(')'))
        .toString();
  }
}

class $CozyFurnitureTable extends CozyFurniture
    with TableInfo<$CozyFurnitureTable, CozyFurnitureRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CozyFurnitureTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gxMeta = const VerificationMeta('gx');
  @override
  late final GeneratedColumn<int> gx = GeneratedColumn<int>(
    'gx',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gyMeta = const VerificationMeta('gy');
  @override
  late final GeneratedColumn<int> gy = GeneratedColumn<int>(
    'gy',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _orientationMeta = const VerificationMeta(
    'orientation',
  );
  @override
  late final GeneratedColumn<int> orientation = GeneratedColumn<int>(
    'orientation',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    type,
    gx,
    gy,
    orientation,
    isActive,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cozy_furniture';
  @override
  VerificationContext validateIntegrity(
    Insertable<CozyFurnitureRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('gx')) {
      context.handle(_gxMeta, gx.isAcceptableOrUnknown(data['gx']!, _gxMeta));
    } else if (isInserting) {
      context.missing(_gxMeta);
    }
    if (data.containsKey('gy')) {
      context.handle(_gyMeta, gy.isAcceptableOrUnknown(data['gy']!, _gyMeta));
    } else if (isInserting) {
      context.missing(_gyMeta);
    }
    if (data.containsKey('orientation')) {
      context.handle(
        _orientationMeta,
        orientation.isAcceptableOrUnknown(
          data['orientation']!,
          _orientationMeta,
        ),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CozyFurnitureRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CozyFurnitureRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      gx: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}gx'],
      )!,
      gy: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}gy'],
      )!,
      orientation: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}orientation'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
    );
  }

  @override
  $CozyFurnitureTable createAlias(String alias) {
    return $CozyFurnitureTable(attachedDatabase, alias);
  }
}

class CozyFurnitureRow extends DataClass
    implements Insertable<CozyFurnitureRow> {
  final String id;
  final String type;
  final int gx;
  final int gy;
  final int orientation;
  final bool isActive;
  const CozyFurnitureRow({
    required this.id,
    required this.type,
    required this.gx,
    required this.gy,
    required this.orientation,
    required this.isActive,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['type'] = Variable<String>(type);
    map['gx'] = Variable<int>(gx);
    map['gy'] = Variable<int>(gy);
    map['orientation'] = Variable<int>(orientation);
    map['is_active'] = Variable<bool>(isActive);
    return map;
  }

  CozyFurnitureCompanion toCompanion(bool nullToAbsent) {
    return CozyFurnitureCompanion(
      id: Value(id),
      type: Value(type),
      gx: Value(gx),
      gy: Value(gy),
      orientation: Value(orientation),
      isActive: Value(isActive),
    );
  }

  factory CozyFurnitureRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CozyFurnitureRow(
      id: serializer.fromJson<String>(json['id']),
      type: serializer.fromJson<String>(json['type']),
      gx: serializer.fromJson<int>(json['gx']),
      gy: serializer.fromJson<int>(json['gy']),
      orientation: serializer.fromJson<int>(json['orientation']),
      isActive: serializer.fromJson<bool>(json['isActive']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'type': serializer.toJson<String>(type),
      'gx': serializer.toJson<int>(gx),
      'gy': serializer.toJson<int>(gy),
      'orientation': serializer.toJson<int>(orientation),
      'isActive': serializer.toJson<bool>(isActive),
    };
  }

  CozyFurnitureRow copyWith({
    String? id,
    String? type,
    int? gx,
    int? gy,
    int? orientation,
    bool? isActive,
  }) => CozyFurnitureRow(
    id: id ?? this.id,
    type: type ?? this.type,
    gx: gx ?? this.gx,
    gy: gy ?? this.gy,
    orientation: orientation ?? this.orientation,
    isActive: isActive ?? this.isActive,
  );
  CozyFurnitureRow copyWithCompanion(CozyFurnitureCompanion data) {
    return CozyFurnitureRow(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      gx: data.gx.present ? data.gx.value : this.gx,
      gy: data.gy.present ? data.gy.value : this.gy,
      orientation: data.orientation.present
          ? data.orientation.value
          : this.orientation,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CozyFurnitureRow(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('gx: $gx, ')
          ..write('gy: $gy, ')
          ..write('orientation: $orientation, ')
          ..write('isActive: $isActive')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, type, gx, gy, orientation, isActive);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CozyFurnitureRow &&
          other.id == this.id &&
          other.type == this.type &&
          other.gx == this.gx &&
          other.gy == this.gy &&
          other.orientation == this.orientation &&
          other.isActive == this.isActive);
}

class CozyFurnitureCompanion extends UpdateCompanion<CozyFurnitureRow> {
  final Value<String> id;
  final Value<String> type;
  final Value<int> gx;
  final Value<int> gy;
  final Value<int> orientation;
  final Value<bool> isActive;
  final Value<int> rowid;
  const CozyFurnitureCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.gx = const Value.absent(),
    this.gy = const Value.absent(),
    this.orientation = const Value.absent(),
    this.isActive = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CozyFurnitureCompanion.insert({
    required String id,
    required String type,
    required int gx,
    required int gy,
    this.orientation = const Value.absent(),
    this.isActive = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       type = Value(type),
       gx = Value(gx),
       gy = Value(gy);
  static Insertable<CozyFurnitureRow> custom({
    Expression<String>? id,
    Expression<String>? type,
    Expression<int>? gx,
    Expression<int>? gy,
    Expression<int>? orientation,
    Expression<bool>? isActive,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (gx != null) 'gx': gx,
      if (gy != null) 'gy': gy,
      if (orientation != null) 'orientation': orientation,
      if (isActive != null) 'is_active': isActive,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CozyFurnitureCompanion copyWith({
    Value<String>? id,
    Value<String>? type,
    Value<int>? gx,
    Value<int>? gy,
    Value<int>? orientation,
    Value<bool>? isActive,
    Value<int>? rowid,
  }) {
    return CozyFurnitureCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      gx: gx ?? this.gx,
      gy: gy ?? this.gy,
      orientation: orientation ?? this.orientation,
      isActive: isActive ?? this.isActive,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (gx.present) {
      map['gx'] = Variable<int>(gx.value);
    }
    if (gy.present) {
      map['gy'] = Variable<int>(gy.value);
    }
    if (orientation.present) {
      map['orientation'] = Variable<int>(orientation.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CozyFurnitureCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('gx: $gx, ')
          ..write('gy: $gy, ')
          ..write('orientation: $orientation, ')
          ..write('isActive: $isActive, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CozyUnlockedCollectiblesTable extends CozyUnlockedCollectibles
    with TableInfo<$CozyUnlockedCollectiblesTable, CozyUnlockedCollectibleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CozyUnlockedCollectiblesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _collectibleIdMeta = const VerificationMeta(
    'collectibleId',
  );
  @override
  late final GeneratedColumn<String> collectibleId = GeneratedColumn<String>(
    'collectible_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [collectibleId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cozy_unlocked_collectibles';
  @override
  VerificationContext validateIntegrity(
    Insertable<CozyUnlockedCollectibleRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('collectible_id')) {
      context.handle(
        _collectibleIdMeta,
        collectibleId.isAcceptableOrUnknown(
          data['collectible_id']!,
          _collectibleIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_collectibleIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {collectibleId};
  @override
  CozyUnlockedCollectibleRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CozyUnlockedCollectibleRow(
      collectibleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}collectible_id'],
      )!,
    );
  }

  @override
  $CozyUnlockedCollectiblesTable createAlias(String alias) {
    return $CozyUnlockedCollectiblesTable(attachedDatabase, alias);
  }
}

class CozyUnlockedCollectibleRow extends DataClass
    implements Insertable<CozyUnlockedCollectibleRow> {
  final String collectibleId;
  const CozyUnlockedCollectibleRow({required this.collectibleId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['collectible_id'] = Variable<String>(collectibleId);
    return map;
  }

  CozyUnlockedCollectiblesCompanion toCompanion(bool nullToAbsent) {
    return CozyUnlockedCollectiblesCompanion(
      collectibleId: Value(collectibleId),
    );
  }

  factory CozyUnlockedCollectibleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CozyUnlockedCollectibleRow(
      collectibleId: serializer.fromJson<String>(json['collectibleId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'collectibleId': serializer.toJson<String>(collectibleId),
    };
  }

  CozyUnlockedCollectibleRow copyWith({String? collectibleId}) =>
      CozyUnlockedCollectibleRow(
        collectibleId: collectibleId ?? this.collectibleId,
      );
  CozyUnlockedCollectibleRow copyWithCompanion(
    CozyUnlockedCollectiblesCompanion data,
  ) {
    return CozyUnlockedCollectibleRow(
      collectibleId: data.collectibleId.present
          ? data.collectibleId.value
          : this.collectibleId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CozyUnlockedCollectibleRow(')
          ..write('collectibleId: $collectibleId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => collectibleId.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CozyUnlockedCollectibleRow &&
          other.collectibleId == this.collectibleId);
}

class CozyUnlockedCollectiblesCompanion
    extends UpdateCompanion<CozyUnlockedCollectibleRow> {
  final Value<String> collectibleId;
  final Value<int> rowid;
  const CozyUnlockedCollectiblesCompanion({
    this.collectibleId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CozyUnlockedCollectiblesCompanion.insert({
    required String collectibleId,
    this.rowid = const Value.absent(),
  }) : collectibleId = Value(collectibleId);
  static Insertable<CozyUnlockedCollectibleRow> custom({
    Expression<String>? collectibleId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (collectibleId != null) 'collectible_id': collectibleId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CozyUnlockedCollectiblesCompanion copyWith({
    Value<String>? collectibleId,
    Value<int>? rowid,
  }) {
    return CozyUnlockedCollectiblesCompanion(
      collectibleId: collectibleId ?? this.collectibleId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (collectibleId.present) {
      map['collectible_id'] = Variable<String>(collectibleId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CozyUnlockedCollectiblesCompanion(')
          ..write('collectibleId: $collectibleId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CozyDiaryEntriesTable extends CozyDiaryEntries
    with TableInfo<$CozyDiaryEntriesTable, CozyDiaryEntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CozyDiaryEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _moodMeta = const VerificationMeta('mood');
  @override
  late final GeneratedColumn<String> mood = GeneratedColumn<String>(
    'mood',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    content,
    mood,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cozy_diary_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<CozyDiaryEntryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('mood')) {
      context.handle(
        _moodMeta,
        mood.isAcceptableOrUnknown(data['mood']!, _moodMeta),
      );
    } else if (isInserting) {
      context.missing(_moodMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CozyDiaryEntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CozyDiaryEntryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      mood: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mood'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CozyDiaryEntriesTable createAlias(String alias) {
    return $CozyDiaryEntriesTable(attachedDatabase, alias);
  }
}

class CozyDiaryEntryRow extends DataClass
    implements Insertable<CozyDiaryEntryRow> {
  final int id;
  final String title;
  final String content;
  final String mood;
  final String createdAt;
  final String updatedAt;
  const CozyDiaryEntryRow({
    required this.id,
    required this.title,
    required this.content,
    required this.mood,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['content'] = Variable<String>(content);
    map['mood'] = Variable<String>(mood);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  CozyDiaryEntriesCompanion toCompanion(bool nullToAbsent) {
    return CozyDiaryEntriesCompanion(
      id: Value(id),
      title: Value(title),
      content: Value(content),
      mood: Value(mood),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory CozyDiaryEntryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CozyDiaryEntryRow(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      content: serializer.fromJson<String>(json['content']),
      mood: serializer.fromJson<String>(json['mood']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'content': serializer.toJson<String>(content),
      'mood': serializer.toJson<String>(mood),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  CozyDiaryEntryRow copyWith({
    int? id,
    String? title,
    String? content,
    String? mood,
    String? createdAt,
    String? updatedAt,
  }) => CozyDiaryEntryRow(
    id: id ?? this.id,
    title: title ?? this.title,
    content: content ?? this.content,
    mood: mood ?? this.mood,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  CozyDiaryEntryRow copyWithCompanion(CozyDiaryEntriesCompanion data) {
    return CozyDiaryEntryRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      content: data.content.present ? data.content.value : this.content,
      mood: data.mood.present ? data.mood.value : this.mood,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CozyDiaryEntryRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('mood: $mood, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, title, content, mood, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CozyDiaryEntryRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.content == this.content &&
          other.mood == this.mood &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CozyDiaryEntriesCompanion extends UpdateCompanion<CozyDiaryEntryRow> {
  final Value<int> id;
  final Value<String> title;
  final Value<String> content;
  final Value<String> mood;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  const CozyDiaryEntriesCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.content = const Value.absent(),
    this.mood = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  CozyDiaryEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    required String content,
    required String mood,
    required String createdAt,
    required String updatedAt,
  }) : title = Value(title),
       content = Value(content),
       mood = Value(mood),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<CozyDiaryEntryRow> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? content,
    Expression<String>? mood,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (content != null) 'content': content,
      if (mood != null) 'mood': mood,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  CozyDiaryEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<String>? content,
    Value<String>? mood,
    Value<String>? createdAt,
    Value<String>? updatedAt,
  }) {
    return CozyDiaryEntriesCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      mood: mood ?? this.mood,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (mood.present) {
      map['mood'] = Variable<String>(mood.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CozyDiaryEntriesCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('mood: $mood, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $PlanBlocksTable extends PlanBlocks
    with TableInfo<$PlanBlocksTable, PlanBlockRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlanBlocksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('plan'),
  );
  static const VerificationMeta _weekdayMeta = const VerificationMeta(
    'weekday',
  );
  @override
  late final GeneratedColumn<int> weekday = GeneratedColumn<int>(
    'weekday',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startMinuteMeta = const VerificationMeta(
    'startMinute',
  );
  @override
  late final GeneratedColumn<int> startMinute = GeneratedColumn<int>(
    'start_minute',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationMinutesMeta = const VerificationMeta(
    'durationMinutes',
  );
  @override
  late final GeneratedColumn<int> durationMinutes = GeneratedColumn<int>(
    'duration_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tagIdMeta = const VerificationMeta('tagId');
  @override
  late final GeneratedColumn<String> tagId = GeneratedColumn<String>(
    'tag_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _doneMeta = const VerificationMeta('done');
  @override
  late final GeneratedColumn<bool> done = GeneratedColumn<bool>(
    'done',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("done" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    weekday,
    startMinute,
    durationMinutes,
    tagId,
    groupId,
    enabled,
    createdAt,
    done,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plan_blocks';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlanBlockRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('weekday')) {
      context.handle(
        _weekdayMeta,
        weekday.isAcceptableOrUnknown(data['weekday']!, _weekdayMeta),
      );
    } else if (isInserting) {
      context.missing(_weekdayMeta);
    }
    if (data.containsKey('start_minute')) {
      context.handle(
        _startMinuteMeta,
        startMinute.isAcceptableOrUnknown(
          data['start_minute']!,
          _startMinuteMeta,
        ),
      );
    }
    if (data.containsKey('duration_minutes')) {
      context.handle(
        _durationMinutesMeta,
        durationMinutes.isAcceptableOrUnknown(
          data['duration_minutes']!,
          _durationMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationMinutesMeta);
    }
    if (data.containsKey('tag_id')) {
      context.handle(
        _tagIdMeta,
        tagId.isAcceptableOrUnknown(data['tag_id']!, _tagIdMeta),
      );
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('done')) {
      context.handle(
        _doneMeta,
        done.isAcceptableOrUnknown(data['done']!, _doneMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlanBlockRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlanBlockRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      weekday: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekday'],
      )!,
      startMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_minute'],
      ),
      durationMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_minutes'],
      )!,
      tagId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tag_id'],
      ),
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      ),
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      done: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}done'],
      )!,
    );
  }

  @override
  $PlanBlocksTable createAlias(String alias) {
    return $PlanBlocksTable(attachedDatabase, alias);
  }
}

class PlanBlockRow extends DataClass implements Insertable<PlanBlockRow> {
  final String id;

  /// `plan`（计划：到点提醒） / `free`（自由：只记时长）。
  final String kind;

  /// 1=周一 … 7=周日。
  final int weekday;

  /// 计划条目必填（如 20:00=1200）；自由条目为 null。
  final int? startMinute;
  final int durationMinutes;

  /// 关联 focus_tags.id；删标签置 null。
  final String? tagId;

  /// 重复组 id；null=独立条目。
  final String? groupId;

  /// 预留字段，恒 true；编辑抽屉不再暴露单条启用开关。
  final bool enabled;

  /// ISO 时间；自由条目排序用。
  final String createdAt;

  /// 自由条目「做了」勾选状态。
  final bool done;
  const PlanBlockRow({
    required this.id,
    required this.kind,
    required this.weekday,
    this.startMinute,
    required this.durationMinutes,
    this.tagId,
    this.groupId,
    required this.enabled,
    required this.createdAt,
    required this.done,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    map['weekday'] = Variable<int>(weekday);
    if (!nullToAbsent || startMinute != null) {
      map['start_minute'] = Variable<int>(startMinute);
    }
    map['duration_minutes'] = Variable<int>(durationMinutes);
    if (!nullToAbsent || tagId != null) {
      map['tag_id'] = Variable<String>(tagId);
    }
    if (!nullToAbsent || groupId != null) {
      map['group_id'] = Variable<String>(groupId);
    }
    map['enabled'] = Variable<bool>(enabled);
    map['created_at'] = Variable<String>(createdAt);
    map['done'] = Variable<bool>(done);
    return map;
  }

  PlanBlocksCompanion toCompanion(bool nullToAbsent) {
    return PlanBlocksCompanion(
      id: Value(id),
      kind: Value(kind),
      weekday: Value(weekday),
      startMinute: startMinute == null && nullToAbsent
          ? const Value.absent()
          : Value(startMinute),
      durationMinutes: Value(durationMinutes),
      tagId: tagId == null && nullToAbsent
          ? const Value.absent()
          : Value(tagId),
      groupId: groupId == null && nullToAbsent
          ? const Value.absent()
          : Value(groupId),
      enabled: Value(enabled),
      createdAt: Value(createdAt),
      done: Value(done),
    );
  }

  factory PlanBlockRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlanBlockRow(
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      weekday: serializer.fromJson<int>(json['weekday']),
      startMinute: serializer.fromJson<int?>(json['startMinute']),
      durationMinutes: serializer.fromJson<int>(json['durationMinutes']),
      tagId: serializer.fromJson<String?>(json['tagId']),
      groupId: serializer.fromJson<String?>(json['groupId']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      done: serializer.fromJson<bool>(json['done']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
      'weekday': serializer.toJson<int>(weekday),
      'startMinute': serializer.toJson<int?>(startMinute),
      'durationMinutes': serializer.toJson<int>(durationMinutes),
      'tagId': serializer.toJson<String?>(tagId),
      'groupId': serializer.toJson<String?>(groupId),
      'enabled': serializer.toJson<bool>(enabled),
      'createdAt': serializer.toJson<String>(createdAt),
      'done': serializer.toJson<bool>(done),
    };
  }

  PlanBlockRow copyWith({
    String? id,
    String? kind,
    int? weekday,
    Value<int?> startMinute = const Value.absent(),
    int? durationMinutes,
    Value<String?> tagId = const Value.absent(),
    Value<String?> groupId = const Value.absent(),
    bool? enabled,
    String? createdAt,
    bool? done,
  }) => PlanBlockRow(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    weekday: weekday ?? this.weekday,
    startMinute: startMinute.present ? startMinute.value : this.startMinute,
    durationMinutes: durationMinutes ?? this.durationMinutes,
    tagId: tagId.present ? tagId.value : this.tagId,
    groupId: groupId.present ? groupId.value : this.groupId,
    enabled: enabled ?? this.enabled,
    createdAt: createdAt ?? this.createdAt,
    done: done ?? this.done,
  );
  PlanBlockRow copyWithCompanion(PlanBlocksCompanion data) {
    return PlanBlockRow(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      weekday: data.weekday.present ? data.weekday.value : this.weekday,
      startMinute: data.startMinute.present
          ? data.startMinute.value
          : this.startMinute,
      durationMinutes: data.durationMinutes.present
          ? data.durationMinutes.value
          : this.durationMinutes,
      tagId: data.tagId.present ? data.tagId.value : this.tagId,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      done: data.done.present ? data.done.value : this.done,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlanBlockRow(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('weekday: $weekday, ')
          ..write('startMinute: $startMinute, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('tagId: $tagId, ')
          ..write('groupId: $groupId, ')
          ..write('enabled: $enabled, ')
          ..write('createdAt: $createdAt, ')
          ..write('done: $done')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    weekday,
    startMinute,
    durationMinutes,
    tagId,
    groupId,
    enabled,
    createdAt,
    done,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlanBlockRow &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.weekday == this.weekday &&
          other.startMinute == this.startMinute &&
          other.durationMinutes == this.durationMinutes &&
          other.tagId == this.tagId &&
          other.groupId == this.groupId &&
          other.enabled == this.enabled &&
          other.createdAt == this.createdAt &&
          other.done == this.done);
}

class PlanBlocksCompanion extends UpdateCompanion<PlanBlockRow> {
  final Value<String> id;
  final Value<String> kind;
  final Value<int> weekday;
  final Value<int?> startMinute;
  final Value<int> durationMinutes;
  final Value<String?> tagId;
  final Value<String?> groupId;
  final Value<bool> enabled;
  final Value<String> createdAt;
  final Value<bool> done;
  final Value<int> rowid;
  const PlanBlocksCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.weekday = const Value.absent(),
    this.startMinute = const Value.absent(),
    this.durationMinutes = const Value.absent(),
    this.tagId = const Value.absent(),
    this.groupId = const Value.absent(),
    this.enabled = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.done = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlanBlocksCompanion.insert({
    required String id,
    this.kind = const Value.absent(),
    required int weekday,
    this.startMinute = const Value.absent(),
    required int durationMinutes,
    this.tagId = const Value.absent(),
    this.groupId = const Value.absent(),
    this.enabled = const Value.absent(),
    required String createdAt,
    this.done = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       weekday = Value(weekday),
       durationMinutes = Value(durationMinutes),
       createdAt = Value(createdAt);
  static Insertable<PlanBlockRow> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<int>? weekday,
    Expression<int>? startMinute,
    Expression<int>? durationMinutes,
    Expression<String>? tagId,
    Expression<String>? groupId,
    Expression<bool>? enabled,
    Expression<String>? createdAt,
    Expression<bool>? done,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (weekday != null) 'weekday': weekday,
      if (startMinute != null) 'start_minute': startMinute,
      if (durationMinutes != null) 'duration_minutes': durationMinutes,
      if (tagId != null) 'tag_id': tagId,
      if (groupId != null) 'group_id': groupId,
      if (enabled != null) 'enabled': enabled,
      if (createdAt != null) 'created_at': createdAt,
      if (done != null) 'done': done,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlanBlocksCompanion copyWith({
    Value<String>? id,
    Value<String>? kind,
    Value<int>? weekday,
    Value<int?>? startMinute,
    Value<int>? durationMinutes,
    Value<String?>? tagId,
    Value<String?>? groupId,
    Value<bool>? enabled,
    Value<String>? createdAt,
    Value<bool>? done,
    Value<int>? rowid,
  }) {
    return PlanBlocksCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      weekday: weekday ?? this.weekday,
      startMinute: startMinute ?? this.startMinute,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      tagId: tagId ?? this.tagId,
      groupId: groupId ?? this.groupId,
      enabled: enabled ?? this.enabled,
      createdAt: createdAt ?? this.createdAt,
      done: done ?? this.done,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (weekday.present) {
      map['weekday'] = Variable<int>(weekday.value);
    }
    if (startMinute.present) {
      map['start_minute'] = Variable<int>(startMinute.value);
    }
    if (durationMinutes.present) {
      map['duration_minutes'] = Variable<int>(durationMinutes.value);
    }
    if (tagId.present) {
      map['tag_id'] = Variable<String>(tagId.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (done.present) {
      map['done'] = Variable<bool>(done.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlanBlocksCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('weekday: $weekday, ')
          ..write('startMinute: $startMinute, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('tagId: $tagId, ')
          ..write('groupId: $groupId, ')
          ..write('enabled: $enabled, ')
          ..write('createdAt: $createdAt, ')
          ..write('done: $done, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $TreksTable treks = $TreksTable(this);
  late final $FocusSessionsTable focusSessions = $FocusSessionsTable(this);
  late final $JournalEntriesTable journalEntries = $JournalEntriesTable(this);
  late final $TripPhotosTable tripPhotos = $TripPhotosTable(this);
  late final $UnlockedEncountersTable unlockedEncounters =
      $UnlockedEncountersTable(this);
  late final $FocusTagsTable focusTags = $FocusTagsTable(this);
  late final $UnlockedRoutesTable unlockedRoutes = $UnlockedRoutesTable(this);
  late final $SouvenirsTable souvenirs = $SouvenirsTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $AppStateTable appState = $AppStateTable(this);
  late final $CozyProfilesTable cozyProfiles = $CozyProfilesTable(this);
  late final $CozyFurnitureTable cozyFurniture = $CozyFurnitureTable(this);
  late final $CozyUnlockedCollectiblesTable cozyUnlockedCollectibles =
      $CozyUnlockedCollectiblesTable(this);
  late final $CozyDiaryEntriesTable cozyDiaryEntries = $CozyDiaryEntriesTable(
    this,
  );
  late final $PlanBlocksTable planBlocks = $PlanBlocksTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    treks,
    focusSessions,
    journalEntries,
    tripPhotos,
    unlockedEncounters,
    focusTags,
    unlockedRoutes,
    souvenirs,
    appSettings,
    appState,
    cozyProfiles,
    cozyFurniture,
    cozyUnlockedCollectibles,
    cozyDiaryEntries,
    planBlocks,
  ];
}

typedef $$TreksTableCreateCompanionBuilder =
    TreksCompanion Function({
      required String id,
      required String routeId,
      required String status,
      required double walkedMeters,
      required double focusSecondsTotal,
      required int distractionCount,
      required int abandonCount,
      required String startedAt,
      required String updatedAt,
      Value<String?> finishedAt,
      Value<String> hitMilestoneIndices,
      Value<int> rowid,
    });
typedef $$TreksTableUpdateCompanionBuilder =
    TreksCompanion Function({
      Value<String> id,
      Value<String> routeId,
      Value<String> status,
      Value<double> walkedMeters,
      Value<double> focusSecondsTotal,
      Value<int> distractionCount,
      Value<int> abandonCount,
      Value<String> startedAt,
      Value<String> updatedAt,
      Value<String?> finishedAt,
      Value<String> hitMilestoneIndices,
      Value<int> rowid,
    });

class $$TreksTableFilterComposer extends Composer<_$AppDatabase, $TreksTable> {
  $$TreksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get routeId => $composableBuilder(
    column: $table.routeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get walkedMeters => $composableBuilder(
    column: $table.walkedMeters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get focusSecondsTotal => $composableBuilder(
    column: $table.focusSecondsTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get distractionCount => $composableBuilder(
    column: $table.distractionCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get abandonCount => $composableBuilder(
    column: $table.abandonCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hitMilestoneIndices => $composableBuilder(
    column: $table.hitMilestoneIndices,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TreksTableOrderingComposer
    extends Composer<_$AppDatabase, $TreksTable> {
  $$TreksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get routeId => $composableBuilder(
    column: $table.routeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get walkedMeters => $composableBuilder(
    column: $table.walkedMeters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get focusSecondsTotal => $composableBuilder(
    column: $table.focusSecondsTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get distractionCount => $composableBuilder(
    column: $table.distractionCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get abandonCount => $composableBuilder(
    column: $table.abandonCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hitMilestoneIndices => $composableBuilder(
    column: $table.hitMilestoneIndices,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TreksTableAnnotationComposer
    extends Composer<_$AppDatabase, $TreksTable> {
  $$TreksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get routeId =>
      $composableBuilder(column: $table.routeId, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<double> get walkedMeters => $composableBuilder(
    column: $table.walkedMeters,
    builder: (column) => column,
  );

  GeneratedColumn<double> get focusSecondsTotal => $composableBuilder(
    column: $table.focusSecondsTotal,
    builder: (column) => column,
  );

  GeneratedColumn<int> get distractionCount => $composableBuilder(
    column: $table.distractionCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get abandonCount => $composableBuilder(
    column: $table.abandonCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get hitMilestoneIndices => $composableBuilder(
    column: $table.hitMilestoneIndices,
    builder: (column) => column,
  );
}

class $$TreksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TreksTable,
          TrekRow,
          $$TreksTableFilterComposer,
          $$TreksTableOrderingComposer,
          $$TreksTableAnnotationComposer,
          $$TreksTableCreateCompanionBuilder,
          $$TreksTableUpdateCompanionBuilder,
          (TrekRow, BaseReferences<_$AppDatabase, $TreksTable, TrekRow>),
          TrekRow,
          PrefetchHooks Function()
        > {
  $$TreksTableTableManager(_$AppDatabase db, $TreksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TreksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TreksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TreksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> routeId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<double> walkedMeters = const Value.absent(),
                Value<double> focusSecondsTotal = const Value.absent(),
                Value<int> distractionCount = const Value.absent(),
                Value<int> abandonCount = const Value.absent(),
                Value<String> startedAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<String?> finishedAt = const Value.absent(),
                Value<String> hitMilestoneIndices = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TreksCompanion(
                id: id,
                routeId: routeId,
                status: status,
                walkedMeters: walkedMeters,
                focusSecondsTotal: focusSecondsTotal,
                distractionCount: distractionCount,
                abandonCount: abandonCount,
                startedAt: startedAt,
                updatedAt: updatedAt,
                finishedAt: finishedAt,
                hitMilestoneIndices: hitMilestoneIndices,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String routeId,
                required String status,
                required double walkedMeters,
                required double focusSecondsTotal,
                required int distractionCount,
                required int abandonCount,
                required String startedAt,
                required String updatedAt,
                Value<String?> finishedAt = const Value.absent(),
                Value<String> hitMilestoneIndices = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TreksCompanion.insert(
                id: id,
                routeId: routeId,
                status: status,
                walkedMeters: walkedMeters,
                focusSecondsTotal: focusSecondsTotal,
                distractionCount: distractionCount,
                abandonCount: abandonCount,
                startedAt: startedAt,
                updatedAt: updatedAt,
                finishedAt: finishedAt,
                hitMilestoneIndices: hitMilestoneIndices,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TreksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TreksTable,
      TrekRow,
      $$TreksTableFilterComposer,
      $$TreksTableOrderingComposer,
      $$TreksTableAnnotationComposer,
      $$TreksTableCreateCompanionBuilder,
      $$TreksTableUpdateCompanionBuilder,
      (TrekRow, BaseReferences<_$AppDatabase, $TreksTable, TrekRow>),
      TrekRow,
      PrefetchHooks Function()
    >;
typedef $$FocusSessionsTableCreateCompanionBuilder =
    FocusSessionsCompanion Function({
      required String id,
      required String trekId,
      required String routeId,
      required String startedAt,
      required String endedAt,
      required double effectiveSeconds,
      required double metersEarned,
      required double pauseSeconds,
      required double distractSeconds,
      required int distractCount,
      required int convertRate,
      Value<String?> tagId,
      Value<String?> timerMode,
      Value<double?> plannedSeconds,
      Value<int> rowid,
    });
typedef $$FocusSessionsTableUpdateCompanionBuilder =
    FocusSessionsCompanion Function({
      Value<String> id,
      Value<String> trekId,
      Value<String> routeId,
      Value<String> startedAt,
      Value<String> endedAt,
      Value<double> effectiveSeconds,
      Value<double> metersEarned,
      Value<double> pauseSeconds,
      Value<double> distractSeconds,
      Value<int> distractCount,
      Value<int> convertRate,
      Value<String?> tagId,
      Value<String?> timerMode,
      Value<double?> plannedSeconds,
      Value<int> rowid,
    });

class $$FocusSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $FocusSessionsTable> {
  $$FocusSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trekId => $composableBuilder(
    column: $table.trekId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get routeId => $composableBuilder(
    column: $table.routeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get effectiveSeconds => $composableBuilder(
    column: $table.effectiveSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get metersEarned => $composableBuilder(
    column: $table.metersEarned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get pauseSeconds => $composableBuilder(
    column: $table.pauseSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get distractSeconds => $composableBuilder(
    column: $table.distractSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get distractCount => $composableBuilder(
    column: $table.distractCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get convertRate => $composableBuilder(
    column: $table.convertRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tagId => $composableBuilder(
    column: $table.tagId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timerMode => $composableBuilder(
    column: $table.timerMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get plannedSeconds => $composableBuilder(
    column: $table.plannedSeconds,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FocusSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $FocusSessionsTable> {
  $$FocusSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trekId => $composableBuilder(
    column: $table.trekId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get routeId => $composableBuilder(
    column: $table.routeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get effectiveSeconds => $composableBuilder(
    column: $table.effectiveSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get metersEarned => $composableBuilder(
    column: $table.metersEarned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get pauseSeconds => $composableBuilder(
    column: $table.pauseSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get distractSeconds => $composableBuilder(
    column: $table.distractSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get distractCount => $composableBuilder(
    column: $table.distractCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get convertRate => $composableBuilder(
    column: $table.convertRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tagId => $composableBuilder(
    column: $table.tagId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timerMode => $composableBuilder(
    column: $table.timerMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get plannedSeconds => $composableBuilder(
    column: $table.plannedSeconds,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FocusSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FocusSessionsTable> {
  $$FocusSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get trekId =>
      $composableBuilder(column: $table.trekId, builder: (column) => column);

  GeneratedColumn<String> get routeId =>
      $composableBuilder(column: $table.routeId, builder: (column) => column);

  GeneratedColumn<String> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<String> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<double> get effectiveSeconds => $composableBuilder(
    column: $table.effectiveSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<double> get metersEarned => $composableBuilder(
    column: $table.metersEarned,
    builder: (column) => column,
  );

  GeneratedColumn<double> get pauseSeconds => $composableBuilder(
    column: $table.pauseSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<double> get distractSeconds => $composableBuilder(
    column: $table.distractSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get distractCount => $composableBuilder(
    column: $table.distractCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get convertRate => $composableBuilder(
    column: $table.convertRate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tagId =>
      $composableBuilder(column: $table.tagId, builder: (column) => column);

  GeneratedColumn<String> get timerMode =>
      $composableBuilder(column: $table.timerMode, builder: (column) => column);

  GeneratedColumn<double> get plannedSeconds => $composableBuilder(
    column: $table.plannedSeconds,
    builder: (column) => column,
  );
}

class $$FocusSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FocusSessionsTable,
          FocusSessionRow,
          $$FocusSessionsTableFilterComposer,
          $$FocusSessionsTableOrderingComposer,
          $$FocusSessionsTableAnnotationComposer,
          $$FocusSessionsTableCreateCompanionBuilder,
          $$FocusSessionsTableUpdateCompanionBuilder,
          (
            FocusSessionRow,
            BaseReferences<_$AppDatabase, $FocusSessionsTable, FocusSessionRow>,
          ),
          FocusSessionRow,
          PrefetchHooks Function()
        > {
  $$FocusSessionsTableTableManager(_$AppDatabase db, $FocusSessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FocusSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FocusSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FocusSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> trekId = const Value.absent(),
                Value<String> routeId = const Value.absent(),
                Value<String> startedAt = const Value.absent(),
                Value<String> endedAt = const Value.absent(),
                Value<double> effectiveSeconds = const Value.absent(),
                Value<double> metersEarned = const Value.absent(),
                Value<double> pauseSeconds = const Value.absent(),
                Value<double> distractSeconds = const Value.absent(),
                Value<int> distractCount = const Value.absent(),
                Value<int> convertRate = const Value.absent(),
                Value<String?> tagId = const Value.absent(),
                Value<String?> timerMode = const Value.absent(),
                Value<double?> plannedSeconds = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FocusSessionsCompanion(
                id: id,
                trekId: trekId,
                routeId: routeId,
                startedAt: startedAt,
                endedAt: endedAt,
                effectiveSeconds: effectiveSeconds,
                metersEarned: metersEarned,
                pauseSeconds: pauseSeconds,
                distractSeconds: distractSeconds,
                distractCount: distractCount,
                convertRate: convertRate,
                tagId: tagId,
                timerMode: timerMode,
                plannedSeconds: plannedSeconds,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String trekId,
                required String routeId,
                required String startedAt,
                required String endedAt,
                required double effectiveSeconds,
                required double metersEarned,
                required double pauseSeconds,
                required double distractSeconds,
                required int distractCount,
                required int convertRate,
                Value<String?> tagId = const Value.absent(),
                Value<String?> timerMode = const Value.absent(),
                Value<double?> plannedSeconds = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FocusSessionsCompanion.insert(
                id: id,
                trekId: trekId,
                routeId: routeId,
                startedAt: startedAt,
                endedAt: endedAt,
                effectiveSeconds: effectiveSeconds,
                metersEarned: metersEarned,
                pauseSeconds: pauseSeconds,
                distractSeconds: distractSeconds,
                distractCount: distractCount,
                convertRate: convertRate,
                tagId: tagId,
                timerMode: timerMode,
                plannedSeconds: plannedSeconds,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FocusSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FocusSessionsTable,
      FocusSessionRow,
      $$FocusSessionsTableFilterComposer,
      $$FocusSessionsTableOrderingComposer,
      $$FocusSessionsTableAnnotationComposer,
      $$FocusSessionsTableCreateCompanionBuilder,
      $$FocusSessionsTableUpdateCompanionBuilder,
      (
        FocusSessionRow,
        BaseReferences<_$AppDatabase, $FocusSessionsTable, FocusSessionRow>,
      ),
      FocusSessionRow,
      PrefetchHooks Function()
    >;
typedef $$JournalEntriesTableCreateCompanionBuilder =
    JournalEntriesCompanion Function({
      required String id,
      required String routeId,
      required String title,
      required String content,
      required String mood,
      required String weather,
      required String createdAt,
      Value<String?> locationLabel,
      Value<double?> elevationM,
      Value<String?> sessionId,
      Value<bool> isAutoGenerated,
      Value<int> rowid,
    });
typedef $$JournalEntriesTableUpdateCompanionBuilder =
    JournalEntriesCompanion Function({
      Value<String> id,
      Value<String> routeId,
      Value<String> title,
      Value<String> content,
      Value<String> mood,
      Value<String> weather,
      Value<String> createdAt,
      Value<String?> locationLabel,
      Value<double?> elevationM,
      Value<String?> sessionId,
      Value<bool> isAutoGenerated,
      Value<int> rowid,
    });

class $$JournalEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $JournalEntriesTable> {
  $$JournalEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get routeId => $composableBuilder(
    column: $table.routeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mood => $composableBuilder(
    column: $table.mood,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get weather => $composableBuilder(
    column: $table.weather,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get locationLabel => $composableBuilder(
    column: $table.locationLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get elevationM => $composableBuilder(
    column: $table.elevationM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isAutoGenerated => $composableBuilder(
    column: $table.isAutoGenerated,
    builder: (column) => ColumnFilters(column),
  );
}

class $$JournalEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $JournalEntriesTable> {
  $$JournalEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get routeId => $composableBuilder(
    column: $table.routeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mood => $composableBuilder(
    column: $table.mood,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get weather => $composableBuilder(
    column: $table.weather,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get locationLabel => $composableBuilder(
    column: $table.locationLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get elevationM => $composableBuilder(
    column: $table.elevationM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isAutoGenerated => $composableBuilder(
    column: $table.isAutoGenerated,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$JournalEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $JournalEntriesTable> {
  $$JournalEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get routeId =>
      $composableBuilder(column: $table.routeId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get mood =>
      $composableBuilder(column: $table.mood, builder: (column) => column);

  GeneratedColumn<String> get weather =>
      $composableBuilder(column: $table.weather, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get locationLabel => $composableBuilder(
    column: $table.locationLabel,
    builder: (column) => column,
  );

  GeneratedColumn<double> get elevationM => $composableBuilder(
    column: $table.elevationM,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<bool> get isAutoGenerated => $composableBuilder(
    column: $table.isAutoGenerated,
    builder: (column) => column,
  );
}

class $$JournalEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $JournalEntriesTable,
          JournalEntryRow,
          $$JournalEntriesTableFilterComposer,
          $$JournalEntriesTableOrderingComposer,
          $$JournalEntriesTableAnnotationComposer,
          $$JournalEntriesTableCreateCompanionBuilder,
          $$JournalEntriesTableUpdateCompanionBuilder,
          (
            JournalEntryRow,
            BaseReferences<
              _$AppDatabase,
              $JournalEntriesTable,
              JournalEntryRow
            >,
          ),
          JournalEntryRow,
          PrefetchHooks Function()
        > {
  $$JournalEntriesTableTableManager(
    _$AppDatabase db,
    $JournalEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$JournalEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$JournalEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$JournalEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> routeId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String> mood = const Value.absent(),
                Value<String> weather = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String?> locationLabel = const Value.absent(),
                Value<double?> elevationM = const Value.absent(),
                Value<String?> sessionId = const Value.absent(),
                Value<bool> isAutoGenerated = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => JournalEntriesCompanion(
                id: id,
                routeId: routeId,
                title: title,
                content: content,
                mood: mood,
                weather: weather,
                createdAt: createdAt,
                locationLabel: locationLabel,
                elevationM: elevationM,
                sessionId: sessionId,
                isAutoGenerated: isAutoGenerated,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String routeId,
                required String title,
                required String content,
                required String mood,
                required String weather,
                required String createdAt,
                Value<String?> locationLabel = const Value.absent(),
                Value<double?> elevationM = const Value.absent(),
                Value<String?> sessionId = const Value.absent(),
                Value<bool> isAutoGenerated = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => JournalEntriesCompanion.insert(
                id: id,
                routeId: routeId,
                title: title,
                content: content,
                mood: mood,
                weather: weather,
                createdAt: createdAt,
                locationLabel: locationLabel,
                elevationM: elevationM,
                sessionId: sessionId,
                isAutoGenerated: isAutoGenerated,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$JournalEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $JournalEntriesTable,
      JournalEntryRow,
      $$JournalEntriesTableFilterComposer,
      $$JournalEntriesTableOrderingComposer,
      $$JournalEntriesTableAnnotationComposer,
      $$JournalEntriesTableCreateCompanionBuilder,
      $$JournalEntriesTableUpdateCompanionBuilder,
      (
        JournalEntryRow,
        BaseReferences<_$AppDatabase, $JournalEntriesTable, JournalEntryRow>,
      ),
      JournalEntryRow,
      PrefetchHooks Function()
    >;
typedef $$TripPhotosTableCreateCompanionBuilder =
    TripPhotosCompanion Function({
      required String id,
      required String routeId,
      required String imageUrl,
      required String caption,
      required String locationLabel,
      required String takenAt,
      Value<double?> elevationM,
      Value<String?> sessionId,
      Value<bool> isAutoGenerated,
      Value<int> rowid,
    });
typedef $$TripPhotosTableUpdateCompanionBuilder =
    TripPhotosCompanion Function({
      Value<String> id,
      Value<String> routeId,
      Value<String> imageUrl,
      Value<String> caption,
      Value<String> locationLabel,
      Value<String> takenAt,
      Value<double?> elevationM,
      Value<String?> sessionId,
      Value<bool> isAutoGenerated,
      Value<int> rowid,
    });

class $$TripPhotosTableFilterComposer
    extends Composer<_$AppDatabase, $TripPhotosTable> {
  $$TripPhotosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get routeId => $composableBuilder(
    column: $table.routeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get caption => $composableBuilder(
    column: $table.caption,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get locationLabel => $composableBuilder(
    column: $table.locationLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get takenAt => $composableBuilder(
    column: $table.takenAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get elevationM => $composableBuilder(
    column: $table.elevationM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isAutoGenerated => $composableBuilder(
    column: $table.isAutoGenerated,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TripPhotosTableOrderingComposer
    extends Composer<_$AppDatabase, $TripPhotosTable> {
  $$TripPhotosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get routeId => $composableBuilder(
    column: $table.routeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get caption => $composableBuilder(
    column: $table.caption,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get locationLabel => $composableBuilder(
    column: $table.locationLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get takenAt => $composableBuilder(
    column: $table.takenAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get elevationM => $composableBuilder(
    column: $table.elevationM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isAutoGenerated => $composableBuilder(
    column: $table.isAutoGenerated,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TripPhotosTableAnnotationComposer
    extends Composer<_$AppDatabase, $TripPhotosTable> {
  $$TripPhotosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get routeId =>
      $composableBuilder(column: $table.routeId, builder: (column) => column);

  GeneratedColumn<String> get imageUrl =>
      $composableBuilder(column: $table.imageUrl, builder: (column) => column);

  GeneratedColumn<String> get caption =>
      $composableBuilder(column: $table.caption, builder: (column) => column);

  GeneratedColumn<String> get locationLabel => $composableBuilder(
    column: $table.locationLabel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get takenAt =>
      $composableBuilder(column: $table.takenAt, builder: (column) => column);

  GeneratedColumn<double> get elevationM => $composableBuilder(
    column: $table.elevationM,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<bool> get isAutoGenerated => $composableBuilder(
    column: $table.isAutoGenerated,
    builder: (column) => column,
  );
}

class $$TripPhotosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TripPhotosTable,
          TripPhotoRow,
          $$TripPhotosTableFilterComposer,
          $$TripPhotosTableOrderingComposer,
          $$TripPhotosTableAnnotationComposer,
          $$TripPhotosTableCreateCompanionBuilder,
          $$TripPhotosTableUpdateCompanionBuilder,
          (
            TripPhotoRow,
            BaseReferences<_$AppDatabase, $TripPhotosTable, TripPhotoRow>,
          ),
          TripPhotoRow,
          PrefetchHooks Function()
        > {
  $$TripPhotosTableTableManager(_$AppDatabase db, $TripPhotosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TripPhotosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TripPhotosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TripPhotosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> routeId = const Value.absent(),
                Value<String> imageUrl = const Value.absent(),
                Value<String> caption = const Value.absent(),
                Value<String> locationLabel = const Value.absent(),
                Value<String> takenAt = const Value.absent(),
                Value<double?> elevationM = const Value.absent(),
                Value<String?> sessionId = const Value.absent(),
                Value<bool> isAutoGenerated = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TripPhotosCompanion(
                id: id,
                routeId: routeId,
                imageUrl: imageUrl,
                caption: caption,
                locationLabel: locationLabel,
                takenAt: takenAt,
                elevationM: elevationM,
                sessionId: sessionId,
                isAutoGenerated: isAutoGenerated,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String routeId,
                required String imageUrl,
                required String caption,
                required String locationLabel,
                required String takenAt,
                Value<double?> elevationM = const Value.absent(),
                Value<String?> sessionId = const Value.absent(),
                Value<bool> isAutoGenerated = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TripPhotosCompanion.insert(
                id: id,
                routeId: routeId,
                imageUrl: imageUrl,
                caption: caption,
                locationLabel: locationLabel,
                takenAt: takenAt,
                elevationM: elevationM,
                sessionId: sessionId,
                isAutoGenerated: isAutoGenerated,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TripPhotosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TripPhotosTable,
      TripPhotoRow,
      $$TripPhotosTableFilterComposer,
      $$TripPhotosTableOrderingComposer,
      $$TripPhotosTableAnnotationComposer,
      $$TripPhotosTableCreateCompanionBuilder,
      $$TripPhotosTableUpdateCompanionBuilder,
      (
        TripPhotoRow,
        BaseReferences<_$AppDatabase, $TripPhotosTable, TripPhotoRow>,
      ),
      TripPhotoRow,
      PrefetchHooks Function()
    >;
typedef $$UnlockedEncountersTableCreateCompanionBuilder =
    UnlockedEncountersCompanion Function({
      required String encounterId,
      required String routeId,
      required String obtainedAt,
      required double focusSecondsAtUnlock,
      Value<int> rowid,
    });
typedef $$UnlockedEncountersTableUpdateCompanionBuilder =
    UnlockedEncountersCompanion Function({
      Value<String> encounterId,
      Value<String> routeId,
      Value<String> obtainedAt,
      Value<double> focusSecondsAtUnlock,
      Value<int> rowid,
    });

class $$UnlockedEncountersTableFilterComposer
    extends Composer<_$AppDatabase, $UnlockedEncountersTable> {
  $$UnlockedEncountersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get encounterId => $composableBuilder(
    column: $table.encounterId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get routeId => $composableBuilder(
    column: $table.routeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get obtainedAt => $composableBuilder(
    column: $table.obtainedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get focusSecondsAtUnlock => $composableBuilder(
    column: $table.focusSecondsAtUnlock,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UnlockedEncountersTableOrderingComposer
    extends Composer<_$AppDatabase, $UnlockedEncountersTable> {
  $$UnlockedEncountersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get encounterId => $composableBuilder(
    column: $table.encounterId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get routeId => $composableBuilder(
    column: $table.routeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get obtainedAt => $composableBuilder(
    column: $table.obtainedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get focusSecondsAtUnlock => $composableBuilder(
    column: $table.focusSecondsAtUnlock,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UnlockedEncountersTableAnnotationComposer
    extends Composer<_$AppDatabase, $UnlockedEncountersTable> {
  $$UnlockedEncountersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get encounterId => $composableBuilder(
    column: $table.encounterId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get routeId =>
      $composableBuilder(column: $table.routeId, builder: (column) => column);

  GeneratedColumn<String> get obtainedAt => $composableBuilder(
    column: $table.obtainedAt,
    builder: (column) => column,
  );

  GeneratedColumn<double> get focusSecondsAtUnlock => $composableBuilder(
    column: $table.focusSecondsAtUnlock,
    builder: (column) => column,
  );
}

class $$UnlockedEncountersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UnlockedEncountersTable,
          UnlockedEncounterRow,
          $$UnlockedEncountersTableFilterComposer,
          $$UnlockedEncountersTableOrderingComposer,
          $$UnlockedEncountersTableAnnotationComposer,
          $$UnlockedEncountersTableCreateCompanionBuilder,
          $$UnlockedEncountersTableUpdateCompanionBuilder,
          (
            UnlockedEncounterRow,
            BaseReferences<
              _$AppDatabase,
              $UnlockedEncountersTable,
              UnlockedEncounterRow
            >,
          ),
          UnlockedEncounterRow,
          PrefetchHooks Function()
        > {
  $$UnlockedEncountersTableTableManager(
    _$AppDatabase db,
    $UnlockedEncountersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UnlockedEncountersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UnlockedEncountersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UnlockedEncountersTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> encounterId = const Value.absent(),
                Value<String> routeId = const Value.absent(),
                Value<String> obtainedAt = const Value.absent(),
                Value<double> focusSecondsAtUnlock = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UnlockedEncountersCompanion(
                encounterId: encounterId,
                routeId: routeId,
                obtainedAt: obtainedAt,
                focusSecondsAtUnlock: focusSecondsAtUnlock,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String encounterId,
                required String routeId,
                required String obtainedAt,
                required double focusSecondsAtUnlock,
                Value<int> rowid = const Value.absent(),
              }) => UnlockedEncountersCompanion.insert(
                encounterId: encounterId,
                routeId: routeId,
                obtainedAt: obtainedAt,
                focusSecondsAtUnlock: focusSecondsAtUnlock,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UnlockedEncountersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UnlockedEncountersTable,
      UnlockedEncounterRow,
      $$UnlockedEncountersTableFilterComposer,
      $$UnlockedEncountersTableOrderingComposer,
      $$UnlockedEncountersTableAnnotationComposer,
      $$UnlockedEncountersTableCreateCompanionBuilder,
      $$UnlockedEncountersTableUpdateCompanionBuilder,
      (
        UnlockedEncounterRow,
        BaseReferences<
          _$AppDatabase,
          $UnlockedEncountersTable,
          UnlockedEncounterRow
        >,
      ),
      UnlockedEncounterRow,
      PrefetchHooks Function()
    >;
typedef $$FocusTagsTableCreateCompanionBuilder =
    FocusTagsCompanion Function({
      required String id,
      required String name,
      required String iconKey,
      Value<bool> isCustom,
      Value<int> sortOrder,
      Value<int> rowid,
    });
typedef $$FocusTagsTableUpdateCompanionBuilder =
    FocusTagsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> iconKey,
      Value<bool> isCustom,
      Value<int> sortOrder,
      Value<int> rowid,
    });

class $$FocusTagsTableFilterComposer
    extends Composer<_$AppDatabase, $FocusTagsTable> {
  $$FocusTagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCustom => $composableBuilder(
    column: $table.isCustom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FocusTagsTableOrderingComposer
    extends Composer<_$AppDatabase, $FocusTagsTable> {
  $$FocusTagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCustom => $composableBuilder(
    column: $table.isCustom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FocusTagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FocusTagsTable> {
  $$FocusTagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get iconKey =>
      $composableBuilder(column: $table.iconKey, builder: (column) => column);

  GeneratedColumn<bool> get isCustom =>
      $composableBuilder(column: $table.isCustom, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$FocusTagsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FocusTagsTable,
          FocusTagRow,
          $$FocusTagsTableFilterComposer,
          $$FocusTagsTableOrderingComposer,
          $$FocusTagsTableAnnotationComposer,
          $$FocusTagsTableCreateCompanionBuilder,
          $$FocusTagsTableUpdateCompanionBuilder,
          (
            FocusTagRow,
            BaseReferences<_$AppDatabase, $FocusTagsTable, FocusTagRow>,
          ),
          FocusTagRow,
          PrefetchHooks Function()
        > {
  $$FocusTagsTableTableManager(_$AppDatabase db, $FocusTagsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FocusTagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FocusTagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FocusTagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> iconKey = const Value.absent(),
                Value<bool> isCustom = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FocusTagsCompanion(
                id: id,
                name: name,
                iconKey: iconKey,
                isCustom: isCustom,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String iconKey,
                Value<bool> isCustom = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FocusTagsCompanion.insert(
                id: id,
                name: name,
                iconKey: iconKey,
                isCustom: isCustom,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FocusTagsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FocusTagsTable,
      FocusTagRow,
      $$FocusTagsTableFilterComposer,
      $$FocusTagsTableOrderingComposer,
      $$FocusTagsTableAnnotationComposer,
      $$FocusTagsTableCreateCompanionBuilder,
      $$FocusTagsTableUpdateCompanionBuilder,
      (
        FocusTagRow,
        BaseReferences<_$AppDatabase, $FocusTagsTable, FocusTagRow>,
      ),
      FocusTagRow,
      PrefetchHooks Function()
    >;
typedef $$UnlockedRoutesTableCreateCompanionBuilder =
    UnlockedRoutesCompanion Function({
      required String routeId,
      Value<int> rowid,
    });
typedef $$UnlockedRoutesTableUpdateCompanionBuilder =
    UnlockedRoutesCompanion Function({Value<String> routeId, Value<int> rowid});

class $$UnlockedRoutesTableFilterComposer
    extends Composer<_$AppDatabase, $UnlockedRoutesTable> {
  $$UnlockedRoutesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get routeId => $composableBuilder(
    column: $table.routeId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UnlockedRoutesTableOrderingComposer
    extends Composer<_$AppDatabase, $UnlockedRoutesTable> {
  $$UnlockedRoutesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get routeId => $composableBuilder(
    column: $table.routeId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UnlockedRoutesTableAnnotationComposer
    extends Composer<_$AppDatabase, $UnlockedRoutesTable> {
  $$UnlockedRoutesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get routeId =>
      $composableBuilder(column: $table.routeId, builder: (column) => column);
}

class $$UnlockedRoutesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UnlockedRoutesTable,
          UnlockedRouteRow,
          $$UnlockedRoutesTableFilterComposer,
          $$UnlockedRoutesTableOrderingComposer,
          $$UnlockedRoutesTableAnnotationComposer,
          $$UnlockedRoutesTableCreateCompanionBuilder,
          $$UnlockedRoutesTableUpdateCompanionBuilder,
          (
            UnlockedRouteRow,
            BaseReferences<
              _$AppDatabase,
              $UnlockedRoutesTable,
              UnlockedRouteRow
            >,
          ),
          UnlockedRouteRow,
          PrefetchHooks Function()
        > {
  $$UnlockedRoutesTableTableManager(
    _$AppDatabase db,
    $UnlockedRoutesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UnlockedRoutesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UnlockedRoutesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UnlockedRoutesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> routeId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UnlockedRoutesCompanion(routeId: routeId, rowid: rowid),
          createCompanionCallback:
              ({
                required String routeId,
                Value<int> rowid = const Value.absent(),
              }) => UnlockedRoutesCompanion.insert(
                routeId: routeId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UnlockedRoutesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UnlockedRoutesTable,
      UnlockedRouteRow,
      $$UnlockedRoutesTableFilterComposer,
      $$UnlockedRoutesTableOrderingComposer,
      $$UnlockedRoutesTableAnnotationComposer,
      $$UnlockedRoutesTableCreateCompanionBuilder,
      $$UnlockedRoutesTableUpdateCompanionBuilder,
      (
        UnlockedRouteRow,
        BaseReferences<_$AppDatabase, $UnlockedRoutesTable, UnlockedRouteRow>,
      ),
      UnlockedRouteRow,
      PrefetchHooks Function()
    >;
typedef $$SouvenirsTableCreateCompanionBuilder =
    SouvenirsCompanion Function({required String souvenirId, Value<int> rowid});
typedef $$SouvenirsTableUpdateCompanionBuilder =
    SouvenirsCompanion Function({Value<String> souvenirId, Value<int> rowid});

class $$SouvenirsTableFilterComposer
    extends Composer<_$AppDatabase, $SouvenirsTable> {
  $$SouvenirsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get souvenirId => $composableBuilder(
    column: $table.souvenirId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SouvenirsTableOrderingComposer
    extends Composer<_$AppDatabase, $SouvenirsTable> {
  $$SouvenirsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get souvenirId => $composableBuilder(
    column: $table.souvenirId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SouvenirsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SouvenirsTable> {
  $$SouvenirsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get souvenirId => $composableBuilder(
    column: $table.souvenirId,
    builder: (column) => column,
  );
}

class $$SouvenirsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SouvenirsTable,
          SouvenirRow,
          $$SouvenirsTableFilterComposer,
          $$SouvenirsTableOrderingComposer,
          $$SouvenirsTableAnnotationComposer,
          $$SouvenirsTableCreateCompanionBuilder,
          $$SouvenirsTableUpdateCompanionBuilder,
          (
            SouvenirRow,
            BaseReferences<_$AppDatabase, $SouvenirsTable, SouvenirRow>,
          ),
          SouvenirRow,
          PrefetchHooks Function()
        > {
  $$SouvenirsTableTableManager(_$AppDatabase db, $SouvenirsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SouvenirsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SouvenirsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SouvenirsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> souvenirId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SouvenirsCompanion(souvenirId: souvenirId, rowid: rowid),
          createCompanionCallback:
              ({
                required String souvenirId,
                Value<int> rowid = const Value.absent(),
              }) => SouvenirsCompanion.insert(
                souvenirId: souvenirId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SouvenirsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SouvenirsTable,
      SouvenirRow,
      $$SouvenirsTableFilterComposer,
      $$SouvenirsTableOrderingComposer,
      $$SouvenirsTableAnnotationComposer,
      $$SouvenirsTableCreateCompanionBuilder,
      $$SouvenirsTableUpdateCompanionBuilder,
      (
        SouvenirRow,
        BaseReferences<_$AppDatabase, $SouvenirsTable, SouvenirRow>,
      ),
      SouvenirRow,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      Value<String> theme,
      Value<String> mapStyle,
      Value<int> convertRate,
      Value<int> dailyGoalMinutes,
      Value<int> graceSeconds,
      Value<bool> lockScreenCountsAsDistraction,
      Value<bool> focusModeSync,
      Value<bool> scheduleEnabled,
      Value<String> animationQuality,
      Value<String> nickname,
      Value<String?> cloudSyncedEmail,
      Value<String?> lastSyncedAt,
      Value<bool> screenAlwaysOn,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      Value<String> theme,
      Value<String> mapStyle,
      Value<int> convertRate,
      Value<int> dailyGoalMinutes,
      Value<int> graceSeconds,
      Value<bool> lockScreenCountsAsDistraction,
      Value<bool> focusModeSync,
      Value<bool> scheduleEnabled,
      Value<String> animationQuality,
      Value<String> nickname,
      Value<String?> cloudSyncedEmail,
      Value<String?> lastSyncedAt,
      Value<bool> screenAlwaysOn,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get theme => $composableBuilder(
    column: $table.theme,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mapStyle => $composableBuilder(
    column: $table.mapStyle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get convertRate => $composableBuilder(
    column: $table.convertRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dailyGoalMinutes => $composableBuilder(
    column: $table.dailyGoalMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get graceSeconds => $composableBuilder(
    column: $table.graceSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get lockScreenCountsAsDistraction => $composableBuilder(
    column: $table.lockScreenCountsAsDistraction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get focusModeSync => $composableBuilder(
    column: $table.focusModeSync,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get scheduleEnabled => $composableBuilder(
    column: $table.scheduleEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get animationQuality => $composableBuilder(
    column: $table.animationQuality,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nickname => $composableBuilder(
    column: $table.nickname,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cloudSyncedEmail => $composableBuilder(
    column: $table.cloudSyncedEmail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get screenAlwaysOn => $composableBuilder(
    column: $table.screenAlwaysOn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get theme => $composableBuilder(
    column: $table.theme,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mapStyle => $composableBuilder(
    column: $table.mapStyle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get convertRate => $composableBuilder(
    column: $table.convertRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dailyGoalMinutes => $composableBuilder(
    column: $table.dailyGoalMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get graceSeconds => $composableBuilder(
    column: $table.graceSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get lockScreenCountsAsDistraction => $composableBuilder(
    column: $table.lockScreenCountsAsDistraction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get focusModeSync => $composableBuilder(
    column: $table.focusModeSync,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get scheduleEnabled => $composableBuilder(
    column: $table.scheduleEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get animationQuality => $composableBuilder(
    column: $table.animationQuality,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nickname => $composableBuilder(
    column: $table.nickname,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cloudSyncedEmail => $composableBuilder(
    column: $table.cloudSyncedEmail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get screenAlwaysOn => $composableBuilder(
    column: $table.screenAlwaysOn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get theme =>
      $composableBuilder(column: $table.theme, builder: (column) => column);

  GeneratedColumn<String> get mapStyle =>
      $composableBuilder(column: $table.mapStyle, builder: (column) => column);

  GeneratedColumn<int> get convertRate => $composableBuilder(
    column: $table.convertRate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dailyGoalMinutes => $composableBuilder(
    column: $table.dailyGoalMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get graceSeconds => $composableBuilder(
    column: $table.graceSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get lockScreenCountsAsDistraction => $composableBuilder(
    column: $table.lockScreenCountsAsDistraction,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get focusModeSync => $composableBuilder(
    column: $table.focusModeSync,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get scheduleEnabled => $composableBuilder(
    column: $table.scheduleEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<String> get animationQuality => $composableBuilder(
    column: $table.animationQuality,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nickname =>
      $composableBuilder(column: $table.nickname, builder: (column) => column);

  GeneratedColumn<String> get cloudSyncedEmail => $composableBuilder(
    column: $table.cloudSyncedEmail,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get screenAlwaysOn => $composableBuilder(
    column: $table.screenAlwaysOn,
    builder: (column) => column,
  );
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSettingsRow,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSettingsRow,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSettingsRow>,
          ),
          AppSettingsRow,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> theme = const Value.absent(),
                Value<String> mapStyle = const Value.absent(),
                Value<int> convertRate = const Value.absent(),
                Value<int> dailyGoalMinutes = const Value.absent(),
                Value<int> graceSeconds = const Value.absent(),
                Value<bool> lockScreenCountsAsDistraction =
                    const Value.absent(),
                Value<bool> focusModeSync = const Value.absent(),
                Value<bool> scheduleEnabled = const Value.absent(),
                Value<String> animationQuality = const Value.absent(),
                Value<String> nickname = const Value.absent(),
                Value<String?> cloudSyncedEmail = const Value.absent(),
                Value<String?> lastSyncedAt = const Value.absent(),
                Value<bool> screenAlwaysOn = const Value.absent(),
              }) => AppSettingsCompanion(
                id: id,
                theme: theme,
                mapStyle: mapStyle,
                convertRate: convertRate,
                dailyGoalMinutes: dailyGoalMinutes,
                graceSeconds: graceSeconds,
                lockScreenCountsAsDistraction: lockScreenCountsAsDistraction,
                focusModeSync: focusModeSync,
                scheduleEnabled: scheduleEnabled,
                animationQuality: animationQuality,
                nickname: nickname,
                cloudSyncedEmail: cloudSyncedEmail,
                lastSyncedAt: lastSyncedAt,
                screenAlwaysOn: screenAlwaysOn,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> theme = const Value.absent(),
                Value<String> mapStyle = const Value.absent(),
                Value<int> convertRate = const Value.absent(),
                Value<int> dailyGoalMinutes = const Value.absent(),
                Value<int> graceSeconds = const Value.absent(),
                Value<bool> lockScreenCountsAsDistraction =
                    const Value.absent(),
                Value<bool> focusModeSync = const Value.absent(),
                Value<bool> scheduleEnabled = const Value.absent(),
                Value<String> animationQuality = const Value.absent(),
                Value<String> nickname = const Value.absent(),
                Value<String?> cloudSyncedEmail = const Value.absent(),
                Value<String?> lastSyncedAt = const Value.absent(),
                Value<bool> screenAlwaysOn = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                id: id,
                theme: theme,
                mapStyle: mapStyle,
                convertRate: convertRate,
                dailyGoalMinutes: dailyGoalMinutes,
                graceSeconds: graceSeconds,
                lockScreenCountsAsDistraction: lockScreenCountsAsDistraction,
                focusModeSync: focusModeSync,
                scheduleEnabled: scheduleEnabled,
                animationQuality: animationQuality,
                nickname: nickname,
                cloudSyncedEmail: cloudSyncedEmail,
                lastSyncedAt: lastSyncedAt,
                screenAlwaysOn: screenAlwaysOn,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSettingsRow,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSettingsRow,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSettingsRow>,
      ),
      AppSettingsRow,
      PrefetchHooks Function()
    >;
typedef $$AppStateTableCreateCompanionBuilder =
    AppStateCompanion Function({
      Value<int> id,
      Value<bool> hasSeenOnboarding,
      Value<bool> isPro,
      Value<int> streakDays,
      Value<String> lastActiveDate,
      Value<String> lastTagId,
      Value<String> lastTimerMode,
      Value<String?> activeFocusSnapshot,
      Value<String> planStartedJson,
    });
typedef $$AppStateTableUpdateCompanionBuilder =
    AppStateCompanion Function({
      Value<int> id,
      Value<bool> hasSeenOnboarding,
      Value<bool> isPro,
      Value<int> streakDays,
      Value<String> lastActiveDate,
      Value<String> lastTagId,
      Value<String> lastTimerMode,
      Value<String?> activeFocusSnapshot,
      Value<String> planStartedJson,
    });

class $$AppStateTableFilterComposer
    extends Composer<_$AppDatabase, $AppStateTable> {
  $$AppStateTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasSeenOnboarding => $composableBuilder(
    column: $table.hasSeenOnboarding,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPro => $composableBuilder(
    column: $table.isPro,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get streakDays => $composableBuilder(
    column: $table.streakDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastActiveDate => $composableBuilder(
    column: $table.lastActiveDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastTagId => $composableBuilder(
    column: $table.lastTagId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastTimerMode => $composableBuilder(
    column: $table.lastTimerMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activeFocusSnapshot => $composableBuilder(
    column: $table.activeFocusSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get planStartedJson => $composableBuilder(
    column: $table.planStartedJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppStateTableOrderingComposer
    extends Composer<_$AppDatabase, $AppStateTable> {
  $$AppStateTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasSeenOnboarding => $composableBuilder(
    column: $table.hasSeenOnboarding,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPro => $composableBuilder(
    column: $table.isPro,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get streakDays => $composableBuilder(
    column: $table.streakDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastActiveDate => $composableBuilder(
    column: $table.lastActiveDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastTagId => $composableBuilder(
    column: $table.lastTagId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastTimerMode => $composableBuilder(
    column: $table.lastTimerMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activeFocusSnapshot => $composableBuilder(
    column: $table.activeFocusSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get planStartedJson => $composableBuilder(
    column: $table.planStartedJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppStateTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppStateTable> {
  $$AppStateTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get hasSeenOnboarding => $composableBuilder(
    column: $table.hasSeenOnboarding,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isPro =>
      $composableBuilder(column: $table.isPro, builder: (column) => column);

  GeneratedColumn<int> get streakDays => $composableBuilder(
    column: $table.streakDays,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastActiveDate => $composableBuilder(
    column: $table.lastActiveDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastTagId =>
      $composableBuilder(column: $table.lastTagId, builder: (column) => column);

  GeneratedColumn<String> get lastTimerMode => $composableBuilder(
    column: $table.lastTimerMode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get activeFocusSnapshot => $composableBuilder(
    column: $table.activeFocusSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<String> get planStartedJson => $composableBuilder(
    column: $table.planStartedJson,
    builder: (column) => column,
  );
}

class $$AppStateTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppStateTable,
          AppStateRow,
          $$AppStateTableFilterComposer,
          $$AppStateTableOrderingComposer,
          $$AppStateTableAnnotationComposer,
          $$AppStateTableCreateCompanionBuilder,
          $$AppStateTableUpdateCompanionBuilder,
          (
            AppStateRow,
            BaseReferences<_$AppDatabase, $AppStateTable, AppStateRow>,
          ),
          AppStateRow,
          PrefetchHooks Function()
        > {
  $$AppStateTableTableManager(_$AppDatabase db, $AppStateTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppStateTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppStateTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppStateTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> hasSeenOnboarding = const Value.absent(),
                Value<bool> isPro = const Value.absent(),
                Value<int> streakDays = const Value.absent(),
                Value<String> lastActiveDate = const Value.absent(),
                Value<String> lastTagId = const Value.absent(),
                Value<String> lastTimerMode = const Value.absent(),
                Value<String?> activeFocusSnapshot = const Value.absent(),
                Value<String> planStartedJson = const Value.absent(),
              }) => AppStateCompanion(
                id: id,
                hasSeenOnboarding: hasSeenOnboarding,
                isPro: isPro,
                streakDays: streakDays,
                lastActiveDate: lastActiveDate,
                lastTagId: lastTagId,
                lastTimerMode: lastTimerMode,
                activeFocusSnapshot: activeFocusSnapshot,
                planStartedJson: planStartedJson,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> hasSeenOnboarding = const Value.absent(),
                Value<bool> isPro = const Value.absent(),
                Value<int> streakDays = const Value.absent(),
                Value<String> lastActiveDate = const Value.absent(),
                Value<String> lastTagId = const Value.absent(),
                Value<String> lastTimerMode = const Value.absent(),
                Value<String?> activeFocusSnapshot = const Value.absent(),
                Value<String> planStartedJson = const Value.absent(),
              }) => AppStateCompanion.insert(
                id: id,
                hasSeenOnboarding: hasSeenOnboarding,
                isPro: isPro,
                streakDays: streakDays,
                lastActiveDate: lastActiveDate,
                lastTagId: lastTagId,
                lastTimerMode: lastTimerMode,
                activeFocusSnapshot: activeFocusSnapshot,
                planStartedJson: planStartedJson,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppStateTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppStateTable,
      AppStateRow,
      $$AppStateTableFilterComposer,
      $$AppStateTableOrderingComposer,
      $$AppStateTableAnnotationComposer,
      $$AppStateTableCreateCompanionBuilder,
      $$AppStateTableUpdateCompanionBuilder,
      (AppStateRow, BaseReferences<_$AppDatabase, $AppStateTable, AppStateRow>),
      AppStateRow,
      PrefetchHooks Function()
    >;
typedef $$CozyProfilesTableCreateCompanionBuilder =
    CozyProfilesCompanion Function({
      Value<int> id,
      Value<int> coins,
      Value<String> hatId,
      Value<String> hairId,
      Value<String> topColorId,
      Value<String> bottomColorId,
      Value<int> unopenedChests,
      Value<String?> lastDailyBonusDate,
      Value<int> seedVersion,
    });
typedef $$CozyProfilesTableUpdateCompanionBuilder =
    CozyProfilesCompanion Function({
      Value<int> id,
      Value<int> coins,
      Value<String> hatId,
      Value<String> hairId,
      Value<String> topColorId,
      Value<String> bottomColorId,
      Value<int> unopenedChests,
      Value<String?> lastDailyBonusDate,
      Value<int> seedVersion,
    });

class $$CozyProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $CozyProfilesTable> {
  $$CozyProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get coins => $composableBuilder(
    column: $table.coins,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hatId => $composableBuilder(
    column: $table.hatId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hairId => $composableBuilder(
    column: $table.hairId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get topColorId => $composableBuilder(
    column: $table.topColorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bottomColorId => $composableBuilder(
    column: $table.bottomColorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unopenedChests => $composableBuilder(
    column: $table.unopenedChests,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastDailyBonusDate => $composableBuilder(
    column: $table.lastDailyBonusDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seedVersion => $composableBuilder(
    column: $table.seedVersion,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CozyProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $CozyProfilesTable> {
  $$CozyProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get coins => $composableBuilder(
    column: $table.coins,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hatId => $composableBuilder(
    column: $table.hatId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hairId => $composableBuilder(
    column: $table.hairId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get topColorId => $composableBuilder(
    column: $table.topColorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bottomColorId => $composableBuilder(
    column: $table.bottomColorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unopenedChests => $composableBuilder(
    column: $table.unopenedChests,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastDailyBonusDate => $composableBuilder(
    column: $table.lastDailyBonusDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seedVersion => $composableBuilder(
    column: $table.seedVersion,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CozyProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CozyProfilesTable> {
  $$CozyProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get coins =>
      $composableBuilder(column: $table.coins, builder: (column) => column);

  GeneratedColumn<String> get hatId =>
      $composableBuilder(column: $table.hatId, builder: (column) => column);

  GeneratedColumn<String> get hairId =>
      $composableBuilder(column: $table.hairId, builder: (column) => column);

  GeneratedColumn<String> get topColorId => $composableBuilder(
    column: $table.topColorId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bottomColorId => $composableBuilder(
    column: $table.bottomColorId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get unopenedChests => $composableBuilder(
    column: $table.unopenedChests,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastDailyBonusDate => $composableBuilder(
    column: $table.lastDailyBonusDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get seedVersion => $composableBuilder(
    column: $table.seedVersion,
    builder: (column) => column,
  );
}

class $$CozyProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CozyProfilesTable,
          CozyProfileRow,
          $$CozyProfilesTableFilterComposer,
          $$CozyProfilesTableOrderingComposer,
          $$CozyProfilesTableAnnotationComposer,
          $$CozyProfilesTableCreateCompanionBuilder,
          $$CozyProfilesTableUpdateCompanionBuilder,
          (
            CozyProfileRow,
            BaseReferences<_$AppDatabase, $CozyProfilesTable, CozyProfileRow>,
          ),
          CozyProfileRow,
          PrefetchHooks Function()
        > {
  $$CozyProfilesTableTableManager(_$AppDatabase db, $CozyProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CozyProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CozyProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CozyProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> coins = const Value.absent(),
                Value<String> hatId = const Value.absent(),
                Value<String> hairId = const Value.absent(),
                Value<String> topColorId = const Value.absent(),
                Value<String> bottomColorId = const Value.absent(),
                Value<int> unopenedChests = const Value.absent(),
                Value<String?> lastDailyBonusDate = const Value.absent(),
                Value<int> seedVersion = const Value.absent(),
              }) => CozyProfilesCompanion(
                id: id,
                coins: coins,
                hatId: hatId,
                hairId: hairId,
                topColorId: topColorId,
                bottomColorId: bottomColorId,
                unopenedChests: unopenedChests,
                lastDailyBonusDate: lastDailyBonusDate,
                seedVersion: seedVersion,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> coins = const Value.absent(),
                Value<String> hatId = const Value.absent(),
                Value<String> hairId = const Value.absent(),
                Value<String> topColorId = const Value.absent(),
                Value<String> bottomColorId = const Value.absent(),
                Value<int> unopenedChests = const Value.absent(),
                Value<String?> lastDailyBonusDate = const Value.absent(),
                Value<int> seedVersion = const Value.absent(),
              }) => CozyProfilesCompanion.insert(
                id: id,
                coins: coins,
                hatId: hatId,
                hairId: hairId,
                topColorId: topColorId,
                bottomColorId: bottomColorId,
                unopenedChests: unopenedChests,
                lastDailyBonusDate: lastDailyBonusDate,
                seedVersion: seedVersion,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CozyProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CozyProfilesTable,
      CozyProfileRow,
      $$CozyProfilesTableFilterComposer,
      $$CozyProfilesTableOrderingComposer,
      $$CozyProfilesTableAnnotationComposer,
      $$CozyProfilesTableCreateCompanionBuilder,
      $$CozyProfilesTableUpdateCompanionBuilder,
      (
        CozyProfileRow,
        BaseReferences<_$AppDatabase, $CozyProfilesTable, CozyProfileRow>,
      ),
      CozyProfileRow,
      PrefetchHooks Function()
    >;
typedef $$CozyFurnitureTableCreateCompanionBuilder =
    CozyFurnitureCompanion Function({
      required String id,
      required String type,
      required int gx,
      required int gy,
      Value<int> orientation,
      Value<bool> isActive,
      Value<int> rowid,
    });
typedef $$CozyFurnitureTableUpdateCompanionBuilder =
    CozyFurnitureCompanion Function({
      Value<String> id,
      Value<String> type,
      Value<int> gx,
      Value<int> gy,
      Value<int> orientation,
      Value<bool> isActive,
      Value<int> rowid,
    });

class $$CozyFurnitureTableFilterComposer
    extends Composer<_$AppDatabase, $CozyFurnitureTable> {
  $$CozyFurnitureTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gx => $composableBuilder(
    column: $table.gx,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gy => $composableBuilder(
    column: $table.gy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orientation => $composableBuilder(
    column: $table.orientation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CozyFurnitureTableOrderingComposer
    extends Composer<_$AppDatabase, $CozyFurnitureTable> {
  $$CozyFurnitureTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gx => $composableBuilder(
    column: $table.gx,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gy => $composableBuilder(
    column: $table.gy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orientation => $composableBuilder(
    column: $table.orientation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CozyFurnitureTableAnnotationComposer
    extends Composer<_$AppDatabase, $CozyFurnitureTable> {
  $$CozyFurnitureTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get gx =>
      $composableBuilder(column: $table.gx, builder: (column) => column);

  GeneratedColumn<int> get gy =>
      $composableBuilder(column: $table.gy, builder: (column) => column);

  GeneratedColumn<int> get orientation => $composableBuilder(
    column: $table.orientation,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);
}

class $$CozyFurnitureTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CozyFurnitureTable,
          CozyFurnitureRow,
          $$CozyFurnitureTableFilterComposer,
          $$CozyFurnitureTableOrderingComposer,
          $$CozyFurnitureTableAnnotationComposer,
          $$CozyFurnitureTableCreateCompanionBuilder,
          $$CozyFurnitureTableUpdateCompanionBuilder,
          (
            CozyFurnitureRow,
            BaseReferences<
              _$AppDatabase,
              $CozyFurnitureTable,
              CozyFurnitureRow
            >,
          ),
          CozyFurnitureRow,
          PrefetchHooks Function()
        > {
  $$CozyFurnitureTableTableManager(_$AppDatabase db, $CozyFurnitureTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CozyFurnitureTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CozyFurnitureTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CozyFurnitureTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<int> gx = const Value.absent(),
                Value<int> gy = const Value.absent(),
                Value<int> orientation = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CozyFurnitureCompanion(
                id: id,
                type: type,
                gx: gx,
                gy: gy,
                orientation: orientation,
                isActive: isActive,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String type,
                required int gx,
                required int gy,
                Value<int> orientation = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CozyFurnitureCompanion.insert(
                id: id,
                type: type,
                gx: gx,
                gy: gy,
                orientation: orientation,
                isActive: isActive,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CozyFurnitureTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CozyFurnitureTable,
      CozyFurnitureRow,
      $$CozyFurnitureTableFilterComposer,
      $$CozyFurnitureTableOrderingComposer,
      $$CozyFurnitureTableAnnotationComposer,
      $$CozyFurnitureTableCreateCompanionBuilder,
      $$CozyFurnitureTableUpdateCompanionBuilder,
      (
        CozyFurnitureRow,
        BaseReferences<_$AppDatabase, $CozyFurnitureTable, CozyFurnitureRow>,
      ),
      CozyFurnitureRow,
      PrefetchHooks Function()
    >;
typedef $$CozyUnlockedCollectiblesTableCreateCompanionBuilder =
    CozyUnlockedCollectiblesCompanion Function({
      required String collectibleId,
      Value<int> rowid,
    });
typedef $$CozyUnlockedCollectiblesTableUpdateCompanionBuilder =
    CozyUnlockedCollectiblesCompanion Function({
      Value<String> collectibleId,
      Value<int> rowid,
    });

class $$CozyUnlockedCollectiblesTableFilterComposer
    extends Composer<_$AppDatabase, $CozyUnlockedCollectiblesTable> {
  $$CozyUnlockedCollectiblesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get collectibleId => $composableBuilder(
    column: $table.collectibleId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CozyUnlockedCollectiblesTableOrderingComposer
    extends Composer<_$AppDatabase, $CozyUnlockedCollectiblesTable> {
  $$CozyUnlockedCollectiblesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get collectibleId => $composableBuilder(
    column: $table.collectibleId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CozyUnlockedCollectiblesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CozyUnlockedCollectiblesTable> {
  $$CozyUnlockedCollectiblesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get collectibleId => $composableBuilder(
    column: $table.collectibleId,
    builder: (column) => column,
  );
}

class $$CozyUnlockedCollectiblesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CozyUnlockedCollectiblesTable,
          CozyUnlockedCollectibleRow,
          $$CozyUnlockedCollectiblesTableFilterComposer,
          $$CozyUnlockedCollectiblesTableOrderingComposer,
          $$CozyUnlockedCollectiblesTableAnnotationComposer,
          $$CozyUnlockedCollectiblesTableCreateCompanionBuilder,
          $$CozyUnlockedCollectiblesTableUpdateCompanionBuilder,
          (
            CozyUnlockedCollectibleRow,
            BaseReferences<
              _$AppDatabase,
              $CozyUnlockedCollectiblesTable,
              CozyUnlockedCollectibleRow
            >,
          ),
          CozyUnlockedCollectibleRow,
          PrefetchHooks Function()
        > {
  $$CozyUnlockedCollectiblesTableTableManager(
    _$AppDatabase db,
    $CozyUnlockedCollectiblesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CozyUnlockedCollectiblesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$CozyUnlockedCollectiblesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CozyUnlockedCollectiblesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> collectibleId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CozyUnlockedCollectiblesCompanion(
                collectibleId: collectibleId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String collectibleId,
                Value<int> rowid = const Value.absent(),
              }) => CozyUnlockedCollectiblesCompanion.insert(
                collectibleId: collectibleId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CozyUnlockedCollectiblesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CozyUnlockedCollectiblesTable,
      CozyUnlockedCollectibleRow,
      $$CozyUnlockedCollectiblesTableFilterComposer,
      $$CozyUnlockedCollectiblesTableOrderingComposer,
      $$CozyUnlockedCollectiblesTableAnnotationComposer,
      $$CozyUnlockedCollectiblesTableCreateCompanionBuilder,
      $$CozyUnlockedCollectiblesTableUpdateCompanionBuilder,
      (
        CozyUnlockedCollectibleRow,
        BaseReferences<
          _$AppDatabase,
          $CozyUnlockedCollectiblesTable,
          CozyUnlockedCollectibleRow
        >,
      ),
      CozyUnlockedCollectibleRow,
      PrefetchHooks Function()
    >;
typedef $$CozyDiaryEntriesTableCreateCompanionBuilder =
    CozyDiaryEntriesCompanion Function({
      Value<int> id,
      required String title,
      required String content,
      required String mood,
      required String createdAt,
      required String updatedAt,
    });
typedef $$CozyDiaryEntriesTableUpdateCompanionBuilder =
    CozyDiaryEntriesCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<String> content,
      Value<String> mood,
      Value<String> createdAt,
      Value<String> updatedAt,
    });

class $$CozyDiaryEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $CozyDiaryEntriesTable> {
  $$CozyDiaryEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mood => $composableBuilder(
    column: $table.mood,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CozyDiaryEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CozyDiaryEntriesTable> {
  $$CozyDiaryEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mood => $composableBuilder(
    column: $table.mood,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CozyDiaryEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CozyDiaryEntriesTable> {
  $$CozyDiaryEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get mood =>
      $composableBuilder(column: $table.mood, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$CozyDiaryEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CozyDiaryEntriesTable,
          CozyDiaryEntryRow,
          $$CozyDiaryEntriesTableFilterComposer,
          $$CozyDiaryEntriesTableOrderingComposer,
          $$CozyDiaryEntriesTableAnnotationComposer,
          $$CozyDiaryEntriesTableCreateCompanionBuilder,
          $$CozyDiaryEntriesTableUpdateCompanionBuilder,
          (
            CozyDiaryEntryRow,
            BaseReferences<
              _$AppDatabase,
              $CozyDiaryEntriesTable,
              CozyDiaryEntryRow
            >,
          ),
          CozyDiaryEntryRow,
          PrefetchHooks Function()
        > {
  $$CozyDiaryEntriesTableTableManager(
    _$AppDatabase db,
    $CozyDiaryEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CozyDiaryEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CozyDiaryEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CozyDiaryEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String> mood = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
              }) => CozyDiaryEntriesCompanion(
                id: id,
                title: title,
                content: content,
                mood: mood,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                required String content,
                required String mood,
                required String createdAt,
                required String updatedAt,
              }) => CozyDiaryEntriesCompanion.insert(
                id: id,
                title: title,
                content: content,
                mood: mood,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CozyDiaryEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CozyDiaryEntriesTable,
      CozyDiaryEntryRow,
      $$CozyDiaryEntriesTableFilterComposer,
      $$CozyDiaryEntriesTableOrderingComposer,
      $$CozyDiaryEntriesTableAnnotationComposer,
      $$CozyDiaryEntriesTableCreateCompanionBuilder,
      $$CozyDiaryEntriesTableUpdateCompanionBuilder,
      (
        CozyDiaryEntryRow,
        BaseReferences<
          _$AppDatabase,
          $CozyDiaryEntriesTable,
          CozyDiaryEntryRow
        >,
      ),
      CozyDiaryEntryRow,
      PrefetchHooks Function()
    >;
typedef $$PlanBlocksTableCreateCompanionBuilder =
    PlanBlocksCompanion Function({
      required String id,
      Value<String> kind,
      required int weekday,
      Value<int?> startMinute,
      required int durationMinutes,
      Value<String?> tagId,
      Value<String?> groupId,
      Value<bool> enabled,
      required String createdAt,
      Value<bool> done,
      Value<int> rowid,
    });
typedef $$PlanBlocksTableUpdateCompanionBuilder =
    PlanBlocksCompanion Function({
      Value<String> id,
      Value<String> kind,
      Value<int> weekday,
      Value<int?> startMinute,
      Value<int> durationMinutes,
      Value<String?> tagId,
      Value<String?> groupId,
      Value<bool> enabled,
      Value<String> createdAt,
      Value<bool> done,
      Value<int> rowid,
    });

class $$PlanBlocksTableFilterComposer
    extends Composer<_$AppDatabase, $PlanBlocksTable> {
  $$PlanBlocksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weekday => $composableBuilder(
    column: $table.weekday,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startMinute => $composableBuilder(
    column: $table.startMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tagId => $composableBuilder(
    column: $table.tagId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get done => $composableBuilder(
    column: $table.done,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlanBlocksTableOrderingComposer
    extends Composer<_$AppDatabase, $PlanBlocksTable> {
  $$PlanBlocksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekday => $composableBuilder(
    column: $table.weekday,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startMinute => $composableBuilder(
    column: $table.startMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tagId => $composableBuilder(
    column: $table.tagId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get done => $composableBuilder(
    column: $table.done,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlanBlocksTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlanBlocksTable> {
  $$PlanBlocksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get weekday =>
      $composableBuilder(column: $table.weekday, builder: (column) => column);

  GeneratedColumn<int> get startMinute => $composableBuilder(
    column: $table.startMinute,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tagId =>
      $composableBuilder(column: $table.tagId, builder: (column) => column);

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get done =>
      $composableBuilder(column: $table.done, builder: (column) => column);
}

class $$PlanBlocksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlanBlocksTable,
          PlanBlockRow,
          $$PlanBlocksTableFilterComposer,
          $$PlanBlocksTableOrderingComposer,
          $$PlanBlocksTableAnnotationComposer,
          $$PlanBlocksTableCreateCompanionBuilder,
          $$PlanBlocksTableUpdateCompanionBuilder,
          (
            PlanBlockRow,
            BaseReferences<_$AppDatabase, $PlanBlocksTable, PlanBlockRow>,
          ),
          PlanBlockRow,
          PrefetchHooks Function()
        > {
  $$PlanBlocksTableTableManager(_$AppDatabase db, $PlanBlocksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlanBlocksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlanBlocksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlanBlocksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> weekday = const Value.absent(),
                Value<int?> startMinute = const Value.absent(),
                Value<int> durationMinutes = const Value.absent(),
                Value<String?> tagId = const Value.absent(),
                Value<String?> groupId = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<bool> done = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlanBlocksCompanion(
                id: id,
                kind: kind,
                weekday: weekday,
                startMinute: startMinute,
                durationMinutes: durationMinutes,
                tagId: tagId,
                groupId: groupId,
                enabled: enabled,
                createdAt: createdAt,
                done: done,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String> kind = const Value.absent(),
                required int weekday,
                Value<int?> startMinute = const Value.absent(),
                required int durationMinutes,
                Value<String?> tagId = const Value.absent(),
                Value<String?> groupId = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                required String createdAt,
                Value<bool> done = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlanBlocksCompanion.insert(
                id: id,
                kind: kind,
                weekday: weekday,
                startMinute: startMinute,
                durationMinutes: durationMinutes,
                tagId: tagId,
                groupId: groupId,
                enabled: enabled,
                createdAt: createdAt,
                done: done,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlanBlocksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlanBlocksTable,
      PlanBlockRow,
      $$PlanBlocksTableFilterComposer,
      $$PlanBlocksTableOrderingComposer,
      $$PlanBlocksTableAnnotationComposer,
      $$PlanBlocksTableCreateCompanionBuilder,
      $$PlanBlocksTableUpdateCompanionBuilder,
      (
        PlanBlockRow,
        BaseReferences<_$AppDatabase, $PlanBlocksTable, PlanBlockRow>,
      ),
      PlanBlockRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$TreksTableTableManager get treks =>
      $$TreksTableTableManager(_db, _db.treks);
  $$FocusSessionsTableTableManager get focusSessions =>
      $$FocusSessionsTableTableManager(_db, _db.focusSessions);
  $$JournalEntriesTableTableManager get journalEntries =>
      $$JournalEntriesTableTableManager(_db, _db.journalEntries);
  $$TripPhotosTableTableManager get tripPhotos =>
      $$TripPhotosTableTableManager(_db, _db.tripPhotos);
  $$UnlockedEncountersTableTableManager get unlockedEncounters =>
      $$UnlockedEncountersTableTableManager(_db, _db.unlockedEncounters);
  $$FocusTagsTableTableManager get focusTags =>
      $$FocusTagsTableTableManager(_db, _db.focusTags);
  $$UnlockedRoutesTableTableManager get unlockedRoutes =>
      $$UnlockedRoutesTableTableManager(_db, _db.unlockedRoutes);
  $$SouvenirsTableTableManager get souvenirs =>
      $$SouvenirsTableTableManager(_db, _db.souvenirs);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$AppStateTableTableManager get appState =>
      $$AppStateTableTableManager(_db, _db.appState);
  $$CozyProfilesTableTableManager get cozyProfiles =>
      $$CozyProfilesTableTableManager(_db, _db.cozyProfiles);
  $$CozyFurnitureTableTableManager get cozyFurniture =>
      $$CozyFurnitureTableTableManager(_db, _db.cozyFurniture);
  $$CozyUnlockedCollectiblesTableTableManager get cozyUnlockedCollectibles =>
      $$CozyUnlockedCollectiblesTableTableManager(
        _db,
        _db.cozyUnlockedCollectibles,
      );
  $$CozyDiaryEntriesTableTableManager get cozyDiaryEntries =>
      $$CozyDiaryEntriesTableTableManager(_db, _db.cozyDiaryEntries);
  $$PlanBlocksTableTableManager get planBlocks =>
      $$PlanBlocksTableTableManager(_db, _db.planBlocks);
}
