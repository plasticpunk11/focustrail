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
  static const VerificationMeta _planOccurrenceIdMeta = const VerificationMeta(
    'planOccurrenceId',
  );
  @override
  late final GeneratedColumn<String> planOccurrenceId = GeneratedColumn<String>(
    'plan_occurrence_id',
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
    planOccurrenceId,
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
    if (data.containsKey('plan_occurrence_id')) {
      context.handle(
        _planOccurrenceIdMeta,
        planOccurrenceId.isAcceptableOrUnknown(
          data['plan_occurrence_id']!,
          _planOccurrenceIdMeta,
        ),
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
      planOccurrenceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_occurrence_id'],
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
  final String? planOccurrenceId;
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
    this.planOccurrenceId,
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
    if (!nullToAbsent || planOccurrenceId != null) {
      map['plan_occurrence_id'] = Variable<String>(planOccurrenceId);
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
      planOccurrenceId: planOccurrenceId == null && nullToAbsent
          ? const Value.absent()
          : Value(planOccurrenceId),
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
      planOccurrenceId: serializer.fromJson<String?>(json['planOccurrenceId']),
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
      'planOccurrenceId': serializer.toJson<String?>(planOccurrenceId),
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
    Value<String?> planOccurrenceId = const Value.absent(),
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
    planOccurrenceId: planOccurrenceId.present
        ? planOccurrenceId.value
        : this.planOccurrenceId,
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
      planOccurrenceId: data.planOccurrenceId.present
          ? data.planOccurrenceId.value
          : this.planOccurrenceId,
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
          ..write('planOccurrenceId: $planOccurrenceId, ')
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
    planOccurrenceId,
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
          other.planOccurrenceId == this.planOccurrenceId &&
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
  final Value<String?> planOccurrenceId;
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
    this.planOccurrenceId = const Value.absent(),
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
    this.planOccurrenceId = const Value.absent(),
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
    Expression<String>? planOccurrenceId,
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
      if (planOccurrenceId != null) 'plan_occurrence_id': planOccurrenceId,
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
    Value<String?>? planOccurrenceId,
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
      planOccurrenceId: planOccurrenceId ?? this.planOccurrenceId,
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
    if (planOccurrenceId.present) {
      map['plan_occurrence_id'] = Variable<String>(planOccurrenceId.value);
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
          ..write('planOccurrenceId: $planOccurrenceId, ')
          ..write('timerMode: $timerMode, ')
          ..write('plannedSeconds: $plannedSeconds, ')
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
  static const VerificationMeta _colorKeyMeta = const VerificationMeta(
    'colorKey',
  );
  @override
  late final GeneratedColumn<String> colorKey = GeneratedColumn<String>(
    'color_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('obsidian'),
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
  static const VerificationMeta _archivedAtMeta = const VerificationMeta(
    'archivedAt',
  );
  @override
  late final GeneratedColumn<String> archivedAt = GeneratedColumn<String>(
    'archived_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    iconKey,
    colorKey,
    isCustom,
    sortOrder,
    archivedAt,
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
    if (data.containsKey('color_key')) {
      context.handle(
        _colorKeyMeta,
        colorKey.isAcceptableOrUnknown(data['color_key']!, _colorKeyMeta),
      );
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
    if (data.containsKey('archived_at')) {
      context.handle(
        _archivedAtMeta,
        archivedAt.isAcceptableOrUnknown(data['archived_at']!, _archivedAtMeta),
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
      colorKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color_key'],
      )!,
      isCustom: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_custom'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      archivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}archived_at'],
      ),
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

  /// 分类色键：obsidian / cobalt / moss / amber / rose / violet。
  final String colorKey;
  final bool isCustom;
  final int sortOrder;

  /// 非空 = 已归档（软删除），历史会话仍可解析。
  final String? archivedAt;
  const FocusTagRow({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.colorKey,
    required this.isCustom,
    required this.sortOrder,
    this.archivedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['icon_key'] = Variable<String>(iconKey);
    map['color_key'] = Variable<String>(colorKey);
    map['is_custom'] = Variable<bool>(isCustom);
    map['sort_order'] = Variable<int>(sortOrder);
    if (!nullToAbsent || archivedAt != null) {
      map['archived_at'] = Variable<String>(archivedAt);
    }
    return map;
  }

  FocusTagsCompanion toCompanion(bool nullToAbsent) {
    return FocusTagsCompanion(
      id: Value(id),
      name: Value(name),
      iconKey: Value(iconKey),
      colorKey: Value(colorKey),
      isCustom: Value(isCustom),
      sortOrder: Value(sortOrder),
      archivedAt: archivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAt),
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
      colorKey: serializer.fromJson<String>(json['colorKey']),
      isCustom: serializer.fromJson<bool>(json['isCustom']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      archivedAt: serializer.fromJson<String?>(json['archivedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'iconKey': serializer.toJson<String>(iconKey),
      'colorKey': serializer.toJson<String>(colorKey),
      'isCustom': serializer.toJson<bool>(isCustom),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'archivedAt': serializer.toJson<String?>(archivedAt),
    };
  }

  FocusTagRow copyWith({
    String? id,
    String? name,
    String? iconKey,
    String? colorKey,
    bool? isCustom,
    int? sortOrder,
    Value<String?> archivedAt = const Value.absent(),
  }) => FocusTagRow(
    id: id ?? this.id,
    name: name ?? this.name,
    iconKey: iconKey ?? this.iconKey,
    colorKey: colorKey ?? this.colorKey,
    isCustom: isCustom ?? this.isCustom,
    sortOrder: sortOrder ?? this.sortOrder,
    archivedAt: archivedAt.present ? archivedAt.value : this.archivedAt,
  );
  FocusTagRow copyWithCompanion(FocusTagsCompanion data) {
    return FocusTagRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      iconKey: data.iconKey.present ? data.iconKey.value : this.iconKey,
      colorKey: data.colorKey.present ? data.colorKey.value : this.colorKey,
      isCustom: data.isCustom.present ? data.isCustom.value : this.isCustom,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      archivedAt: data.archivedAt.present
          ? data.archivedAt.value
          : this.archivedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FocusTagRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('iconKey: $iconKey, ')
          ..write('colorKey: $colorKey, ')
          ..write('isCustom: $isCustom, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('archivedAt: $archivedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, iconKey, colorKey, isCustom, sortOrder, archivedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FocusTagRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.iconKey == this.iconKey &&
          other.colorKey == this.colorKey &&
          other.isCustom == this.isCustom &&
          other.sortOrder == this.sortOrder &&
          other.archivedAt == this.archivedAt);
}

class FocusTagsCompanion extends UpdateCompanion<FocusTagRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> iconKey;
  final Value<String> colorKey;
  final Value<bool> isCustom;
  final Value<int> sortOrder;
  final Value<String?> archivedAt;
  final Value<int> rowid;
  const FocusTagsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.iconKey = const Value.absent(),
    this.colorKey = const Value.absent(),
    this.isCustom = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FocusTagsCompanion.insert({
    required String id,
    required String name,
    required String iconKey,
    this.colorKey = const Value.absent(),
    this.isCustom = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       iconKey = Value(iconKey);
  static Insertable<FocusTagRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? iconKey,
    Expression<String>? colorKey,
    Expression<bool>? isCustom,
    Expression<int>? sortOrder,
    Expression<String>? archivedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (iconKey != null) 'icon_key': iconKey,
      if (colorKey != null) 'color_key': colorKey,
      if (isCustom != null) 'is_custom': isCustom,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (archivedAt != null) 'archived_at': archivedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FocusTagsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? iconKey,
    Value<String>? colorKey,
    Value<bool>? isCustom,
    Value<int>? sortOrder,
    Value<String?>? archivedAt,
    Value<int>? rowid,
  }) {
    return FocusTagsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      iconKey: iconKey ?? this.iconKey,
      colorKey: colorKey ?? this.colorKey,
      isCustom: isCustom ?? this.isCustom,
      sortOrder: sortOrder ?? this.sortOrder,
      archivedAt: archivedAt ?? this.archivedAt,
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
    if (colorKey.present) {
      map['color_key'] = Variable<String>(colorKey.value);
    }
    if (isCustom.present) {
      map['is_custom'] = Variable<bool>(isCustom.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (archivedAt.present) {
      map['archived_at'] = Variable<String>(archivedAt.value);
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
          ..write('colorKey: $colorKey, ')
          ..write('isCustom: $isCustom, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('archivedAt: $archivedAt, ')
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

class $JournalPagesTable extends JournalPages
    with TableInfo<$JournalPagesTable, JournalPageRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $JournalPagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tripIdMeta = const VerificationMeta('tripId');
  @override
  late final GeneratedColumn<String> tripId = GeneratedColumn<String>(
    'trip_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tripTitleMeta = const VerificationMeta(
    'tripTitle',
  );
  @override
  late final GeneratedColumn<String> tripTitle = GeneratedColumn<String>(
    'trip_title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _locationMeta = const VerificationMeta(
    'location',
  );
  @override
  late final GeneratedColumn<String> location = GeneratedColumn<String>(
    'location',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateLabelMeta = const VerificationMeta(
    'dateLabel',
  );
  @override
  late final GeneratedColumn<String> dateLabel = GeneratedColumn<String>(
    'date_label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _templateIdMeta = const VerificationMeta(
    'templateId',
  );
  @override
  late final GeneratedColumn<String> templateId = GeneratedColumn<String>(
    'template_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _styleVariantMeta = const VerificationMeta(
    'styleVariant',
  );
  @override
  late final GeneratedColumn<int> styleVariant = GeneratedColumn<int>(
    'style_variant',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _tripSnapshotJsonMeta = const VerificationMeta(
    'tripSnapshotJson',
  );
  @override
  late final GeneratedColumn<String> tripSnapshotJson = GeneratedColumn<String>(
    'trip_snapshot_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _paperStyleMeta = const VerificationMeta(
    'paperStyle',
  );
  @override
  late final GeneratedColumn<String> paperStyle = GeneratedColumn<String>(
    'paper_style',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fontStyleMeta = const VerificationMeta(
    'fontStyle',
  );
  @override
  late final GeneratedColumn<String> fontStyle = GeneratedColumn<String>(
    'font_style',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _elementsJsonMeta = const VerificationMeta(
    'elementsJson',
  );
  @override
  late final GeneratedColumn<String> elementsJson = GeneratedColumn<String>(
    'elements_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _strokesJsonMeta = const VerificationMeta(
    'strokesJson',
  );
  @override
  late final GeneratedColumn<String> strokesJson = GeneratedColumn<String>(
    'strokes_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _savedAtMsMeta = const VerificationMeta(
    'savedAtMs',
  );
  @override
  late final GeneratedColumn<int> savedAtMs = GeneratedColumn<int>(
    'saved_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tripId,
    tripTitle,
    location,
    dateLabel,
    templateId,
    styleVariant,
    tripSnapshotJson,
    paperStyle,
    fontStyle,
    elementsJson,
    strokesJson,
    savedAtMs,
    updatedAtMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'journal_pages';
  @override
  VerificationContext validateIntegrity(
    Insertable<JournalPageRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('trip_id')) {
      context.handle(
        _tripIdMeta,
        tripId.isAcceptableOrUnknown(data['trip_id']!, _tripIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tripIdMeta);
    }
    if (data.containsKey('trip_title')) {
      context.handle(
        _tripTitleMeta,
        tripTitle.isAcceptableOrUnknown(data['trip_title']!, _tripTitleMeta),
      );
    } else if (isInserting) {
      context.missing(_tripTitleMeta);
    }
    if (data.containsKey('location')) {
      context.handle(
        _locationMeta,
        location.isAcceptableOrUnknown(data['location']!, _locationMeta),
      );
    } else if (isInserting) {
      context.missing(_locationMeta);
    }
    if (data.containsKey('date_label')) {
      context.handle(
        _dateLabelMeta,
        dateLabel.isAcceptableOrUnknown(data['date_label']!, _dateLabelMeta),
      );
    } else if (isInserting) {
      context.missing(_dateLabelMeta);
    }
    if (data.containsKey('template_id')) {
      context.handle(
        _templateIdMeta,
        templateId.isAcceptableOrUnknown(data['template_id']!, _templateIdMeta),
      );
    } else if (isInserting) {
      context.missing(_templateIdMeta);
    }
    if (data.containsKey('style_variant')) {
      context.handle(
        _styleVariantMeta,
        styleVariant.isAcceptableOrUnknown(
          data['style_variant']!,
          _styleVariantMeta,
        ),
      );
    }
    if (data.containsKey('trip_snapshot_json')) {
      context.handle(
        _tripSnapshotJsonMeta,
        tripSnapshotJson.isAcceptableOrUnknown(
          data['trip_snapshot_json']!,
          _tripSnapshotJsonMeta,
        ),
      );
    }
    if (data.containsKey('paper_style')) {
      context.handle(
        _paperStyleMeta,
        paperStyle.isAcceptableOrUnknown(data['paper_style']!, _paperStyleMeta),
      );
    } else if (isInserting) {
      context.missing(_paperStyleMeta);
    }
    if (data.containsKey('font_style')) {
      context.handle(
        _fontStyleMeta,
        fontStyle.isAcceptableOrUnknown(data['font_style']!, _fontStyleMeta),
      );
    } else if (isInserting) {
      context.missing(_fontStyleMeta);
    }
    if (data.containsKey('elements_json')) {
      context.handle(
        _elementsJsonMeta,
        elementsJson.isAcceptableOrUnknown(
          data['elements_json']!,
          _elementsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_elementsJsonMeta);
    }
    if (data.containsKey('strokes_json')) {
      context.handle(
        _strokesJsonMeta,
        strokesJson.isAcceptableOrUnknown(
          data['strokes_json']!,
          _strokesJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_strokesJsonMeta);
    }
    if (data.containsKey('saved_at_ms')) {
      context.handle(
        _savedAtMsMeta,
        savedAtMs.isAcceptableOrUnknown(data['saved_at_ms']!, _savedAtMsMeta),
      );
    } else if (isInserting) {
      context.missing(_savedAtMsMeta);
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  JournalPageRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return JournalPageRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      tripId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trip_id'],
      )!,
      tripTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trip_title'],
      )!,
      location: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location'],
      )!,
      dateLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_label'],
      )!,
      templateId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}template_id'],
      )!,
      styleVariant: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}style_variant'],
      )!,
      tripSnapshotJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trip_snapshot_json'],
      ),
      paperStyle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}paper_style'],
      )!,
      fontStyle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}font_style'],
      )!,
      elementsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}elements_json'],
      )!,
      strokesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}strokes_json'],
      )!,
      savedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}saved_at_ms'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
    );
  }

  @override
  $JournalPagesTable createAlias(String alias) {
    return $JournalPagesTable(attachedDatabase, alias);
  }
}

class JournalPageRow extends DataClass implements Insertable<JournalPageRow> {
  final String id;
  final String tripId;
  final String tripTitle;
  final String location;
  final String dateLabel;
  final String templateId;
  final int styleVariant;
  final String? tripSnapshotJson;
  final String paperStyle;
  final String fontStyle;
  final String elementsJson;
  final String strokesJson;
  final int savedAtMs;
  final int updatedAtMs;
  const JournalPageRow({
    required this.id,
    required this.tripId,
    required this.tripTitle,
    required this.location,
    required this.dateLabel,
    required this.templateId,
    required this.styleVariant,
    this.tripSnapshotJson,
    required this.paperStyle,
    required this.fontStyle,
    required this.elementsJson,
    required this.strokesJson,
    required this.savedAtMs,
    required this.updatedAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['trip_id'] = Variable<String>(tripId);
    map['trip_title'] = Variable<String>(tripTitle);
    map['location'] = Variable<String>(location);
    map['date_label'] = Variable<String>(dateLabel);
    map['template_id'] = Variable<String>(templateId);
    map['style_variant'] = Variable<int>(styleVariant);
    if (!nullToAbsent || tripSnapshotJson != null) {
      map['trip_snapshot_json'] = Variable<String>(tripSnapshotJson);
    }
    map['paper_style'] = Variable<String>(paperStyle);
    map['font_style'] = Variable<String>(fontStyle);
    map['elements_json'] = Variable<String>(elementsJson);
    map['strokes_json'] = Variable<String>(strokesJson);
    map['saved_at_ms'] = Variable<int>(savedAtMs);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    return map;
  }

  JournalPagesCompanion toCompanion(bool nullToAbsent) {
    return JournalPagesCompanion(
      id: Value(id),
      tripId: Value(tripId),
      tripTitle: Value(tripTitle),
      location: Value(location),
      dateLabel: Value(dateLabel),
      templateId: Value(templateId),
      styleVariant: Value(styleVariant),
      tripSnapshotJson: tripSnapshotJson == null && nullToAbsent
          ? const Value.absent()
          : Value(tripSnapshotJson),
      paperStyle: Value(paperStyle),
      fontStyle: Value(fontStyle),
      elementsJson: Value(elementsJson),
      strokesJson: Value(strokesJson),
      savedAtMs: Value(savedAtMs),
      updatedAtMs: Value(updatedAtMs),
    );
  }

  factory JournalPageRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return JournalPageRow(
      id: serializer.fromJson<String>(json['id']),
      tripId: serializer.fromJson<String>(json['tripId']),
      tripTitle: serializer.fromJson<String>(json['tripTitle']),
      location: serializer.fromJson<String>(json['location']),
      dateLabel: serializer.fromJson<String>(json['dateLabel']),
      templateId: serializer.fromJson<String>(json['templateId']),
      styleVariant: serializer.fromJson<int>(json['styleVariant']),
      tripSnapshotJson: serializer.fromJson<String?>(json['tripSnapshotJson']),
      paperStyle: serializer.fromJson<String>(json['paperStyle']),
      fontStyle: serializer.fromJson<String>(json['fontStyle']),
      elementsJson: serializer.fromJson<String>(json['elementsJson']),
      strokesJson: serializer.fromJson<String>(json['strokesJson']),
      savedAtMs: serializer.fromJson<int>(json['savedAtMs']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'tripId': serializer.toJson<String>(tripId),
      'tripTitle': serializer.toJson<String>(tripTitle),
      'location': serializer.toJson<String>(location),
      'dateLabel': serializer.toJson<String>(dateLabel),
      'templateId': serializer.toJson<String>(templateId),
      'styleVariant': serializer.toJson<int>(styleVariant),
      'tripSnapshotJson': serializer.toJson<String?>(tripSnapshotJson),
      'paperStyle': serializer.toJson<String>(paperStyle),
      'fontStyle': serializer.toJson<String>(fontStyle),
      'elementsJson': serializer.toJson<String>(elementsJson),
      'strokesJson': serializer.toJson<String>(strokesJson),
      'savedAtMs': serializer.toJson<int>(savedAtMs),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
    };
  }

  JournalPageRow copyWith({
    String? id,
    String? tripId,
    String? tripTitle,
    String? location,
    String? dateLabel,
    String? templateId,
    int? styleVariant,
    Value<String?> tripSnapshotJson = const Value.absent(),
    String? paperStyle,
    String? fontStyle,
    String? elementsJson,
    String? strokesJson,
    int? savedAtMs,
    int? updatedAtMs,
  }) => JournalPageRow(
    id: id ?? this.id,
    tripId: tripId ?? this.tripId,
    tripTitle: tripTitle ?? this.tripTitle,
    location: location ?? this.location,
    dateLabel: dateLabel ?? this.dateLabel,
    templateId: templateId ?? this.templateId,
    styleVariant: styleVariant ?? this.styleVariant,
    tripSnapshotJson: tripSnapshotJson.present
        ? tripSnapshotJson.value
        : this.tripSnapshotJson,
    paperStyle: paperStyle ?? this.paperStyle,
    fontStyle: fontStyle ?? this.fontStyle,
    elementsJson: elementsJson ?? this.elementsJson,
    strokesJson: strokesJson ?? this.strokesJson,
    savedAtMs: savedAtMs ?? this.savedAtMs,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
  );
  JournalPageRow copyWithCompanion(JournalPagesCompanion data) {
    return JournalPageRow(
      id: data.id.present ? data.id.value : this.id,
      tripId: data.tripId.present ? data.tripId.value : this.tripId,
      tripTitle: data.tripTitle.present ? data.tripTitle.value : this.tripTitle,
      location: data.location.present ? data.location.value : this.location,
      dateLabel: data.dateLabel.present ? data.dateLabel.value : this.dateLabel,
      templateId: data.templateId.present
          ? data.templateId.value
          : this.templateId,
      styleVariant: data.styleVariant.present
          ? data.styleVariant.value
          : this.styleVariant,
      tripSnapshotJson: data.tripSnapshotJson.present
          ? data.tripSnapshotJson.value
          : this.tripSnapshotJson,
      paperStyle: data.paperStyle.present
          ? data.paperStyle.value
          : this.paperStyle,
      fontStyle: data.fontStyle.present ? data.fontStyle.value : this.fontStyle,
      elementsJson: data.elementsJson.present
          ? data.elementsJson.value
          : this.elementsJson,
      strokesJson: data.strokesJson.present
          ? data.strokesJson.value
          : this.strokesJson,
      savedAtMs: data.savedAtMs.present ? data.savedAtMs.value : this.savedAtMs,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('JournalPageRow(')
          ..write('id: $id, ')
          ..write('tripId: $tripId, ')
          ..write('tripTitle: $tripTitle, ')
          ..write('location: $location, ')
          ..write('dateLabel: $dateLabel, ')
          ..write('templateId: $templateId, ')
          ..write('styleVariant: $styleVariant, ')
          ..write('tripSnapshotJson: $tripSnapshotJson, ')
          ..write('paperStyle: $paperStyle, ')
          ..write('fontStyle: $fontStyle, ')
          ..write('elementsJson: $elementsJson, ')
          ..write('strokesJson: $strokesJson, ')
          ..write('savedAtMs: $savedAtMs, ')
          ..write('updatedAtMs: $updatedAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    tripId,
    tripTitle,
    location,
    dateLabel,
    templateId,
    styleVariant,
    tripSnapshotJson,
    paperStyle,
    fontStyle,
    elementsJson,
    strokesJson,
    savedAtMs,
    updatedAtMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is JournalPageRow &&
          other.id == this.id &&
          other.tripId == this.tripId &&
          other.tripTitle == this.tripTitle &&
          other.location == this.location &&
          other.dateLabel == this.dateLabel &&
          other.templateId == this.templateId &&
          other.styleVariant == this.styleVariant &&
          other.tripSnapshotJson == this.tripSnapshotJson &&
          other.paperStyle == this.paperStyle &&
          other.fontStyle == this.fontStyle &&
          other.elementsJson == this.elementsJson &&
          other.strokesJson == this.strokesJson &&
          other.savedAtMs == this.savedAtMs &&
          other.updatedAtMs == this.updatedAtMs);
}

class JournalPagesCompanion extends UpdateCompanion<JournalPageRow> {
  final Value<String> id;
  final Value<String> tripId;
  final Value<String> tripTitle;
  final Value<String> location;
  final Value<String> dateLabel;
  final Value<String> templateId;
  final Value<int> styleVariant;
  final Value<String?> tripSnapshotJson;
  final Value<String> paperStyle;
  final Value<String> fontStyle;
  final Value<String> elementsJson;
  final Value<String> strokesJson;
  final Value<int> savedAtMs;
  final Value<int> updatedAtMs;
  final Value<int> rowid;
  const JournalPagesCompanion({
    this.id = const Value.absent(),
    this.tripId = const Value.absent(),
    this.tripTitle = const Value.absent(),
    this.location = const Value.absent(),
    this.dateLabel = const Value.absent(),
    this.templateId = const Value.absent(),
    this.styleVariant = const Value.absent(),
    this.tripSnapshotJson = const Value.absent(),
    this.paperStyle = const Value.absent(),
    this.fontStyle = const Value.absent(),
    this.elementsJson = const Value.absent(),
    this.strokesJson = const Value.absent(),
    this.savedAtMs = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  JournalPagesCompanion.insert({
    required String id,
    required String tripId,
    required String tripTitle,
    required String location,
    required String dateLabel,
    required String templateId,
    this.styleVariant = const Value.absent(),
    this.tripSnapshotJson = const Value.absent(),
    required String paperStyle,
    required String fontStyle,
    required String elementsJson,
    required String strokesJson,
    required int savedAtMs,
    required int updatedAtMs,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       tripId = Value(tripId),
       tripTitle = Value(tripTitle),
       location = Value(location),
       dateLabel = Value(dateLabel),
       templateId = Value(templateId),
       paperStyle = Value(paperStyle),
       fontStyle = Value(fontStyle),
       elementsJson = Value(elementsJson),
       strokesJson = Value(strokesJson),
       savedAtMs = Value(savedAtMs),
       updatedAtMs = Value(updatedAtMs);
  static Insertable<JournalPageRow> custom({
    Expression<String>? id,
    Expression<String>? tripId,
    Expression<String>? tripTitle,
    Expression<String>? location,
    Expression<String>? dateLabel,
    Expression<String>? templateId,
    Expression<int>? styleVariant,
    Expression<String>? tripSnapshotJson,
    Expression<String>? paperStyle,
    Expression<String>? fontStyle,
    Expression<String>? elementsJson,
    Expression<String>? strokesJson,
    Expression<int>? savedAtMs,
    Expression<int>? updatedAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tripId != null) 'trip_id': tripId,
      if (tripTitle != null) 'trip_title': tripTitle,
      if (location != null) 'location': location,
      if (dateLabel != null) 'date_label': dateLabel,
      if (templateId != null) 'template_id': templateId,
      if (styleVariant != null) 'style_variant': styleVariant,
      if (tripSnapshotJson != null) 'trip_snapshot_json': tripSnapshotJson,
      if (paperStyle != null) 'paper_style': paperStyle,
      if (fontStyle != null) 'font_style': fontStyle,
      if (elementsJson != null) 'elements_json': elementsJson,
      if (strokesJson != null) 'strokes_json': strokesJson,
      if (savedAtMs != null) 'saved_at_ms': savedAtMs,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  JournalPagesCompanion copyWith({
    Value<String>? id,
    Value<String>? tripId,
    Value<String>? tripTitle,
    Value<String>? location,
    Value<String>? dateLabel,
    Value<String>? templateId,
    Value<int>? styleVariant,
    Value<String?>? tripSnapshotJson,
    Value<String>? paperStyle,
    Value<String>? fontStyle,
    Value<String>? elementsJson,
    Value<String>? strokesJson,
    Value<int>? savedAtMs,
    Value<int>? updatedAtMs,
    Value<int>? rowid,
  }) {
    return JournalPagesCompanion(
      id: id ?? this.id,
      tripId: tripId ?? this.tripId,
      tripTitle: tripTitle ?? this.tripTitle,
      location: location ?? this.location,
      dateLabel: dateLabel ?? this.dateLabel,
      templateId: templateId ?? this.templateId,
      styleVariant: styleVariant ?? this.styleVariant,
      tripSnapshotJson: tripSnapshotJson ?? this.tripSnapshotJson,
      paperStyle: paperStyle ?? this.paperStyle,
      fontStyle: fontStyle ?? this.fontStyle,
      elementsJson: elementsJson ?? this.elementsJson,
      strokesJson: strokesJson ?? this.strokesJson,
      savedAtMs: savedAtMs ?? this.savedAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (tripId.present) {
      map['trip_id'] = Variable<String>(tripId.value);
    }
    if (tripTitle.present) {
      map['trip_title'] = Variable<String>(tripTitle.value);
    }
    if (location.present) {
      map['location'] = Variable<String>(location.value);
    }
    if (dateLabel.present) {
      map['date_label'] = Variable<String>(dateLabel.value);
    }
    if (templateId.present) {
      map['template_id'] = Variable<String>(templateId.value);
    }
    if (styleVariant.present) {
      map['style_variant'] = Variable<int>(styleVariant.value);
    }
    if (tripSnapshotJson.present) {
      map['trip_snapshot_json'] = Variable<String>(tripSnapshotJson.value);
    }
    if (paperStyle.present) {
      map['paper_style'] = Variable<String>(paperStyle.value);
    }
    if (fontStyle.present) {
      map['font_style'] = Variable<String>(fontStyle.value);
    }
    if (elementsJson.present) {
      map['elements_json'] = Variable<String>(elementsJson.value);
    }
    if (strokesJson.present) {
      map['strokes_json'] = Variable<String>(strokesJson.value);
    }
    if (savedAtMs.present) {
      map['saved_at_ms'] = Variable<int>(savedAtMs.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JournalPagesCompanion(')
          ..write('id: $id, ')
          ..write('tripId: $tripId, ')
          ..write('tripTitle: $tripTitle, ')
          ..write('location: $location, ')
          ..write('dateLabel: $dateLabel, ')
          ..write('templateId: $templateId, ')
          ..write('styleVariant: $styleVariant, ')
          ..write('tripSnapshotJson: $tripSnapshotJson, ')
          ..write('paperStyle: $paperStyle, ')
          ..write('fontStyle: $fontStyle, ')
          ..write('elementsJson: $elementsJson, ')
          ..write('strokesJson: $strokesJson, ')
          ..write('savedAtMs: $savedAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $JournalDraftTable extends JournalDraft
    with TableInfo<$JournalDraftTable, JournalDraftRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $JournalDraftTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _editingPageIdMeta = const VerificationMeta(
    'editingPageId',
  );
  @override
  late final GeneratedColumn<String> editingPageId = GeneratedColumn<String>(
    'editing_page_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isDirtyMeta = const VerificationMeta(
    'isDirty',
  );
  @override
  late final GeneratedColumn<bool> isDirty = GeneratedColumn<bool>(
    'is_dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _tripIdMeta = const VerificationMeta('tripId');
  @override
  late final GeneratedColumn<String> tripId = GeneratedColumn<String>(
    'trip_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tripSnapshotJsonMeta = const VerificationMeta(
    'tripSnapshotJson',
  );
  @override
  late final GeneratedColumn<String> tripSnapshotJson = GeneratedColumn<String>(
    'trip_snapshot_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _templateIdMeta = const VerificationMeta(
    'templateId',
  );
  @override
  late final GeneratedColumn<String> templateId = GeneratedColumn<String>(
    'template_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _styleVariantMeta = const VerificationMeta(
    'styleVariant',
  );
  @override
  late final GeneratedColumn<int> styleVariant = GeneratedColumn<int>(
    'style_variant',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _paperStyleMeta = const VerificationMeta(
    'paperStyle',
  );
  @override
  late final GeneratedColumn<String> paperStyle = GeneratedColumn<String>(
    'paper_style',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fontStyleMeta = const VerificationMeta(
    'fontStyle',
  );
  @override
  late final GeneratedColumn<String> fontStyle = GeneratedColumn<String>(
    'font_style',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _elementsJsonMeta = const VerificationMeta(
    'elementsJson',
  );
  @override
  late final GeneratedColumn<String> elementsJson = GeneratedColumn<String>(
    'elements_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _strokesJsonMeta = const VerificationMeta(
    'strokesJson',
  );
  @override
  late final GeneratedColumn<String> strokesJson = GeneratedColumn<String>(
    'strokes_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _savedAtMsMeta = const VerificationMeta(
    'savedAtMs',
  );
  @override
  late final GeneratedColumn<int> savedAtMs = GeneratedColumn<int>(
    'saved_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    editingPageId,
    isDirty,
    tripId,
    tripSnapshotJson,
    templateId,
    styleVariant,
    paperStyle,
    fontStyle,
    elementsJson,
    strokesJson,
    savedAtMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'journal_draft';
  @override
  VerificationContext validateIntegrity(
    Insertable<JournalDraftRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('editing_page_id')) {
      context.handle(
        _editingPageIdMeta,
        editingPageId.isAcceptableOrUnknown(
          data['editing_page_id']!,
          _editingPageIdMeta,
        ),
      );
    }
    if (data.containsKey('is_dirty')) {
      context.handle(
        _isDirtyMeta,
        isDirty.isAcceptableOrUnknown(data['is_dirty']!, _isDirtyMeta),
      );
    }
    if (data.containsKey('trip_id')) {
      context.handle(
        _tripIdMeta,
        tripId.isAcceptableOrUnknown(data['trip_id']!, _tripIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tripIdMeta);
    }
    if (data.containsKey('trip_snapshot_json')) {
      context.handle(
        _tripSnapshotJsonMeta,
        tripSnapshotJson.isAcceptableOrUnknown(
          data['trip_snapshot_json']!,
          _tripSnapshotJsonMeta,
        ),
      );
    }
    if (data.containsKey('template_id')) {
      context.handle(
        _templateIdMeta,
        templateId.isAcceptableOrUnknown(data['template_id']!, _templateIdMeta),
      );
    } else if (isInserting) {
      context.missing(_templateIdMeta);
    }
    if (data.containsKey('style_variant')) {
      context.handle(
        _styleVariantMeta,
        styleVariant.isAcceptableOrUnknown(
          data['style_variant']!,
          _styleVariantMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_styleVariantMeta);
    }
    if (data.containsKey('paper_style')) {
      context.handle(
        _paperStyleMeta,
        paperStyle.isAcceptableOrUnknown(data['paper_style']!, _paperStyleMeta),
      );
    } else if (isInserting) {
      context.missing(_paperStyleMeta);
    }
    if (data.containsKey('font_style')) {
      context.handle(
        _fontStyleMeta,
        fontStyle.isAcceptableOrUnknown(data['font_style']!, _fontStyleMeta),
      );
    } else if (isInserting) {
      context.missing(_fontStyleMeta);
    }
    if (data.containsKey('elements_json')) {
      context.handle(
        _elementsJsonMeta,
        elementsJson.isAcceptableOrUnknown(
          data['elements_json']!,
          _elementsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_elementsJsonMeta);
    }
    if (data.containsKey('strokes_json')) {
      context.handle(
        _strokesJsonMeta,
        strokesJson.isAcceptableOrUnknown(
          data['strokes_json']!,
          _strokesJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_strokesJsonMeta);
    }
    if (data.containsKey('saved_at_ms')) {
      context.handle(
        _savedAtMsMeta,
        savedAtMs.isAcceptableOrUnknown(data['saved_at_ms']!, _savedAtMsMeta),
      );
    } else if (isInserting) {
      context.missing(_savedAtMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  JournalDraftRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return JournalDraftRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      editingPageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}editing_page_id'],
      ),
      isDirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_dirty'],
      )!,
      tripId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trip_id'],
      )!,
      tripSnapshotJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trip_snapshot_json'],
      ),
      templateId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}template_id'],
      )!,
      styleVariant: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}style_variant'],
      )!,
      paperStyle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}paper_style'],
      )!,
      fontStyle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}font_style'],
      )!,
      elementsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}elements_json'],
      )!,
      strokesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}strokes_json'],
      )!,
      savedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}saved_at_ms'],
      )!,
    );
  }

  @override
  $JournalDraftTable createAlias(String alias) {
    return $JournalDraftTable(attachedDatabase, alias);
  }
}

class JournalDraftRow extends DataClass implements Insertable<JournalDraftRow> {
  final String id;
  final String? editingPageId;
  final bool isDirty;
  final String tripId;
  final String? tripSnapshotJson;
  final String templateId;
  final int styleVariant;
  final String paperStyle;
  final String fontStyle;
  final String elementsJson;
  final String strokesJson;
  final int savedAtMs;
  const JournalDraftRow({
    required this.id,
    this.editingPageId,
    required this.isDirty,
    required this.tripId,
    this.tripSnapshotJson,
    required this.templateId,
    required this.styleVariant,
    required this.paperStyle,
    required this.fontStyle,
    required this.elementsJson,
    required this.strokesJson,
    required this.savedAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || editingPageId != null) {
      map['editing_page_id'] = Variable<String>(editingPageId);
    }
    map['is_dirty'] = Variable<bool>(isDirty);
    map['trip_id'] = Variable<String>(tripId);
    if (!nullToAbsent || tripSnapshotJson != null) {
      map['trip_snapshot_json'] = Variable<String>(tripSnapshotJson);
    }
    map['template_id'] = Variable<String>(templateId);
    map['style_variant'] = Variable<int>(styleVariant);
    map['paper_style'] = Variable<String>(paperStyle);
    map['font_style'] = Variable<String>(fontStyle);
    map['elements_json'] = Variable<String>(elementsJson);
    map['strokes_json'] = Variable<String>(strokesJson);
    map['saved_at_ms'] = Variable<int>(savedAtMs);
    return map;
  }

  JournalDraftCompanion toCompanion(bool nullToAbsent) {
    return JournalDraftCompanion(
      id: Value(id),
      editingPageId: editingPageId == null && nullToAbsent
          ? const Value.absent()
          : Value(editingPageId),
      isDirty: Value(isDirty),
      tripId: Value(tripId),
      tripSnapshotJson: tripSnapshotJson == null && nullToAbsent
          ? const Value.absent()
          : Value(tripSnapshotJson),
      templateId: Value(templateId),
      styleVariant: Value(styleVariant),
      paperStyle: Value(paperStyle),
      fontStyle: Value(fontStyle),
      elementsJson: Value(elementsJson),
      strokesJson: Value(strokesJson),
      savedAtMs: Value(savedAtMs),
    );
  }

  factory JournalDraftRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return JournalDraftRow(
      id: serializer.fromJson<String>(json['id']),
      editingPageId: serializer.fromJson<String?>(json['editingPageId']),
      isDirty: serializer.fromJson<bool>(json['isDirty']),
      tripId: serializer.fromJson<String>(json['tripId']),
      tripSnapshotJson: serializer.fromJson<String?>(json['tripSnapshotJson']),
      templateId: serializer.fromJson<String>(json['templateId']),
      styleVariant: serializer.fromJson<int>(json['styleVariant']),
      paperStyle: serializer.fromJson<String>(json['paperStyle']),
      fontStyle: serializer.fromJson<String>(json['fontStyle']),
      elementsJson: serializer.fromJson<String>(json['elementsJson']),
      strokesJson: serializer.fromJson<String>(json['strokesJson']),
      savedAtMs: serializer.fromJson<int>(json['savedAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'editingPageId': serializer.toJson<String?>(editingPageId),
      'isDirty': serializer.toJson<bool>(isDirty),
      'tripId': serializer.toJson<String>(tripId),
      'tripSnapshotJson': serializer.toJson<String?>(tripSnapshotJson),
      'templateId': serializer.toJson<String>(templateId),
      'styleVariant': serializer.toJson<int>(styleVariant),
      'paperStyle': serializer.toJson<String>(paperStyle),
      'fontStyle': serializer.toJson<String>(fontStyle),
      'elementsJson': serializer.toJson<String>(elementsJson),
      'strokesJson': serializer.toJson<String>(strokesJson),
      'savedAtMs': serializer.toJson<int>(savedAtMs),
    };
  }

  JournalDraftRow copyWith({
    String? id,
    Value<String?> editingPageId = const Value.absent(),
    bool? isDirty,
    String? tripId,
    Value<String?> tripSnapshotJson = const Value.absent(),
    String? templateId,
    int? styleVariant,
    String? paperStyle,
    String? fontStyle,
    String? elementsJson,
    String? strokesJson,
    int? savedAtMs,
  }) => JournalDraftRow(
    id: id ?? this.id,
    editingPageId: editingPageId.present
        ? editingPageId.value
        : this.editingPageId,
    isDirty: isDirty ?? this.isDirty,
    tripId: tripId ?? this.tripId,
    tripSnapshotJson: tripSnapshotJson.present
        ? tripSnapshotJson.value
        : this.tripSnapshotJson,
    templateId: templateId ?? this.templateId,
    styleVariant: styleVariant ?? this.styleVariant,
    paperStyle: paperStyle ?? this.paperStyle,
    fontStyle: fontStyle ?? this.fontStyle,
    elementsJson: elementsJson ?? this.elementsJson,
    strokesJson: strokesJson ?? this.strokesJson,
    savedAtMs: savedAtMs ?? this.savedAtMs,
  );
  JournalDraftRow copyWithCompanion(JournalDraftCompanion data) {
    return JournalDraftRow(
      id: data.id.present ? data.id.value : this.id,
      editingPageId: data.editingPageId.present
          ? data.editingPageId.value
          : this.editingPageId,
      isDirty: data.isDirty.present ? data.isDirty.value : this.isDirty,
      tripId: data.tripId.present ? data.tripId.value : this.tripId,
      tripSnapshotJson: data.tripSnapshotJson.present
          ? data.tripSnapshotJson.value
          : this.tripSnapshotJson,
      templateId: data.templateId.present
          ? data.templateId.value
          : this.templateId,
      styleVariant: data.styleVariant.present
          ? data.styleVariant.value
          : this.styleVariant,
      paperStyle: data.paperStyle.present
          ? data.paperStyle.value
          : this.paperStyle,
      fontStyle: data.fontStyle.present ? data.fontStyle.value : this.fontStyle,
      elementsJson: data.elementsJson.present
          ? data.elementsJson.value
          : this.elementsJson,
      strokesJson: data.strokesJson.present
          ? data.strokesJson.value
          : this.strokesJson,
      savedAtMs: data.savedAtMs.present ? data.savedAtMs.value : this.savedAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('JournalDraftRow(')
          ..write('id: $id, ')
          ..write('editingPageId: $editingPageId, ')
          ..write('isDirty: $isDirty, ')
          ..write('tripId: $tripId, ')
          ..write('tripSnapshotJson: $tripSnapshotJson, ')
          ..write('templateId: $templateId, ')
          ..write('styleVariant: $styleVariant, ')
          ..write('paperStyle: $paperStyle, ')
          ..write('fontStyle: $fontStyle, ')
          ..write('elementsJson: $elementsJson, ')
          ..write('strokesJson: $strokesJson, ')
          ..write('savedAtMs: $savedAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    editingPageId,
    isDirty,
    tripId,
    tripSnapshotJson,
    templateId,
    styleVariant,
    paperStyle,
    fontStyle,
    elementsJson,
    strokesJson,
    savedAtMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is JournalDraftRow &&
          other.id == this.id &&
          other.editingPageId == this.editingPageId &&
          other.isDirty == this.isDirty &&
          other.tripId == this.tripId &&
          other.tripSnapshotJson == this.tripSnapshotJson &&
          other.templateId == this.templateId &&
          other.styleVariant == this.styleVariant &&
          other.paperStyle == this.paperStyle &&
          other.fontStyle == this.fontStyle &&
          other.elementsJson == this.elementsJson &&
          other.strokesJson == this.strokesJson &&
          other.savedAtMs == this.savedAtMs);
}

class JournalDraftCompanion extends UpdateCompanion<JournalDraftRow> {
  final Value<String> id;
  final Value<String?> editingPageId;
  final Value<bool> isDirty;
  final Value<String> tripId;
  final Value<String?> tripSnapshotJson;
  final Value<String> templateId;
  final Value<int> styleVariant;
  final Value<String> paperStyle;
  final Value<String> fontStyle;
  final Value<String> elementsJson;
  final Value<String> strokesJson;
  final Value<int> savedAtMs;
  final Value<int> rowid;
  const JournalDraftCompanion({
    this.id = const Value.absent(),
    this.editingPageId = const Value.absent(),
    this.isDirty = const Value.absent(),
    this.tripId = const Value.absent(),
    this.tripSnapshotJson = const Value.absent(),
    this.templateId = const Value.absent(),
    this.styleVariant = const Value.absent(),
    this.paperStyle = const Value.absent(),
    this.fontStyle = const Value.absent(),
    this.elementsJson = const Value.absent(),
    this.strokesJson = const Value.absent(),
    this.savedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  JournalDraftCompanion.insert({
    required String id,
    this.editingPageId = const Value.absent(),
    this.isDirty = const Value.absent(),
    required String tripId,
    this.tripSnapshotJson = const Value.absent(),
    required String templateId,
    required int styleVariant,
    required String paperStyle,
    required String fontStyle,
    required String elementsJson,
    required String strokesJson,
    required int savedAtMs,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       tripId = Value(tripId),
       templateId = Value(templateId),
       styleVariant = Value(styleVariant),
       paperStyle = Value(paperStyle),
       fontStyle = Value(fontStyle),
       elementsJson = Value(elementsJson),
       strokesJson = Value(strokesJson),
       savedAtMs = Value(savedAtMs);
  static Insertable<JournalDraftRow> custom({
    Expression<String>? id,
    Expression<String>? editingPageId,
    Expression<bool>? isDirty,
    Expression<String>? tripId,
    Expression<String>? tripSnapshotJson,
    Expression<String>? templateId,
    Expression<int>? styleVariant,
    Expression<String>? paperStyle,
    Expression<String>? fontStyle,
    Expression<String>? elementsJson,
    Expression<String>? strokesJson,
    Expression<int>? savedAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (editingPageId != null) 'editing_page_id': editingPageId,
      if (isDirty != null) 'is_dirty': isDirty,
      if (tripId != null) 'trip_id': tripId,
      if (tripSnapshotJson != null) 'trip_snapshot_json': tripSnapshotJson,
      if (templateId != null) 'template_id': templateId,
      if (styleVariant != null) 'style_variant': styleVariant,
      if (paperStyle != null) 'paper_style': paperStyle,
      if (fontStyle != null) 'font_style': fontStyle,
      if (elementsJson != null) 'elements_json': elementsJson,
      if (strokesJson != null) 'strokes_json': strokesJson,
      if (savedAtMs != null) 'saved_at_ms': savedAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  JournalDraftCompanion copyWith({
    Value<String>? id,
    Value<String?>? editingPageId,
    Value<bool>? isDirty,
    Value<String>? tripId,
    Value<String?>? tripSnapshotJson,
    Value<String>? templateId,
    Value<int>? styleVariant,
    Value<String>? paperStyle,
    Value<String>? fontStyle,
    Value<String>? elementsJson,
    Value<String>? strokesJson,
    Value<int>? savedAtMs,
    Value<int>? rowid,
  }) {
    return JournalDraftCompanion(
      id: id ?? this.id,
      editingPageId: editingPageId ?? this.editingPageId,
      isDirty: isDirty ?? this.isDirty,
      tripId: tripId ?? this.tripId,
      tripSnapshotJson: tripSnapshotJson ?? this.tripSnapshotJson,
      templateId: templateId ?? this.templateId,
      styleVariant: styleVariant ?? this.styleVariant,
      paperStyle: paperStyle ?? this.paperStyle,
      fontStyle: fontStyle ?? this.fontStyle,
      elementsJson: elementsJson ?? this.elementsJson,
      strokesJson: strokesJson ?? this.strokesJson,
      savedAtMs: savedAtMs ?? this.savedAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (editingPageId.present) {
      map['editing_page_id'] = Variable<String>(editingPageId.value);
    }
    if (isDirty.present) {
      map['is_dirty'] = Variable<bool>(isDirty.value);
    }
    if (tripId.present) {
      map['trip_id'] = Variable<String>(tripId.value);
    }
    if (tripSnapshotJson.present) {
      map['trip_snapshot_json'] = Variable<String>(tripSnapshotJson.value);
    }
    if (templateId.present) {
      map['template_id'] = Variable<String>(templateId.value);
    }
    if (styleVariant.present) {
      map['style_variant'] = Variable<int>(styleVariant.value);
    }
    if (paperStyle.present) {
      map['paper_style'] = Variable<String>(paperStyle.value);
    }
    if (fontStyle.present) {
      map['font_style'] = Variable<String>(fontStyle.value);
    }
    if (elementsJson.present) {
      map['elements_json'] = Variable<String>(elementsJson.value);
    }
    if (strokesJson.present) {
      map['strokes_json'] = Variable<String>(strokesJson.value);
    }
    if (savedAtMs.present) {
      map['saved_at_ms'] = Variable<int>(savedAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JournalDraftCompanion(')
          ..write('id: $id, ')
          ..write('editingPageId: $editingPageId, ')
          ..write('isDirty: $isDirty, ')
          ..write('tripId: $tripId, ')
          ..write('tripSnapshotJson: $tripSnapshotJson, ')
          ..write('templateId: $templateId, ')
          ..write('styleVariant: $styleVariant, ')
          ..write('paperStyle: $paperStyle, ')
          ..write('fontStyle: $fontStyle, ')
          ..write('elementsJson: $elementsJson, ')
          ..write('strokesJson: $strokesJson, ')
          ..write('savedAtMs: $savedAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $JournalClaimedAchievementsTable extends JournalClaimedAchievements
    with
        TableInfo<
          $JournalClaimedAchievementsTable,
          JournalClaimedAchievementRow
        > {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $JournalClaimedAchievementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _achievementIdMeta = const VerificationMeta(
    'achievementId',
  );
  @override
  late final GeneratedColumn<String> achievementId = GeneratedColumn<String>(
    'achievement_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _claimedAtMsMeta = const VerificationMeta(
    'claimedAtMs',
  );
  @override
  late final GeneratedColumn<int> claimedAtMs = GeneratedColumn<int>(
    'claimed_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [achievementId, claimedAtMs];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'journal_claimed_achievements';
  @override
  VerificationContext validateIntegrity(
    Insertable<JournalClaimedAchievementRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('achievement_id')) {
      context.handle(
        _achievementIdMeta,
        achievementId.isAcceptableOrUnknown(
          data['achievement_id']!,
          _achievementIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_achievementIdMeta);
    }
    if (data.containsKey('claimed_at_ms')) {
      context.handle(
        _claimedAtMsMeta,
        claimedAtMs.isAcceptableOrUnknown(
          data['claimed_at_ms']!,
          _claimedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_claimedAtMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {achievementId};
  @override
  JournalClaimedAchievementRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return JournalClaimedAchievementRow(
      achievementId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}achievement_id'],
      )!,
      claimedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}claimed_at_ms'],
      )!,
    );
  }

  @override
  $JournalClaimedAchievementsTable createAlias(String alias) {
    return $JournalClaimedAchievementsTable(attachedDatabase, alias);
  }
}

class JournalClaimedAchievementRow extends DataClass
    implements Insertable<JournalClaimedAchievementRow> {
  final String achievementId;
  final int claimedAtMs;
  const JournalClaimedAchievementRow({
    required this.achievementId,
    required this.claimedAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['achievement_id'] = Variable<String>(achievementId);
    map['claimed_at_ms'] = Variable<int>(claimedAtMs);
    return map;
  }

  JournalClaimedAchievementsCompanion toCompanion(bool nullToAbsent) {
    return JournalClaimedAchievementsCompanion(
      achievementId: Value(achievementId),
      claimedAtMs: Value(claimedAtMs),
    );
  }

  factory JournalClaimedAchievementRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return JournalClaimedAchievementRow(
      achievementId: serializer.fromJson<String>(json['achievementId']),
      claimedAtMs: serializer.fromJson<int>(json['claimedAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'achievementId': serializer.toJson<String>(achievementId),
      'claimedAtMs': serializer.toJson<int>(claimedAtMs),
    };
  }

  JournalClaimedAchievementRow copyWith({
    String? achievementId,
    int? claimedAtMs,
  }) => JournalClaimedAchievementRow(
    achievementId: achievementId ?? this.achievementId,
    claimedAtMs: claimedAtMs ?? this.claimedAtMs,
  );
  JournalClaimedAchievementRow copyWithCompanion(
    JournalClaimedAchievementsCompanion data,
  ) {
    return JournalClaimedAchievementRow(
      achievementId: data.achievementId.present
          ? data.achievementId.value
          : this.achievementId,
      claimedAtMs: data.claimedAtMs.present
          ? data.claimedAtMs.value
          : this.claimedAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('JournalClaimedAchievementRow(')
          ..write('achievementId: $achievementId, ')
          ..write('claimedAtMs: $claimedAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(achievementId, claimedAtMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is JournalClaimedAchievementRow &&
          other.achievementId == this.achievementId &&
          other.claimedAtMs == this.claimedAtMs);
}

class JournalClaimedAchievementsCompanion
    extends UpdateCompanion<JournalClaimedAchievementRow> {
  final Value<String> achievementId;
  final Value<int> claimedAtMs;
  final Value<int> rowid;
  const JournalClaimedAchievementsCompanion({
    this.achievementId = const Value.absent(),
    this.claimedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  JournalClaimedAchievementsCompanion.insert({
    required String achievementId,
    required int claimedAtMs,
    this.rowid = const Value.absent(),
  }) : achievementId = Value(achievementId),
       claimedAtMs = Value(claimedAtMs);
  static Insertable<JournalClaimedAchievementRow> custom({
    Expression<String>? achievementId,
    Expression<int>? claimedAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (achievementId != null) 'achievement_id': achievementId,
      if (claimedAtMs != null) 'claimed_at_ms': claimedAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  JournalClaimedAchievementsCompanion copyWith({
    Value<String>? achievementId,
    Value<int>? claimedAtMs,
    Value<int>? rowid,
  }) {
    return JournalClaimedAchievementsCompanion(
      achievementId: achievementId ?? this.achievementId,
      claimedAtMs: claimedAtMs ?? this.claimedAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (achievementId.present) {
      map['achievement_id'] = Variable<String>(achievementId.value);
    }
    if (claimedAtMs.present) {
      map['claimed_at_ms'] = Variable<int>(claimedAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JournalClaimedAchievementsCompanion(')
          ..write('achievementId: $achievementId, ')
          ..write('claimedAtMs: $claimedAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $JournalCreativeStatsTable extends JournalCreativeStats
    with TableInfo<$JournalCreativeStatsTable, JournalCreativeStatsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $JournalCreativeStatsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _remixCountMeta = const VerificationMeta(
    'remixCount',
  );
  @override
  late final GeneratedColumn<int> remixCount = GeneratedColumn<int>(
    'remix_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _usedTemplateIdsJsonMeta =
      const VerificationMeta('usedTemplateIdsJson');
  @override
  late final GeneratedColumn<String> usedTemplateIdsJson =
      GeneratedColumn<String>(
        'used_template_ids_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      );
  static const VerificationMeta _strokeCountTotalMeta = const VerificationMeta(
    'strokeCountTotal',
  );
  @override
  late final GeneratedColumn<int> strokeCountTotal = GeneratedColumn<int>(
    'stroke_count_total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _stickerAddCountMeta = const VerificationMeta(
    'stickerAddCount',
  );
  @override
  late final GeneratedColumn<int> stickerAddCount = GeneratedColumn<int>(
    'sticker_add_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _frameChangeCountMeta = const VerificationMeta(
    'frameChangeCount',
  );
  @override
  late final GeneratedColumn<int> frameChangeCount = GeneratedColumn<int>(
    'frame_change_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _exportCountMeta = const VerificationMeta(
    'exportCount',
  );
  @override
  late final GeneratedColumn<int> exportCount = GeneratedColumn<int>(
    'export_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    remixCount,
    usedTemplateIdsJson,
    strokeCountTotal,
    stickerAddCount,
    frameChangeCount,
    exportCount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'journal_creative_stats';
  @override
  VerificationContext validateIntegrity(
    Insertable<JournalCreativeStatsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('remix_count')) {
      context.handle(
        _remixCountMeta,
        remixCount.isAcceptableOrUnknown(data['remix_count']!, _remixCountMeta),
      );
    }
    if (data.containsKey('used_template_ids_json')) {
      context.handle(
        _usedTemplateIdsJsonMeta,
        usedTemplateIdsJson.isAcceptableOrUnknown(
          data['used_template_ids_json']!,
          _usedTemplateIdsJsonMeta,
        ),
      );
    }
    if (data.containsKey('stroke_count_total')) {
      context.handle(
        _strokeCountTotalMeta,
        strokeCountTotal.isAcceptableOrUnknown(
          data['stroke_count_total']!,
          _strokeCountTotalMeta,
        ),
      );
    }
    if (data.containsKey('sticker_add_count')) {
      context.handle(
        _stickerAddCountMeta,
        stickerAddCount.isAcceptableOrUnknown(
          data['sticker_add_count']!,
          _stickerAddCountMeta,
        ),
      );
    }
    if (data.containsKey('frame_change_count')) {
      context.handle(
        _frameChangeCountMeta,
        frameChangeCount.isAcceptableOrUnknown(
          data['frame_change_count']!,
          _frameChangeCountMeta,
        ),
      );
    }
    if (data.containsKey('export_count')) {
      context.handle(
        _exportCountMeta,
        exportCount.isAcceptableOrUnknown(
          data['export_count']!,
          _exportCountMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  JournalCreativeStatsRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return JournalCreativeStatsRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      remixCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}remix_count'],
      )!,
      usedTemplateIdsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}used_template_ids_json'],
      )!,
      strokeCountTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stroke_count_total'],
      )!,
      stickerAddCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sticker_add_count'],
      )!,
      frameChangeCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}frame_change_count'],
      )!,
      exportCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}export_count'],
      )!,
    );
  }

  @override
  $JournalCreativeStatsTable createAlias(String alias) {
    return $JournalCreativeStatsTable(attachedDatabase, alias);
  }
}

class JournalCreativeStatsRow extends DataClass
    implements Insertable<JournalCreativeStatsRow> {
  final int id;
  final int remixCount;
  final String usedTemplateIdsJson;
  final int strokeCountTotal;
  final int stickerAddCount;
  final int frameChangeCount;
  final int exportCount;
  const JournalCreativeStatsRow({
    required this.id,
    required this.remixCount,
    required this.usedTemplateIdsJson,
    required this.strokeCountTotal,
    required this.stickerAddCount,
    required this.frameChangeCount,
    required this.exportCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['remix_count'] = Variable<int>(remixCount);
    map['used_template_ids_json'] = Variable<String>(usedTemplateIdsJson);
    map['stroke_count_total'] = Variable<int>(strokeCountTotal);
    map['sticker_add_count'] = Variable<int>(stickerAddCount);
    map['frame_change_count'] = Variable<int>(frameChangeCount);
    map['export_count'] = Variable<int>(exportCount);
    return map;
  }

  JournalCreativeStatsCompanion toCompanion(bool nullToAbsent) {
    return JournalCreativeStatsCompanion(
      id: Value(id),
      remixCount: Value(remixCount),
      usedTemplateIdsJson: Value(usedTemplateIdsJson),
      strokeCountTotal: Value(strokeCountTotal),
      stickerAddCount: Value(stickerAddCount),
      frameChangeCount: Value(frameChangeCount),
      exportCount: Value(exportCount),
    );
  }

  factory JournalCreativeStatsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return JournalCreativeStatsRow(
      id: serializer.fromJson<int>(json['id']),
      remixCount: serializer.fromJson<int>(json['remixCount']),
      usedTemplateIdsJson: serializer.fromJson<String>(
        json['usedTemplateIdsJson'],
      ),
      strokeCountTotal: serializer.fromJson<int>(json['strokeCountTotal']),
      stickerAddCount: serializer.fromJson<int>(json['stickerAddCount']),
      frameChangeCount: serializer.fromJson<int>(json['frameChangeCount']),
      exportCount: serializer.fromJson<int>(json['exportCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'remixCount': serializer.toJson<int>(remixCount),
      'usedTemplateIdsJson': serializer.toJson<String>(usedTemplateIdsJson),
      'strokeCountTotal': serializer.toJson<int>(strokeCountTotal),
      'stickerAddCount': serializer.toJson<int>(stickerAddCount),
      'frameChangeCount': serializer.toJson<int>(frameChangeCount),
      'exportCount': serializer.toJson<int>(exportCount),
    };
  }

  JournalCreativeStatsRow copyWith({
    int? id,
    int? remixCount,
    String? usedTemplateIdsJson,
    int? strokeCountTotal,
    int? stickerAddCount,
    int? frameChangeCount,
    int? exportCount,
  }) => JournalCreativeStatsRow(
    id: id ?? this.id,
    remixCount: remixCount ?? this.remixCount,
    usedTemplateIdsJson: usedTemplateIdsJson ?? this.usedTemplateIdsJson,
    strokeCountTotal: strokeCountTotal ?? this.strokeCountTotal,
    stickerAddCount: stickerAddCount ?? this.stickerAddCount,
    frameChangeCount: frameChangeCount ?? this.frameChangeCount,
    exportCount: exportCount ?? this.exportCount,
  );
  JournalCreativeStatsRow copyWithCompanion(
    JournalCreativeStatsCompanion data,
  ) {
    return JournalCreativeStatsRow(
      id: data.id.present ? data.id.value : this.id,
      remixCount: data.remixCount.present
          ? data.remixCount.value
          : this.remixCount,
      usedTemplateIdsJson: data.usedTemplateIdsJson.present
          ? data.usedTemplateIdsJson.value
          : this.usedTemplateIdsJson,
      strokeCountTotal: data.strokeCountTotal.present
          ? data.strokeCountTotal.value
          : this.strokeCountTotal,
      stickerAddCount: data.stickerAddCount.present
          ? data.stickerAddCount.value
          : this.stickerAddCount,
      frameChangeCount: data.frameChangeCount.present
          ? data.frameChangeCount.value
          : this.frameChangeCount,
      exportCount: data.exportCount.present
          ? data.exportCount.value
          : this.exportCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('JournalCreativeStatsRow(')
          ..write('id: $id, ')
          ..write('remixCount: $remixCount, ')
          ..write('usedTemplateIdsJson: $usedTemplateIdsJson, ')
          ..write('strokeCountTotal: $strokeCountTotal, ')
          ..write('stickerAddCount: $stickerAddCount, ')
          ..write('frameChangeCount: $frameChangeCount, ')
          ..write('exportCount: $exportCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    remixCount,
    usedTemplateIdsJson,
    strokeCountTotal,
    stickerAddCount,
    frameChangeCount,
    exportCount,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is JournalCreativeStatsRow &&
          other.id == this.id &&
          other.remixCount == this.remixCount &&
          other.usedTemplateIdsJson == this.usedTemplateIdsJson &&
          other.strokeCountTotal == this.strokeCountTotal &&
          other.stickerAddCount == this.stickerAddCount &&
          other.frameChangeCount == this.frameChangeCount &&
          other.exportCount == this.exportCount);
}

class JournalCreativeStatsCompanion
    extends UpdateCompanion<JournalCreativeStatsRow> {
  final Value<int> id;
  final Value<int> remixCount;
  final Value<String> usedTemplateIdsJson;
  final Value<int> strokeCountTotal;
  final Value<int> stickerAddCount;
  final Value<int> frameChangeCount;
  final Value<int> exportCount;
  const JournalCreativeStatsCompanion({
    this.id = const Value.absent(),
    this.remixCount = const Value.absent(),
    this.usedTemplateIdsJson = const Value.absent(),
    this.strokeCountTotal = const Value.absent(),
    this.stickerAddCount = const Value.absent(),
    this.frameChangeCount = const Value.absent(),
    this.exportCount = const Value.absent(),
  });
  JournalCreativeStatsCompanion.insert({
    this.id = const Value.absent(),
    this.remixCount = const Value.absent(),
    this.usedTemplateIdsJson = const Value.absent(),
    this.strokeCountTotal = const Value.absent(),
    this.stickerAddCount = const Value.absent(),
    this.frameChangeCount = const Value.absent(),
    this.exportCount = const Value.absent(),
  });
  static Insertable<JournalCreativeStatsRow> custom({
    Expression<int>? id,
    Expression<int>? remixCount,
    Expression<String>? usedTemplateIdsJson,
    Expression<int>? strokeCountTotal,
    Expression<int>? stickerAddCount,
    Expression<int>? frameChangeCount,
    Expression<int>? exportCount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (remixCount != null) 'remix_count': remixCount,
      if (usedTemplateIdsJson != null)
        'used_template_ids_json': usedTemplateIdsJson,
      if (strokeCountTotal != null) 'stroke_count_total': strokeCountTotal,
      if (stickerAddCount != null) 'sticker_add_count': stickerAddCount,
      if (frameChangeCount != null) 'frame_change_count': frameChangeCount,
      if (exportCount != null) 'export_count': exportCount,
    });
  }

  JournalCreativeStatsCompanion copyWith({
    Value<int>? id,
    Value<int>? remixCount,
    Value<String>? usedTemplateIdsJson,
    Value<int>? strokeCountTotal,
    Value<int>? stickerAddCount,
    Value<int>? frameChangeCount,
    Value<int>? exportCount,
  }) {
    return JournalCreativeStatsCompanion(
      id: id ?? this.id,
      remixCount: remixCount ?? this.remixCount,
      usedTemplateIdsJson: usedTemplateIdsJson ?? this.usedTemplateIdsJson,
      strokeCountTotal: strokeCountTotal ?? this.strokeCountTotal,
      stickerAddCount: stickerAddCount ?? this.stickerAddCount,
      frameChangeCount: frameChangeCount ?? this.frameChangeCount,
      exportCount: exportCount ?? this.exportCount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (remixCount.present) {
      map['remix_count'] = Variable<int>(remixCount.value);
    }
    if (usedTemplateIdsJson.present) {
      map['used_template_ids_json'] = Variable<String>(
        usedTemplateIdsJson.value,
      );
    }
    if (strokeCountTotal.present) {
      map['stroke_count_total'] = Variable<int>(strokeCountTotal.value);
    }
    if (stickerAddCount.present) {
      map['sticker_add_count'] = Variable<int>(stickerAddCount.value);
    }
    if (frameChangeCount.present) {
      map['frame_change_count'] = Variable<int>(frameChangeCount.value);
    }
    if (exportCount.present) {
      map['export_count'] = Variable<int>(exportCount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JournalCreativeStatsCompanion(')
          ..write('id: $id, ')
          ..write('remixCount: $remixCount, ')
          ..write('usedTemplateIdsJson: $usedTemplateIdsJson, ')
          ..write('strokeCountTotal: $strokeCountTotal, ')
          ..write('stickerAddCount: $stickerAddCount, ')
          ..write('frameChangeCount: $frameChangeCount, ')
          ..write('exportCount: $exportCount')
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
    defaultValue: const Constant(''),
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
  static const VerificationMeta _localeMeta = const VerificationMeta('locale');
  @override
  late final GeneratedColumn<String> locale = GeneratedColumn<String>(
    'locale',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    locale,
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
    if (data.containsKey('locale')) {
      context.handle(
        _localeMeta,
        locale.isAcceptableOrUnknown(data['locale']!, _localeMeta),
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
      locale: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}locale'],
      ),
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

  /// 用户手动选择的语言（schema v8 引入）；NULL = 跟随系统。
  final String? locale;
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
    this.locale,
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
    if (!nullToAbsent || locale != null) {
      map['locale'] = Variable<String>(locale);
    }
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
      locale: locale == null && nullToAbsent
          ? const Value.absent()
          : Value(locale),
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
      locale: serializer.fromJson<String?>(json['locale']),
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
      'locale': serializer.toJson<String?>(locale),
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
    Value<String?> locale = const Value.absent(),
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
    locale: locale.present ? locale.value : this.locale,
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
      locale: data.locale.present ? data.locale.value : this.locale,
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
          ..write('screenAlwaysOn: $screenAlwaysOn, ')
          ..write('locale: $locale')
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
    locale,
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
          other.screenAlwaysOn == this.screenAlwaysOn &&
          other.locale == this.locale);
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
  final Value<String?> locale;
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
    this.locale = const Value.absent(),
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
    this.locale = const Value.absent(),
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
    Expression<String>? locale,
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
      if (locale != null) 'locale': locale,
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
    Value<String?>? locale,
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
      locale: locale ?? this.locale,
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
    if (locale.present) {
      map['locale'] = Variable<String>(locale.value);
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
          ..write('screenAlwaysOn: $screenAlwaysOn, ')
          ..write('locale: $locale')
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
  static const VerificationMeta _seededAtMeta = const VerificationMeta(
    'seededAt',
  );
  @override
  late final GeneratedColumn<String> seededAt = GeneratedColumn<String>(
    'seeded_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    seededAt,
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
    if (data.containsKey('seeded_at')) {
      context.handle(
        _seededAtMeta,
        seededAt.isAcceptableOrUnknown(data['seeded_at']!, _seededAtMeta),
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
      seededAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}seeded_at'],
      ),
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

  /// JSON：日程条目「当天已出发」记录（`itemId -> yyyy-MM-dd`），提醒抑制用。
  final String planStartedJson;

  /// 安装级标记：首次铺底（seed）完成时刻（ISO 8601）；NULL = 从未初始化。
  ///
  /// 「空库」不等于「首启」：用户可能清空过数据，或只用了日程等非结算功能。
  /// 首启判断只认这个标记，由写入侧决定（seed / clearAllData 都会写）。
  final String? seededAt;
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
    this.seededAt,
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
    if (!nullToAbsent || seededAt != null) {
      map['seeded_at'] = Variable<String>(seededAt);
    }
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
      seededAt: seededAt == null && nullToAbsent
          ? const Value.absent()
          : Value(seededAt),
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
      seededAt: serializer.fromJson<String?>(json['seededAt']),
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
      'seededAt': serializer.toJson<String?>(seededAt),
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
    Value<String?> seededAt = const Value.absent(),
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
    seededAt: seededAt.present ? seededAt.value : this.seededAt,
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
      seededAt: data.seededAt.present ? data.seededAt.value : this.seededAt,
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
          ..write('planStartedJson: $planStartedJson, ')
          ..write('seededAt: $seededAt')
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
    seededAt,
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
          other.planStartedJson == this.planStartedJson &&
          other.seededAt == this.seededAt);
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
  final Value<String?> seededAt;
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
    this.seededAt = const Value.absent(),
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
    this.seededAt = const Value.absent(),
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
    Expression<String>? seededAt,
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
      if (seededAt != null) 'seeded_at': seededAt,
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
    Value<String?>? seededAt,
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
      seededAt: seededAt ?? this.seededAt,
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
    if (seededAt.present) {
      map['seeded_at'] = Variable<String>(seededAt.value);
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
          ..write('planStartedJson: $planStartedJson, ')
          ..write('seededAt: $seededAt')
          ..write(')'))
        .toString();
  }
}

class $PlanItemsTable extends PlanItems
    with TableInfo<$PlanItemsTable, PlanItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlanItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
  static const VerificationMeta _repeatFrequencyMeta = const VerificationMeta(
    'repeatFrequency',
  );
  @override
  late final GeneratedColumn<String> repeatFrequency = GeneratedColumn<String>(
    'repeat_frequency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('none'),
  );
  static const VerificationMeta _repeatWeekdaysMeta = const VerificationMeta(
    'repeatWeekdays',
  );
  @override
  late final GeneratedColumn<String> repeatWeekdays = GeneratedColumn<String>(
    'repeat_weekdays',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  @override
  late final GeneratedColumn<String> endDate = GeneratedColumn<String>(
    'end_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reminderMinutesBeforeMeta =
      const VerificationMeta('reminderMinutesBefore');
  @override
  late final GeneratedColumn<int> reminderMinutesBefore = GeneratedColumn<int>(
    'reminder_minutes_before',
    aliasedName,
    true,
    type: DriftSqlType.int,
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    notes,
    tagId,
    startDate,
    startMinute,
    durationMinutes,
    repeatFrequency,
    repeatWeekdays,
    endDate,
    reminderMinutesBefore,
    enabled,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plan_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlanItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('tag_id')) {
      context.handle(
        _tagIdMeta,
        tagId.isAcceptableOrUnknown(data['tag_id']!, _tagIdMeta),
      );
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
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
    if (data.containsKey('repeat_frequency')) {
      context.handle(
        _repeatFrequencyMeta,
        repeatFrequency.isAcceptableOrUnknown(
          data['repeat_frequency']!,
          _repeatFrequencyMeta,
        ),
      );
    }
    if (data.containsKey('repeat_weekdays')) {
      context.handle(
        _repeatWeekdaysMeta,
        repeatWeekdays.isAcceptableOrUnknown(
          data['repeat_weekdays']!,
          _repeatWeekdaysMeta,
        ),
      );
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    }
    if (data.containsKey('reminder_minutes_before')) {
      context.handle(
        _reminderMinutesBeforeMeta,
        reminderMinutesBefore.isAcceptableOrUnknown(
          data['reminder_minutes_before']!,
          _reminderMinutesBeforeMeta,
        ),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlanItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlanItemRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      tagId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tag_id'],
      ),
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_date'],
      )!,
      startMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_minute'],
      ),
      durationMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_minutes'],
      )!,
      repeatFrequency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}repeat_frequency'],
      )!,
      repeatWeekdays: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}repeat_weekdays'],
      )!,
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_date'],
      ),
      reminderMinutesBefore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_minutes_before'],
      ),
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PlanItemsTable createAlias(String alias) {
    return $PlanItemsTable(attachedDatabase, alias);
  }
}

class PlanItemRow extends DataClass implements Insertable<PlanItemRow> {
  final String id;

  /// 用户输入的事项名称；为空时回退到标签名。
  final String? title;
  final String? notes;

  /// 关联 focus_tags.id。
  final String? tagId;

  /// 重复规则锚点日期 yyyy-MM-dd。
  final String startDate;

  /// 0..1439；null = 弹性待办。
  final int? startMinute;
  final int durationMinutes;

  /// none / daily / weekdays / weekly / monthly。
  final String repeatFrequency;

  /// 逗号分隔的 ISO 星期，如 `1,3,5`；仅 weekly 使用。
  final String repeatWeekdays;

  /// 重复结束日期 yyyy-MM-dd（含当天）。
  final String? endDate;

  /// 提前提醒分钟数；-1 表示关闭，null 按类型回退。
  final int? reminderMinutesBefore;

  /// 预留字段，恒 true；暂不在 UI 暴露。
  final bool enabled;
  final String createdAt;
  const PlanItemRow({
    required this.id,
    this.title,
    this.notes,
    this.tagId,
    required this.startDate,
    this.startMinute,
    required this.durationMinutes,
    required this.repeatFrequency,
    required this.repeatWeekdays,
    this.endDate,
    this.reminderMinutesBefore,
    required this.enabled,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || tagId != null) {
      map['tag_id'] = Variable<String>(tagId);
    }
    map['start_date'] = Variable<String>(startDate);
    if (!nullToAbsent || startMinute != null) {
      map['start_minute'] = Variable<int>(startMinute);
    }
    map['duration_minutes'] = Variable<int>(durationMinutes);
    map['repeat_frequency'] = Variable<String>(repeatFrequency);
    map['repeat_weekdays'] = Variable<String>(repeatWeekdays);
    if (!nullToAbsent || endDate != null) {
      map['end_date'] = Variable<String>(endDate);
    }
    if (!nullToAbsent || reminderMinutesBefore != null) {
      map['reminder_minutes_before'] = Variable<int>(reminderMinutesBefore);
    }
    map['enabled'] = Variable<bool>(enabled);
    map['created_at'] = Variable<String>(createdAt);
    return map;
  }

  PlanItemsCompanion toCompanion(bool nullToAbsent) {
    return PlanItemsCompanion(
      id: Value(id),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      tagId: tagId == null && nullToAbsent
          ? const Value.absent()
          : Value(tagId),
      startDate: Value(startDate),
      startMinute: startMinute == null && nullToAbsent
          ? const Value.absent()
          : Value(startMinute),
      durationMinutes: Value(durationMinutes),
      repeatFrequency: Value(repeatFrequency),
      repeatWeekdays: Value(repeatWeekdays),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
      reminderMinutesBefore: reminderMinutesBefore == null && nullToAbsent
          ? const Value.absent()
          : Value(reminderMinutesBefore),
      enabled: Value(enabled),
      createdAt: Value(createdAt),
    );
  }

  factory PlanItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlanItemRow(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String?>(json['title']),
      notes: serializer.fromJson<String?>(json['notes']),
      tagId: serializer.fromJson<String?>(json['tagId']),
      startDate: serializer.fromJson<String>(json['startDate']),
      startMinute: serializer.fromJson<int?>(json['startMinute']),
      durationMinutes: serializer.fromJson<int>(json['durationMinutes']),
      repeatFrequency: serializer.fromJson<String>(json['repeatFrequency']),
      repeatWeekdays: serializer.fromJson<String>(json['repeatWeekdays']),
      endDate: serializer.fromJson<String?>(json['endDate']),
      reminderMinutesBefore: serializer.fromJson<int?>(
        json['reminderMinutesBefore'],
      ),
      enabled: serializer.fromJson<bool>(json['enabled']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String?>(title),
      'notes': serializer.toJson<String?>(notes),
      'tagId': serializer.toJson<String?>(tagId),
      'startDate': serializer.toJson<String>(startDate),
      'startMinute': serializer.toJson<int?>(startMinute),
      'durationMinutes': serializer.toJson<int>(durationMinutes),
      'repeatFrequency': serializer.toJson<String>(repeatFrequency),
      'repeatWeekdays': serializer.toJson<String>(repeatWeekdays),
      'endDate': serializer.toJson<String?>(endDate),
      'reminderMinutesBefore': serializer.toJson<int?>(reminderMinutesBefore),
      'enabled': serializer.toJson<bool>(enabled),
      'createdAt': serializer.toJson<String>(createdAt),
    };
  }

  PlanItemRow copyWith({
    String? id,
    Value<String?> title = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    Value<String?> tagId = const Value.absent(),
    String? startDate,
    Value<int?> startMinute = const Value.absent(),
    int? durationMinutes,
    String? repeatFrequency,
    String? repeatWeekdays,
    Value<String?> endDate = const Value.absent(),
    Value<int?> reminderMinutesBefore = const Value.absent(),
    bool? enabled,
    String? createdAt,
  }) => PlanItemRow(
    id: id ?? this.id,
    title: title.present ? title.value : this.title,
    notes: notes.present ? notes.value : this.notes,
    tagId: tagId.present ? tagId.value : this.tagId,
    startDate: startDate ?? this.startDate,
    startMinute: startMinute.present ? startMinute.value : this.startMinute,
    durationMinutes: durationMinutes ?? this.durationMinutes,
    repeatFrequency: repeatFrequency ?? this.repeatFrequency,
    repeatWeekdays: repeatWeekdays ?? this.repeatWeekdays,
    endDate: endDate.present ? endDate.value : this.endDate,
    reminderMinutesBefore: reminderMinutesBefore.present
        ? reminderMinutesBefore.value
        : this.reminderMinutesBefore,
    enabled: enabled ?? this.enabled,
    createdAt: createdAt ?? this.createdAt,
  );
  PlanItemRow copyWithCompanion(PlanItemsCompanion data) {
    return PlanItemRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      notes: data.notes.present ? data.notes.value : this.notes,
      tagId: data.tagId.present ? data.tagId.value : this.tagId,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      startMinute: data.startMinute.present
          ? data.startMinute.value
          : this.startMinute,
      durationMinutes: data.durationMinutes.present
          ? data.durationMinutes.value
          : this.durationMinutes,
      repeatFrequency: data.repeatFrequency.present
          ? data.repeatFrequency.value
          : this.repeatFrequency,
      repeatWeekdays: data.repeatWeekdays.present
          ? data.repeatWeekdays.value
          : this.repeatWeekdays,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      reminderMinutesBefore: data.reminderMinutesBefore.present
          ? data.reminderMinutesBefore.value
          : this.reminderMinutesBefore,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlanItemRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('notes: $notes, ')
          ..write('tagId: $tagId, ')
          ..write('startDate: $startDate, ')
          ..write('startMinute: $startMinute, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('repeatFrequency: $repeatFrequency, ')
          ..write('repeatWeekdays: $repeatWeekdays, ')
          ..write('endDate: $endDate, ')
          ..write('reminderMinutesBefore: $reminderMinutesBefore, ')
          ..write('enabled: $enabled, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    notes,
    tagId,
    startDate,
    startMinute,
    durationMinutes,
    repeatFrequency,
    repeatWeekdays,
    endDate,
    reminderMinutesBefore,
    enabled,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlanItemRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.notes == this.notes &&
          other.tagId == this.tagId &&
          other.startDate == this.startDate &&
          other.startMinute == this.startMinute &&
          other.durationMinutes == this.durationMinutes &&
          other.repeatFrequency == this.repeatFrequency &&
          other.repeatWeekdays == this.repeatWeekdays &&
          other.endDate == this.endDate &&
          other.reminderMinutesBefore == this.reminderMinutesBefore &&
          other.enabled == this.enabled &&
          other.createdAt == this.createdAt);
}

class PlanItemsCompanion extends UpdateCompanion<PlanItemRow> {
  final Value<String> id;
  final Value<String?> title;
  final Value<String?> notes;
  final Value<String?> tagId;
  final Value<String> startDate;
  final Value<int?> startMinute;
  final Value<int> durationMinutes;
  final Value<String> repeatFrequency;
  final Value<String> repeatWeekdays;
  final Value<String?> endDate;
  final Value<int?> reminderMinutesBefore;
  final Value<bool> enabled;
  final Value<String> createdAt;
  final Value<int> rowid;
  const PlanItemsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.notes = const Value.absent(),
    this.tagId = const Value.absent(),
    this.startDate = const Value.absent(),
    this.startMinute = const Value.absent(),
    this.durationMinutes = const Value.absent(),
    this.repeatFrequency = const Value.absent(),
    this.repeatWeekdays = const Value.absent(),
    this.endDate = const Value.absent(),
    this.reminderMinutesBefore = const Value.absent(),
    this.enabled = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlanItemsCompanion.insert({
    required String id,
    this.title = const Value.absent(),
    this.notes = const Value.absent(),
    this.tagId = const Value.absent(),
    required String startDate,
    this.startMinute = const Value.absent(),
    required int durationMinutes,
    this.repeatFrequency = const Value.absent(),
    this.repeatWeekdays = const Value.absent(),
    this.endDate = const Value.absent(),
    this.reminderMinutesBefore = const Value.absent(),
    this.enabled = const Value.absent(),
    required String createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       startDate = Value(startDate),
       durationMinutes = Value(durationMinutes),
       createdAt = Value(createdAt);
  static Insertable<PlanItemRow> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? notes,
    Expression<String>? tagId,
    Expression<String>? startDate,
    Expression<int>? startMinute,
    Expression<int>? durationMinutes,
    Expression<String>? repeatFrequency,
    Expression<String>? repeatWeekdays,
    Expression<String>? endDate,
    Expression<int>? reminderMinutesBefore,
    Expression<bool>? enabled,
    Expression<String>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (notes != null) 'notes': notes,
      if (tagId != null) 'tag_id': tagId,
      if (startDate != null) 'start_date': startDate,
      if (startMinute != null) 'start_minute': startMinute,
      if (durationMinutes != null) 'duration_minutes': durationMinutes,
      if (repeatFrequency != null) 'repeat_frequency': repeatFrequency,
      if (repeatWeekdays != null) 'repeat_weekdays': repeatWeekdays,
      if (endDate != null) 'end_date': endDate,
      if (reminderMinutesBefore != null)
        'reminder_minutes_before': reminderMinutesBefore,
      if (enabled != null) 'enabled': enabled,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlanItemsCompanion copyWith({
    Value<String>? id,
    Value<String?>? title,
    Value<String?>? notes,
    Value<String?>? tagId,
    Value<String>? startDate,
    Value<int?>? startMinute,
    Value<int>? durationMinutes,
    Value<String>? repeatFrequency,
    Value<String>? repeatWeekdays,
    Value<String?>? endDate,
    Value<int?>? reminderMinutesBefore,
    Value<bool>? enabled,
    Value<String>? createdAt,
    Value<int>? rowid,
  }) {
    return PlanItemsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      tagId: tagId ?? this.tagId,
      startDate: startDate ?? this.startDate,
      startMinute: startMinute ?? this.startMinute,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      repeatFrequency: repeatFrequency ?? this.repeatFrequency,
      repeatWeekdays: repeatWeekdays ?? this.repeatWeekdays,
      endDate: endDate ?? this.endDate,
      reminderMinutesBefore:
          reminderMinutesBefore ?? this.reminderMinutesBefore,
      enabled: enabled ?? this.enabled,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (tagId.present) {
      map['tag_id'] = Variable<String>(tagId.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (startMinute.present) {
      map['start_minute'] = Variable<int>(startMinute.value);
    }
    if (durationMinutes.present) {
      map['duration_minutes'] = Variable<int>(durationMinutes.value);
    }
    if (repeatFrequency.present) {
      map['repeat_frequency'] = Variable<String>(repeatFrequency.value);
    }
    if (repeatWeekdays.present) {
      map['repeat_weekdays'] = Variable<String>(repeatWeekdays.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<String>(endDate.value);
    }
    if (reminderMinutesBefore.present) {
      map['reminder_minutes_before'] = Variable<int>(
        reminderMinutesBefore.value,
      );
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlanItemsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('notes: $notes, ')
          ..write('tagId: $tagId, ')
          ..write('startDate: $startDate, ')
          ..write('startMinute: $startMinute, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('repeatFrequency: $repeatFrequency, ')
          ..write('repeatWeekdays: $repeatWeekdays, ')
          ..write('endDate: $endDate, ')
          ..write('reminderMinutesBefore: $reminderMinutesBefore, ')
          ..write('enabled: $enabled, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlanOccurrenceOverridesTable extends PlanOccurrenceOverrides
    with TableInfo<$PlanOccurrenceOverridesTable, PlanOccurrenceOverrideRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlanOccurrenceOverridesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originalDateMeta = const VerificationMeta(
    'originalDate',
  );
  @override
  late final GeneratedColumn<String> originalDate = GeneratedColumn<String>(
    'original_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scheduledDateMeta = const VerificationMeta(
    'scheduledDate',
  );
  @override
  late final GeneratedColumn<String> scheduledDate = GeneratedColumn<String>(
    'scheduled_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _reminderMinutesBeforeMeta =
      const VerificationMeta('reminderMinutesBefore');
  @override
  late final GeneratedColumn<int> reminderMinutesBefore = GeneratedColumn<int>(
    'reminder_minutes_before',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _skippedAtMeta = const VerificationMeta(
    'skippedAt',
  );
  @override
  late final GeneratedColumn<String> skippedAt = GeneratedColumn<String>(
    'skipped_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completionOverrideMeta =
      const VerificationMeta('completionOverride');
  @override
  late final GeneratedColumn<bool> completionOverride = GeneratedColumn<bool>(
    'completion_override',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("completion_override" IN (0, 1))',
    ),
  );
  static const VerificationMeta _completionChangedAtMeta =
      const VerificationMeta('completionChangedAt');
  @override
  late final GeneratedColumn<String> completionChangedAt =
      GeneratedColumn<String>(
        'completion_changed_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<String> deletedAt = GeneratedColumn<String>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    itemId,
    originalDate,
    scheduledDate,
    startMinute,
    durationMinutes,
    title,
    tagId,
    reminderMinutesBefore,
    skippedAt,
    completionOverride,
    completionChangedAt,
    deletedAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plan_occurrence_overrides';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlanOccurrenceOverrideRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('original_date')) {
      context.handle(
        _originalDateMeta,
        originalDate.isAcceptableOrUnknown(
          data['original_date']!,
          _originalDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originalDateMeta);
    }
    if (data.containsKey('scheduled_date')) {
      context.handle(
        _scheduledDateMeta,
        scheduledDate.isAcceptableOrUnknown(
          data['scheduled_date']!,
          _scheduledDateMeta,
        ),
      );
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
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('tag_id')) {
      context.handle(
        _tagIdMeta,
        tagId.isAcceptableOrUnknown(data['tag_id']!, _tagIdMeta),
      );
    }
    if (data.containsKey('reminder_minutes_before')) {
      context.handle(
        _reminderMinutesBeforeMeta,
        reminderMinutesBefore.isAcceptableOrUnknown(
          data['reminder_minutes_before']!,
          _reminderMinutesBeforeMeta,
        ),
      );
    }
    if (data.containsKey('skipped_at')) {
      context.handle(
        _skippedAtMeta,
        skippedAt.isAcceptableOrUnknown(data['skipped_at']!, _skippedAtMeta),
      );
    }
    if (data.containsKey('completion_override')) {
      context.handle(
        _completionOverrideMeta,
        completionOverride.isAcceptableOrUnknown(
          data['completion_override']!,
          _completionOverrideMeta,
        ),
      );
    }
    if (data.containsKey('completion_changed_at')) {
      context.handle(
        _completionChangedAtMeta,
        completionChangedAt.isAcceptableOrUnknown(
          data['completion_changed_at']!,
          _completionChangedAtMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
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
  Set<GeneratedColumn> get $primaryKey => {itemId, originalDate};
  @override
  PlanOccurrenceOverrideRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlanOccurrenceOverrideRow(
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      originalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_date'],
      )!,
      scheduledDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scheduled_date'],
      ),
      startMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_minute'],
      ),
      durationMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_minutes'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      tagId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tag_id'],
      ),
      reminderMinutesBefore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_minutes_before'],
      ),
      skippedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}skipped_at'],
      ),
      completionOverride: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}completion_override'],
      ),
      completionChangedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}completion_changed_at'],
      ),
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deleted_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PlanOccurrenceOverridesTable createAlias(String alias) {
    return $PlanOccurrenceOverridesTable(attachedDatabase, alias);
  }
}

class PlanOccurrenceOverrideRow extends DataClass
    implements Insertable<PlanOccurrenceOverrideRow> {
  final String itemId;
  final String originalDate;

  /// 改期后的实际日期；null 表示未改期。
  final String? scheduledDate;

  /// 可空覆盖；startMinute=-1 表示本次改为弹性待办。
  final int? startMinute;
  final int? durationMinutes;
  final String? title;
  final String? tagId;
  final int? reminderMinutesBefore;
  final String? skippedAt;

  /// 手动完成覆盖：null=自动判定，1=完成，0=未完成。
  final bool? completionOverride;
  final String? completionChangedAt;
  final String? deletedAt;
  final String updatedAt;
  const PlanOccurrenceOverrideRow({
    required this.itemId,
    required this.originalDate,
    this.scheduledDate,
    this.startMinute,
    this.durationMinutes,
    this.title,
    this.tagId,
    this.reminderMinutesBefore,
    this.skippedAt,
    this.completionOverride,
    this.completionChangedAt,
    this.deletedAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['item_id'] = Variable<String>(itemId);
    map['original_date'] = Variable<String>(originalDate);
    if (!nullToAbsent || scheduledDate != null) {
      map['scheduled_date'] = Variable<String>(scheduledDate);
    }
    if (!nullToAbsent || startMinute != null) {
      map['start_minute'] = Variable<int>(startMinute);
    }
    if (!nullToAbsent || durationMinutes != null) {
      map['duration_minutes'] = Variable<int>(durationMinutes);
    }
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    if (!nullToAbsent || tagId != null) {
      map['tag_id'] = Variable<String>(tagId);
    }
    if (!nullToAbsent || reminderMinutesBefore != null) {
      map['reminder_minutes_before'] = Variable<int>(reminderMinutesBefore);
    }
    if (!nullToAbsent || skippedAt != null) {
      map['skipped_at'] = Variable<String>(skippedAt);
    }
    if (!nullToAbsent || completionOverride != null) {
      map['completion_override'] = Variable<bool>(completionOverride);
    }
    if (!nullToAbsent || completionChangedAt != null) {
      map['completion_changed_at'] = Variable<String>(completionChangedAt);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<String>(deletedAt);
    }
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  PlanOccurrenceOverridesCompanion toCompanion(bool nullToAbsent) {
    return PlanOccurrenceOverridesCompanion(
      itemId: Value(itemId),
      originalDate: Value(originalDate),
      scheduledDate: scheduledDate == null && nullToAbsent
          ? const Value.absent()
          : Value(scheduledDate),
      startMinute: startMinute == null && nullToAbsent
          ? const Value.absent()
          : Value(startMinute),
      durationMinutes: durationMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(durationMinutes),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      tagId: tagId == null && nullToAbsent
          ? const Value.absent()
          : Value(tagId),
      reminderMinutesBefore: reminderMinutesBefore == null && nullToAbsent
          ? const Value.absent()
          : Value(reminderMinutesBefore),
      skippedAt: skippedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(skippedAt),
      completionOverride: completionOverride == null && nullToAbsent
          ? const Value.absent()
          : Value(completionOverride),
      completionChangedAt: completionChangedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completionChangedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory PlanOccurrenceOverrideRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlanOccurrenceOverrideRow(
      itemId: serializer.fromJson<String>(json['itemId']),
      originalDate: serializer.fromJson<String>(json['originalDate']),
      scheduledDate: serializer.fromJson<String?>(json['scheduledDate']),
      startMinute: serializer.fromJson<int?>(json['startMinute']),
      durationMinutes: serializer.fromJson<int?>(json['durationMinutes']),
      title: serializer.fromJson<String?>(json['title']),
      tagId: serializer.fromJson<String?>(json['tagId']),
      reminderMinutesBefore: serializer.fromJson<int?>(
        json['reminderMinutesBefore'],
      ),
      skippedAt: serializer.fromJson<String?>(json['skippedAt']),
      completionOverride: serializer.fromJson<bool?>(
        json['completionOverride'],
      ),
      completionChangedAt: serializer.fromJson<String?>(
        json['completionChangedAt'],
      ),
      deletedAt: serializer.fromJson<String?>(json['deletedAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'itemId': serializer.toJson<String>(itemId),
      'originalDate': serializer.toJson<String>(originalDate),
      'scheduledDate': serializer.toJson<String?>(scheduledDate),
      'startMinute': serializer.toJson<int?>(startMinute),
      'durationMinutes': serializer.toJson<int?>(durationMinutes),
      'title': serializer.toJson<String?>(title),
      'tagId': serializer.toJson<String?>(tagId),
      'reminderMinutesBefore': serializer.toJson<int?>(reminderMinutesBefore),
      'skippedAt': serializer.toJson<String?>(skippedAt),
      'completionOverride': serializer.toJson<bool?>(completionOverride),
      'completionChangedAt': serializer.toJson<String?>(completionChangedAt),
      'deletedAt': serializer.toJson<String?>(deletedAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  PlanOccurrenceOverrideRow copyWith({
    String? itemId,
    String? originalDate,
    Value<String?> scheduledDate = const Value.absent(),
    Value<int?> startMinute = const Value.absent(),
    Value<int?> durationMinutes = const Value.absent(),
    Value<String?> title = const Value.absent(),
    Value<String?> tagId = const Value.absent(),
    Value<int?> reminderMinutesBefore = const Value.absent(),
    Value<String?> skippedAt = const Value.absent(),
    Value<bool?> completionOverride = const Value.absent(),
    Value<String?> completionChangedAt = const Value.absent(),
    Value<String?> deletedAt = const Value.absent(),
    String? updatedAt,
  }) => PlanOccurrenceOverrideRow(
    itemId: itemId ?? this.itemId,
    originalDate: originalDate ?? this.originalDate,
    scheduledDate: scheduledDate.present
        ? scheduledDate.value
        : this.scheduledDate,
    startMinute: startMinute.present ? startMinute.value : this.startMinute,
    durationMinutes: durationMinutes.present
        ? durationMinutes.value
        : this.durationMinutes,
    title: title.present ? title.value : this.title,
    tagId: tagId.present ? tagId.value : this.tagId,
    reminderMinutesBefore: reminderMinutesBefore.present
        ? reminderMinutesBefore.value
        : this.reminderMinutesBefore,
    skippedAt: skippedAt.present ? skippedAt.value : this.skippedAt,
    completionOverride: completionOverride.present
        ? completionOverride.value
        : this.completionOverride,
    completionChangedAt: completionChangedAt.present
        ? completionChangedAt.value
        : this.completionChangedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PlanOccurrenceOverrideRow copyWithCompanion(
    PlanOccurrenceOverridesCompanion data,
  ) {
    return PlanOccurrenceOverrideRow(
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      originalDate: data.originalDate.present
          ? data.originalDate.value
          : this.originalDate,
      scheduledDate: data.scheduledDate.present
          ? data.scheduledDate.value
          : this.scheduledDate,
      startMinute: data.startMinute.present
          ? data.startMinute.value
          : this.startMinute,
      durationMinutes: data.durationMinutes.present
          ? data.durationMinutes.value
          : this.durationMinutes,
      title: data.title.present ? data.title.value : this.title,
      tagId: data.tagId.present ? data.tagId.value : this.tagId,
      reminderMinutesBefore: data.reminderMinutesBefore.present
          ? data.reminderMinutesBefore.value
          : this.reminderMinutesBefore,
      skippedAt: data.skippedAt.present ? data.skippedAt.value : this.skippedAt,
      completionOverride: data.completionOverride.present
          ? data.completionOverride.value
          : this.completionOverride,
      completionChangedAt: data.completionChangedAt.present
          ? data.completionChangedAt.value
          : this.completionChangedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlanOccurrenceOverrideRow(')
          ..write('itemId: $itemId, ')
          ..write('originalDate: $originalDate, ')
          ..write('scheduledDate: $scheduledDate, ')
          ..write('startMinute: $startMinute, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('title: $title, ')
          ..write('tagId: $tagId, ')
          ..write('reminderMinutesBefore: $reminderMinutesBefore, ')
          ..write('skippedAt: $skippedAt, ')
          ..write('completionOverride: $completionOverride, ')
          ..write('completionChangedAt: $completionChangedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    itemId,
    originalDate,
    scheduledDate,
    startMinute,
    durationMinutes,
    title,
    tagId,
    reminderMinutesBefore,
    skippedAt,
    completionOverride,
    completionChangedAt,
    deletedAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlanOccurrenceOverrideRow &&
          other.itemId == this.itemId &&
          other.originalDate == this.originalDate &&
          other.scheduledDate == this.scheduledDate &&
          other.startMinute == this.startMinute &&
          other.durationMinutes == this.durationMinutes &&
          other.title == this.title &&
          other.tagId == this.tagId &&
          other.reminderMinutesBefore == this.reminderMinutesBefore &&
          other.skippedAt == this.skippedAt &&
          other.completionOverride == this.completionOverride &&
          other.completionChangedAt == this.completionChangedAt &&
          other.deletedAt == this.deletedAt &&
          other.updatedAt == this.updatedAt);
}

class PlanOccurrenceOverridesCompanion
    extends UpdateCompanion<PlanOccurrenceOverrideRow> {
  final Value<String> itemId;
  final Value<String> originalDate;
  final Value<String?> scheduledDate;
  final Value<int?> startMinute;
  final Value<int?> durationMinutes;
  final Value<String?> title;
  final Value<String?> tagId;
  final Value<int?> reminderMinutesBefore;
  final Value<String?> skippedAt;
  final Value<bool?> completionOverride;
  final Value<String?> completionChangedAt;
  final Value<String?> deletedAt;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const PlanOccurrenceOverridesCompanion({
    this.itemId = const Value.absent(),
    this.originalDate = const Value.absent(),
    this.scheduledDate = const Value.absent(),
    this.startMinute = const Value.absent(),
    this.durationMinutes = const Value.absent(),
    this.title = const Value.absent(),
    this.tagId = const Value.absent(),
    this.reminderMinutesBefore = const Value.absent(),
    this.skippedAt = const Value.absent(),
    this.completionOverride = const Value.absent(),
    this.completionChangedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlanOccurrenceOverridesCompanion.insert({
    required String itemId,
    required String originalDate,
    this.scheduledDate = const Value.absent(),
    this.startMinute = const Value.absent(),
    this.durationMinutes = const Value.absent(),
    this.title = const Value.absent(),
    this.tagId = const Value.absent(),
    this.reminderMinutesBefore = const Value.absent(),
    this.skippedAt = const Value.absent(),
    this.completionOverride = const Value.absent(),
    this.completionChangedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String updatedAt,
    this.rowid = const Value.absent(),
  }) : itemId = Value(itemId),
       originalDate = Value(originalDate),
       updatedAt = Value(updatedAt);
  static Insertable<PlanOccurrenceOverrideRow> custom({
    Expression<String>? itemId,
    Expression<String>? originalDate,
    Expression<String>? scheduledDate,
    Expression<int>? startMinute,
    Expression<int>? durationMinutes,
    Expression<String>? title,
    Expression<String>? tagId,
    Expression<int>? reminderMinutesBefore,
    Expression<String>? skippedAt,
    Expression<bool>? completionOverride,
    Expression<String>? completionChangedAt,
    Expression<String>? deletedAt,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (itemId != null) 'item_id': itemId,
      if (originalDate != null) 'original_date': originalDate,
      if (scheduledDate != null) 'scheduled_date': scheduledDate,
      if (startMinute != null) 'start_minute': startMinute,
      if (durationMinutes != null) 'duration_minutes': durationMinutes,
      if (title != null) 'title': title,
      if (tagId != null) 'tag_id': tagId,
      if (reminderMinutesBefore != null)
        'reminder_minutes_before': reminderMinutesBefore,
      if (skippedAt != null) 'skipped_at': skippedAt,
      if (completionOverride != null) 'completion_override': completionOverride,
      if (completionChangedAt != null)
        'completion_changed_at': completionChangedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlanOccurrenceOverridesCompanion copyWith({
    Value<String>? itemId,
    Value<String>? originalDate,
    Value<String?>? scheduledDate,
    Value<int?>? startMinute,
    Value<int?>? durationMinutes,
    Value<String?>? title,
    Value<String?>? tagId,
    Value<int?>? reminderMinutesBefore,
    Value<String?>? skippedAt,
    Value<bool?>? completionOverride,
    Value<String?>? completionChangedAt,
    Value<String?>? deletedAt,
    Value<String>? updatedAt,
    Value<int>? rowid,
  }) {
    return PlanOccurrenceOverridesCompanion(
      itemId: itemId ?? this.itemId,
      originalDate: originalDate ?? this.originalDate,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      startMinute: startMinute ?? this.startMinute,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      title: title ?? this.title,
      tagId: tagId ?? this.tagId,
      reminderMinutesBefore:
          reminderMinutesBefore ?? this.reminderMinutesBefore,
      skippedAt: skippedAt ?? this.skippedAt,
      completionOverride: completionOverride ?? this.completionOverride,
      completionChangedAt: completionChangedAt ?? this.completionChangedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (originalDate.present) {
      map['original_date'] = Variable<String>(originalDate.value);
    }
    if (scheduledDate.present) {
      map['scheduled_date'] = Variable<String>(scheduledDate.value);
    }
    if (startMinute.present) {
      map['start_minute'] = Variable<int>(startMinute.value);
    }
    if (durationMinutes.present) {
      map['duration_minutes'] = Variable<int>(durationMinutes.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (tagId.present) {
      map['tag_id'] = Variable<String>(tagId.value);
    }
    if (reminderMinutesBefore.present) {
      map['reminder_minutes_before'] = Variable<int>(
        reminderMinutesBefore.value,
      );
    }
    if (skippedAt.present) {
      map['skipped_at'] = Variable<String>(skippedAt.value);
    }
    if (completionOverride.present) {
      map['completion_override'] = Variable<bool>(completionOverride.value);
    }
    if (completionChangedAt.present) {
      map['completion_changed_at'] = Variable<String>(
        completionChangedAt.value,
      );
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<String>(deletedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlanOccurrenceOverridesCompanion(')
          ..write('itemId: $itemId, ')
          ..write('originalDate: $originalDate, ')
          ..write('scheduledDate: $scheduledDate, ')
          ..write('startMinute: $startMinute, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('title: $title, ')
          ..write('tagId: $tagId, ')
          ..write('reminderMinutesBefore: $reminderMinutesBefore, ')
          ..write('skippedAt: $skippedAt, ')
          ..write('completionOverride: $completionOverride, ')
          ..write('completionChangedAt: $completionChangedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RoamSessionsTable extends RoamSessions
    with TableInfo<$RoamSessionsTable, RoamSessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoamSessionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _placeIdMeta = const VerificationMeta(
    'placeId',
  );
  @override
  late final GeneratedColumn<String> placeId = GeneratedColumn<String>(
    'place_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seedMeta = const VerificationMeta('seed');
  @override
  late final GeneratedColumn<String> seed = GeneratedColumn<String>(
    'seed',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _graphVersionMeta = const VerificationMeta(
    'graphVersion',
  );
  @override
  late final GeneratedColumn<String> graphVersion = GeneratedColumn<String>(
    'graph_version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _algorithmVersionMeta = const VerificationMeta(
    'algorithmVersion',
  );
  @override
  late final GeneratedColumn<String> algorithmVersion = GeneratedColumn<String>(
    'algorithm_version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _distanceMMeta = const VerificationMeta(
    'distanceM',
  );
  @override
  late final GeneratedColumn<double> distanceM = GeneratedColumn<double>(
    'distance_m',
    aliasedName,
    false,
    type: DriftSqlType.double,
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
  static const VerificationMeta _timerModeMeta = const VerificationMeta(
    'timerMode',
  );
  @override
  late final GeneratedColumn<String> timerMode = GeneratedColumn<String>(
    'timer_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _encountersJsonMeta = const VerificationMeta(
    'encountersJson',
  );
  @override
  late final GeneratedColumn<String> encountersJson = GeneratedColumn<String>(
    'encounters_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _journalPageIdMeta = const VerificationMeta(
    'journalPageId',
  );
  @override
  late final GeneratedColumn<String> journalPageId = GeneratedColumn<String>(
    'journal_page_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _trekIdMeta = const VerificationMeta('trekId');
  @override
  late final GeneratedColumn<String> trekId = GeneratedColumn<String>(
    'trek_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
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
  static const VerificationMeta _routeSnapshotJsonMeta = const VerificationMeta(
    'routeSnapshotJson',
  );
  @override
  late final GeneratedColumn<String> routeSnapshotJson =
      GeneratedColumn<String>(
        'route_snapshot_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    routeId,
    placeId,
    seed,
    graphVersion,
    algorithmVersion,
    startedAt,
    endedAt,
    distanceM,
    effectiveSeconds,
    durationMinutes,
    timerMode,
    encountersJson,
    journalPageId,
    trekId,
    sessionId,
    routeSnapshotJson,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'roam_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<RoamSessionRow> instance, {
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
    if (data.containsKey('place_id')) {
      context.handle(
        _placeIdMeta,
        placeId.isAcceptableOrUnknown(data['place_id']!, _placeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_placeIdMeta);
    }
    if (data.containsKey('seed')) {
      context.handle(
        _seedMeta,
        seed.isAcceptableOrUnknown(data['seed']!, _seedMeta),
      );
    } else if (isInserting) {
      context.missing(_seedMeta);
    }
    if (data.containsKey('graph_version')) {
      context.handle(
        _graphVersionMeta,
        graphVersion.isAcceptableOrUnknown(
          data['graph_version']!,
          _graphVersionMeta,
        ),
      );
    }
    if (data.containsKey('algorithm_version')) {
      context.handle(
        _algorithmVersionMeta,
        algorithmVersion.isAcceptableOrUnknown(
          data['algorithm_version']!,
          _algorithmVersionMeta,
        ),
      );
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
    if (data.containsKey('distance_m')) {
      context.handle(
        _distanceMMeta,
        distanceM.isAcceptableOrUnknown(data['distance_m']!, _distanceMMeta),
      );
    } else if (isInserting) {
      context.missing(_distanceMMeta);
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
    if (data.containsKey('timer_mode')) {
      context.handle(
        _timerModeMeta,
        timerMode.isAcceptableOrUnknown(data['timer_mode']!, _timerModeMeta),
      );
    } else if (isInserting) {
      context.missing(_timerModeMeta);
    }
    if (data.containsKey('encounters_json')) {
      context.handle(
        _encountersJsonMeta,
        encountersJson.isAcceptableOrUnknown(
          data['encounters_json']!,
          _encountersJsonMeta,
        ),
      );
    }
    if (data.containsKey('journal_page_id')) {
      context.handle(
        _journalPageIdMeta,
        journalPageId.isAcceptableOrUnknown(
          data['journal_page_id']!,
          _journalPageIdMeta,
        ),
      );
    }
    if (data.containsKey('trek_id')) {
      context.handle(
        _trekIdMeta,
        trekId.isAcceptableOrUnknown(data['trek_id']!, _trekIdMeta),
      );
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    }
    if (data.containsKey('route_snapshot_json')) {
      context.handle(
        _routeSnapshotJsonMeta,
        routeSnapshotJson.isAcceptableOrUnknown(
          data['route_snapshot_json']!,
          _routeSnapshotJsonMeta,
        ),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RoamSessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RoamSessionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      routeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}route_id'],
      )!,
      placeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}place_id'],
      )!,
      seed: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}seed'],
      )!,
      graphVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}graph_version'],
      ),
      algorithmVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}algorithm_version'],
      ),
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}started_at'],
      )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ended_at'],
      )!,
      distanceM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}distance_m'],
      )!,
      effectiveSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}effective_seconds'],
      )!,
      durationMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_minutes'],
      )!,
      timerMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}timer_mode'],
      )!,
      encountersJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}encounters_json'],
      )!,
      journalPageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}journal_page_id'],
      ),
      trekId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trek_id'],
      ),
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      ),
      routeSnapshotJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}route_snapshot_json'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $RoamSessionsTable createAlias(String alias) {
    return $RoamSessionsTable(attachedDatabase, alias);
  }
}

class RoamSessionRow extends DataClass implements Insertable<RoamSessionRow> {
  final String id;
  final String routeId;
  final String placeId;
  final String seed;
  final String? graphVersion;
  final String? algorithmVersion;
  final String startedAt;
  final String endedAt;
  final double distanceM;
  final double effectiveSeconds;
  final int durationMinutes;
  final String timerMode;
  final String encountersJson;
  final String? journalPageId;
  final String? trekId;
  final String? sessionId;
  final String? routeSnapshotJson;
  final String createdAt;
  const RoamSessionRow({
    required this.id,
    required this.routeId,
    required this.placeId,
    required this.seed,
    this.graphVersion,
    this.algorithmVersion,
    required this.startedAt,
    required this.endedAt,
    required this.distanceM,
    required this.effectiveSeconds,
    required this.durationMinutes,
    required this.timerMode,
    required this.encountersJson,
    this.journalPageId,
    this.trekId,
    this.sessionId,
    this.routeSnapshotJson,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['route_id'] = Variable<String>(routeId);
    map['place_id'] = Variable<String>(placeId);
    map['seed'] = Variable<String>(seed);
    if (!nullToAbsent || graphVersion != null) {
      map['graph_version'] = Variable<String>(graphVersion);
    }
    if (!nullToAbsent || algorithmVersion != null) {
      map['algorithm_version'] = Variable<String>(algorithmVersion);
    }
    map['started_at'] = Variable<String>(startedAt);
    map['ended_at'] = Variable<String>(endedAt);
    map['distance_m'] = Variable<double>(distanceM);
    map['effective_seconds'] = Variable<double>(effectiveSeconds);
    map['duration_minutes'] = Variable<int>(durationMinutes);
    map['timer_mode'] = Variable<String>(timerMode);
    map['encounters_json'] = Variable<String>(encountersJson);
    if (!nullToAbsent || journalPageId != null) {
      map['journal_page_id'] = Variable<String>(journalPageId);
    }
    if (!nullToAbsent || trekId != null) {
      map['trek_id'] = Variable<String>(trekId);
    }
    if (!nullToAbsent || sessionId != null) {
      map['session_id'] = Variable<String>(sessionId);
    }
    if (!nullToAbsent || routeSnapshotJson != null) {
      map['route_snapshot_json'] = Variable<String>(routeSnapshotJson);
    }
    map['created_at'] = Variable<String>(createdAt);
    return map;
  }

  RoamSessionsCompanion toCompanion(bool nullToAbsent) {
    return RoamSessionsCompanion(
      id: Value(id),
      routeId: Value(routeId),
      placeId: Value(placeId),
      seed: Value(seed),
      graphVersion: graphVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(graphVersion),
      algorithmVersion: algorithmVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(algorithmVersion),
      startedAt: Value(startedAt),
      endedAt: Value(endedAt),
      distanceM: Value(distanceM),
      effectiveSeconds: Value(effectiveSeconds),
      durationMinutes: Value(durationMinutes),
      timerMode: Value(timerMode),
      encountersJson: Value(encountersJson),
      journalPageId: journalPageId == null && nullToAbsent
          ? const Value.absent()
          : Value(journalPageId),
      trekId: trekId == null && nullToAbsent
          ? const Value.absent()
          : Value(trekId),
      sessionId: sessionId == null && nullToAbsent
          ? const Value.absent()
          : Value(sessionId),
      routeSnapshotJson: routeSnapshotJson == null && nullToAbsent
          ? const Value.absent()
          : Value(routeSnapshotJson),
      createdAt: Value(createdAt),
    );
  }

  factory RoamSessionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RoamSessionRow(
      id: serializer.fromJson<String>(json['id']),
      routeId: serializer.fromJson<String>(json['routeId']),
      placeId: serializer.fromJson<String>(json['placeId']),
      seed: serializer.fromJson<String>(json['seed']),
      graphVersion: serializer.fromJson<String?>(json['graphVersion']),
      algorithmVersion: serializer.fromJson<String?>(json['algorithmVersion']),
      startedAt: serializer.fromJson<String>(json['startedAt']),
      endedAt: serializer.fromJson<String>(json['endedAt']),
      distanceM: serializer.fromJson<double>(json['distanceM']),
      effectiveSeconds: serializer.fromJson<double>(json['effectiveSeconds']),
      durationMinutes: serializer.fromJson<int>(json['durationMinutes']),
      timerMode: serializer.fromJson<String>(json['timerMode']),
      encountersJson: serializer.fromJson<String>(json['encountersJson']),
      journalPageId: serializer.fromJson<String?>(json['journalPageId']),
      trekId: serializer.fromJson<String?>(json['trekId']),
      sessionId: serializer.fromJson<String?>(json['sessionId']),
      routeSnapshotJson: serializer.fromJson<String?>(
        json['routeSnapshotJson'],
      ),
      createdAt: serializer.fromJson<String>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'routeId': serializer.toJson<String>(routeId),
      'placeId': serializer.toJson<String>(placeId),
      'seed': serializer.toJson<String>(seed),
      'graphVersion': serializer.toJson<String?>(graphVersion),
      'algorithmVersion': serializer.toJson<String?>(algorithmVersion),
      'startedAt': serializer.toJson<String>(startedAt),
      'endedAt': serializer.toJson<String>(endedAt),
      'distanceM': serializer.toJson<double>(distanceM),
      'effectiveSeconds': serializer.toJson<double>(effectiveSeconds),
      'durationMinutes': serializer.toJson<int>(durationMinutes),
      'timerMode': serializer.toJson<String>(timerMode),
      'encountersJson': serializer.toJson<String>(encountersJson),
      'journalPageId': serializer.toJson<String?>(journalPageId),
      'trekId': serializer.toJson<String?>(trekId),
      'sessionId': serializer.toJson<String?>(sessionId),
      'routeSnapshotJson': serializer.toJson<String?>(routeSnapshotJson),
      'createdAt': serializer.toJson<String>(createdAt),
    };
  }

  RoamSessionRow copyWith({
    String? id,
    String? routeId,
    String? placeId,
    String? seed,
    Value<String?> graphVersion = const Value.absent(),
    Value<String?> algorithmVersion = const Value.absent(),
    String? startedAt,
    String? endedAt,
    double? distanceM,
    double? effectiveSeconds,
    int? durationMinutes,
    String? timerMode,
    String? encountersJson,
    Value<String?> journalPageId = const Value.absent(),
    Value<String?> trekId = const Value.absent(),
    Value<String?> sessionId = const Value.absent(),
    Value<String?> routeSnapshotJson = const Value.absent(),
    String? createdAt,
  }) => RoamSessionRow(
    id: id ?? this.id,
    routeId: routeId ?? this.routeId,
    placeId: placeId ?? this.placeId,
    seed: seed ?? this.seed,
    graphVersion: graphVersion.present ? graphVersion.value : this.graphVersion,
    algorithmVersion: algorithmVersion.present
        ? algorithmVersion.value
        : this.algorithmVersion,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt ?? this.endedAt,
    distanceM: distanceM ?? this.distanceM,
    effectiveSeconds: effectiveSeconds ?? this.effectiveSeconds,
    durationMinutes: durationMinutes ?? this.durationMinutes,
    timerMode: timerMode ?? this.timerMode,
    encountersJson: encountersJson ?? this.encountersJson,
    journalPageId: journalPageId.present
        ? journalPageId.value
        : this.journalPageId,
    trekId: trekId.present ? trekId.value : this.trekId,
    sessionId: sessionId.present ? sessionId.value : this.sessionId,
    routeSnapshotJson: routeSnapshotJson.present
        ? routeSnapshotJson.value
        : this.routeSnapshotJson,
    createdAt: createdAt ?? this.createdAt,
  );
  RoamSessionRow copyWithCompanion(RoamSessionsCompanion data) {
    return RoamSessionRow(
      id: data.id.present ? data.id.value : this.id,
      routeId: data.routeId.present ? data.routeId.value : this.routeId,
      placeId: data.placeId.present ? data.placeId.value : this.placeId,
      seed: data.seed.present ? data.seed.value : this.seed,
      graphVersion: data.graphVersion.present
          ? data.graphVersion.value
          : this.graphVersion,
      algorithmVersion: data.algorithmVersion.present
          ? data.algorithmVersion.value
          : this.algorithmVersion,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      distanceM: data.distanceM.present ? data.distanceM.value : this.distanceM,
      effectiveSeconds: data.effectiveSeconds.present
          ? data.effectiveSeconds.value
          : this.effectiveSeconds,
      durationMinutes: data.durationMinutes.present
          ? data.durationMinutes.value
          : this.durationMinutes,
      timerMode: data.timerMode.present ? data.timerMode.value : this.timerMode,
      encountersJson: data.encountersJson.present
          ? data.encountersJson.value
          : this.encountersJson,
      journalPageId: data.journalPageId.present
          ? data.journalPageId.value
          : this.journalPageId,
      trekId: data.trekId.present ? data.trekId.value : this.trekId,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      routeSnapshotJson: data.routeSnapshotJson.present
          ? data.routeSnapshotJson.value
          : this.routeSnapshotJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RoamSessionRow(')
          ..write('id: $id, ')
          ..write('routeId: $routeId, ')
          ..write('placeId: $placeId, ')
          ..write('seed: $seed, ')
          ..write('graphVersion: $graphVersion, ')
          ..write('algorithmVersion: $algorithmVersion, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('distanceM: $distanceM, ')
          ..write('effectiveSeconds: $effectiveSeconds, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('timerMode: $timerMode, ')
          ..write('encountersJson: $encountersJson, ')
          ..write('journalPageId: $journalPageId, ')
          ..write('trekId: $trekId, ')
          ..write('sessionId: $sessionId, ')
          ..write('routeSnapshotJson: $routeSnapshotJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    routeId,
    placeId,
    seed,
    graphVersion,
    algorithmVersion,
    startedAt,
    endedAt,
    distanceM,
    effectiveSeconds,
    durationMinutes,
    timerMode,
    encountersJson,
    journalPageId,
    trekId,
    sessionId,
    routeSnapshotJson,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RoamSessionRow &&
          other.id == this.id &&
          other.routeId == this.routeId &&
          other.placeId == this.placeId &&
          other.seed == this.seed &&
          other.graphVersion == this.graphVersion &&
          other.algorithmVersion == this.algorithmVersion &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.distanceM == this.distanceM &&
          other.effectiveSeconds == this.effectiveSeconds &&
          other.durationMinutes == this.durationMinutes &&
          other.timerMode == this.timerMode &&
          other.encountersJson == this.encountersJson &&
          other.journalPageId == this.journalPageId &&
          other.trekId == this.trekId &&
          other.sessionId == this.sessionId &&
          other.routeSnapshotJson == this.routeSnapshotJson &&
          other.createdAt == this.createdAt);
}

class RoamSessionsCompanion extends UpdateCompanion<RoamSessionRow> {
  final Value<String> id;
  final Value<String> routeId;
  final Value<String> placeId;
  final Value<String> seed;
  final Value<String?> graphVersion;
  final Value<String?> algorithmVersion;
  final Value<String> startedAt;
  final Value<String> endedAt;
  final Value<double> distanceM;
  final Value<double> effectiveSeconds;
  final Value<int> durationMinutes;
  final Value<String> timerMode;
  final Value<String> encountersJson;
  final Value<String?> journalPageId;
  final Value<String?> trekId;
  final Value<String?> sessionId;
  final Value<String?> routeSnapshotJson;
  final Value<String> createdAt;
  final Value<int> rowid;
  const RoamSessionsCompanion({
    this.id = const Value.absent(),
    this.routeId = const Value.absent(),
    this.placeId = const Value.absent(),
    this.seed = const Value.absent(),
    this.graphVersion = const Value.absent(),
    this.algorithmVersion = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.distanceM = const Value.absent(),
    this.effectiveSeconds = const Value.absent(),
    this.durationMinutes = const Value.absent(),
    this.timerMode = const Value.absent(),
    this.encountersJson = const Value.absent(),
    this.journalPageId = const Value.absent(),
    this.trekId = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.routeSnapshotJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RoamSessionsCompanion.insert({
    required String id,
    required String routeId,
    required String placeId,
    required String seed,
    this.graphVersion = const Value.absent(),
    this.algorithmVersion = const Value.absent(),
    required String startedAt,
    required String endedAt,
    required double distanceM,
    required double effectiveSeconds,
    required int durationMinutes,
    required String timerMode,
    this.encountersJson = const Value.absent(),
    this.journalPageId = const Value.absent(),
    this.trekId = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.routeSnapshotJson = const Value.absent(),
    required String createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       routeId = Value(routeId),
       placeId = Value(placeId),
       seed = Value(seed),
       startedAt = Value(startedAt),
       endedAt = Value(endedAt),
       distanceM = Value(distanceM),
       effectiveSeconds = Value(effectiveSeconds),
       durationMinutes = Value(durationMinutes),
       timerMode = Value(timerMode),
       createdAt = Value(createdAt);
  static Insertable<RoamSessionRow> custom({
    Expression<String>? id,
    Expression<String>? routeId,
    Expression<String>? placeId,
    Expression<String>? seed,
    Expression<String>? graphVersion,
    Expression<String>? algorithmVersion,
    Expression<String>? startedAt,
    Expression<String>? endedAt,
    Expression<double>? distanceM,
    Expression<double>? effectiveSeconds,
    Expression<int>? durationMinutes,
    Expression<String>? timerMode,
    Expression<String>? encountersJson,
    Expression<String>? journalPageId,
    Expression<String>? trekId,
    Expression<String>? sessionId,
    Expression<String>? routeSnapshotJson,
    Expression<String>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (routeId != null) 'route_id': routeId,
      if (placeId != null) 'place_id': placeId,
      if (seed != null) 'seed': seed,
      if (graphVersion != null) 'graph_version': graphVersion,
      if (algorithmVersion != null) 'algorithm_version': algorithmVersion,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (distanceM != null) 'distance_m': distanceM,
      if (effectiveSeconds != null) 'effective_seconds': effectiveSeconds,
      if (durationMinutes != null) 'duration_minutes': durationMinutes,
      if (timerMode != null) 'timer_mode': timerMode,
      if (encountersJson != null) 'encounters_json': encountersJson,
      if (journalPageId != null) 'journal_page_id': journalPageId,
      if (trekId != null) 'trek_id': trekId,
      if (sessionId != null) 'session_id': sessionId,
      if (routeSnapshotJson != null) 'route_snapshot_json': routeSnapshotJson,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RoamSessionsCompanion copyWith({
    Value<String>? id,
    Value<String>? routeId,
    Value<String>? placeId,
    Value<String>? seed,
    Value<String?>? graphVersion,
    Value<String?>? algorithmVersion,
    Value<String>? startedAt,
    Value<String>? endedAt,
    Value<double>? distanceM,
    Value<double>? effectiveSeconds,
    Value<int>? durationMinutes,
    Value<String>? timerMode,
    Value<String>? encountersJson,
    Value<String?>? journalPageId,
    Value<String?>? trekId,
    Value<String?>? sessionId,
    Value<String?>? routeSnapshotJson,
    Value<String>? createdAt,
    Value<int>? rowid,
  }) {
    return RoamSessionsCompanion(
      id: id ?? this.id,
      routeId: routeId ?? this.routeId,
      placeId: placeId ?? this.placeId,
      seed: seed ?? this.seed,
      graphVersion: graphVersion ?? this.graphVersion,
      algorithmVersion: algorithmVersion ?? this.algorithmVersion,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      distanceM: distanceM ?? this.distanceM,
      effectiveSeconds: effectiveSeconds ?? this.effectiveSeconds,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      timerMode: timerMode ?? this.timerMode,
      encountersJson: encountersJson ?? this.encountersJson,
      journalPageId: journalPageId ?? this.journalPageId,
      trekId: trekId ?? this.trekId,
      sessionId: sessionId ?? this.sessionId,
      routeSnapshotJson: routeSnapshotJson ?? this.routeSnapshotJson,
      createdAt: createdAt ?? this.createdAt,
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
    if (placeId.present) {
      map['place_id'] = Variable<String>(placeId.value);
    }
    if (seed.present) {
      map['seed'] = Variable<String>(seed.value);
    }
    if (graphVersion.present) {
      map['graph_version'] = Variable<String>(graphVersion.value);
    }
    if (algorithmVersion.present) {
      map['algorithm_version'] = Variable<String>(algorithmVersion.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<String>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<String>(endedAt.value);
    }
    if (distanceM.present) {
      map['distance_m'] = Variable<double>(distanceM.value);
    }
    if (effectiveSeconds.present) {
      map['effective_seconds'] = Variable<double>(effectiveSeconds.value);
    }
    if (durationMinutes.present) {
      map['duration_minutes'] = Variable<int>(durationMinutes.value);
    }
    if (timerMode.present) {
      map['timer_mode'] = Variable<String>(timerMode.value);
    }
    if (encountersJson.present) {
      map['encounters_json'] = Variable<String>(encountersJson.value);
    }
    if (journalPageId.present) {
      map['journal_page_id'] = Variable<String>(journalPageId.value);
    }
    if (trekId.present) {
      map['trek_id'] = Variable<String>(trekId.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (routeSnapshotJson.present) {
      map['route_snapshot_json'] = Variable<String>(routeSnapshotJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoamSessionsCompanion(')
          ..write('id: $id, ')
          ..write('routeId: $routeId, ')
          ..write('placeId: $placeId, ')
          ..write('seed: $seed, ')
          ..write('graphVersion: $graphVersion, ')
          ..write('algorithmVersion: $algorithmVersion, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('distanceM: $distanceM, ')
          ..write('effectiveSeconds: $effectiveSeconds, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('timerMode: $timerMode, ')
          ..write('encountersJson: $encountersJson, ')
          ..write('journalPageId: $journalPageId, ')
          ..write('trekId: $trekId, ')
          ..write('sessionId: $sessionId, ')
          ..write('routeSnapshotJson: $routeSnapshotJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AspirationsTable extends Aspirations
    with TableInfo<$AspirationsTable, AspirationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AspirationsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _placeIdMeta = const VerificationMeta(
    'placeId',
  );
  @override
  late final GeneratedColumn<String> placeId = GeneratedColumn<String>(
    'place_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _countryCodeMeta = const VerificationMeta(
    'countryCode',
  );
  @override
  late final GeneratedColumn<String> countryCode = GeneratedColumn<String>(
    'country_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
    'lat',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lngMeta = const VerificationMeta('lng');
  @override
  late final GeneratedColumn<double> lng = GeneratedColumn<double>(
    'lng',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _utcOffsetMinutesMeta = const VerificationMeta(
    'utcOffsetMinutes',
  );
  @override
  late final GeneratedColumn<int> utcOffsetMinutes = GeneratedColumn<int>(
    'utc_offset_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetDateMeta = const VerificationMeta(
    'targetDate',
  );
  @override
  late final GeneratedColumn<String> targetDate = GeneratedColumn<String>(
    'target_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetKmMeta = const VerificationMeta(
    'targetKm',
  );
  @override
  late final GeneratedColumn<double> targetKm = GeneratedColumn<double>(
    'target_km',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetFocusMinutesMeta =
      const VerificationMeta('targetFocusMinutes');
  @override
  late final GeneratedColumn<int> targetFocusMinutes = GeneratedColumn<int>(
    'target_focus_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _baselineKmMeta = const VerificationMeta(
    'baselineKm',
  );
  @override
  late final GeneratedColumn<double> baselineKm = GeneratedColumn<double>(
    'baseline_km',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _baselineFocusMinutesMeta =
      const VerificationMeta('baselineFocusMinutes');
  @override
  late final GeneratedColumn<double> baselineFocusMinutes =
      GeneratedColumn<double>(
        'baseline_focus_minutes',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('active'),
  );
  static const VerificationMeta _achievedAtMeta = const VerificationMeta(
    'achievedAt',
  );
  @override
  late final GeneratedColumn<String> achievedAt = GeneratedColumn<String>(
    'achieved_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoPathMeta = const VerificationMeta(
    'photoPath',
  );
  @override
  late final GeneratedColumn<String> photoPath = GeneratedColumn<String>(
    'photo_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    kind,
    title,
    placeId,
    countryCode,
    lat,
    lng,
    utcOffsetMinutes,
    note,
    targetDate,
    targetKm,
    targetFocusMinutes,
    baselineKm,
    baselineFocusMinutes,
    status,
    achievedAt,
    photoPath,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'aspirations';
  @override
  VerificationContext validateIntegrity(
    Insertable<AspirationRow> instance, {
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
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('place_id')) {
      context.handle(
        _placeIdMeta,
        placeId.isAcceptableOrUnknown(data['place_id']!, _placeIdMeta),
      );
    }
    if (data.containsKey('country_code')) {
      context.handle(
        _countryCodeMeta,
        countryCode.isAcceptableOrUnknown(
          data['country_code']!,
          _countryCodeMeta,
        ),
      );
    }
    if (data.containsKey('lat')) {
      context.handle(
        _latMeta,
        lat.isAcceptableOrUnknown(data['lat']!, _latMeta),
      );
    }
    if (data.containsKey('lng')) {
      context.handle(
        _lngMeta,
        lng.isAcceptableOrUnknown(data['lng']!, _lngMeta),
      );
    }
    if (data.containsKey('utc_offset_minutes')) {
      context.handle(
        _utcOffsetMinutesMeta,
        utcOffsetMinutes.isAcceptableOrUnknown(
          data['utc_offset_minutes']!,
          _utcOffsetMinutesMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('target_date')) {
      context.handle(
        _targetDateMeta,
        targetDate.isAcceptableOrUnknown(data['target_date']!, _targetDateMeta),
      );
    }
    if (data.containsKey('target_km')) {
      context.handle(
        _targetKmMeta,
        targetKm.isAcceptableOrUnknown(data['target_km']!, _targetKmMeta),
      );
    }
    if (data.containsKey('target_focus_minutes')) {
      context.handle(
        _targetFocusMinutesMeta,
        targetFocusMinutes.isAcceptableOrUnknown(
          data['target_focus_minutes']!,
          _targetFocusMinutesMeta,
        ),
      );
    }
    if (data.containsKey('baseline_km')) {
      context.handle(
        _baselineKmMeta,
        baselineKm.isAcceptableOrUnknown(data['baseline_km']!, _baselineKmMeta),
      );
    }
    if (data.containsKey('baseline_focus_minutes')) {
      context.handle(
        _baselineFocusMinutesMeta,
        baselineFocusMinutes.isAcceptableOrUnknown(
          data['baseline_focus_minutes']!,
          _baselineFocusMinutesMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('achieved_at')) {
      context.handle(
        _achievedAtMeta,
        achievedAt.isAcceptableOrUnknown(data['achieved_at']!, _achievedAtMeta),
      );
    }
    if (data.containsKey('photo_path')) {
      context.handle(
        _photoPathMeta,
        photoPath.isAcceptableOrUnknown(data['photo_path']!, _photoPathMeta),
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
  AspirationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AspirationRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      placeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}place_id'],
      ),
      countryCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}country_code'],
      ),
      lat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lat'],
      ),
      lng: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lng'],
      ),
      utcOffsetMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}utc_offset_minutes'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      targetDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_date'],
      ),
      targetKm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}target_km'],
      ),
      targetFocusMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_focus_minutes'],
      ),
      baselineKm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}baseline_km'],
      )!,
      baselineFocusMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}baseline_focus_minutes'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      achievedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}achieved_at'],
      ),
      photoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_path'],
      ),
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
  $AspirationsTable createAlias(String alias) {
    return $AspirationsTable(attachedDatabase, alias);
  }
}

class AspirationRow extends DataClass implements Insertable<AspirationRow> {
  final String id;
  final String kind;
  final String title;
  final String? placeId;
  final String? countryCode;
  final double? lat;
  final double? lng;
  final int? utcOffsetMinutes;
  final String? note;
  final String? targetDate;
  final double? targetKm;
  final int? targetFocusMinutes;
  final double baselineKm;
  final double baselineFocusMinutes;
  final String status;
  final String? achievedAt;
  final String? photoPath;
  final String createdAt;
  final String updatedAt;
  const AspirationRow({
    required this.id,
    required this.kind,
    required this.title,
    this.placeId,
    this.countryCode,
    this.lat,
    this.lng,
    this.utcOffsetMinutes,
    this.note,
    this.targetDate,
    this.targetKm,
    this.targetFocusMinutes,
    required this.baselineKm,
    required this.baselineFocusMinutes,
    required this.status,
    this.achievedAt,
    this.photoPath,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || placeId != null) {
      map['place_id'] = Variable<String>(placeId);
    }
    if (!nullToAbsent || countryCode != null) {
      map['country_code'] = Variable<String>(countryCode);
    }
    if (!nullToAbsent || lat != null) {
      map['lat'] = Variable<double>(lat);
    }
    if (!nullToAbsent || lng != null) {
      map['lng'] = Variable<double>(lng);
    }
    if (!nullToAbsent || utcOffsetMinutes != null) {
      map['utc_offset_minutes'] = Variable<int>(utcOffsetMinutes);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || targetDate != null) {
      map['target_date'] = Variable<String>(targetDate);
    }
    if (!nullToAbsent || targetKm != null) {
      map['target_km'] = Variable<double>(targetKm);
    }
    if (!nullToAbsent || targetFocusMinutes != null) {
      map['target_focus_minutes'] = Variable<int>(targetFocusMinutes);
    }
    map['baseline_km'] = Variable<double>(baselineKm);
    map['baseline_focus_minutes'] = Variable<double>(baselineFocusMinutes);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || achievedAt != null) {
      map['achieved_at'] = Variable<String>(achievedAt);
    }
    if (!nullToAbsent || photoPath != null) {
      map['photo_path'] = Variable<String>(photoPath);
    }
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  AspirationsCompanion toCompanion(bool nullToAbsent) {
    return AspirationsCompanion(
      id: Value(id),
      kind: Value(kind),
      title: Value(title),
      placeId: placeId == null && nullToAbsent
          ? const Value.absent()
          : Value(placeId),
      countryCode: countryCode == null && nullToAbsent
          ? const Value.absent()
          : Value(countryCode),
      lat: lat == null && nullToAbsent ? const Value.absent() : Value(lat),
      lng: lng == null && nullToAbsent ? const Value.absent() : Value(lng),
      utcOffsetMinutes: utcOffsetMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(utcOffsetMinutes),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      targetDate: targetDate == null && nullToAbsent
          ? const Value.absent()
          : Value(targetDate),
      targetKm: targetKm == null && nullToAbsent
          ? const Value.absent()
          : Value(targetKm),
      targetFocusMinutes: targetFocusMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(targetFocusMinutes),
      baselineKm: Value(baselineKm),
      baselineFocusMinutes: Value(baselineFocusMinutes),
      status: Value(status),
      achievedAt: achievedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(achievedAt),
      photoPath: photoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(photoPath),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory AspirationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AspirationRow(
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      title: serializer.fromJson<String>(json['title']),
      placeId: serializer.fromJson<String?>(json['placeId']),
      countryCode: serializer.fromJson<String?>(json['countryCode']),
      lat: serializer.fromJson<double?>(json['lat']),
      lng: serializer.fromJson<double?>(json['lng']),
      utcOffsetMinutes: serializer.fromJson<int?>(json['utcOffsetMinutes']),
      note: serializer.fromJson<String?>(json['note']),
      targetDate: serializer.fromJson<String?>(json['targetDate']),
      targetKm: serializer.fromJson<double?>(json['targetKm']),
      targetFocusMinutes: serializer.fromJson<int?>(json['targetFocusMinutes']),
      baselineKm: serializer.fromJson<double>(json['baselineKm']),
      baselineFocusMinutes: serializer.fromJson<double>(
        json['baselineFocusMinutes'],
      ),
      status: serializer.fromJson<String>(json['status']),
      achievedAt: serializer.fromJson<String?>(json['achievedAt']),
      photoPath: serializer.fromJson<String?>(json['photoPath']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
      'title': serializer.toJson<String>(title),
      'placeId': serializer.toJson<String?>(placeId),
      'countryCode': serializer.toJson<String?>(countryCode),
      'lat': serializer.toJson<double?>(lat),
      'lng': serializer.toJson<double?>(lng),
      'utcOffsetMinutes': serializer.toJson<int?>(utcOffsetMinutes),
      'note': serializer.toJson<String?>(note),
      'targetDate': serializer.toJson<String?>(targetDate),
      'targetKm': serializer.toJson<double?>(targetKm),
      'targetFocusMinutes': serializer.toJson<int?>(targetFocusMinutes),
      'baselineKm': serializer.toJson<double>(baselineKm),
      'baselineFocusMinutes': serializer.toJson<double>(baselineFocusMinutes),
      'status': serializer.toJson<String>(status),
      'achievedAt': serializer.toJson<String?>(achievedAt),
      'photoPath': serializer.toJson<String?>(photoPath),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  AspirationRow copyWith({
    String? id,
    String? kind,
    String? title,
    Value<String?> placeId = const Value.absent(),
    Value<String?> countryCode = const Value.absent(),
    Value<double?> lat = const Value.absent(),
    Value<double?> lng = const Value.absent(),
    Value<int?> utcOffsetMinutes = const Value.absent(),
    Value<String?> note = const Value.absent(),
    Value<String?> targetDate = const Value.absent(),
    Value<double?> targetKm = const Value.absent(),
    Value<int?> targetFocusMinutes = const Value.absent(),
    double? baselineKm,
    double? baselineFocusMinutes,
    String? status,
    Value<String?> achievedAt = const Value.absent(),
    Value<String?> photoPath = const Value.absent(),
    String? createdAt,
    String? updatedAt,
  }) => AspirationRow(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    title: title ?? this.title,
    placeId: placeId.present ? placeId.value : this.placeId,
    countryCode: countryCode.present ? countryCode.value : this.countryCode,
    lat: lat.present ? lat.value : this.lat,
    lng: lng.present ? lng.value : this.lng,
    utcOffsetMinutes: utcOffsetMinutes.present
        ? utcOffsetMinutes.value
        : this.utcOffsetMinutes,
    note: note.present ? note.value : this.note,
    targetDate: targetDate.present ? targetDate.value : this.targetDate,
    targetKm: targetKm.present ? targetKm.value : this.targetKm,
    targetFocusMinutes: targetFocusMinutes.present
        ? targetFocusMinutes.value
        : this.targetFocusMinutes,
    baselineKm: baselineKm ?? this.baselineKm,
    baselineFocusMinutes: baselineFocusMinutes ?? this.baselineFocusMinutes,
    status: status ?? this.status,
    achievedAt: achievedAt.present ? achievedAt.value : this.achievedAt,
    photoPath: photoPath.present ? photoPath.value : this.photoPath,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  AspirationRow copyWithCompanion(AspirationsCompanion data) {
    return AspirationRow(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      title: data.title.present ? data.title.value : this.title,
      placeId: data.placeId.present ? data.placeId.value : this.placeId,
      countryCode: data.countryCode.present
          ? data.countryCode.value
          : this.countryCode,
      lat: data.lat.present ? data.lat.value : this.lat,
      lng: data.lng.present ? data.lng.value : this.lng,
      utcOffsetMinutes: data.utcOffsetMinutes.present
          ? data.utcOffsetMinutes.value
          : this.utcOffsetMinutes,
      note: data.note.present ? data.note.value : this.note,
      targetDate: data.targetDate.present
          ? data.targetDate.value
          : this.targetDate,
      targetKm: data.targetKm.present ? data.targetKm.value : this.targetKm,
      targetFocusMinutes: data.targetFocusMinutes.present
          ? data.targetFocusMinutes.value
          : this.targetFocusMinutes,
      baselineKm: data.baselineKm.present
          ? data.baselineKm.value
          : this.baselineKm,
      baselineFocusMinutes: data.baselineFocusMinutes.present
          ? data.baselineFocusMinutes.value
          : this.baselineFocusMinutes,
      status: data.status.present ? data.status.value : this.status,
      achievedAt: data.achievedAt.present
          ? data.achievedAt.value
          : this.achievedAt,
      photoPath: data.photoPath.present ? data.photoPath.value : this.photoPath,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AspirationRow(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('title: $title, ')
          ..write('placeId: $placeId, ')
          ..write('countryCode: $countryCode, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('utcOffsetMinutes: $utcOffsetMinutes, ')
          ..write('note: $note, ')
          ..write('targetDate: $targetDate, ')
          ..write('targetKm: $targetKm, ')
          ..write('targetFocusMinutes: $targetFocusMinutes, ')
          ..write('baselineKm: $baselineKm, ')
          ..write('baselineFocusMinutes: $baselineFocusMinutes, ')
          ..write('status: $status, ')
          ..write('achievedAt: $achievedAt, ')
          ..write('photoPath: $photoPath, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    title,
    placeId,
    countryCode,
    lat,
    lng,
    utcOffsetMinutes,
    note,
    targetDate,
    targetKm,
    targetFocusMinutes,
    baselineKm,
    baselineFocusMinutes,
    status,
    achievedAt,
    photoPath,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AspirationRow &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.title == this.title &&
          other.placeId == this.placeId &&
          other.countryCode == this.countryCode &&
          other.lat == this.lat &&
          other.lng == this.lng &&
          other.utcOffsetMinutes == this.utcOffsetMinutes &&
          other.note == this.note &&
          other.targetDate == this.targetDate &&
          other.targetKm == this.targetKm &&
          other.targetFocusMinutes == this.targetFocusMinutes &&
          other.baselineKm == this.baselineKm &&
          other.baselineFocusMinutes == this.baselineFocusMinutes &&
          other.status == this.status &&
          other.achievedAt == this.achievedAt &&
          other.photoPath == this.photoPath &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class AspirationsCompanion extends UpdateCompanion<AspirationRow> {
  final Value<String> id;
  final Value<String> kind;
  final Value<String> title;
  final Value<String?> placeId;
  final Value<String?> countryCode;
  final Value<double?> lat;
  final Value<double?> lng;
  final Value<int?> utcOffsetMinutes;
  final Value<String?> note;
  final Value<String?> targetDate;
  final Value<double?> targetKm;
  final Value<int?> targetFocusMinutes;
  final Value<double> baselineKm;
  final Value<double> baselineFocusMinutes;
  final Value<String> status;
  final Value<String?> achievedAt;
  final Value<String?> photoPath;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const AspirationsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.title = const Value.absent(),
    this.placeId = const Value.absent(),
    this.countryCode = const Value.absent(),
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
    this.utcOffsetMinutes = const Value.absent(),
    this.note = const Value.absent(),
    this.targetDate = const Value.absent(),
    this.targetKm = const Value.absent(),
    this.targetFocusMinutes = const Value.absent(),
    this.baselineKm = const Value.absent(),
    this.baselineFocusMinutes = const Value.absent(),
    this.status = const Value.absent(),
    this.achievedAt = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AspirationsCompanion.insert({
    required String id,
    required String kind,
    required String title,
    this.placeId = const Value.absent(),
    this.countryCode = const Value.absent(),
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
    this.utcOffsetMinutes = const Value.absent(),
    this.note = const Value.absent(),
    this.targetDate = const Value.absent(),
    this.targetKm = const Value.absent(),
    this.targetFocusMinutes = const Value.absent(),
    this.baselineKm = const Value.absent(),
    this.baselineFocusMinutes = const Value.absent(),
    this.status = const Value.absent(),
    this.achievedAt = const Value.absent(),
    this.photoPath = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kind = Value(kind),
       title = Value(title),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<AspirationRow> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<String>? title,
    Expression<String>? placeId,
    Expression<String>? countryCode,
    Expression<double>? lat,
    Expression<double>? lng,
    Expression<int>? utcOffsetMinutes,
    Expression<String>? note,
    Expression<String>? targetDate,
    Expression<double>? targetKm,
    Expression<int>? targetFocusMinutes,
    Expression<double>? baselineKm,
    Expression<double>? baselineFocusMinutes,
    Expression<String>? status,
    Expression<String>? achievedAt,
    Expression<String>? photoPath,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (title != null) 'title': title,
      if (placeId != null) 'place_id': placeId,
      if (countryCode != null) 'country_code': countryCode,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
      if (utcOffsetMinutes != null) 'utc_offset_minutes': utcOffsetMinutes,
      if (note != null) 'note': note,
      if (targetDate != null) 'target_date': targetDate,
      if (targetKm != null) 'target_km': targetKm,
      if (targetFocusMinutes != null)
        'target_focus_minutes': targetFocusMinutes,
      if (baselineKm != null) 'baseline_km': baselineKm,
      if (baselineFocusMinutes != null)
        'baseline_focus_minutes': baselineFocusMinutes,
      if (status != null) 'status': status,
      if (achievedAt != null) 'achieved_at': achievedAt,
      if (photoPath != null) 'photo_path': photoPath,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AspirationsCompanion copyWith({
    Value<String>? id,
    Value<String>? kind,
    Value<String>? title,
    Value<String?>? placeId,
    Value<String?>? countryCode,
    Value<double?>? lat,
    Value<double?>? lng,
    Value<int?>? utcOffsetMinutes,
    Value<String?>? note,
    Value<String?>? targetDate,
    Value<double?>? targetKm,
    Value<int?>? targetFocusMinutes,
    Value<double>? baselineKm,
    Value<double>? baselineFocusMinutes,
    Value<String>? status,
    Value<String?>? achievedAt,
    Value<String?>? photoPath,
    Value<String>? createdAt,
    Value<String>? updatedAt,
    Value<int>? rowid,
  }) {
    return AspirationsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      title: title ?? this.title,
      placeId: placeId ?? this.placeId,
      countryCode: countryCode ?? this.countryCode,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      utcOffsetMinutes: utcOffsetMinutes ?? this.utcOffsetMinutes,
      note: note ?? this.note,
      targetDate: targetDate ?? this.targetDate,
      targetKm: targetKm ?? this.targetKm,
      targetFocusMinutes: targetFocusMinutes ?? this.targetFocusMinutes,
      baselineKm: baselineKm ?? this.baselineKm,
      baselineFocusMinutes: baselineFocusMinutes ?? this.baselineFocusMinutes,
      status: status ?? this.status,
      achievedAt: achievedAt ?? this.achievedAt,
      photoPath: photoPath ?? this.photoPath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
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
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (placeId.present) {
      map['place_id'] = Variable<String>(placeId.value);
    }
    if (countryCode.present) {
      map['country_code'] = Variable<String>(countryCode.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (lng.present) {
      map['lng'] = Variable<double>(lng.value);
    }
    if (utcOffsetMinutes.present) {
      map['utc_offset_minutes'] = Variable<int>(utcOffsetMinutes.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (targetDate.present) {
      map['target_date'] = Variable<String>(targetDate.value);
    }
    if (targetKm.present) {
      map['target_km'] = Variable<double>(targetKm.value);
    }
    if (targetFocusMinutes.present) {
      map['target_focus_minutes'] = Variable<int>(targetFocusMinutes.value);
    }
    if (baselineKm.present) {
      map['baseline_km'] = Variable<double>(baselineKm.value);
    }
    if (baselineFocusMinutes.present) {
      map['baseline_focus_minutes'] = Variable<double>(
        baselineFocusMinutes.value,
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (achievedAt.present) {
      map['achieved_at'] = Variable<String>(achievedAt.value);
    }
    if (photoPath.present) {
      map['photo_path'] = Variable<String>(photoPath.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AspirationsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('title: $title, ')
          ..write('placeId: $placeId, ')
          ..write('countryCode: $countryCode, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('utcOffsetMinutes: $utcOffsetMinutes, ')
          ..write('note: $note, ')
          ..write('targetDate: $targetDate, ')
          ..write('targetKm: $targetKm, ')
          ..write('targetFocusMinutes: $targetFocusMinutes, ')
          ..write('baselineKm: $baselineKm, ')
          ..write('baselineFocusMinutes: $baselineFocusMinutes, ')
          ..write('status: $status, ')
          ..write('achievedAt: $achievedAt, ')
          ..write('photoPath: $photoPath, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FutureLettersTable extends FutureLetters
    with TableInfo<$FutureLettersTable, FutureLetterRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FutureLettersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _aspirationIdMeta = const VerificationMeta(
    'aspirationId',
  );
  @override
  late final GeneratedColumn<String> aspirationId = GeneratedColumn<String>(
    'aspiration_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _routeIdMeta = const VerificationMeta(
    'routeId',
  );
  @override
  late final GeneratedColumn<String> routeId = GeneratedColumn<String>(
    'route_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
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
  static const VerificationMeta _deliverAtMeta = const VerificationMeta(
    'deliverAt',
  );
  @override
  late final GeneratedColumn<String> deliverAt = GeneratedColumn<String>(
    'deliver_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _openedAtMeta = const VerificationMeta(
    'openedAt',
  );
  @override
  late final GeneratedColumn<String> openedAt = GeneratedColumn<String>(
    'opened_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    aspirationId,
    routeId,
    body,
    createdAt,
    deliverAt,
    openedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'future_letters';
  @override
  VerificationContext validateIntegrity(
    Insertable<FutureLetterRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('aspiration_id')) {
      context.handle(
        _aspirationIdMeta,
        aspirationId.isAcceptableOrUnknown(
          data['aspiration_id']!,
          _aspirationIdMeta,
        ),
      );
    }
    if (data.containsKey('route_id')) {
      context.handle(
        _routeIdMeta,
        routeId.isAcceptableOrUnknown(data['route_id']!, _routeIdMeta),
      );
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('deliver_at')) {
      context.handle(
        _deliverAtMeta,
        deliverAt.isAcceptableOrUnknown(data['deliver_at']!, _deliverAtMeta),
      );
    }
    if (data.containsKey('opened_at')) {
      context.handle(
        _openedAtMeta,
        openedAt.isAcceptableOrUnknown(data['opened_at']!, _openedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FutureLetterRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FutureLetterRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      aspirationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}aspiration_id'],
      ),
      routeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}route_id'],
      ),
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      deliverAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deliver_at'],
      ),
      openedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}opened_at'],
      ),
    );
  }

  @override
  $FutureLettersTable createAlias(String alias) {
    return $FutureLettersTable(attachedDatabase, alias);
  }
}

class FutureLetterRow extends DataClass implements Insertable<FutureLetterRow> {
  final String id;
  final String? aspirationId;
  final String? routeId;
  final String body;
  final String createdAt;
  final String? deliverAt;
  final String? openedAt;
  const FutureLetterRow({
    required this.id,
    this.aspirationId,
    this.routeId,
    required this.body,
    required this.createdAt,
    this.deliverAt,
    this.openedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || aspirationId != null) {
      map['aspiration_id'] = Variable<String>(aspirationId);
    }
    if (!nullToAbsent || routeId != null) {
      map['route_id'] = Variable<String>(routeId);
    }
    map['body'] = Variable<String>(body);
    map['created_at'] = Variable<String>(createdAt);
    if (!nullToAbsent || deliverAt != null) {
      map['deliver_at'] = Variable<String>(deliverAt);
    }
    if (!nullToAbsent || openedAt != null) {
      map['opened_at'] = Variable<String>(openedAt);
    }
    return map;
  }

  FutureLettersCompanion toCompanion(bool nullToAbsent) {
    return FutureLettersCompanion(
      id: Value(id),
      aspirationId: aspirationId == null && nullToAbsent
          ? const Value.absent()
          : Value(aspirationId),
      routeId: routeId == null && nullToAbsent
          ? const Value.absent()
          : Value(routeId),
      body: Value(body),
      createdAt: Value(createdAt),
      deliverAt: deliverAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deliverAt),
      openedAt: openedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(openedAt),
    );
  }

  factory FutureLetterRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FutureLetterRow(
      id: serializer.fromJson<String>(json['id']),
      aspirationId: serializer.fromJson<String?>(json['aspirationId']),
      routeId: serializer.fromJson<String?>(json['routeId']),
      body: serializer.fromJson<String>(json['body']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      deliverAt: serializer.fromJson<String?>(json['deliverAt']),
      openedAt: serializer.fromJson<String?>(json['openedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'aspirationId': serializer.toJson<String?>(aspirationId),
      'routeId': serializer.toJson<String?>(routeId),
      'body': serializer.toJson<String>(body),
      'createdAt': serializer.toJson<String>(createdAt),
      'deliverAt': serializer.toJson<String?>(deliverAt),
      'openedAt': serializer.toJson<String?>(openedAt),
    };
  }

  FutureLetterRow copyWith({
    String? id,
    Value<String?> aspirationId = const Value.absent(),
    Value<String?> routeId = const Value.absent(),
    String? body,
    String? createdAt,
    Value<String?> deliverAt = const Value.absent(),
    Value<String?> openedAt = const Value.absent(),
  }) => FutureLetterRow(
    id: id ?? this.id,
    aspirationId: aspirationId.present ? aspirationId.value : this.aspirationId,
    routeId: routeId.present ? routeId.value : this.routeId,
    body: body ?? this.body,
    createdAt: createdAt ?? this.createdAt,
    deliverAt: deliverAt.present ? deliverAt.value : this.deliverAt,
    openedAt: openedAt.present ? openedAt.value : this.openedAt,
  );
  FutureLetterRow copyWithCompanion(FutureLettersCompanion data) {
    return FutureLetterRow(
      id: data.id.present ? data.id.value : this.id,
      aspirationId: data.aspirationId.present
          ? data.aspirationId.value
          : this.aspirationId,
      routeId: data.routeId.present ? data.routeId.value : this.routeId,
      body: data.body.present ? data.body.value : this.body,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      deliverAt: data.deliverAt.present ? data.deliverAt.value : this.deliverAt,
      openedAt: data.openedAt.present ? data.openedAt.value : this.openedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FutureLetterRow(')
          ..write('id: $id, ')
          ..write('aspirationId: $aspirationId, ')
          ..write('routeId: $routeId, ')
          ..write('body: $body, ')
          ..write('createdAt: $createdAt, ')
          ..write('deliverAt: $deliverAt, ')
          ..write('openedAt: $openedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    aspirationId,
    routeId,
    body,
    createdAt,
    deliverAt,
    openedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FutureLetterRow &&
          other.id == this.id &&
          other.aspirationId == this.aspirationId &&
          other.routeId == this.routeId &&
          other.body == this.body &&
          other.createdAt == this.createdAt &&
          other.deliverAt == this.deliverAt &&
          other.openedAt == this.openedAt);
}

class FutureLettersCompanion extends UpdateCompanion<FutureLetterRow> {
  final Value<String> id;
  final Value<String?> aspirationId;
  final Value<String?> routeId;
  final Value<String> body;
  final Value<String> createdAt;
  final Value<String?> deliverAt;
  final Value<String?> openedAt;
  final Value<int> rowid;
  const FutureLettersCompanion({
    this.id = const Value.absent(),
    this.aspirationId = const Value.absent(),
    this.routeId = const Value.absent(),
    this.body = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.deliverAt = const Value.absent(),
    this.openedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FutureLettersCompanion.insert({
    required String id,
    this.aspirationId = const Value.absent(),
    this.routeId = const Value.absent(),
    required String body,
    required String createdAt,
    this.deliverAt = const Value.absent(),
    this.openedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       body = Value(body),
       createdAt = Value(createdAt);
  static Insertable<FutureLetterRow> custom({
    Expression<String>? id,
    Expression<String>? aspirationId,
    Expression<String>? routeId,
    Expression<String>? body,
    Expression<String>? createdAt,
    Expression<String>? deliverAt,
    Expression<String>? openedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (aspirationId != null) 'aspiration_id': aspirationId,
      if (routeId != null) 'route_id': routeId,
      if (body != null) 'body': body,
      if (createdAt != null) 'created_at': createdAt,
      if (deliverAt != null) 'deliver_at': deliverAt,
      if (openedAt != null) 'opened_at': openedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FutureLettersCompanion copyWith({
    Value<String>? id,
    Value<String?>? aspirationId,
    Value<String?>? routeId,
    Value<String>? body,
    Value<String>? createdAt,
    Value<String?>? deliverAt,
    Value<String?>? openedAt,
    Value<int>? rowid,
  }) {
    return FutureLettersCompanion(
      id: id ?? this.id,
      aspirationId: aspirationId ?? this.aspirationId,
      routeId: routeId ?? this.routeId,
      body: body ?? this.body,
      createdAt: createdAt ?? this.createdAt,
      deliverAt: deliverAt ?? this.deliverAt,
      openedAt: openedAt ?? this.openedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (aspirationId.present) {
      map['aspiration_id'] = Variable<String>(aspirationId.value);
    }
    if (routeId.present) {
      map['route_id'] = Variable<String>(routeId.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (deliverAt.present) {
      map['deliver_at'] = Variable<String>(deliverAt.value);
    }
    if (openedAt.present) {
      map['opened_at'] = Variable<String>(openedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FutureLettersCompanion(')
          ..write('id: $id, ')
          ..write('aspirationId: $aspirationId, ')
          ..write('routeId: $routeId, ')
          ..write('body: $body, ')
          ..write('createdAt: $createdAt, ')
          ..write('deliverAt: $deliverAt, ')
          ..write('openedAt: $openedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorldPostcardsTable extends WorldPostcards
    with TableInfo<$WorldPostcardsTable, WorldPostcardRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorldPostcardsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _trekIdMeta = const VerificationMeta('trekId');
  @override
  late final GeneratedColumn<String> trekId = GeneratedColumn<String>(
    'trek_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completionCountMeta = const VerificationMeta(
    'completionCount',
  );
  @override
  late final GeneratedColumn<int> completionCount = GeneratedColumn<int>(
    'completion_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _placeIdMeta = const VerificationMeta(
    'placeId',
  );
  @override
  late final GeneratedColumn<String> placeId = GeneratedColumn<String>(
    'place_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _templateIdMeta = const VerificationMeta(
    'templateId',
  );
  @override
  late final GeneratedColumn<String> templateId = GeneratedColumn<String>(
    'template_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _phraseIdMeta = const VerificationMeta(
    'phraseId',
  );
  @override
  late final GeneratedColumn<String> phraseId = GeneratedColumn<String>(
    'phrase_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _frontTextMeta = const VerificationMeta(
    'frontText',
  );
  @override
  late final GeneratedColumn<String> frontText = GeneratedColumn<String>(
    'front_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _savedAtMeta = const VerificationMeta(
    'savedAt',
  );
  @override
  late final GeneratedColumn<String> savedAt = GeneratedColumn<String>(
    'saved_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    routeId,
    trekId,
    completionCount,
    placeId,
    eventId,
    templateId,
    note,
    phraseId,
    effectiveSeconds,
    frontText,
    createdAt,
    savedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'world_postcards';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorldPostcardRow> instance, {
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
    if (data.containsKey('trek_id')) {
      context.handle(
        _trekIdMeta,
        trekId.isAcceptableOrUnknown(data['trek_id']!, _trekIdMeta),
      );
    } else if (isInserting) {
      context.missing(_trekIdMeta);
    }
    if (data.containsKey('completion_count')) {
      context.handle(
        _completionCountMeta,
        completionCount.isAcceptableOrUnknown(
          data['completion_count']!,
          _completionCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_completionCountMeta);
    }
    if (data.containsKey('place_id')) {
      context.handle(
        _placeIdMeta,
        placeId.isAcceptableOrUnknown(data['place_id']!, _placeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_placeIdMeta);
    }
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    }
    if (data.containsKey('template_id')) {
      context.handle(
        _templateIdMeta,
        templateId.isAcceptableOrUnknown(data['template_id']!, _templateIdMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('phrase_id')) {
      context.handle(
        _phraseIdMeta,
        phraseId.isAcceptableOrUnknown(data['phrase_id']!, _phraseIdMeta),
      );
    }
    if (data.containsKey('effective_seconds')) {
      context.handle(
        _effectiveSecondsMeta,
        effectiveSeconds.isAcceptableOrUnknown(
          data['effective_seconds']!,
          _effectiveSecondsMeta,
        ),
      );
    }
    if (data.containsKey('front_text')) {
      context.handle(
        _frontTextMeta,
        frontText.isAcceptableOrUnknown(data['front_text']!, _frontTextMeta),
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
    if (data.containsKey('saved_at')) {
      context.handle(
        _savedAtMeta,
        savedAt.isAcceptableOrUnknown(data['saved_at']!, _savedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorldPostcardRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorldPostcardRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      routeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}route_id'],
      )!,
      trekId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trek_id'],
      )!,
      completionCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completion_count'],
      )!,
      placeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}place_id'],
      )!,
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      ),
      templateId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}template_id'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      phraseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phrase_id'],
      ),
      effectiveSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}effective_seconds'],
      )!,
      frontText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}front_text'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      savedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}saved_at'],
      ),
    );
  }

  @override
  $WorldPostcardsTable createAlias(String alias) {
    return $WorldPostcardsTable(attachedDatabase, alias);
  }
}

class WorldPostcardRow extends DataClass
    implements Insertable<WorldPostcardRow> {
  final String id;
  final String routeId;
  final String trekId;
  final int completionCount;
  final String placeId;
  final String? eventId;
  final String? templateId;
  final String? note;
  final String? phraseId;
  final double effectiveSeconds;
  final String? frontText;
  final String createdAt;
  final String? savedAt;
  const WorldPostcardRow({
    required this.id,
    required this.routeId,
    required this.trekId,
    required this.completionCount,
    required this.placeId,
    this.eventId,
    this.templateId,
    this.note,
    this.phraseId,
    required this.effectiveSeconds,
    this.frontText,
    required this.createdAt,
    this.savedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['route_id'] = Variable<String>(routeId);
    map['trek_id'] = Variable<String>(trekId);
    map['completion_count'] = Variable<int>(completionCount);
    map['place_id'] = Variable<String>(placeId);
    if (!nullToAbsent || eventId != null) {
      map['event_id'] = Variable<String>(eventId);
    }
    if (!nullToAbsent || templateId != null) {
      map['template_id'] = Variable<String>(templateId);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || phraseId != null) {
      map['phrase_id'] = Variable<String>(phraseId);
    }
    map['effective_seconds'] = Variable<double>(effectiveSeconds);
    if (!nullToAbsent || frontText != null) {
      map['front_text'] = Variable<String>(frontText);
    }
    map['created_at'] = Variable<String>(createdAt);
    if (!nullToAbsent || savedAt != null) {
      map['saved_at'] = Variable<String>(savedAt);
    }
    return map;
  }

  WorldPostcardsCompanion toCompanion(bool nullToAbsent) {
    return WorldPostcardsCompanion(
      id: Value(id),
      routeId: Value(routeId),
      trekId: Value(trekId),
      completionCount: Value(completionCount),
      placeId: Value(placeId),
      eventId: eventId == null && nullToAbsent
          ? const Value.absent()
          : Value(eventId),
      templateId: templateId == null && nullToAbsent
          ? const Value.absent()
          : Value(templateId),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      phraseId: phraseId == null && nullToAbsent
          ? const Value.absent()
          : Value(phraseId),
      effectiveSeconds: Value(effectiveSeconds),
      frontText: frontText == null && nullToAbsent
          ? const Value.absent()
          : Value(frontText),
      createdAt: Value(createdAt),
      savedAt: savedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(savedAt),
    );
  }

  factory WorldPostcardRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorldPostcardRow(
      id: serializer.fromJson<String>(json['id']),
      routeId: serializer.fromJson<String>(json['routeId']),
      trekId: serializer.fromJson<String>(json['trekId']),
      completionCount: serializer.fromJson<int>(json['completionCount']),
      placeId: serializer.fromJson<String>(json['placeId']),
      eventId: serializer.fromJson<String?>(json['eventId']),
      templateId: serializer.fromJson<String?>(json['templateId']),
      note: serializer.fromJson<String?>(json['note']),
      phraseId: serializer.fromJson<String?>(json['phraseId']),
      effectiveSeconds: serializer.fromJson<double>(json['effectiveSeconds']),
      frontText: serializer.fromJson<String?>(json['frontText']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      savedAt: serializer.fromJson<String?>(json['savedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'routeId': serializer.toJson<String>(routeId),
      'trekId': serializer.toJson<String>(trekId),
      'completionCount': serializer.toJson<int>(completionCount),
      'placeId': serializer.toJson<String>(placeId),
      'eventId': serializer.toJson<String?>(eventId),
      'templateId': serializer.toJson<String?>(templateId),
      'note': serializer.toJson<String?>(note),
      'phraseId': serializer.toJson<String?>(phraseId),
      'effectiveSeconds': serializer.toJson<double>(effectiveSeconds),
      'frontText': serializer.toJson<String?>(frontText),
      'createdAt': serializer.toJson<String>(createdAt),
      'savedAt': serializer.toJson<String?>(savedAt),
    };
  }

  WorldPostcardRow copyWith({
    String? id,
    String? routeId,
    String? trekId,
    int? completionCount,
    String? placeId,
    Value<String?> eventId = const Value.absent(),
    Value<String?> templateId = const Value.absent(),
    Value<String?> note = const Value.absent(),
    Value<String?> phraseId = const Value.absent(),
    double? effectiveSeconds,
    Value<String?> frontText = const Value.absent(),
    String? createdAt,
    Value<String?> savedAt = const Value.absent(),
  }) => WorldPostcardRow(
    id: id ?? this.id,
    routeId: routeId ?? this.routeId,
    trekId: trekId ?? this.trekId,
    completionCount: completionCount ?? this.completionCount,
    placeId: placeId ?? this.placeId,
    eventId: eventId.present ? eventId.value : this.eventId,
    templateId: templateId.present ? templateId.value : this.templateId,
    note: note.present ? note.value : this.note,
    phraseId: phraseId.present ? phraseId.value : this.phraseId,
    effectiveSeconds: effectiveSeconds ?? this.effectiveSeconds,
    frontText: frontText.present ? frontText.value : this.frontText,
    createdAt: createdAt ?? this.createdAt,
    savedAt: savedAt.present ? savedAt.value : this.savedAt,
  );
  WorldPostcardRow copyWithCompanion(WorldPostcardsCompanion data) {
    return WorldPostcardRow(
      id: data.id.present ? data.id.value : this.id,
      routeId: data.routeId.present ? data.routeId.value : this.routeId,
      trekId: data.trekId.present ? data.trekId.value : this.trekId,
      completionCount: data.completionCount.present
          ? data.completionCount.value
          : this.completionCount,
      placeId: data.placeId.present ? data.placeId.value : this.placeId,
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      templateId: data.templateId.present
          ? data.templateId.value
          : this.templateId,
      note: data.note.present ? data.note.value : this.note,
      phraseId: data.phraseId.present ? data.phraseId.value : this.phraseId,
      effectiveSeconds: data.effectiveSeconds.present
          ? data.effectiveSeconds.value
          : this.effectiveSeconds,
      frontText: data.frontText.present ? data.frontText.value : this.frontText,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      savedAt: data.savedAt.present ? data.savedAt.value : this.savedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorldPostcardRow(')
          ..write('id: $id, ')
          ..write('routeId: $routeId, ')
          ..write('trekId: $trekId, ')
          ..write('completionCount: $completionCount, ')
          ..write('placeId: $placeId, ')
          ..write('eventId: $eventId, ')
          ..write('templateId: $templateId, ')
          ..write('note: $note, ')
          ..write('phraseId: $phraseId, ')
          ..write('effectiveSeconds: $effectiveSeconds, ')
          ..write('frontText: $frontText, ')
          ..write('createdAt: $createdAt, ')
          ..write('savedAt: $savedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    routeId,
    trekId,
    completionCount,
    placeId,
    eventId,
    templateId,
    note,
    phraseId,
    effectiveSeconds,
    frontText,
    createdAt,
    savedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorldPostcardRow &&
          other.id == this.id &&
          other.routeId == this.routeId &&
          other.trekId == this.trekId &&
          other.completionCount == this.completionCount &&
          other.placeId == this.placeId &&
          other.eventId == this.eventId &&
          other.templateId == this.templateId &&
          other.note == this.note &&
          other.phraseId == this.phraseId &&
          other.effectiveSeconds == this.effectiveSeconds &&
          other.frontText == this.frontText &&
          other.createdAt == this.createdAt &&
          other.savedAt == this.savedAt);
}

class WorldPostcardsCompanion extends UpdateCompanion<WorldPostcardRow> {
  final Value<String> id;
  final Value<String> routeId;
  final Value<String> trekId;
  final Value<int> completionCount;
  final Value<String> placeId;
  final Value<String?> eventId;
  final Value<String?> templateId;
  final Value<String?> note;
  final Value<String?> phraseId;
  final Value<double> effectiveSeconds;
  final Value<String?> frontText;
  final Value<String> createdAt;
  final Value<String?> savedAt;
  final Value<int> rowid;
  const WorldPostcardsCompanion({
    this.id = const Value.absent(),
    this.routeId = const Value.absent(),
    this.trekId = const Value.absent(),
    this.completionCount = const Value.absent(),
    this.placeId = const Value.absent(),
    this.eventId = const Value.absent(),
    this.templateId = const Value.absent(),
    this.note = const Value.absent(),
    this.phraseId = const Value.absent(),
    this.effectiveSeconds = const Value.absent(),
    this.frontText = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.savedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorldPostcardsCompanion.insert({
    required String id,
    required String routeId,
    required String trekId,
    required int completionCount,
    required String placeId,
    this.eventId = const Value.absent(),
    this.templateId = const Value.absent(),
    this.note = const Value.absent(),
    this.phraseId = const Value.absent(),
    this.effectiveSeconds = const Value.absent(),
    this.frontText = const Value.absent(),
    required String createdAt,
    this.savedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       routeId = Value(routeId),
       trekId = Value(trekId),
       completionCount = Value(completionCount),
       placeId = Value(placeId),
       createdAt = Value(createdAt);
  static Insertable<WorldPostcardRow> custom({
    Expression<String>? id,
    Expression<String>? routeId,
    Expression<String>? trekId,
    Expression<int>? completionCount,
    Expression<String>? placeId,
    Expression<String>? eventId,
    Expression<String>? templateId,
    Expression<String>? note,
    Expression<String>? phraseId,
    Expression<double>? effectiveSeconds,
    Expression<String>? frontText,
    Expression<String>? createdAt,
    Expression<String>? savedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (routeId != null) 'route_id': routeId,
      if (trekId != null) 'trek_id': trekId,
      if (completionCount != null) 'completion_count': completionCount,
      if (placeId != null) 'place_id': placeId,
      if (eventId != null) 'event_id': eventId,
      if (templateId != null) 'template_id': templateId,
      if (note != null) 'note': note,
      if (phraseId != null) 'phrase_id': phraseId,
      if (effectiveSeconds != null) 'effective_seconds': effectiveSeconds,
      if (frontText != null) 'front_text': frontText,
      if (createdAt != null) 'created_at': createdAt,
      if (savedAt != null) 'saved_at': savedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorldPostcardsCompanion copyWith({
    Value<String>? id,
    Value<String>? routeId,
    Value<String>? trekId,
    Value<int>? completionCount,
    Value<String>? placeId,
    Value<String?>? eventId,
    Value<String?>? templateId,
    Value<String?>? note,
    Value<String?>? phraseId,
    Value<double>? effectiveSeconds,
    Value<String?>? frontText,
    Value<String>? createdAt,
    Value<String?>? savedAt,
    Value<int>? rowid,
  }) {
    return WorldPostcardsCompanion(
      id: id ?? this.id,
      routeId: routeId ?? this.routeId,
      trekId: trekId ?? this.trekId,
      completionCount: completionCount ?? this.completionCount,
      placeId: placeId ?? this.placeId,
      eventId: eventId ?? this.eventId,
      templateId: templateId ?? this.templateId,
      note: note ?? this.note,
      phraseId: phraseId ?? this.phraseId,
      effectiveSeconds: effectiveSeconds ?? this.effectiveSeconds,
      frontText: frontText ?? this.frontText,
      createdAt: createdAt ?? this.createdAt,
      savedAt: savedAt ?? this.savedAt,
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
    if (trekId.present) {
      map['trek_id'] = Variable<String>(trekId.value);
    }
    if (completionCount.present) {
      map['completion_count'] = Variable<int>(completionCount.value);
    }
    if (placeId.present) {
      map['place_id'] = Variable<String>(placeId.value);
    }
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (templateId.present) {
      map['template_id'] = Variable<String>(templateId.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (phraseId.present) {
      map['phrase_id'] = Variable<String>(phraseId.value);
    }
    if (effectiveSeconds.present) {
      map['effective_seconds'] = Variable<double>(effectiveSeconds.value);
    }
    if (frontText.present) {
      map['front_text'] = Variable<String>(frontText.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (savedAt.present) {
      map['saved_at'] = Variable<String>(savedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorldPostcardsCompanion(')
          ..write('id: $id, ')
          ..write('routeId: $routeId, ')
          ..write('trekId: $trekId, ')
          ..write('completionCount: $completionCount, ')
          ..write('placeId: $placeId, ')
          ..write('eventId: $eventId, ')
          ..write('templateId: $templateId, ')
          ..write('note: $note, ')
          ..write('phraseId: $phraseId, ')
          ..write('effectiveSeconds: $effectiveSeconds, ')
          ..write('frontText: $frontText, ')
          ..write('createdAt: $createdAt, ')
          ..write('savedAt: $savedAt, ')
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
  late final $FocusTagsTable focusTags = $FocusTagsTable(this);
  late final $UnlockedRoutesTable unlockedRoutes = $UnlockedRoutesTable(this);
  late final $JournalPagesTable journalPages = $JournalPagesTable(this);
  late final $JournalDraftTable journalDraft = $JournalDraftTable(this);
  late final $JournalClaimedAchievementsTable journalClaimedAchievements =
      $JournalClaimedAchievementsTable(this);
  late final $JournalCreativeStatsTable journalCreativeStats =
      $JournalCreativeStatsTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $AppStateTable appState = $AppStateTable(this);
  late final $PlanItemsTable planItems = $PlanItemsTable(this);
  late final $PlanOccurrenceOverridesTable planOccurrenceOverrides =
      $PlanOccurrenceOverridesTable(this);
  late final $RoamSessionsTable roamSessions = $RoamSessionsTable(this);
  late final $AspirationsTable aspirations = $AspirationsTable(this);
  late final $FutureLettersTable futureLetters = $FutureLettersTable(this);
  late final $WorldPostcardsTable worldPostcards = $WorldPostcardsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    treks,
    focusSessions,
    focusTags,
    unlockedRoutes,
    journalPages,
    journalDraft,
    journalClaimedAchievements,
    journalCreativeStats,
    appSettings,
    appState,
    planItems,
    planOccurrenceOverrides,
    roamSessions,
    aspirations,
    futureLetters,
    worldPostcards,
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
      Value<String?> planOccurrenceId,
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
      Value<String?> planOccurrenceId,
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

  ColumnFilters<String> get planOccurrenceId => $composableBuilder(
    column: $table.planOccurrenceId,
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

  ColumnOrderings<String> get planOccurrenceId => $composableBuilder(
    column: $table.planOccurrenceId,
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

  GeneratedColumn<String> get planOccurrenceId => $composableBuilder(
    column: $table.planOccurrenceId,
    builder: (column) => column,
  );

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
                Value<String?> planOccurrenceId = const Value.absent(),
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
                planOccurrenceId: planOccurrenceId,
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
                Value<String?> planOccurrenceId = const Value.absent(),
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
                planOccurrenceId: planOccurrenceId,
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
typedef $$FocusTagsTableCreateCompanionBuilder =
    FocusTagsCompanion Function({
      required String id,
      required String name,
      required String iconKey,
      Value<String> colorKey,
      Value<bool> isCustom,
      Value<int> sortOrder,
      Value<String?> archivedAt,
      Value<int> rowid,
    });
typedef $$FocusTagsTableUpdateCompanionBuilder =
    FocusTagsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> iconKey,
      Value<String> colorKey,
      Value<bool> isCustom,
      Value<int> sortOrder,
      Value<String?> archivedAt,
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

  ColumnFilters<String> get colorKey => $composableBuilder(
    column: $table.colorKey,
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

  ColumnFilters<String> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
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

  ColumnOrderings<String> get colorKey => $composableBuilder(
    column: $table.colorKey,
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

  ColumnOrderings<String> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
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

  GeneratedColumn<String> get colorKey =>
      $composableBuilder(column: $table.colorKey, builder: (column) => column);

  GeneratedColumn<bool> get isCustom =>
      $composableBuilder(column: $table.isCustom, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<String> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => column,
  );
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
                Value<String> colorKey = const Value.absent(),
                Value<bool> isCustom = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String?> archivedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FocusTagsCompanion(
                id: id,
                name: name,
                iconKey: iconKey,
                colorKey: colorKey,
                isCustom: isCustom,
                sortOrder: sortOrder,
                archivedAt: archivedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String iconKey,
                Value<String> colorKey = const Value.absent(),
                Value<bool> isCustom = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String?> archivedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FocusTagsCompanion.insert(
                id: id,
                name: name,
                iconKey: iconKey,
                colorKey: colorKey,
                isCustom: isCustom,
                sortOrder: sortOrder,
                archivedAt: archivedAt,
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
typedef $$JournalPagesTableCreateCompanionBuilder =
    JournalPagesCompanion Function({
      required String id,
      required String tripId,
      required String tripTitle,
      required String location,
      required String dateLabel,
      required String templateId,
      Value<int> styleVariant,
      Value<String?> tripSnapshotJson,
      required String paperStyle,
      required String fontStyle,
      required String elementsJson,
      required String strokesJson,
      required int savedAtMs,
      required int updatedAtMs,
      Value<int> rowid,
    });
typedef $$JournalPagesTableUpdateCompanionBuilder =
    JournalPagesCompanion Function({
      Value<String> id,
      Value<String> tripId,
      Value<String> tripTitle,
      Value<String> location,
      Value<String> dateLabel,
      Value<String> templateId,
      Value<int> styleVariant,
      Value<String?> tripSnapshotJson,
      Value<String> paperStyle,
      Value<String> fontStyle,
      Value<String> elementsJson,
      Value<String> strokesJson,
      Value<int> savedAtMs,
      Value<int> updatedAtMs,
      Value<int> rowid,
    });

class $$JournalPagesTableFilterComposer
    extends Composer<_$AppDatabase, $JournalPagesTable> {
  $$JournalPagesTableFilterComposer({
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

  ColumnFilters<String> get tripId => $composableBuilder(
    column: $table.tripId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tripTitle => $composableBuilder(
    column: $table.tripTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dateLabel => $composableBuilder(
    column: $table.dateLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get styleVariant => $composableBuilder(
    column: $table.styleVariant,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tripSnapshotJson => $composableBuilder(
    column: $table.tripSnapshotJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paperStyle => $composableBuilder(
    column: $table.paperStyle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fontStyle => $composableBuilder(
    column: $table.fontStyle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get elementsJson => $composableBuilder(
    column: $table.elementsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get strokesJson => $composableBuilder(
    column: $table.strokesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get savedAtMs => $composableBuilder(
    column: $table.savedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$JournalPagesTableOrderingComposer
    extends Composer<_$AppDatabase, $JournalPagesTable> {
  $$JournalPagesTableOrderingComposer({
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

  ColumnOrderings<String> get tripId => $composableBuilder(
    column: $table.tripId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tripTitle => $composableBuilder(
    column: $table.tripTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dateLabel => $composableBuilder(
    column: $table.dateLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get styleVariant => $composableBuilder(
    column: $table.styleVariant,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tripSnapshotJson => $composableBuilder(
    column: $table.tripSnapshotJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paperStyle => $composableBuilder(
    column: $table.paperStyle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fontStyle => $composableBuilder(
    column: $table.fontStyle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get elementsJson => $composableBuilder(
    column: $table.elementsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get strokesJson => $composableBuilder(
    column: $table.strokesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get savedAtMs => $composableBuilder(
    column: $table.savedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$JournalPagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $JournalPagesTable> {
  $$JournalPagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tripId =>
      $composableBuilder(column: $table.tripId, builder: (column) => column);

  GeneratedColumn<String> get tripTitle =>
      $composableBuilder(column: $table.tripTitle, builder: (column) => column);

  GeneratedColumn<String> get location =>
      $composableBuilder(column: $table.location, builder: (column) => column);

  GeneratedColumn<String> get dateLabel =>
      $composableBuilder(column: $table.dateLabel, builder: (column) => column);

  GeneratedColumn<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get styleVariant => $composableBuilder(
    column: $table.styleVariant,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tripSnapshotJson => $composableBuilder(
    column: $table.tripSnapshotJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get paperStyle => $composableBuilder(
    column: $table.paperStyle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fontStyle =>
      $composableBuilder(column: $table.fontStyle, builder: (column) => column);

  GeneratedColumn<String> get elementsJson => $composableBuilder(
    column: $table.elementsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get strokesJson => $composableBuilder(
    column: $table.strokesJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get savedAtMs =>
      $composableBuilder(column: $table.savedAtMs, builder: (column) => column);

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );
}

class $$JournalPagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $JournalPagesTable,
          JournalPageRow,
          $$JournalPagesTableFilterComposer,
          $$JournalPagesTableOrderingComposer,
          $$JournalPagesTableAnnotationComposer,
          $$JournalPagesTableCreateCompanionBuilder,
          $$JournalPagesTableUpdateCompanionBuilder,
          (
            JournalPageRow,
            BaseReferences<_$AppDatabase, $JournalPagesTable, JournalPageRow>,
          ),
          JournalPageRow,
          PrefetchHooks Function()
        > {
  $$JournalPagesTableTableManager(_$AppDatabase db, $JournalPagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$JournalPagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$JournalPagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$JournalPagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> tripId = const Value.absent(),
                Value<String> tripTitle = const Value.absent(),
                Value<String> location = const Value.absent(),
                Value<String> dateLabel = const Value.absent(),
                Value<String> templateId = const Value.absent(),
                Value<int> styleVariant = const Value.absent(),
                Value<String?> tripSnapshotJson = const Value.absent(),
                Value<String> paperStyle = const Value.absent(),
                Value<String> fontStyle = const Value.absent(),
                Value<String> elementsJson = const Value.absent(),
                Value<String> strokesJson = const Value.absent(),
                Value<int> savedAtMs = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => JournalPagesCompanion(
                id: id,
                tripId: tripId,
                tripTitle: tripTitle,
                location: location,
                dateLabel: dateLabel,
                templateId: templateId,
                styleVariant: styleVariant,
                tripSnapshotJson: tripSnapshotJson,
                paperStyle: paperStyle,
                fontStyle: fontStyle,
                elementsJson: elementsJson,
                strokesJson: strokesJson,
                savedAtMs: savedAtMs,
                updatedAtMs: updatedAtMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String tripId,
                required String tripTitle,
                required String location,
                required String dateLabel,
                required String templateId,
                Value<int> styleVariant = const Value.absent(),
                Value<String?> tripSnapshotJson = const Value.absent(),
                required String paperStyle,
                required String fontStyle,
                required String elementsJson,
                required String strokesJson,
                required int savedAtMs,
                required int updatedAtMs,
                Value<int> rowid = const Value.absent(),
              }) => JournalPagesCompanion.insert(
                id: id,
                tripId: tripId,
                tripTitle: tripTitle,
                location: location,
                dateLabel: dateLabel,
                templateId: templateId,
                styleVariant: styleVariant,
                tripSnapshotJson: tripSnapshotJson,
                paperStyle: paperStyle,
                fontStyle: fontStyle,
                elementsJson: elementsJson,
                strokesJson: strokesJson,
                savedAtMs: savedAtMs,
                updatedAtMs: updatedAtMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$JournalPagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $JournalPagesTable,
      JournalPageRow,
      $$JournalPagesTableFilterComposer,
      $$JournalPagesTableOrderingComposer,
      $$JournalPagesTableAnnotationComposer,
      $$JournalPagesTableCreateCompanionBuilder,
      $$JournalPagesTableUpdateCompanionBuilder,
      (
        JournalPageRow,
        BaseReferences<_$AppDatabase, $JournalPagesTable, JournalPageRow>,
      ),
      JournalPageRow,
      PrefetchHooks Function()
    >;
typedef $$JournalDraftTableCreateCompanionBuilder =
    JournalDraftCompanion Function({
      required String id,
      Value<String?> editingPageId,
      Value<bool> isDirty,
      required String tripId,
      Value<String?> tripSnapshotJson,
      required String templateId,
      required int styleVariant,
      required String paperStyle,
      required String fontStyle,
      required String elementsJson,
      required String strokesJson,
      required int savedAtMs,
      Value<int> rowid,
    });
typedef $$JournalDraftTableUpdateCompanionBuilder =
    JournalDraftCompanion Function({
      Value<String> id,
      Value<String?> editingPageId,
      Value<bool> isDirty,
      Value<String> tripId,
      Value<String?> tripSnapshotJson,
      Value<String> templateId,
      Value<int> styleVariant,
      Value<String> paperStyle,
      Value<String> fontStyle,
      Value<String> elementsJson,
      Value<String> strokesJson,
      Value<int> savedAtMs,
      Value<int> rowid,
    });

class $$JournalDraftTableFilterComposer
    extends Composer<_$AppDatabase, $JournalDraftTable> {
  $$JournalDraftTableFilterComposer({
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

  ColumnFilters<String> get editingPageId => $composableBuilder(
    column: $table.editingPageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDirty => $composableBuilder(
    column: $table.isDirty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tripId => $composableBuilder(
    column: $table.tripId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tripSnapshotJson => $composableBuilder(
    column: $table.tripSnapshotJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get styleVariant => $composableBuilder(
    column: $table.styleVariant,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paperStyle => $composableBuilder(
    column: $table.paperStyle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fontStyle => $composableBuilder(
    column: $table.fontStyle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get elementsJson => $composableBuilder(
    column: $table.elementsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get strokesJson => $composableBuilder(
    column: $table.strokesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get savedAtMs => $composableBuilder(
    column: $table.savedAtMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$JournalDraftTableOrderingComposer
    extends Composer<_$AppDatabase, $JournalDraftTable> {
  $$JournalDraftTableOrderingComposer({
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

  ColumnOrderings<String> get editingPageId => $composableBuilder(
    column: $table.editingPageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDirty => $composableBuilder(
    column: $table.isDirty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tripId => $composableBuilder(
    column: $table.tripId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tripSnapshotJson => $composableBuilder(
    column: $table.tripSnapshotJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get styleVariant => $composableBuilder(
    column: $table.styleVariant,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paperStyle => $composableBuilder(
    column: $table.paperStyle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fontStyle => $composableBuilder(
    column: $table.fontStyle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get elementsJson => $composableBuilder(
    column: $table.elementsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get strokesJson => $composableBuilder(
    column: $table.strokesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get savedAtMs => $composableBuilder(
    column: $table.savedAtMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$JournalDraftTableAnnotationComposer
    extends Composer<_$AppDatabase, $JournalDraftTable> {
  $$JournalDraftTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get editingPageId => $composableBuilder(
    column: $table.editingPageId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isDirty =>
      $composableBuilder(column: $table.isDirty, builder: (column) => column);

  GeneratedColumn<String> get tripId =>
      $composableBuilder(column: $table.tripId, builder: (column) => column);

  GeneratedColumn<String> get tripSnapshotJson => $composableBuilder(
    column: $table.tripSnapshotJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get styleVariant => $composableBuilder(
    column: $table.styleVariant,
    builder: (column) => column,
  );

  GeneratedColumn<String> get paperStyle => $composableBuilder(
    column: $table.paperStyle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fontStyle =>
      $composableBuilder(column: $table.fontStyle, builder: (column) => column);

  GeneratedColumn<String> get elementsJson => $composableBuilder(
    column: $table.elementsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get strokesJson => $composableBuilder(
    column: $table.strokesJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get savedAtMs =>
      $composableBuilder(column: $table.savedAtMs, builder: (column) => column);
}

class $$JournalDraftTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $JournalDraftTable,
          JournalDraftRow,
          $$JournalDraftTableFilterComposer,
          $$JournalDraftTableOrderingComposer,
          $$JournalDraftTableAnnotationComposer,
          $$JournalDraftTableCreateCompanionBuilder,
          $$JournalDraftTableUpdateCompanionBuilder,
          (
            JournalDraftRow,
            BaseReferences<_$AppDatabase, $JournalDraftTable, JournalDraftRow>,
          ),
          JournalDraftRow,
          PrefetchHooks Function()
        > {
  $$JournalDraftTableTableManager(_$AppDatabase db, $JournalDraftTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$JournalDraftTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$JournalDraftTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$JournalDraftTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> editingPageId = const Value.absent(),
                Value<bool> isDirty = const Value.absent(),
                Value<String> tripId = const Value.absent(),
                Value<String?> tripSnapshotJson = const Value.absent(),
                Value<String> templateId = const Value.absent(),
                Value<int> styleVariant = const Value.absent(),
                Value<String> paperStyle = const Value.absent(),
                Value<String> fontStyle = const Value.absent(),
                Value<String> elementsJson = const Value.absent(),
                Value<String> strokesJson = const Value.absent(),
                Value<int> savedAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => JournalDraftCompanion(
                id: id,
                editingPageId: editingPageId,
                isDirty: isDirty,
                tripId: tripId,
                tripSnapshotJson: tripSnapshotJson,
                templateId: templateId,
                styleVariant: styleVariant,
                paperStyle: paperStyle,
                fontStyle: fontStyle,
                elementsJson: elementsJson,
                strokesJson: strokesJson,
                savedAtMs: savedAtMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> editingPageId = const Value.absent(),
                Value<bool> isDirty = const Value.absent(),
                required String tripId,
                Value<String?> tripSnapshotJson = const Value.absent(),
                required String templateId,
                required int styleVariant,
                required String paperStyle,
                required String fontStyle,
                required String elementsJson,
                required String strokesJson,
                required int savedAtMs,
                Value<int> rowid = const Value.absent(),
              }) => JournalDraftCompanion.insert(
                id: id,
                editingPageId: editingPageId,
                isDirty: isDirty,
                tripId: tripId,
                tripSnapshotJson: tripSnapshotJson,
                templateId: templateId,
                styleVariant: styleVariant,
                paperStyle: paperStyle,
                fontStyle: fontStyle,
                elementsJson: elementsJson,
                strokesJson: strokesJson,
                savedAtMs: savedAtMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$JournalDraftTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $JournalDraftTable,
      JournalDraftRow,
      $$JournalDraftTableFilterComposer,
      $$JournalDraftTableOrderingComposer,
      $$JournalDraftTableAnnotationComposer,
      $$JournalDraftTableCreateCompanionBuilder,
      $$JournalDraftTableUpdateCompanionBuilder,
      (
        JournalDraftRow,
        BaseReferences<_$AppDatabase, $JournalDraftTable, JournalDraftRow>,
      ),
      JournalDraftRow,
      PrefetchHooks Function()
    >;
typedef $$JournalClaimedAchievementsTableCreateCompanionBuilder =
    JournalClaimedAchievementsCompanion Function({
      required String achievementId,
      required int claimedAtMs,
      Value<int> rowid,
    });
typedef $$JournalClaimedAchievementsTableUpdateCompanionBuilder =
    JournalClaimedAchievementsCompanion Function({
      Value<String> achievementId,
      Value<int> claimedAtMs,
      Value<int> rowid,
    });

class $$JournalClaimedAchievementsTableFilterComposer
    extends Composer<_$AppDatabase, $JournalClaimedAchievementsTable> {
  $$JournalClaimedAchievementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get achievementId => $composableBuilder(
    column: $table.achievementId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get claimedAtMs => $composableBuilder(
    column: $table.claimedAtMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$JournalClaimedAchievementsTableOrderingComposer
    extends Composer<_$AppDatabase, $JournalClaimedAchievementsTable> {
  $$JournalClaimedAchievementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get achievementId => $composableBuilder(
    column: $table.achievementId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get claimedAtMs => $composableBuilder(
    column: $table.claimedAtMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$JournalClaimedAchievementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $JournalClaimedAchievementsTable> {
  $$JournalClaimedAchievementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get achievementId => $composableBuilder(
    column: $table.achievementId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get claimedAtMs => $composableBuilder(
    column: $table.claimedAtMs,
    builder: (column) => column,
  );
}

class $$JournalClaimedAchievementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $JournalClaimedAchievementsTable,
          JournalClaimedAchievementRow,
          $$JournalClaimedAchievementsTableFilterComposer,
          $$JournalClaimedAchievementsTableOrderingComposer,
          $$JournalClaimedAchievementsTableAnnotationComposer,
          $$JournalClaimedAchievementsTableCreateCompanionBuilder,
          $$JournalClaimedAchievementsTableUpdateCompanionBuilder,
          (
            JournalClaimedAchievementRow,
            BaseReferences<
              _$AppDatabase,
              $JournalClaimedAchievementsTable,
              JournalClaimedAchievementRow
            >,
          ),
          JournalClaimedAchievementRow,
          PrefetchHooks Function()
        > {
  $$JournalClaimedAchievementsTableTableManager(
    _$AppDatabase db,
    $JournalClaimedAchievementsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$JournalClaimedAchievementsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$JournalClaimedAchievementsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$JournalClaimedAchievementsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> achievementId = const Value.absent(),
                Value<int> claimedAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => JournalClaimedAchievementsCompanion(
                achievementId: achievementId,
                claimedAtMs: claimedAtMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String achievementId,
                required int claimedAtMs,
                Value<int> rowid = const Value.absent(),
              }) => JournalClaimedAchievementsCompanion.insert(
                achievementId: achievementId,
                claimedAtMs: claimedAtMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$JournalClaimedAchievementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $JournalClaimedAchievementsTable,
      JournalClaimedAchievementRow,
      $$JournalClaimedAchievementsTableFilterComposer,
      $$JournalClaimedAchievementsTableOrderingComposer,
      $$JournalClaimedAchievementsTableAnnotationComposer,
      $$JournalClaimedAchievementsTableCreateCompanionBuilder,
      $$JournalClaimedAchievementsTableUpdateCompanionBuilder,
      (
        JournalClaimedAchievementRow,
        BaseReferences<
          _$AppDatabase,
          $JournalClaimedAchievementsTable,
          JournalClaimedAchievementRow
        >,
      ),
      JournalClaimedAchievementRow,
      PrefetchHooks Function()
    >;
typedef $$JournalCreativeStatsTableCreateCompanionBuilder =
    JournalCreativeStatsCompanion Function({
      Value<int> id,
      Value<int> remixCount,
      Value<String> usedTemplateIdsJson,
      Value<int> strokeCountTotal,
      Value<int> stickerAddCount,
      Value<int> frameChangeCount,
      Value<int> exportCount,
    });
typedef $$JournalCreativeStatsTableUpdateCompanionBuilder =
    JournalCreativeStatsCompanion Function({
      Value<int> id,
      Value<int> remixCount,
      Value<String> usedTemplateIdsJson,
      Value<int> strokeCountTotal,
      Value<int> stickerAddCount,
      Value<int> frameChangeCount,
      Value<int> exportCount,
    });

class $$JournalCreativeStatsTableFilterComposer
    extends Composer<_$AppDatabase, $JournalCreativeStatsTable> {
  $$JournalCreativeStatsTableFilterComposer({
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

  ColumnFilters<int> get remixCount => $composableBuilder(
    column: $table.remixCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get usedTemplateIdsJson => $composableBuilder(
    column: $table.usedTemplateIdsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get strokeCountTotal => $composableBuilder(
    column: $table.strokeCountTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stickerAddCount => $composableBuilder(
    column: $table.stickerAddCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get frameChangeCount => $composableBuilder(
    column: $table.frameChangeCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get exportCount => $composableBuilder(
    column: $table.exportCount,
    builder: (column) => ColumnFilters(column),
  );
}

class $$JournalCreativeStatsTableOrderingComposer
    extends Composer<_$AppDatabase, $JournalCreativeStatsTable> {
  $$JournalCreativeStatsTableOrderingComposer({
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

  ColumnOrderings<int> get remixCount => $composableBuilder(
    column: $table.remixCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get usedTemplateIdsJson => $composableBuilder(
    column: $table.usedTemplateIdsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get strokeCountTotal => $composableBuilder(
    column: $table.strokeCountTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stickerAddCount => $composableBuilder(
    column: $table.stickerAddCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get frameChangeCount => $composableBuilder(
    column: $table.frameChangeCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get exportCount => $composableBuilder(
    column: $table.exportCount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$JournalCreativeStatsTableAnnotationComposer
    extends Composer<_$AppDatabase, $JournalCreativeStatsTable> {
  $$JournalCreativeStatsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get remixCount => $composableBuilder(
    column: $table.remixCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get usedTemplateIdsJson => $composableBuilder(
    column: $table.usedTemplateIdsJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get strokeCountTotal => $composableBuilder(
    column: $table.strokeCountTotal,
    builder: (column) => column,
  );

  GeneratedColumn<int> get stickerAddCount => $composableBuilder(
    column: $table.stickerAddCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get frameChangeCount => $composableBuilder(
    column: $table.frameChangeCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get exportCount => $composableBuilder(
    column: $table.exportCount,
    builder: (column) => column,
  );
}

class $$JournalCreativeStatsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $JournalCreativeStatsTable,
          JournalCreativeStatsRow,
          $$JournalCreativeStatsTableFilterComposer,
          $$JournalCreativeStatsTableOrderingComposer,
          $$JournalCreativeStatsTableAnnotationComposer,
          $$JournalCreativeStatsTableCreateCompanionBuilder,
          $$JournalCreativeStatsTableUpdateCompanionBuilder,
          (
            JournalCreativeStatsRow,
            BaseReferences<
              _$AppDatabase,
              $JournalCreativeStatsTable,
              JournalCreativeStatsRow
            >,
          ),
          JournalCreativeStatsRow,
          PrefetchHooks Function()
        > {
  $$JournalCreativeStatsTableTableManager(
    _$AppDatabase db,
    $JournalCreativeStatsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$JournalCreativeStatsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$JournalCreativeStatsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$JournalCreativeStatsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> remixCount = const Value.absent(),
                Value<String> usedTemplateIdsJson = const Value.absent(),
                Value<int> strokeCountTotal = const Value.absent(),
                Value<int> stickerAddCount = const Value.absent(),
                Value<int> frameChangeCount = const Value.absent(),
                Value<int> exportCount = const Value.absent(),
              }) => JournalCreativeStatsCompanion(
                id: id,
                remixCount: remixCount,
                usedTemplateIdsJson: usedTemplateIdsJson,
                strokeCountTotal: strokeCountTotal,
                stickerAddCount: stickerAddCount,
                frameChangeCount: frameChangeCount,
                exportCount: exportCount,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> remixCount = const Value.absent(),
                Value<String> usedTemplateIdsJson = const Value.absent(),
                Value<int> strokeCountTotal = const Value.absent(),
                Value<int> stickerAddCount = const Value.absent(),
                Value<int> frameChangeCount = const Value.absent(),
                Value<int> exportCount = const Value.absent(),
              }) => JournalCreativeStatsCompanion.insert(
                id: id,
                remixCount: remixCount,
                usedTemplateIdsJson: usedTemplateIdsJson,
                strokeCountTotal: strokeCountTotal,
                stickerAddCount: stickerAddCount,
                frameChangeCount: frameChangeCount,
                exportCount: exportCount,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$JournalCreativeStatsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $JournalCreativeStatsTable,
      JournalCreativeStatsRow,
      $$JournalCreativeStatsTableFilterComposer,
      $$JournalCreativeStatsTableOrderingComposer,
      $$JournalCreativeStatsTableAnnotationComposer,
      $$JournalCreativeStatsTableCreateCompanionBuilder,
      $$JournalCreativeStatsTableUpdateCompanionBuilder,
      (
        JournalCreativeStatsRow,
        BaseReferences<
          _$AppDatabase,
          $JournalCreativeStatsTable,
          JournalCreativeStatsRow
        >,
      ),
      JournalCreativeStatsRow,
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
      Value<String?> locale,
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
      Value<String?> locale,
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

  ColumnFilters<String> get locale => $composableBuilder(
    column: $table.locale,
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

  ColumnOrderings<String> get locale => $composableBuilder(
    column: $table.locale,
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

  GeneratedColumn<String> get locale =>
      $composableBuilder(column: $table.locale, builder: (column) => column);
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
                Value<String?> locale = const Value.absent(),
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
                locale: locale,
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
                Value<String?> locale = const Value.absent(),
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
                locale: locale,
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
      Value<String?> seededAt,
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
      Value<String?> seededAt,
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

  ColumnFilters<String> get seededAt => $composableBuilder(
    column: $table.seededAt,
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

  ColumnOrderings<String> get seededAt => $composableBuilder(
    column: $table.seededAt,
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

  GeneratedColumn<String> get seededAt =>
      $composableBuilder(column: $table.seededAt, builder: (column) => column);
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
                Value<String?> seededAt = const Value.absent(),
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
                seededAt: seededAt,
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
                Value<String?> seededAt = const Value.absent(),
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
                seededAt: seededAt,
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
typedef $$PlanItemsTableCreateCompanionBuilder =
    PlanItemsCompanion Function({
      required String id,
      Value<String?> title,
      Value<String?> notes,
      Value<String?> tagId,
      required String startDate,
      Value<int?> startMinute,
      required int durationMinutes,
      Value<String> repeatFrequency,
      Value<String> repeatWeekdays,
      Value<String?> endDate,
      Value<int?> reminderMinutesBefore,
      Value<bool> enabled,
      required String createdAt,
      Value<int> rowid,
    });
typedef $$PlanItemsTableUpdateCompanionBuilder =
    PlanItemsCompanion Function({
      Value<String> id,
      Value<String?> title,
      Value<String?> notes,
      Value<String?> tagId,
      Value<String> startDate,
      Value<int?> startMinute,
      Value<int> durationMinutes,
      Value<String> repeatFrequency,
      Value<String> repeatWeekdays,
      Value<String?> endDate,
      Value<int?> reminderMinutesBefore,
      Value<bool> enabled,
      Value<String> createdAt,
      Value<int> rowid,
    });

class $$PlanItemsTableFilterComposer
    extends Composer<_$AppDatabase, $PlanItemsTable> {
  $$PlanItemsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tagId => $composableBuilder(
    column: $table.tagId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startDate => $composableBuilder(
    column: $table.startDate,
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

  ColumnFilters<String> get repeatFrequency => $composableBuilder(
    column: $table.repeatFrequency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get repeatWeekdays => $composableBuilder(
    column: $table.repeatWeekdays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderMinutesBefore => $composableBuilder(
    column: $table.reminderMinutesBefore,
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
}

class $$PlanItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $PlanItemsTable> {
  $$PlanItemsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tagId => $composableBuilder(
    column: $table.tagId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startDate => $composableBuilder(
    column: $table.startDate,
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

  ColumnOrderings<String> get repeatFrequency => $composableBuilder(
    column: $table.repeatFrequency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get repeatWeekdays => $composableBuilder(
    column: $table.repeatWeekdays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderMinutesBefore => $composableBuilder(
    column: $table.reminderMinutesBefore,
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
}

class $$PlanItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlanItemsTable> {
  $$PlanItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get tagId =>
      $composableBuilder(column: $table.tagId, builder: (column) => column);

  GeneratedColumn<String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<int> get startMinute => $composableBuilder(
    column: $table.startMinute,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get repeatFrequency => $composableBuilder(
    column: $table.repeatFrequency,
    builder: (column) => column,
  );

  GeneratedColumn<String> get repeatWeekdays => $composableBuilder(
    column: $table.repeatWeekdays,
    builder: (column) => column,
  );

  GeneratedColumn<String> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<int> get reminderMinutesBefore => $composableBuilder(
    column: $table.reminderMinutesBefore,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$PlanItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlanItemsTable,
          PlanItemRow,
          $$PlanItemsTableFilterComposer,
          $$PlanItemsTableOrderingComposer,
          $$PlanItemsTableAnnotationComposer,
          $$PlanItemsTableCreateCompanionBuilder,
          $$PlanItemsTableUpdateCompanionBuilder,
          (
            PlanItemRow,
            BaseReferences<_$AppDatabase, $PlanItemsTable, PlanItemRow>,
          ),
          PlanItemRow,
          PrefetchHooks Function()
        > {
  $$PlanItemsTableTableManager(_$AppDatabase db, $PlanItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlanItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlanItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlanItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> tagId = const Value.absent(),
                Value<String> startDate = const Value.absent(),
                Value<int?> startMinute = const Value.absent(),
                Value<int> durationMinutes = const Value.absent(),
                Value<String> repeatFrequency = const Value.absent(),
                Value<String> repeatWeekdays = const Value.absent(),
                Value<String?> endDate = const Value.absent(),
                Value<int?> reminderMinutesBefore = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlanItemsCompanion(
                id: id,
                title: title,
                notes: notes,
                tagId: tagId,
                startDate: startDate,
                startMinute: startMinute,
                durationMinutes: durationMinutes,
                repeatFrequency: repeatFrequency,
                repeatWeekdays: repeatWeekdays,
                endDate: endDate,
                reminderMinutesBefore: reminderMinutesBefore,
                enabled: enabled,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> title = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> tagId = const Value.absent(),
                required String startDate,
                Value<int?> startMinute = const Value.absent(),
                required int durationMinutes,
                Value<String> repeatFrequency = const Value.absent(),
                Value<String> repeatWeekdays = const Value.absent(),
                Value<String?> endDate = const Value.absent(),
                Value<int?> reminderMinutesBefore = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                required String createdAt,
                Value<int> rowid = const Value.absent(),
              }) => PlanItemsCompanion.insert(
                id: id,
                title: title,
                notes: notes,
                tagId: tagId,
                startDate: startDate,
                startMinute: startMinute,
                durationMinutes: durationMinutes,
                repeatFrequency: repeatFrequency,
                repeatWeekdays: repeatWeekdays,
                endDate: endDate,
                reminderMinutesBefore: reminderMinutesBefore,
                enabled: enabled,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlanItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlanItemsTable,
      PlanItemRow,
      $$PlanItemsTableFilterComposer,
      $$PlanItemsTableOrderingComposer,
      $$PlanItemsTableAnnotationComposer,
      $$PlanItemsTableCreateCompanionBuilder,
      $$PlanItemsTableUpdateCompanionBuilder,
      (
        PlanItemRow,
        BaseReferences<_$AppDatabase, $PlanItemsTable, PlanItemRow>,
      ),
      PlanItemRow,
      PrefetchHooks Function()
    >;
typedef $$PlanOccurrenceOverridesTableCreateCompanionBuilder =
    PlanOccurrenceOverridesCompanion Function({
      required String itemId,
      required String originalDate,
      Value<String?> scheduledDate,
      Value<int?> startMinute,
      Value<int?> durationMinutes,
      Value<String?> title,
      Value<String?> tagId,
      Value<int?> reminderMinutesBefore,
      Value<String?> skippedAt,
      Value<bool?> completionOverride,
      Value<String?> completionChangedAt,
      Value<String?> deletedAt,
      required String updatedAt,
      Value<int> rowid,
    });
typedef $$PlanOccurrenceOverridesTableUpdateCompanionBuilder =
    PlanOccurrenceOverridesCompanion Function({
      Value<String> itemId,
      Value<String> originalDate,
      Value<String?> scheduledDate,
      Value<int?> startMinute,
      Value<int?> durationMinutes,
      Value<String?> title,
      Value<String?> tagId,
      Value<int?> reminderMinutesBefore,
      Value<String?> skippedAt,
      Value<bool?> completionOverride,
      Value<String?> completionChangedAt,
      Value<String?> deletedAt,
      Value<String> updatedAt,
      Value<int> rowid,
    });

class $$PlanOccurrenceOverridesTableFilterComposer
    extends Composer<_$AppDatabase, $PlanOccurrenceOverridesTable> {
  $$PlanOccurrenceOverridesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalDate => $composableBuilder(
    column: $table.originalDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scheduledDate => $composableBuilder(
    column: $table.scheduledDate,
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tagId => $composableBuilder(
    column: $table.tagId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderMinutesBefore => $composableBuilder(
    column: $table.reminderMinutesBefore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get skippedAt => $composableBuilder(
    column: $table.skippedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get completionOverride => $composableBuilder(
    column: $table.completionOverride,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get completionChangedAt => $composableBuilder(
    column: $table.completionChangedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlanOccurrenceOverridesTableOrderingComposer
    extends Composer<_$AppDatabase, $PlanOccurrenceOverridesTable> {
  $$PlanOccurrenceOverridesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalDate => $composableBuilder(
    column: $table.originalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scheduledDate => $composableBuilder(
    column: $table.scheduledDate,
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tagId => $composableBuilder(
    column: $table.tagId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderMinutesBefore => $composableBuilder(
    column: $table.reminderMinutesBefore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get skippedAt => $composableBuilder(
    column: $table.skippedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get completionOverride => $composableBuilder(
    column: $table.completionOverride,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get completionChangedAt => $composableBuilder(
    column: $table.completionChangedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlanOccurrenceOverridesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlanOccurrenceOverridesTable> {
  $$PlanOccurrenceOverridesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<String> get originalDate => $composableBuilder(
    column: $table.originalDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get scheduledDate => $composableBuilder(
    column: $table.scheduledDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startMinute => $composableBuilder(
    column: $table.startMinute,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get tagId =>
      $composableBuilder(column: $table.tagId, builder: (column) => column);

  GeneratedColumn<int> get reminderMinutesBefore => $composableBuilder(
    column: $table.reminderMinutesBefore,
    builder: (column) => column,
  );

  GeneratedColumn<String> get skippedAt =>
      $composableBuilder(column: $table.skippedAt, builder: (column) => column);

  GeneratedColumn<bool> get completionOverride => $composableBuilder(
    column: $table.completionOverride,
    builder: (column) => column,
  );

  GeneratedColumn<String> get completionChangedAt => $composableBuilder(
    column: $table.completionChangedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$PlanOccurrenceOverridesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlanOccurrenceOverridesTable,
          PlanOccurrenceOverrideRow,
          $$PlanOccurrenceOverridesTableFilterComposer,
          $$PlanOccurrenceOverridesTableOrderingComposer,
          $$PlanOccurrenceOverridesTableAnnotationComposer,
          $$PlanOccurrenceOverridesTableCreateCompanionBuilder,
          $$PlanOccurrenceOverridesTableUpdateCompanionBuilder,
          (
            PlanOccurrenceOverrideRow,
            BaseReferences<
              _$AppDatabase,
              $PlanOccurrenceOverridesTable,
              PlanOccurrenceOverrideRow
            >,
          ),
          PlanOccurrenceOverrideRow,
          PrefetchHooks Function()
        > {
  $$PlanOccurrenceOverridesTableTableManager(
    _$AppDatabase db,
    $PlanOccurrenceOverridesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlanOccurrenceOverridesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$PlanOccurrenceOverridesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PlanOccurrenceOverridesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> itemId = const Value.absent(),
                Value<String> originalDate = const Value.absent(),
                Value<String?> scheduledDate = const Value.absent(),
                Value<int?> startMinute = const Value.absent(),
                Value<int?> durationMinutes = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<String?> tagId = const Value.absent(),
                Value<int?> reminderMinutesBefore = const Value.absent(),
                Value<String?> skippedAt = const Value.absent(),
                Value<bool?> completionOverride = const Value.absent(),
                Value<String?> completionChangedAt = const Value.absent(),
                Value<String?> deletedAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlanOccurrenceOverridesCompanion(
                itemId: itemId,
                originalDate: originalDate,
                scheduledDate: scheduledDate,
                startMinute: startMinute,
                durationMinutes: durationMinutes,
                title: title,
                tagId: tagId,
                reminderMinutesBefore: reminderMinutesBefore,
                skippedAt: skippedAt,
                completionOverride: completionOverride,
                completionChangedAt: completionChangedAt,
                deletedAt: deletedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String itemId,
                required String originalDate,
                Value<String?> scheduledDate = const Value.absent(),
                Value<int?> startMinute = const Value.absent(),
                Value<int?> durationMinutes = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<String?> tagId = const Value.absent(),
                Value<int?> reminderMinutesBefore = const Value.absent(),
                Value<String?> skippedAt = const Value.absent(),
                Value<bool?> completionOverride = const Value.absent(),
                Value<String?> completionChangedAt = const Value.absent(),
                Value<String?> deletedAt = const Value.absent(),
                required String updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => PlanOccurrenceOverridesCompanion.insert(
                itemId: itemId,
                originalDate: originalDate,
                scheduledDate: scheduledDate,
                startMinute: startMinute,
                durationMinutes: durationMinutes,
                title: title,
                tagId: tagId,
                reminderMinutesBefore: reminderMinutesBefore,
                skippedAt: skippedAt,
                completionOverride: completionOverride,
                completionChangedAt: completionChangedAt,
                deletedAt: deletedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlanOccurrenceOverridesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlanOccurrenceOverridesTable,
      PlanOccurrenceOverrideRow,
      $$PlanOccurrenceOverridesTableFilterComposer,
      $$PlanOccurrenceOverridesTableOrderingComposer,
      $$PlanOccurrenceOverridesTableAnnotationComposer,
      $$PlanOccurrenceOverridesTableCreateCompanionBuilder,
      $$PlanOccurrenceOverridesTableUpdateCompanionBuilder,
      (
        PlanOccurrenceOverrideRow,
        BaseReferences<
          _$AppDatabase,
          $PlanOccurrenceOverridesTable,
          PlanOccurrenceOverrideRow
        >,
      ),
      PlanOccurrenceOverrideRow,
      PrefetchHooks Function()
    >;
typedef $$RoamSessionsTableCreateCompanionBuilder =
    RoamSessionsCompanion Function({
      required String id,
      required String routeId,
      required String placeId,
      required String seed,
      Value<String?> graphVersion,
      Value<String?> algorithmVersion,
      required String startedAt,
      required String endedAt,
      required double distanceM,
      required double effectiveSeconds,
      required int durationMinutes,
      required String timerMode,
      Value<String> encountersJson,
      Value<String?> journalPageId,
      Value<String?> trekId,
      Value<String?> sessionId,
      Value<String?> routeSnapshotJson,
      required String createdAt,
      Value<int> rowid,
    });
typedef $$RoamSessionsTableUpdateCompanionBuilder =
    RoamSessionsCompanion Function({
      Value<String> id,
      Value<String> routeId,
      Value<String> placeId,
      Value<String> seed,
      Value<String?> graphVersion,
      Value<String?> algorithmVersion,
      Value<String> startedAt,
      Value<String> endedAt,
      Value<double> distanceM,
      Value<double> effectiveSeconds,
      Value<int> durationMinutes,
      Value<String> timerMode,
      Value<String> encountersJson,
      Value<String?> journalPageId,
      Value<String?> trekId,
      Value<String?> sessionId,
      Value<String?> routeSnapshotJson,
      Value<String> createdAt,
      Value<int> rowid,
    });

class $$RoamSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $RoamSessionsTable> {
  $$RoamSessionsTableFilterComposer({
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

  ColumnFilters<String> get placeId => $composableBuilder(
    column: $table.placeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get seed => $composableBuilder(
    column: $table.seed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get graphVersion => $composableBuilder(
    column: $table.graphVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get algorithmVersion => $composableBuilder(
    column: $table.algorithmVersion,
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

  ColumnFilters<double> get distanceM => $composableBuilder(
    column: $table.distanceM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get effectiveSeconds => $composableBuilder(
    column: $table.effectiveSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timerMode => $composableBuilder(
    column: $table.timerMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get encountersJson => $composableBuilder(
    column: $table.encountersJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get journalPageId => $composableBuilder(
    column: $table.journalPageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trekId => $composableBuilder(
    column: $table.trekId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get routeSnapshotJson => $composableBuilder(
    column: $table.routeSnapshotJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RoamSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $RoamSessionsTable> {
  $$RoamSessionsTableOrderingComposer({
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

  ColumnOrderings<String> get placeId => $composableBuilder(
    column: $table.placeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get seed => $composableBuilder(
    column: $table.seed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get graphVersion => $composableBuilder(
    column: $table.graphVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get algorithmVersion => $composableBuilder(
    column: $table.algorithmVersion,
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

  ColumnOrderings<double> get distanceM => $composableBuilder(
    column: $table.distanceM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get effectiveSeconds => $composableBuilder(
    column: $table.effectiveSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timerMode => $composableBuilder(
    column: $table.timerMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get encountersJson => $composableBuilder(
    column: $table.encountersJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get journalPageId => $composableBuilder(
    column: $table.journalPageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trekId => $composableBuilder(
    column: $table.trekId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get routeSnapshotJson => $composableBuilder(
    column: $table.routeSnapshotJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RoamSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RoamSessionsTable> {
  $$RoamSessionsTableAnnotationComposer({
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

  GeneratedColumn<String> get placeId =>
      $composableBuilder(column: $table.placeId, builder: (column) => column);

  GeneratedColumn<String> get seed =>
      $composableBuilder(column: $table.seed, builder: (column) => column);

  GeneratedColumn<String> get graphVersion => $composableBuilder(
    column: $table.graphVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get algorithmVersion => $composableBuilder(
    column: $table.algorithmVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<String> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<double> get distanceM =>
      $composableBuilder(column: $table.distanceM, builder: (column) => column);

  GeneratedColumn<double> get effectiveSeconds => $composableBuilder(
    column: $table.effectiveSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get timerMode =>
      $composableBuilder(column: $table.timerMode, builder: (column) => column);

  GeneratedColumn<String> get encountersJson => $composableBuilder(
    column: $table.encountersJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get journalPageId => $composableBuilder(
    column: $table.journalPageId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get trekId =>
      $composableBuilder(column: $table.trekId, builder: (column) => column);

  GeneratedColumn<String> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<String> get routeSnapshotJson => $composableBuilder(
    column: $table.routeSnapshotJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$RoamSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RoamSessionsTable,
          RoamSessionRow,
          $$RoamSessionsTableFilterComposer,
          $$RoamSessionsTableOrderingComposer,
          $$RoamSessionsTableAnnotationComposer,
          $$RoamSessionsTableCreateCompanionBuilder,
          $$RoamSessionsTableUpdateCompanionBuilder,
          (
            RoamSessionRow,
            BaseReferences<_$AppDatabase, $RoamSessionsTable, RoamSessionRow>,
          ),
          RoamSessionRow,
          PrefetchHooks Function()
        > {
  $$RoamSessionsTableTableManager(_$AppDatabase db, $RoamSessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RoamSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RoamSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RoamSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> routeId = const Value.absent(),
                Value<String> placeId = const Value.absent(),
                Value<String> seed = const Value.absent(),
                Value<String?> graphVersion = const Value.absent(),
                Value<String?> algorithmVersion = const Value.absent(),
                Value<String> startedAt = const Value.absent(),
                Value<String> endedAt = const Value.absent(),
                Value<double> distanceM = const Value.absent(),
                Value<double> effectiveSeconds = const Value.absent(),
                Value<int> durationMinutes = const Value.absent(),
                Value<String> timerMode = const Value.absent(),
                Value<String> encountersJson = const Value.absent(),
                Value<String?> journalPageId = const Value.absent(),
                Value<String?> trekId = const Value.absent(),
                Value<String?> sessionId = const Value.absent(),
                Value<String?> routeSnapshotJson = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoamSessionsCompanion(
                id: id,
                routeId: routeId,
                placeId: placeId,
                seed: seed,
                graphVersion: graphVersion,
                algorithmVersion: algorithmVersion,
                startedAt: startedAt,
                endedAt: endedAt,
                distanceM: distanceM,
                effectiveSeconds: effectiveSeconds,
                durationMinutes: durationMinutes,
                timerMode: timerMode,
                encountersJson: encountersJson,
                journalPageId: journalPageId,
                trekId: trekId,
                sessionId: sessionId,
                routeSnapshotJson: routeSnapshotJson,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String routeId,
                required String placeId,
                required String seed,
                Value<String?> graphVersion = const Value.absent(),
                Value<String?> algorithmVersion = const Value.absent(),
                required String startedAt,
                required String endedAt,
                required double distanceM,
                required double effectiveSeconds,
                required int durationMinutes,
                required String timerMode,
                Value<String> encountersJson = const Value.absent(),
                Value<String?> journalPageId = const Value.absent(),
                Value<String?> trekId = const Value.absent(),
                Value<String?> sessionId = const Value.absent(),
                Value<String?> routeSnapshotJson = const Value.absent(),
                required String createdAt,
                Value<int> rowid = const Value.absent(),
              }) => RoamSessionsCompanion.insert(
                id: id,
                routeId: routeId,
                placeId: placeId,
                seed: seed,
                graphVersion: graphVersion,
                algorithmVersion: algorithmVersion,
                startedAt: startedAt,
                endedAt: endedAt,
                distanceM: distanceM,
                effectiveSeconds: effectiveSeconds,
                durationMinutes: durationMinutes,
                timerMode: timerMode,
                encountersJson: encountersJson,
                journalPageId: journalPageId,
                trekId: trekId,
                sessionId: sessionId,
                routeSnapshotJson: routeSnapshotJson,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RoamSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RoamSessionsTable,
      RoamSessionRow,
      $$RoamSessionsTableFilterComposer,
      $$RoamSessionsTableOrderingComposer,
      $$RoamSessionsTableAnnotationComposer,
      $$RoamSessionsTableCreateCompanionBuilder,
      $$RoamSessionsTableUpdateCompanionBuilder,
      (
        RoamSessionRow,
        BaseReferences<_$AppDatabase, $RoamSessionsTable, RoamSessionRow>,
      ),
      RoamSessionRow,
      PrefetchHooks Function()
    >;
typedef $$AspirationsTableCreateCompanionBuilder =
    AspirationsCompanion Function({
      required String id,
      required String kind,
      required String title,
      Value<String?> placeId,
      Value<String?> countryCode,
      Value<double?> lat,
      Value<double?> lng,
      Value<int?> utcOffsetMinutes,
      Value<String?> note,
      Value<String?> targetDate,
      Value<double?> targetKm,
      Value<int?> targetFocusMinutes,
      Value<double> baselineKm,
      Value<double> baselineFocusMinutes,
      Value<String> status,
      Value<String?> achievedAt,
      Value<String?> photoPath,
      required String createdAt,
      required String updatedAt,
      Value<int> rowid,
    });
typedef $$AspirationsTableUpdateCompanionBuilder =
    AspirationsCompanion Function({
      Value<String> id,
      Value<String> kind,
      Value<String> title,
      Value<String?> placeId,
      Value<String?> countryCode,
      Value<double?> lat,
      Value<double?> lng,
      Value<int?> utcOffsetMinutes,
      Value<String?> note,
      Value<String?> targetDate,
      Value<double?> targetKm,
      Value<int?> targetFocusMinutes,
      Value<double> baselineKm,
      Value<double> baselineFocusMinutes,
      Value<String> status,
      Value<String?> achievedAt,
      Value<String?> photoPath,
      Value<String> createdAt,
      Value<String> updatedAt,
      Value<int> rowid,
    });

class $$AspirationsTableFilterComposer
    extends Composer<_$AppDatabase, $AspirationsTable> {
  $$AspirationsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get placeId => $composableBuilder(
    column: $table.placeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get countryCode => $composableBuilder(
    column: $table.countryCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get utcOffsetMinutes => $composableBuilder(
    column: $table.utcOffsetMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get targetKm => $composableBuilder(
    column: $table.targetKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetFocusMinutes => $composableBuilder(
    column: $table.targetFocusMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get baselineKm => $composableBuilder(
    column: $table.baselineKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get baselineFocusMinutes => $composableBuilder(
    column: $table.baselineFocusMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get achievedAt => $composableBuilder(
    column: $table.achievedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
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

class $$AspirationsTableOrderingComposer
    extends Composer<_$AppDatabase, $AspirationsTable> {
  $$AspirationsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get placeId => $composableBuilder(
    column: $table.placeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get countryCode => $composableBuilder(
    column: $table.countryCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get utcOffsetMinutes => $composableBuilder(
    column: $table.utcOffsetMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get targetKm => $composableBuilder(
    column: $table.targetKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetFocusMinutes => $composableBuilder(
    column: $table.targetFocusMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get baselineKm => $composableBuilder(
    column: $table.baselineKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get baselineFocusMinutes => $composableBuilder(
    column: $table.baselineFocusMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get achievedAt => $composableBuilder(
    column: $table.achievedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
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

class $$AspirationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AspirationsTable> {
  $$AspirationsTableAnnotationComposer({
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

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get placeId =>
      $composableBuilder(column: $table.placeId, builder: (column) => column);

  GeneratedColumn<String> get countryCode => $composableBuilder(
    column: $table.countryCode,
    builder: (column) => column,
  );

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lng =>
      $composableBuilder(column: $table.lng, builder: (column) => column);

  GeneratedColumn<int> get utcOffsetMinutes => $composableBuilder(
    column: $table.utcOffsetMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => column,
  );

  GeneratedColumn<double> get targetKm =>
      $composableBuilder(column: $table.targetKm, builder: (column) => column);

  GeneratedColumn<int> get targetFocusMinutes => $composableBuilder(
    column: $table.targetFocusMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<double> get baselineKm => $composableBuilder(
    column: $table.baselineKm,
    builder: (column) => column,
  );

  GeneratedColumn<double> get baselineFocusMinutes => $composableBuilder(
    column: $table.baselineFocusMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get achievedAt => $composableBuilder(
    column: $table.achievedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get photoPath =>
      $composableBuilder(column: $table.photoPath, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AspirationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AspirationsTable,
          AspirationRow,
          $$AspirationsTableFilterComposer,
          $$AspirationsTableOrderingComposer,
          $$AspirationsTableAnnotationComposer,
          $$AspirationsTableCreateCompanionBuilder,
          $$AspirationsTableUpdateCompanionBuilder,
          (
            AspirationRow,
            BaseReferences<_$AppDatabase, $AspirationsTable, AspirationRow>,
          ),
          AspirationRow,
          PrefetchHooks Function()
        > {
  $$AspirationsTableTableManager(_$AppDatabase db, $AspirationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AspirationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AspirationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AspirationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> placeId = const Value.absent(),
                Value<String?> countryCode = const Value.absent(),
                Value<double?> lat = const Value.absent(),
                Value<double?> lng = const Value.absent(),
                Value<int?> utcOffsetMinutes = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> targetDate = const Value.absent(),
                Value<double?> targetKm = const Value.absent(),
                Value<int?> targetFocusMinutes = const Value.absent(),
                Value<double> baselineKm = const Value.absent(),
                Value<double> baselineFocusMinutes = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> achievedAt = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AspirationsCompanion(
                id: id,
                kind: kind,
                title: title,
                placeId: placeId,
                countryCode: countryCode,
                lat: lat,
                lng: lng,
                utcOffsetMinutes: utcOffsetMinutes,
                note: note,
                targetDate: targetDate,
                targetKm: targetKm,
                targetFocusMinutes: targetFocusMinutes,
                baselineKm: baselineKm,
                baselineFocusMinutes: baselineFocusMinutes,
                status: status,
                achievedAt: achievedAt,
                photoPath: photoPath,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String kind,
                required String title,
                Value<String?> placeId = const Value.absent(),
                Value<String?> countryCode = const Value.absent(),
                Value<double?> lat = const Value.absent(),
                Value<double?> lng = const Value.absent(),
                Value<int?> utcOffsetMinutes = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> targetDate = const Value.absent(),
                Value<double?> targetKm = const Value.absent(),
                Value<int?> targetFocusMinutes = const Value.absent(),
                Value<double> baselineKm = const Value.absent(),
                Value<double> baselineFocusMinutes = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> achievedAt = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                required String createdAt,
                required String updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AspirationsCompanion.insert(
                id: id,
                kind: kind,
                title: title,
                placeId: placeId,
                countryCode: countryCode,
                lat: lat,
                lng: lng,
                utcOffsetMinutes: utcOffsetMinutes,
                note: note,
                targetDate: targetDate,
                targetKm: targetKm,
                targetFocusMinutes: targetFocusMinutes,
                baselineKm: baselineKm,
                baselineFocusMinutes: baselineFocusMinutes,
                status: status,
                achievedAt: achievedAt,
                photoPath: photoPath,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AspirationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AspirationsTable,
      AspirationRow,
      $$AspirationsTableFilterComposer,
      $$AspirationsTableOrderingComposer,
      $$AspirationsTableAnnotationComposer,
      $$AspirationsTableCreateCompanionBuilder,
      $$AspirationsTableUpdateCompanionBuilder,
      (
        AspirationRow,
        BaseReferences<_$AppDatabase, $AspirationsTable, AspirationRow>,
      ),
      AspirationRow,
      PrefetchHooks Function()
    >;
typedef $$FutureLettersTableCreateCompanionBuilder =
    FutureLettersCompanion Function({
      required String id,
      Value<String?> aspirationId,
      Value<String?> routeId,
      required String body,
      required String createdAt,
      Value<String?> deliverAt,
      Value<String?> openedAt,
      Value<int> rowid,
    });
typedef $$FutureLettersTableUpdateCompanionBuilder =
    FutureLettersCompanion Function({
      Value<String> id,
      Value<String?> aspirationId,
      Value<String?> routeId,
      Value<String> body,
      Value<String> createdAt,
      Value<String?> deliverAt,
      Value<String?> openedAt,
      Value<int> rowid,
    });

class $$FutureLettersTableFilterComposer
    extends Composer<_$AppDatabase, $FutureLettersTable> {
  $$FutureLettersTableFilterComposer({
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

  ColumnFilters<String> get aspirationId => $composableBuilder(
    column: $table.aspirationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get routeId => $composableBuilder(
    column: $table.routeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deliverAt => $composableBuilder(
    column: $table.deliverAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get openedAt => $composableBuilder(
    column: $table.openedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FutureLettersTableOrderingComposer
    extends Composer<_$AppDatabase, $FutureLettersTable> {
  $$FutureLettersTableOrderingComposer({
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

  ColumnOrderings<String> get aspirationId => $composableBuilder(
    column: $table.aspirationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get routeId => $composableBuilder(
    column: $table.routeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deliverAt => $composableBuilder(
    column: $table.deliverAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get openedAt => $composableBuilder(
    column: $table.openedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FutureLettersTableAnnotationComposer
    extends Composer<_$AppDatabase, $FutureLettersTable> {
  $$FutureLettersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get aspirationId => $composableBuilder(
    column: $table.aspirationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get routeId =>
      $composableBuilder(column: $table.routeId, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get deliverAt =>
      $composableBuilder(column: $table.deliverAt, builder: (column) => column);

  GeneratedColumn<String> get openedAt =>
      $composableBuilder(column: $table.openedAt, builder: (column) => column);
}

class $$FutureLettersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FutureLettersTable,
          FutureLetterRow,
          $$FutureLettersTableFilterComposer,
          $$FutureLettersTableOrderingComposer,
          $$FutureLettersTableAnnotationComposer,
          $$FutureLettersTableCreateCompanionBuilder,
          $$FutureLettersTableUpdateCompanionBuilder,
          (
            FutureLetterRow,
            BaseReferences<_$AppDatabase, $FutureLettersTable, FutureLetterRow>,
          ),
          FutureLetterRow,
          PrefetchHooks Function()
        > {
  $$FutureLettersTableTableManager(_$AppDatabase db, $FutureLettersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FutureLettersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FutureLettersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FutureLettersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> aspirationId = const Value.absent(),
                Value<String?> routeId = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String?> deliverAt = const Value.absent(),
                Value<String?> openedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FutureLettersCompanion(
                id: id,
                aspirationId: aspirationId,
                routeId: routeId,
                body: body,
                createdAt: createdAt,
                deliverAt: deliverAt,
                openedAt: openedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> aspirationId = const Value.absent(),
                Value<String?> routeId = const Value.absent(),
                required String body,
                required String createdAt,
                Value<String?> deliverAt = const Value.absent(),
                Value<String?> openedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FutureLettersCompanion.insert(
                id: id,
                aspirationId: aspirationId,
                routeId: routeId,
                body: body,
                createdAt: createdAt,
                deliverAt: deliverAt,
                openedAt: openedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FutureLettersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FutureLettersTable,
      FutureLetterRow,
      $$FutureLettersTableFilterComposer,
      $$FutureLettersTableOrderingComposer,
      $$FutureLettersTableAnnotationComposer,
      $$FutureLettersTableCreateCompanionBuilder,
      $$FutureLettersTableUpdateCompanionBuilder,
      (
        FutureLetterRow,
        BaseReferences<_$AppDatabase, $FutureLettersTable, FutureLetterRow>,
      ),
      FutureLetterRow,
      PrefetchHooks Function()
    >;
typedef $$WorldPostcardsTableCreateCompanionBuilder =
    WorldPostcardsCompanion Function({
      required String id,
      required String routeId,
      required String trekId,
      required int completionCount,
      required String placeId,
      Value<String?> eventId,
      Value<String?> templateId,
      Value<String?> note,
      Value<String?> phraseId,
      Value<double> effectiveSeconds,
      Value<String?> frontText,
      required String createdAt,
      Value<String?> savedAt,
      Value<int> rowid,
    });
typedef $$WorldPostcardsTableUpdateCompanionBuilder =
    WorldPostcardsCompanion Function({
      Value<String> id,
      Value<String> routeId,
      Value<String> trekId,
      Value<int> completionCount,
      Value<String> placeId,
      Value<String?> eventId,
      Value<String?> templateId,
      Value<String?> note,
      Value<String?> phraseId,
      Value<double> effectiveSeconds,
      Value<String?> frontText,
      Value<String> createdAt,
      Value<String?> savedAt,
      Value<int> rowid,
    });

class $$WorldPostcardsTableFilterComposer
    extends Composer<_$AppDatabase, $WorldPostcardsTable> {
  $$WorldPostcardsTableFilterComposer({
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

  ColumnFilters<String> get trekId => $composableBuilder(
    column: $table.trekId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completionCount => $composableBuilder(
    column: $table.completionCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get placeId => $composableBuilder(
    column: $table.placeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phraseId => $composableBuilder(
    column: $table.phraseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get effectiveSeconds => $composableBuilder(
    column: $table.effectiveSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get frontText => $composableBuilder(
    column: $table.frontText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WorldPostcardsTableOrderingComposer
    extends Composer<_$AppDatabase, $WorldPostcardsTable> {
  $$WorldPostcardsTableOrderingComposer({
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

  ColumnOrderings<String> get trekId => $composableBuilder(
    column: $table.trekId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completionCount => $composableBuilder(
    column: $table.completionCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get placeId => $composableBuilder(
    column: $table.placeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phraseId => $composableBuilder(
    column: $table.phraseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get effectiveSeconds => $composableBuilder(
    column: $table.effectiveSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get frontText => $composableBuilder(
    column: $table.frontText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WorldPostcardsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorldPostcardsTable> {
  $$WorldPostcardsTableAnnotationComposer({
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

  GeneratedColumn<String> get trekId =>
      $composableBuilder(column: $table.trekId, builder: (column) => column);

  GeneratedColumn<int> get completionCount => $composableBuilder(
    column: $table.completionCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get placeId =>
      $composableBuilder(column: $table.placeId, builder: (column) => column);

  GeneratedColumn<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => column);

  GeneratedColumn<String> get templateId => $composableBuilder(
    column: $table.templateId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get phraseId =>
      $composableBuilder(column: $table.phraseId, builder: (column) => column);

  GeneratedColumn<double> get effectiveSeconds => $composableBuilder(
    column: $table.effectiveSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<String> get frontText =>
      $composableBuilder(column: $table.frontText, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get savedAt =>
      $composableBuilder(column: $table.savedAt, builder: (column) => column);
}

class $$WorldPostcardsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorldPostcardsTable,
          WorldPostcardRow,
          $$WorldPostcardsTableFilterComposer,
          $$WorldPostcardsTableOrderingComposer,
          $$WorldPostcardsTableAnnotationComposer,
          $$WorldPostcardsTableCreateCompanionBuilder,
          $$WorldPostcardsTableUpdateCompanionBuilder,
          (
            WorldPostcardRow,
            BaseReferences<
              _$AppDatabase,
              $WorldPostcardsTable,
              WorldPostcardRow
            >,
          ),
          WorldPostcardRow,
          PrefetchHooks Function()
        > {
  $$WorldPostcardsTableTableManager(
    _$AppDatabase db,
    $WorldPostcardsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorldPostcardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorldPostcardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorldPostcardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> routeId = const Value.absent(),
                Value<String> trekId = const Value.absent(),
                Value<int> completionCount = const Value.absent(),
                Value<String> placeId = const Value.absent(),
                Value<String?> eventId = const Value.absent(),
                Value<String?> templateId = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> phraseId = const Value.absent(),
                Value<double> effectiveSeconds = const Value.absent(),
                Value<String?> frontText = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String?> savedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorldPostcardsCompanion(
                id: id,
                routeId: routeId,
                trekId: trekId,
                completionCount: completionCount,
                placeId: placeId,
                eventId: eventId,
                templateId: templateId,
                note: note,
                phraseId: phraseId,
                effectiveSeconds: effectiveSeconds,
                frontText: frontText,
                createdAt: createdAt,
                savedAt: savedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String routeId,
                required String trekId,
                required int completionCount,
                required String placeId,
                Value<String?> eventId = const Value.absent(),
                Value<String?> templateId = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> phraseId = const Value.absent(),
                Value<double> effectiveSeconds = const Value.absent(),
                Value<String?> frontText = const Value.absent(),
                required String createdAt,
                Value<String?> savedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorldPostcardsCompanion.insert(
                id: id,
                routeId: routeId,
                trekId: trekId,
                completionCount: completionCount,
                placeId: placeId,
                eventId: eventId,
                templateId: templateId,
                note: note,
                phraseId: phraseId,
                effectiveSeconds: effectiveSeconds,
                frontText: frontText,
                createdAt: createdAt,
                savedAt: savedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WorldPostcardsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorldPostcardsTable,
      WorldPostcardRow,
      $$WorldPostcardsTableFilterComposer,
      $$WorldPostcardsTableOrderingComposer,
      $$WorldPostcardsTableAnnotationComposer,
      $$WorldPostcardsTableCreateCompanionBuilder,
      $$WorldPostcardsTableUpdateCompanionBuilder,
      (
        WorldPostcardRow,
        BaseReferences<_$AppDatabase, $WorldPostcardsTable, WorldPostcardRow>,
      ),
      WorldPostcardRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$TreksTableTableManager get treks =>
      $$TreksTableTableManager(_db, _db.treks);
  $$FocusSessionsTableTableManager get focusSessions =>
      $$FocusSessionsTableTableManager(_db, _db.focusSessions);
  $$FocusTagsTableTableManager get focusTags =>
      $$FocusTagsTableTableManager(_db, _db.focusTags);
  $$UnlockedRoutesTableTableManager get unlockedRoutes =>
      $$UnlockedRoutesTableTableManager(_db, _db.unlockedRoutes);
  $$JournalPagesTableTableManager get journalPages =>
      $$JournalPagesTableTableManager(_db, _db.journalPages);
  $$JournalDraftTableTableManager get journalDraft =>
      $$JournalDraftTableTableManager(_db, _db.journalDraft);
  $$JournalClaimedAchievementsTableTableManager
  get journalClaimedAchievements =>
      $$JournalClaimedAchievementsTableTableManager(
        _db,
        _db.journalClaimedAchievements,
      );
  $$JournalCreativeStatsTableTableManager get journalCreativeStats =>
      $$JournalCreativeStatsTableTableManager(_db, _db.journalCreativeStats);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$AppStateTableTableManager get appState =>
      $$AppStateTableTableManager(_db, _db.appState);
  $$PlanItemsTableTableManager get planItems =>
      $$PlanItemsTableTableManager(_db, _db.planItems);
  $$PlanOccurrenceOverridesTableTableManager get planOccurrenceOverrides =>
      $$PlanOccurrenceOverridesTableTableManager(
        _db,
        _db.planOccurrenceOverrides,
      );
  $$RoamSessionsTableTableManager get roamSessions =>
      $$RoamSessionsTableTableManager(_db, _db.roamSessions);
  $$AspirationsTableTableManager get aspirations =>
      $$AspirationsTableTableManager(_db, _db.aspirations);
  $$FutureLettersTableTableManager get futureLetters =>
      $$FutureLettersTableTableManager(_db, _db.futureLetters);
  $$WorldPostcardsTableTableManager get worldPostcards =>
      $$WorldPostcardsTableTableManager(_db, _db.worldPostcards);
}
