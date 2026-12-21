// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $UserProfilesTable extends UserProfiles
    with TableInfo<$UserProfilesTable, UserProfileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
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
  static const VerificationMeta _sexMeta = const VerificationMeta('sex');
  @override
  late final GeneratedColumn<String> sex = GeneratedColumn<String>(
    'sex',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _birthDateMeta = const VerificationMeta(
    'birthDate',
  );
  @override
  late final GeneratedColumn<DateTime> birthDate = GeneratedColumn<DateTime>(
    'birth_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _heightCmMeta = const VerificationMeta(
    'heightCm',
  );
  @override
  late final GeneratedColumn<int> heightCm = GeneratedColumn<int>(
    'height_cm',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scaleProfileSlotMeta = const VerificationMeta(
    'scaleProfileSlot',
  );
  @override
  late final GeneratedColumn<int> scaleProfileSlot = GeneratedColumn<int>(
    'scale_profile_slot',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetWeightKgMeta = const VerificationMeta(
    'targetWeightKg',
  );
  @override
  late final GeneratedColumn<double> targetWeightKg = GeneratedColumn<double>(
    'target_weight_kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetFatPercentMeta = const VerificationMeta(
    'targetFatPercent',
  );
  @override
  late final GeneratedColumn<double> targetFatPercent = GeneratedColumn<double>(
    'target_fat_percent',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isGuestMeta = const VerificationMeta(
    'isGuest',
  );
  @override
  late final GeneratedColumn<bool> isGuest = GeneratedColumn<bool>(
    'is_guest',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_guest" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedAtUtcMeta = const VerificationMeta(
    'updatedAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAtUtc = GeneratedColumn<DateTime>(
    'updated_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtUtcMeta = const VerificationMeta(
    'deletedAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAtUtc = GeneratedColumn<DateTime>(
    'deleted_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    name,
    sex,
    birthDate,
    heightCm,
    scaleProfileSlot,
    targetWeightKg,
    targetFatPercent,
    isGuest,
    updatedAtUtc,
    deletedAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserProfileRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('sex')) {
      context.handle(
        _sexMeta,
        sex.isAcceptableOrUnknown(data['sex']!, _sexMeta),
      );
    } else if (isInserting) {
      context.missing(_sexMeta);
    }
    if (data.containsKey('birth_date')) {
      context.handle(
        _birthDateMeta,
        birthDate.isAcceptableOrUnknown(data['birth_date']!, _birthDateMeta),
      );
    } else if (isInserting) {
      context.missing(_birthDateMeta);
    }
    if (data.containsKey('height_cm')) {
      context.handle(
        _heightCmMeta,
        heightCm.isAcceptableOrUnknown(data['height_cm']!, _heightCmMeta),
      );
    } else if (isInserting) {
      context.missing(_heightCmMeta);
    }
    if (data.containsKey('scale_profile_slot')) {
      context.handle(
        _scaleProfileSlotMeta,
        scaleProfileSlot.isAcceptableOrUnknown(
          data['scale_profile_slot']!,
          _scaleProfileSlotMeta,
        ),
      );
    }
    if (data.containsKey('target_weight_kg')) {
      context.handle(
        _targetWeightKgMeta,
        targetWeightKg.isAcceptableOrUnknown(
          data['target_weight_kg']!,
          _targetWeightKgMeta,
        ),
      );
    }
    if (data.containsKey('target_fat_percent')) {
      context.handle(
        _targetFatPercentMeta,
        targetFatPercent.isAcceptableOrUnknown(
          data['target_fat_percent']!,
          _targetFatPercentMeta,
        ),
      );
    }
    if (data.containsKey('is_guest')) {
      context.handle(
        _isGuestMeta,
        isGuest.isAcceptableOrUnknown(data['is_guest']!, _isGuestMeta),
      );
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
        _updatedAtUtcMeta,
        updatedAtUtc.isAcceptableOrUnknown(
          data['updated_at_utc']!,
          _updatedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    if (data.containsKey('deleted_at_utc')) {
      context.handle(
        _deletedAtUtcMeta,
        deletedAtUtc.isAcceptableOrUnknown(
          data['deleted_at_utc']!,
          _deletedAtUtcMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uuid};
  @override
  UserProfileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserProfileRow(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      sex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sex'],
      )!,
      birthDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}birth_date'],
      )!,
      heightCm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height_cm'],
      )!,
      scaleProfileSlot: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}scale_profile_slot'],
      ),
      targetWeightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}target_weight_kg'],
      ),
      targetFatPercent: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}target_fat_percent'],
      ),
      isGuest: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_guest'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at_utc'],
      )!,
      deletedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at_utc'],
      ),
    );
  }

  @override
  $UserProfilesTable createAlias(String alias) {
    return $UserProfilesTable(attachedDatabase, alias);
  }
}

class UserProfileRow extends DataClass implements Insertable<UserProfileRow> {
  final String uuid;
  final String name;
  final String sex;
  final DateTime birthDate;
  final int heightCm;
  final int? scaleProfileSlot;
  final double? targetWeightKg;
  final double? targetFatPercent;
  final bool isGuest;
  final DateTime updatedAtUtc;
  final DateTime? deletedAtUtc;
  const UserProfileRow({
    required this.uuid,
    required this.name,
    required this.sex,
    required this.birthDate,
    required this.heightCm,
    this.scaleProfileSlot,
    this.targetWeightKg,
    this.targetFatPercent,
    required this.isGuest,
    required this.updatedAtUtc,
    this.deletedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['name'] = Variable<String>(name);
    map['sex'] = Variable<String>(sex);
    map['birth_date'] = Variable<DateTime>(birthDate);
    map['height_cm'] = Variable<int>(heightCm);
    if (!nullToAbsent || scaleProfileSlot != null) {
      map['scale_profile_slot'] = Variable<int>(scaleProfileSlot);
    }
    if (!nullToAbsent || targetWeightKg != null) {
      map['target_weight_kg'] = Variable<double>(targetWeightKg);
    }
    if (!nullToAbsent || targetFatPercent != null) {
      map['target_fat_percent'] = Variable<double>(targetFatPercent);
    }
    map['is_guest'] = Variable<bool>(isGuest);
    map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc);
    if (!nullToAbsent || deletedAtUtc != null) {
      map['deleted_at_utc'] = Variable<DateTime>(deletedAtUtc);
    }
    return map;
  }

  UserProfilesCompanion toCompanion(bool nullToAbsent) {
    return UserProfilesCompanion(
      uuid: Value(uuid),
      name: Value(name),
      sex: Value(sex),
      birthDate: Value(birthDate),
      heightCm: Value(heightCm),
      scaleProfileSlot: scaleProfileSlot == null && nullToAbsent
          ? const Value.absent()
          : Value(scaleProfileSlot),
      targetWeightKg: targetWeightKg == null && nullToAbsent
          ? const Value.absent()
          : Value(targetWeightKg),
      targetFatPercent: targetFatPercent == null && nullToAbsent
          ? const Value.absent()
          : Value(targetFatPercent),
      isGuest: Value(isGuest),
      updatedAtUtc: Value(updatedAtUtc),
      deletedAtUtc: deletedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtUtc),
    );
  }

  factory UserProfileRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserProfileRow(
      uuid: serializer.fromJson<String>(json['uuid']),
      name: serializer.fromJson<String>(json['name']),
      sex: serializer.fromJson<String>(json['sex']),
      birthDate: serializer.fromJson<DateTime>(json['birthDate']),
      heightCm: serializer.fromJson<int>(json['heightCm']),
      scaleProfileSlot: serializer.fromJson<int?>(json['scaleProfileSlot']),
      targetWeightKg: serializer.fromJson<double?>(json['targetWeightKg']),
      targetFatPercent: serializer.fromJson<double?>(json['targetFatPercent']),
      isGuest: serializer.fromJson<bool>(json['isGuest']),
      updatedAtUtc: serializer.fromJson<DateTime>(json['updatedAtUtc']),
      deletedAtUtc: serializer.fromJson<DateTime?>(json['deletedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'name': serializer.toJson<String>(name),
      'sex': serializer.toJson<String>(sex),
      'birthDate': serializer.toJson<DateTime>(birthDate),
      'heightCm': serializer.toJson<int>(heightCm),
      'scaleProfileSlot': serializer.toJson<int?>(scaleProfileSlot),
      'targetWeightKg': serializer.toJson<double?>(targetWeightKg),
      'targetFatPercent': serializer.toJson<double?>(targetFatPercent),
      'isGuest': serializer.toJson<bool>(isGuest),
      'updatedAtUtc': serializer.toJson<DateTime>(updatedAtUtc),
      'deletedAtUtc': serializer.toJson<DateTime?>(deletedAtUtc),
    };
  }

  UserProfileRow copyWith({
    String? uuid,
    String? name,
    String? sex,
    DateTime? birthDate,
    int? heightCm,
    Value<int?> scaleProfileSlot = const Value.absent(),
    Value<double?> targetWeightKg = const Value.absent(),
    Value<double?> targetFatPercent = const Value.absent(),
    bool? isGuest,
    DateTime? updatedAtUtc,
    Value<DateTime?> deletedAtUtc = const Value.absent(),
  }) => UserProfileRow(
    uuid: uuid ?? this.uuid,
    name: name ?? this.name,
    sex: sex ?? this.sex,
    birthDate: birthDate ?? this.birthDate,
    heightCm: heightCm ?? this.heightCm,
    scaleProfileSlot: scaleProfileSlot.present
        ? scaleProfileSlot.value
        : this.scaleProfileSlot,
    targetWeightKg: targetWeightKg.present
        ? targetWeightKg.value
        : this.targetWeightKg,
    targetFatPercent: targetFatPercent.present
        ? targetFatPercent.value
        : this.targetFatPercent,
    isGuest: isGuest ?? this.isGuest,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    deletedAtUtc: deletedAtUtc.present ? deletedAtUtc.value : this.deletedAtUtc,
  );
  UserProfileRow copyWithCompanion(UserProfilesCompanion data) {
    return UserProfileRow(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      name: data.name.present ? data.name.value : this.name,
      sex: data.sex.present ? data.sex.value : this.sex,
      birthDate: data.birthDate.present ? data.birthDate.value : this.birthDate,
      heightCm: data.heightCm.present ? data.heightCm.value : this.heightCm,
      scaleProfileSlot: data.scaleProfileSlot.present
          ? data.scaleProfileSlot.value
          : this.scaleProfileSlot,
      targetWeightKg: data.targetWeightKg.present
          ? data.targetWeightKg.value
          : this.targetWeightKg,
      targetFatPercent: data.targetFatPercent.present
          ? data.targetFatPercent.value
          : this.targetFatPercent,
      isGuest: data.isGuest.present ? data.isGuest.value : this.isGuest,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
      deletedAtUtc: data.deletedAtUtc.present
          ? data.deletedAtUtc.value
          : this.deletedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserProfileRow(')
          ..write('uuid: $uuid, ')
          ..write('name: $name, ')
          ..write('sex: $sex, ')
          ..write('birthDate: $birthDate, ')
          ..write('heightCm: $heightCm, ')
          ..write('scaleProfileSlot: $scaleProfileSlot, ')
          ..write('targetWeightKg: $targetWeightKg, ')
          ..write('targetFatPercent: $targetFatPercent, ')
          ..write('isGuest: $isGuest, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('deletedAtUtc: $deletedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    uuid,
    name,
    sex,
    birthDate,
    heightCm,
    scaleProfileSlot,
    targetWeightKg,
    targetFatPercent,
    isGuest,
    updatedAtUtc,
    deletedAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserProfileRow &&
          other.uuid == this.uuid &&
          other.name == this.name &&
          other.sex == this.sex &&
          other.birthDate == this.birthDate &&
          other.heightCm == this.heightCm &&
          other.scaleProfileSlot == this.scaleProfileSlot &&
          other.targetWeightKg == this.targetWeightKg &&
          other.targetFatPercent == this.targetFatPercent &&
          other.isGuest == this.isGuest &&
          other.updatedAtUtc == this.updatedAtUtc &&
          other.deletedAtUtc == this.deletedAtUtc);
}

class UserProfilesCompanion extends UpdateCompanion<UserProfileRow> {
  final Value<String> uuid;
  final Value<String> name;
  final Value<String> sex;
  final Value<DateTime> birthDate;
  final Value<int> heightCm;
  final Value<int?> scaleProfileSlot;
  final Value<double?> targetWeightKg;
  final Value<double?> targetFatPercent;
  final Value<bool> isGuest;
  final Value<DateTime> updatedAtUtc;
  final Value<DateTime?> deletedAtUtc;
  final Value<int> rowid;
  const UserProfilesCompanion({
    this.uuid = const Value.absent(),
    this.name = const Value.absent(),
    this.sex = const Value.absent(),
    this.birthDate = const Value.absent(),
    this.heightCm = const Value.absent(),
    this.scaleProfileSlot = const Value.absent(),
    this.targetWeightKg = const Value.absent(),
    this.targetFatPercent = const Value.absent(),
    this.isGuest = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserProfilesCompanion.insert({
    required String uuid,
    required String name,
    required String sex,
    required DateTime birthDate,
    required int heightCm,
    this.scaleProfileSlot = const Value.absent(),
    this.targetWeightKg = const Value.absent(),
    this.targetFatPercent = const Value.absent(),
    this.isGuest = const Value.absent(),
    required DateTime updatedAtUtc,
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : uuid = Value(uuid),
       name = Value(name),
       sex = Value(sex),
       birthDate = Value(birthDate),
       heightCm = Value(heightCm),
       updatedAtUtc = Value(updatedAtUtc);
  static Insertable<UserProfileRow> custom({
    Expression<String>? uuid,
    Expression<String>? name,
    Expression<String>? sex,
    Expression<DateTime>? birthDate,
    Expression<int>? heightCm,
    Expression<int>? scaleProfileSlot,
    Expression<double>? targetWeightKg,
    Expression<double>? targetFatPercent,
    Expression<bool>? isGuest,
    Expression<DateTime>? updatedAtUtc,
    Expression<DateTime>? deletedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (name != null) 'name': name,
      if (sex != null) 'sex': sex,
      if (birthDate != null) 'birth_date': birthDate,
      if (heightCm != null) 'height_cm': heightCm,
      if (scaleProfileSlot != null) 'scale_profile_slot': scaleProfileSlot,
      if (targetWeightKg != null) 'target_weight_kg': targetWeightKg,
      if (targetFatPercent != null) 'target_fat_percent': targetFatPercent,
      if (isGuest != null) 'is_guest': isGuest,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (deletedAtUtc != null) 'deleted_at_utc': deletedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserProfilesCompanion copyWith({
    Value<String>? uuid,
    Value<String>? name,
    Value<String>? sex,
    Value<DateTime>? birthDate,
    Value<int>? heightCm,
    Value<int?>? scaleProfileSlot,
    Value<double?>? targetWeightKg,
    Value<double?>? targetFatPercent,
    Value<bool>? isGuest,
    Value<DateTime>? updatedAtUtc,
    Value<DateTime?>? deletedAtUtc,
    Value<int>? rowid,
  }) {
    return UserProfilesCompanion(
      uuid: uuid ?? this.uuid,
      name: name ?? this.name,
      sex: sex ?? this.sex,
      birthDate: birthDate ?? this.birthDate,
      heightCm: heightCm ?? this.heightCm,
      scaleProfileSlot: scaleProfileSlot ?? this.scaleProfileSlot,
      targetWeightKg: targetWeightKg ?? this.targetWeightKg,
      targetFatPercent: targetFatPercent ?? this.targetFatPercent,
      isGuest: isGuest ?? this.isGuest,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      deletedAtUtc: deletedAtUtc ?? this.deletedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (sex.present) {
      map['sex'] = Variable<String>(sex.value);
    }
    if (birthDate.present) {
      map['birth_date'] = Variable<DateTime>(birthDate.value);
    }
    if (heightCm.present) {
      map['height_cm'] = Variable<int>(heightCm.value);
    }
    if (scaleProfileSlot.present) {
      map['scale_profile_slot'] = Variable<int>(scaleProfileSlot.value);
    }
    if (targetWeightKg.present) {
      map['target_weight_kg'] = Variable<double>(targetWeightKg.value);
    }
    if (targetFatPercent.present) {
      map['target_fat_percent'] = Variable<double>(targetFatPercent.value);
    }
    if (isGuest.present) {
      map['is_guest'] = Variable<bool>(isGuest.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc.value);
    }
    if (deletedAtUtc.present) {
      map['deleted_at_utc'] = Variable<DateTime>(deletedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserProfilesCompanion(')
          ..write('uuid: $uuid, ')
          ..write('name: $name, ')
          ..write('sex: $sex, ')
          ..write('birthDate: $birthDate, ')
          ..write('heightCm: $heightCm, ')
          ..write('scaleProfileSlot: $scaleProfileSlot, ')
          ..write('targetWeightKg: $targetWeightKg, ')
          ..write('targetFatPercent: $targetFatPercent, ')
          ..write('isGuest: $isGuest, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MeasurementsTable extends Measurements
    with TableInfo<$MeasurementsTable, MeasurementRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MeasurementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES user_profiles (uuid)',
    ),
  );
  static const VerificationMeta _measuredAtUtcMeta = const VerificationMeta(
    'measuredAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> measuredAtUtc =
      GeneratedColumn<DateTime>(
        'measured_at_utc',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _updatedAtUtcMeta = const VerificationMeta(
    'updatedAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAtUtc = GeneratedColumn<DateTime>(
    'updated_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtUtcMeta = const VerificationMeta(
    'deletedAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAtUtc = GeneratedColumn<DateTime>(
    'deleted_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceDeviceIdMeta = const VerificationMeta(
    'sourceDeviceId',
  );
  @override
  late final GeneratedColumn<String> sourceDeviceId = GeneratedColumn<String>(
    'source_device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _captureSourceMeta = const VerificationMeta(
    'captureSource',
  );
  @override
  late final GeneratedColumn<String> captureSource = GeneratedColumn<String>(
    'capture_source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _evaluationSourceMeta = const VerificationMeta(
    'evaluationSource',
  );
  @override
  late final GeneratedColumn<String> evaluationSource = GeneratedColumn<String>(
    'evaluation_source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weightKgMeta = const VerificationMeta(
    'weightKg',
  );
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
    'weight_kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bmiMeta = const VerificationMeta('bmi');
  @override
  late final GeneratedColumn<double> bmi = GeneratedColumn<double>(
    'bmi',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fatPercentMeta = const VerificationMeta(
    'fatPercent',
  );
  @override
  late final GeneratedColumn<double> fatPercent = GeneratedColumn<double>(
    'fat_percent',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fatMassKgMeta = const VerificationMeta(
    'fatMassKg',
  );
  @override
  late final GeneratedColumn<double> fatMassKg = GeneratedColumn<double>(
    'fat_mass_kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _muscleMassKgMeta = const VerificationMeta(
    'muscleMassKg',
  );
  @override
  late final GeneratedColumn<double> muscleMassKg = GeneratedColumn<double>(
    'muscle_mass_kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _musclePercentMeta = const VerificationMeta(
    'musclePercent',
  );
  @override
  late final GeneratedColumn<double> musclePercent = GeneratedColumn<double>(
    'muscle_percent',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fatFreeMassKgMeta = const VerificationMeta(
    'fatFreeMassKg',
  );
  @override
  late final GeneratedColumn<double> fatFreeMassKg = GeneratedColumn<double>(
    'fat_free_mass_kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _waterPercentMeta = const VerificationMeta(
    'waterPercent',
  );
  @override
  late final GeneratedColumn<double> waterPercent = GeneratedColumn<double>(
    'water_percent',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _waterMassKgMeta = const VerificationMeta(
    'waterMassKg',
  );
  @override
  late final GeneratedColumn<double> waterMassKg = GeneratedColumn<double>(
    'water_mass_kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _boneMassKgMeta = const VerificationMeta(
    'boneMassKg',
  );
  @override
  late final GeneratedColumn<double> boneMassKg = GeneratedColumn<double>(
    'bone_mass_kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bonePercentMeta = const VerificationMeta(
    'bonePercent',
  );
  @override
  late final GeneratedColumn<double> bonePercent = GeneratedColumn<double>(
    'bone_percent',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _visceralFatMeta = const VerificationMeta(
    'visceralFat',
  );
  @override
  late final GeneratedColumn<double> visceralFat = GeneratedColumn<double>(
    'visceral_fat',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _proteinPercentMeta = const VerificationMeta(
    'proteinPercent',
  );
  @override
  late final GeneratedColumn<double> proteinPercent = GeneratedColumn<double>(
    'protein_percent',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _proteinMassKgMeta = const VerificationMeta(
    'proteinMassKg',
  );
  @override
  late final GeneratedColumn<double> proteinMassKg = GeneratedColumn<double>(
    'protein_mass_kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bmrKcalDayMeta = const VerificationMeta(
    'bmrKcalDay',
  );
  @override
  late final GeneratedColumn<int> bmrKcalDay = GeneratedColumn<int>(
    'bmr_kcal_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idealWeightKgMeta = const VerificationMeta(
    'idealWeightKg',
  );
  @override
  late final GeneratedColumn<double> idealWeightKg = GeneratedColumn<double>(
    'ideal_weight_kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _heartRateBpmMeta = const VerificationMeta(
    'heartRateBpm',
  );
  @override
  late final GeneratedColumn<int> heartRateBpm = GeneratedColumn<int>(
    'heart_rate_bpm',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _metabolicAgeYearsMeta = const VerificationMeta(
    'metabolicAgeYears',
  );
  @override
  late final GeneratedColumn<int> metabolicAgeYears = GeneratedColumn<int>(
    'metabolic_age_years',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bodyTypeCodeMeta = const VerificationMeta(
    'bodyTypeCode',
  );
  @override
  late final GeneratedColumn<int> bodyTypeCode = GeneratedColumn<int>(
    'body_type_code',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bodyTypeNameMeta = const VerificationMeta(
    'bodyTypeName',
  );
  @override
  late final GeneratedColumn<String> bodyTypeName = GeneratedColumn<String>(
    'body_type_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bodyScoreMeta = const VerificationMeta(
    'bodyScore',
  );
  @override
  late final GeneratedColumn<int> bodyScore = GeneratedColumn<int>(
    'body_score',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _impedance50khzOhmMeta = const VerificationMeta(
    'impedance50khzOhm',
  );
  @override
  late final GeneratedColumn<double> impedance50khzOhm =
      GeneratedColumn<double>(
        'impedance50khz_ohm',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _impedance250khzOhmMeta =
      const VerificationMeta('impedance250khzOhm');
  @override
  late final GeneratedColumn<double> impedance250khzOhm =
      GeneratedColumn<double>(
        'impedance250khz_ohm',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _impedanceRatioMeta = const VerificationMeta(
    'impedanceRatio',
  );
  @override
  late final GeneratedColumn<double> impedanceRatio = GeneratedColumn<double>(
    'impedance_ratio',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isOutlierMeta = const VerificationMeta(
    'isOutlier',
  );
  @override
  late final GeneratedColumn<bool> isOutlier = GeneratedColumn<bool>(
    'is_outlier',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_outlier" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  static const VerificationMeta _frameCounterMeta = const VerificationMeta(
    'frameCounter',
  );
  @override
  late final GeneratedColumn<int> frameCounter = GeneratedColumn<int>(
    'frame_counter',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deviceTimestampMeta = const VerificationMeta(
    'deviceTimestamp',
  );
  @override
  late final GeneratedColumn<int> deviceTimestamp = GeneratedColumn<int>(
    'device_timestamp',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rawPayloadMeta = const VerificationMeta(
    'rawPayload',
  );
  @override
  late final GeneratedColumn<String> rawPayload = GeneratedColumn<String>(
    'raw_payload',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    userId,
    measuredAtUtc,
    updatedAtUtc,
    deletedAtUtc,
    sourceDeviceId,
    captureSource,
    evaluationSource,
    weightKg,
    bmi,
    fatPercent,
    fatMassKg,
    muscleMassKg,
    musclePercent,
    fatFreeMassKg,
    waterPercent,
    waterMassKg,
    boneMassKg,
    bonePercent,
    visceralFat,
    proteinPercent,
    proteinMassKg,
    bmrKcalDay,
    idealWeightKg,
    heartRateBpm,
    metabolicAgeYears,
    bodyTypeCode,
    bodyTypeName,
    bodyScore,
    impedance50khzOhm,
    impedance250khzOhm,
    impedanceRatio,
    isOutlier,
    note,
    frameCounter,
    deviceTimestamp,
    rawPayload,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'measurements';
  @override
  VerificationContext validateIntegrity(
    Insertable<MeasurementRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('measured_at_utc')) {
      context.handle(
        _measuredAtUtcMeta,
        measuredAtUtc.isAcceptableOrUnknown(
          data['measured_at_utc']!,
          _measuredAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_measuredAtUtcMeta);
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
        _updatedAtUtcMeta,
        updatedAtUtc.isAcceptableOrUnknown(
          data['updated_at_utc']!,
          _updatedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    if (data.containsKey('deleted_at_utc')) {
      context.handle(
        _deletedAtUtcMeta,
        deletedAtUtc.isAcceptableOrUnknown(
          data['deleted_at_utc']!,
          _deletedAtUtcMeta,
        ),
      );
    }
    if (data.containsKey('source_device_id')) {
      context.handle(
        _sourceDeviceIdMeta,
        sourceDeviceId.isAcceptableOrUnknown(
          data['source_device_id']!,
          _sourceDeviceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sourceDeviceIdMeta);
    }
    if (data.containsKey('capture_source')) {
      context.handle(
        _captureSourceMeta,
        captureSource.isAcceptableOrUnknown(
          data['capture_source']!,
          _captureSourceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_captureSourceMeta);
    }
    if (data.containsKey('evaluation_source')) {
      context.handle(
        _evaluationSourceMeta,
        evaluationSource.isAcceptableOrUnknown(
          data['evaluation_source']!,
          _evaluationSourceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_evaluationSourceMeta);
    }
    if (data.containsKey('weight_kg')) {
      context.handle(
        _weightKgMeta,
        weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta),
      );
    } else if (isInserting) {
      context.missing(_weightKgMeta);
    }
    if (data.containsKey('bmi')) {
      context.handle(
        _bmiMeta,
        bmi.isAcceptableOrUnknown(data['bmi']!, _bmiMeta),
      );
    }
    if (data.containsKey('fat_percent')) {
      context.handle(
        _fatPercentMeta,
        fatPercent.isAcceptableOrUnknown(data['fat_percent']!, _fatPercentMeta),
      );
    }
    if (data.containsKey('fat_mass_kg')) {
      context.handle(
        _fatMassKgMeta,
        fatMassKg.isAcceptableOrUnknown(data['fat_mass_kg']!, _fatMassKgMeta),
      );
    }
    if (data.containsKey('muscle_mass_kg')) {
      context.handle(
        _muscleMassKgMeta,
        muscleMassKg.isAcceptableOrUnknown(
          data['muscle_mass_kg']!,
          _muscleMassKgMeta,
        ),
      );
    }
    if (data.containsKey('muscle_percent')) {
      context.handle(
        _musclePercentMeta,
        musclePercent.isAcceptableOrUnknown(
          data['muscle_percent']!,
          _musclePercentMeta,
        ),
      );
    }
    if (data.containsKey('fat_free_mass_kg')) {
      context.handle(
        _fatFreeMassKgMeta,
        fatFreeMassKg.isAcceptableOrUnknown(
          data['fat_free_mass_kg']!,
          _fatFreeMassKgMeta,
        ),
      );
    }
    if (data.containsKey('water_percent')) {
      context.handle(
        _waterPercentMeta,
        waterPercent.isAcceptableOrUnknown(
          data['water_percent']!,
          _waterPercentMeta,
        ),
      );
    }
    if (data.containsKey('water_mass_kg')) {
      context.handle(
        _waterMassKgMeta,
        waterMassKg.isAcceptableOrUnknown(
          data['water_mass_kg']!,
          _waterMassKgMeta,
        ),
      );
    }
    if (data.containsKey('bone_mass_kg')) {
      context.handle(
        _boneMassKgMeta,
        boneMassKg.isAcceptableOrUnknown(
          data['bone_mass_kg']!,
          _boneMassKgMeta,
        ),
      );
    }
    if (data.containsKey('bone_percent')) {
      context.handle(
        _bonePercentMeta,
        bonePercent.isAcceptableOrUnknown(
          data['bone_percent']!,
          _bonePercentMeta,
        ),
      );
    }
    if (data.containsKey('visceral_fat')) {
      context.handle(
        _visceralFatMeta,
        visceralFat.isAcceptableOrUnknown(
          data['visceral_fat']!,
          _visceralFatMeta,
        ),
      );
    }
    if (data.containsKey('protein_percent')) {
      context.handle(
        _proteinPercentMeta,
        proteinPercent.isAcceptableOrUnknown(
          data['protein_percent']!,
          _proteinPercentMeta,
        ),
      );
    }
    if (data.containsKey('protein_mass_kg')) {
      context.handle(
        _proteinMassKgMeta,
        proteinMassKg.isAcceptableOrUnknown(
          data['protein_mass_kg']!,
          _proteinMassKgMeta,
        ),
      );
    }
    if (data.containsKey('bmr_kcal_day')) {
      context.handle(
        _bmrKcalDayMeta,
        bmrKcalDay.isAcceptableOrUnknown(
          data['bmr_kcal_day']!,
          _bmrKcalDayMeta,
        ),
      );
    }
    if (data.containsKey('ideal_weight_kg')) {
      context.handle(
        _idealWeightKgMeta,
        idealWeightKg.isAcceptableOrUnknown(
          data['ideal_weight_kg']!,
          _idealWeightKgMeta,
        ),
      );
    }
    if (data.containsKey('heart_rate_bpm')) {
      context.handle(
        _heartRateBpmMeta,
        heartRateBpm.isAcceptableOrUnknown(
          data['heart_rate_bpm']!,
          _heartRateBpmMeta,
        ),
      );
    }
    if (data.containsKey('metabolic_age_years')) {
      context.handle(
        _metabolicAgeYearsMeta,
        metabolicAgeYears.isAcceptableOrUnknown(
          data['metabolic_age_years']!,
          _metabolicAgeYearsMeta,
        ),
      );
    }
    if (data.containsKey('body_type_code')) {
      context.handle(
        _bodyTypeCodeMeta,
        bodyTypeCode.isAcceptableOrUnknown(
          data['body_type_code']!,
          _bodyTypeCodeMeta,
        ),
      );
    }
    if (data.containsKey('body_type_name')) {
      context.handle(
        _bodyTypeNameMeta,
        bodyTypeName.isAcceptableOrUnknown(
          data['body_type_name']!,
          _bodyTypeNameMeta,
        ),
      );
    }
    if (data.containsKey('body_score')) {
      context.handle(
        _bodyScoreMeta,
        bodyScore.isAcceptableOrUnknown(data['body_score']!, _bodyScoreMeta),
      );
    }
    if (data.containsKey('impedance50khz_ohm')) {
      context.handle(
        _impedance50khzOhmMeta,
        impedance50khzOhm.isAcceptableOrUnknown(
          data['impedance50khz_ohm']!,
          _impedance50khzOhmMeta,
        ),
      );
    }
    if (data.containsKey('impedance250khz_ohm')) {
      context.handle(
        _impedance250khzOhmMeta,
        impedance250khzOhm.isAcceptableOrUnknown(
          data['impedance250khz_ohm']!,
          _impedance250khzOhmMeta,
        ),
      );
    }
    if (data.containsKey('impedance_ratio')) {
      context.handle(
        _impedanceRatioMeta,
        impedanceRatio.isAcceptableOrUnknown(
          data['impedance_ratio']!,
          _impedanceRatioMeta,
        ),
      );
    }
    if (data.containsKey('is_outlier')) {
      context.handle(
        _isOutlierMeta,
        isOutlier.isAcceptableOrUnknown(data['is_outlier']!, _isOutlierMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('frame_counter')) {
      context.handle(
        _frameCounterMeta,
        frameCounter.isAcceptableOrUnknown(
          data['frame_counter']!,
          _frameCounterMeta,
        ),
      );
    }
    if (data.containsKey('device_timestamp')) {
      context.handle(
        _deviceTimestampMeta,
        deviceTimestamp.isAcceptableOrUnknown(
          data['device_timestamp']!,
          _deviceTimestampMeta,
        ),
      );
    }
    if (data.containsKey('raw_payload')) {
      context.handle(
        _rawPayloadMeta,
        rawPayload.isAcceptableOrUnknown(data['raw_payload']!, _rawPayloadMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uuid};
  @override
  MeasurementRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MeasurementRow(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      measuredAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}measured_at_utc'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at_utc'],
      )!,
      deletedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at_utc'],
      ),
      sourceDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_device_id'],
      )!,
      captureSource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}capture_source'],
      )!,
      evaluationSource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}evaluation_source'],
      )!,
      weightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_kg'],
      )!,
      bmi: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}bmi'],
      ),
      fatPercent: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fat_percent'],
      ),
      fatMassKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fat_mass_kg'],
      ),
      muscleMassKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}muscle_mass_kg'],
      ),
      musclePercent: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}muscle_percent'],
      ),
      fatFreeMassKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fat_free_mass_kg'],
      ),
      waterPercent: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}water_percent'],
      ),
      waterMassKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}water_mass_kg'],
      ),
      boneMassKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}bone_mass_kg'],
      ),
      bonePercent: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}bone_percent'],
      ),
      visceralFat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}visceral_fat'],
      ),
      proteinPercent: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}protein_percent'],
      ),
      proteinMassKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}protein_mass_kg'],
      ),
      bmrKcalDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bmr_kcal_day'],
      ),
      idealWeightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}ideal_weight_kg'],
      ),
      heartRateBpm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}heart_rate_bpm'],
      ),
      metabolicAgeYears: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}metabolic_age_years'],
      ),
      bodyTypeCode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}body_type_code'],
      ),
      bodyTypeName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body_type_name'],
      ),
      bodyScore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}body_score'],
      ),
      impedance50khzOhm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}impedance50khz_ohm'],
      ),
      impedance250khzOhm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}impedance250khz_ohm'],
      ),
      impedanceRatio: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}impedance_ratio'],
      ),
      isOutlier: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_outlier'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      frameCounter: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}frame_counter'],
      ),
      deviceTimestamp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}device_timestamp'],
      ),
      rawPayload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_payload'],
      ),
    );
  }

  @override
  $MeasurementsTable createAlias(String alias) {
    return $MeasurementsTable(attachedDatabase, alias);
  }
}

class MeasurementRow extends DataClass implements Insertable<MeasurementRow> {
  final String uuid;
  final String userId;
  final DateTime measuredAtUtc;
  final DateTime updatedAtUtc;
  final DateTime? deletedAtUtc;
  final String sourceDeviceId;
  final String captureSource;
  final String evaluationSource;
  final double weightKg;
  final double? bmi;
  final double? fatPercent;
  final double? fatMassKg;
  final double? muscleMassKg;
  final double? musclePercent;
  final double? fatFreeMassKg;
  final double? waterPercent;
  final double? waterMassKg;
  final double? boneMassKg;
  final double? bonePercent;
  final double? visceralFat;
  final double? proteinPercent;
  final double? proteinMassKg;
  final int? bmrKcalDay;
  final double? idealWeightKg;
  final int? heartRateBpm;
  final int? metabolicAgeYears;
  final int? bodyTypeCode;
  final String? bodyTypeName;
  final int? bodyScore;
  final double? impedance50khzOhm;
  final double? impedance250khzOhm;
  final double? impedanceRatio;
  final bool isOutlier;
  final String? note;
  final int? frameCounter;
  final int? deviceTimestamp;
  final String? rawPayload;
  const MeasurementRow({
    required this.uuid,
    required this.userId,
    required this.measuredAtUtc,
    required this.updatedAtUtc,
    this.deletedAtUtc,
    required this.sourceDeviceId,
    required this.captureSource,
    required this.evaluationSource,
    required this.weightKg,
    this.bmi,
    this.fatPercent,
    this.fatMassKg,
    this.muscleMassKg,
    this.musclePercent,
    this.fatFreeMassKg,
    this.waterPercent,
    this.waterMassKg,
    this.boneMassKg,
    this.bonePercent,
    this.visceralFat,
    this.proteinPercent,
    this.proteinMassKg,
    this.bmrKcalDay,
    this.idealWeightKg,
    this.heartRateBpm,
    this.metabolicAgeYears,
    this.bodyTypeCode,
    this.bodyTypeName,
    this.bodyScore,
    this.impedance50khzOhm,
    this.impedance250khzOhm,
    this.impedanceRatio,
    required this.isOutlier,
    this.note,
    this.frameCounter,
    this.deviceTimestamp,
    this.rawPayload,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['user_id'] = Variable<String>(userId);
    map['measured_at_utc'] = Variable<DateTime>(measuredAtUtc);
    map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc);
    if (!nullToAbsent || deletedAtUtc != null) {
      map['deleted_at_utc'] = Variable<DateTime>(deletedAtUtc);
    }
    map['source_device_id'] = Variable<String>(sourceDeviceId);
    map['capture_source'] = Variable<String>(captureSource);
    map['evaluation_source'] = Variable<String>(evaluationSource);
    map['weight_kg'] = Variable<double>(weightKg);
    if (!nullToAbsent || bmi != null) {
      map['bmi'] = Variable<double>(bmi);
    }
    if (!nullToAbsent || fatPercent != null) {
      map['fat_percent'] = Variable<double>(fatPercent);
    }
    if (!nullToAbsent || fatMassKg != null) {
      map['fat_mass_kg'] = Variable<double>(fatMassKg);
    }
    if (!nullToAbsent || muscleMassKg != null) {
      map['muscle_mass_kg'] = Variable<double>(muscleMassKg);
    }
    if (!nullToAbsent || musclePercent != null) {
      map['muscle_percent'] = Variable<double>(musclePercent);
    }
    if (!nullToAbsent || fatFreeMassKg != null) {
      map['fat_free_mass_kg'] = Variable<double>(fatFreeMassKg);
    }
    if (!nullToAbsent || waterPercent != null) {
      map['water_percent'] = Variable<double>(waterPercent);
    }
    if (!nullToAbsent || waterMassKg != null) {
      map['water_mass_kg'] = Variable<double>(waterMassKg);
    }
    if (!nullToAbsent || boneMassKg != null) {
      map['bone_mass_kg'] = Variable<double>(boneMassKg);
    }
    if (!nullToAbsent || bonePercent != null) {
      map['bone_percent'] = Variable<double>(bonePercent);
    }
    if (!nullToAbsent || visceralFat != null) {
      map['visceral_fat'] = Variable<double>(visceralFat);
    }
    if (!nullToAbsent || proteinPercent != null) {
      map['protein_percent'] = Variable<double>(proteinPercent);
    }
    if (!nullToAbsent || proteinMassKg != null) {
      map['protein_mass_kg'] = Variable<double>(proteinMassKg);
    }
    if (!nullToAbsent || bmrKcalDay != null) {
      map['bmr_kcal_day'] = Variable<int>(bmrKcalDay);
    }
    if (!nullToAbsent || idealWeightKg != null) {
      map['ideal_weight_kg'] = Variable<double>(idealWeightKg);
    }
    if (!nullToAbsent || heartRateBpm != null) {
      map['heart_rate_bpm'] = Variable<int>(heartRateBpm);
    }
    if (!nullToAbsent || metabolicAgeYears != null) {
      map['metabolic_age_years'] = Variable<int>(metabolicAgeYears);
    }
    if (!nullToAbsent || bodyTypeCode != null) {
      map['body_type_code'] = Variable<int>(bodyTypeCode);
    }
    if (!nullToAbsent || bodyTypeName != null) {
      map['body_type_name'] = Variable<String>(bodyTypeName);
    }
    if (!nullToAbsent || bodyScore != null) {
      map['body_score'] = Variable<int>(bodyScore);
    }
    if (!nullToAbsent || impedance50khzOhm != null) {
      map['impedance50khz_ohm'] = Variable<double>(impedance50khzOhm);
    }
    if (!nullToAbsent || impedance250khzOhm != null) {
      map['impedance250khz_ohm'] = Variable<double>(impedance250khzOhm);
    }
    if (!nullToAbsent || impedanceRatio != null) {
      map['impedance_ratio'] = Variable<double>(impedanceRatio);
    }
    map['is_outlier'] = Variable<bool>(isOutlier);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || frameCounter != null) {
      map['frame_counter'] = Variable<int>(frameCounter);
    }
    if (!nullToAbsent || deviceTimestamp != null) {
      map['device_timestamp'] = Variable<int>(deviceTimestamp);
    }
    if (!nullToAbsent || rawPayload != null) {
      map['raw_payload'] = Variable<String>(rawPayload);
    }
    return map;
  }

  MeasurementsCompanion toCompanion(bool nullToAbsent) {
    return MeasurementsCompanion(
      uuid: Value(uuid),
      userId: Value(userId),
      measuredAtUtc: Value(measuredAtUtc),
      updatedAtUtc: Value(updatedAtUtc),
      deletedAtUtc: deletedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtUtc),
      sourceDeviceId: Value(sourceDeviceId),
      captureSource: Value(captureSource),
      evaluationSource: Value(evaluationSource),
      weightKg: Value(weightKg),
      bmi: bmi == null && nullToAbsent ? const Value.absent() : Value(bmi),
      fatPercent: fatPercent == null && nullToAbsent
          ? const Value.absent()
          : Value(fatPercent),
      fatMassKg: fatMassKg == null && nullToAbsent
          ? const Value.absent()
          : Value(fatMassKg),
      muscleMassKg: muscleMassKg == null && nullToAbsent
          ? const Value.absent()
          : Value(muscleMassKg),
      musclePercent: musclePercent == null && nullToAbsent
          ? const Value.absent()
          : Value(musclePercent),
      fatFreeMassKg: fatFreeMassKg == null && nullToAbsent
          ? const Value.absent()
          : Value(fatFreeMassKg),
      waterPercent: waterPercent == null && nullToAbsent
          ? const Value.absent()
          : Value(waterPercent),
      waterMassKg: waterMassKg == null && nullToAbsent
          ? const Value.absent()
          : Value(waterMassKg),
      boneMassKg: boneMassKg == null && nullToAbsent
          ? const Value.absent()
          : Value(boneMassKg),
      bonePercent: bonePercent == null && nullToAbsent
          ? const Value.absent()
          : Value(bonePercent),
      visceralFat: visceralFat == null && nullToAbsent
          ? const Value.absent()
          : Value(visceralFat),
      proteinPercent: proteinPercent == null && nullToAbsent
          ? const Value.absent()
          : Value(proteinPercent),
      proteinMassKg: proteinMassKg == null && nullToAbsent
          ? const Value.absent()
          : Value(proteinMassKg),
      bmrKcalDay: bmrKcalDay == null && nullToAbsent
          ? const Value.absent()
          : Value(bmrKcalDay),
      idealWeightKg: idealWeightKg == null && nullToAbsent
          ? const Value.absent()
          : Value(idealWeightKg),
      heartRateBpm: heartRateBpm == null && nullToAbsent
          ? const Value.absent()
          : Value(heartRateBpm),
      metabolicAgeYears: metabolicAgeYears == null && nullToAbsent
          ? const Value.absent()
          : Value(metabolicAgeYears),
      bodyTypeCode: bodyTypeCode == null && nullToAbsent
          ? const Value.absent()
          : Value(bodyTypeCode),
      bodyTypeName: bodyTypeName == null && nullToAbsent
          ? const Value.absent()
          : Value(bodyTypeName),
      bodyScore: bodyScore == null && nullToAbsent
          ? const Value.absent()
          : Value(bodyScore),
      impedance50khzOhm: impedance50khzOhm == null && nullToAbsent
          ? const Value.absent()
          : Value(impedance50khzOhm),
      impedance250khzOhm: impedance250khzOhm == null && nullToAbsent
          ? const Value.absent()
          : Value(impedance250khzOhm),
      impedanceRatio: impedanceRatio == null && nullToAbsent
          ? const Value.absent()
          : Value(impedanceRatio),
      isOutlier: Value(isOutlier),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      frameCounter: frameCounter == null && nullToAbsent
          ? const Value.absent()
          : Value(frameCounter),
      deviceTimestamp: deviceTimestamp == null && nullToAbsent
          ? const Value.absent()
          : Value(deviceTimestamp),
      rawPayload: rawPayload == null && nullToAbsent
          ? const Value.absent()
          : Value(rawPayload),
    );
  }

  factory MeasurementRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MeasurementRow(
      uuid: serializer.fromJson<String>(json['uuid']),
      userId: serializer.fromJson<String>(json['userId']),
      measuredAtUtc: serializer.fromJson<DateTime>(json['measuredAtUtc']),
      updatedAtUtc: serializer.fromJson<DateTime>(json['updatedAtUtc']),
      deletedAtUtc: serializer.fromJson<DateTime?>(json['deletedAtUtc']),
      sourceDeviceId: serializer.fromJson<String>(json['sourceDeviceId']),
      captureSource: serializer.fromJson<String>(json['captureSource']),
      evaluationSource: serializer.fromJson<String>(json['evaluationSource']),
      weightKg: serializer.fromJson<double>(json['weightKg']),
      bmi: serializer.fromJson<double?>(json['bmi']),
      fatPercent: serializer.fromJson<double?>(json['fatPercent']),
      fatMassKg: serializer.fromJson<double?>(json['fatMassKg']),
      muscleMassKg: serializer.fromJson<double?>(json['muscleMassKg']),
      musclePercent: serializer.fromJson<double?>(json['musclePercent']),
      fatFreeMassKg: serializer.fromJson<double?>(json['fatFreeMassKg']),
      waterPercent: serializer.fromJson<double?>(json['waterPercent']),
      waterMassKg: serializer.fromJson<double?>(json['waterMassKg']),
      boneMassKg: serializer.fromJson<double?>(json['boneMassKg']),
      bonePercent: serializer.fromJson<double?>(json['bonePercent']),
      visceralFat: serializer.fromJson<double?>(json['visceralFat']),
      proteinPercent: serializer.fromJson<double?>(json['proteinPercent']),
      proteinMassKg: serializer.fromJson<double?>(json['proteinMassKg']),
      bmrKcalDay: serializer.fromJson<int?>(json['bmrKcalDay']),
      idealWeightKg: serializer.fromJson<double?>(json['idealWeightKg']),
      heartRateBpm: serializer.fromJson<int?>(json['heartRateBpm']),
      metabolicAgeYears: serializer.fromJson<int?>(json['metabolicAgeYears']),
      bodyTypeCode: serializer.fromJson<int?>(json['bodyTypeCode']),
      bodyTypeName: serializer.fromJson<String?>(json['bodyTypeName']),
      bodyScore: serializer.fromJson<int?>(json['bodyScore']),
      impedance50khzOhm: serializer.fromJson<double?>(
        json['impedance50khzOhm'],
      ),
      impedance250khzOhm: serializer.fromJson<double?>(
        json['impedance250khzOhm'],
      ),
      impedanceRatio: serializer.fromJson<double?>(json['impedanceRatio']),
      isOutlier: serializer.fromJson<bool>(json['isOutlier']),
      note: serializer.fromJson<String?>(json['note']),
      frameCounter: serializer.fromJson<int?>(json['frameCounter']),
      deviceTimestamp: serializer.fromJson<int?>(json['deviceTimestamp']),
      rawPayload: serializer.fromJson<String?>(json['rawPayload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'userId': serializer.toJson<String>(userId),
      'measuredAtUtc': serializer.toJson<DateTime>(measuredAtUtc),
      'updatedAtUtc': serializer.toJson<DateTime>(updatedAtUtc),
      'deletedAtUtc': serializer.toJson<DateTime?>(deletedAtUtc),
      'sourceDeviceId': serializer.toJson<String>(sourceDeviceId),
      'captureSource': serializer.toJson<String>(captureSource),
      'evaluationSource': serializer.toJson<String>(evaluationSource),
      'weightKg': serializer.toJson<double>(weightKg),
      'bmi': serializer.toJson<double?>(bmi),
      'fatPercent': serializer.toJson<double?>(fatPercent),
      'fatMassKg': serializer.toJson<double?>(fatMassKg),
      'muscleMassKg': serializer.toJson<double?>(muscleMassKg),
      'musclePercent': serializer.toJson<double?>(musclePercent),
      'fatFreeMassKg': serializer.toJson<double?>(fatFreeMassKg),
      'waterPercent': serializer.toJson<double?>(waterPercent),
      'waterMassKg': serializer.toJson<double?>(waterMassKg),
      'boneMassKg': serializer.toJson<double?>(boneMassKg),
      'bonePercent': serializer.toJson<double?>(bonePercent),
      'visceralFat': serializer.toJson<double?>(visceralFat),
      'proteinPercent': serializer.toJson<double?>(proteinPercent),
      'proteinMassKg': serializer.toJson<double?>(proteinMassKg),
      'bmrKcalDay': serializer.toJson<int?>(bmrKcalDay),
      'idealWeightKg': serializer.toJson<double?>(idealWeightKg),
      'heartRateBpm': serializer.toJson<int?>(heartRateBpm),
      'metabolicAgeYears': serializer.toJson<int?>(metabolicAgeYears),
      'bodyTypeCode': serializer.toJson<int?>(bodyTypeCode),
      'bodyTypeName': serializer.toJson<String?>(bodyTypeName),
      'bodyScore': serializer.toJson<int?>(bodyScore),
      'impedance50khzOhm': serializer.toJson<double?>(impedance50khzOhm),
      'impedance250khzOhm': serializer.toJson<double?>(impedance250khzOhm),
      'impedanceRatio': serializer.toJson<double?>(impedanceRatio),
      'isOutlier': serializer.toJson<bool>(isOutlier),
      'note': serializer.toJson<String?>(note),
      'frameCounter': serializer.toJson<int?>(frameCounter),
      'deviceTimestamp': serializer.toJson<int?>(deviceTimestamp),
      'rawPayload': serializer.toJson<String?>(rawPayload),
    };
  }

  MeasurementRow copyWith({
    String? uuid,
    String? userId,
    DateTime? measuredAtUtc,
    DateTime? updatedAtUtc,
    Value<DateTime?> deletedAtUtc = const Value.absent(),
    String? sourceDeviceId,
    String? captureSource,
    String? evaluationSource,
    double? weightKg,
    Value<double?> bmi = const Value.absent(),
    Value<double?> fatPercent = const Value.absent(),
    Value<double?> fatMassKg = const Value.absent(),
    Value<double?> muscleMassKg = const Value.absent(),
    Value<double?> musclePercent = const Value.absent(),
    Value<double?> fatFreeMassKg = const Value.absent(),
    Value<double?> waterPercent = const Value.absent(),
    Value<double?> waterMassKg = const Value.absent(),
    Value<double?> boneMassKg = const Value.absent(),
    Value<double?> bonePercent = const Value.absent(),
    Value<double?> visceralFat = const Value.absent(),
    Value<double?> proteinPercent = const Value.absent(),
    Value<double?> proteinMassKg = const Value.absent(),
    Value<int?> bmrKcalDay = const Value.absent(),
    Value<double?> idealWeightKg = const Value.absent(),
    Value<int?> heartRateBpm = const Value.absent(),
    Value<int?> metabolicAgeYears = const Value.absent(),
    Value<int?> bodyTypeCode = const Value.absent(),
    Value<String?> bodyTypeName = const Value.absent(),
    Value<int?> bodyScore = const Value.absent(),
    Value<double?> impedance50khzOhm = const Value.absent(),
    Value<double?> impedance250khzOhm = const Value.absent(),
    Value<double?> impedanceRatio = const Value.absent(),
    bool? isOutlier,
    Value<String?> note = const Value.absent(),
    Value<int?> frameCounter = const Value.absent(),
    Value<int?> deviceTimestamp = const Value.absent(),
    Value<String?> rawPayload = const Value.absent(),
  }) => MeasurementRow(
    uuid: uuid ?? this.uuid,
    userId: userId ?? this.userId,
    measuredAtUtc: measuredAtUtc ?? this.measuredAtUtc,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    deletedAtUtc: deletedAtUtc.present ? deletedAtUtc.value : this.deletedAtUtc,
    sourceDeviceId: sourceDeviceId ?? this.sourceDeviceId,
    captureSource: captureSource ?? this.captureSource,
    evaluationSource: evaluationSource ?? this.evaluationSource,
    weightKg: weightKg ?? this.weightKg,
    bmi: bmi.present ? bmi.value : this.bmi,
    fatPercent: fatPercent.present ? fatPercent.value : this.fatPercent,
    fatMassKg: fatMassKg.present ? fatMassKg.value : this.fatMassKg,
    muscleMassKg: muscleMassKg.present ? muscleMassKg.value : this.muscleMassKg,
    musclePercent: musclePercent.present
        ? musclePercent.value
        : this.musclePercent,
    fatFreeMassKg: fatFreeMassKg.present
        ? fatFreeMassKg.value
        : this.fatFreeMassKg,
    waterPercent: waterPercent.present ? waterPercent.value : this.waterPercent,
    waterMassKg: waterMassKg.present ? waterMassKg.value : this.waterMassKg,
    boneMassKg: boneMassKg.present ? boneMassKg.value : this.boneMassKg,
    bonePercent: bonePercent.present ? bonePercent.value : this.bonePercent,
    visceralFat: visceralFat.present ? visceralFat.value : this.visceralFat,
    proteinPercent: proteinPercent.present
        ? proteinPercent.value
        : this.proteinPercent,
    proteinMassKg: proteinMassKg.present
        ? proteinMassKg.value
        : this.proteinMassKg,
    bmrKcalDay: bmrKcalDay.present ? bmrKcalDay.value : this.bmrKcalDay,
    idealWeightKg: idealWeightKg.present
        ? idealWeightKg.value
        : this.idealWeightKg,
    heartRateBpm: heartRateBpm.present ? heartRateBpm.value : this.heartRateBpm,
    metabolicAgeYears: metabolicAgeYears.present
        ? metabolicAgeYears.value
        : this.metabolicAgeYears,
    bodyTypeCode: bodyTypeCode.present ? bodyTypeCode.value : this.bodyTypeCode,
    bodyTypeName: bodyTypeName.present ? bodyTypeName.value : this.bodyTypeName,
    bodyScore: bodyScore.present ? bodyScore.value : this.bodyScore,
    impedance50khzOhm: impedance50khzOhm.present
        ? impedance50khzOhm.value
        : this.impedance50khzOhm,
    impedance250khzOhm: impedance250khzOhm.present
        ? impedance250khzOhm.value
        : this.impedance250khzOhm,
    impedanceRatio: impedanceRatio.present
        ? impedanceRatio.value
        : this.impedanceRatio,
    isOutlier: isOutlier ?? this.isOutlier,
    note: note.present ? note.value : this.note,
    frameCounter: frameCounter.present ? frameCounter.value : this.frameCounter,
    deviceTimestamp: deviceTimestamp.present
        ? deviceTimestamp.value
        : this.deviceTimestamp,
    rawPayload: rawPayload.present ? rawPayload.value : this.rawPayload,
  );
  MeasurementRow copyWithCompanion(MeasurementsCompanion data) {
    return MeasurementRow(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      userId: data.userId.present ? data.userId.value : this.userId,
      measuredAtUtc: data.measuredAtUtc.present
          ? data.measuredAtUtc.value
          : this.measuredAtUtc,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
      deletedAtUtc: data.deletedAtUtc.present
          ? data.deletedAtUtc.value
          : this.deletedAtUtc,
      sourceDeviceId: data.sourceDeviceId.present
          ? data.sourceDeviceId.value
          : this.sourceDeviceId,
      captureSource: data.captureSource.present
          ? data.captureSource.value
          : this.captureSource,
      evaluationSource: data.evaluationSource.present
          ? data.evaluationSource.value
          : this.evaluationSource,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      bmi: data.bmi.present ? data.bmi.value : this.bmi,
      fatPercent: data.fatPercent.present
          ? data.fatPercent.value
          : this.fatPercent,
      fatMassKg: data.fatMassKg.present ? data.fatMassKg.value : this.fatMassKg,
      muscleMassKg: data.muscleMassKg.present
          ? data.muscleMassKg.value
          : this.muscleMassKg,
      musclePercent: data.musclePercent.present
          ? data.musclePercent.value
          : this.musclePercent,
      fatFreeMassKg: data.fatFreeMassKg.present
          ? data.fatFreeMassKg.value
          : this.fatFreeMassKg,
      waterPercent: data.waterPercent.present
          ? data.waterPercent.value
          : this.waterPercent,
      waterMassKg: data.waterMassKg.present
          ? data.waterMassKg.value
          : this.waterMassKg,
      boneMassKg: data.boneMassKg.present
          ? data.boneMassKg.value
          : this.boneMassKg,
      bonePercent: data.bonePercent.present
          ? data.bonePercent.value
          : this.bonePercent,
      visceralFat: data.visceralFat.present
          ? data.visceralFat.value
          : this.visceralFat,
      proteinPercent: data.proteinPercent.present
          ? data.proteinPercent.value
          : this.proteinPercent,
      proteinMassKg: data.proteinMassKg.present
          ? data.proteinMassKg.value
          : this.proteinMassKg,
      bmrKcalDay: data.bmrKcalDay.present
          ? data.bmrKcalDay.value
          : this.bmrKcalDay,
      idealWeightKg: data.idealWeightKg.present
          ? data.idealWeightKg.value
          : this.idealWeightKg,
      heartRateBpm: data.heartRateBpm.present
          ? data.heartRateBpm.value
          : this.heartRateBpm,
      metabolicAgeYears: data.metabolicAgeYears.present
          ? data.metabolicAgeYears.value
          : this.metabolicAgeYears,
      bodyTypeCode: data.bodyTypeCode.present
          ? data.bodyTypeCode.value
          : this.bodyTypeCode,
      bodyTypeName: data.bodyTypeName.present
          ? data.bodyTypeName.value
          : this.bodyTypeName,
      bodyScore: data.bodyScore.present ? data.bodyScore.value : this.bodyScore,
      impedance50khzOhm: data.impedance50khzOhm.present
          ? data.impedance50khzOhm.value
          : this.impedance50khzOhm,
      impedance250khzOhm: data.impedance250khzOhm.present
          ? data.impedance250khzOhm.value
          : this.impedance250khzOhm,
      impedanceRatio: data.impedanceRatio.present
          ? data.impedanceRatio.value
          : this.impedanceRatio,
      isOutlier: data.isOutlier.present ? data.isOutlier.value : this.isOutlier,
      note: data.note.present ? data.note.value : this.note,
      frameCounter: data.frameCounter.present
          ? data.frameCounter.value
          : this.frameCounter,
      deviceTimestamp: data.deviceTimestamp.present
          ? data.deviceTimestamp.value
          : this.deviceTimestamp,
      rawPayload: data.rawPayload.present
          ? data.rawPayload.value
          : this.rawPayload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MeasurementRow(')
          ..write('uuid: $uuid, ')
          ..write('userId: $userId, ')
          ..write('measuredAtUtc: $measuredAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('sourceDeviceId: $sourceDeviceId, ')
          ..write('captureSource: $captureSource, ')
          ..write('evaluationSource: $evaluationSource, ')
          ..write('weightKg: $weightKg, ')
          ..write('bmi: $bmi, ')
          ..write('fatPercent: $fatPercent, ')
          ..write('fatMassKg: $fatMassKg, ')
          ..write('muscleMassKg: $muscleMassKg, ')
          ..write('musclePercent: $musclePercent, ')
          ..write('fatFreeMassKg: $fatFreeMassKg, ')
          ..write('waterPercent: $waterPercent, ')
          ..write('waterMassKg: $waterMassKg, ')
          ..write('boneMassKg: $boneMassKg, ')
          ..write('bonePercent: $bonePercent, ')
          ..write('visceralFat: $visceralFat, ')
          ..write('proteinPercent: $proteinPercent, ')
          ..write('proteinMassKg: $proteinMassKg, ')
          ..write('bmrKcalDay: $bmrKcalDay, ')
          ..write('idealWeightKg: $idealWeightKg, ')
          ..write('heartRateBpm: $heartRateBpm, ')
          ..write('metabolicAgeYears: $metabolicAgeYears, ')
          ..write('bodyTypeCode: $bodyTypeCode, ')
          ..write('bodyTypeName: $bodyTypeName, ')
          ..write('bodyScore: $bodyScore, ')
          ..write('impedance50khzOhm: $impedance50khzOhm, ')
          ..write('impedance250khzOhm: $impedance250khzOhm, ')
          ..write('impedanceRatio: $impedanceRatio, ')
          ..write('isOutlier: $isOutlier, ')
          ..write('note: $note, ')
          ..write('frameCounter: $frameCounter, ')
          ..write('deviceTimestamp: $deviceTimestamp, ')
          ..write('rawPayload: $rawPayload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    uuid,
    userId,
    measuredAtUtc,
    updatedAtUtc,
    deletedAtUtc,
    sourceDeviceId,
    captureSource,
    evaluationSource,
    weightKg,
    bmi,
    fatPercent,
    fatMassKg,
    muscleMassKg,
    musclePercent,
    fatFreeMassKg,
    waterPercent,
    waterMassKg,
    boneMassKg,
    bonePercent,
    visceralFat,
    proteinPercent,
    proteinMassKg,
    bmrKcalDay,
    idealWeightKg,
    heartRateBpm,
    metabolicAgeYears,
    bodyTypeCode,
    bodyTypeName,
    bodyScore,
    impedance50khzOhm,
    impedance250khzOhm,
    impedanceRatio,
    isOutlier,
    note,
    frameCounter,
    deviceTimestamp,
    rawPayload,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MeasurementRow &&
          other.uuid == this.uuid &&
          other.userId == this.userId &&
          other.measuredAtUtc == this.measuredAtUtc &&
          other.updatedAtUtc == this.updatedAtUtc &&
          other.deletedAtUtc == this.deletedAtUtc &&
          other.sourceDeviceId == this.sourceDeviceId &&
          other.captureSource == this.captureSource &&
          other.evaluationSource == this.evaluationSource &&
          other.weightKg == this.weightKg &&
          other.bmi == this.bmi &&
          other.fatPercent == this.fatPercent &&
          other.fatMassKg == this.fatMassKg &&
          other.muscleMassKg == this.muscleMassKg &&
          other.musclePercent == this.musclePercent &&
          other.fatFreeMassKg == this.fatFreeMassKg &&
          other.waterPercent == this.waterPercent &&
          other.waterMassKg == this.waterMassKg &&
          other.boneMassKg == this.boneMassKg &&
          other.bonePercent == this.bonePercent &&
          other.visceralFat == this.visceralFat &&
          other.proteinPercent == this.proteinPercent &&
          other.proteinMassKg == this.proteinMassKg &&
          other.bmrKcalDay == this.bmrKcalDay &&
          other.idealWeightKg == this.idealWeightKg &&
          other.heartRateBpm == this.heartRateBpm &&
          other.metabolicAgeYears == this.metabolicAgeYears &&
          other.bodyTypeCode == this.bodyTypeCode &&
          other.bodyTypeName == this.bodyTypeName &&
          other.bodyScore == this.bodyScore &&
          other.impedance50khzOhm == this.impedance50khzOhm &&
          other.impedance250khzOhm == this.impedance250khzOhm &&
          other.impedanceRatio == this.impedanceRatio &&
          other.isOutlier == this.isOutlier &&
          other.note == this.note &&
          other.frameCounter == this.frameCounter &&
          other.deviceTimestamp == this.deviceTimestamp &&
          other.rawPayload == this.rawPayload);
}

class MeasurementsCompanion extends UpdateCompanion<MeasurementRow> {
  final Value<String> uuid;
  final Value<String> userId;
  final Value<DateTime> measuredAtUtc;
  final Value<DateTime> updatedAtUtc;
  final Value<DateTime?> deletedAtUtc;
  final Value<String> sourceDeviceId;
  final Value<String> captureSource;
  final Value<String> evaluationSource;
  final Value<double> weightKg;
  final Value<double?> bmi;
  final Value<double?> fatPercent;
  final Value<double?> fatMassKg;
  final Value<double?> muscleMassKg;
  final Value<double?> musclePercent;
  final Value<double?> fatFreeMassKg;
  final Value<double?> waterPercent;
  final Value<double?> waterMassKg;
  final Value<double?> boneMassKg;
  final Value<double?> bonePercent;
  final Value<double?> visceralFat;
  final Value<double?> proteinPercent;
  final Value<double?> proteinMassKg;
  final Value<int?> bmrKcalDay;
  final Value<double?> idealWeightKg;
  final Value<int?> heartRateBpm;
  final Value<int?> metabolicAgeYears;
  final Value<int?> bodyTypeCode;
  final Value<String?> bodyTypeName;
  final Value<int?> bodyScore;
  final Value<double?> impedance50khzOhm;
  final Value<double?> impedance250khzOhm;
  final Value<double?> impedanceRatio;
  final Value<bool> isOutlier;
  final Value<String?> note;
  final Value<int?> frameCounter;
  final Value<int?> deviceTimestamp;
  final Value<String?> rawPayload;
  final Value<int> rowid;
  const MeasurementsCompanion({
    this.uuid = const Value.absent(),
    this.userId = const Value.absent(),
    this.measuredAtUtc = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.deletedAtUtc = const Value.absent(),
    this.sourceDeviceId = const Value.absent(),
    this.captureSource = const Value.absent(),
    this.evaluationSource = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.bmi = const Value.absent(),
    this.fatPercent = const Value.absent(),
    this.fatMassKg = const Value.absent(),
    this.muscleMassKg = const Value.absent(),
    this.musclePercent = const Value.absent(),
    this.fatFreeMassKg = const Value.absent(),
    this.waterPercent = const Value.absent(),
    this.waterMassKg = const Value.absent(),
    this.boneMassKg = const Value.absent(),
    this.bonePercent = const Value.absent(),
    this.visceralFat = const Value.absent(),
    this.proteinPercent = const Value.absent(),
    this.proteinMassKg = const Value.absent(),
    this.bmrKcalDay = const Value.absent(),
    this.idealWeightKg = const Value.absent(),
    this.heartRateBpm = const Value.absent(),
    this.metabolicAgeYears = const Value.absent(),
    this.bodyTypeCode = const Value.absent(),
    this.bodyTypeName = const Value.absent(),
    this.bodyScore = const Value.absent(),
    this.impedance50khzOhm = const Value.absent(),
    this.impedance250khzOhm = const Value.absent(),
    this.impedanceRatio = const Value.absent(),
    this.isOutlier = const Value.absent(),
    this.note = const Value.absent(),
    this.frameCounter = const Value.absent(),
    this.deviceTimestamp = const Value.absent(),
    this.rawPayload = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MeasurementsCompanion.insert({
    required String uuid,
    required String userId,
    required DateTime measuredAtUtc,
    required DateTime updatedAtUtc,
    this.deletedAtUtc = const Value.absent(),
    required String sourceDeviceId,
    required String captureSource,
    required String evaluationSource,
    required double weightKg,
    this.bmi = const Value.absent(),
    this.fatPercent = const Value.absent(),
    this.fatMassKg = const Value.absent(),
    this.muscleMassKg = const Value.absent(),
    this.musclePercent = const Value.absent(),
    this.fatFreeMassKg = const Value.absent(),
    this.waterPercent = const Value.absent(),
    this.waterMassKg = const Value.absent(),
    this.boneMassKg = const Value.absent(),
    this.bonePercent = const Value.absent(),
    this.visceralFat = const Value.absent(),
    this.proteinPercent = const Value.absent(),
    this.proteinMassKg = const Value.absent(),
    this.bmrKcalDay = const Value.absent(),
    this.idealWeightKg = const Value.absent(),
    this.heartRateBpm = const Value.absent(),
    this.metabolicAgeYears = const Value.absent(),
    this.bodyTypeCode = const Value.absent(),
    this.bodyTypeName = const Value.absent(),
    this.bodyScore = const Value.absent(),
    this.impedance50khzOhm = const Value.absent(),
    this.impedance250khzOhm = const Value.absent(),
    this.impedanceRatio = const Value.absent(),
    this.isOutlier = const Value.absent(),
    this.note = const Value.absent(),
    this.frameCounter = const Value.absent(),
    this.deviceTimestamp = const Value.absent(),
    this.rawPayload = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : uuid = Value(uuid),
       userId = Value(userId),
       measuredAtUtc = Value(measuredAtUtc),
       updatedAtUtc = Value(updatedAtUtc),
       sourceDeviceId = Value(sourceDeviceId),
       captureSource = Value(captureSource),
       evaluationSource = Value(evaluationSource),
       weightKg = Value(weightKg);
  static Insertable<MeasurementRow> custom({
    Expression<String>? uuid,
    Expression<String>? userId,
    Expression<DateTime>? measuredAtUtc,
    Expression<DateTime>? updatedAtUtc,
    Expression<DateTime>? deletedAtUtc,
    Expression<String>? sourceDeviceId,
    Expression<String>? captureSource,
    Expression<String>? evaluationSource,
    Expression<double>? weightKg,
    Expression<double>? bmi,
    Expression<double>? fatPercent,
    Expression<double>? fatMassKg,
    Expression<double>? muscleMassKg,
    Expression<double>? musclePercent,
    Expression<double>? fatFreeMassKg,
    Expression<double>? waterPercent,
    Expression<double>? waterMassKg,
    Expression<double>? boneMassKg,
    Expression<double>? bonePercent,
    Expression<double>? visceralFat,
    Expression<double>? proteinPercent,
    Expression<double>? proteinMassKg,
    Expression<int>? bmrKcalDay,
    Expression<double>? idealWeightKg,
    Expression<int>? heartRateBpm,
    Expression<int>? metabolicAgeYears,
    Expression<int>? bodyTypeCode,
    Expression<String>? bodyTypeName,
    Expression<int>? bodyScore,
    Expression<double>? impedance50khzOhm,
    Expression<double>? impedance250khzOhm,
    Expression<double>? impedanceRatio,
    Expression<bool>? isOutlier,
    Expression<String>? note,
    Expression<int>? frameCounter,
    Expression<int>? deviceTimestamp,
    Expression<String>? rawPayload,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (userId != null) 'user_id': userId,
      if (measuredAtUtc != null) 'measured_at_utc': measuredAtUtc,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (deletedAtUtc != null) 'deleted_at_utc': deletedAtUtc,
      if (sourceDeviceId != null) 'source_device_id': sourceDeviceId,
      if (captureSource != null) 'capture_source': captureSource,
      if (evaluationSource != null) 'evaluation_source': evaluationSource,
      if (weightKg != null) 'weight_kg': weightKg,
      if (bmi != null) 'bmi': bmi,
      if (fatPercent != null) 'fat_percent': fatPercent,
      if (fatMassKg != null) 'fat_mass_kg': fatMassKg,
      if (muscleMassKg != null) 'muscle_mass_kg': muscleMassKg,
      if (musclePercent != null) 'muscle_percent': musclePercent,
      if (fatFreeMassKg != null) 'fat_free_mass_kg': fatFreeMassKg,
      if (waterPercent != null) 'water_percent': waterPercent,
      if (waterMassKg != null) 'water_mass_kg': waterMassKg,
      if (boneMassKg != null) 'bone_mass_kg': boneMassKg,
      if (bonePercent != null) 'bone_percent': bonePercent,
      if (visceralFat != null) 'visceral_fat': visceralFat,
      if (proteinPercent != null) 'protein_percent': proteinPercent,
      if (proteinMassKg != null) 'protein_mass_kg': proteinMassKg,
      if (bmrKcalDay != null) 'bmr_kcal_day': bmrKcalDay,
      if (idealWeightKg != null) 'ideal_weight_kg': idealWeightKg,
      if (heartRateBpm != null) 'heart_rate_bpm': heartRateBpm,
      if (metabolicAgeYears != null) 'metabolic_age_years': metabolicAgeYears,
      if (bodyTypeCode != null) 'body_type_code': bodyTypeCode,
      if (bodyTypeName != null) 'body_type_name': bodyTypeName,
      if (bodyScore != null) 'body_score': bodyScore,
      if (impedance50khzOhm != null) 'impedance50khz_ohm': impedance50khzOhm,
      if (impedance250khzOhm != null) 'impedance250khz_ohm': impedance250khzOhm,
      if (impedanceRatio != null) 'impedance_ratio': impedanceRatio,
      if (isOutlier != null) 'is_outlier': isOutlier,
      if (note != null) 'note': note,
      if (frameCounter != null) 'frame_counter': frameCounter,
      if (deviceTimestamp != null) 'device_timestamp': deviceTimestamp,
      if (rawPayload != null) 'raw_payload': rawPayload,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MeasurementsCompanion copyWith({
    Value<String>? uuid,
    Value<String>? userId,
    Value<DateTime>? measuredAtUtc,
    Value<DateTime>? updatedAtUtc,
    Value<DateTime?>? deletedAtUtc,
    Value<String>? sourceDeviceId,
    Value<String>? captureSource,
    Value<String>? evaluationSource,
    Value<double>? weightKg,
    Value<double?>? bmi,
    Value<double?>? fatPercent,
    Value<double?>? fatMassKg,
    Value<double?>? muscleMassKg,
    Value<double?>? musclePercent,
    Value<double?>? fatFreeMassKg,
    Value<double?>? waterPercent,
    Value<double?>? waterMassKg,
    Value<double?>? boneMassKg,
    Value<double?>? bonePercent,
    Value<double?>? visceralFat,
    Value<double?>? proteinPercent,
    Value<double?>? proteinMassKg,
    Value<int?>? bmrKcalDay,
    Value<double?>? idealWeightKg,
    Value<int?>? heartRateBpm,
    Value<int?>? metabolicAgeYears,
    Value<int?>? bodyTypeCode,
    Value<String?>? bodyTypeName,
    Value<int?>? bodyScore,
    Value<double?>? impedance50khzOhm,
    Value<double?>? impedance250khzOhm,
    Value<double?>? impedanceRatio,
    Value<bool>? isOutlier,
    Value<String?>? note,
    Value<int?>? frameCounter,
    Value<int?>? deviceTimestamp,
    Value<String?>? rawPayload,
    Value<int>? rowid,
  }) {
    return MeasurementsCompanion(
      uuid: uuid ?? this.uuid,
      userId: userId ?? this.userId,
      measuredAtUtc: measuredAtUtc ?? this.measuredAtUtc,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      deletedAtUtc: deletedAtUtc ?? this.deletedAtUtc,
      sourceDeviceId: sourceDeviceId ?? this.sourceDeviceId,
      captureSource: captureSource ?? this.captureSource,
      evaluationSource: evaluationSource ?? this.evaluationSource,
      weightKg: weightKg ?? this.weightKg,
      bmi: bmi ?? this.bmi,
      fatPercent: fatPercent ?? this.fatPercent,
      fatMassKg: fatMassKg ?? this.fatMassKg,
      muscleMassKg: muscleMassKg ?? this.muscleMassKg,
      musclePercent: musclePercent ?? this.musclePercent,
      fatFreeMassKg: fatFreeMassKg ?? this.fatFreeMassKg,
      waterPercent: waterPercent ?? this.waterPercent,
      waterMassKg: waterMassKg ?? this.waterMassKg,
      boneMassKg: boneMassKg ?? this.boneMassKg,
      bonePercent: bonePercent ?? this.bonePercent,
      visceralFat: visceralFat ?? this.visceralFat,
      proteinPercent: proteinPercent ?? this.proteinPercent,
      proteinMassKg: proteinMassKg ?? this.proteinMassKg,
      bmrKcalDay: bmrKcalDay ?? this.bmrKcalDay,
      idealWeightKg: idealWeightKg ?? this.idealWeightKg,
      heartRateBpm: heartRateBpm ?? this.heartRateBpm,
      metabolicAgeYears: metabolicAgeYears ?? this.metabolicAgeYears,
      bodyTypeCode: bodyTypeCode ?? this.bodyTypeCode,
      bodyTypeName: bodyTypeName ?? this.bodyTypeName,
      bodyScore: bodyScore ?? this.bodyScore,
      impedance50khzOhm: impedance50khzOhm ?? this.impedance50khzOhm,
      impedance250khzOhm: impedance250khzOhm ?? this.impedance250khzOhm,
      impedanceRatio: impedanceRatio ?? this.impedanceRatio,
      isOutlier: isOutlier ?? this.isOutlier,
      note: note ?? this.note,
      frameCounter: frameCounter ?? this.frameCounter,
      deviceTimestamp: deviceTimestamp ?? this.deviceTimestamp,
      rawPayload: rawPayload ?? this.rawPayload,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (measuredAtUtc.present) {
      map['measured_at_utc'] = Variable<DateTime>(measuredAtUtc.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc.value);
    }
    if (deletedAtUtc.present) {
      map['deleted_at_utc'] = Variable<DateTime>(deletedAtUtc.value);
    }
    if (sourceDeviceId.present) {
      map['source_device_id'] = Variable<String>(sourceDeviceId.value);
    }
    if (captureSource.present) {
      map['capture_source'] = Variable<String>(captureSource.value);
    }
    if (evaluationSource.present) {
      map['evaluation_source'] = Variable<String>(evaluationSource.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (bmi.present) {
      map['bmi'] = Variable<double>(bmi.value);
    }
    if (fatPercent.present) {
      map['fat_percent'] = Variable<double>(fatPercent.value);
    }
    if (fatMassKg.present) {
      map['fat_mass_kg'] = Variable<double>(fatMassKg.value);
    }
    if (muscleMassKg.present) {
      map['muscle_mass_kg'] = Variable<double>(muscleMassKg.value);
    }
    if (musclePercent.present) {
      map['muscle_percent'] = Variable<double>(musclePercent.value);
    }
    if (fatFreeMassKg.present) {
      map['fat_free_mass_kg'] = Variable<double>(fatFreeMassKg.value);
    }
    if (waterPercent.present) {
      map['water_percent'] = Variable<double>(waterPercent.value);
    }
    if (waterMassKg.present) {
      map['water_mass_kg'] = Variable<double>(waterMassKg.value);
    }
    if (boneMassKg.present) {
      map['bone_mass_kg'] = Variable<double>(boneMassKg.value);
    }
    if (bonePercent.present) {
      map['bone_percent'] = Variable<double>(bonePercent.value);
    }
    if (visceralFat.present) {
      map['visceral_fat'] = Variable<double>(visceralFat.value);
    }
    if (proteinPercent.present) {
      map['protein_percent'] = Variable<double>(proteinPercent.value);
    }
    if (proteinMassKg.present) {
      map['protein_mass_kg'] = Variable<double>(proteinMassKg.value);
    }
    if (bmrKcalDay.present) {
      map['bmr_kcal_day'] = Variable<int>(bmrKcalDay.value);
    }
    if (idealWeightKg.present) {
      map['ideal_weight_kg'] = Variable<double>(idealWeightKg.value);
    }
    if (heartRateBpm.present) {
      map['heart_rate_bpm'] = Variable<int>(heartRateBpm.value);
    }
    if (metabolicAgeYears.present) {
      map['metabolic_age_years'] = Variable<int>(metabolicAgeYears.value);
    }
    if (bodyTypeCode.present) {
      map['body_type_code'] = Variable<int>(bodyTypeCode.value);
    }
    if (bodyTypeName.present) {
      map['body_type_name'] = Variable<String>(bodyTypeName.value);
    }
    if (bodyScore.present) {
      map['body_score'] = Variable<int>(bodyScore.value);
    }
    if (impedance50khzOhm.present) {
      map['impedance50khz_ohm'] = Variable<double>(impedance50khzOhm.value);
    }
    if (impedance250khzOhm.present) {
      map['impedance250khz_ohm'] = Variable<double>(impedance250khzOhm.value);
    }
    if (impedanceRatio.present) {
      map['impedance_ratio'] = Variable<double>(impedanceRatio.value);
    }
    if (isOutlier.present) {
      map['is_outlier'] = Variable<bool>(isOutlier.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (frameCounter.present) {
      map['frame_counter'] = Variable<int>(frameCounter.value);
    }
    if (deviceTimestamp.present) {
      map['device_timestamp'] = Variable<int>(deviceTimestamp.value);
    }
    if (rawPayload.present) {
      map['raw_payload'] = Variable<String>(rawPayload.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MeasurementsCompanion(')
          ..write('uuid: $uuid, ')
          ..write('userId: $userId, ')
          ..write('measuredAtUtc: $measuredAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('sourceDeviceId: $sourceDeviceId, ')
          ..write('captureSource: $captureSource, ')
          ..write('evaluationSource: $evaluationSource, ')
          ..write('weightKg: $weightKg, ')
          ..write('bmi: $bmi, ')
          ..write('fatPercent: $fatPercent, ')
          ..write('fatMassKg: $fatMassKg, ')
          ..write('muscleMassKg: $muscleMassKg, ')
          ..write('musclePercent: $musclePercent, ')
          ..write('fatFreeMassKg: $fatFreeMassKg, ')
          ..write('waterPercent: $waterPercent, ')
          ..write('waterMassKg: $waterMassKg, ')
          ..write('boneMassKg: $boneMassKg, ')
          ..write('bonePercent: $bonePercent, ')
          ..write('visceralFat: $visceralFat, ')
          ..write('proteinPercent: $proteinPercent, ')
          ..write('proteinMassKg: $proteinMassKg, ')
          ..write('bmrKcalDay: $bmrKcalDay, ')
          ..write('idealWeightKg: $idealWeightKg, ')
          ..write('heartRateBpm: $heartRateBpm, ')
          ..write('metabolicAgeYears: $metabolicAgeYears, ')
          ..write('bodyTypeCode: $bodyTypeCode, ')
          ..write('bodyTypeName: $bodyTypeName, ')
          ..write('bodyScore: $bodyScore, ')
          ..write('impedance50khzOhm: $impedance50khzOhm, ')
          ..write('impedance250khzOhm: $impedance250khzOhm, ')
          ..write('impedanceRatio: $impedanceRatio, ')
          ..write('isOutlier: $isOutlier, ')
          ..write('note: $note, ')
          ..write('frameCounter: $frameCounter, ')
          ..write('deviceTimestamp: $deviceTimestamp, ')
          ..write('rawPayload: $rawPayload, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MeasurementTagsTable extends MeasurementTags
    with TableInfo<$MeasurementTagsTable, MeasurementTag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MeasurementTagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _measurementUuidMeta = const VerificationMeta(
    'measurementUuid',
  );
  @override
  late final GeneratedColumn<String> measurementUuid = GeneratedColumn<String>(
    'measurement_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES measurements (uuid)',
    ),
  );
  static const VerificationMeta _tagMeta = const VerificationMeta('tag');
  @override
  late final GeneratedColumn<String> tag = GeneratedColumn<String>(
    'tag',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtUtcMeta = const VerificationMeta(
    'updatedAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAtUtc = GeneratedColumn<DateTime>(
    'updated_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtUtcMeta = const VerificationMeta(
    'deletedAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAtUtc = GeneratedColumn<DateTime>(
    'deleted_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    measurementUuid,
    tag,
    updatedAtUtc,
    deletedAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'measurement_tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<MeasurementTag> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('measurement_uuid')) {
      context.handle(
        _measurementUuidMeta,
        measurementUuid.isAcceptableOrUnknown(
          data['measurement_uuid']!,
          _measurementUuidMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_measurementUuidMeta);
    }
    if (data.containsKey('tag')) {
      context.handle(
        _tagMeta,
        tag.isAcceptableOrUnknown(data['tag']!, _tagMeta),
      );
    } else if (isInserting) {
      context.missing(_tagMeta);
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
        _updatedAtUtcMeta,
        updatedAtUtc.isAcceptableOrUnknown(
          data['updated_at_utc']!,
          _updatedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    if (data.containsKey('deleted_at_utc')) {
      context.handle(
        _deletedAtUtcMeta,
        deletedAtUtc.isAcceptableOrUnknown(
          data['deleted_at_utc']!,
          _deletedAtUtcMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {measurementUuid, tag};
  @override
  MeasurementTag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MeasurementTag(
      measurementUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}measurement_uuid'],
      )!,
      tag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tag'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at_utc'],
      )!,
      deletedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at_utc'],
      ),
    );
  }

  @override
  $MeasurementTagsTable createAlias(String alias) {
    return $MeasurementTagsTable(attachedDatabase, alias);
  }
}

class MeasurementTag extends DataClass implements Insertable<MeasurementTag> {
  final String measurementUuid;
  final String tag;
  final DateTime updatedAtUtc;
  final DateTime? deletedAtUtc;
  const MeasurementTag({
    required this.measurementUuid,
    required this.tag,
    required this.updatedAtUtc,
    this.deletedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['measurement_uuid'] = Variable<String>(measurementUuid);
    map['tag'] = Variable<String>(tag);
    map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc);
    if (!nullToAbsent || deletedAtUtc != null) {
      map['deleted_at_utc'] = Variable<DateTime>(deletedAtUtc);
    }
    return map;
  }

  MeasurementTagsCompanion toCompanion(bool nullToAbsent) {
    return MeasurementTagsCompanion(
      measurementUuid: Value(measurementUuid),
      tag: Value(tag),
      updatedAtUtc: Value(updatedAtUtc),
      deletedAtUtc: deletedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtUtc),
    );
  }

  factory MeasurementTag.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MeasurementTag(
      measurementUuid: serializer.fromJson<String>(json['measurementUuid']),
      tag: serializer.fromJson<String>(json['tag']),
      updatedAtUtc: serializer.fromJson<DateTime>(json['updatedAtUtc']),
      deletedAtUtc: serializer.fromJson<DateTime?>(json['deletedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'measurementUuid': serializer.toJson<String>(measurementUuid),
      'tag': serializer.toJson<String>(tag),
      'updatedAtUtc': serializer.toJson<DateTime>(updatedAtUtc),
      'deletedAtUtc': serializer.toJson<DateTime?>(deletedAtUtc),
    };
  }

  MeasurementTag copyWith({
    String? measurementUuid,
    String? tag,
    DateTime? updatedAtUtc,
    Value<DateTime?> deletedAtUtc = const Value.absent(),
  }) => MeasurementTag(
    measurementUuid: measurementUuid ?? this.measurementUuid,
    tag: tag ?? this.tag,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    deletedAtUtc: deletedAtUtc.present ? deletedAtUtc.value : this.deletedAtUtc,
  );
  MeasurementTag copyWithCompanion(MeasurementTagsCompanion data) {
    return MeasurementTag(
      measurementUuid: data.measurementUuid.present
          ? data.measurementUuid.value
          : this.measurementUuid,
      tag: data.tag.present ? data.tag.value : this.tag,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
      deletedAtUtc: data.deletedAtUtc.present
          ? data.deletedAtUtc.value
          : this.deletedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MeasurementTag(')
          ..write('measurementUuid: $measurementUuid, ')
          ..write('tag: $tag, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('deletedAtUtc: $deletedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(measurementUuid, tag, updatedAtUtc, deletedAtUtc);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MeasurementTag &&
          other.measurementUuid == this.measurementUuid &&
          other.tag == this.tag &&
          other.updatedAtUtc == this.updatedAtUtc &&
          other.deletedAtUtc == this.deletedAtUtc);
}

class MeasurementTagsCompanion extends UpdateCompanion<MeasurementTag> {
  final Value<String> measurementUuid;
  final Value<String> tag;
  final Value<DateTime> updatedAtUtc;
  final Value<DateTime?> deletedAtUtc;
  final Value<int> rowid;
  const MeasurementTagsCompanion({
    this.measurementUuid = const Value.absent(),
    this.tag = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MeasurementTagsCompanion.insert({
    required String measurementUuid,
    required String tag,
    required DateTime updatedAtUtc,
    this.deletedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : measurementUuid = Value(measurementUuid),
       tag = Value(tag),
       updatedAtUtc = Value(updatedAtUtc);
  static Insertable<MeasurementTag> custom({
    Expression<String>? measurementUuid,
    Expression<String>? tag,
    Expression<DateTime>? updatedAtUtc,
    Expression<DateTime>? deletedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (measurementUuid != null) 'measurement_uuid': measurementUuid,
      if (tag != null) 'tag': tag,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (deletedAtUtc != null) 'deleted_at_utc': deletedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MeasurementTagsCompanion copyWith({
    Value<String>? measurementUuid,
    Value<String>? tag,
    Value<DateTime>? updatedAtUtc,
    Value<DateTime?>? deletedAtUtc,
    Value<int>? rowid,
  }) {
    return MeasurementTagsCompanion(
      measurementUuid: measurementUuid ?? this.measurementUuid,
      tag: tag ?? this.tag,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      deletedAtUtc: deletedAtUtc ?? this.deletedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (measurementUuid.present) {
      map['measurement_uuid'] = Variable<String>(measurementUuid.value);
    }
    if (tag.present) {
      map['tag'] = Variable<String>(tag.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc.value);
    }
    if (deletedAtUtc.present) {
      map['deleted_at_utc'] = Variable<DateTime>(deletedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MeasurementTagsCompanion(')
          ..write('measurementUuid: $measurementUuid, ')
          ..write('tag: $tag, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncPeersTable extends SyncPeers
    with TableInfo<$SyncPeersTable, SyncPeer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncPeersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _peerDeviceIdMeta = const VerificationMeta(
    'peerDeviceId',
  );
  @override
  late final GeneratedColumn<String> peerDeviceId = GeneratedColumn<String>(
    'peer_device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastKnownIpMeta = const VerificationMeta(
    'lastKnownIp',
  );
  @override
  late final GeneratedColumn<String> lastKnownIp = GeneratedColumn<String>(
    'last_known_ip',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _portMeta = const VerificationMeta('port');
  @override
  late final GeneratedColumn<int> port = GeneratedColumn<int>(
    'port',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(41401),
  );
  static const VerificationMeta _lastSyncCursorUtcMeta = const VerificationMeta(
    'lastSyncCursorUtc',
  );
  @override
  late final GeneratedColumn<DateTime> lastSyncCursorUtc =
      GeneratedColumn<DateTime>(
        'last_sync_cursor_utc',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _pairedAtUtcMeta = const VerificationMeta(
    'pairedAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> pairedAtUtc = GeneratedColumn<DateTime>(
    'paired_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    peerDeviceId,
    displayName,
    lastKnownIp,
    port,
    lastSyncCursorUtc,
    pairedAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_peers';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncPeer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('peer_device_id')) {
      context.handle(
        _peerDeviceIdMeta,
        peerDeviceId.isAcceptableOrUnknown(
          data['peer_device_id']!,
          _peerDeviceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_peerDeviceIdMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('last_known_ip')) {
      context.handle(
        _lastKnownIpMeta,
        lastKnownIp.isAcceptableOrUnknown(
          data['last_known_ip']!,
          _lastKnownIpMeta,
        ),
      );
    }
    if (data.containsKey('port')) {
      context.handle(
        _portMeta,
        port.isAcceptableOrUnknown(data['port']!, _portMeta),
      );
    }
    if (data.containsKey('last_sync_cursor_utc')) {
      context.handle(
        _lastSyncCursorUtcMeta,
        lastSyncCursorUtc.isAcceptableOrUnknown(
          data['last_sync_cursor_utc']!,
          _lastSyncCursorUtcMeta,
        ),
      );
    }
    if (data.containsKey('paired_at_utc')) {
      context.handle(
        _pairedAtUtcMeta,
        pairedAtUtc.isAcceptableOrUnknown(
          data['paired_at_utc']!,
          _pairedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_pairedAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {peerDeviceId};
  @override
  SyncPeer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncPeer(
      peerDeviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}peer_device_id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      lastKnownIp: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_known_ip'],
      ),
      port: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}port'],
      )!,
      lastSyncCursorUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_sync_cursor_utc'],
      ),
      pairedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}paired_at_utc'],
      )!,
    );
  }

  @override
  $SyncPeersTable createAlias(String alias) {
    return $SyncPeersTable(attachedDatabase, alias);
  }
}

class SyncPeer extends DataClass implements Insertable<SyncPeer> {
  final String peerDeviceId;
  final String displayName;
  final String? lastKnownIp;
  final int port;
  final DateTime? lastSyncCursorUtc;
  final DateTime pairedAtUtc;
  const SyncPeer({
    required this.peerDeviceId,
    required this.displayName,
    this.lastKnownIp,
    required this.port,
    this.lastSyncCursorUtc,
    required this.pairedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['peer_device_id'] = Variable<String>(peerDeviceId);
    map['display_name'] = Variable<String>(displayName);
    if (!nullToAbsent || lastKnownIp != null) {
      map['last_known_ip'] = Variable<String>(lastKnownIp);
    }
    map['port'] = Variable<int>(port);
    if (!nullToAbsent || lastSyncCursorUtc != null) {
      map['last_sync_cursor_utc'] = Variable<DateTime>(lastSyncCursorUtc);
    }
    map['paired_at_utc'] = Variable<DateTime>(pairedAtUtc);
    return map;
  }

  SyncPeersCompanion toCompanion(bool nullToAbsent) {
    return SyncPeersCompanion(
      peerDeviceId: Value(peerDeviceId),
      displayName: Value(displayName),
      lastKnownIp: lastKnownIp == null && nullToAbsent
          ? const Value.absent()
          : Value(lastKnownIp),
      port: Value(port),
      lastSyncCursorUtc: lastSyncCursorUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncCursorUtc),
      pairedAtUtc: Value(pairedAtUtc),
    );
  }

  factory SyncPeer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncPeer(
      peerDeviceId: serializer.fromJson<String>(json['peerDeviceId']),
      displayName: serializer.fromJson<String>(json['displayName']),
      lastKnownIp: serializer.fromJson<String?>(json['lastKnownIp']),
      port: serializer.fromJson<int>(json['port']),
      lastSyncCursorUtc: serializer.fromJson<DateTime?>(
        json['lastSyncCursorUtc'],
      ),
      pairedAtUtc: serializer.fromJson<DateTime>(json['pairedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'peerDeviceId': serializer.toJson<String>(peerDeviceId),
      'displayName': serializer.toJson<String>(displayName),
      'lastKnownIp': serializer.toJson<String?>(lastKnownIp),
      'port': serializer.toJson<int>(port),
      'lastSyncCursorUtc': serializer.toJson<DateTime?>(lastSyncCursorUtc),
      'pairedAtUtc': serializer.toJson<DateTime>(pairedAtUtc),
    };
  }

  SyncPeer copyWith({
    String? peerDeviceId,
    String? displayName,
    Value<String?> lastKnownIp = const Value.absent(),
    int? port,
    Value<DateTime?> lastSyncCursorUtc = const Value.absent(),
    DateTime? pairedAtUtc,
  }) => SyncPeer(
    peerDeviceId: peerDeviceId ?? this.peerDeviceId,
    displayName: displayName ?? this.displayName,
    lastKnownIp: lastKnownIp.present ? lastKnownIp.value : this.lastKnownIp,
    port: port ?? this.port,
    lastSyncCursorUtc: lastSyncCursorUtc.present
        ? lastSyncCursorUtc.value
        : this.lastSyncCursorUtc,
    pairedAtUtc: pairedAtUtc ?? this.pairedAtUtc,
  );
  SyncPeer copyWithCompanion(SyncPeersCompanion data) {
    return SyncPeer(
      peerDeviceId: data.peerDeviceId.present
          ? data.peerDeviceId.value
          : this.peerDeviceId,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      lastKnownIp: data.lastKnownIp.present
          ? data.lastKnownIp.value
          : this.lastKnownIp,
      port: data.port.present ? data.port.value : this.port,
      lastSyncCursorUtc: data.lastSyncCursorUtc.present
          ? data.lastSyncCursorUtc.value
          : this.lastSyncCursorUtc,
      pairedAtUtc: data.pairedAtUtc.present
          ? data.pairedAtUtc.value
          : this.pairedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncPeer(')
          ..write('peerDeviceId: $peerDeviceId, ')
          ..write('displayName: $displayName, ')
          ..write('lastKnownIp: $lastKnownIp, ')
          ..write('port: $port, ')
          ..write('lastSyncCursorUtc: $lastSyncCursorUtc, ')
          ..write('pairedAtUtc: $pairedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    peerDeviceId,
    displayName,
    lastKnownIp,
    port,
    lastSyncCursorUtc,
    pairedAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncPeer &&
          other.peerDeviceId == this.peerDeviceId &&
          other.displayName == this.displayName &&
          other.lastKnownIp == this.lastKnownIp &&
          other.port == this.port &&
          other.lastSyncCursorUtc == this.lastSyncCursorUtc &&
          other.pairedAtUtc == this.pairedAtUtc);
}

class SyncPeersCompanion extends UpdateCompanion<SyncPeer> {
  final Value<String> peerDeviceId;
  final Value<String> displayName;
  final Value<String?> lastKnownIp;
  final Value<int> port;
  final Value<DateTime?> lastSyncCursorUtc;
  final Value<DateTime> pairedAtUtc;
  final Value<int> rowid;
  const SyncPeersCompanion({
    this.peerDeviceId = const Value.absent(),
    this.displayName = const Value.absent(),
    this.lastKnownIp = const Value.absent(),
    this.port = const Value.absent(),
    this.lastSyncCursorUtc = const Value.absent(),
    this.pairedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncPeersCompanion.insert({
    required String peerDeviceId,
    required String displayName,
    this.lastKnownIp = const Value.absent(),
    this.port = const Value.absent(),
    this.lastSyncCursorUtc = const Value.absent(),
    required DateTime pairedAtUtc,
    this.rowid = const Value.absent(),
  }) : peerDeviceId = Value(peerDeviceId),
       displayName = Value(displayName),
       pairedAtUtc = Value(pairedAtUtc);
  static Insertable<SyncPeer> custom({
    Expression<String>? peerDeviceId,
    Expression<String>? displayName,
    Expression<String>? lastKnownIp,
    Expression<int>? port,
    Expression<DateTime>? lastSyncCursorUtc,
    Expression<DateTime>? pairedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (peerDeviceId != null) 'peer_device_id': peerDeviceId,
      if (displayName != null) 'display_name': displayName,
      if (lastKnownIp != null) 'last_known_ip': lastKnownIp,
      if (port != null) 'port': port,
      if (lastSyncCursorUtc != null) 'last_sync_cursor_utc': lastSyncCursorUtc,
      if (pairedAtUtc != null) 'paired_at_utc': pairedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncPeersCompanion copyWith({
    Value<String>? peerDeviceId,
    Value<String>? displayName,
    Value<String?>? lastKnownIp,
    Value<int>? port,
    Value<DateTime?>? lastSyncCursorUtc,
    Value<DateTime>? pairedAtUtc,
    Value<int>? rowid,
  }) {
    return SyncPeersCompanion(
      peerDeviceId: peerDeviceId ?? this.peerDeviceId,
      displayName: displayName ?? this.displayName,
      lastKnownIp: lastKnownIp ?? this.lastKnownIp,
      port: port ?? this.port,
      lastSyncCursorUtc: lastSyncCursorUtc ?? this.lastSyncCursorUtc,
      pairedAtUtc: pairedAtUtc ?? this.pairedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (peerDeviceId.present) {
      map['peer_device_id'] = Variable<String>(peerDeviceId.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (lastKnownIp.present) {
      map['last_known_ip'] = Variable<String>(lastKnownIp.value);
    }
    if (port.present) {
      map['port'] = Variable<int>(port.value);
    }
    if (lastSyncCursorUtc.present) {
      map['last_sync_cursor_utc'] = Variable<DateTime>(lastSyncCursorUtc.value);
    }
    if (pairedAtUtc.present) {
      map['paired_at_utc'] = Variable<DateTime>(pairedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncPeersCompanion(')
          ..write('peerDeviceId: $peerDeviceId, ')
          ..write('displayName: $displayName, ')
          ..write('lastKnownIp: $lastKnownIp, ')
          ..write('port: $port, ')
          ..write('lastSyncCursorUtc: $lastSyncCursorUtc, ')
          ..write('pairedAtUtc: $pairedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncOutboxTable extends SyncOutbox
    with TableInfo<$SyncOutboxTable, SyncOutboxData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncOutboxTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<String> target = GeneratedColumn<String>(
    'target',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityTypeMeta = const VerificationMeta(
    'entityType',
  );
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
    'entity_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityUuidMeta = const VerificationMeta(
    'entityUuid',
  );
  @override
  late final GeneratedColumn<String> entityUuid = GeneratedColumn<String>(
    'entity_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _operationMeta = const VerificationMeta(
    'operation',
  );
  @override
  late final GeneratedColumn<String> operation = GeneratedColumn<String>(
    'operation',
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
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _retryCountMeta = const VerificationMeta(
    'retryCount',
  );
  @override
  late final GeneratedColumn<int> retryCount = GeneratedColumn<int>(
    'retry_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _nextRetryAtUtcMeta = const VerificationMeta(
    'nextRetryAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> nextRetryAtUtc =
      GeneratedColumn<DateTime>(
        'next_retry_at_utc',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    target,
    entityType,
    entityUuid,
    operation,
    status,
    retryCount,
    nextRetryAtUtc,
    lastError,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_outbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncOutboxData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    } else if (isInserting) {
      context.missing(_targetMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
        _entityTypeMeta,
        entityType.isAcceptableOrUnknown(data['entity_type']!, _entityTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_uuid')) {
      context.handle(
        _entityUuidMeta,
        entityUuid.isAcceptableOrUnknown(data['entity_uuid']!, _entityUuidMeta),
      );
    } else if (isInserting) {
      context.missing(_entityUuidMeta);
    }
    if (data.containsKey('operation')) {
      context.handle(
        _operationMeta,
        operation.isAcceptableOrUnknown(data['operation']!, _operationMeta),
      );
    } else if (isInserting) {
      context.missing(_operationMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('retry_count')) {
      context.handle(
        _retryCountMeta,
        retryCount.isAcceptableOrUnknown(data['retry_count']!, _retryCountMeta),
      );
    }
    if (data.containsKey('next_retry_at_utc')) {
      context.handle(
        _nextRetryAtUtcMeta,
        nextRetryAtUtc.isAcceptableOrUnknown(
          data['next_retry_at_utc']!,
          _nextRetryAtUtcMeta,
        ),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncOutboxData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncOutboxData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target'],
      )!,
      entityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_type'],
      )!,
      entityUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_uuid'],
      )!,
      operation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      retryCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}retry_count'],
      )!,
      nextRetryAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_retry_at_utc'],
      ),
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
    );
  }

  @override
  $SyncOutboxTable createAlias(String alias) {
    return $SyncOutboxTable(attachedDatabase, alias);
  }
}

class SyncOutboxData extends DataClass implements Insertable<SyncOutboxData> {
  final int id;
  final String target;
  final String entityType;
  final String entityUuid;
  final String operation;
  final String status;
  final int retryCount;
  final DateTime? nextRetryAtUtc;
  final String? lastError;
  const SyncOutboxData({
    required this.id,
    required this.target,
    required this.entityType,
    required this.entityUuid,
    required this.operation,
    required this.status,
    required this.retryCount,
    this.nextRetryAtUtc,
    this.lastError,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['target'] = Variable<String>(target);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_uuid'] = Variable<String>(entityUuid);
    map['operation'] = Variable<String>(operation);
    map['status'] = Variable<String>(status);
    map['retry_count'] = Variable<int>(retryCount);
    if (!nullToAbsent || nextRetryAtUtc != null) {
      map['next_retry_at_utc'] = Variable<DateTime>(nextRetryAtUtc);
    }
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    return map;
  }

  SyncOutboxCompanion toCompanion(bool nullToAbsent) {
    return SyncOutboxCompanion(
      id: Value(id),
      target: Value(target),
      entityType: Value(entityType),
      entityUuid: Value(entityUuid),
      operation: Value(operation),
      status: Value(status),
      retryCount: Value(retryCount),
      nextRetryAtUtc: nextRetryAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(nextRetryAtUtc),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
    );
  }

  factory SyncOutboxData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncOutboxData(
      id: serializer.fromJson<int>(json['id']),
      target: serializer.fromJson<String>(json['target']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityUuid: serializer.fromJson<String>(json['entityUuid']),
      operation: serializer.fromJson<String>(json['operation']),
      status: serializer.fromJson<String>(json['status']),
      retryCount: serializer.fromJson<int>(json['retryCount']),
      nextRetryAtUtc: serializer.fromJson<DateTime?>(json['nextRetryAtUtc']),
      lastError: serializer.fromJson<String?>(json['lastError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'target': serializer.toJson<String>(target),
      'entityType': serializer.toJson<String>(entityType),
      'entityUuid': serializer.toJson<String>(entityUuid),
      'operation': serializer.toJson<String>(operation),
      'status': serializer.toJson<String>(status),
      'retryCount': serializer.toJson<int>(retryCount),
      'nextRetryAtUtc': serializer.toJson<DateTime?>(nextRetryAtUtc),
      'lastError': serializer.toJson<String?>(lastError),
    };
  }

  SyncOutboxData copyWith({
    int? id,
    String? target,
    String? entityType,
    String? entityUuid,
    String? operation,
    String? status,
    int? retryCount,
    Value<DateTime?> nextRetryAtUtc = const Value.absent(),
    Value<String?> lastError = const Value.absent(),
  }) => SyncOutboxData(
    id: id ?? this.id,
    target: target ?? this.target,
    entityType: entityType ?? this.entityType,
    entityUuid: entityUuid ?? this.entityUuid,
    operation: operation ?? this.operation,
    status: status ?? this.status,
    retryCount: retryCount ?? this.retryCount,
    nextRetryAtUtc: nextRetryAtUtc.present
        ? nextRetryAtUtc.value
        : this.nextRetryAtUtc,
    lastError: lastError.present ? lastError.value : this.lastError,
  );
  SyncOutboxData copyWithCompanion(SyncOutboxCompanion data) {
    return SyncOutboxData(
      id: data.id.present ? data.id.value : this.id,
      target: data.target.present ? data.target.value : this.target,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      entityUuid: data.entityUuid.present
          ? data.entityUuid.value
          : this.entityUuid,
      operation: data.operation.present ? data.operation.value : this.operation,
      status: data.status.present ? data.status.value : this.status,
      retryCount: data.retryCount.present
          ? data.retryCount.value
          : this.retryCount,
      nextRetryAtUtc: data.nextRetryAtUtc.present
          ? data.nextRetryAtUtc.value
          : this.nextRetryAtUtc,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxData(')
          ..write('id: $id, ')
          ..write('target: $target, ')
          ..write('entityType: $entityType, ')
          ..write('entityUuid: $entityUuid, ')
          ..write('operation: $operation, ')
          ..write('status: $status, ')
          ..write('retryCount: $retryCount, ')
          ..write('nextRetryAtUtc: $nextRetryAtUtc, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    target,
    entityType,
    entityUuid,
    operation,
    status,
    retryCount,
    nextRetryAtUtc,
    lastError,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncOutboxData &&
          other.id == this.id &&
          other.target == this.target &&
          other.entityType == this.entityType &&
          other.entityUuid == this.entityUuid &&
          other.operation == this.operation &&
          other.status == this.status &&
          other.retryCount == this.retryCount &&
          other.nextRetryAtUtc == this.nextRetryAtUtc &&
          other.lastError == this.lastError);
}

class SyncOutboxCompanion extends UpdateCompanion<SyncOutboxData> {
  final Value<int> id;
  final Value<String> target;
  final Value<String> entityType;
  final Value<String> entityUuid;
  final Value<String> operation;
  final Value<String> status;
  final Value<int> retryCount;
  final Value<DateTime?> nextRetryAtUtc;
  final Value<String?> lastError;
  const SyncOutboxCompanion({
    this.id = const Value.absent(),
    this.target = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityUuid = const Value.absent(),
    this.operation = const Value.absent(),
    this.status = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.nextRetryAtUtc = const Value.absent(),
    this.lastError = const Value.absent(),
  });
  SyncOutboxCompanion.insert({
    this.id = const Value.absent(),
    required String target,
    required String entityType,
    required String entityUuid,
    required String operation,
    this.status = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.nextRetryAtUtc = const Value.absent(),
    this.lastError = const Value.absent(),
  }) : target = Value(target),
       entityType = Value(entityType),
       entityUuid = Value(entityUuid),
       operation = Value(operation);
  static Insertable<SyncOutboxData> custom({
    Expression<int>? id,
    Expression<String>? target,
    Expression<String>? entityType,
    Expression<String>? entityUuid,
    Expression<String>? operation,
    Expression<String>? status,
    Expression<int>? retryCount,
    Expression<DateTime>? nextRetryAtUtc,
    Expression<String>? lastError,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (target != null) 'target': target,
      if (entityType != null) 'entity_type': entityType,
      if (entityUuid != null) 'entity_uuid': entityUuid,
      if (operation != null) 'operation': operation,
      if (status != null) 'status': status,
      if (retryCount != null) 'retry_count': retryCount,
      if (nextRetryAtUtc != null) 'next_retry_at_utc': nextRetryAtUtc,
      if (lastError != null) 'last_error': lastError,
    });
  }

  SyncOutboxCompanion copyWith({
    Value<int>? id,
    Value<String>? target,
    Value<String>? entityType,
    Value<String>? entityUuid,
    Value<String>? operation,
    Value<String>? status,
    Value<int>? retryCount,
    Value<DateTime?>? nextRetryAtUtc,
    Value<String?>? lastError,
  }) {
    return SyncOutboxCompanion(
      id: id ?? this.id,
      target: target ?? this.target,
      entityType: entityType ?? this.entityType,
      entityUuid: entityUuid ?? this.entityUuid,
      operation: operation ?? this.operation,
      status: status ?? this.status,
      retryCount: retryCount ?? this.retryCount,
      nextRetryAtUtc: nextRetryAtUtc ?? this.nextRetryAtUtc,
      lastError: lastError ?? this.lastError,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (target.present) {
      map['target'] = Variable<String>(target.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityUuid.present) {
      map['entity_uuid'] = Variable<String>(entityUuid.value);
    }
    if (operation.present) {
      map['operation'] = Variable<String>(operation.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    if (nextRetryAtUtc.present) {
      map['next_retry_at_utc'] = Variable<DateTime>(nextRetryAtUtc.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxCompanion(')
          ..write('id: $id, ')
          ..write('target: $target, ')
          ..write('entityType: $entityType, ')
          ..write('entityUuid: $entityUuid, ')
          ..write('operation: $operation, ')
          ..write('status: $status, ')
          ..write('retryCount: $retryCount, ')
          ..write('nextRetryAtUtc: $nextRetryAtUtc, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }
}

class $DiagnosticLogsTable extends DiagnosticLogs
    with TableInfo<$DiagnosticLogsTable, DiagnosticLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DiagnosticLogsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _timestampUtcMeta = const VerificationMeta(
    'timestampUtc',
  );
  @override
  late final GeneratedColumn<DateTime> timestampUtc = GeneratedColumn<DateTime>(
    'timestamp_utc',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<String> level = GeneratedColumn<String>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _messageSanitizedMeta = const VerificationMeta(
    'messageSanitized',
  );
  @override
  late final GeneratedColumn<String> messageSanitized = GeneratedColumn<String>(
    'message_sanitized',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    timestampUtc,
    category,
    level,
    messageSanitized,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'diagnostic_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<DiagnosticLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('timestamp_utc')) {
      context.handle(
        _timestampUtcMeta,
        timestampUtc.isAcceptableOrUnknown(
          data['timestamp_utc']!,
          _timestampUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_timestampUtcMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    } else if (isInserting) {
      context.missing(_levelMeta);
    }
    if (data.containsKey('message_sanitized')) {
      context.handle(
        _messageSanitizedMeta,
        messageSanitized.isAcceptableOrUnknown(
          data['message_sanitized']!,
          _messageSanitizedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_messageSanitizedMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DiagnosticLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DiagnosticLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      timestampUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}timestamp_utc'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}level'],
      )!,
      messageSanitized: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message_sanitized'],
      )!,
    );
  }

  @override
  $DiagnosticLogsTable createAlias(String alias) {
    return $DiagnosticLogsTable(attachedDatabase, alias);
  }
}

class DiagnosticLog extends DataClass implements Insertable<DiagnosticLog> {
  final int id;
  final DateTime timestampUtc;
  final String category;
  final String level;
  final String messageSanitized;
  const DiagnosticLog({
    required this.id,
    required this.timestampUtc,
    required this.category,
    required this.level,
    required this.messageSanitized,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['timestamp_utc'] = Variable<DateTime>(timestampUtc);
    map['category'] = Variable<String>(category);
    map['level'] = Variable<String>(level);
    map['message_sanitized'] = Variable<String>(messageSanitized);
    return map;
  }

  DiagnosticLogsCompanion toCompanion(bool nullToAbsent) {
    return DiagnosticLogsCompanion(
      id: Value(id),
      timestampUtc: Value(timestampUtc),
      category: Value(category),
      level: Value(level),
      messageSanitized: Value(messageSanitized),
    );
  }

  factory DiagnosticLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DiagnosticLog(
      id: serializer.fromJson<int>(json['id']),
      timestampUtc: serializer.fromJson<DateTime>(json['timestampUtc']),
      category: serializer.fromJson<String>(json['category']),
      level: serializer.fromJson<String>(json['level']),
      messageSanitized: serializer.fromJson<String>(json['messageSanitized']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'timestampUtc': serializer.toJson<DateTime>(timestampUtc),
      'category': serializer.toJson<String>(category),
      'level': serializer.toJson<String>(level),
      'messageSanitized': serializer.toJson<String>(messageSanitized),
    };
  }

  DiagnosticLog copyWith({
    int? id,
    DateTime? timestampUtc,
    String? category,
    String? level,
    String? messageSanitized,
  }) => DiagnosticLog(
    id: id ?? this.id,
    timestampUtc: timestampUtc ?? this.timestampUtc,
    category: category ?? this.category,
    level: level ?? this.level,
    messageSanitized: messageSanitized ?? this.messageSanitized,
  );
  DiagnosticLog copyWithCompanion(DiagnosticLogsCompanion data) {
    return DiagnosticLog(
      id: data.id.present ? data.id.value : this.id,
      timestampUtc: data.timestampUtc.present
          ? data.timestampUtc.value
          : this.timestampUtc,
      category: data.category.present ? data.category.value : this.category,
      level: data.level.present ? data.level.value : this.level,
      messageSanitized: data.messageSanitized.present
          ? data.messageSanitized.value
          : this.messageSanitized,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DiagnosticLog(')
          ..write('id: $id, ')
          ..write('timestampUtc: $timestampUtc, ')
          ..write('category: $category, ')
          ..write('level: $level, ')
          ..write('messageSanitized: $messageSanitized')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, timestampUtc, category, level, messageSanitized);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DiagnosticLog &&
          other.id == this.id &&
          other.timestampUtc == this.timestampUtc &&
          other.category == this.category &&
          other.level == this.level &&
          other.messageSanitized == this.messageSanitized);
}

class DiagnosticLogsCompanion extends UpdateCompanion<DiagnosticLog> {
  final Value<int> id;
  final Value<DateTime> timestampUtc;
  final Value<String> category;
  final Value<String> level;
  final Value<String> messageSanitized;
  const DiagnosticLogsCompanion({
    this.id = const Value.absent(),
    this.timestampUtc = const Value.absent(),
    this.category = const Value.absent(),
    this.level = const Value.absent(),
    this.messageSanitized = const Value.absent(),
  });
  DiagnosticLogsCompanion.insert({
    this.id = const Value.absent(),
    required DateTime timestampUtc,
    required String category,
    required String level,
    required String messageSanitized,
  }) : timestampUtc = Value(timestampUtc),
       category = Value(category),
       level = Value(level),
       messageSanitized = Value(messageSanitized);
  static Insertable<DiagnosticLog> custom({
    Expression<int>? id,
    Expression<DateTime>? timestampUtc,
    Expression<String>? category,
    Expression<String>? level,
    Expression<String>? messageSanitized,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (timestampUtc != null) 'timestamp_utc': timestampUtc,
      if (category != null) 'category': category,
      if (level != null) 'level': level,
      if (messageSanitized != null) 'message_sanitized': messageSanitized,
    });
  }

  DiagnosticLogsCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? timestampUtc,
    Value<String>? category,
    Value<String>? level,
    Value<String>? messageSanitized,
  }) {
    return DiagnosticLogsCompanion(
      id: id ?? this.id,
      timestampUtc: timestampUtc ?? this.timestampUtc,
      category: category ?? this.category,
      level: level ?? this.level,
      messageSanitized: messageSanitized ?? this.messageSanitized,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (timestampUtc.present) {
      map['timestamp_utc'] = Variable<DateTime>(timestampUtc.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (level.present) {
      map['level'] = Variable<String>(level.value);
    }
    if (messageSanitized.present) {
      map['message_sanitized'] = Variable<String>(messageSanitized.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DiagnosticLogsCompanion(')
          ..write('id: $id, ')
          ..write('timestampUtc: $timestampUtc, ')
          ..write('category: $category, ')
          ..write('level: $level, ')
          ..write('messageSanitized: $messageSanitized')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtUtcMeta = const VerificationMeta(
    'updatedAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAtUtc = GeneratedColumn<DateTime>(
    'updated_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value, updatedAtUtc];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
        _updatedAtUtcMeta,
        updatedAtUtc.isAcceptableOrUnknown(
          data['updated_at_utc']!,
          _updatedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSetting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at_utc'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSetting extends DataClass implements Insertable<AppSetting> {
  final String key;
  final String value;
  final DateTime updatedAtUtc;
  const AppSetting({
    required this.key,
    required this.value,
    required this.updatedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      key: Value(key),
      value: Value(value),
      updatedAtUtc: Value(updatedAtUtc),
    );
  }

  factory AppSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSetting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
      updatedAtUtc: serializer.fromJson<DateTime>(json['updatedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
      'updatedAtUtc': serializer.toJson<DateTime>(updatedAtUtc),
    };
  }

  AppSetting copyWith({String? key, String? value, DateTime? updatedAtUtc}) =>
      AppSetting(
        key: key ?? this.key,
        value: value ?? this.value,
        updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      );
  AppSetting copyWithCompanion(AppSettingsCompanion data) {
    return AppSetting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSetting(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAtUtc: $updatedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value, updatedAtUtc);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSetting &&
          other.key == this.key &&
          other.value == this.value &&
          other.updatedAtUtc == this.updatedAtUtc);
}

class AppSettingsCompanion extends UpdateCompanion<AppSetting> {
  final Value<String> key;
  final Value<String> value;
  final Value<DateTime> updatedAtUtc;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    required String key,
    required String value,
    required DateTime updatedAtUtc,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value),
       updatedAtUtc = Value(updatedAtUtc);
  static Insertable<AppSetting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<DateTime>? updatedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<DateTime>? updatedAtUtc,
    Value<int>? rowid,
  }) {
    return AppSettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BodyTapeMeasurementsTable extends BodyTapeMeasurements
    with TableInfo<$BodyTapeMeasurementsTable, BodyTapeMeasurementRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BodyTapeMeasurementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES user_profiles (uuid)',
    ),
  );
  static const VerificationMeta _measuredAtUtcMeta = const VerificationMeta(
    'measuredAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> measuredAtUtc =
      GeneratedColumn<DateTime>(
        'measured_at_utc',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _updatedAtUtcMeta = const VerificationMeta(
    'updatedAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAtUtc = GeneratedColumn<DateTime>(
    'updated_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtUtcMeta = const VerificationMeta(
    'deletedAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAtUtc = GeneratedColumn<DateTime>(
    'deleted_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _chestCmMeta = const VerificationMeta(
    'chestCm',
  );
  @override
  late final GeneratedColumn<double> chestCm = GeneratedColumn<double>(
    'chest_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _waistCmMeta = const VerificationMeta(
    'waistCm',
  );
  @override
  late final GeneratedColumn<double> waistCm = GeneratedColumn<double>(
    'waist_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hipsCmMeta = const VerificationMeta('hipsCm');
  @override
  late final GeneratedColumn<double> hipsCm = GeneratedColumn<double>(
    'hips_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _thighCmMeta = const VerificationMeta(
    'thighCm',
  );
  @override
  late final GeneratedColumn<double> thighCm = GeneratedColumn<double>(
    'thigh_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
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
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    userId,
    measuredAtUtc,
    updatedAtUtc,
    deletedAtUtc,
    chestCm,
    waistCm,
    hipsCm,
    thighCm,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'body_tape_measurements';
  @override
  VerificationContext validateIntegrity(
    Insertable<BodyTapeMeasurementRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('measured_at_utc')) {
      context.handle(
        _measuredAtUtcMeta,
        measuredAtUtc.isAcceptableOrUnknown(
          data['measured_at_utc']!,
          _measuredAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_measuredAtUtcMeta);
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
        _updatedAtUtcMeta,
        updatedAtUtc.isAcceptableOrUnknown(
          data['updated_at_utc']!,
          _updatedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    if (data.containsKey('deleted_at_utc')) {
      context.handle(
        _deletedAtUtcMeta,
        deletedAtUtc.isAcceptableOrUnknown(
          data['deleted_at_utc']!,
          _deletedAtUtcMeta,
        ),
      );
    }
    if (data.containsKey('chest_cm')) {
      context.handle(
        _chestCmMeta,
        chestCm.isAcceptableOrUnknown(data['chest_cm']!, _chestCmMeta),
      );
    }
    if (data.containsKey('waist_cm')) {
      context.handle(
        _waistCmMeta,
        waistCm.isAcceptableOrUnknown(data['waist_cm']!, _waistCmMeta),
      );
    }
    if (data.containsKey('hips_cm')) {
      context.handle(
        _hipsCmMeta,
        hipsCm.isAcceptableOrUnknown(data['hips_cm']!, _hipsCmMeta),
      );
    }
    if (data.containsKey('thigh_cm')) {
      context.handle(
        _thighCmMeta,
        thighCm.isAcceptableOrUnknown(data['thigh_cm']!, _thighCmMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uuid};
  @override
  BodyTapeMeasurementRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BodyTapeMeasurementRow(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      measuredAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}measured_at_utc'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at_utc'],
      )!,
      deletedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at_utc'],
      ),
      chestCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}chest_cm'],
      ),
      waistCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}waist_cm'],
      ),
      hipsCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}hips_cm'],
      ),
      thighCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}thigh_cm'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $BodyTapeMeasurementsTable createAlias(String alias) {
    return $BodyTapeMeasurementsTable(attachedDatabase, alias);
  }
}

class BodyTapeMeasurementRow extends DataClass
    implements Insertable<BodyTapeMeasurementRow> {
  final String uuid;
  final String userId;
  final DateTime measuredAtUtc;
  final DateTime updatedAtUtc;
  final DateTime? deletedAtUtc;
  final double? chestCm;
  final double? waistCm;
  final double? hipsCm;
  final double? thighCm;
  final String? note;
  const BodyTapeMeasurementRow({
    required this.uuid,
    required this.userId,
    required this.measuredAtUtc,
    required this.updatedAtUtc,
    this.deletedAtUtc,
    this.chestCm,
    this.waistCm,
    this.hipsCm,
    this.thighCm,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['user_id'] = Variable<String>(userId);
    map['measured_at_utc'] = Variable<DateTime>(measuredAtUtc);
    map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc);
    if (!nullToAbsent || deletedAtUtc != null) {
      map['deleted_at_utc'] = Variable<DateTime>(deletedAtUtc);
    }
    if (!nullToAbsent || chestCm != null) {
      map['chest_cm'] = Variable<double>(chestCm);
    }
    if (!nullToAbsent || waistCm != null) {
      map['waist_cm'] = Variable<double>(waistCm);
    }
    if (!nullToAbsent || hipsCm != null) {
      map['hips_cm'] = Variable<double>(hipsCm);
    }
    if (!nullToAbsent || thighCm != null) {
      map['thigh_cm'] = Variable<double>(thighCm);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  BodyTapeMeasurementsCompanion toCompanion(bool nullToAbsent) {
    return BodyTapeMeasurementsCompanion(
      uuid: Value(uuid),
      userId: Value(userId),
      measuredAtUtc: Value(measuredAtUtc),
      updatedAtUtc: Value(updatedAtUtc),
      deletedAtUtc: deletedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtUtc),
      chestCm: chestCm == null && nullToAbsent
          ? const Value.absent()
          : Value(chestCm),
      waistCm: waistCm == null && nullToAbsent
          ? const Value.absent()
          : Value(waistCm),
      hipsCm: hipsCm == null && nullToAbsent
          ? const Value.absent()
          : Value(hipsCm),
      thighCm: thighCm == null && nullToAbsent
          ? const Value.absent()
          : Value(thighCm),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory BodyTapeMeasurementRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BodyTapeMeasurementRow(
      uuid: serializer.fromJson<String>(json['uuid']),
      userId: serializer.fromJson<String>(json['userId']),
      measuredAtUtc: serializer.fromJson<DateTime>(json['measuredAtUtc']),
      updatedAtUtc: serializer.fromJson<DateTime>(json['updatedAtUtc']),
      deletedAtUtc: serializer.fromJson<DateTime?>(json['deletedAtUtc']),
      chestCm: serializer.fromJson<double?>(json['chestCm']),
      waistCm: serializer.fromJson<double?>(json['waistCm']),
      hipsCm: serializer.fromJson<double?>(json['hipsCm']),
      thighCm: serializer.fromJson<double?>(json['thighCm']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'userId': serializer.toJson<String>(userId),
      'measuredAtUtc': serializer.toJson<DateTime>(measuredAtUtc),
      'updatedAtUtc': serializer.toJson<DateTime>(updatedAtUtc),
      'deletedAtUtc': serializer.toJson<DateTime?>(deletedAtUtc),
      'chestCm': serializer.toJson<double?>(chestCm),
      'waistCm': serializer.toJson<double?>(waistCm),
      'hipsCm': serializer.toJson<double?>(hipsCm),
      'thighCm': serializer.toJson<double?>(thighCm),
      'note': serializer.toJson<String?>(note),
    };
  }

  BodyTapeMeasurementRow copyWith({
    String? uuid,
    String? userId,
    DateTime? measuredAtUtc,
    DateTime? updatedAtUtc,
    Value<DateTime?> deletedAtUtc = const Value.absent(),
    Value<double?> chestCm = const Value.absent(),
    Value<double?> waistCm = const Value.absent(),
    Value<double?> hipsCm = const Value.absent(),
    Value<double?> thighCm = const Value.absent(),
    Value<String?> note = const Value.absent(),
  }) => BodyTapeMeasurementRow(
    uuid: uuid ?? this.uuid,
    userId: userId ?? this.userId,
    measuredAtUtc: measuredAtUtc ?? this.measuredAtUtc,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    deletedAtUtc: deletedAtUtc.present ? deletedAtUtc.value : this.deletedAtUtc,
    chestCm: chestCm.present ? chestCm.value : this.chestCm,
    waistCm: waistCm.present ? waistCm.value : this.waistCm,
    hipsCm: hipsCm.present ? hipsCm.value : this.hipsCm,
    thighCm: thighCm.present ? thighCm.value : this.thighCm,
    note: note.present ? note.value : this.note,
  );
  BodyTapeMeasurementRow copyWithCompanion(BodyTapeMeasurementsCompanion data) {
    return BodyTapeMeasurementRow(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      userId: data.userId.present ? data.userId.value : this.userId,
      measuredAtUtc: data.measuredAtUtc.present
          ? data.measuredAtUtc.value
          : this.measuredAtUtc,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
      deletedAtUtc: data.deletedAtUtc.present
          ? data.deletedAtUtc.value
          : this.deletedAtUtc,
      chestCm: data.chestCm.present ? data.chestCm.value : this.chestCm,
      waistCm: data.waistCm.present ? data.waistCm.value : this.waistCm,
      hipsCm: data.hipsCm.present ? data.hipsCm.value : this.hipsCm,
      thighCm: data.thighCm.present ? data.thighCm.value : this.thighCm,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BodyTapeMeasurementRow(')
          ..write('uuid: $uuid, ')
          ..write('userId: $userId, ')
          ..write('measuredAtUtc: $measuredAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('chestCm: $chestCm, ')
          ..write('waistCm: $waistCm, ')
          ..write('hipsCm: $hipsCm, ')
          ..write('thighCm: $thighCm, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    uuid,
    userId,
    measuredAtUtc,
    updatedAtUtc,
    deletedAtUtc,
    chestCm,
    waistCm,
    hipsCm,
    thighCm,
    note,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BodyTapeMeasurementRow &&
          other.uuid == this.uuid &&
          other.userId == this.userId &&
          other.measuredAtUtc == this.measuredAtUtc &&
          other.updatedAtUtc == this.updatedAtUtc &&
          other.deletedAtUtc == this.deletedAtUtc &&
          other.chestCm == this.chestCm &&
          other.waistCm == this.waistCm &&
          other.hipsCm == this.hipsCm &&
          other.thighCm == this.thighCm &&
          other.note == this.note);
}

class BodyTapeMeasurementsCompanion
    extends UpdateCompanion<BodyTapeMeasurementRow> {
  final Value<String> uuid;
  final Value<String> userId;
  final Value<DateTime> measuredAtUtc;
  final Value<DateTime> updatedAtUtc;
  final Value<DateTime?> deletedAtUtc;
  final Value<double?> chestCm;
  final Value<double?> waistCm;
  final Value<double?> hipsCm;
  final Value<double?> thighCm;
  final Value<String?> note;
  final Value<int> rowid;
  const BodyTapeMeasurementsCompanion({
    this.uuid = const Value.absent(),
    this.userId = const Value.absent(),
    this.measuredAtUtc = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.deletedAtUtc = const Value.absent(),
    this.chestCm = const Value.absent(),
    this.waistCm = const Value.absent(),
    this.hipsCm = const Value.absent(),
    this.thighCm = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BodyTapeMeasurementsCompanion.insert({
    required String uuid,
    required String userId,
    required DateTime measuredAtUtc,
    required DateTime updatedAtUtc,
    this.deletedAtUtc = const Value.absent(),
    this.chestCm = const Value.absent(),
    this.waistCm = const Value.absent(),
    this.hipsCm = const Value.absent(),
    this.thighCm = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : uuid = Value(uuid),
       userId = Value(userId),
       measuredAtUtc = Value(measuredAtUtc),
       updatedAtUtc = Value(updatedAtUtc);
  static Insertable<BodyTapeMeasurementRow> custom({
    Expression<String>? uuid,
    Expression<String>? userId,
    Expression<DateTime>? measuredAtUtc,
    Expression<DateTime>? updatedAtUtc,
    Expression<DateTime>? deletedAtUtc,
    Expression<double>? chestCm,
    Expression<double>? waistCm,
    Expression<double>? hipsCm,
    Expression<double>? thighCm,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (userId != null) 'user_id': userId,
      if (measuredAtUtc != null) 'measured_at_utc': measuredAtUtc,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (deletedAtUtc != null) 'deleted_at_utc': deletedAtUtc,
      if (chestCm != null) 'chest_cm': chestCm,
      if (waistCm != null) 'waist_cm': waistCm,
      if (hipsCm != null) 'hips_cm': hipsCm,
      if (thighCm != null) 'thigh_cm': thighCm,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BodyTapeMeasurementsCompanion copyWith({
    Value<String>? uuid,
    Value<String>? userId,
    Value<DateTime>? measuredAtUtc,
    Value<DateTime>? updatedAtUtc,
    Value<DateTime?>? deletedAtUtc,
    Value<double?>? chestCm,
    Value<double?>? waistCm,
    Value<double?>? hipsCm,
    Value<double?>? thighCm,
    Value<String?>? note,
    Value<int>? rowid,
  }) {
    return BodyTapeMeasurementsCompanion(
      uuid: uuid ?? this.uuid,
      userId: userId ?? this.userId,
      measuredAtUtc: measuredAtUtc ?? this.measuredAtUtc,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      deletedAtUtc: deletedAtUtc ?? this.deletedAtUtc,
      chestCm: chestCm ?? this.chestCm,
      waistCm: waistCm ?? this.waistCm,
      hipsCm: hipsCm ?? this.hipsCm,
      thighCm: thighCm ?? this.thighCm,
      note: note ?? this.note,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (measuredAtUtc.present) {
      map['measured_at_utc'] = Variable<DateTime>(measuredAtUtc.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<DateTime>(updatedAtUtc.value);
    }
    if (deletedAtUtc.present) {
      map['deleted_at_utc'] = Variable<DateTime>(deletedAtUtc.value);
    }
    if (chestCm.present) {
      map['chest_cm'] = Variable<double>(chestCm.value);
    }
    if (waistCm.present) {
      map['waist_cm'] = Variable<double>(waistCm.value);
    }
    if (hipsCm.present) {
      map['hips_cm'] = Variable<double>(hipsCm.value);
    }
    if (thighCm.present) {
      map['thigh_cm'] = Variable<double>(thighCm.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BodyTapeMeasurementsCompanion(')
          ..write('uuid: $uuid, ')
          ..write('userId: $userId, ')
          ..write('measuredAtUtc: $measuredAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('deletedAtUtc: $deletedAtUtc, ')
          ..write('chestCm: $chestCm, ')
          ..write('waistCm: $waistCm, ')
          ..write('hipsCm: $hipsCm, ')
          ..write('thighCm: $thighCm, ')
          ..write('note: $note, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $UserProfilesTable userProfiles = $UserProfilesTable(this);
  late final $MeasurementsTable measurements = $MeasurementsTable(this);
  late final $MeasurementTagsTable measurementTags = $MeasurementTagsTable(
    this,
  );
  late final $SyncPeersTable syncPeers = $SyncPeersTable(this);
  late final $SyncOutboxTable syncOutbox = $SyncOutboxTable(this);
  late final $DiagnosticLogsTable diagnosticLogs = $DiagnosticLogsTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $BodyTapeMeasurementsTable bodyTapeMeasurements =
      $BodyTapeMeasurementsTable(this);
  late final Index idxMeasurementsUserDate = Index(
    'idx_measurements_user_date',
    'CREATE INDEX idx_measurements_user_date ON measurements (user_id, measured_at_utc)',
  );
  late final Index idxMeasurementsUpdated = Index(
    'idx_measurements_updated',
    'CREATE INDEX idx_measurements_updated ON measurements (updated_at_utc)',
  );
  late final Index idxMeasurementsDeleted = Index(
    'idx_measurements_deleted',
    'CREATE INDEX idx_measurements_deleted ON measurements (deleted_at_utc)',
  );
  late final Index idxBodyTapeUserDate = Index(
    'idx_body_tape_user_date',
    'CREATE INDEX idx_body_tape_user_date ON body_tape_measurements (user_id, measured_at_utc)',
  );
  late final Index idxBodyTapeUpdated = Index(
    'idx_body_tape_updated',
    'CREATE INDEX idx_body_tape_updated ON body_tape_measurements (updated_at_utc)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    userProfiles,
    measurements,
    measurementTags,
    syncPeers,
    syncOutbox,
    diagnosticLogs,
    appSettings,
    bodyTapeMeasurements,
    idxMeasurementsUserDate,
    idxMeasurementsUpdated,
    idxMeasurementsDeleted,
    idxBodyTapeUserDate,
    idxBodyTapeUpdated,
  ];
}

typedef $$UserProfilesTableCreateCompanionBuilder =
    UserProfilesCompanion Function({
      required String uuid,
      required String name,
      required String sex,
      required DateTime birthDate,
      required int heightCm,
      Value<int?> scaleProfileSlot,
      Value<double?> targetWeightKg,
      Value<double?> targetFatPercent,
      Value<bool> isGuest,
      required DateTime updatedAtUtc,
      Value<DateTime?> deletedAtUtc,
      Value<int> rowid,
    });
typedef $$UserProfilesTableUpdateCompanionBuilder =
    UserProfilesCompanion Function({
      Value<String> uuid,
      Value<String> name,
      Value<String> sex,
      Value<DateTime> birthDate,
      Value<int> heightCm,
      Value<int?> scaleProfileSlot,
      Value<double?> targetWeightKg,
      Value<double?> targetFatPercent,
      Value<bool> isGuest,
      Value<DateTime> updatedAtUtc,
      Value<DateTime?> deletedAtUtc,
      Value<int> rowid,
    });

final class $$UserProfilesTableReferences
    extends BaseReferences<_$AppDatabase, $UserProfilesTable, UserProfileRow> {
  $$UserProfilesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$MeasurementsTable, List<MeasurementRow>>
  _measurementsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.measurements,
    aliasName: 'user_profiles__uuid__measurements__user_id',
  );

  $$MeasurementsTableProcessedTableManager get measurementsRefs {
    final manager = $$MeasurementsTableTableManager(
      $_db,
      $_db.measurements,
    ).filter((f) => f.userId.uuid.sqlEquals($_itemColumn<String>('uuid')!));

    final cache = $_typedResult.readTableOrNull(_measurementsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $BodyTapeMeasurementsTable,
    List<BodyTapeMeasurementRow>
  >
  _bodyTapeMeasurementsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.bodyTapeMeasurements,
        aliasName: 'user_profiles__uuid__body_tape_measurements__user_id',
      );

  $$BodyTapeMeasurementsTableProcessedTableManager
  get bodyTapeMeasurementsRefs {
    final manager = $$BodyTapeMeasurementsTableTableManager(
      $_db,
      $_db.bodyTapeMeasurements,
    ).filter((f) => f.userId.uuid.sqlEquals($_itemColumn<String>('uuid')!));

    final cache = $_typedResult.readTableOrNull(
      _bodyTapeMeasurementsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$UserProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $UserProfilesTable> {
  $$UserProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sex => $composableBuilder(
    column: $table.sex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get birthDate => $composableBuilder(
    column: $table.birthDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get heightCm => $composableBuilder(
    column: $table.heightCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get scaleProfileSlot => $composableBuilder(
    column: $table.scaleProfileSlot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get targetWeightKg => $composableBuilder(
    column: $table.targetWeightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get targetFatPercent => $composableBuilder(
    column: $table.targetFatPercent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isGuest => $composableBuilder(
    column: $table.isGuest,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> measurementsRefs(
    Expression<bool> Function($$MeasurementsTableFilterComposer f) f,
  ) {
    final $$MeasurementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.uuid,
      referencedTable: $db.measurements,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MeasurementsTableFilterComposer(
            $db: $db,
            $table: $db.measurements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> bodyTapeMeasurementsRefs(
    Expression<bool> Function($$BodyTapeMeasurementsTableFilterComposer f) f,
  ) {
    final $$BodyTapeMeasurementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.uuid,
      referencedTable: $db.bodyTapeMeasurements,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BodyTapeMeasurementsTableFilterComposer(
            $db: $db,
            $table: $db.bodyTapeMeasurements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$UserProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $UserProfilesTable> {
  $$UserProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sex => $composableBuilder(
    column: $table.sex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get birthDate => $composableBuilder(
    column: $table.birthDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get heightCm => $composableBuilder(
    column: $table.heightCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get scaleProfileSlot => $composableBuilder(
    column: $table.scaleProfileSlot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get targetWeightKg => $composableBuilder(
    column: $table.targetWeightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get targetFatPercent => $composableBuilder(
    column: $table.targetFatPercent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isGuest => $composableBuilder(
    column: $table.isGuest,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserProfilesTable> {
  $$UserProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get sex =>
      $composableBuilder(column: $table.sex, builder: (column) => column);

  GeneratedColumn<DateTime> get birthDate =>
      $composableBuilder(column: $table.birthDate, builder: (column) => column);

  GeneratedColumn<int> get heightCm =>
      $composableBuilder(column: $table.heightCm, builder: (column) => column);

  GeneratedColumn<int> get scaleProfileSlot => $composableBuilder(
    column: $table.scaleProfileSlot,
    builder: (column) => column,
  );

  GeneratedColumn<double> get targetWeightKg => $composableBuilder(
    column: $table.targetWeightKg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get targetFatPercent => $composableBuilder(
    column: $table.targetFatPercent,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isGuest =>
      $composableBuilder(column: $table.isGuest, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => column,
  );

  Expression<T> measurementsRefs<T extends Object>(
    Expression<T> Function($$MeasurementsTableAnnotationComposer a) f,
  ) {
    final $$MeasurementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.uuid,
      referencedTable: $db.measurements,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MeasurementsTableAnnotationComposer(
            $db: $db,
            $table: $db.measurements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> bodyTapeMeasurementsRefs<T extends Object>(
    Expression<T> Function($$BodyTapeMeasurementsTableAnnotationComposer a) f,
  ) {
    final $$BodyTapeMeasurementsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.uuid,
          referencedTable: $db.bodyTapeMeasurements,
          getReferencedColumn: (t) => t.userId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$BodyTapeMeasurementsTableAnnotationComposer(
                $db: $db,
                $table: $db.bodyTapeMeasurements,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$UserProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserProfilesTable,
          UserProfileRow,
          $$UserProfilesTableFilterComposer,
          $$UserProfilesTableOrderingComposer,
          $$UserProfilesTableAnnotationComposer,
          $$UserProfilesTableCreateCompanionBuilder,
          $$UserProfilesTableUpdateCompanionBuilder,
          (UserProfileRow, $$UserProfilesTableReferences),
          UserProfileRow,
          PrefetchHooks Function({
            bool measurementsRefs,
            bool bodyTapeMeasurementsRefs,
          })
        > {
  $$UserProfilesTableTableManager(_$AppDatabase db, $UserProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> sex = const Value.absent(),
                Value<DateTime> birthDate = const Value.absent(),
                Value<int> heightCm = const Value.absent(),
                Value<int?> scaleProfileSlot = const Value.absent(),
                Value<double?> targetWeightKg = const Value.absent(),
                Value<double?> targetFatPercent = const Value.absent(),
                Value<bool> isGuest = const Value.absent(),
                Value<DateTime> updatedAtUtc = const Value.absent(),
                Value<DateTime?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserProfilesCompanion(
                uuid: uuid,
                name: name,
                sex: sex,
                birthDate: birthDate,
                heightCm: heightCm,
                scaleProfileSlot: scaleProfileSlot,
                targetWeightKg: targetWeightKg,
                targetFatPercent: targetFatPercent,
                isGuest: isGuest,
                updatedAtUtc: updatedAtUtc,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String uuid,
                required String name,
                required String sex,
                required DateTime birthDate,
                required int heightCm,
                Value<int?> scaleProfileSlot = const Value.absent(),
                Value<double?> targetWeightKg = const Value.absent(),
                Value<double?> targetFatPercent = const Value.absent(),
                Value<bool> isGuest = const Value.absent(),
                required DateTime updatedAtUtc,
                Value<DateTime?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserProfilesCompanion.insert(
                uuid: uuid,
                name: name,
                sex: sex,
                birthDate: birthDate,
                heightCm: heightCm,
                scaleProfileSlot: scaleProfileSlot,
                targetWeightKg: targetWeightKg,
                targetFatPercent: targetFatPercent,
                isGuest: isGuest,
                updatedAtUtc: updatedAtUtc,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserProfilesTable, UserProfileRow>(table),
                  $$UserProfilesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({measurementsRefs = false, bodyTapeMeasurementsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (measurementsRefs) db.measurements,
                    if (bodyTapeMeasurementsRefs) db.bodyTapeMeasurements,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (measurementsRefs)
                        await $_getPrefetchedDataByColumns<
                          UserProfileRow,
                          $UserProfilesTable,
                          MeasurementRow,
                          $MeasurementsTable
                        >(
                          currentTable: table,
                          referencedTable: $$UserProfilesTableReferences
                              ._measurementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UserProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).measurementsRefs,
                          currentColumn: 'uuid',
                          referencedColumn: 'user_id',
                          typedResults: items,
                        ),
                      if (bodyTapeMeasurementsRefs)
                        await $_getPrefetchedDataByColumns<
                          UserProfileRow,
                          $UserProfilesTable,
                          BodyTapeMeasurementRow,
                          $BodyTapeMeasurementsTable
                        >(
                          currentTable: table,
                          referencedTable: $$UserProfilesTableReferences
                              ._bodyTapeMeasurementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UserProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).bodyTapeMeasurementsRefs,
                          currentColumn: 'uuid',
                          referencedColumn: 'user_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$UserProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserProfilesTable,
      UserProfileRow,
      $$UserProfilesTableFilterComposer,
      $$UserProfilesTableOrderingComposer,
      $$UserProfilesTableAnnotationComposer,
      $$UserProfilesTableCreateCompanionBuilder,
      $$UserProfilesTableUpdateCompanionBuilder,
      (UserProfileRow, $$UserProfilesTableReferences),
      UserProfileRow,
      PrefetchHooks Function({
        bool measurementsRefs,
        bool bodyTapeMeasurementsRefs,
      })
    >;
typedef $$MeasurementsTableCreateCompanionBuilder =
    MeasurementsCompanion Function({
      required String uuid,
      required String userId,
      required DateTime measuredAtUtc,
      required DateTime updatedAtUtc,
      Value<DateTime?> deletedAtUtc,
      required String sourceDeviceId,
      required String captureSource,
      required String evaluationSource,
      required double weightKg,
      Value<double?> bmi,
      Value<double?> fatPercent,
      Value<double?> fatMassKg,
      Value<double?> muscleMassKg,
      Value<double?> musclePercent,
      Value<double?> fatFreeMassKg,
      Value<double?> waterPercent,
      Value<double?> waterMassKg,
      Value<double?> boneMassKg,
      Value<double?> bonePercent,
      Value<double?> visceralFat,
      Value<double?> proteinPercent,
      Value<double?> proteinMassKg,
      Value<int?> bmrKcalDay,
      Value<double?> idealWeightKg,
      Value<int?> heartRateBpm,
      Value<int?> metabolicAgeYears,
      Value<int?> bodyTypeCode,
      Value<String?> bodyTypeName,
      Value<int?> bodyScore,
      Value<double?> impedance50khzOhm,
      Value<double?> impedance250khzOhm,
      Value<double?> impedanceRatio,
      Value<bool> isOutlier,
      Value<String?> note,
      Value<int?> frameCounter,
      Value<int?> deviceTimestamp,
      Value<String?> rawPayload,
      Value<int> rowid,
    });
typedef $$MeasurementsTableUpdateCompanionBuilder =
    MeasurementsCompanion Function({
      Value<String> uuid,
      Value<String> userId,
      Value<DateTime> measuredAtUtc,
      Value<DateTime> updatedAtUtc,
      Value<DateTime?> deletedAtUtc,
      Value<String> sourceDeviceId,
      Value<String> captureSource,
      Value<String> evaluationSource,
      Value<double> weightKg,
      Value<double?> bmi,
      Value<double?> fatPercent,
      Value<double?> fatMassKg,
      Value<double?> muscleMassKg,
      Value<double?> musclePercent,
      Value<double?> fatFreeMassKg,
      Value<double?> waterPercent,
      Value<double?> waterMassKg,
      Value<double?> boneMassKg,
      Value<double?> bonePercent,
      Value<double?> visceralFat,
      Value<double?> proteinPercent,
      Value<double?> proteinMassKg,
      Value<int?> bmrKcalDay,
      Value<double?> idealWeightKg,
      Value<int?> heartRateBpm,
      Value<int?> metabolicAgeYears,
      Value<int?> bodyTypeCode,
      Value<String?> bodyTypeName,
      Value<int?> bodyScore,
      Value<double?> impedance50khzOhm,
      Value<double?> impedance250khzOhm,
      Value<double?> impedanceRatio,
      Value<bool> isOutlier,
      Value<String?> note,
      Value<int?> frameCounter,
      Value<int?> deviceTimestamp,
      Value<String?> rawPayload,
      Value<int> rowid,
    });

final class $$MeasurementsTableReferences
    extends BaseReferences<_$AppDatabase, $MeasurementsTable, MeasurementRow> {
  $$MeasurementsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UserProfilesTable _userIdTable(_$AppDatabase db) =>
      db.userProfiles.createAlias('measurements__user_id__user_profiles__uuid');

  $$UserProfilesTableProcessedTableManager get userId {
    final $_column = $_itemColumn<String>('user_id')!;

    final manager = $$UserProfilesTableTableManager(
      $_db,
      $_db.userProfiles,
    ).filter((f) => f.uuid.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_userIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$MeasurementTagsTable, List<MeasurementTag>>
  _measurementTagsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.measurementTags,
    aliasName: 'measurements__uuid__measurement_tags__measurement_uuid',
  );

  $$MeasurementTagsTableProcessedTableManager get measurementTagsRefs {
    final manager =
        $$MeasurementTagsTableTableManager($_db, $_db.measurementTags).filter(
          (f) =>
              f.measurementUuid.uuid.sqlEquals($_itemColumn<String>('uuid')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _measurementTagsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MeasurementsTableFilterComposer
    extends Composer<_$AppDatabase, $MeasurementsTable> {
  $$MeasurementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get measuredAtUtc => $composableBuilder(
    column: $table.measuredAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceDeviceId => $composableBuilder(
    column: $table.sourceDeviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get captureSource => $composableBuilder(
    column: $table.captureSource,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get evaluationSource => $composableBuilder(
    column: $table.evaluationSource,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get bmi => $composableBuilder(
    column: $table.bmi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fatPercent => $composableBuilder(
    column: $table.fatPercent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fatMassKg => $composableBuilder(
    column: $table.fatMassKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get muscleMassKg => $composableBuilder(
    column: $table.muscleMassKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get musclePercent => $composableBuilder(
    column: $table.musclePercent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fatFreeMassKg => $composableBuilder(
    column: $table.fatFreeMassKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get waterPercent => $composableBuilder(
    column: $table.waterPercent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get waterMassKg => $composableBuilder(
    column: $table.waterMassKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get boneMassKg => $composableBuilder(
    column: $table.boneMassKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get bonePercent => $composableBuilder(
    column: $table.bonePercent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get visceralFat => $composableBuilder(
    column: $table.visceralFat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get proteinPercent => $composableBuilder(
    column: $table.proteinPercent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get proteinMassKg => $composableBuilder(
    column: $table.proteinMassKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bmrKcalDay => $composableBuilder(
    column: $table.bmrKcalDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get idealWeightKg => $composableBuilder(
    column: $table.idealWeightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get heartRateBpm => $composableBuilder(
    column: $table.heartRateBpm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get metabolicAgeYears => $composableBuilder(
    column: $table.metabolicAgeYears,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bodyTypeCode => $composableBuilder(
    column: $table.bodyTypeCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bodyTypeName => $composableBuilder(
    column: $table.bodyTypeName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bodyScore => $composableBuilder(
    column: $table.bodyScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get impedance50khzOhm => $composableBuilder(
    column: $table.impedance50khzOhm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get impedance250khzOhm => $composableBuilder(
    column: $table.impedance250khzOhm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get impedanceRatio => $composableBuilder(
    column: $table.impedanceRatio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isOutlier => $composableBuilder(
    column: $table.isOutlier,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get frameCounter => $composableBuilder(
    column: $table.frameCounter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deviceTimestamp => $composableBuilder(
    column: $table.deviceTimestamp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawPayload => $composableBuilder(
    column: $table.rawPayload,
    builder: (column) => ColumnFilters(column),
  );

  $$UserProfilesTableFilterComposer get userId {
    final $$UserProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.userProfiles,
      getReferencedColumn: (t) => t.uuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserProfilesTableFilterComposer(
            $db: $db,
            $table: $db.userProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> measurementTagsRefs(
    Expression<bool> Function($$MeasurementTagsTableFilterComposer f) f,
  ) {
    final $$MeasurementTagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.uuid,
      referencedTable: $db.measurementTags,
      getReferencedColumn: (t) => t.measurementUuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MeasurementTagsTableFilterComposer(
            $db: $db,
            $table: $db.measurementTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MeasurementsTableOrderingComposer
    extends Composer<_$AppDatabase, $MeasurementsTable> {
  $$MeasurementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get measuredAtUtc => $composableBuilder(
    column: $table.measuredAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceDeviceId => $composableBuilder(
    column: $table.sourceDeviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get captureSource => $composableBuilder(
    column: $table.captureSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get evaluationSource => $composableBuilder(
    column: $table.evaluationSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get bmi => $composableBuilder(
    column: $table.bmi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fatPercent => $composableBuilder(
    column: $table.fatPercent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fatMassKg => $composableBuilder(
    column: $table.fatMassKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get muscleMassKg => $composableBuilder(
    column: $table.muscleMassKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get musclePercent => $composableBuilder(
    column: $table.musclePercent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fatFreeMassKg => $composableBuilder(
    column: $table.fatFreeMassKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get waterPercent => $composableBuilder(
    column: $table.waterPercent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get waterMassKg => $composableBuilder(
    column: $table.waterMassKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get boneMassKg => $composableBuilder(
    column: $table.boneMassKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get bonePercent => $composableBuilder(
    column: $table.bonePercent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get visceralFat => $composableBuilder(
    column: $table.visceralFat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get proteinPercent => $composableBuilder(
    column: $table.proteinPercent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get proteinMassKg => $composableBuilder(
    column: $table.proteinMassKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bmrKcalDay => $composableBuilder(
    column: $table.bmrKcalDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get idealWeightKg => $composableBuilder(
    column: $table.idealWeightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get heartRateBpm => $composableBuilder(
    column: $table.heartRateBpm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get metabolicAgeYears => $composableBuilder(
    column: $table.metabolicAgeYears,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bodyTypeCode => $composableBuilder(
    column: $table.bodyTypeCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bodyTypeName => $composableBuilder(
    column: $table.bodyTypeName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bodyScore => $composableBuilder(
    column: $table.bodyScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get impedance50khzOhm => $composableBuilder(
    column: $table.impedance50khzOhm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get impedance250khzOhm => $composableBuilder(
    column: $table.impedance250khzOhm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get impedanceRatio => $composableBuilder(
    column: $table.impedanceRatio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isOutlier => $composableBuilder(
    column: $table.isOutlier,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get frameCounter => $composableBuilder(
    column: $table.frameCounter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deviceTimestamp => $composableBuilder(
    column: $table.deviceTimestamp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawPayload => $composableBuilder(
    column: $table.rawPayload,
    builder: (column) => ColumnOrderings(column),
  );

  $$UserProfilesTableOrderingComposer get userId {
    final $$UserProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.userProfiles,
      getReferencedColumn: (t) => t.uuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.userProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MeasurementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MeasurementsTable> {
  $$MeasurementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<DateTime> get measuredAtUtc => $composableBuilder(
    column: $table.measuredAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceDeviceId => $composableBuilder(
    column: $table.sourceDeviceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get captureSource => $composableBuilder(
    column: $table.captureSource,
    builder: (column) => column,
  );

  GeneratedColumn<String> get evaluationSource => $composableBuilder(
    column: $table.evaluationSource,
    builder: (column) => column,
  );

  GeneratedColumn<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumn<double> get bmi =>
      $composableBuilder(column: $table.bmi, builder: (column) => column);

  GeneratedColumn<double> get fatPercent => $composableBuilder(
    column: $table.fatPercent,
    builder: (column) => column,
  );

  GeneratedColumn<double> get fatMassKg =>
      $composableBuilder(column: $table.fatMassKg, builder: (column) => column);

  GeneratedColumn<double> get muscleMassKg => $composableBuilder(
    column: $table.muscleMassKg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get musclePercent => $composableBuilder(
    column: $table.musclePercent,
    builder: (column) => column,
  );

  GeneratedColumn<double> get fatFreeMassKg => $composableBuilder(
    column: $table.fatFreeMassKg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get waterPercent => $composableBuilder(
    column: $table.waterPercent,
    builder: (column) => column,
  );

  GeneratedColumn<double> get waterMassKg => $composableBuilder(
    column: $table.waterMassKg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get boneMassKg => $composableBuilder(
    column: $table.boneMassKg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get bonePercent => $composableBuilder(
    column: $table.bonePercent,
    builder: (column) => column,
  );

  GeneratedColumn<double> get visceralFat => $composableBuilder(
    column: $table.visceralFat,
    builder: (column) => column,
  );

  GeneratedColumn<double> get proteinPercent => $composableBuilder(
    column: $table.proteinPercent,
    builder: (column) => column,
  );

  GeneratedColumn<double> get proteinMassKg => $composableBuilder(
    column: $table.proteinMassKg,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bmrKcalDay => $composableBuilder(
    column: $table.bmrKcalDay,
    builder: (column) => column,
  );

  GeneratedColumn<double> get idealWeightKg => $composableBuilder(
    column: $table.idealWeightKg,
    builder: (column) => column,
  );

  GeneratedColumn<int> get heartRateBpm => $composableBuilder(
    column: $table.heartRateBpm,
    builder: (column) => column,
  );

  GeneratedColumn<int> get metabolicAgeYears => $composableBuilder(
    column: $table.metabolicAgeYears,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bodyTypeCode => $composableBuilder(
    column: $table.bodyTypeCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bodyTypeName => $composableBuilder(
    column: $table.bodyTypeName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bodyScore =>
      $composableBuilder(column: $table.bodyScore, builder: (column) => column);

  GeneratedColumn<double> get impedance50khzOhm => $composableBuilder(
    column: $table.impedance50khzOhm,
    builder: (column) => column,
  );

  GeneratedColumn<double> get impedance250khzOhm => $composableBuilder(
    column: $table.impedance250khzOhm,
    builder: (column) => column,
  );

  GeneratedColumn<double> get impedanceRatio => $composableBuilder(
    column: $table.impedanceRatio,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isOutlier =>
      $composableBuilder(column: $table.isOutlier, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get frameCounter => $composableBuilder(
    column: $table.frameCounter,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deviceTimestamp => $composableBuilder(
    column: $table.deviceTimestamp,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rawPayload => $composableBuilder(
    column: $table.rawPayload,
    builder: (column) => column,
  );

  $$UserProfilesTableAnnotationComposer get userId {
    final $$UserProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.userProfiles,
      getReferencedColumn: (t) => t.uuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.userProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> measurementTagsRefs<T extends Object>(
    Expression<T> Function($$MeasurementTagsTableAnnotationComposer a) f,
  ) {
    final $$MeasurementTagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.uuid,
      referencedTable: $db.measurementTags,
      getReferencedColumn: (t) => t.measurementUuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MeasurementTagsTableAnnotationComposer(
            $db: $db,
            $table: $db.measurementTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MeasurementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MeasurementsTable,
          MeasurementRow,
          $$MeasurementsTableFilterComposer,
          $$MeasurementsTableOrderingComposer,
          $$MeasurementsTableAnnotationComposer,
          $$MeasurementsTableCreateCompanionBuilder,
          $$MeasurementsTableUpdateCompanionBuilder,
          (MeasurementRow, $$MeasurementsTableReferences),
          MeasurementRow,
          PrefetchHooks Function({bool userId, bool measurementTagsRefs})
        > {
  $$MeasurementsTableTableManager(_$AppDatabase db, $MeasurementsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MeasurementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MeasurementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MeasurementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<DateTime> measuredAtUtc = const Value.absent(),
                Value<DateTime> updatedAtUtc = const Value.absent(),
                Value<DateTime?> deletedAtUtc = const Value.absent(),
                Value<String> sourceDeviceId = const Value.absent(),
                Value<String> captureSource = const Value.absent(),
                Value<String> evaluationSource = const Value.absent(),
                Value<double> weightKg = const Value.absent(),
                Value<double?> bmi = const Value.absent(),
                Value<double?> fatPercent = const Value.absent(),
                Value<double?> fatMassKg = const Value.absent(),
                Value<double?> muscleMassKg = const Value.absent(),
                Value<double?> musclePercent = const Value.absent(),
                Value<double?> fatFreeMassKg = const Value.absent(),
                Value<double?> waterPercent = const Value.absent(),
                Value<double?> waterMassKg = const Value.absent(),
                Value<double?> boneMassKg = const Value.absent(),
                Value<double?> bonePercent = const Value.absent(),
                Value<double?> visceralFat = const Value.absent(),
                Value<double?> proteinPercent = const Value.absent(),
                Value<double?> proteinMassKg = const Value.absent(),
                Value<int?> bmrKcalDay = const Value.absent(),
                Value<double?> idealWeightKg = const Value.absent(),
                Value<int?> heartRateBpm = const Value.absent(),
                Value<int?> metabolicAgeYears = const Value.absent(),
                Value<int?> bodyTypeCode = const Value.absent(),
                Value<String?> bodyTypeName = const Value.absent(),
                Value<int?> bodyScore = const Value.absent(),
                Value<double?> impedance50khzOhm = const Value.absent(),
                Value<double?> impedance250khzOhm = const Value.absent(),
                Value<double?> impedanceRatio = const Value.absent(),
                Value<bool> isOutlier = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int?> frameCounter = const Value.absent(),
                Value<int?> deviceTimestamp = const Value.absent(),
                Value<String?> rawPayload = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MeasurementsCompanion(
                uuid: uuid,
                userId: userId,
                measuredAtUtc: measuredAtUtc,
                updatedAtUtc: updatedAtUtc,
                deletedAtUtc: deletedAtUtc,
                sourceDeviceId: sourceDeviceId,
                captureSource: captureSource,
                evaluationSource: evaluationSource,
                weightKg: weightKg,
                bmi: bmi,
                fatPercent: fatPercent,
                fatMassKg: fatMassKg,
                muscleMassKg: muscleMassKg,
                musclePercent: musclePercent,
                fatFreeMassKg: fatFreeMassKg,
                waterPercent: waterPercent,
                waterMassKg: waterMassKg,
                boneMassKg: boneMassKg,
                bonePercent: bonePercent,
                visceralFat: visceralFat,
                proteinPercent: proteinPercent,
                proteinMassKg: proteinMassKg,
                bmrKcalDay: bmrKcalDay,
                idealWeightKg: idealWeightKg,
                heartRateBpm: heartRateBpm,
                metabolicAgeYears: metabolicAgeYears,
                bodyTypeCode: bodyTypeCode,
                bodyTypeName: bodyTypeName,
                bodyScore: bodyScore,
                impedance50khzOhm: impedance50khzOhm,
                impedance250khzOhm: impedance250khzOhm,
                impedanceRatio: impedanceRatio,
                isOutlier: isOutlier,
                note: note,
                frameCounter: frameCounter,
                deviceTimestamp: deviceTimestamp,
                rawPayload: rawPayload,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String uuid,
                required String userId,
                required DateTime measuredAtUtc,
                required DateTime updatedAtUtc,
                Value<DateTime?> deletedAtUtc = const Value.absent(),
                required String sourceDeviceId,
                required String captureSource,
                required String evaluationSource,
                required double weightKg,
                Value<double?> bmi = const Value.absent(),
                Value<double?> fatPercent = const Value.absent(),
                Value<double?> fatMassKg = const Value.absent(),
                Value<double?> muscleMassKg = const Value.absent(),
                Value<double?> musclePercent = const Value.absent(),
                Value<double?> fatFreeMassKg = const Value.absent(),
                Value<double?> waterPercent = const Value.absent(),
                Value<double?> waterMassKg = const Value.absent(),
                Value<double?> boneMassKg = const Value.absent(),
                Value<double?> bonePercent = const Value.absent(),
                Value<double?> visceralFat = const Value.absent(),
                Value<double?> proteinPercent = const Value.absent(),
                Value<double?> proteinMassKg = const Value.absent(),
                Value<int?> bmrKcalDay = const Value.absent(),
                Value<double?> idealWeightKg = const Value.absent(),
                Value<int?> heartRateBpm = const Value.absent(),
                Value<int?> metabolicAgeYears = const Value.absent(),
                Value<int?> bodyTypeCode = const Value.absent(),
                Value<String?> bodyTypeName = const Value.absent(),
                Value<int?> bodyScore = const Value.absent(),
                Value<double?> impedance50khzOhm = const Value.absent(),
                Value<double?> impedance250khzOhm = const Value.absent(),
                Value<double?> impedanceRatio = const Value.absent(),
                Value<bool> isOutlier = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int?> frameCounter = const Value.absent(),
                Value<int?> deviceTimestamp = const Value.absent(),
                Value<String?> rawPayload = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MeasurementsCompanion.insert(
                uuid: uuid,
                userId: userId,
                measuredAtUtc: measuredAtUtc,
                updatedAtUtc: updatedAtUtc,
                deletedAtUtc: deletedAtUtc,
                sourceDeviceId: sourceDeviceId,
                captureSource: captureSource,
                evaluationSource: evaluationSource,
                weightKg: weightKg,
                bmi: bmi,
                fatPercent: fatPercent,
                fatMassKg: fatMassKg,
                muscleMassKg: muscleMassKg,
                musclePercent: musclePercent,
                fatFreeMassKg: fatFreeMassKg,
                waterPercent: waterPercent,
                waterMassKg: waterMassKg,
                boneMassKg: boneMassKg,
                bonePercent: bonePercent,
                visceralFat: visceralFat,
                proteinPercent: proteinPercent,
                proteinMassKg: proteinMassKg,
                bmrKcalDay: bmrKcalDay,
                idealWeightKg: idealWeightKg,
                heartRateBpm: heartRateBpm,
                metabolicAgeYears: metabolicAgeYears,
                bodyTypeCode: bodyTypeCode,
                bodyTypeName: bodyTypeName,
                bodyScore: bodyScore,
                impedance50khzOhm: impedance50khzOhm,
                impedance250khzOhm: impedance250khzOhm,
                impedanceRatio: impedanceRatio,
                isOutlier: isOutlier,
                note: note,
                frameCounter: frameCounter,
                deviceTimestamp: deviceTimestamp,
                rawPayload: rawPayload,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MeasurementsTable, MeasurementRow>(table),
                  $$MeasurementsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({userId = false, measurementTagsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (measurementTagsRefs) db.measurementTags,
                  ],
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
                        if (userId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.userId,
                            referencedTable: $$MeasurementsTableReferences
                                ._userIdTable(db),
                            referencedColumn: $$MeasurementsTableReferences
                                ._userIdTable(db)
                                .uuid,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (measurementTagsRefs)
                        await $_getPrefetchedDataByColumns<
                          MeasurementRow,
                          $MeasurementsTable,
                          MeasurementTag,
                          $MeasurementTagsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MeasurementsTableReferences
                              ._measurementTagsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MeasurementsTableReferences(
                                db,
                                table,
                                p0,
                              ).measurementTagsRefs,
                          currentColumn: 'uuid',
                          referencedColumn: 'measurement_uuid',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$MeasurementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MeasurementsTable,
      MeasurementRow,
      $$MeasurementsTableFilterComposer,
      $$MeasurementsTableOrderingComposer,
      $$MeasurementsTableAnnotationComposer,
      $$MeasurementsTableCreateCompanionBuilder,
      $$MeasurementsTableUpdateCompanionBuilder,
      (MeasurementRow, $$MeasurementsTableReferences),
      MeasurementRow,
      PrefetchHooks Function({bool userId, bool measurementTagsRefs})
    >;
typedef $$MeasurementTagsTableCreateCompanionBuilder =
    MeasurementTagsCompanion Function({
      required String measurementUuid,
      required String tag,
      required DateTime updatedAtUtc,
      Value<DateTime?> deletedAtUtc,
      Value<int> rowid,
    });
typedef $$MeasurementTagsTableUpdateCompanionBuilder =
    MeasurementTagsCompanion Function({
      Value<String> measurementUuid,
      Value<String> tag,
      Value<DateTime> updatedAtUtc,
      Value<DateTime?> deletedAtUtc,
      Value<int> rowid,
    });

final class $$MeasurementTagsTableReferences
    extends
        BaseReferences<_$AppDatabase, $MeasurementTagsTable, MeasurementTag> {
  $$MeasurementTagsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MeasurementsTable _measurementUuidTable(_$AppDatabase db) => db
      .measurements
      .createAlias('measurement_tags__measurement_uuid__measurements__uuid');

  $$MeasurementsTableProcessedTableManager get measurementUuid {
    final $_column = $_itemColumn<String>('measurement_uuid')!;

    final manager = $$MeasurementsTableTableManager(
      $_db,
      $_db.measurements,
    ).filter((f) => f.uuid.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_measurementUuidTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MeasurementTagsTableFilterComposer
    extends Composer<_$AppDatabase, $MeasurementTagsTable> {
  $$MeasurementTagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get tag => $composableBuilder(
    column: $table.tag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  $$MeasurementsTableFilterComposer get measurementUuid {
    final $$MeasurementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.measurementUuid,
      referencedTable: $db.measurements,
      getReferencedColumn: (t) => t.uuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MeasurementsTableFilterComposer(
            $db: $db,
            $table: $db.measurements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MeasurementTagsTableOrderingComposer
    extends Composer<_$AppDatabase, $MeasurementTagsTable> {
  $$MeasurementTagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get tag => $composableBuilder(
    column: $table.tag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  $$MeasurementsTableOrderingComposer get measurementUuid {
    final $$MeasurementsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.measurementUuid,
      referencedTable: $db.measurements,
      getReferencedColumn: (t) => t.uuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MeasurementsTableOrderingComposer(
            $db: $db,
            $table: $db.measurements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MeasurementTagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MeasurementTagsTable> {
  $$MeasurementTagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get tag =>
      $composableBuilder(column: $table.tag, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => column,
  );

  $$MeasurementsTableAnnotationComposer get measurementUuid {
    final $$MeasurementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.measurementUuid,
      referencedTable: $db.measurements,
      getReferencedColumn: (t) => t.uuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MeasurementsTableAnnotationComposer(
            $db: $db,
            $table: $db.measurements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MeasurementTagsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MeasurementTagsTable,
          MeasurementTag,
          $$MeasurementTagsTableFilterComposer,
          $$MeasurementTagsTableOrderingComposer,
          $$MeasurementTagsTableAnnotationComposer,
          $$MeasurementTagsTableCreateCompanionBuilder,
          $$MeasurementTagsTableUpdateCompanionBuilder,
          (MeasurementTag, $$MeasurementTagsTableReferences),
          MeasurementTag,
          PrefetchHooks Function({bool measurementUuid})
        > {
  $$MeasurementTagsTableTableManager(
    _$AppDatabase db,
    $MeasurementTagsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MeasurementTagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MeasurementTagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MeasurementTagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> measurementUuid = const Value.absent(),
                Value<String> tag = const Value.absent(),
                Value<DateTime> updatedAtUtc = const Value.absent(),
                Value<DateTime?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MeasurementTagsCompanion(
                measurementUuid: measurementUuid,
                tag: tag,
                updatedAtUtc: updatedAtUtc,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String measurementUuid,
                required String tag,
                required DateTime updatedAtUtc,
                Value<DateTime?> deletedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MeasurementTagsCompanion.insert(
                measurementUuid: measurementUuid,
                tag: tag,
                updatedAtUtc: updatedAtUtc,
                deletedAtUtc: deletedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MeasurementTagsTable, MeasurementTag>(table),
                  $$MeasurementTagsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({measurementUuid = false}) {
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
                    if (measurementUuid) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.measurementUuid,
                        referencedTable: $$MeasurementTagsTableReferences
                            ._measurementUuidTable(db),
                        referencedColumn: $$MeasurementTagsTableReferences
                            ._measurementUuidTable(db)
                            .uuid,
                      ) as T;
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

typedef $$MeasurementTagsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MeasurementTagsTable,
      MeasurementTag,
      $$MeasurementTagsTableFilterComposer,
      $$MeasurementTagsTableOrderingComposer,
      $$MeasurementTagsTableAnnotationComposer,
      $$MeasurementTagsTableCreateCompanionBuilder,
      $$MeasurementTagsTableUpdateCompanionBuilder,
      (MeasurementTag, $$MeasurementTagsTableReferences),
      MeasurementTag,
      PrefetchHooks Function({bool measurementUuid})
    >;
typedef $$SyncPeersTableCreateCompanionBuilder = SyncPeersCompanion Function({
  required String peerDeviceId,
  required String displayName,
  Value<String?> lastKnownIp,
  Value<int> port,
  Value<DateTime?> lastSyncCursorUtc,
  required DateTime pairedAtUtc,
  Value<int> rowid,
});
typedef $$SyncPeersTableUpdateCompanionBuilder = SyncPeersCompanion Function({
  Value<String> peerDeviceId,
  Value<String> displayName,
  Value<String?> lastKnownIp,
  Value<int> port,
  Value<DateTime?> lastSyncCursorUtc,
  Value<DateTime> pairedAtUtc,
  Value<int> rowid,
});

class $$SyncPeersTableFilterComposer
    extends Composer<_$AppDatabase, $SyncPeersTable> {
  $$SyncPeersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get peerDeviceId => $composableBuilder(
    column: $table.peerDeviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastKnownIp => $composableBuilder(
    column: $table.lastKnownIp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get port => $composableBuilder(
    column: $table.port,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSyncCursorUtc => $composableBuilder(
    column: $table.lastSyncCursorUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get pairedAtUtc => $composableBuilder(
    column: $table.pairedAtUtc,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncPeersTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncPeersTable> {
  $$SyncPeersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get peerDeviceId => $composableBuilder(
    column: $table.peerDeviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastKnownIp => $composableBuilder(
    column: $table.lastKnownIp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get port => $composableBuilder(
    column: $table.port,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSyncCursorUtc => $composableBuilder(
    column: $table.lastSyncCursorUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get pairedAtUtc => $composableBuilder(
    column: $table.pairedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncPeersTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncPeersTable> {
  $$SyncPeersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get peerDeviceId => $composableBuilder(
    column: $table.peerDeviceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastKnownIp => $composableBuilder(
    column: $table.lastKnownIp,
    builder: (column) => column,
  );

  GeneratedColumn<int> get port =>
      $composableBuilder(column: $table.port, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSyncCursorUtc => $composableBuilder(
    column: $table.lastSyncCursorUtc,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get pairedAtUtc => $composableBuilder(
    column: $table.pairedAtUtc,
    builder: (column) => column,
  );
}

class $$SyncPeersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncPeersTable,
          SyncPeer,
          $$SyncPeersTableFilterComposer,
          $$SyncPeersTableOrderingComposer,
          $$SyncPeersTableAnnotationComposer,
          $$SyncPeersTableCreateCompanionBuilder,
          $$SyncPeersTableUpdateCompanionBuilder,
          (SyncPeer, BaseReferences<_$AppDatabase, $SyncPeersTable, SyncPeer>),
          SyncPeer,
          PrefetchHooks Function()
        > {
  $$SyncPeersTableTableManager(_$AppDatabase db, $SyncPeersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncPeersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncPeersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncPeersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> peerDeviceId = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String?> lastKnownIp = const Value.absent(),
                Value<int> port = const Value.absent(),
                Value<DateTime?> lastSyncCursorUtc = const Value.absent(),
                Value<DateTime> pairedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncPeersCompanion(
                peerDeviceId: peerDeviceId,
                displayName: displayName,
                lastKnownIp: lastKnownIp,
                port: port,
                lastSyncCursorUtc: lastSyncCursorUtc,
                pairedAtUtc: pairedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String peerDeviceId,
                required String displayName,
                Value<String?> lastKnownIp = const Value.absent(),
                Value<int> port = const Value.absent(),
                Value<DateTime?> lastSyncCursorUtc = const Value.absent(),
                required DateTime pairedAtUtc,
                Value<int> rowid = const Value.absent(),
              }) => SyncPeersCompanion.insert(
                peerDeviceId: peerDeviceId,
                displayName: displayName,
                lastKnownIp: lastKnownIp,
                port: port,
                lastSyncCursorUtc: lastSyncCursorUtc,
                pairedAtUtc: pairedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncPeersTable, SyncPeer>(table),
                  BaseReferences<_$AppDatabase, $SyncPeersTable, SyncPeer>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncPeersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncPeersTable,
      SyncPeer,
      $$SyncPeersTableFilterComposer,
      $$SyncPeersTableOrderingComposer,
      $$SyncPeersTableAnnotationComposer,
      $$SyncPeersTableCreateCompanionBuilder,
      $$SyncPeersTableUpdateCompanionBuilder,
      (SyncPeer, BaseReferences<_$AppDatabase, $SyncPeersTable, SyncPeer>),
      SyncPeer,
      PrefetchHooks Function()
    >;
typedef $$SyncOutboxTableCreateCompanionBuilder = SyncOutboxCompanion Function({
  Value<int> id,
  required String target,
  required String entityType,
  required String entityUuid,
  required String operation,
  Value<String> status,
  Value<int> retryCount,
  Value<DateTime?> nextRetryAtUtc,
  Value<String?> lastError,
});
typedef $$SyncOutboxTableUpdateCompanionBuilder = SyncOutboxCompanion Function({
  Value<int> id,
  Value<String> target,
  Value<String> entityType,
  Value<String> entityUuid,
  Value<String> operation,
  Value<String> status,
  Value<int> retryCount,
  Value<DateTime?> nextRetryAtUtc,
  Value<String?> lastError,
});

class $$SyncOutboxTableFilterComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableFilterComposer({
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

  ColumnFilters<String> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityUuid => $composableBuilder(
    column: $table.entityUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextRetryAtUtc => $composableBuilder(
    column: $table.nextRetryAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncOutboxTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableOrderingComposer({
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

  ColumnOrderings<String> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityUuid => $composableBuilder(
    column: $table.entityUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextRetryAtUtc => $composableBuilder(
    column: $table.nextRetryAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncOutboxTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityUuid => $composableBuilder(
    column: $table.entityUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get operation =>
      $composableBuilder(column: $table.operation, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get nextRetryAtUtc => $composableBuilder(
    column: $table.nextRetryAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);
}

class $$SyncOutboxTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncOutboxTable,
          SyncOutboxData,
          $$SyncOutboxTableFilterComposer,
          $$SyncOutboxTableOrderingComposer,
          $$SyncOutboxTableAnnotationComposer,
          $$SyncOutboxTableCreateCompanionBuilder,
          $$SyncOutboxTableUpdateCompanionBuilder,
          (
            SyncOutboxData,
            BaseReferences<_$AppDatabase, $SyncOutboxTable, SyncOutboxData>,
          ),
          SyncOutboxData,
          PrefetchHooks Function()
        > {
  $$SyncOutboxTableTableManager(_$AppDatabase db, $SyncOutboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncOutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncOutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncOutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> target = const Value.absent(),
                Value<String> entityType = const Value.absent(),
                Value<String> entityUuid = const Value.absent(),
                Value<String> operation = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
                Value<DateTime?> nextRetryAtUtc = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
              }) => SyncOutboxCompanion(
                id: id,
                target: target,
                entityType: entityType,
                entityUuid: entityUuid,
                operation: operation,
                status: status,
                retryCount: retryCount,
                nextRetryAtUtc: nextRetryAtUtc,
                lastError: lastError,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String target,
                required String entityType,
                required String entityUuid,
                required String operation,
                Value<String> status = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
                Value<DateTime?> nextRetryAtUtc = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
              }) => SyncOutboxCompanion.insert(
                id: id,
                target: target,
                entityType: entityType,
                entityUuid: entityUuid,
                operation: operation,
                status: status,
                retryCount: retryCount,
                nextRetryAtUtc: nextRetryAtUtc,
                lastError: lastError,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncOutboxTable, SyncOutboxData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SyncOutboxTable,
                    SyncOutboxData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncOutboxTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncOutboxTable,
      SyncOutboxData,
      $$SyncOutboxTableFilterComposer,
      $$SyncOutboxTableOrderingComposer,
      $$SyncOutboxTableAnnotationComposer,
      $$SyncOutboxTableCreateCompanionBuilder,
      $$SyncOutboxTableUpdateCompanionBuilder,
      (
        SyncOutboxData,
        BaseReferences<_$AppDatabase, $SyncOutboxTable, SyncOutboxData>,
      ),
      SyncOutboxData,
      PrefetchHooks Function()
    >;
typedef $$DiagnosticLogsTableCreateCompanionBuilder =
    DiagnosticLogsCompanion Function({
      Value<int> id,
      required DateTime timestampUtc,
      required String category,
      required String level,
      required String messageSanitized,
    });
typedef $$DiagnosticLogsTableUpdateCompanionBuilder =
    DiagnosticLogsCompanion Function({
      Value<int> id,
      Value<DateTime> timestampUtc,
      Value<String> category,
      Value<String> level,
      Value<String> messageSanitized,
    });

class $$DiagnosticLogsTableFilterComposer
    extends Composer<_$AppDatabase, $DiagnosticLogsTable> {
  $$DiagnosticLogsTableFilterComposer({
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

  ColumnFilters<DateTime> get timestampUtc => $composableBuilder(
    column: $table.timestampUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get messageSanitized => $composableBuilder(
    column: $table.messageSanitized,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DiagnosticLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $DiagnosticLogsTable> {
  $$DiagnosticLogsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get timestampUtc => $composableBuilder(
    column: $table.timestampUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get messageSanitized => $composableBuilder(
    column: $table.messageSanitized,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DiagnosticLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DiagnosticLogsTable> {
  $$DiagnosticLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get timestampUtc => $composableBuilder(
    column: $table.timestampUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<String> get messageSanitized => $composableBuilder(
    column: $table.messageSanitized,
    builder: (column) => column,
  );
}

class $$DiagnosticLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DiagnosticLogsTable,
          DiagnosticLog,
          $$DiagnosticLogsTableFilterComposer,
          $$DiagnosticLogsTableOrderingComposer,
          $$DiagnosticLogsTableAnnotationComposer,
          $$DiagnosticLogsTableCreateCompanionBuilder,
          $$DiagnosticLogsTableUpdateCompanionBuilder,
          (
            DiagnosticLog,
            BaseReferences<_$AppDatabase, $DiagnosticLogsTable, DiagnosticLog>,
          ),
          DiagnosticLog,
          PrefetchHooks Function()
        > {
  $$DiagnosticLogsTableTableManager(
    _$AppDatabase db,
    $DiagnosticLogsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DiagnosticLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DiagnosticLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DiagnosticLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> timestampUtc = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> level = const Value.absent(),
                Value<String> messageSanitized = const Value.absent(),
              }) => DiagnosticLogsCompanion(
                id: id,
                timestampUtc: timestampUtc,
                category: category,
                level: level,
                messageSanitized: messageSanitized,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime timestampUtc,
                required String category,
                required String level,
                required String messageSanitized,
              }) => DiagnosticLogsCompanion.insert(
                id: id,
                timestampUtc: timestampUtc,
                category: category,
                level: level,
                messageSanitized: messageSanitized,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DiagnosticLogsTable, DiagnosticLog>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DiagnosticLogsTable,
                    DiagnosticLog
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DiagnosticLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DiagnosticLogsTable,
      DiagnosticLog,
      $$DiagnosticLogsTableFilterComposer,
      $$DiagnosticLogsTableOrderingComposer,
      $$DiagnosticLogsTableAnnotationComposer,
      $$DiagnosticLogsTableCreateCompanionBuilder,
      $$DiagnosticLogsTableUpdateCompanionBuilder,
      (
        DiagnosticLog,
        BaseReferences<_$AppDatabase, $DiagnosticLogsTable, DiagnosticLog>,
      ),
      DiagnosticLog,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      required String key,
      required String value,
      required DateTime updatedAtUtc,
      Value<int> rowid,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<DateTime> updatedAtUtc,
      Value<int> rowid,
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
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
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
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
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
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSetting,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSetting,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
          ),
          AppSetting,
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
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<DateTime> updatedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion(
                key: key,
                value: value,
                updatedAtUtc: updatedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                required DateTime updatedAtUtc,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                key: key,
                value: value,
                updatedAtUtc: updatedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTable, AppSetting>(table),
                  BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSetting,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSetting,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
      ),
      AppSetting,
      PrefetchHooks Function()
    >;
typedef $$BodyTapeMeasurementsTableCreateCompanionBuilder =
    BodyTapeMeasurementsCompanion Function({
      required String uuid,
      required String userId,
      required DateTime measuredAtUtc,
      required DateTime updatedAtUtc,
      Value<DateTime?> deletedAtUtc,
      Value<double?> chestCm,
      Value<double?> waistCm,
      Value<double?> hipsCm,
      Value<double?> thighCm,
      Value<String?> note,
      Value<int> rowid,
    });
typedef $$BodyTapeMeasurementsTableUpdateCompanionBuilder =
    BodyTapeMeasurementsCompanion Function({
      Value<String> uuid,
      Value<String> userId,
      Value<DateTime> measuredAtUtc,
      Value<DateTime> updatedAtUtc,
      Value<DateTime?> deletedAtUtc,
      Value<double?> chestCm,
      Value<double?> waistCm,
      Value<double?> hipsCm,
      Value<double?> thighCm,
      Value<String?> note,
      Value<int> rowid,
    });

final class $$BodyTapeMeasurementsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $BodyTapeMeasurementsTable,
          BodyTapeMeasurementRow
        > {
  $$BodyTapeMeasurementsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $UserProfilesTable _userIdTable(_$AppDatabase db) => db.userProfiles
      .createAlias('body_tape_measurements__user_id__user_profiles__uuid');

  $$UserProfilesTableProcessedTableManager get userId {
    final $_column = $_itemColumn<String>('user_id')!;

    final manager = $$UserProfilesTableTableManager(
      $_db,
      $_db.userProfiles,
    ).filter((f) => f.uuid.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_userIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BodyTapeMeasurementsTableFilterComposer
    extends Composer<_$AppDatabase, $BodyTapeMeasurementsTable> {
  $$BodyTapeMeasurementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get measuredAtUtc => $composableBuilder(
    column: $table.measuredAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get chestCm => $composableBuilder(
    column: $table.chestCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get waistCm => $composableBuilder(
    column: $table.waistCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get hipsCm => $composableBuilder(
    column: $table.hipsCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get thighCm => $composableBuilder(
    column: $table.thighCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  $$UserProfilesTableFilterComposer get userId {
    final $$UserProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.userProfiles,
      getReferencedColumn: (t) => t.uuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserProfilesTableFilterComposer(
            $db: $db,
            $table: $db.userProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BodyTapeMeasurementsTableOrderingComposer
    extends Composer<_$AppDatabase, $BodyTapeMeasurementsTable> {
  $$BodyTapeMeasurementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get measuredAtUtc => $composableBuilder(
    column: $table.measuredAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get chestCm => $composableBuilder(
    column: $table.chestCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get waistCm => $composableBuilder(
    column: $table.waistCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get hipsCm => $composableBuilder(
    column: $table.hipsCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get thighCm => $composableBuilder(
    column: $table.thighCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  $$UserProfilesTableOrderingComposer get userId {
    final $$UserProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.userProfiles,
      getReferencedColumn: (t) => t.uuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.userProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BodyTapeMeasurementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BodyTapeMeasurementsTable> {
  $$BodyTapeMeasurementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<DateTime> get measuredAtUtc => $composableBuilder(
    column: $table.measuredAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAtUtc => $composableBuilder(
    column: $table.deletedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<double> get chestCm =>
      $composableBuilder(column: $table.chestCm, builder: (column) => column);

  GeneratedColumn<double> get waistCm =>
      $composableBuilder(column: $table.waistCm, builder: (column) => column);

  GeneratedColumn<double> get hipsCm =>
      $composableBuilder(column: $table.hipsCm, builder: (column) => column);

  GeneratedColumn<double> get thighCm =>
      $composableBuilder(column: $table.thighCm, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  $$UserProfilesTableAnnotationComposer get userId {
    final $$UserProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.userProfiles,
      getReferencedColumn: (t) => t.uuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.userProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BodyTapeMeasurementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BodyTapeMeasurementsTable,
          BodyTapeMeasurementRow,
          $$BodyTapeMeasurementsTableFilterComposer,
          $$BodyTapeMeasurementsTableOrderingComposer,
          $$BodyTapeMeasurementsTableAnnotationComposer,
          $$BodyTapeMeasurementsTableCreateCompanionBuilder,
          $$BodyTapeMeasurementsTableUpdateCompanionBuilder,
          (BodyTapeMeasurementRow, $$BodyTapeMeasurementsTableReferences),
          BodyTapeMeasurementRow,
          PrefetchHooks Function({bool userId})
        > {
  $$BodyTapeMeasurementsTableTableManager(
    _$AppDatabase db,
    $BodyTapeMeasurementsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BodyTapeMeasurementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BodyTapeMeasurementsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$BodyTapeMeasurementsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<DateTime> measuredAtUtc = const Value.absent(),
                Value<DateTime> updatedAtUtc = const Value.absent(),
                Value<DateTime?> deletedAtUtc = const Value.absent(),
                Value<double?> chestCm = const Value.absent(),
                Value<double?> waistCm = const Value.absent(),
                Value<double?> hipsCm = const Value.absent(),
                Value<double?> thighCm = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BodyTapeMeasurementsCompanion(
                uuid: uuid,
                userId: userId,
                measuredAtUtc: measuredAtUtc,
                updatedAtUtc: updatedAtUtc,
                deletedAtUtc: deletedAtUtc,
                chestCm: chestCm,
                waistCm: waistCm,
                hipsCm: hipsCm,
                thighCm: thighCm,
                note: note,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String uuid,
                required String userId,
                required DateTime measuredAtUtc,
                required DateTime updatedAtUtc,
                Value<DateTime?> deletedAtUtc = const Value.absent(),
                Value<double?> chestCm = const Value.absent(),
                Value<double?> waistCm = const Value.absent(),
                Value<double?> hipsCm = const Value.absent(),
                Value<double?> thighCm = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BodyTapeMeasurementsCompanion.insert(
                uuid: uuid,
                userId: userId,
                measuredAtUtc: measuredAtUtc,
                updatedAtUtc: updatedAtUtc,
                deletedAtUtc: deletedAtUtc,
                chestCm: chestCm,
                waistCm: waistCm,
                hipsCm: hipsCm,
                thighCm: thighCm,
                note: note,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $BodyTapeMeasurementsTable,
                    BodyTapeMeasurementRow
                  >(table),
                  $$BodyTapeMeasurementsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({userId = false}) {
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
                    if (userId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.userId,
                        referencedTable: $$BodyTapeMeasurementsTableReferences
                            ._userIdTable(db),
                        referencedColumn: $$BodyTapeMeasurementsTableReferences
                            ._userIdTable(db)
                            .uuid,
                      ) as T;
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

typedef $$BodyTapeMeasurementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BodyTapeMeasurementsTable,
      BodyTapeMeasurementRow,
      $$BodyTapeMeasurementsTableFilterComposer,
      $$BodyTapeMeasurementsTableOrderingComposer,
      $$BodyTapeMeasurementsTableAnnotationComposer,
      $$BodyTapeMeasurementsTableCreateCompanionBuilder,
      $$BodyTapeMeasurementsTableUpdateCompanionBuilder,
      (BodyTapeMeasurementRow, $$BodyTapeMeasurementsTableReferences),
      BodyTapeMeasurementRow,
      PrefetchHooks Function({bool userId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$UserProfilesTableTableManager get userProfiles =>
      $$UserProfilesTableTableManager(_db, _db.userProfiles);
  $$MeasurementsTableTableManager get measurements =>
      $$MeasurementsTableTableManager(_db, _db.measurements);
  $$MeasurementTagsTableTableManager get measurementTags =>
      $$MeasurementTagsTableTableManager(_db, _db.measurementTags);
  $$SyncPeersTableTableManager get syncPeers =>
      $$SyncPeersTableTableManager(_db, _db.syncPeers);
  $$SyncOutboxTableTableManager get syncOutbox =>
      $$SyncOutboxTableTableManager(_db, _db.syncOutbox);
  $$DiagnosticLogsTableTableManager get diagnosticLogs =>
      $$DiagnosticLogsTableTableManager(_db, _db.diagnosticLogs);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$BodyTapeMeasurementsTableTableManager get bodyTapeMeasurements =>
      $$BodyTapeMeasurementsTableTableManager(_db, _db.bodyTapeMeasurements);
}
