// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $AthletesTable extends Athletes with TableInfo<$AthletesTable, Person> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AthletesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
    clientDefault: () => const Uuid().v4(),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
    'dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _baseMeta = const VerificationMeta('base');
  @override
  late final GeneratedColumn<String> base = GeneratedColumn<String>(
    'base',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    uuid,
    rev,
    dirty,
    version,
    base,
    deleted,
    name,
    archived,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'athletes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Person> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    }
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('dirty')) {
      context.handle(
        _dirtyMeta,
        dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('base')) {
      context.handle(
        _baseMeta,
        base.isAcceptableOrUnknown(data['base']!, _baseMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Person map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Person(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
    );
  }

  @override
  $AthletesTable createAlias(String alias) {
    return $AthletesTable(attachedDatabase, alias);
  }
}

class AthletesCompanion extends UpdateCompanion<Person> {
  final Value<int> id;
  final Value<String> uuid;
  final Value<int?> rev;
  final Value<bool> dirty;
  final Value<int> version;
  final Value<String?> base;
  final Value<bool> deleted;
  final Value<String> name;
  final Value<bool> archived;
  const AthletesCompanion({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.rev = const Value.absent(),
    this.dirty = const Value.absent(),
    this.version = const Value.absent(),
    this.base = const Value.absent(),
    this.deleted = const Value.absent(),
    this.name = const Value.absent(),
    this.archived = const Value.absent(),
  });
  AthletesCompanion.insert({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.rev = const Value.absent(),
    this.dirty = const Value.absent(),
    this.version = const Value.absent(),
    this.base = const Value.absent(),
    this.deleted = const Value.absent(),
    required String name,
    this.archived = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Person> custom({
    Expression<int>? id,
    Expression<String>? uuid,
    Expression<int>? rev,
    Expression<bool>? dirty,
    Expression<int>? version,
    Expression<String>? base,
    Expression<bool>? deleted,
    Expression<String>? name,
    Expression<bool>? archived,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uuid != null) 'uuid': uuid,
      if (rev != null) 'rev': rev,
      if (dirty != null) 'dirty': dirty,
      if (version != null) 'version': version,
      if (base != null) 'base': base,
      if (deleted != null) 'deleted': deleted,
      if (name != null) 'name': name,
      if (archived != null) 'archived': archived,
    });
  }

  AthletesCompanion copyWith({
    Value<int>? id,
    Value<String>? uuid,
    Value<int?>? rev,
    Value<bool>? dirty,
    Value<int>? version,
    Value<String?>? base,
    Value<bool>? deleted,
    Value<String>? name,
    Value<bool>? archived,
  }) {
    return AthletesCompanion(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      rev: rev ?? this.rev,
      dirty: dirty ?? this.dirty,
      version: version ?? this.version,
      base: base ?? this.base,
      deleted: deleted ?? this.deleted,
      name: name ?? this.name,
      archived: archived ?? this.archived,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (base.present) {
      map['base'] = Variable<String>(base.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AthletesCompanion(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('rev: $rev, ')
          ..write('dirty: $dirty, ')
          ..write('version: $version, ')
          ..write('base: $base, ')
          ..write('deleted: $deleted, ')
          ..write('name: $name, ')
          ..write('archived: $archived')
          ..write(')'))
        .toString();
  }
}

class $CoachesTable extends Coaches with TableInfo<$CoachesTable, Person> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CoachesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
    clientDefault: () => const Uuid().v4(),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
    'dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _baseMeta = const VerificationMeta('base');
  @override
  late final GeneratedColumn<String> base = GeneratedColumn<String>(
    'base',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    uuid,
    rev,
    dirty,
    version,
    base,
    deleted,
    name,
    archived,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'coaches';
  @override
  VerificationContext validateIntegrity(
    Insertable<Person> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    }
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('dirty')) {
      context.handle(
        _dirtyMeta,
        dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('base')) {
      context.handle(
        _baseMeta,
        base.isAcceptableOrUnknown(data['base']!, _baseMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Person map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Person(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
    );
  }

  @override
  $CoachesTable createAlias(String alias) {
    return $CoachesTable(attachedDatabase, alias);
  }
}

class CoachesCompanion extends UpdateCompanion<Person> {
  final Value<int> id;
  final Value<String> uuid;
  final Value<int?> rev;
  final Value<bool> dirty;
  final Value<int> version;
  final Value<String?> base;
  final Value<bool> deleted;
  final Value<String> name;
  final Value<bool> archived;
  const CoachesCompanion({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.rev = const Value.absent(),
    this.dirty = const Value.absent(),
    this.version = const Value.absent(),
    this.base = const Value.absent(),
    this.deleted = const Value.absent(),
    this.name = const Value.absent(),
    this.archived = const Value.absent(),
  });
  CoachesCompanion.insert({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.rev = const Value.absent(),
    this.dirty = const Value.absent(),
    this.version = const Value.absent(),
    this.base = const Value.absent(),
    this.deleted = const Value.absent(),
    required String name,
    this.archived = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Person> custom({
    Expression<int>? id,
    Expression<String>? uuid,
    Expression<int>? rev,
    Expression<bool>? dirty,
    Expression<int>? version,
    Expression<String>? base,
    Expression<bool>? deleted,
    Expression<String>? name,
    Expression<bool>? archived,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uuid != null) 'uuid': uuid,
      if (rev != null) 'rev': rev,
      if (dirty != null) 'dirty': dirty,
      if (version != null) 'version': version,
      if (base != null) 'base': base,
      if (deleted != null) 'deleted': deleted,
      if (name != null) 'name': name,
      if (archived != null) 'archived': archived,
    });
  }

  CoachesCompanion copyWith({
    Value<int>? id,
    Value<String>? uuid,
    Value<int?>? rev,
    Value<bool>? dirty,
    Value<int>? version,
    Value<String?>? base,
    Value<bool>? deleted,
    Value<String>? name,
    Value<bool>? archived,
  }) {
    return CoachesCompanion(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      rev: rev ?? this.rev,
      dirty: dirty ?? this.dirty,
      version: version ?? this.version,
      base: base ?? this.base,
      deleted: deleted ?? this.deleted,
      name: name ?? this.name,
      archived: archived ?? this.archived,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (base.present) {
      map['base'] = Variable<String>(base.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CoachesCompanion(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('rev: $rev, ')
          ..write('dirty: $dirty, ')
          ..write('version: $version, ')
          ..write('base: $base, ')
          ..write('deleted: $deleted, ')
          ..write('name: $name, ')
          ..write('archived: $archived')
          ..write(')'))
        .toString();
  }
}

class $TrialDistancesTable extends TrialDistances
    with TableInfo<$TrialDistancesTable, TrialDistance> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrialDistancesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
    clientDefault: () => const Uuid().v4(),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
    'dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _baseMeta = const VerificationMeta('base');
  @override
  late final GeneratedColumn<String> base = GeneratedColumn<String>(
    'base',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _metersMeta = const VerificationMeta('meters');
  @override
  late final GeneratedColumn<int> meters = GeneratedColumn<int>(
    'meters',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    uuid,
    rev,
    dirty,
    version,
    base,
    deleted,
    name,
    description,
    meters,
    archived,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trial_distances';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrialDistance> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    }
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('dirty')) {
      context.handle(
        _dirtyMeta,
        dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('base')) {
      context.handle(
        _baseMeta,
        base.isAcceptableOrUnknown(data['base']!, _baseMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('meters')) {
      context.handle(
        _metersMeta,
        meters.isAcceptableOrUnknown(data['meters']!, _metersMeta),
      );
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TrialDistance map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrialDistance(
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      meters: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}meters'],
      ),
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
    );
  }

  @override
  $TrialDistancesTable createAlias(String alias) {
    return $TrialDistancesTable(attachedDatabase, alias);
  }
}

class TrialDistancesCompanion extends UpdateCompanion<TrialDistance> {
  final Value<int> id;
  final Value<String> uuid;
  final Value<int?> rev;
  final Value<bool> dirty;
  final Value<int> version;
  final Value<String?> base;
  final Value<bool> deleted;
  final Value<String> name;
  final Value<String> description;
  final Value<int?> meters;
  final Value<bool> archived;
  const TrialDistancesCompanion({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.rev = const Value.absent(),
    this.dirty = const Value.absent(),
    this.version = const Value.absent(),
    this.base = const Value.absent(),
    this.deleted = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.meters = const Value.absent(),
    this.archived = const Value.absent(),
  });
  TrialDistancesCompanion.insert({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.rev = const Value.absent(),
    this.dirty = const Value.absent(),
    this.version = const Value.absent(),
    this.base = const Value.absent(),
    this.deleted = const Value.absent(),
    required String name,
    required String description,
    this.meters = const Value.absent(),
    this.archived = const Value.absent(),
  }) : name = Value(name),
       description = Value(description);
  static Insertable<TrialDistance> custom({
    Expression<int>? id,
    Expression<String>? uuid,
    Expression<int>? rev,
    Expression<bool>? dirty,
    Expression<int>? version,
    Expression<String>? base,
    Expression<bool>? deleted,
    Expression<String>? name,
    Expression<String>? description,
    Expression<int>? meters,
    Expression<bool>? archived,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uuid != null) 'uuid': uuid,
      if (rev != null) 'rev': rev,
      if (dirty != null) 'dirty': dirty,
      if (version != null) 'version': version,
      if (base != null) 'base': base,
      if (deleted != null) 'deleted': deleted,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (meters != null) 'meters': meters,
      if (archived != null) 'archived': archived,
    });
  }

  TrialDistancesCompanion copyWith({
    Value<int>? id,
    Value<String>? uuid,
    Value<int?>? rev,
    Value<bool>? dirty,
    Value<int>? version,
    Value<String?>? base,
    Value<bool>? deleted,
    Value<String>? name,
    Value<String>? description,
    Value<int?>? meters,
    Value<bool>? archived,
  }) {
    return TrialDistancesCompanion(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      rev: rev ?? this.rev,
      dirty: dirty ?? this.dirty,
      version: version ?? this.version,
      base: base ?? this.base,
      deleted: deleted ?? this.deleted,
      name: name ?? this.name,
      description: description ?? this.description,
      meters: meters ?? this.meters,
      archived: archived ?? this.archived,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (base.present) {
      map['base'] = Variable<String>(base.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (meters.present) {
      map['meters'] = Variable<int>(meters.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrialDistancesCompanion(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('rev: $rev, ')
          ..write('dirty: $dirty, ')
          ..write('version: $version, ')
          ..write('base: $base, ')
          ..write('deleted: $deleted, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('meters: $meters, ')
          ..write('archived: $archived')
          ..write(')'))
        .toString();
  }
}

class $WorkoutsTable extends Workouts with TableInfo<$WorkoutsTable, Workout> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
    clientDefault: () => const Uuid().v4(),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
    'dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _baseMeta = const VerificationMeta('base');
  @override
  late final GeneratedColumn<String> base = GeneratedColumn<String>(
    'base',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  late final GeneratedColumnWithTypeConverter<List<WorkoutPart>, String> parts =
      GeneratedColumn<String>(
        'parts',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<WorkoutPart>>($WorkoutsTable.$converterparts);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    uuid,
    rev,
    dirty,
    version,
    base,
    deleted,
    name,
    parts,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workouts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Workout> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    }
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('dirty')) {
      context.handle(
        _dirtyMeta,
        dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('base')) {
      context.handle(
        _baseMeta,
        base.isAcceptableOrUnknown(data['base']!, _baseMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Workout map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Workout(
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      parts: $WorkoutsTable.$converterparts.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}parts'],
        )!,
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
    );
  }

  @override
  $WorkoutsTable createAlias(String alias) {
    return $WorkoutsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<List<WorkoutPart>, String, Object?>
  $converterparts = partsConverter;
}

class WorkoutsCompanion extends UpdateCompanion<Workout> {
  final Value<int> id;
  final Value<String> uuid;
  final Value<int?> rev;
  final Value<bool> dirty;
  final Value<int> version;
  final Value<String?> base;
  final Value<bool> deleted;
  final Value<String> name;
  final Value<List<WorkoutPart>> parts;
  const WorkoutsCompanion({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.rev = const Value.absent(),
    this.dirty = const Value.absent(),
    this.version = const Value.absent(),
    this.base = const Value.absent(),
    this.deleted = const Value.absent(),
    this.name = const Value.absent(),
    this.parts = const Value.absent(),
  });
  WorkoutsCompanion.insert({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.rev = const Value.absent(),
    this.dirty = const Value.absent(),
    this.version = const Value.absent(),
    this.base = const Value.absent(),
    this.deleted = const Value.absent(),
    required String name,
    required List<WorkoutPart> parts,
  }) : name = Value(name),
       parts = Value(parts);
  static Insertable<Workout> custom({
    Expression<int>? id,
    Expression<String>? uuid,
    Expression<int>? rev,
    Expression<bool>? dirty,
    Expression<int>? version,
    Expression<String>? base,
    Expression<bool>? deleted,
    Expression<String>? name,
    Expression<String>? parts,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uuid != null) 'uuid': uuid,
      if (rev != null) 'rev': rev,
      if (dirty != null) 'dirty': dirty,
      if (version != null) 'version': version,
      if (base != null) 'base': base,
      if (deleted != null) 'deleted': deleted,
      if (name != null) 'name': name,
      if (parts != null) 'parts': parts,
    });
  }

  WorkoutsCompanion copyWith({
    Value<int>? id,
    Value<String>? uuid,
    Value<int?>? rev,
    Value<bool>? dirty,
    Value<int>? version,
    Value<String?>? base,
    Value<bool>? deleted,
    Value<String>? name,
    Value<List<WorkoutPart>>? parts,
  }) {
    return WorkoutsCompanion(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      rev: rev ?? this.rev,
      dirty: dirty ?? this.dirty,
      version: version ?? this.version,
      base: base ?? this.base,
      deleted: deleted ?? this.deleted,
      name: name ?? this.name,
      parts: parts ?? this.parts,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (base.present) {
      map['base'] = Variable<String>(base.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (parts.present) {
      map['parts'] = Variable<String>(
        $WorkoutsTable.$converterparts.toSql(parts.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutsCompanion(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('rev: $rev, ')
          ..write('dirty: $dirty, ')
          ..write('version: $version, ')
          ..write('base: $base, ')
          ..write('deleted: $deleted, ')
          ..write('name: $name, ')
          ..write('parts: $parts')
          ..write(')'))
        .toString();
  }
}

class $SessionsTable extends Sessions
    with TableInfo<$SessionsTable, SessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
    clientDefault: () => const Uuid().v4(),
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
    'dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _baseMeta = const VerificationMeta('base');
  @override
  late final GeneratedColumn<String> base = GeneratedColumn<String>(
    'base',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Workout, String> workout =
      GeneratedColumn<String>(
        'workout',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Workout>($SessionsTable.$converterworkout);
  @override
  late final GeneratedColumnWithTypeConverter<SessionStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<SessionStatus>($SessionsTable.$converterstatus);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> plannedAt =
      GeneratedColumn<int>(
        'planned_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($SessionsTable.$converterplannedAtn);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> startedAt =
      GeneratedColumn<int>(
        'started_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($SessionsTable.$converterstartedAtn);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> finishedAt =
      GeneratedColumn<int>(
        'finished_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($SessionsTable.$converterfinishedAtn);
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Weather?, String> weather =
      GeneratedColumn<String>(
        'weather',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Weather?>($SessionsTable.$converterweathern);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    uuid,
    rev,
    dirty,
    version,
    base,
    deleted,
    workout,
    status,
    plannedAt,
    startedAt,
    finishedAt,
    note,
    weather,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<SessionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    }
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    if (data.containsKey('dirty')) {
      context.handle(
        _dirtyMeta,
        dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('base')) {
      context.handle(
        _baseMeta,
        base.isAcceptableOrUnknown(data['base']!, _baseMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    } else if (isInserting) {
      context.missing(_noteMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      ),
      dirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dirty'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      base: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}base'],
      ),
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      workout: $SessionsTable.$converterworkout.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}workout'],
        )!,
      ),
      status: $SessionsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      plannedAt: $SessionsTable.$converterplannedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}planned_at'],
        ),
      ),
      startedAt: $SessionsTable.$converterstartedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}started_at'],
        ),
      ),
      finishedAt: $SessionsTable.$converterfinishedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}finished_at'],
        ),
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      weather: $SessionsTable.$converterweathern.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}weather'],
        ),
      ),
    );
  }

  @override
  $SessionsTable createAlias(String alias) {
    return $SessionsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Workout, String, Object?> $converterworkout =
      workoutConverter;
  static JsonTypeConverter2<SessionStatus, String, String> $converterstatus =
      const EnumNameConverter<SessionStatus>(SessionStatus.values);
  static TypeConverter<DateTime, int> $converterplannedAt =
      const TimeConverter();
  static TypeConverter<DateTime?, int?> $converterplannedAtn =
      NullAwareTypeConverter.wrap($converterplannedAt);
  static TypeConverter<DateTime, int> $converterstartedAt =
      const TimeConverter();
  static TypeConverter<DateTime?, int?> $converterstartedAtn =
      NullAwareTypeConverter.wrap($converterstartedAt);
  static TypeConverter<DateTime, int> $converterfinishedAt =
      const TimeConverter();
  static TypeConverter<DateTime?, int?> $converterfinishedAtn =
      NullAwareTypeConverter.wrap($converterfinishedAt);
  static JsonTypeConverter2<Weather, String, Object?> $converterweather =
      weatherConverter;
  static JsonTypeConverter2<Weather?, String?, Object?> $converterweathern =
      JsonTypeConverter2.asNullable($converterweather);
}

class SessionRow extends DataClass implements Insertable<SessionRow> {
  final int id;

  /// Tells the row apart from those made on other devices. Only the sync
  /// uses it.
  final String uuid;

  /// The revision the server gave the row, null until it is uploaded.
  final int? rev;

  /// Whether the row waits to be uploaded.
  final bool dirty;

  /// Goes up with each change, to notice one made during an upload.
  final int version;

  /// The row as the server last had it, in JSON, to merge conflicts.
  final String? base;

  /// Deleted rows stay, so that the deletion can be synced.
  final bool deleted;
  final Workout workout;
  final SessionStatus status;
  final DateTime? plannedAt;
  final DateTime? startedAt;
  final DateTime? finishedAt;
  final String note;
  final Weather? weather;
  const SessionRow({
    required this.id,
    required this.uuid,
    this.rev,
    required this.dirty,
    required this.version,
    this.base,
    required this.deleted,
    required this.workout,
    required this.status,
    this.plannedAt,
    this.startedAt,
    this.finishedAt,
    required this.note,
    this.weather,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uuid'] = Variable<String>(uuid);
    if (!nullToAbsent || rev != null) {
      map['rev'] = Variable<int>(rev);
    }
    map['dirty'] = Variable<bool>(dirty);
    map['version'] = Variable<int>(version);
    if (!nullToAbsent || base != null) {
      map['base'] = Variable<String>(base);
    }
    map['deleted'] = Variable<bool>(deleted);
    {
      map['workout'] = Variable<String>(
        $SessionsTable.$converterworkout.toSql(workout),
      );
    }
    {
      map['status'] = Variable<String>(
        $SessionsTable.$converterstatus.toSql(status),
      );
    }
    if (!nullToAbsent || plannedAt != null) {
      map['planned_at'] = Variable<int>(
        $SessionsTable.$converterplannedAtn.toSql(plannedAt),
      );
    }
    if (!nullToAbsent || startedAt != null) {
      map['started_at'] = Variable<int>(
        $SessionsTable.$converterstartedAtn.toSql(startedAt),
      );
    }
    if (!nullToAbsent || finishedAt != null) {
      map['finished_at'] = Variable<int>(
        $SessionsTable.$converterfinishedAtn.toSql(finishedAt),
      );
    }
    map['note'] = Variable<String>(note);
    if (!nullToAbsent || weather != null) {
      map['weather'] = Variable<String>(
        $SessionsTable.$converterweathern.toSql(weather),
      );
    }
    return map;
  }

  SessionsCompanion toCompanion(bool nullToAbsent) {
    return SessionsCompanion(
      id: Value(id),
      uuid: Value(uuid),
      rev: rev == null && nullToAbsent ? const Value.absent() : Value(rev),
      dirty: Value(dirty),
      version: Value(version),
      base: base == null && nullToAbsent ? const Value.absent() : Value(base),
      deleted: Value(deleted),
      workout: Value(workout),
      status: Value(status),
      plannedAt: plannedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(plannedAt),
      startedAt: startedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(startedAt),
      finishedAt: finishedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(finishedAt),
      note: Value(note),
      weather: weather == null && nullToAbsent
          ? const Value.absent()
          : Value(weather),
    );
  }

  factory SessionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionRow(
      id: serializer.fromJson<int>(json['id']),
      uuid: serializer.fromJson<String>(json['uuid']),
      rev: serializer.fromJson<int?>(json['rev']),
      dirty: serializer.fromJson<bool>(json['dirty']),
      version: serializer.fromJson<int>(json['version']),
      base: serializer.fromJson<String?>(json['base']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      workout: $SessionsTable.$converterworkout.fromJson(
        serializer.fromJson<Object?>(json['workout']),
      ),
      status: $SessionsTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      plannedAt: serializer.fromJson<DateTime?>(json['plannedAt']),
      startedAt: serializer.fromJson<DateTime?>(json['startedAt']),
      finishedAt: serializer.fromJson<DateTime?>(json['finishedAt']),
      note: serializer.fromJson<String>(json['note']),
      weather: $SessionsTable.$converterweathern.fromJson(
        serializer.fromJson<Object?>(json['weather']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'uuid': serializer.toJson<String>(uuid),
      'rev': serializer.toJson<int?>(rev),
      'dirty': serializer.toJson<bool>(dirty),
      'version': serializer.toJson<int>(version),
      'base': serializer.toJson<String?>(base),
      'deleted': serializer.toJson<bool>(deleted),
      'workout': serializer.toJson<Object?>(
        $SessionsTable.$converterworkout.toJson(workout),
      ),
      'status': serializer.toJson<String>(
        $SessionsTable.$converterstatus.toJson(status),
      ),
      'plannedAt': serializer.toJson<DateTime?>(plannedAt),
      'startedAt': serializer.toJson<DateTime?>(startedAt),
      'finishedAt': serializer.toJson<DateTime?>(finishedAt),
      'note': serializer.toJson<String>(note),
      'weather': serializer.toJson<Object?>(
        $SessionsTable.$converterweathern.toJson(weather),
      ),
    };
  }

  SessionRow copyWith({
    int? id,
    String? uuid,
    Value<int?> rev = const Value.absent(),
    bool? dirty,
    int? version,
    Value<String?> base = const Value.absent(),
    bool? deleted,
    Workout? workout,
    SessionStatus? status,
    Value<DateTime?> plannedAt = const Value.absent(),
    Value<DateTime?> startedAt = const Value.absent(),
    Value<DateTime?> finishedAt = const Value.absent(),
    String? note,
    Value<Weather?> weather = const Value.absent(),
  }) => SessionRow(
    id: id ?? this.id,
    uuid: uuid ?? this.uuid,
    rev: rev.present ? rev.value : this.rev,
    dirty: dirty ?? this.dirty,
    version: version ?? this.version,
    base: base.present ? base.value : this.base,
    deleted: deleted ?? this.deleted,
    workout: workout ?? this.workout,
    status: status ?? this.status,
    plannedAt: plannedAt.present ? plannedAt.value : this.plannedAt,
    startedAt: startedAt.present ? startedAt.value : this.startedAt,
    finishedAt: finishedAt.present ? finishedAt.value : this.finishedAt,
    note: note ?? this.note,
    weather: weather.present ? weather.value : this.weather,
  );
  SessionRow copyWithCompanion(SessionsCompanion data) {
    return SessionRow(
      id: data.id.present ? data.id.value : this.id,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      rev: data.rev.present ? data.rev.value : this.rev,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
      version: data.version.present ? data.version.value : this.version,
      base: data.base.present ? data.base.value : this.base,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      workout: data.workout.present ? data.workout.value : this.workout,
      status: data.status.present ? data.status.value : this.status,
      plannedAt: data.plannedAt.present ? data.plannedAt.value : this.plannedAt,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      finishedAt: data.finishedAt.present
          ? data.finishedAt.value
          : this.finishedAt,
      note: data.note.present ? data.note.value : this.note,
      weather: data.weather.present ? data.weather.value : this.weather,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessionRow(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('rev: $rev, ')
          ..write('dirty: $dirty, ')
          ..write('version: $version, ')
          ..write('base: $base, ')
          ..write('deleted: $deleted, ')
          ..write('workout: $workout, ')
          ..write('status: $status, ')
          ..write('plannedAt: $plannedAt, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('note: $note, ')
          ..write('weather: $weather')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    uuid,
    rev,
    dirty,
    version,
    base,
    deleted,
    workout,
    status,
    plannedAt,
    startedAt,
    finishedAt,
    note,
    weather,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionRow &&
          other.id == this.id &&
          other.uuid == this.uuid &&
          other.rev == this.rev &&
          other.dirty == this.dirty &&
          other.version == this.version &&
          other.base == this.base &&
          other.deleted == this.deleted &&
          other.workout == this.workout &&
          other.status == this.status &&
          other.plannedAt == this.plannedAt &&
          other.startedAt == this.startedAt &&
          other.finishedAt == this.finishedAt &&
          other.note == this.note &&
          other.weather == this.weather);
}

class SessionsCompanion extends UpdateCompanion<SessionRow> {
  final Value<int> id;
  final Value<String> uuid;
  final Value<int?> rev;
  final Value<bool> dirty;
  final Value<int> version;
  final Value<String?> base;
  final Value<bool> deleted;
  final Value<Workout> workout;
  final Value<SessionStatus> status;
  final Value<DateTime?> plannedAt;
  final Value<DateTime?> startedAt;
  final Value<DateTime?> finishedAt;
  final Value<String> note;
  final Value<Weather?> weather;
  const SessionsCompanion({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.rev = const Value.absent(),
    this.dirty = const Value.absent(),
    this.version = const Value.absent(),
    this.base = const Value.absent(),
    this.deleted = const Value.absent(),
    this.workout = const Value.absent(),
    this.status = const Value.absent(),
    this.plannedAt = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.finishedAt = const Value.absent(),
    this.note = const Value.absent(),
    this.weather = const Value.absent(),
  });
  SessionsCompanion.insert({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.rev = const Value.absent(),
    this.dirty = const Value.absent(),
    this.version = const Value.absent(),
    this.base = const Value.absent(),
    this.deleted = const Value.absent(),
    required Workout workout,
    required SessionStatus status,
    this.plannedAt = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.finishedAt = const Value.absent(),
    required String note,
    this.weather = const Value.absent(),
  }) : workout = Value(workout),
       status = Value(status),
       note = Value(note);
  static Insertable<SessionRow> custom({
    Expression<int>? id,
    Expression<String>? uuid,
    Expression<int>? rev,
    Expression<bool>? dirty,
    Expression<int>? version,
    Expression<String>? base,
    Expression<bool>? deleted,
    Expression<String>? workout,
    Expression<String>? status,
    Expression<int>? plannedAt,
    Expression<int>? startedAt,
    Expression<int>? finishedAt,
    Expression<String>? note,
    Expression<String>? weather,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uuid != null) 'uuid': uuid,
      if (rev != null) 'rev': rev,
      if (dirty != null) 'dirty': dirty,
      if (version != null) 'version': version,
      if (base != null) 'base': base,
      if (deleted != null) 'deleted': deleted,
      if (workout != null) 'workout': workout,
      if (status != null) 'status': status,
      if (plannedAt != null) 'planned_at': plannedAt,
      if (startedAt != null) 'started_at': startedAt,
      if (finishedAt != null) 'finished_at': finishedAt,
      if (note != null) 'note': note,
      if (weather != null) 'weather': weather,
    });
  }

  SessionsCompanion copyWith({
    Value<int>? id,
    Value<String>? uuid,
    Value<int?>? rev,
    Value<bool>? dirty,
    Value<int>? version,
    Value<String?>? base,
    Value<bool>? deleted,
    Value<Workout>? workout,
    Value<SessionStatus>? status,
    Value<DateTime?>? plannedAt,
    Value<DateTime?>? startedAt,
    Value<DateTime?>? finishedAt,
    Value<String>? note,
    Value<Weather?>? weather,
  }) {
    return SessionsCompanion(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      rev: rev ?? this.rev,
      dirty: dirty ?? this.dirty,
      version: version ?? this.version,
      base: base ?? this.base,
      deleted: deleted ?? this.deleted,
      workout: workout ?? this.workout,
      status: status ?? this.status,
      plannedAt: plannedAt ?? this.plannedAt,
      startedAt: startedAt ?? this.startedAt,
      finishedAt: finishedAt ?? this.finishedAt,
      note: note ?? this.note,
      weather: weather ?? this.weather,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (base.present) {
      map['base'] = Variable<String>(base.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (workout.present) {
      map['workout'] = Variable<String>(
        $SessionsTable.$converterworkout.toSql(workout.value),
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $SessionsTable.$converterstatus.toSql(status.value),
      );
    }
    if (plannedAt.present) {
      map['planned_at'] = Variable<int>(
        $SessionsTable.$converterplannedAtn.toSql(plannedAt.value),
      );
    }
    if (startedAt.present) {
      map['started_at'] = Variable<int>(
        $SessionsTable.$converterstartedAtn.toSql(startedAt.value),
      );
    }
    if (finishedAt.present) {
      map['finished_at'] = Variable<int>(
        $SessionsTable.$converterfinishedAtn.toSql(finishedAt.value),
      );
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (weather.present) {
      map['weather'] = Variable<String>(
        $SessionsTable.$converterweathern.toSql(weather.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionsCompanion(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('rev: $rev, ')
          ..write('dirty: $dirty, ')
          ..write('version: $version, ')
          ..write('base: $base, ')
          ..write('deleted: $deleted, ')
          ..write('workout: $workout, ')
          ..write('status: $status, ')
          ..write('plannedAt: $plannedAt, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('note: $note, ')
          ..write('weather: $weather')
          ..write(')'))
        .toString();
  }
}

class $SessionAthletesTable extends SessionAthletes
    with TableInfo<$SessionAthletesTable, SessionAthlete> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionAthletesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<int> sessionId = GeneratedColumn<int>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sessions (id)',
    ),
  );
  static const VerificationMeta _athleteIdMeta = const VerificationMeta(
    'athleteId',
  );
  @override
  late final GeneratedColumn<int> athleteId = GeneratedColumn<int>(
    'athlete_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES athletes (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [sessionId, athleteId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'session_athletes';
  @override
  VerificationContext validateIntegrity(
    Insertable<SessionAthlete> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('athlete_id')) {
      context.handle(
        _athleteIdMeta,
        athleteId.isAcceptableOrUnknown(data['athlete_id']!, _athleteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_athleteIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sessionId, athleteId};
  @override
  SessionAthlete map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionAthlete(
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_id'],
      )!,
      athleteId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}athlete_id'],
      )!,
    );
  }

  @override
  $SessionAthletesTable createAlias(String alias) {
    return $SessionAthletesTable(attachedDatabase, alias);
  }
}

class SessionAthlete extends DataClass implements Insertable<SessionAthlete> {
  final int sessionId;
  final int athleteId;
  const SessionAthlete({required this.sessionId, required this.athleteId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['session_id'] = Variable<int>(sessionId);
    map['athlete_id'] = Variable<int>(athleteId);
    return map;
  }

  SessionAthletesCompanion toCompanion(bool nullToAbsent) {
    return SessionAthletesCompanion(
      sessionId: Value(sessionId),
      athleteId: Value(athleteId),
    );
  }

  factory SessionAthlete.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionAthlete(
      sessionId: serializer.fromJson<int>(json['sessionId']),
      athleteId: serializer.fromJson<int>(json['athleteId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sessionId': serializer.toJson<int>(sessionId),
      'athleteId': serializer.toJson<int>(athleteId),
    };
  }

  SessionAthlete copyWith({int? sessionId, int? athleteId}) => SessionAthlete(
    sessionId: sessionId ?? this.sessionId,
    athleteId: athleteId ?? this.athleteId,
  );
  SessionAthlete copyWithCompanion(SessionAthletesCompanion data) {
    return SessionAthlete(
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      athleteId: data.athleteId.present ? data.athleteId.value : this.athleteId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessionAthlete(')
          ..write('sessionId: $sessionId, ')
          ..write('athleteId: $athleteId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(sessionId, athleteId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionAthlete &&
          other.sessionId == this.sessionId &&
          other.athleteId == this.athleteId);
}

class SessionAthletesCompanion extends UpdateCompanion<SessionAthlete> {
  final Value<int> sessionId;
  final Value<int> athleteId;
  final Value<int> rowid;
  const SessionAthletesCompanion({
    this.sessionId = const Value.absent(),
    this.athleteId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SessionAthletesCompanion.insert({
    required int sessionId,
    required int athleteId,
    this.rowid = const Value.absent(),
  }) : sessionId = Value(sessionId),
       athleteId = Value(athleteId);
  static Insertable<SessionAthlete> custom({
    Expression<int>? sessionId,
    Expression<int>? athleteId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sessionId != null) 'session_id': sessionId,
      if (athleteId != null) 'athlete_id': athleteId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SessionAthletesCompanion copyWith({
    Value<int>? sessionId,
    Value<int>? athleteId,
    Value<int>? rowid,
  }) {
    return SessionAthletesCompanion(
      sessionId: sessionId ?? this.sessionId,
      athleteId: athleteId ?? this.athleteId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sessionId.present) {
      map['session_id'] = Variable<int>(sessionId.value);
    }
    if (athleteId.present) {
      map['athlete_id'] = Variable<int>(athleteId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionAthletesCompanion(')
          ..write('sessionId: $sessionId, ')
          ..write('athleteId: $athleteId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SessionCoachesTable extends SessionCoaches
    with TableInfo<$SessionCoachesTable, SessionCoach> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionCoachesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<int> sessionId = GeneratedColumn<int>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sessions (id)',
    ),
  );
  static const VerificationMeta _coachIdMeta = const VerificationMeta(
    'coachId',
  );
  @override
  late final GeneratedColumn<int> coachId = GeneratedColumn<int>(
    'coach_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES coaches (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [sessionId, coachId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'session_coaches';
  @override
  VerificationContext validateIntegrity(
    Insertable<SessionCoach> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('coach_id')) {
      context.handle(
        _coachIdMeta,
        coachId.isAcceptableOrUnknown(data['coach_id']!, _coachIdMeta),
      );
    } else if (isInserting) {
      context.missing(_coachIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sessionId, coachId};
  @override
  SessionCoach map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionCoach(
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_id'],
      )!,
      coachId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}coach_id'],
      )!,
    );
  }

  @override
  $SessionCoachesTable createAlias(String alias) {
    return $SessionCoachesTable(attachedDatabase, alias);
  }
}

class SessionCoach extends DataClass implements Insertable<SessionCoach> {
  final int sessionId;
  final int coachId;
  const SessionCoach({required this.sessionId, required this.coachId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['session_id'] = Variable<int>(sessionId);
    map['coach_id'] = Variable<int>(coachId);
    return map;
  }

  SessionCoachesCompanion toCompanion(bool nullToAbsent) {
    return SessionCoachesCompanion(
      sessionId: Value(sessionId),
      coachId: Value(coachId),
    );
  }

  factory SessionCoach.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionCoach(
      sessionId: serializer.fromJson<int>(json['sessionId']),
      coachId: serializer.fromJson<int>(json['coachId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sessionId': serializer.toJson<int>(sessionId),
      'coachId': serializer.toJson<int>(coachId),
    };
  }

  SessionCoach copyWith({int? sessionId, int? coachId}) => SessionCoach(
    sessionId: sessionId ?? this.sessionId,
    coachId: coachId ?? this.coachId,
  );
  SessionCoach copyWithCompanion(SessionCoachesCompanion data) {
    return SessionCoach(
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      coachId: data.coachId.present ? data.coachId.value : this.coachId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessionCoach(')
          ..write('sessionId: $sessionId, ')
          ..write('coachId: $coachId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(sessionId, coachId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionCoach &&
          other.sessionId == this.sessionId &&
          other.coachId == this.coachId);
}

class SessionCoachesCompanion extends UpdateCompanion<SessionCoach> {
  final Value<int> sessionId;
  final Value<int> coachId;
  final Value<int> rowid;
  const SessionCoachesCompanion({
    this.sessionId = const Value.absent(),
    this.coachId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SessionCoachesCompanion.insert({
    required int sessionId,
    required int coachId,
    this.rowid = const Value.absent(),
  }) : sessionId = Value(sessionId),
       coachId = Value(coachId);
  static Insertable<SessionCoach> custom({
    Expression<int>? sessionId,
    Expression<int>? coachId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sessionId != null) 'session_id': sessionId,
      if (coachId != null) 'coach_id': coachId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SessionCoachesCompanion copyWith({
    Value<int>? sessionId,
    Value<int>? coachId,
    Value<int>? rowid,
  }) {
    return SessionCoachesCompanion(
      sessionId: sessionId ?? this.sessionId,
      coachId: coachId ?? this.coachId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sessionId.present) {
      map['session_id'] = Variable<int>(sessionId.value);
    }
    if (coachId.present) {
      map['coach_id'] = Variable<int>(coachId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionCoachesCompanion(')
          ..write('sessionId: $sessionId, ')
          ..write('coachId: $coachId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SessionProgressTable extends SessionProgress
    with TableInfo<$SessionProgressTable, ProgressRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<int> sessionId = GeneratedColumn<int>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sessions (id)',
    ),
  );
  static const VerificationMeta _stepMeta = const VerificationMeta('step');
  @override
  late final GeneratedColumn<int> step = GeneratedColumn<int>(
    'step',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _elapsedMsMeta = const VerificationMeta(
    'elapsedMs',
  );
  @override
  late final GeneratedColumn<int> elapsedMs = GeneratedColumn<int>(
    'elapsed_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [sessionId, step, elapsedMs];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'session_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProgressRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    }
    if (data.containsKey('step')) {
      context.handle(
        _stepMeta,
        step.isAcceptableOrUnknown(data['step']!, _stepMeta),
      );
    } else if (isInserting) {
      context.missing(_stepMeta);
    }
    if (data.containsKey('elapsed_ms')) {
      context.handle(
        _elapsedMsMeta,
        elapsedMs.isAcceptableOrUnknown(data['elapsed_ms']!, _elapsedMsMeta),
      );
    } else if (isInserting) {
      context.missing(_elapsedMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sessionId};
  @override
  ProgressRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProgressRow(
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_id'],
      )!,
      step: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}step'],
      )!,
      elapsedMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}elapsed_ms'],
      )!,
    );
  }

  @override
  $SessionProgressTable createAlias(String alias) {
    return $SessionProgressTable(attachedDatabase, alias);
  }
}

class ProgressRow extends DataClass implements Insertable<ProgressRow> {
  final int sessionId;
  final int step;
  final int elapsedMs;
  const ProgressRow({
    required this.sessionId,
    required this.step,
    required this.elapsedMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['session_id'] = Variable<int>(sessionId);
    map['step'] = Variable<int>(step);
    map['elapsed_ms'] = Variable<int>(elapsedMs);
    return map;
  }

  SessionProgressCompanion toCompanion(bool nullToAbsent) {
    return SessionProgressCompanion(
      sessionId: Value(sessionId),
      step: Value(step),
      elapsedMs: Value(elapsedMs),
    );
  }

  factory ProgressRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProgressRow(
      sessionId: serializer.fromJson<int>(json['sessionId']),
      step: serializer.fromJson<int>(json['step']),
      elapsedMs: serializer.fromJson<int>(json['elapsedMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sessionId': serializer.toJson<int>(sessionId),
      'step': serializer.toJson<int>(step),
      'elapsedMs': serializer.toJson<int>(elapsedMs),
    };
  }

  ProgressRow copyWith({int? sessionId, int? step, int? elapsedMs}) =>
      ProgressRow(
        sessionId: sessionId ?? this.sessionId,
        step: step ?? this.step,
        elapsedMs: elapsedMs ?? this.elapsedMs,
      );
  ProgressRow copyWithCompanion(SessionProgressCompanion data) {
    return ProgressRow(
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      step: data.step.present ? data.step.value : this.step,
      elapsedMs: data.elapsedMs.present ? data.elapsedMs.value : this.elapsedMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProgressRow(')
          ..write('sessionId: $sessionId, ')
          ..write('step: $step, ')
          ..write('elapsedMs: $elapsedMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(sessionId, step, elapsedMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProgressRow &&
          other.sessionId == this.sessionId &&
          other.step == this.step &&
          other.elapsedMs == this.elapsedMs);
}

class SessionProgressCompanion extends UpdateCompanion<ProgressRow> {
  final Value<int> sessionId;
  final Value<int> step;
  final Value<int> elapsedMs;
  const SessionProgressCompanion({
    this.sessionId = const Value.absent(),
    this.step = const Value.absent(),
    this.elapsedMs = const Value.absent(),
  });
  SessionProgressCompanion.insert({
    this.sessionId = const Value.absent(),
    required int step,
    required int elapsedMs,
  }) : step = Value(step),
       elapsedMs = Value(elapsedMs);
  static Insertable<ProgressRow> custom({
    Expression<int>? sessionId,
    Expression<int>? step,
    Expression<int>? elapsedMs,
  }) {
    return RawValuesInsertable({
      if (sessionId != null) 'session_id': sessionId,
      if (step != null) 'step': step,
      if (elapsedMs != null) 'elapsed_ms': elapsedMs,
    });
  }

  SessionProgressCompanion copyWith({
    Value<int>? sessionId,
    Value<int>? step,
    Value<int>? elapsedMs,
  }) {
    return SessionProgressCompanion(
      sessionId: sessionId ?? this.sessionId,
      step: step ?? this.step,
      elapsedMs: elapsedMs ?? this.elapsedMs,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sessionId.present) {
      map['session_id'] = Variable<int>(sessionId.value);
    }
    if (step.present) {
      map['step'] = Variable<int>(step.value);
    }
    if (elapsedMs.present) {
      map['elapsed_ms'] = Variable<int>(elapsedMs.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionProgressCompanion(')
          ..write('sessionId: $sessionId, ')
          ..write('step: $step, ')
          ..write('elapsedMs: $elapsedMs')
          ..write(')'))
        .toString();
  }
}

class $TrialRunsTable extends TrialRuns
    with TableInfo<$TrialRunsTable, TrialRunRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrialRunsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
    clientDefault: () => const Uuid().v4(),
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<int> sessionId = GeneratedColumn<int>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sessions (id)',
    ),
  );
  static const VerificationMeta _partIdMeta = const VerificationMeta('partId');
  @override
  late final GeneratedColumn<int> partId = GeneratedColumn<int>(
    'part_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roundMeta = const VerificationMeta('round');
  @override
  late final GeneratedColumn<int> round = GeneratedColumn<int>(
    'round',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _distanceIdMeta = const VerificationMeta(
    'distanceId',
  );
  @override
  late final GeneratedColumn<int> distanceId = GeneratedColumn<int>(
    'distance_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES trial_distances (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, dynamic>?, String>
  distance = GeneratedColumn<String>(
    'distance',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<Map<String, dynamic>?>($TrialRunsTable.$converterdistancen);
  @override
  late final GeneratedColumnWithTypeConverter<TrialStartMode, String>
  startMode = GeneratedColumn<String>(
    'start_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<TrialStartMode>($TrialRunsTable.$converterstartMode);
  static const VerificationMeta _defaultIntervalMsMeta = const VerificationMeta(
    'defaultIntervalMs',
  );
  @override
  late final GeneratedColumn<int> defaultIntervalMs = GeneratedColumn<int>(
    'default_interval_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> startedAt =
      GeneratedColumn<int>(
        'started_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($TrialRunsTable.$converterstartedAtn);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    uuid,
    sessionId,
    partId,
    round,
    distanceId,
    distance,
    startMode,
    defaultIntervalMs,
    startedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trial_runs';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrialRunRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('part_id')) {
      context.handle(
        _partIdMeta,
        partId.isAcceptableOrUnknown(data['part_id']!, _partIdMeta),
      );
    } else if (isInserting) {
      context.missing(_partIdMeta);
    }
    if (data.containsKey('round')) {
      context.handle(
        _roundMeta,
        round.isAcceptableOrUnknown(data['round']!, _roundMeta),
      );
    } else if (isInserting) {
      context.missing(_roundMeta);
    }
    if (data.containsKey('distance_id')) {
      context.handle(
        _distanceIdMeta,
        distanceId.isAcceptableOrUnknown(data['distance_id']!, _distanceIdMeta),
      );
    }
    if (data.containsKey('default_interval_ms')) {
      context.handle(
        _defaultIntervalMsMeta,
        defaultIntervalMs.isAcceptableOrUnknown(
          data['default_interval_ms']!,
          _defaultIntervalMsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TrialRunRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrialRunRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_id'],
      )!,
      partId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}part_id'],
      )!,
      round: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}round'],
      )!,
      distanceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}distance_id'],
      ),
      distance: $TrialRunsTable.$converterdistancen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}distance'],
        ),
      ),
      startMode: $TrialRunsTable.$converterstartMode.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}start_mode'],
        )!,
      ),
      defaultIntervalMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}default_interval_ms'],
      ),
      startedAt: $TrialRunsTable.$converterstartedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}started_at'],
        ),
      ),
    );
  }

  @override
  $TrialRunsTable createAlias(String alias) {
    return $TrialRunsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Map<String, dynamic>, String, Object?>
  $converterdistance = jsonConverter;
  static JsonTypeConverter2<Map<String, dynamic>?, String?, Object?>
  $converterdistancen = JsonTypeConverter2.asNullable($converterdistance);
  static JsonTypeConverter2<TrialStartMode, String, String>
  $converterstartMode = const EnumNameConverter<TrialStartMode>(
    TrialStartMode.values,
  );
  static TypeConverter<DateTime, int> $converterstartedAt =
      const TimeConverter();
  static TypeConverter<DateTime?, int?> $converterstartedAtn =
      NullAwareTypeConverter.wrap($converterstartedAt);
}

class TrialRunRow extends DataClass implements Insertable<TrialRunRow> {
  final int id;
  final String uuid;
  final int sessionId;
  final int partId;
  final int round;
  final int? distanceId;

  /// A copy of the distance, in JSON.
  final Map<String, dynamic>? distance;
  final TrialStartMode startMode;
  final int? defaultIntervalMs;
  final DateTime? startedAt;
  const TrialRunRow({
    required this.id,
    required this.uuid,
    required this.sessionId,
    required this.partId,
    required this.round,
    this.distanceId,
    this.distance,
    required this.startMode,
    this.defaultIntervalMs,
    this.startedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uuid'] = Variable<String>(uuid);
    map['session_id'] = Variable<int>(sessionId);
    map['part_id'] = Variable<int>(partId);
    map['round'] = Variable<int>(round);
    if (!nullToAbsent || distanceId != null) {
      map['distance_id'] = Variable<int>(distanceId);
    }
    if (!nullToAbsent || distance != null) {
      map['distance'] = Variable<String>(
        $TrialRunsTable.$converterdistancen.toSql(distance),
      );
    }
    {
      map['start_mode'] = Variable<String>(
        $TrialRunsTable.$converterstartMode.toSql(startMode),
      );
    }
    if (!nullToAbsent || defaultIntervalMs != null) {
      map['default_interval_ms'] = Variable<int>(defaultIntervalMs);
    }
    if (!nullToAbsent || startedAt != null) {
      map['started_at'] = Variable<int>(
        $TrialRunsTable.$converterstartedAtn.toSql(startedAt),
      );
    }
    return map;
  }

  TrialRunsCompanion toCompanion(bool nullToAbsent) {
    return TrialRunsCompanion(
      id: Value(id),
      uuid: Value(uuid),
      sessionId: Value(sessionId),
      partId: Value(partId),
      round: Value(round),
      distanceId: distanceId == null && nullToAbsent
          ? const Value.absent()
          : Value(distanceId),
      distance: distance == null && nullToAbsent
          ? const Value.absent()
          : Value(distance),
      startMode: Value(startMode),
      defaultIntervalMs: defaultIntervalMs == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultIntervalMs),
      startedAt: startedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(startedAt),
    );
  }

  factory TrialRunRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrialRunRow(
      id: serializer.fromJson<int>(json['id']),
      uuid: serializer.fromJson<String>(json['uuid']),
      sessionId: serializer.fromJson<int>(json['sessionId']),
      partId: serializer.fromJson<int>(json['partId']),
      round: serializer.fromJson<int>(json['round']),
      distanceId: serializer.fromJson<int?>(json['distanceId']),
      distance: $TrialRunsTable.$converterdistancen.fromJson(
        serializer.fromJson<Object?>(json['distance']),
      ),
      startMode: $TrialRunsTable.$converterstartMode.fromJson(
        serializer.fromJson<String>(json['startMode']),
      ),
      defaultIntervalMs: serializer.fromJson<int?>(json['defaultIntervalMs']),
      startedAt: serializer.fromJson<DateTime?>(json['startedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'uuid': serializer.toJson<String>(uuid),
      'sessionId': serializer.toJson<int>(sessionId),
      'partId': serializer.toJson<int>(partId),
      'round': serializer.toJson<int>(round),
      'distanceId': serializer.toJson<int?>(distanceId),
      'distance': serializer.toJson<Object?>(
        $TrialRunsTable.$converterdistancen.toJson(distance),
      ),
      'startMode': serializer.toJson<String>(
        $TrialRunsTable.$converterstartMode.toJson(startMode),
      ),
      'defaultIntervalMs': serializer.toJson<int?>(defaultIntervalMs),
      'startedAt': serializer.toJson<DateTime?>(startedAt),
    };
  }

  TrialRunRow copyWith({
    int? id,
    String? uuid,
    int? sessionId,
    int? partId,
    int? round,
    Value<int?> distanceId = const Value.absent(),
    Value<Map<String, dynamic>?> distance = const Value.absent(),
    TrialStartMode? startMode,
    Value<int?> defaultIntervalMs = const Value.absent(),
    Value<DateTime?> startedAt = const Value.absent(),
  }) => TrialRunRow(
    id: id ?? this.id,
    uuid: uuid ?? this.uuid,
    sessionId: sessionId ?? this.sessionId,
    partId: partId ?? this.partId,
    round: round ?? this.round,
    distanceId: distanceId.present ? distanceId.value : this.distanceId,
    distance: distance.present ? distance.value : this.distance,
    startMode: startMode ?? this.startMode,
    defaultIntervalMs: defaultIntervalMs.present
        ? defaultIntervalMs.value
        : this.defaultIntervalMs,
    startedAt: startedAt.present ? startedAt.value : this.startedAt,
  );
  TrialRunRow copyWithCompanion(TrialRunsCompanion data) {
    return TrialRunRow(
      id: data.id.present ? data.id.value : this.id,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      partId: data.partId.present ? data.partId.value : this.partId,
      round: data.round.present ? data.round.value : this.round,
      distanceId: data.distanceId.present
          ? data.distanceId.value
          : this.distanceId,
      distance: data.distance.present ? data.distance.value : this.distance,
      startMode: data.startMode.present ? data.startMode.value : this.startMode,
      defaultIntervalMs: data.defaultIntervalMs.present
          ? data.defaultIntervalMs.value
          : this.defaultIntervalMs,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrialRunRow(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('sessionId: $sessionId, ')
          ..write('partId: $partId, ')
          ..write('round: $round, ')
          ..write('distanceId: $distanceId, ')
          ..write('distance: $distance, ')
          ..write('startMode: $startMode, ')
          ..write('defaultIntervalMs: $defaultIntervalMs, ')
          ..write('startedAt: $startedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    uuid,
    sessionId,
    partId,
    round,
    distanceId,
    distance,
    startMode,
    defaultIntervalMs,
    startedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrialRunRow &&
          other.id == this.id &&
          other.uuid == this.uuid &&
          other.sessionId == this.sessionId &&
          other.partId == this.partId &&
          other.round == this.round &&
          other.distanceId == this.distanceId &&
          other.distance == this.distance &&
          other.startMode == this.startMode &&
          other.defaultIntervalMs == this.defaultIntervalMs &&
          other.startedAt == this.startedAt);
}

class TrialRunsCompanion extends UpdateCompanion<TrialRunRow> {
  final Value<int> id;
  final Value<String> uuid;
  final Value<int> sessionId;
  final Value<int> partId;
  final Value<int> round;
  final Value<int?> distanceId;
  final Value<Map<String, dynamic>?> distance;
  final Value<TrialStartMode> startMode;
  final Value<int?> defaultIntervalMs;
  final Value<DateTime?> startedAt;
  const TrialRunsCompanion({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.partId = const Value.absent(),
    this.round = const Value.absent(),
    this.distanceId = const Value.absent(),
    this.distance = const Value.absent(),
    this.startMode = const Value.absent(),
    this.defaultIntervalMs = const Value.absent(),
    this.startedAt = const Value.absent(),
  });
  TrialRunsCompanion.insert({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    required int sessionId,
    required int partId,
    required int round,
    this.distanceId = const Value.absent(),
    this.distance = const Value.absent(),
    required TrialStartMode startMode,
    this.defaultIntervalMs = const Value.absent(),
    this.startedAt = const Value.absent(),
  }) : sessionId = Value(sessionId),
       partId = Value(partId),
       round = Value(round),
       startMode = Value(startMode);
  static Insertable<TrialRunRow> custom({
    Expression<int>? id,
    Expression<String>? uuid,
    Expression<int>? sessionId,
    Expression<int>? partId,
    Expression<int>? round,
    Expression<int>? distanceId,
    Expression<String>? distance,
    Expression<String>? startMode,
    Expression<int>? defaultIntervalMs,
    Expression<int>? startedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uuid != null) 'uuid': uuid,
      if (sessionId != null) 'session_id': sessionId,
      if (partId != null) 'part_id': partId,
      if (round != null) 'round': round,
      if (distanceId != null) 'distance_id': distanceId,
      if (distance != null) 'distance': distance,
      if (startMode != null) 'start_mode': startMode,
      if (defaultIntervalMs != null) 'default_interval_ms': defaultIntervalMs,
      if (startedAt != null) 'started_at': startedAt,
    });
  }

  TrialRunsCompanion copyWith({
    Value<int>? id,
    Value<String>? uuid,
    Value<int>? sessionId,
    Value<int>? partId,
    Value<int>? round,
    Value<int?>? distanceId,
    Value<Map<String, dynamic>?>? distance,
    Value<TrialStartMode>? startMode,
    Value<int?>? defaultIntervalMs,
    Value<DateTime?>? startedAt,
  }) {
    return TrialRunsCompanion(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      sessionId: sessionId ?? this.sessionId,
      partId: partId ?? this.partId,
      round: round ?? this.round,
      distanceId: distanceId ?? this.distanceId,
      distance: distance ?? this.distance,
      startMode: startMode ?? this.startMode,
      defaultIntervalMs: defaultIntervalMs ?? this.defaultIntervalMs,
      startedAt: startedAt ?? this.startedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<int>(sessionId.value);
    }
    if (partId.present) {
      map['part_id'] = Variable<int>(partId.value);
    }
    if (round.present) {
      map['round'] = Variable<int>(round.value);
    }
    if (distanceId.present) {
      map['distance_id'] = Variable<int>(distanceId.value);
    }
    if (distance.present) {
      map['distance'] = Variable<String>(
        $TrialRunsTable.$converterdistancen.toSql(distance.value),
      );
    }
    if (startMode.present) {
      map['start_mode'] = Variable<String>(
        $TrialRunsTable.$converterstartMode.toSql(startMode.value),
      );
    }
    if (defaultIntervalMs.present) {
      map['default_interval_ms'] = Variable<int>(defaultIntervalMs.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<int>(
        $TrialRunsTable.$converterstartedAtn.toSql(startedAt.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrialRunsCompanion(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('sessionId: $sessionId, ')
          ..write('partId: $partId, ')
          ..write('round: $round, ')
          ..write('distanceId: $distanceId, ')
          ..write('distance: $distance, ')
          ..write('startMode: $startMode, ')
          ..write('defaultIntervalMs: $defaultIntervalMs, ')
          ..write('startedAt: $startedAt')
          ..write(')'))
        .toString();
  }
}

class $TrialEntriesTable extends TrialEntries
    with TableInfo<$TrialEntriesTable, TrialEntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrialEntriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
    clientDefault: () => const Uuid().v4(),
  );
  static const VerificationMeta _runIdMeta = const VerificationMeta('runId');
  @override
  late final GeneratedColumn<int> runId = GeneratedColumn<int>(
    'run_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES trial_runs (id)',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gapMsMeta = const VerificationMeta('gapMs');
  @override
  late final GeneratedColumn<int> gapMs = GeneratedColumn<int>(
    'gap_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _offsetMsMeta = const VerificationMeta(
    'offsetMs',
  );
  @override
  late final GeneratedColumn<int> offsetMs = GeneratedColumn<int>(
    'offset_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _finishMsMeta = const VerificationMeta(
    'finishMs',
  );
  @override
  late final GeneratedColumn<int> finishMs = GeneratedColumn<int>(
    'finish_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<TrialEntryStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<TrialEntryStatus>($TrialEntriesTable.$converterstatus);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    uuid,
    runId,
    position,
    gapMs,
    offsetMs,
    finishMs,
    status,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trial_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrialEntryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    }
    if (data.containsKey('run_id')) {
      context.handle(
        _runIdMeta,
        runId.isAcceptableOrUnknown(data['run_id']!, _runIdMeta),
      );
    } else if (isInserting) {
      context.missing(_runIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('gap_ms')) {
      context.handle(
        _gapMsMeta,
        gapMs.isAcceptableOrUnknown(data['gap_ms']!, _gapMsMeta),
      );
    }
    if (data.containsKey('offset_ms')) {
      context.handle(
        _offsetMsMeta,
        offsetMs.isAcceptableOrUnknown(data['offset_ms']!, _offsetMsMeta),
      );
    } else if (isInserting) {
      context.missing(_offsetMsMeta);
    }
    if (data.containsKey('finish_ms')) {
      context.handle(
        _finishMsMeta,
        finishMs.isAcceptableOrUnknown(data['finish_ms']!, _finishMsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TrialEntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrialEntryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      runId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}run_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      gapMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}gap_ms'],
      ),
      offsetMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}offset_ms'],
      )!,
      finishMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}finish_ms'],
      ),
      status: $TrialEntriesTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
    );
  }

  @override
  $TrialEntriesTable createAlias(String alias) {
    return $TrialEntriesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TrialEntryStatus, String, String> $converterstatus =
      const EnumNameConverter<TrialEntryStatus>(TrialEntryStatus.values);
}

class TrialEntryRow extends DataClass implements Insertable<TrialEntryRow> {
  final int id;
  final String uuid;
  final int runId;
  final int position;
  final int? gapMs;
  final int offsetMs;
  final int? finishMs;
  final TrialEntryStatus status;
  const TrialEntryRow({
    required this.id,
    required this.uuid,
    required this.runId,
    required this.position,
    this.gapMs,
    required this.offsetMs,
    this.finishMs,
    required this.status,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uuid'] = Variable<String>(uuid);
    map['run_id'] = Variable<int>(runId);
    map['position'] = Variable<int>(position);
    if (!nullToAbsent || gapMs != null) {
      map['gap_ms'] = Variable<int>(gapMs);
    }
    map['offset_ms'] = Variable<int>(offsetMs);
    if (!nullToAbsent || finishMs != null) {
      map['finish_ms'] = Variable<int>(finishMs);
    }
    {
      map['status'] = Variable<String>(
        $TrialEntriesTable.$converterstatus.toSql(status),
      );
    }
    return map;
  }

  TrialEntriesCompanion toCompanion(bool nullToAbsent) {
    return TrialEntriesCompanion(
      id: Value(id),
      uuid: Value(uuid),
      runId: Value(runId),
      position: Value(position),
      gapMs: gapMs == null && nullToAbsent
          ? const Value.absent()
          : Value(gapMs),
      offsetMs: Value(offsetMs),
      finishMs: finishMs == null && nullToAbsent
          ? const Value.absent()
          : Value(finishMs),
      status: Value(status),
    );
  }

  factory TrialEntryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrialEntryRow(
      id: serializer.fromJson<int>(json['id']),
      uuid: serializer.fromJson<String>(json['uuid']),
      runId: serializer.fromJson<int>(json['runId']),
      position: serializer.fromJson<int>(json['position']),
      gapMs: serializer.fromJson<int?>(json['gapMs']),
      offsetMs: serializer.fromJson<int>(json['offsetMs']),
      finishMs: serializer.fromJson<int?>(json['finishMs']),
      status: $TrialEntriesTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'uuid': serializer.toJson<String>(uuid),
      'runId': serializer.toJson<int>(runId),
      'position': serializer.toJson<int>(position),
      'gapMs': serializer.toJson<int?>(gapMs),
      'offsetMs': serializer.toJson<int>(offsetMs),
      'finishMs': serializer.toJson<int?>(finishMs),
      'status': serializer.toJson<String>(
        $TrialEntriesTable.$converterstatus.toJson(status),
      ),
    };
  }

  TrialEntryRow copyWith({
    int? id,
    String? uuid,
    int? runId,
    int? position,
    Value<int?> gapMs = const Value.absent(),
    int? offsetMs,
    Value<int?> finishMs = const Value.absent(),
    TrialEntryStatus? status,
  }) => TrialEntryRow(
    id: id ?? this.id,
    uuid: uuid ?? this.uuid,
    runId: runId ?? this.runId,
    position: position ?? this.position,
    gapMs: gapMs.present ? gapMs.value : this.gapMs,
    offsetMs: offsetMs ?? this.offsetMs,
    finishMs: finishMs.present ? finishMs.value : this.finishMs,
    status: status ?? this.status,
  );
  TrialEntryRow copyWithCompanion(TrialEntriesCompanion data) {
    return TrialEntryRow(
      id: data.id.present ? data.id.value : this.id,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      runId: data.runId.present ? data.runId.value : this.runId,
      position: data.position.present ? data.position.value : this.position,
      gapMs: data.gapMs.present ? data.gapMs.value : this.gapMs,
      offsetMs: data.offsetMs.present ? data.offsetMs.value : this.offsetMs,
      finishMs: data.finishMs.present ? data.finishMs.value : this.finishMs,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrialEntryRow(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('runId: $runId, ')
          ..write('position: $position, ')
          ..write('gapMs: $gapMs, ')
          ..write('offsetMs: $offsetMs, ')
          ..write('finishMs: $finishMs, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, uuid, runId, position, gapMs, offsetMs, finishMs, status);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrialEntryRow &&
          other.id == this.id &&
          other.uuid == this.uuid &&
          other.runId == this.runId &&
          other.position == this.position &&
          other.gapMs == this.gapMs &&
          other.offsetMs == this.offsetMs &&
          other.finishMs == this.finishMs &&
          other.status == this.status);
}

class TrialEntriesCompanion extends UpdateCompanion<TrialEntryRow> {
  final Value<int> id;
  final Value<String> uuid;
  final Value<int> runId;
  final Value<int> position;
  final Value<int?> gapMs;
  final Value<int> offsetMs;
  final Value<int?> finishMs;
  final Value<TrialEntryStatus> status;
  const TrialEntriesCompanion({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.runId = const Value.absent(),
    this.position = const Value.absent(),
    this.gapMs = const Value.absent(),
    this.offsetMs = const Value.absent(),
    this.finishMs = const Value.absent(),
    this.status = const Value.absent(),
  });
  TrialEntriesCompanion.insert({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    required int runId,
    required int position,
    this.gapMs = const Value.absent(),
    required int offsetMs,
    this.finishMs = const Value.absent(),
    required TrialEntryStatus status,
  }) : runId = Value(runId),
       position = Value(position),
       offsetMs = Value(offsetMs),
       status = Value(status);
  static Insertable<TrialEntryRow> custom({
    Expression<int>? id,
    Expression<String>? uuid,
    Expression<int>? runId,
    Expression<int>? position,
    Expression<int>? gapMs,
    Expression<int>? offsetMs,
    Expression<int>? finishMs,
    Expression<String>? status,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uuid != null) 'uuid': uuid,
      if (runId != null) 'run_id': runId,
      if (position != null) 'position': position,
      if (gapMs != null) 'gap_ms': gapMs,
      if (offsetMs != null) 'offset_ms': offsetMs,
      if (finishMs != null) 'finish_ms': finishMs,
      if (status != null) 'status': status,
    });
  }

  TrialEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? uuid,
    Value<int>? runId,
    Value<int>? position,
    Value<int?>? gapMs,
    Value<int>? offsetMs,
    Value<int?>? finishMs,
    Value<TrialEntryStatus>? status,
  }) {
    return TrialEntriesCompanion(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      runId: runId ?? this.runId,
      position: position ?? this.position,
      gapMs: gapMs ?? this.gapMs,
      offsetMs: offsetMs ?? this.offsetMs,
      finishMs: finishMs ?? this.finishMs,
      status: status ?? this.status,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (runId.present) {
      map['run_id'] = Variable<int>(runId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (gapMs.present) {
      map['gap_ms'] = Variable<int>(gapMs.value);
    }
    if (offsetMs.present) {
      map['offset_ms'] = Variable<int>(offsetMs.value);
    }
    if (finishMs.present) {
      map['finish_ms'] = Variable<int>(finishMs.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $TrialEntriesTable.$converterstatus.toSql(status.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrialEntriesCompanion(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('runId: $runId, ')
          ..write('position: $position, ')
          ..write('gapMs: $gapMs, ')
          ..write('offsetMs: $offsetMs, ')
          ..write('finishMs: $finishMs, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }
}

class $TrialEntryAthletesTable extends TrialEntryAthletes
    with TableInfo<$TrialEntryAthletesTable, TrialEntryAthlete> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrialEntryAthletesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _entryIdMeta = const VerificationMeta(
    'entryId',
  );
  @override
  late final GeneratedColumn<int> entryId = GeneratedColumn<int>(
    'entry_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES trial_entries (id)',
    ),
  );
  static const VerificationMeta _athleteIdMeta = const VerificationMeta(
    'athleteId',
  );
  @override
  late final GeneratedColumn<int> athleteId = GeneratedColumn<int>(
    'athlete_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES athletes (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [entryId, athleteId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trial_entry_athletes';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrialEntryAthlete> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('entry_id')) {
      context.handle(
        _entryIdMeta,
        entryId.isAcceptableOrUnknown(data['entry_id']!, _entryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entryIdMeta);
    }
    if (data.containsKey('athlete_id')) {
      context.handle(
        _athleteIdMeta,
        athleteId.isAcceptableOrUnknown(data['athlete_id']!, _athleteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_athleteIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {entryId, athleteId};
  @override
  TrialEntryAthlete map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrialEntryAthlete(
      entryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}entry_id'],
      )!,
      athleteId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}athlete_id'],
      )!,
    );
  }

  @override
  $TrialEntryAthletesTable createAlias(String alias) {
    return $TrialEntryAthletesTable(attachedDatabase, alias);
  }
}

class TrialEntryAthlete extends DataClass
    implements Insertable<TrialEntryAthlete> {
  final int entryId;
  final int athleteId;
  const TrialEntryAthlete({required this.entryId, required this.athleteId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['entry_id'] = Variable<int>(entryId);
    map['athlete_id'] = Variable<int>(athleteId);
    return map;
  }

  TrialEntryAthletesCompanion toCompanion(bool nullToAbsent) {
    return TrialEntryAthletesCompanion(
      entryId: Value(entryId),
      athleteId: Value(athleteId),
    );
  }

  factory TrialEntryAthlete.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrialEntryAthlete(
      entryId: serializer.fromJson<int>(json['entryId']),
      athleteId: serializer.fromJson<int>(json['athleteId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'entryId': serializer.toJson<int>(entryId),
      'athleteId': serializer.toJson<int>(athleteId),
    };
  }

  TrialEntryAthlete copyWith({int? entryId, int? athleteId}) =>
      TrialEntryAthlete(
        entryId: entryId ?? this.entryId,
        athleteId: athleteId ?? this.athleteId,
      );
  TrialEntryAthlete copyWithCompanion(TrialEntryAthletesCompanion data) {
    return TrialEntryAthlete(
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
      athleteId: data.athleteId.present ? data.athleteId.value : this.athleteId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrialEntryAthlete(')
          ..write('entryId: $entryId, ')
          ..write('athleteId: $athleteId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(entryId, athleteId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrialEntryAthlete &&
          other.entryId == this.entryId &&
          other.athleteId == this.athleteId);
}

class TrialEntryAthletesCompanion extends UpdateCompanion<TrialEntryAthlete> {
  final Value<int> entryId;
  final Value<int> athleteId;
  final Value<int> rowid;
  const TrialEntryAthletesCompanion({
    this.entryId = const Value.absent(),
    this.athleteId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrialEntryAthletesCompanion.insert({
    required int entryId,
    required int athleteId,
    this.rowid = const Value.absent(),
  }) : entryId = Value(entryId),
       athleteId = Value(athleteId);
  static Insertable<TrialEntryAthlete> custom({
    Expression<int>? entryId,
    Expression<int>? athleteId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (entryId != null) 'entry_id': entryId,
      if (athleteId != null) 'athlete_id': athleteId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrialEntryAthletesCompanion copyWith({
    Value<int>? entryId,
    Value<int>? athleteId,
    Value<int>? rowid,
  }) {
    return TrialEntryAthletesCompanion(
      entryId: entryId ?? this.entryId,
      athleteId: athleteId ?? this.athleteId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (entryId.present) {
      map['entry_id'] = Variable<int>(entryId.value);
    }
    if (athleteId.present) {
      map['athlete_id'] = Variable<int>(athleteId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrialEntryAthletesCompanion(')
          ..write('entryId: $entryId, ')
          ..write('athleteId: $athleteId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ConnectionsTable extends Connections
    with TableInfo<$ConnectionsTable, ConnectionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConnectionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _serverMeta = const VerificationMeta('server');
  @override
  late final GeneratedColumn<String> server = GeneratedColumn<String>(
    'server',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, dynamic>, String>
  user = GeneratedColumn<String>(
    'user',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<Map<String, dynamic>>($ConnectionsTable.$converteruser);
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [id, server, user, rev];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'connections';
  @override
  VerificationContext validateIntegrity(
    Insertable<ConnectionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('server')) {
      context.handle(
        _serverMeta,
        server.isAcceptableOrUnknown(data['server']!, _serverMeta),
      );
    } else if (isInserting) {
      context.missing(_serverMeta);
    }
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ConnectionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConnectionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      server: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server'],
      )!,
      user: $ConnectionsTable.$converteruser.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}user'],
        )!,
      ),
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
    );
  }

  @override
  $ConnectionsTable createAlias(String alias) {
    return $ConnectionsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Map<String, dynamic>, String, Object?>
  $converteruser = jsonConverter;
}

class ConnectionRow extends DataClass implements Insertable<ConnectionRow> {
  final int id;
  final String server;

  /// The account the server gave at the login, in JSON.
  final Map<String, dynamic> user;

  /// The last revision downloaded.
  final int rev;
  const ConnectionRow({
    required this.id,
    required this.server,
    required this.user,
    required this.rev,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['server'] = Variable<String>(server);
    {
      map['user'] = Variable<String>(
        $ConnectionsTable.$converteruser.toSql(user),
      );
    }
    map['rev'] = Variable<int>(rev);
    return map;
  }

  ConnectionsCompanion toCompanion(bool nullToAbsent) {
    return ConnectionsCompanion(
      id: Value(id),
      server: Value(server),
      user: Value(user),
      rev: Value(rev),
    );
  }

  factory ConnectionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConnectionRow(
      id: serializer.fromJson<int>(json['id']),
      server: serializer.fromJson<String>(json['server']),
      user: $ConnectionsTable.$converteruser.fromJson(
        serializer.fromJson<Object?>(json['user']),
      ),
      rev: serializer.fromJson<int>(json['rev']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'server': serializer.toJson<String>(server),
      'user': serializer.toJson<Object?>(
        $ConnectionsTable.$converteruser.toJson(user),
      ),
      'rev': serializer.toJson<int>(rev),
    };
  }

  ConnectionRow copyWith({
    int? id,
    String? server,
    Map<String, dynamic>? user,
    int? rev,
  }) => ConnectionRow(
    id: id ?? this.id,
    server: server ?? this.server,
    user: user ?? this.user,
    rev: rev ?? this.rev,
  );
  ConnectionRow copyWithCompanion(ConnectionsCompanion data) {
    return ConnectionRow(
      id: data.id.present ? data.id.value : this.id,
      server: data.server.present ? data.server.value : this.server,
      user: data.user.present ? data.user.value : this.user,
      rev: data.rev.present ? data.rev.value : this.rev,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConnectionRow(')
          ..write('id: $id, ')
          ..write('server: $server, ')
          ..write('user: $user, ')
          ..write('rev: $rev')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, server, user, rev);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConnectionRow &&
          other.id == this.id &&
          other.server == this.server &&
          other.user == this.user &&
          other.rev == this.rev);
}

class ConnectionsCompanion extends UpdateCompanion<ConnectionRow> {
  final Value<int> id;
  final Value<String> server;
  final Value<Map<String, dynamic>> user;
  final Value<int> rev;
  const ConnectionsCompanion({
    this.id = const Value.absent(),
    this.server = const Value.absent(),
    this.user = const Value.absent(),
    this.rev = const Value.absent(),
  });
  ConnectionsCompanion.insert({
    this.id = const Value.absent(),
    required String server,
    required Map<String, dynamic> user,
    this.rev = const Value.absent(),
  }) : server = Value(server),
       user = Value(user);
  static Insertable<ConnectionRow> custom({
    Expression<int>? id,
    Expression<String>? server,
    Expression<String>? user,
    Expression<int>? rev,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (server != null) 'server': server,
      if (user != null) 'user': user,
      if (rev != null) 'rev': rev,
    });
  }

  ConnectionsCompanion copyWith({
    Value<int>? id,
    Value<String>? server,
    Value<Map<String, dynamic>>? user,
    Value<int>? rev,
  }) {
    return ConnectionsCompanion(
      id: id ?? this.id,
      server: server ?? this.server,
      user: user ?? this.user,
      rev: rev ?? this.rev,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (server.present) {
      map['server'] = Variable<String>(server.value);
    }
    if (user.present) {
      map['user'] = Variable<String>(
        $ConnectionsTable.$converteruser.toSql(user.value),
      );
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConnectionsCompanion(')
          ..write('id: $id, ')
          ..write('server: $server, ')
          ..write('user: $user, ')
          ..write('rev: $rev')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  late final $AthletesTable athletes = $AthletesTable(this);
  late final $CoachesTable coaches = $CoachesTable(this);
  late final $TrialDistancesTable trialDistances = $TrialDistancesTable(this);
  late final $WorkoutsTable workouts = $WorkoutsTable(this);
  late final $SessionsTable sessions = $SessionsTable(this);
  late final $SessionAthletesTable sessionAthletes = $SessionAthletesTable(
    this,
  );
  late final $SessionCoachesTable sessionCoaches = $SessionCoachesTable(this);
  late final $SessionProgressTable sessionProgress = $SessionProgressTable(
    this,
  );
  late final $TrialRunsTable trialRuns = $TrialRunsTable(this);
  late final $TrialEntriesTable trialEntries = $TrialEntriesTable(this);
  late final $TrialEntryAthletesTable trialEntryAthletes =
      $TrialEntryAthletesTable(this);
  late final $ConnectionsTable connections = $ConnectionsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    athletes,
    coaches,
    trialDistances,
    workouts,
    sessions,
    sessionAthletes,
    sessionCoaches,
    sessionProgress,
    trialRuns,
    trialEntries,
    trialEntryAthletes,
    connections,
  ];
}
