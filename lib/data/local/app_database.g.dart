// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $RoutinesTable extends Routines
    with TableInfo<$RoutinesTable, RoutineRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoutinesTable(this.attachedDatabase, [this._alias]);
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
  @override
  late final GeneratedColumnWithTypeConverter<RoutineCategory, String>
  category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<RoutineCategory>($RoutinesTable.$convertercategory);
  @override
  late final GeneratedColumnWithTypeConverter<FrequencyType, String>
  frequencyType = GeneratedColumn<String>(
    'frequency_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<FrequencyType>($RoutinesTable.$converterfrequencyType);
  static const VerificationMeta _targetCountMeta = const VerificationMeta(
    'targetCount',
  );
  @override
  late final GeneratedColumn<int> targetCount = GeneratedColumn<int>(
    'target_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _windowDaysMeta = const VerificationMeta(
    'windowDays',
  );
  @override
  late final GeneratedColumn<int> windowDays = GeneratedColumn<int>(
    'window_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _carryOverMeta = const VerificationMeta(
    'carryOver',
  );
  @override
  late final GeneratedColumn<bool> carryOver = GeneratedColumn<bool>(
    'carry_over',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("carry_over" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _minimumGapDaysMeta = const VerificationMeta(
    'minimumGapDays',
  );
  @override
  late final GeneratedColumn<int> minimumGapDays = GeneratedColumn<int>(
    'minimum_gap_days',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<RoutinePriority, String>
  priority = GeneratedColumn<String>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<RoutinePriority>($RoutinesTable.$converterpriority);
  static const VerificationMeta _preferredTimeMeta = const VerificationMeta(
    'preferredTime',
  );
  @override
  late final GeneratedColumn<String> preferredTime = GeneratedColumn<String>(
    'preferred_time',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _emojiMeta = const VerificationMeta('emoji');
  @override
  late final GeneratedColumn<String> emoji = GeneratedColumn<String>(
    'emoji',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('🌿'),
  );
  static const VerificationMeta _tinyVersionMeta = const VerificationMeta(
    'tinyVersion',
  );
  @override
  late final GeneratedColumn<String> tinyVersion = GeneratedColumn<String>(
    'tiny_version',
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
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    category,
    frequencyType,
    targetCount,
    windowDays,
    carryOver,
    minimumGapDays,
    priority,
    preferredTime,
    emoji,
    tinyVersion,
    enabled,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'routines';
  @override
  VerificationContext validateIntegrity(
    Insertable<RoutineRow> instance, {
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
    if (data.containsKey('target_count')) {
      context.handle(
        _targetCountMeta,
        targetCount.isAcceptableOrUnknown(
          data['target_count']!,
          _targetCountMeta,
        ),
      );
    }
    if (data.containsKey('window_days')) {
      context.handle(
        _windowDaysMeta,
        windowDays.isAcceptableOrUnknown(data['window_days']!, _windowDaysMeta),
      );
    }
    if (data.containsKey('carry_over')) {
      context.handle(
        _carryOverMeta,
        carryOver.isAcceptableOrUnknown(data['carry_over']!, _carryOverMeta),
      );
    }
    if (data.containsKey('minimum_gap_days')) {
      context.handle(
        _minimumGapDaysMeta,
        minimumGapDays.isAcceptableOrUnknown(
          data['minimum_gap_days']!,
          _minimumGapDaysMeta,
        ),
      );
    }
    if (data.containsKey('preferred_time')) {
      context.handle(
        _preferredTimeMeta,
        preferredTime.isAcceptableOrUnknown(
          data['preferred_time']!,
          _preferredTimeMeta,
        ),
      );
    }
    if (data.containsKey('emoji')) {
      context.handle(
        _emojiMeta,
        emoji.isAcceptableOrUnknown(data['emoji']!, _emojiMeta),
      );
    }
    if (data.containsKey('tiny_version')) {
      context.handle(
        _tinyVersionMeta,
        tinyVersion.isAcceptableOrUnknown(
          data['tiny_version']!,
          _tinyVersionMeta,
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
  RoutineRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RoutineRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      category: $RoutinesTable.$convertercategory.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}category'],
        )!,
      ),
      frequencyType: $RoutinesTable.$converterfrequencyType.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}frequency_type'],
        )!,
      ),
      targetCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_count'],
      )!,
      windowDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}window_days'],
      )!,
      carryOver: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}carry_over'],
      )!,
      minimumGapDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minimum_gap_days'],
      ),
      priority: $RoutinesTable.$converterpriority.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}priority'],
        )!,
      ),
      preferredTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preferred_time'],
      ),
      emoji: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}emoji'],
      )!,
      tinyVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tiny_version'],
      ),
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $RoutinesTable createAlias(String alias) {
    return $RoutinesTable(attachedDatabase, alias);
  }

  static TypeConverter<RoutineCategory, String> $convertercategory =
      const EnumConverter(RoutineCategory.values);
  static TypeConverter<FrequencyType, String> $converterfrequencyType =
      const EnumConverter(FrequencyType.values);
  static TypeConverter<RoutinePriority, String> $converterpriority =
      const EnumConverter(RoutinePriority.values);
}

class RoutineRow extends DataClass implements Insertable<RoutineRow> {
  final String id;
  final String name;
  final RoutineCategory category;
  final FrequencyType frequencyType;
  final int targetCount;
  final int windowDays;
  final bool carryOver;
  final int? minimumGapDays;
  final RoutinePriority priority;
  final String? preferredTime;
  final String emoji;
  final String? tinyVersion;
  final bool enabled;
  final DateTime createdAt;
  final DateTime updatedAt;
  const RoutineRow({
    required this.id,
    required this.name,
    required this.category,
    required this.frequencyType,
    required this.targetCount,
    required this.windowDays,
    required this.carryOver,
    this.minimumGapDays,
    required this.priority,
    this.preferredTime,
    required this.emoji,
    this.tinyVersion,
    required this.enabled,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    {
      map['category'] = Variable<String>(
        $RoutinesTable.$convertercategory.toSql(category),
      );
    }
    {
      map['frequency_type'] = Variable<String>(
        $RoutinesTable.$converterfrequencyType.toSql(frequencyType),
      );
    }
    map['target_count'] = Variable<int>(targetCount);
    map['window_days'] = Variable<int>(windowDays);
    map['carry_over'] = Variable<bool>(carryOver);
    if (!nullToAbsent || minimumGapDays != null) {
      map['minimum_gap_days'] = Variable<int>(minimumGapDays);
    }
    {
      map['priority'] = Variable<String>(
        $RoutinesTable.$converterpriority.toSql(priority),
      );
    }
    if (!nullToAbsent || preferredTime != null) {
      map['preferred_time'] = Variable<String>(preferredTime);
    }
    map['emoji'] = Variable<String>(emoji);
    if (!nullToAbsent || tinyVersion != null) {
      map['tiny_version'] = Variable<String>(tinyVersion);
    }
    map['enabled'] = Variable<bool>(enabled);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  RoutinesCompanion toCompanion(bool nullToAbsent) {
    return RoutinesCompanion(
      id: Value(id),
      name: Value(name),
      category: Value(category),
      frequencyType: Value(frequencyType),
      targetCount: Value(targetCount),
      windowDays: Value(windowDays),
      carryOver: Value(carryOver),
      minimumGapDays: minimumGapDays == null && nullToAbsent
          ? const Value.absent()
          : Value(minimumGapDays),
      priority: Value(priority),
      preferredTime: preferredTime == null && nullToAbsent
          ? const Value.absent()
          : Value(preferredTime),
      emoji: Value(emoji),
      tinyVersion: tinyVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(tinyVersion),
      enabled: Value(enabled),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory RoutineRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RoutineRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      category: serializer.fromJson<RoutineCategory>(json['category']),
      frequencyType: serializer.fromJson<FrequencyType>(json['frequencyType']),
      targetCount: serializer.fromJson<int>(json['targetCount']),
      windowDays: serializer.fromJson<int>(json['windowDays']),
      carryOver: serializer.fromJson<bool>(json['carryOver']),
      minimumGapDays: serializer.fromJson<int?>(json['minimumGapDays']),
      priority: serializer.fromJson<RoutinePriority>(json['priority']),
      preferredTime: serializer.fromJson<String?>(json['preferredTime']),
      emoji: serializer.fromJson<String>(json['emoji']),
      tinyVersion: serializer.fromJson<String?>(json['tinyVersion']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'category': serializer.toJson<RoutineCategory>(category),
      'frequencyType': serializer.toJson<FrequencyType>(frequencyType),
      'targetCount': serializer.toJson<int>(targetCount),
      'windowDays': serializer.toJson<int>(windowDays),
      'carryOver': serializer.toJson<bool>(carryOver),
      'minimumGapDays': serializer.toJson<int?>(minimumGapDays),
      'priority': serializer.toJson<RoutinePriority>(priority),
      'preferredTime': serializer.toJson<String?>(preferredTime),
      'emoji': serializer.toJson<String>(emoji),
      'tinyVersion': serializer.toJson<String?>(tinyVersion),
      'enabled': serializer.toJson<bool>(enabled),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  RoutineRow copyWith({
    String? id,
    String? name,
    RoutineCategory? category,
    FrequencyType? frequencyType,
    int? targetCount,
    int? windowDays,
    bool? carryOver,
    Value<int?> minimumGapDays = const Value.absent(),
    RoutinePriority? priority,
    Value<String?> preferredTime = const Value.absent(),
    String? emoji,
    Value<String?> tinyVersion = const Value.absent(),
    bool? enabled,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => RoutineRow(
    id: id ?? this.id,
    name: name ?? this.name,
    category: category ?? this.category,
    frequencyType: frequencyType ?? this.frequencyType,
    targetCount: targetCount ?? this.targetCount,
    windowDays: windowDays ?? this.windowDays,
    carryOver: carryOver ?? this.carryOver,
    minimumGapDays: minimumGapDays.present
        ? minimumGapDays.value
        : this.minimumGapDays,
    priority: priority ?? this.priority,
    preferredTime: preferredTime.present
        ? preferredTime.value
        : this.preferredTime,
    emoji: emoji ?? this.emoji,
    tinyVersion: tinyVersion.present ? tinyVersion.value : this.tinyVersion,
    enabled: enabled ?? this.enabled,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  RoutineRow copyWithCompanion(RoutinesCompanion data) {
    return RoutineRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      category: data.category.present ? data.category.value : this.category,
      frequencyType: data.frequencyType.present
          ? data.frequencyType.value
          : this.frequencyType,
      targetCount: data.targetCount.present
          ? data.targetCount.value
          : this.targetCount,
      windowDays: data.windowDays.present
          ? data.windowDays.value
          : this.windowDays,
      carryOver: data.carryOver.present ? data.carryOver.value : this.carryOver,
      minimumGapDays: data.minimumGapDays.present
          ? data.minimumGapDays.value
          : this.minimumGapDays,
      priority: data.priority.present ? data.priority.value : this.priority,
      preferredTime: data.preferredTime.present
          ? data.preferredTime.value
          : this.preferredTime,
      emoji: data.emoji.present ? data.emoji.value : this.emoji,
      tinyVersion: data.tinyVersion.present
          ? data.tinyVersion.value
          : this.tinyVersion,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RoutineRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('frequencyType: $frequencyType, ')
          ..write('targetCount: $targetCount, ')
          ..write('windowDays: $windowDays, ')
          ..write('carryOver: $carryOver, ')
          ..write('minimumGapDays: $minimumGapDays, ')
          ..write('priority: $priority, ')
          ..write('preferredTime: $preferredTime, ')
          ..write('emoji: $emoji, ')
          ..write('tinyVersion: $tinyVersion, ')
          ..write('enabled: $enabled, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    category,
    frequencyType,
    targetCount,
    windowDays,
    carryOver,
    minimumGapDays,
    priority,
    preferredTime,
    emoji,
    tinyVersion,
    enabled,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RoutineRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.category == this.category &&
          other.frequencyType == this.frequencyType &&
          other.targetCount == this.targetCount &&
          other.windowDays == this.windowDays &&
          other.carryOver == this.carryOver &&
          other.minimumGapDays == this.minimumGapDays &&
          other.priority == this.priority &&
          other.preferredTime == this.preferredTime &&
          other.emoji == this.emoji &&
          other.tinyVersion == this.tinyVersion &&
          other.enabled == this.enabled &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class RoutinesCompanion extends UpdateCompanion<RoutineRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<RoutineCategory> category;
  final Value<FrequencyType> frequencyType;
  final Value<int> targetCount;
  final Value<int> windowDays;
  final Value<bool> carryOver;
  final Value<int?> minimumGapDays;
  final Value<RoutinePriority> priority;
  final Value<String?> preferredTime;
  final Value<String> emoji;
  final Value<String?> tinyVersion;
  final Value<bool> enabled;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const RoutinesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.category = const Value.absent(),
    this.frequencyType = const Value.absent(),
    this.targetCount = const Value.absent(),
    this.windowDays = const Value.absent(),
    this.carryOver = const Value.absent(),
    this.minimumGapDays = const Value.absent(),
    this.priority = const Value.absent(),
    this.preferredTime = const Value.absent(),
    this.emoji = const Value.absent(),
    this.tinyVersion = const Value.absent(),
    this.enabled = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RoutinesCompanion.insert({
    required String id,
    required String name,
    required RoutineCategory category,
    required FrequencyType frequencyType,
    this.targetCount = const Value.absent(),
    this.windowDays = const Value.absent(),
    this.carryOver = const Value.absent(),
    this.minimumGapDays = const Value.absent(),
    required RoutinePriority priority,
    this.preferredTime = const Value.absent(),
    this.emoji = const Value.absent(),
    this.tinyVersion = const Value.absent(),
    this.enabled = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       category = Value(category),
       frequencyType = Value(frequencyType),
       priority = Value(priority),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<RoutineRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? category,
    Expression<String>? frequencyType,
    Expression<int>? targetCount,
    Expression<int>? windowDays,
    Expression<bool>? carryOver,
    Expression<int>? minimumGapDays,
    Expression<String>? priority,
    Expression<String>? preferredTime,
    Expression<String>? emoji,
    Expression<String>? tinyVersion,
    Expression<bool>? enabled,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (category != null) 'category': category,
      if (frequencyType != null) 'frequency_type': frequencyType,
      if (targetCount != null) 'target_count': targetCount,
      if (windowDays != null) 'window_days': windowDays,
      if (carryOver != null) 'carry_over': carryOver,
      if (minimumGapDays != null) 'minimum_gap_days': minimumGapDays,
      if (priority != null) 'priority': priority,
      if (preferredTime != null) 'preferred_time': preferredTime,
      if (emoji != null) 'emoji': emoji,
      if (tinyVersion != null) 'tiny_version': tinyVersion,
      if (enabled != null) 'enabled': enabled,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RoutinesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<RoutineCategory>? category,
    Value<FrequencyType>? frequencyType,
    Value<int>? targetCount,
    Value<int>? windowDays,
    Value<bool>? carryOver,
    Value<int?>? minimumGapDays,
    Value<RoutinePriority>? priority,
    Value<String?>? preferredTime,
    Value<String>? emoji,
    Value<String?>? tinyVersion,
    Value<bool>? enabled,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return RoutinesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      frequencyType: frequencyType ?? this.frequencyType,
      targetCount: targetCount ?? this.targetCount,
      windowDays: windowDays ?? this.windowDays,
      carryOver: carryOver ?? this.carryOver,
      minimumGapDays: minimumGapDays ?? this.minimumGapDays,
      priority: priority ?? this.priority,
      preferredTime: preferredTime ?? this.preferredTime,
      emoji: emoji ?? this.emoji,
      tinyVersion: tinyVersion ?? this.tinyVersion,
      enabled: enabled ?? this.enabled,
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
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(
        $RoutinesTable.$convertercategory.toSql(category.value),
      );
    }
    if (frequencyType.present) {
      map['frequency_type'] = Variable<String>(
        $RoutinesTable.$converterfrequencyType.toSql(frequencyType.value),
      );
    }
    if (targetCount.present) {
      map['target_count'] = Variable<int>(targetCount.value);
    }
    if (windowDays.present) {
      map['window_days'] = Variable<int>(windowDays.value);
    }
    if (carryOver.present) {
      map['carry_over'] = Variable<bool>(carryOver.value);
    }
    if (minimumGapDays.present) {
      map['minimum_gap_days'] = Variable<int>(minimumGapDays.value);
    }
    if (priority.present) {
      map['priority'] = Variable<String>(
        $RoutinesTable.$converterpriority.toSql(priority.value),
      );
    }
    if (preferredTime.present) {
      map['preferred_time'] = Variable<String>(preferredTime.value);
    }
    if (emoji.present) {
      map['emoji'] = Variable<String>(emoji.value);
    }
    if (tinyVersion.present) {
      map['tiny_version'] = Variable<String>(tinyVersion.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoutinesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('frequencyType: $frequencyType, ')
          ..write('targetCount: $targetCount, ')
          ..write('windowDays: $windowDays, ')
          ..write('carryOver: $carryOver, ')
          ..write('minimumGapDays: $minimumGapDays, ')
          ..write('priority: $priority, ')
          ..write('preferredTime: $preferredTime, ')
          ..write('emoji: $emoji, ')
          ..write('tinyVersion: $tinyVersion, ')
          ..write('enabled: $enabled, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CompletionsTable extends Completions
    with TableInfo<$CompletionsTable, CompletionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CompletionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _routineIdMeta = const VerificationMeta(
    'routineId',
  );
  @override
  late final GeneratedColumn<String> routineId = GeneratedColumn<String>(
    'routine_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES routines (id)',
    ),
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<CompletionType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<CompletionType>($CompletionsTable.$convertertype);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    routineId,
    completedAt,
    type,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'completions';
  @override
  VerificationContext validateIntegrity(
    Insertable<CompletionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('routine_id')) {
      context.handle(
        _routineIdMeta,
        routineId.isAcceptableOrUnknown(data['routine_id']!, _routineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routineIdMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_completedAtMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CompletionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CompletionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      routineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}routine_id'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      )!,
      type: $CompletionsTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $CompletionsTable createAlias(String alias) {
    return $CompletionsTable(attachedDatabase, alias);
  }

  static TypeConverter<CompletionType, String> $convertertype =
      const EnumConverter(CompletionType.values);
}

class CompletionRow extends DataClass implements Insertable<CompletionRow> {
  final String id;
  final String routineId;
  final DateTime completedAt;
  final CompletionType type;
  final String? notes;
  const CompletionRow({
    required this.id,
    required this.routineId,
    required this.completedAt,
    required this.type,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['routine_id'] = Variable<String>(routineId);
    map['completed_at'] = Variable<DateTime>(completedAt);
    {
      map['type'] = Variable<String>(
        $CompletionsTable.$convertertype.toSql(type),
      );
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  CompletionsCompanion toCompanion(bool nullToAbsent) {
    return CompletionsCompanion(
      id: Value(id),
      routineId: Value(routineId),
      completedAt: Value(completedAt),
      type: Value(type),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory CompletionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CompletionRow(
      id: serializer.fromJson<String>(json['id']),
      routineId: serializer.fromJson<String>(json['routineId']),
      completedAt: serializer.fromJson<DateTime>(json['completedAt']),
      type: serializer.fromJson<CompletionType>(json['type']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'routineId': serializer.toJson<String>(routineId),
      'completedAt': serializer.toJson<DateTime>(completedAt),
      'type': serializer.toJson<CompletionType>(type),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  CompletionRow copyWith({
    String? id,
    String? routineId,
    DateTime? completedAt,
    CompletionType? type,
    Value<String?> notes = const Value.absent(),
  }) => CompletionRow(
    id: id ?? this.id,
    routineId: routineId ?? this.routineId,
    completedAt: completedAt ?? this.completedAt,
    type: type ?? this.type,
    notes: notes.present ? notes.value : this.notes,
  );
  CompletionRow copyWithCompanion(CompletionsCompanion data) {
    return CompletionRow(
      id: data.id.present ? data.id.value : this.id,
      routineId: data.routineId.present ? data.routineId.value : this.routineId,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      type: data.type.present ? data.type.value : this.type,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CompletionRow(')
          ..write('id: $id, ')
          ..write('routineId: $routineId, ')
          ..write('completedAt: $completedAt, ')
          ..write('type: $type, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, routineId, completedAt, type, notes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CompletionRow &&
          other.id == this.id &&
          other.routineId == this.routineId &&
          other.completedAt == this.completedAt &&
          other.type == this.type &&
          other.notes == this.notes);
}

class CompletionsCompanion extends UpdateCompanion<CompletionRow> {
  final Value<String> id;
  final Value<String> routineId;
  final Value<DateTime> completedAt;
  final Value<CompletionType> type;
  final Value<String?> notes;
  final Value<int> rowid;
  const CompletionsCompanion({
    this.id = const Value.absent(),
    this.routineId = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.type = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CompletionsCompanion.insert({
    required String id,
    required String routineId,
    required DateTime completedAt,
    required CompletionType type,
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       routineId = Value(routineId),
       completedAt = Value(completedAt),
       type = Value(type);
  static Insertable<CompletionRow> custom({
    Expression<String>? id,
    Expression<String>? routineId,
    Expression<DateTime>? completedAt,
    Expression<String>? type,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (routineId != null) 'routine_id': routineId,
      if (completedAt != null) 'completed_at': completedAt,
      if (type != null) 'type': type,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CompletionsCompanion copyWith({
    Value<String>? id,
    Value<String>? routineId,
    Value<DateTime>? completedAt,
    Value<CompletionType>? type,
    Value<String?>? notes,
    Value<int>? rowid,
  }) {
    return CompletionsCompanion(
      id: id ?? this.id,
      routineId: routineId ?? this.routineId,
      completedAt: completedAt ?? this.completedAt,
      type: type ?? this.type,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (routineId.present) {
      map['routine_id'] = Variable<String>(routineId.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $CompletionsTable.$convertertype.toSql(type.value),
      );
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CompletionsCompanion(')
          ..write('id: $id, ')
          ..write('routineId: $routineId, ')
          ..write('completedAt: $completedAt, ')
          ..write('type: $type, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RoutineSkipsTable extends RoutineSkips
    with TableInfo<$RoutineSkipsTable, RoutineSkipRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoutineSkipsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _routineIdMeta = const VerificationMeta(
    'routineId',
  );
  @override
  late final GeneratedColumn<String> routineId = GeneratedColumn<String>(
    'routine_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES routines (id)',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, routineId, date, reason];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'routine_skips';
  @override
  VerificationContext validateIntegrity(
    Insertable<RoutineSkipRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('routine_id')) {
      context.handle(
        _routineIdMeta,
        routineId.isAcceptableOrUnknown(data['routine_id']!, _routineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routineIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RoutineSkipRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RoutineSkipRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      routineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}routine_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      ),
    );
  }

  @override
  $RoutineSkipsTable createAlias(String alias) {
    return $RoutineSkipsTable(attachedDatabase, alias);
  }
}

class RoutineSkipRow extends DataClass implements Insertable<RoutineSkipRow> {
  final String id;
  final String routineId;
  final DateTime date;
  final String? reason;
  const RoutineSkipRow({
    required this.id,
    required this.routineId,
    required this.date,
    this.reason,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['routine_id'] = Variable<String>(routineId);
    map['date'] = Variable<DateTime>(date);
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(reason);
    }
    return map;
  }

  RoutineSkipsCompanion toCompanion(bool nullToAbsent) {
    return RoutineSkipsCompanion(
      id: Value(id),
      routineId: Value(routineId),
      date: Value(date),
      reason: reason == null && nullToAbsent
          ? const Value.absent()
          : Value(reason),
    );
  }

  factory RoutineSkipRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RoutineSkipRow(
      id: serializer.fromJson<String>(json['id']),
      routineId: serializer.fromJson<String>(json['routineId']),
      date: serializer.fromJson<DateTime>(json['date']),
      reason: serializer.fromJson<String?>(json['reason']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'routineId': serializer.toJson<String>(routineId),
      'date': serializer.toJson<DateTime>(date),
      'reason': serializer.toJson<String?>(reason),
    };
  }

  RoutineSkipRow copyWith({
    String? id,
    String? routineId,
    DateTime? date,
    Value<String?> reason = const Value.absent(),
  }) => RoutineSkipRow(
    id: id ?? this.id,
    routineId: routineId ?? this.routineId,
    date: date ?? this.date,
    reason: reason.present ? reason.value : this.reason,
  );
  RoutineSkipRow copyWithCompanion(RoutineSkipsCompanion data) {
    return RoutineSkipRow(
      id: data.id.present ? data.id.value : this.id,
      routineId: data.routineId.present ? data.routineId.value : this.routineId,
      date: data.date.present ? data.date.value : this.date,
      reason: data.reason.present ? data.reason.value : this.reason,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RoutineSkipRow(')
          ..write('id: $id, ')
          ..write('routineId: $routineId, ')
          ..write('date: $date, ')
          ..write('reason: $reason')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, routineId, date, reason);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RoutineSkipRow &&
          other.id == this.id &&
          other.routineId == this.routineId &&
          other.date == this.date &&
          other.reason == this.reason);
}

class RoutineSkipsCompanion extends UpdateCompanion<RoutineSkipRow> {
  final Value<String> id;
  final Value<String> routineId;
  final Value<DateTime> date;
  final Value<String?> reason;
  final Value<int> rowid;
  const RoutineSkipsCompanion({
    this.id = const Value.absent(),
    this.routineId = const Value.absent(),
    this.date = const Value.absent(),
    this.reason = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RoutineSkipsCompanion.insert({
    required String id,
    required String routineId,
    required DateTime date,
    this.reason = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       routineId = Value(routineId),
       date = Value(date);
  static Insertable<RoutineSkipRow> custom({
    Expression<String>? id,
    Expression<String>? routineId,
    Expression<DateTime>? date,
    Expression<String>? reason,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (routineId != null) 'routine_id': routineId,
      if (date != null) 'date': date,
      if (reason != null) 'reason': reason,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RoutineSkipsCompanion copyWith({
    Value<String>? id,
    Value<String>? routineId,
    Value<DateTime>? date,
    Value<String?>? reason,
    Value<int>? rowid,
  }) {
    return RoutineSkipsCompanion(
      id: id ?? this.id,
      routineId: routineId ?? this.routineId,
      date: date ?? this.date,
      reason: reason ?? this.reason,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (routineId.present) {
      map['routine_id'] = Variable<String>(routineId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoutineSkipsCompanion(')
          ..write('id: $id, ')
          ..write('routineId: $routineId, ')
          ..write('date: $date, ')
          ..write('reason: $reason, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ScheduleOverridesTable extends ScheduleOverrides
    with TableInfo<$ScheduleOverridesTable, ScheduleOverrideRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScheduleOverridesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _routineIdMeta = const VerificationMeta(
    'routineId',
  );
  @override
  late final GeneratedColumn<String> routineId = GeneratedColumn<String>(
    'routine_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES routines (id)',
    ),
  );
  static const VerificationMeta _originalDateMeta = const VerificationMeta(
    'originalDate',
  );
  @override
  late final GeneratedColumn<DateTime> originalDate = GeneratedColumn<DateTime>(
    'original_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _newDateMeta = const VerificationMeta(
    'newDate',
  );
  @override
  late final GeneratedColumn<DateTime> newDate = GeneratedColumn<DateTime>(
    'new_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    routineId,
    originalDate,
    newDate,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'schedule_overrides';
  @override
  VerificationContext validateIntegrity(
    Insertable<ScheduleOverrideRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('routine_id')) {
      context.handle(
        _routineIdMeta,
        routineId.isAcceptableOrUnknown(data['routine_id']!, _routineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routineIdMeta);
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
    if (data.containsKey('new_date')) {
      context.handle(
        _newDateMeta,
        newDate.isAcceptableOrUnknown(data['new_date']!, _newDateMeta),
      );
    } else if (isInserting) {
      context.missing(_newDateMeta);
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
  ScheduleOverrideRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ScheduleOverrideRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      routineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}routine_id'],
      )!,
      originalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}original_date'],
      )!,
      newDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}new_date'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ScheduleOverridesTable createAlias(String alias) {
    return $ScheduleOverridesTable(attachedDatabase, alias);
  }
}

class ScheduleOverrideRow extends DataClass
    implements Insertable<ScheduleOverrideRow> {
  final String id;
  final String routineId;
  final DateTime originalDate;
  final DateTime newDate;
  final DateTime createdAt;
  const ScheduleOverrideRow({
    required this.id,
    required this.routineId,
    required this.originalDate,
    required this.newDate,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['routine_id'] = Variable<String>(routineId);
    map['original_date'] = Variable<DateTime>(originalDate);
    map['new_date'] = Variable<DateTime>(newDate);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ScheduleOverridesCompanion toCompanion(bool nullToAbsent) {
    return ScheduleOverridesCompanion(
      id: Value(id),
      routineId: Value(routineId),
      originalDate: Value(originalDate),
      newDate: Value(newDate),
      createdAt: Value(createdAt),
    );
  }

  factory ScheduleOverrideRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ScheduleOverrideRow(
      id: serializer.fromJson<String>(json['id']),
      routineId: serializer.fromJson<String>(json['routineId']),
      originalDate: serializer.fromJson<DateTime>(json['originalDate']),
      newDate: serializer.fromJson<DateTime>(json['newDate']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'routineId': serializer.toJson<String>(routineId),
      'originalDate': serializer.toJson<DateTime>(originalDate),
      'newDate': serializer.toJson<DateTime>(newDate),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ScheduleOverrideRow copyWith({
    String? id,
    String? routineId,
    DateTime? originalDate,
    DateTime? newDate,
    DateTime? createdAt,
  }) => ScheduleOverrideRow(
    id: id ?? this.id,
    routineId: routineId ?? this.routineId,
    originalDate: originalDate ?? this.originalDate,
    newDate: newDate ?? this.newDate,
    createdAt: createdAt ?? this.createdAt,
  );
  ScheduleOverrideRow copyWithCompanion(ScheduleOverridesCompanion data) {
    return ScheduleOverrideRow(
      id: data.id.present ? data.id.value : this.id,
      routineId: data.routineId.present ? data.routineId.value : this.routineId,
      originalDate: data.originalDate.present
          ? data.originalDate.value
          : this.originalDate,
      newDate: data.newDate.present ? data.newDate.value : this.newDate,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ScheduleOverrideRow(')
          ..write('id: $id, ')
          ..write('routineId: $routineId, ')
          ..write('originalDate: $originalDate, ')
          ..write('newDate: $newDate, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, routineId, originalDate, newDate, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ScheduleOverrideRow &&
          other.id == this.id &&
          other.routineId == this.routineId &&
          other.originalDate == this.originalDate &&
          other.newDate == this.newDate &&
          other.createdAt == this.createdAt);
}

class ScheduleOverridesCompanion extends UpdateCompanion<ScheduleOverrideRow> {
  final Value<String> id;
  final Value<String> routineId;
  final Value<DateTime> originalDate;
  final Value<DateTime> newDate;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ScheduleOverridesCompanion({
    this.id = const Value.absent(),
    this.routineId = const Value.absent(),
    this.originalDate = const Value.absent(),
    this.newDate = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ScheduleOverridesCompanion.insert({
    required String id,
    required String routineId,
    required DateTime originalDate,
    required DateTime newDate,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       routineId = Value(routineId),
       originalDate = Value(originalDate),
       newDate = Value(newDate),
       createdAt = Value(createdAt);
  static Insertable<ScheduleOverrideRow> custom({
    Expression<String>? id,
    Expression<String>? routineId,
    Expression<DateTime>? originalDate,
    Expression<DateTime>? newDate,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (routineId != null) 'routine_id': routineId,
      if (originalDate != null) 'original_date': originalDate,
      if (newDate != null) 'new_date': newDate,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ScheduleOverridesCompanion copyWith({
    Value<String>? id,
    Value<String>? routineId,
    Value<DateTime>? originalDate,
    Value<DateTime>? newDate,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return ScheduleOverridesCompanion(
      id: id ?? this.id,
      routineId: routineId ?? this.routineId,
      originalDate: originalDate ?? this.originalDate,
      newDate: newDate ?? this.newDate,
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
    if (routineId.present) {
      map['routine_id'] = Variable<String>(routineId.value);
    }
    if (originalDate.present) {
      map['original_date'] = Variable<DateTime>(originalDate.value);
    }
    if (newDate.present) {
      map['new_date'] = Variable<DateTime>(newDate.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScheduleOverridesCompanion(')
          ..write('id: $id, ')
          ..write('routineId: $routineId, ')
          ..write('originalDate: $originalDate, ')
          ..write('newDate: $newDate, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RoutineDependenciesTable extends RoutineDependencies
    with TableInfo<$RoutineDependenciesTable, RoutineDependencyRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoutineDependenciesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _parentRoutineIdMeta = const VerificationMeta(
    'parentRoutineId',
  );
  @override
  late final GeneratedColumn<String> parentRoutineId = GeneratedColumn<String>(
    'parent_routine_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES routines (id)',
    ),
  );
  static const VerificationMeta _childRoutineIdMeta = const VerificationMeta(
    'childRoutineId',
  );
  @override
  late final GeneratedColumn<String> childRoutineId = GeneratedColumn<String>(
    'child_routine_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES routines (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DependencyType, String>
  dependencyType =
      GeneratedColumn<String>(
        'dependency_type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DependencyType>(
        $RoutineDependenciesTable.$converterdependencyType,
      );
  static const VerificationMeta _triggerMeta = const VerificationMeta(
    'trigger',
  );
  @override
  late final GeneratedColumn<String> trigger = GeneratedColumn<String>(
    'trigger',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _requirementMeta = const VerificationMeta(
    'requirement',
  );
  @override
  late final GeneratedColumn<String> requirement = GeneratedColumn<String>(
    'requirement',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    parentRoutineId,
    childRoutineId,
    dependencyType,
    trigger,
    requirement,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'routine_dependencies';
  @override
  VerificationContext validateIntegrity(
    Insertable<RoutineDependencyRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('parent_routine_id')) {
      context.handle(
        _parentRoutineIdMeta,
        parentRoutineId.isAcceptableOrUnknown(
          data['parent_routine_id']!,
          _parentRoutineIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_parentRoutineIdMeta);
    }
    if (data.containsKey('child_routine_id')) {
      context.handle(
        _childRoutineIdMeta,
        childRoutineId.isAcceptableOrUnknown(
          data['child_routine_id']!,
          _childRoutineIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_childRoutineIdMeta);
    }
    if (data.containsKey('trigger')) {
      context.handle(
        _triggerMeta,
        trigger.isAcceptableOrUnknown(data['trigger']!, _triggerMeta),
      );
    } else if (isInserting) {
      context.missing(_triggerMeta);
    }
    if (data.containsKey('requirement')) {
      context.handle(
        _requirementMeta,
        requirement.isAcceptableOrUnknown(
          data['requirement']!,
          _requirementMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_requirementMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RoutineDependencyRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RoutineDependencyRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      parentRoutineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_routine_id'],
      )!,
      childRoutineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}child_routine_id'],
      )!,
      dependencyType: $RoutineDependenciesTable.$converterdependencyType
          .fromSql(
            attachedDatabase.typeMapping.read(
              DriftSqlType.string,
              data['${effectivePrefix}dependency_type'],
            )!,
          ),
      trigger: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trigger'],
      )!,
      requirement: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}requirement'],
      )!,
    );
  }

  @override
  $RoutineDependenciesTable createAlias(String alias) {
    return $RoutineDependenciesTable(attachedDatabase, alias);
  }

  static TypeConverter<DependencyType, String> $converterdependencyType =
      const EnumConverter(DependencyType.values);
}

class RoutineDependencyRow extends DataClass
    implements Insertable<RoutineDependencyRow> {
  final String id;
  final String parentRoutineId;
  final String childRoutineId;
  final DependencyType dependencyType;
  final String trigger;
  final String requirement;
  const RoutineDependencyRow({
    required this.id,
    required this.parentRoutineId,
    required this.childRoutineId,
    required this.dependencyType,
    required this.trigger,
    required this.requirement,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['parent_routine_id'] = Variable<String>(parentRoutineId);
    map['child_routine_id'] = Variable<String>(childRoutineId);
    {
      map['dependency_type'] = Variable<String>(
        $RoutineDependenciesTable.$converterdependencyType.toSql(
          dependencyType,
        ),
      );
    }
    map['trigger'] = Variable<String>(trigger);
    map['requirement'] = Variable<String>(requirement);
    return map;
  }

  RoutineDependenciesCompanion toCompanion(bool nullToAbsent) {
    return RoutineDependenciesCompanion(
      id: Value(id),
      parentRoutineId: Value(parentRoutineId),
      childRoutineId: Value(childRoutineId),
      dependencyType: Value(dependencyType),
      trigger: Value(trigger),
      requirement: Value(requirement),
    );
  }

  factory RoutineDependencyRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RoutineDependencyRow(
      id: serializer.fromJson<String>(json['id']),
      parentRoutineId: serializer.fromJson<String>(json['parentRoutineId']),
      childRoutineId: serializer.fromJson<String>(json['childRoutineId']),
      dependencyType: serializer.fromJson<DependencyType>(
        json['dependencyType'],
      ),
      trigger: serializer.fromJson<String>(json['trigger']),
      requirement: serializer.fromJson<String>(json['requirement']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'parentRoutineId': serializer.toJson<String>(parentRoutineId),
      'childRoutineId': serializer.toJson<String>(childRoutineId),
      'dependencyType': serializer.toJson<DependencyType>(dependencyType),
      'trigger': serializer.toJson<String>(trigger),
      'requirement': serializer.toJson<String>(requirement),
    };
  }

  RoutineDependencyRow copyWith({
    String? id,
    String? parentRoutineId,
    String? childRoutineId,
    DependencyType? dependencyType,
    String? trigger,
    String? requirement,
  }) => RoutineDependencyRow(
    id: id ?? this.id,
    parentRoutineId: parentRoutineId ?? this.parentRoutineId,
    childRoutineId: childRoutineId ?? this.childRoutineId,
    dependencyType: dependencyType ?? this.dependencyType,
    trigger: trigger ?? this.trigger,
    requirement: requirement ?? this.requirement,
  );
  RoutineDependencyRow copyWithCompanion(RoutineDependenciesCompanion data) {
    return RoutineDependencyRow(
      id: data.id.present ? data.id.value : this.id,
      parentRoutineId: data.parentRoutineId.present
          ? data.parentRoutineId.value
          : this.parentRoutineId,
      childRoutineId: data.childRoutineId.present
          ? data.childRoutineId.value
          : this.childRoutineId,
      dependencyType: data.dependencyType.present
          ? data.dependencyType.value
          : this.dependencyType,
      trigger: data.trigger.present ? data.trigger.value : this.trigger,
      requirement: data.requirement.present
          ? data.requirement.value
          : this.requirement,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RoutineDependencyRow(')
          ..write('id: $id, ')
          ..write('parentRoutineId: $parentRoutineId, ')
          ..write('childRoutineId: $childRoutineId, ')
          ..write('dependencyType: $dependencyType, ')
          ..write('trigger: $trigger, ')
          ..write('requirement: $requirement')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    parentRoutineId,
    childRoutineId,
    dependencyType,
    trigger,
    requirement,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RoutineDependencyRow &&
          other.id == this.id &&
          other.parentRoutineId == this.parentRoutineId &&
          other.childRoutineId == this.childRoutineId &&
          other.dependencyType == this.dependencyType &&
          other.trigger == this.trigger &&
          other.requirement == this.requirement);
}

class RoutineDependenciesCompanion
    extends UpdateCompanion<RoutineDependencyRow> {
  final Value<String> id;
  final Value<String> parentRoutineId;
  final Value<String> childRoutineId;
  final Value<DependencyType> dependencyType;
  final Value<String> trigger;
  final Value<String> requirement;
  final Value<int> rowid;
  const RoutineDependenciesCompanion({
    this.id = const Value.absent(),
    this.parentRoutineId = const Value.absent(),
    this.childRoutineId = const Value.absent(),
    this.dependencyType = const Value.absent(),
    this.trigger = const Value.absent(),
    this.requirement = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RoutineDependenciesCompanion.insert({
    required String id,
    required String parentRoutineId,
    required String childRoutineId,
    required DependencyType dependencyType,
    required String trigger,
    required String requirement,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       parentRoutineId = Value(parentRoutineId),
       childRoutineId = Value(childRoutineId),
       dependencyType = Value(dependencyType),
       trigger = Value(trigger),
       requirement = Value(requirement);
  static Insertable<RoutineDependencyRow> custom({
    Expression<String>? id,
    Expression<String>? parentRoutineId,
    Expression<String>? childRoutineId,
    Expression<String>? dependencyType,
    Expression<String>? trigger,
    Expression<String>? requirement,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (parentRoutineId != null) 'parent_routine_id': parentRoutineId,
      if (childRoutineId != null) 'child_routine_id': childRoutineId,
      if (dependencyType != null) 'dependency_type': dependencyType,
      if (trigger != null) 'trigger': trigger,
      if (requirement != null) 'requirement': requirement,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RoutineDependenciesCompanion copyWith({
    Value<String>? id,
    Value<String>? parentRoutineId,
    Value<String>? childRoutineId,
    Value<DependencyType>? dependencyType,
    Value<String>? trigger,
    Value<String>? requirement,
    Value<int>? rowid,
  }) {
    return RoutineDependenciesCompanion(
      id: id ?? this.id,
      parentRoutineId: parentRoutineId ?? this.parentRoutineId,
      childRoutineId: childRoutineId ?? this.childRoutineId,
      dependencyType: dependencyType ?? this.dependencyType,
      trigger: trigger ?? this.trigger,
      requirement: requirement ?? this.requirement,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (parentRoutineId.present) {
      map['parent_routine_id'] = Variable<String>(parentRoutineId.value);
    }
    if (childRoutineId.present) {
      map['child_routine_id'] = Variable<String>(childRoutineId.value);
    }
    if (dependencyType.present) {
      map['dependency_type'] = Variable<String>(
        $RoutineDependenciesTable.$converterdependencyType.toSql(
          dependencyType.value,
        ),
      );
    }
    if (trigger.present) {
      map['trigger'] = Variable<String>(trigger.value);
    }
    if (requirement.present) {
      map['requirement'] = Variable<String>(requirement.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoutineDependenciesCompanion(')
          ..write('id: $id, ')
          ..write('parentRoutineId: $parentRoutineId, ')
          ..write('childRoutineId: $childRoutineId, ')
          ..write('dependencyType: $dependencyType, ')
          ..write('trigger: $trigger, ')
          ..write('requirement: $requirement, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PeriodEntriesTable extends PeriodEntries
    with TableInfo<$PeriodEntriesTable, PeriodEntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PeriodEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<DateTime> startDate = GeneratedColumn<DateTime>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  @override
  late final GeneratedColumn<DateTime> endDate = GeneratedColumn<DateTime>(
    'end_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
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
  @override
  List<GeneratedColumn> get $columns => [id, startDate, endDate, notes];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'period_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<PeriodEntryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PeriodEntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PeriodEntryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_date'],
      )!,
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}end_date'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $PeriodEntriesTable createAlias(String alias) {
    return $PeriodEntriesTable(attachedDatabase, alias);
  }
}

class PeriodEntryRow extends DataClass implements Insertable<PeriodEntryRow> {
  final String id;
  final DateTime startDate;
  final DateTime? endDate;
  final String? notes;
  const PeriodEntryRow({
    required this.id,
    required this.startDate,
    this.endDate,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['start_date'] = Variable<DateTime>(startDate);
    if (!nullToAbsent || endDate != null) {
      map['end_date'] = Variable<DateTime>(endDate);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  PeriodEntriesCompanion toCompanion(bool nullToAbsent) {
    return PeriodEntriesCompanion(
      id: Value(id),
      startDate: Value(startDate),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory PeriodEntryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PeriodEntryRow(
      id: serializer.fromJson<String>(json['id']),
      startDate: serializer.fromJson<DateTime>(json['startDate']),
      endDate: serializer.fromJson<DateTime?>(json['endDate']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'startDate': serializer.toJson<DateTime>(startDate),
      'endDate': serializer.toJson<DateTime?>(endDate),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  PeriodEntryRow copyWith({
    String? id,
    DateTime? startDate,
    Value<DateTime?> endDate = const Value.absent(),
    Value<String?> notes = const Value.absent(),
  }) => PeriodEntryRow(
    id: id ?? this.id,
    startDate: startDate ?? this.startDate,
    endDate: endDate.present ? endDate.value : this.endDate,
    notes: notes.present ? notes.value : this.notes,
  );
  PeriodEntryRow copyWithCompanion(PeriodEntriesCompanion data) {
    return PeriodEntryRow(
      id: data.id.present ? data.id.value : this.id,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PeriodEntryRow(')
          ..write('id: $id, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, startDate, endDate, notes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PeriodEntryRow &&
          other.id == this.id &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.notes == this.notes);
}

class PeriodEntriesCompanion extends UpdateCompanion<PeriodEntryRow> {
  final Value<String> id;
  final Value<DateTime> startDate;
  final Value<DateTime?> endDate;
  final Value<String?> notes;
  final Value<int> rowid;
  const PeriodEntriesCompanion({
    this.id = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PeriodEntriesCompanion.insert({
    required String id,
    required DateTime startDate,
    this.endDate = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       startDate = Value(startDate);
  static Insertable<PeriodEntryRow> custom({
    Expression<String>? id,
    Expression<DateTime>? startDate,
    Expression<DateTime>? endDate,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PeriodEntriesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? startDate,
    Value<DateTime?>? endDate,
    Value<String?>? notes,
    Value<int>? rowid,
  }) {
    return PeriodEntriesCompanion(
      id: id ?? this.id,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<DateTime>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<DateTime>(endDate.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PeriodEntriesCompanion(')
          ..write('id: $id, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $RoutinesTable routines = $RoutinesTable(this);
  late final $CompletionsTable completions = $CompletionsTable(this);
  late final $RoutineSkipsTable routineSkips = $RoutineSkipsTable(this);
  late final $ScheduleOverridesTable scheduleOverrides =
      $ScheduleOverridesTable(this);
  late final $RoutineDependenciesTable routineDependencies =
      $RoutineDependenciesTable(this);
  late final $PeriodEntriesTable periodEntries = $PeriodEntriesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    routines,
    completions,
    routineSkips,
    scheduleOverrides,
    routineDependencies,
    periodEntries,
  ];
}

typedef $$RoutinesTableCreateCompanionBuilder =
    RoutinesCompanion Function({
      required String id,
      required String name,
      required RoutineCategory category,
      required FrequencyType frequencyType,
      Value<int> targetCount,
      Value<int> windowDays,
      Value<bool> carryOver,
      Value<int?> minimumGapDays,
      required RoutinePriority priority,
      Value<String?> preferredTime,
      Value<String> emoji,
      Value<String?> tinyVersion,
      Value<bool> enabled,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$RoutinesTableUpdateCompanionBuilder =
    RoutinesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<RoutineCategory> category,
      Value<FrequencyType> frequencyType,
      Value<int> targetCount,
      Value<int> windowDays,
      Value<bool> carryOver,
      Value<int?> minimumGapDays,
      Value<RoutinePriority> priority,
      Value<String?> preferredTime,
      Value<String> emoji,
      Value<String?> tinyVersion,
      Value<bool> enabled,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$RoutinesTableReferences
    extends BaseReferences<_$AppDatabase, $RoutinesTable, RoutineRow> {
  $$RoutinesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$CompletionsTable, List<CompletionRow>>
  _completionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.completions,
    aliasName: 'routines__id__completions__routine_id',
  );

  $$CompletionsTableProcessedTableManager get completionsRefs {
    final manager = $$CompletionsTableTableManager(
      $_db,
      $_db.completions,
    ).filter((f) => f.routineId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_completionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RoutineSkipsTable, List<RoutineSkipRow>>
  _routineSkipsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.routineSkips,
    aliasName: 'routines__id__routine_skips__routine_id',
  );

  $$RoutineSkipsTableProcessedTableManager get routineSkipsRefs {
    final manager = $$RoutineSkipsTableTableManager(
      $_db,
      $_db.routineSkips,
    ).filter((f) => f.routineId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_routineSkipsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ScheduleOverridesTable, List<ScheduleOverrideRow>>
  _scheduleOverridesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.scheduleOverrides,
        aliasName: 'routines__id__schedule_overrides__routine_id',
      );

  $$ScheduleOverridesTableProcessedTableManager get scheduleOverridesRefs {
    final manager = $$ScheduleOverridesTableTableManager(
      $_db,
      $_db.scheduleOverrides,
    ).filter((f) => f.routineId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _scheduleOverridesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RoutinesTableFilterComposer
    extends Composer<_$AppDatabase, $RoutinesTable> {
  $$RoutinesTableFilterComposer({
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

  ColumnWithTypeConverterFilters<RoutineCategory, RoutineCategory, String>
  get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<FrequencyType, FrequencyType, String>
  get frequencyType => $composableBuilder(
    column: $table.frequencyType,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get targetCount => $composableBuilder(
    column: $table.targetCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get windowDays => $composableBuilder(
    column: $table.windowDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get carryOver => $composableBuilder(
    column: $table.carryOver,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minimumGapDays => $composableBuilder(
    column: $table.minimumGapDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<RoutinePriority, RoutinePriority, String>
  get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get preferredTime => $composableBuilder(
    column: $table.preferredTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get emoji => $composableBuilder(
    column: $table.emoji,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tinyVersion => $composableBuilder(
    column: $table.tinyVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> completionsRefs(
    Expression<bool> Function($$CompletionsTableFilterComposer f) f,
  ) {
    final $$CompletionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.completions,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CompletionsTableFilterComposer(
            $db: $db,
            $table: $db.completions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> routineSkipsRefs(
    Expression<bool> Function($$RoutineSkipsTableFilterComposer f) f,
  ) {
    final $$RoutineSkipsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.routineSkips,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutineSkipsTableFilterComposer(
            $db: $db,
            $table: $db.routineSkips,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> scheduleOverridesRefs(
    Expression<bool> Function($$ScheduleOverridesTableFilterComposer f) f,
  ) {
    final $$ScheduleOverridesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.scheduleOverrides,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ScheduleOverridesTableFilterComposer(
            $db: $db,
            $table: $db.scheduleOverrides,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RoutinesTableOrderingComposer
    extends Composer<_$AppDatabase, $RoutinesTable> {
  $$RoutinesTableOrderingComposer({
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

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get frequencyType => $composableBuilder(
    column: $table.frequencyType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetCount => $composableBuilder(
    column: $table.targetCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get windowDays => $composableBuilder(
    column: $table.windowDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get carryOver => $composableBuilder(
    column: $table.carryOver,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minimumGapDays => $composableBuilder(
    column: $table.minimumGapDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get preferredTime => $composableBuilder(
    column: $table.preferredTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get emoji => $composableBuilder(
    column: $table.emoji,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tinyVersion => $composableBuilder(
    column: $table.tinyVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RoutinesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RoutinesTable> {
  $$RoutinesTableAnnotationComposer({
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

  GeneratedColumnWithTypeConverter<RoutineCategory, String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumnWithTypeConverter<FrequencyType, String> get frequencyType =>
      $composableBuilder(
        column: $table.frequencyType,
        builder: (column) => column,
      );

  GeneratedColumn<int> get targetCount => $composableBuilder(
    column: $table.targetCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get windowDays => $composableBuilder(
    column: $table.windowDays,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get carryOver =>
      $composableBuilder(column: $table.carryOver, builder: (column) => column);

  GeneratedColumn<int> get minimumGapDays => $composableBuilder(
    column: $table.minimumGapDays,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<RoutinePriority, String> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<String> get preferredTime => $composableBuilder(
    column: $table.preferredTime,
    builder: (column) => column,
  );

  GeneratedColumn<String> get emoji =>
      $composableBuilder(column: $table.emoji, builder: (column) => column);

  GeneratedColumn<String> get tinyVersion => $composableBuilder(
    column: $table.tinyVersion,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> completionsRefs<T extends Object>(
    Expression<T> Function($$CompletionsTableAnnotationComposer a) f,
  ) {
    final $$CompletionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.completions,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CompletionsTableAnnotationComposer(
            $db: $db,
            $table: $db.completions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> routineSkipsRefs<T extends Object>(
    Expression<T> Function($$RoutineSkipsTableAnnotationComposer a) f,
  ) {
    final $$RoutineSkipsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.routineSkips,
      getReferencedColumn: (t) => t.routineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutineSkipsTableAnnotationComposer(
            $db: $db,
            $table: $db.routineSkips,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> scheduleOverridesRefs<T extends Object>(
    Expression<T> Function($$ScheduleOverridesTableAnnotationComposer a) f,
  ) {
    final $$ScheduleOverridesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.scheduleOverrides,
          getReferencedColumn: (t) => t.routineId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ScheduleOverridesTableAnnotationComposer(
                $db: $db,
                $table: $db.scheduleOverrides,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$RoutinesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RoutinesTable,
          RoutineRow,
          $$RoutinesTableFilterComposer,
          $$RoutinesTableOrderingComposer,
          $$RoutinesTableAnnotationComposer,
          $$RoutinesTableCreateCompanionBuilder,
          $$RoutinesTableUpdateCompanionBuilder,
          (RoutineRow, $$RoutinesTableReferences),
          RoutineRow,
          PrefetchHooks Function({
            bool completionsRefs,
            bool routineSkipsRefs,
            bool scheduleOverridesRefs,
          })
        > {
  $$RoutinesTableTableManager(_$AppDatabase db, $RoutinesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RoutinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RoutinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RoutinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<RoutineCategory> category = const Value.absent(),
                Value<FrequencyType> frequencyType = const Value.absent(),
                Value<int> targetCount = const Value.absent(),
                Value<int> windowDays = const Value.absent(),
                Value<bool> carryOver = const Value.absent(),
                Value<int?> minimumGapDays = const Value.absent(),
                Value<RoutinePriority> priority = const Value.absent(),
                Value<String?> preferredTime = const Value.absent(),
                Value<String> emoji = const Value.absent(),
                Value<String?> tinyVersion = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoutinesCompanion(
                id: id,
                name: name,
                category: category,
                frequencyType: frequencyType,
                targetCount: targetCount,
                windowDays: windowDays,
                carryOver: carryOver,
                minimumGapDays: minimumGapDays,
                priority: priority,
                preferredTime: preferredTime,
                emoji: emoji,
                tinyVersion: tinyVersion,
                enabled: enabled,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required RoutineCategory category,
                required FrequencyType frequencyType,
                Value<int> targetCount = const Value.absent(),
                Value<int> windowDays = const Value.absent(),
                Value<bool> carryOver = const Value.absent(),
                Value<int?> minimumGapDays = const Value.absent(),
                required RoutinePriority priority,
                Value<String?> preferredTime = const Value.absent(),
                Value<String> emoji = const Value.absent(),
                Value<String?> tinyVersion = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => RoutinesCompanion.insert(
                id: id,
                name: name,
                category: category,
                frequencyType: frequencyType,
                targetCount: targetCount,
                windowDays: windowDays,
                carryOver: carryOver,
                minimumGapDays: minimumGapDays,
                priority: priority,
                preferredTime: preferredTime,
                emoji: emoji,
                tinyVersion: tinyVersion,
                enabled: enabled,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$RoutinesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                completionsRefs = false,
                routineSkipsRefs = false,
                scheduleOverridesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (completionsRefs) db.completions,
                    if (routineSkipsRefs) db.routineSkips,
                    if (scheduleOverridesRefs) db.scheduleOverrides,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (completionsRefs)
                        await $_getPrefetchedData<
                          RoutineRow,
                          $RoutinesTable,
                          CompletionRow
                        >(
                          currentTable: table,
                          referencedTable: $$RoutinesTableReferences
                              ._completionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RoutinesTableReferences(
                                db,
                                table,
                                p0,
                              ).completionsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.routineId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (routineSkipsRefs)
                        await $_getPrefetchedData<
                          RoutineRow,
                          $RoutinesTable,
                          RoutineSkipRow
                        >(
                          currentTable: table,
                          referencedTable: $$RoutinesTableReferences
                              ._routineSkipsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RoutinesTableReferences(
                                db,
                                table,
                                p0,
                              ).routineSkipsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.routineId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (scheduleOverridesRefs)
                        await $_getPrefetchedData<
                          RoutineRow,
                          $RoutinesTable,
                          ScheduleOverrideRow
                        >(
                          currentTable: table,
                          referencedTable: $$RoutinesTableReferences
                              ._scheduleOverridesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RoutinesTableReferences(
                                db,
                                table,
                                p0,
                              ).scheduleOverridesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.routineId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$RoutinesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RoutinesTable,
      RoutineRow,
      $$RoutinesTableFilterComposer,
      $$RoutinesTableOrderingComposer,
      $$RoutinesTableAnnotationComposer,
      $$RoutinesTableCreateCompanionBuilder,
      $$RoutinesTableUpdateCompanionBuilder,
      (RoutineRow, $$RoutinesTableReferences),
      RoutineRow,
      PrefetchHooks Function({
        bool completionsRefs,
        bool routineSkipsRefs,
        bool scheduleOverridesRefs,
      })
    >;
typedef $$CompletionsTableCreateCompanionBuilder =
    CompletionsCompanion Function({
      required String id,
      required String routineId,
      required DateTime completedAt,
      required CompletionType type,
      Value<String?> notes,
      Value<int> rowid,
    });
typedef $$CompletionsTableUpdateCompanionBuilder =
    CompletionsCompanion Function({
      Value<String> id,
      Value<String> routineId,
      Value<DateTime> completedAt,
      Value<CompletionType> type,
      Value<String?> notes,
      Value<int> rowid,
    });

final class $$CompletionsTableReferences
    extends BaseReferences<_$AppDatabase, $CompletionsTable, CompletionRow> {
  $$CompletionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RoutinesTable _routineIdTable(_$AppDatabase db) =>
      db.routines.createAlias('completions__routine_id__routines__id');

  $$RoutinesTableProcessedTableManager get routineId {
    final $_column = $_itemColumn<String>('routine_id')!;

    final manager = $$RoutinesTableTableManager(
      $_db,
      $_db.routines,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_routineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CompletionsTableFilterComposer
    extends Composer<_$AppDatabase, $CompletionsTable> {
  $$CompletionsTableFilterComposer({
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

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<CompletionType, CompletionType, String>
  get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  $$RoutinesTableFilterComposer get routineId {
    final $$RoutinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableFilterComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CompletionsTableOrderingComposer
    extends Composer<_$AppDatabase, $CompletionsTable> {
  $$CompletionsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  $$RoutinesTableOrderingComposer get routineId {
    final $$RoutinesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableOrderingComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CompletionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CompletionsTable> {
  $$CompletionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<CompletionType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  $$RoutinesTableAnnotationComposer get routineId {
    final $$RoutinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableAnnotationComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CompletionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CompletionsTable,
          CompletionRow,
          $$CompletionsTableFilterComposer,
          $$CompletionsTableOrderingComposer,
          $$CompletionsTableAnnotationComposer,
          $$CompletionsTableCreateCompanionBuilder,
          $$CompletionsTableUpdateCompanionBuilder,
          (CompletionRow, $$CompletionsTableReferences),
          CompletionRow,
          PrefetchHooks Function({bool routineId})
        > {
  $$CompletionsTableTableManager(_$AppDatabase db, $CompletionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CompletionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CompletionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CompletionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> routineId = const Value.absent(),
                Value<DateTime> completedAt = const Value.absent(),
                Value<CompletionType> type = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CompletionsCompanion(
                id: id,
                routineId: routineId,
                completedAt: completedAt,
                type: type,
                notes: notes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String routineId,
                required DateTime completedAt,
                required CompletionType type,
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CompletionsCompanion.insert(
                id: id,
                routineId: routineId,
                completedAt: completedAt,
                type: type,
                notes: notes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$CompletionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({routineId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (routineId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.routineId,
                                referencedTable: $$CompletionsTableReferences
                                    ._routineIdTable(db),
                                referencedColumn: $$CompletionsTableReferences
                                    ._routineIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$CompletionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CompletionsTable,
      CompletionRow,
      $$CompletionsTableFilterComposer,
      $$CompletionsTableOrderingComposer,
      $$CompletionsTableAnnotationComposer,
      $$CompletionsTableCreateCompanionBuilder,
      $$CompletionsTableUpdateCompanionBuilder,
      (CompletionRow, $$CompletionsTableReferences),
      CompletionRow,
      PrefetchHooks Function({bool routineId})
    >;
typedef $$RoutineSkipsTableCreateCompanionBuilder =
    RoutineSkipsCompanion Function({
      required String id,
      required String routineId,
      required DateTime date,
      Value<String?> reason,
      Value<int> rowid,
    });
typedef $$RoutineSkipsTableUpdateCompanionBuilder =
    RoutineSkipsCompanion Function({
      Value<String> id,
      Value<String> routineId,
      Value<DateTime> date,
      Value<String?> reason,
      Value<int> rowid,
    });

final class $$RoutineSkipsTableReferences
    extends BaseReferences<_$AppDatabase, $RoutineSkipsTable, RoutineSkipRow> {
  $$RoutineSkipsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RoutinesTable _routineIdTable(_$AppDatabase db) =>
      db.routines.createAlias('routine_skips__routine_id__routines__id');

  $$RoutinesTableProcessedTableManager get routineId {
    final $_column = $_itemColumn<String>('routine_id')!;

    final manager = $$RoutinesTableTableManager(
      $_db,
      $_db.routines,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_routineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RoutineSkipsTableFilterComposer
    extends Composer<_$AppDatabase, $RoutineSkipsTable> {
  $$RoutineSkipsTableFilterComposer({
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

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  $$RoutinesTableFilterComposer get routineId {
    final $$RoutinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableFilterComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RoutineSkipsTableOrderingComposer
    extends Composer<_$AppDatabase, $RoutineSkipsTable> {
  $$RoutineSkipsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  $$RoutinesTableOrderingComposer get routineId {
    final $$RoutinesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableOrderingComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RoutineSkipsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RoutineSkipsTable> {
  $$RoutineSkipsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  $$RoutinesTableAnnotationComposer get routineId {
    final $$RoutinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableAnnotationComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RoutineSkipsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RoutineSkipsTable,
          RoutineSkipRow,
          $$RoutineSkipsTableFilterComposer,
          $$RoutineSkipsTableOrderingComposer,
          $$RoutineSkipsTableAnnotationComposer,
          $$RoutineSkipsTableCreateCompanionBuilder,
          $$RoutineSkipsTableUpdateCompanionBuilder,
          (RoutineSkipRow, $$RoutineSkipsTableReferences),
          RoutineSkipRow,
          PrefetchHooks Function({bool routineId})
        > {
  $$RoutineSkipsTableTableManager(_$AppDatabase db, $RoutineSkipsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RoutineSkipsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RoutineSkipsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RoutineSkipsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> routineId = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoutineSkipsCompanion(
                id: id,
                routineId: routineId,
                date: date,
                reason: reason,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String routineId,
                required DateTime date,
                Value<String?> reason = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoutineSkipsCompanion.insert(
                id: id,
                routineId: routineId,
                date: date,
                reason: reason,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$RoutineSkipsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({routineId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (routineId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.routineId,
                                referencedTable: $$RoutineSkipsTableReferences
                                    ._routineIdTable(db),
                                referencedColumn: $$RoutineSkipsTableReferences
                                    ._routineIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$RoutineSkipsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RoutineSkipsTable,
      RoutineSkipRow,
      $$RoutineSkipsTableFilterComposer,
      $$RoutineSkipsTableOrderingComposer,
      $$RoutineSkipsTableAnnotationComposer,
      $$RoutineSkipsTableCreateCompanionBuilder,
      $$RoutineSkipsTableUpdateCompanionBuilder,
      (RoutineSkipRow, $$RoutineSkipsTableReferences),
      RoutineSkipRow,
      PrefetchHooks Function({bool routineId})
    >;
typedef $$ScheduleOverridesTableCreateCompanionBuilder =
    ScheduleOverridesCompanion Function({
      required String id,
      required String routineId,
      required DateTime originalDate,
      required DateTime newDate,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$ScheduleOverridesTableUpdateCompanionBuilder =
    ScheduleOverridesCompanion Function({
      Value<String> id,
      Value<String> routineId,
      Value<DateTime> originalDate,
      Value<DateTime> newDate,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$ScheduleOverridesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ScheduleOverridesTable,
          ScheduleOverrideRow
        > {
  $$ScheduleOverridesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $RoutinesTable _routineIdTable(_$AppDatabase db) =>
      db.routines.createAlias('schedule_overrides__routine_id__routines__id');

  $$RoutinesTableProcessedTableManager get routineId {
    final $_column = $_itemColumn<String>('routine_id')!;

    final manager = $$RoutinesTableTableManager(
      $_db,
      $_db.routines,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_routineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ScheduleOverridesTableFilterComposer
    extends Composer<_$AppDatabase, $ScheduleOverridesTable> {
  $$ScheduleOverridesTableFilterComposer({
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

  ColumnFilters<DateTime> get originalDate => $composableBuilder(
    column: $table.originalDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get newDate => $composableBuilder(
    column: $table.newDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$RoutinesTableFilterComposer get routineId {
    final $$RoutinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableFilterComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ScheduleOverridesTableOrderingComposer
    extends Composer<_$AppDatabase, $ScheduleOverridesTable> {
  $$ScheduleOverridesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get originalDate => $composableBuilder(
    column: $table.originalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get newDate => $composableBuilder(
    column: $table.newDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$RoutinesTableOrderingComposer get routineId {
    final $$RoutinesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableOrderingComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ScheduleOverridesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ScheduleOverridesTable> {
  $$ScheduleOverridesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get originalDate => $composableBuilder(
    column: $table.originalDate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get newDate =>
      $composableBuilder(column: $table.newDate, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$RoutinesTableAnnotationComposer get routineId {
    final $$RoutinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.routineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableAnnotationComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ScheduleOverridesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ScheduleOverridesTable,
          ScheduleOverrideRow,
          $$ScheduleOverridesTableFilterComposer,
          $$ScheduleOverridesTableOrderingComposer,
          $$ScheduleOverridesTableAnnotationComposer,
          $$ScheduleOverridesTableCreateCompanionBuilder,
          $$ScheduleOverridesTableUpdateCompanionBuilder,
          (ScheduleOverrideRow, $$ScheduleOverridesTableReferences),
          ScheduleOverrideRow,
          PrefetchHooks Function({bool routineId})
        > {
  $$ScheduleOverridesTableTableManager(
    _$AppDatabase db,
    $ScheduleOverridesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ScheduleOverridesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ScheduleOverridesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ScheduleOverridesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> routineId = const Value.absent(),
                Value<DateTime> originalDate = const Value.absent(),
                Value<DateTime> newDate = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ScheduleOverridesCompanion(
                id: id,
                routineId: routineId,
                originalDate: originalDate,
                newDate: newDate,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String routineId,
                required DateTime originalDate,
                required DateTime newDate,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => ScheduleOverridesCompanion.insert(
                id: id,
                routineId: routineId,
                originalDate: originalDate,
                newDate: newDate,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ScheduleOverridesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({routineId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (routineId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.routineId,
                                referencedTable:
                                    $$ScheduleOverridesTableReferences
                                        ._routineIdTable(db),
                                referencedColumn:
                                    $$ScheduleOverridesTableReferences
                                        ._routineIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ScheduleOverridesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ScheduleOverridesTable,
      ScheduleOverrideRow,
      $$ScheduleOverridesTableFilterComposer,
      $$ScheduleOverridesTableOrderingComposer,
      $$ScheduleOverridesTableAnnotationComposer,
      $$ScheduleOverridesTableCreateCompanionBuilder,
      $$ScheduleOverridesTableUpdateCompanionBuilder,
      (ScheduleOverrideRow, $$ScheduleOverridesTableReferences),
      ScheduleOverrideRow,
      PrefetchHooks Function({bool routineId})
    >;
typedef $$RoutineDependenciesTableCreateCompanionBuilder =
    RoutineDependenciesCompanion Function({
      required String id,
      required String parentRoutineId,
      required String childRoutineId,
      required DependencyType dependencyType,
      required String trigger,
      required String requirement,
      Value<int> rowid,
    });
typedef $$RoutineDependenciesTableUpdateCompanionBuilder =
    RoutineDependenciesCompanion Function({
      Value<String> id,
      Value<String> parentRoutineId,
      Value<String> childRoutineId,
      Value<DependencyType> dependencyType,
      Value<String> trigger,
      Value<String> requirement,
      Value<int> rowid,
    });

final class $$RoutineDependenciesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $RoutineDependenciesTable,
          RoutineDependencyRow
        > {
  $$RoutineDependenciesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $RoutinesTable _parentRoutineIdTable(_$AppDatabase db) => db.routines
      .createAlias('routine_dependencies__parent_routine_id__routines__id');

  $$RoutinesTableProcessedTableManager get parentRoutineId {
    final $_column = $_itemColumn<String>('parent_routine_id')!;

    final manager = $$RoutinesTableTableManager(
      $_db,
      $_db.routines,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_parentRoutineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $RoutinesTable _childRoutineIdTable(_$AppDatabase db) => db.routines
      .createAlias('routine_dependencies__child_routine_id__routines__id');

  $$RoutinesTableProcessedTableManager get childRoutineId {
    final $_column = $_itemColumn<String>('child_routine_id')!;

    final manager = $$RoutinesTableTableManager(
      $_db,
      $_db.routines,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_childRoutineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RoutineDependenciesTableFilterComposer
    extends Composer<_$AppDatabase, $RoutineDependenciesTable> {
  $$RoutineDependenciesTableFilterComposer({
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

  ColumnWithTypeConverterFilters<DependencyType, DependencyType, String>
  get dependencyType => $composableBuilder(
    column: $table.dependencyType,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get trigger => $composableBuilder(
    column: $table.trigger,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get requirement => $composableBuilder(
    column: $table.requirement,
    builder: (column) => ColumnFilters(column),
  );

  $$RoutinesTableFilterComposer get parentRoutineId {
    final $$RoutinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentRoutineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableFilterComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RoutinesTableFilterComposer get childRoutineId {
    final $$RoutinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childRoutineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableFilterComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RoutineDependenciesTableOrderingComposer
    extends Composer<_$AppDatabase, $RoutineDependenciesTable> {
  $$RoutineDependenciesTableOrderingComposer({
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

  ColumnOrderings<String> get dependencyType => $composableBuilder(
    column: $table.dependencyType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trigger => $composableBuilder(
    column: $table.trigger,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get requirement => $composableBuilder(
    column: $table.requirement,
    builder: (column) => ColumnOrderings(column),
  );

  $$RoutinesTableOrderingComposer get parentRoutineId {
    final $$RoutinesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentRoutineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableOrderingComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RoutinesTableOrderingComposer get childRoutineId {
    final $$RoutinesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childRoutineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableOrderingComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RoutineDependenciesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RoutineDependenciesTable> {
  $$RoutineDependenciesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DependencyType, String> get dependencyType =>
      $composableBuilder(
        column: $table.dependencyType,
        builder: (column) => column,
      );

  GeneratedColumn<String> get trigger =>
      $composableBuilder(column: $table.trigger, builder: (column) => column);

  GeneratedColumn<String> get requirement => $composableBuilder(
    column: $table.requirement,
    builder: (column) => column,
  );

  $$RoutinesTableAnnotationComposer get parentRoutineId {
    final $$RoutinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentRoutineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableAnnotationComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RoutinesTableAnnotationComposer get childRoutineId {
    final $$RoutinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.childRoutineId,
      referencedTable: $db.routines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoutinesTableAnnotationComposer(
            $db: $db,
            $table: $db.routines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RoutineDependenciesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RoutineDependenciesTable,
          RoutineDependencyRow,
          $$RoutineDependenciesTableFilterComposer,
          $$RoutineDependenciesTableOrderingComposer,
          $$RoutineDependenciesTableAnnotationComposer,
          $$RoutineDependenciesTableCreateCompanionBuilder,
          $$RoutineDependenciesTableUpdateCompanionBuilder,
          (RoutineDependencyRow, $$RoutineDependenciesTableReferences),
          RoutineDependencyRow,
          PrefetchHooks Function({bool parentRoutineId, bool childRoutineId})
        > {
  $$RoutineDependenciesTableTableManager(
    _$AppDatabase db,
    $RoutineDependenciesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RoutineDependenciesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RoutineDependenciesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$RoutineDependenciesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> parentRoutineId = const Value.absent(),
                Value<String> childRoutineId = const Value.absent(),
                Value<DependencyType> dependencyType = const Value.absent(),
                Value<String> trigger = const Value.absent(),
                Value<String> requirement = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoutineDependenciesCompanion(
                id: id,
                parentRoutineId: parentRoutineId,
                childRoutineId: childRoutineId,
                dependencyType: dependencyType,
                trigger: trigger,
                requirement: requirement,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String parentRoutineId,
                required String childRoutineId,
                required DependencyType dependencyType,
                required String trigger,
                required String requirement,
                Value<int> rowid = const Value.absent(),
              }) => RoutineDependenciesCompanion.insert(
                id: id,
                parentRoutineId: parentRoutineId,
                childRoutineId: childRoutineId,
                dependencyType: dependencyType,
                trigger: trigger,
                requirement: requirement,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$RoutineDependenciesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({parentRoutineId = false, childRoutineId = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (parentRoutineId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.parentRoutineId,
                                    referencedTable:
                                        $$RoutineDependenciesTableReferences
                                            ._parentRoutineIdTable(db),
                                    referencedColumn:
                                        $$RoutineDependenciesTableReferences
                                            ._parentRoutineIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (childRoutineId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.childRoutineId,
                                    referencedTable:
                                        $$RoutineDependenciesTableReferences
                                            ._childRoutineIdTable(db),
                                    referencedColumn:
                                        $$RoutineDependenciesTableReferences
                                            ._childRoutineIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$RoutineDependenciesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RoutineDependenciesTable,
      RoutineDependencyRow,
      $$RoutineDependenciesTableFilterComposer,
      $$RoutineDependenciesTableOrderingComposer,
      $$RoutineDependenciesTableAnnotationComposer,
      $$RoutineDependenciesTableCreateCompanionBuilder,
      $$RoutineDependenciesTableUpdateCompanionBuilder,
      (RoutineDependencyRow, $$RoutineDependenciesTableReferences),
      RoutineDependencyRow,
      PrefetchHooks Function({bool parentRoutineId, bool childRoutineId})
    >;
typedef $$PeriodEntriesTableCreateCompanionBuilder =
    PeriodEntriesCompanion Function({
      required String id,
      required DateTime startDate,
      Value<DateTime?> endDate,
      Value<String?> notes,
      Value<int> rowid,
    });
typedef $$PeriodEntriesTableUpdateCompanionBuilder =
    PeriodEntriesCompanion Function({
      Value<String> id,
      Value<DateTime> startDate,
      Value<DateTime?> endDate,
      Value<String?> notes,
      Value<int> rowid,
    });

class $$PeriodEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $PeriodEntriesTable> {
  $$PeriodEntriesTableFilterComposer({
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

  ColumnFilters<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PeriodEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $PeriodEntriesTable> {
  $$PeriodEntriesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PeriodEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PeriodEntriesTable> {
  $$PeriodEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<DateTime> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);
}

class $$PeriodEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PeriodEntriesTable,
          PeriodEntryRow,
          $$PeriodEntriesTableFilterComposer,
          $$PeriodEntriesTableOrderingComposer,
          $$PeriodEntriesTableAnnotationComposer,
          $$PeriodEntriesTableCreateCompanionBuilder,
          $$PeriodEntriesTableUpdateCompanionBuilder,
          (
            PeriodEntryRow,
            BaseReferences<_$AppDatabase, $PeriodEntriesTable, PeriodEntryRow>,
          ),
          PeriodEntryRow,
          PrefetchHooks Function()
        > {
  $$PeriodEntriesTableTableManager(_$AppDatabase db, $PeriodEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PeriodEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PeriodEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PeriodEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> startDate = const Value.absent(),
                Value<DateTime?> endDate = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PeriodEntriesCompanion(
                id: id,
                startDate: startDate,
                endDate: endDate,
                notes: notes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime startDate,
                Value<DateTime?> endDate = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PeriodEntriesCompanion.insert(
                id: id,
                startDate: startDate,
                endDate: endDate,
                notes: notes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PeriodEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PeriodEntriesTable,
      PeriodEntryRow,
      $$PeriodEntriesTableFilterComposer,
      $$PeriodEntriesTableOrderingComposer,
      $$PeriodEntriesTableAnnotationComposer,
      $$PeriodEntriesTableCreateCompanionBuilder,
      $$PeriodEntriesTableUpdateCompanionBuilder,
      (
        PeriodEntryRow,
        BaseReferences<_$AppDatabase, $PeriodEntriesTable, PeriodEntryRow>,
      ),
      PeriodEntryRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$RoutinesTableTableManager get routines =>
      $$RoutinesTableTableManager(_db, _db.routines);
  $$CompletionsTableTableManager get completions =>
      $$CompletionsTableTableManager(_db, _db.completions);
  $$RoutineSkipsTableTableManager get routineSkips =>
      $$RoutineSkipsTableTableManager(_db, _db.routineSkips);
  $$ScheduleOverridesTableTableManager get scheduleOverrides =>
      $$ScheduleOverridesTableTableManager(_db, _db.scheduleOverrides);
  $$RoutineDependenciesTableTableManager get routineDependencies =>
      $$RoutineDependenciesTableTableManager(_db, _db.routineDependencies);
  $$PeriodEntriesTableTableManager get periodEntries =>
      $$PeriodEntriesTableTableManager(_db, _db.periodEntries);
}
