// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, Category> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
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
    sortOrder,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<Category> instance, {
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
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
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
  Category map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Category(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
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
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }
}

class Category extends DataClass implements Insertable<Category> {
  final String id;
  final String name;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Category({
    required this.id,
    required this.name,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      id: Value(id),
      name: Value(name),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Category.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Category(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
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
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Category copyWith({
    String? id,
    String? name,
    int? sortOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Category(
    id: id ?? this.id,
    name: name ?? this.name,
    sortOrder: sortOrder ?? this.sortOrder,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Category copyWithCompanion(CategoriesCompanion data) {
    return Category(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Category(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, sortOrder, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Category &&
          other.id == this.id &&
          other.name == this.name &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CategoriesCompanion extends UpdateCompanion<Category> {
  final Value<String> id;
  final Value<String> name;
  final Value<int> sortOrder;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriesCompanion.insert({
    required String id,
    required String name,
    this.sortOrder = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Category> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? sortOrder,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<int>? sortOrder,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return CategoriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      sortOrder: sortOrder ?? this.sortOrder,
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
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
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
    return (StringBuffer('CategoriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StorageLocationsTable extends StorageLocations
    with TableInfo<$StorageLocationsTable, StorageLocation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StorageLocationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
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
  static const VerificationMeta _zoneMeta = const VerificationMeta('zone');
  @override
  late final GeneratedColumn<String> zone = GeneratedColumn<String>(
    'zone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    code,
    name,
    zone,
    sortOrder,
    isActive,
    createdAt,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'storage_locations';
  @override
  VerificationContext validateIntegrity(
    Insertable<StorageLocation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('zone')) {
      context.handle(
        _zoneMeta,
        zone.isAcceptableOrUnknown(data['zone']!, _zoneMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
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
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StorageLocation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StorageLocation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      zone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}zone'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $StorageLocationsTable createAlias(String alias) {
    return $StorageLocationsTable(attachedDatabase, alias);
  }
}

class StorageLocation extends DataClass implements Insertable<StorageLocation> {
  final String id;
  final String code;
  final String name;
  final String? zone;
  final int sortOrder;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String syncStatus;
  const StorageLocation({
    required this.id,
    required this.code,
    required this.name,
    this.zone,
    required this.sortOrder,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['code'] = Variable<String>(code);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || zone != null) {
      map['zone'] = Variable<String>(zone);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    map['is_active'] = Variable<bool>(isActive);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  StorageLocationsCompanion toCompanion(bool nullToAbsent) {
    return StorageLocationsCompanion(
      id: Value(id),
      code: Value(code),
      name: Value(name),
      zone: zone == null && nullToAbsent ? const Value.absent() : Value(zone),
      sortOrder: Value(sortOrder),
      isActive: Value(isActive),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory StorageLocation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StorageLocation(
      id: serializer.fromJson<String>(json['id']),
      code: serializer.fromJson<String>(json['code']),
      name: serializer.fromJson<String>(json['name']),
      zone: serializer.fromJson<String?>(json['zone']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'code': serializer.toJson<String>(code),
      'name': serializer.toJson<String>(name),
      'zone': serializer.toJson<String?>(zone),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'isActive': serializer.toJson<bool>(isActive),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  StorageLocation copyWith({
    String? id,
    String? code,
    String? name,
    Value<String?> zone = const Value.absent(),
    int? sortOrder,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? syncStatus,
  }) => StorageLocation(
    id: id ?? this.id,
    code: code ?? this.code,
    name: name ?? this.name,
    zone: zone.present ? zone.value : this.zone,
    sortOrder: sortOrder ?? this.sortOrder,
    isActive: isActive ?? this.isActive,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  StorageLocation copyWithCompanion(StorageLocationsCompanion data) {
    return StorageLocation(
      id: data.id.present ? data.id.value : this.id,
      code: data.code.present ? data.code.value : this.code,
      name: data.name.present ? data.name.value : this.name,
      zone: data.zone.present ? data.zone.value : this.zone,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StorageLocation(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('zone: $zone, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    code,
    name,
    zone,
    sortOrder,
    isActive,
    createdAt,
    updatedAt,
    syncStatus,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StorageLocation &&
          other.id == this.id &&
          other.code == this.code &&
          other.name == this.name &&
          other.zone == this.zone &&
          other.sortOrder == this.sortOrder &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class StorageLocationsCompanion extends UpdateCompanion<StorageLocation> {
  final Value<String> id;
  final Value<String> code;
  final Value<String> name;
  final Value<String?> zone;
  final Value<int> sortOrder;
  final Value<bool> isActive;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const StorageLocationsCompanion({
    this.id = const Value.absent(),
    this.code = const Value.absent(),
    this.name = const Value.absent(),
    this.zone = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StorageLocationsCompanion.insert({
    required String id,
    required String code,
    required String name,
    this.zone = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isActive = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       code = Value(code),
       name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<StorageLocation> custom({
    Expression<String>? id,
    Expression<String>? code,
    Expression<String>? name,
    Expression<String>? zone,
    Expression<int>? sortOrder,
    Expression<bool>? isActive,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (code != null) 'code': code,
      if (name != null) 'name': name,
      if (zone != null) 'zone': zone,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StorageLocationsCompanion copyWith({
    Value<String>? id,
    Value<String>? code,
    Value<String>? name,
    Value<String?>? zone,
    Value<int>? sortOrder,
    Value<bool>? isActive,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return StorageLocationsCompanion(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      zone: zone ?? this.zone,
      sortOrder: sortOrder ?? this.sortOrder,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (zone.present) {
      map['zone'] = Variable<String>(zone.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StorageLocationsCompanion(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('zone: $zone, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProductsTable extends Products with TableInfo<$ProductsTable, Product> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _barcodeMeta = const VerificationMeta(
    'barcode',
  );
  @override
  late final GeneratedColumn<String> barcode = GeneratedColumn<String>(
    'barcode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _skuMeta = const VerificationMeta('sku');
  @override
  late final GeneratedColumn<String> sku = GeneratedColumn<String>(
    'sku',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categories (id)',
    ),
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('ชิ้น'),
  );
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  @override
  late final GeneratedColumn<double> price = GeneratedColumn<double>(
    'price',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _costMeta = const VerificationMeta('cost');
  @override
  late final GeneratedColumn<double> cost = GeneratedColumn<double>(
    'cost',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stockMeta = const VerificationMeta('stock');
  @override
  late final GeneratedColumn<int> stock = GeneratedColumn<int>(
    'stock',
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
  static const VerificationMeta _isQuickKeyMeta = const VerificationMeta(
    'isQuickKey',
  );
  @override
  late final GeneratedColumn<bool> isQuickKey = GeneratedColumn<bool>(
    'is_quick_key',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_quick_key" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isVatableMeta = const VerificationMeta(
    'isVatable',
  );
  @override
  late final GeneratedColumn<bool> isVatable = GeneratedColumn<bool>(
    'is_vatable',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_vatable" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _earnsPointsMeta = const VerificationMeta(
    'earnsPoints',
  );
  @override
  late final GeneratedColumn<bool> earnsPoints = GeneratedColumn<bool>(
    'earns_points',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("earns_points" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _tracksExpiryMeta = const VerificationMeta(
    'tracksExpiry',
  );
  @override
  late final GeneratedColumn<bool> tracksExpiry = GeneratedColumn<bool>(
    'tracks_expiry',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("tracks_expiry" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _expiryAlertDaysMeta = const VerificationMeta(
    'expiryAlertDays',
  );
  @override
  late final GeneratedColumn<int> expiryAlertDays = GeneratedColumn<int>(
    'expiry_alert_days',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _defaultShelfLifeDaysMeta =
      const VerificationMeta('defaultShelfLifeDays');
  @override
  late final GeneratedColumn<int> defaultShelfLifeDays = GeneratedColumn<int>(
    'default_shelf_life_days',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _primaryLocationIdMeta = const VerificationMeta(
    'primaryLocationId',
  );
  @override
  late final GeneratedColumn<String> primaryLocationId =
      GeneratedColumn<String>(
        'primary_location_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES storage_locations (id)',
        ),
      );
  static const VerificationMeta _imageLocalPathMeta = const VerificationMeta(
    'imageLocalPath',
  );
  @override
  late final GeneratedColumn<String> imageLocalPath = GeneratedColumn<String>(
    'image_local_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imageStoragePathMeta = const VerificationMeta(
    'imageStoragePath',
  );
  @override
  late final GeneratedColumn<String> imageStoragePath = GeneratedColumn<String>(
    'image_storage_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imageUrlMeta = const VerificationMeta(
    'imageUrl',
  );
  @override
  late final GeneratedColumn<String> imageUrl = GeneratedColumn<String>(
    'image_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imageUpdatedAtMeta = const VerificationMeta(
    'imageUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> imageUpdatedAt =
      GeneratedColumn<DateTime>(
        'image_updated_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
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
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    barcode,
    sku,
    name,
    categoryId,
    unit,
    price,
    cost,
    stock,
    isActive,
    isQuickKey,
    isVatable,
    earnsPoints,
    tracksExpiry,
    expiryAlertDays,
    defaultShelfLifeDays,
    primaryLocationId,
    imageLocalPath,
    imageStoragePath,
    imageUrl,
    imageUpdatedAt,
    createdAt,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'products';
  @override
  VerificationContext validateIntegrity(
    Insertable<Product> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('barcode')) {
      context.handle(
        _barcodeMeta,
        barcode.isAcceptableOrUnknown(data['barcode']!, _barcodeMeta),
      );
    }
    if (data.containsKey('sku')) {
      context.handle(
        _skuMeta,
        sku.isAcceptableOrUnknown(data['sku']!, _skuMeta),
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
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    }
    if (data.containsKey('price')) {
      context.handle(
        _priceMeta,
        price.isAcceptableOrUnknown(data['price']!, _priceMeta),
      );
    } else if (isInserting) {
      context.missing(_priceMeta);
    }
    if (data.containsKey('cost')) {
      context.handle(
        _costMeta,
        cost.isAcceptableOrUnknown(data['cost']!, _costMeta),
      );
    }
    if (data.containsKey('stock')) {
      context.handle(
        _stockMeta,
        stock.isAcceptableOrUnknown(data['stock']!, _stockMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('is_quick_key')) {
      context.handle(
        _isQuickKeyMeta,
        isQuickKey.isAcceptableOrUnknown(
          data['is_quick_key']!,
          _isQuickKeyMeta,
        ),
      );
    }
    if (data.containsKey('is_vatable')) {
      context.handle(
        _isVatableMeta,
        isVatable.isAcceptableOrUnknown(data['is_vatable']!, _isVatableMeta),
      );
    }
    if (data.containsKey('earns_points')) {
      context.handle(
        _earnsPointsMeta,
        earnsPoints.isAcceptableOrUnknown(
          data['earns_points']!,
          _earnsPointsMeta,
        ),
      );
    }
    if (data.containsKey('tracks_expiry')) {
      context.handle(
        _tracksExpiryMeta,
        tracksExpiry.isAcceptableOrUnknown(
          data['tracks_expiry']!,
          _tracksExpiryMeta,
        ),
      );
    }
    if (data.containsKey('expiry_alert_days')) {
      context.handle(
        _expiryAlertDaysMeta,
        expiryAlertDays.isAcceptableOrUnknown(
          data['expiry_alert_days']!,
          _expiryAlertDaysMeta,
        ),
      );
    }
    if (data.containsKey('default_shelf_life_days')) {
      context.handle(
        _defaultShelfLifeDaysMeta,
        defaultShelfLifeDays.isAcceptableOrUnknown(
          data['default_shelf_life_days']!,
          _defaultShelfLifeDaysMeta,
        ),
      );
    }
    if (data.containsKey('primary_location_id')) {
      context.handle(
        _primaryLocationIdMeta,
        primaryLocationId.isAcceptableOrUnknown(
          data['primary_location_id']!,
          _primaryLocationIdMeta,
        ),
      );
    }
    if (data.containsKey('image_local_path')) {
      context.handle(
        _imageLocalPathMeta,
        imageLocalPath.isAcceptableOrUnknown(
          data['image_local_path']!,
          _imageLocalPathMeta,
        ),
      );
    }
    if (data.containsKey('image_storage_path')) {
      context.handle(
        _imageStoragePathMeta,
        imageStoragePath.isAcceptableOrUnknown(
          data['image_storage_path']!,
          _imageStoragePathMeta,
        ),
      );
    }
    if (data.containsKey('image_url')) {
      context.handle(
        _imageUrlMeta,
        imageUrl.isAcceptableOrUnknown(data['image_url']!, _imageUrlMeta),
      );
    }
    if (data.containsKey('image_updated_at')) {
      context.handle(
        _imageUpdatedAtMeta,
        imageUpdatedAt.isAcceptableOrUnknown(
          data['image_updated_at']!,
          _imageUpdatedAtMeta,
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Product map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Product(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      barcode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}barcode'],
      ),
      sku: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sku'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      ),
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      price: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}price'],
      )!,
      cost: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cost'],
      ),
      stock: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stock'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      isQuickKey: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_quick_key'],
      )!,
      isVatable: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_vatable'],
      )!,
      earnsPoints: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}earns_points'],
      )!,
      tracksExpiry: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}tracks_expiry'],
      )!,
      expiryAlertDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expiry_alert_days'],
      ),
      defaultShelfLifeDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}default_shelf_life_days'],
      ),
      primaryLocationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}primary_location_id'],
      ),
      imageLocalPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_local_path'],
      ),
      imageStoragePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_storage_path'],
      ),
      imageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_url'],
      ),
      imageUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}image_updated_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $ProductsTable createAlias(String alias) {
    return $ProductsTable(attachedDatabase, alias);
  }
}

class Product extends DataClass implements Insertable<Product> {
  final String id;
  final String? barcode;
  final String? sku;
  final String name;
  final String? categoryId;
  final String unit;
  final double price;
  final double? cost;
  final int stock;
  final bool isActive;
  final bool isQuickKey;
  final bool isVatable;
  final bool earnsPoints;
  final bool tracksExpiry;
  final int? expiryAlertDays;
  final int? defaultShelfLifeDays;
  final String? primaryLocationId;
  final String? imageLocalPath;
  final String? imageStoragePath;
  final String? imageUrl;
  final DateTime? imageUpdatedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String syncStatus;
  const Product({
    required this.id,
    this.barcode,
    this.sku,
    required this.name,
    this.categoryId,
    required this.unit,
    required this.price,
    this.cost,
    required this.stock,
    required this.isActive,
    required this.isQuickKey,
    required this.isVatable,
    required this.earnsPoints,
    required this.tracksExpiry,
    this.expiryAlertDays,
    this.defaultShelfLifeDays,
    this.primaryLocationId,
    this.imageLocalPath,
    this.imageStoragePath,
    this.imageUrl,
    this.imageUpdatedAt,
    required this.createdAt,
    required this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || barcode != null) {
      map['barcode'] = Variable<String>(barcode);
    }
    if (!nullToAbsent || sku != null) {
      map['sku'] = Variable<String>(sku);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    map['unit'] = Variable<String>(unit);
    map['price'] = Variable<double>(price);
    if (!nullToAbsent || cost != null) {
      map['cost'] = Variable<double>(cost);
    }
    map['stock'] = Variable<int>(stock);
    map['is_active'] = Variable<bool>(isActive);
    map['is_quick_key'] = Variable<bool>(isQuickKey);
    map['is_vatable'] = Variable<bool>(isVatable);
    map['earns_points'] = Variable<bool>(earnsPoints);
    map['tracks_expiry'] = Variable<bool>(tracksExpiry);
    if (!nullToAbsent || expiryAlertDays != null) {
      map['expiry_alert_days'] = Variable<int>(expiryAlertDays);
    }
    if (!nullToAbsent || defaultShelfLifeDays != null) {
      map['default_shelf_life_days'] = Variable<int>(defaultShelfLifeDays);
    }
    if (!nullToAbsent || primaryLocationId != null) {
      map['primary_location_id'] = Variable<String>(primaryLocationId);
    }
    if (!nullToAbsent || imageLocalPath != null) {
      map['image_local_path'] = Variable<String>(imageLocalPath);
    }
    if (!nullToAbsent || imageStoragePath != null) {
      map['image_storage_path'] = Variable<String>(imageStoragePath);
    }
    if (!nullToAbsent || imageUrl != null) {
      map['image_url'] = Variable<String>(imageUrl);
    }
    if (!nullToAbsent || imageUpdatedAt != null) {
      map['image_updated_at'] = Variable<DateTime>(imageUpdatedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  ProductsCompanion toCompanion(bool nullToAbsent) {
    return ProductsCompanion(
      id: Value(id),
      barcode: barcode == null && nullToAbsent
          ? const Value.absent()
          : Value(barcode),
      sku: sku == null && nullToAbsent ? const Value.absent() : Value(sku),
      name: Value(name),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      unit: Value(unit),
      price: Value(price),
      cost: cost == null && nullToAbsent ? const Value.absent() : Value(cost),
      stock: Value(stock),
      isActive: Value(isActive),
      isQuickKey: Value(isQuickKey),
      isVatable: Value(isVatable),
      earnsPoints: Value(earnsPoints),
      tracksExpiry: Value(tracksExpiry),
      expiryAlertDays: expiryAlertDays == null && nullToAbsent
          ? const Value.absent()
          : Value(expiryAlertDays),
      defaultShelfLifeDays: defaultShelfLifeDays == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultShelfLifeDays),
      primaryLocationId: primaryLocationId == null && nullToAbsent
          ? const Value.absent()
          : Value(primaryLocationId),
      imageLocalPath: imageLocalPath == null && nullToAbsent
          ? const Value.absent()
          : Value(imageLocalPath),
      imageStoragePath: imageStoragePath == null && nullToAbsent
          ? const Value.absent()
          : Value(imageStoragePath),
      imageUrl: imageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(imageUrl),
      imageUpdatedAt: imageUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(imageUpdatedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory Product.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Product(
      id: serializer.fromJson<String>(json['id']),
      barcode: serializer.fromJson<String?>(json['barcode']),
      sku: serializer.fromJson<String?>(json['sku']),
      name: serializer.fromJson<String>(json['name']),
      categoryId: serializer.fromJson<String?>(json['categoryId']),
      unit: serializer.fromJson<String>(json['unit']),
      price: serializer.fromJson<double>(json['price']),
      cost: serializer.fromJson<double?>(json['cost']),
      stock: serializer.fromJson<int>(json['stock']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      isQuickKey: serializer.fromJson<bool>(json['isQuickKey']),
      isVatable: serializer.fromJson<bool>(json['isVatable']),
      earnsPoints: serializer.fromJson<bool>(json['earnsPoints']),
      tracksExpiry: serializer.fromJson<bool>(json['tracksExpiry']),
      expiryAlertDays: serializer.fromJson<int?>(json['expiryAlertDays']),
      defaultShelfLifeDays: serializer.fromJson<int?>(
        json['defaultShelfLifeDays'],
      ),
      primaryLocationId: serializer.fromJson<String?>(
        json['primaryLocationId'],
      ),
      imageLocalPath: serializer.fromJson<String?>(json['imageLocalPath']),
      imageStoragePath: serializer.fromJson<String?>(json['imageStoragePath']),
      imageUrl: serializer.fromJson<String?>(json['imageUrl']),
      imageUpdatedAt: serializer.fromJson<DateTime?>(json['imageUpdatedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'barcode': serializer.toJson<String?>(barcode),
      'sku': serializer.toJson<String?>(sku),
      'name': serializer.toJson<String>(name),
      'categoryId': serializer.toJson<String?>(categoryId),
      'unit': serializer.toJson<String>(unit),
      'price': serializer.toJson<double>(price),
      'cost': serializer.toJson<double?>(cost),
      'stock': serializer.toJson<int>(stock),
      'isActive': serializer.toJson<bool>(isActive),
      'isQuickKey': serializer.toJson<bool>(isQuickKey),
      'isVatable': serializer.toJson<bool>(isVatable),
      'earnsPoints': serializer.toJson<bool>(earnsPoints),
      'tracksExpiry': serializer.toJson<bool>(tracksExpiry),
      'expiryAlertDays': serializer.toJson<int?>(expiryAlertDays),
      'defaultShelfLifeDays': serializer.toJson<int?>(defaultShelfLifeDays),
      'primaryLocationId': serializer.toJson<String?>(primaryLocationId),
      'imageLocalPath': serializer.toJson<String?>(imageLocalPath),
      'imageStoragePath': serializer.toJson<String?>(imageStoragePath),
      'imageUrl': serializer.toJson<String?>(imageUrl),
      'imageUpdatedAt': serializer.toJson<DateTime?>(imageUpdatedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  Product copyWith({
    String? id,
    Value<String?> barcode = const Value.absent(),
    Value<String?> sku = const Value.absent(),
    String? name,
    Value<String?> categoryId = const Value.absent(),
    String? unit,
    double? price,
    Value<double?> cost = const Value.absent(),
    int? stock,
    bool? isActive,
    bool? isQuickKey,
    bool? isVatable,
    bool? earnsPoints,
    bool? tracksExpiry,
    Value<int?> expiryAlertDays = const Value.absent(),
    Value<int?> defaultShelfLifeDays = const Value.absent(),
    Value<String?> primaryLocationId = const Value.absent(),
    Value<String?> imageLocalPath = const Value.absent(),
    Value<String?> imageStoragePath = const Value.absent(),
    Value<String?> imageUrl = const Value.absent(),
    Value<DateTime?> imageUpdatedAt = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    String? syncStatus,
  }) => Product(
    id: id ?? this.id,
    barcode: barcode.present ? barcode.value : this.barcode,
    sku: sku.present ? sku.value : this.sku,
    name: name ?? this.name,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    unit: unit ?? this.unit,
    price: price ?? this.price,
    cost: cost.present ? cost.value : this.cost,
    stock: stock ?? this.stock,
    isActive: isActive ?? this.isActive,
    isQuickKey: isQuickKey ?? this.isQuickKey,
    isVatable: isVatable ?? this.isVatable,
    earnsPoints: earnsPoints ?? this.earnsPoints,
    tracksExpiry: tracksExpiry ?? this.tracksExpiry,
    expiryAlertDays: expiryAlertDays.present
        ? expiryAlertDays.value
        : this.expiryAlertDays,
    defaultShelfLifeDays: defaultShelfLifeDays.present
        ? defaultShelfLifeDays.value
        : this.defaultShelfLifeDays,
    primaryLocationId: primaryLocationId.present
        ? primaryLocationId.value
        : this.primaryLocationId,
    imageLocalPath: imageLocalPath.present
        ? imageLocalPath.value
        : this.imageLocalPath,
    imageStoragePath: imageStoragePath.present
        ? imageStoragePath.value
        : this.imageStoragePath,
    imageUrl: imageUrl.present ? imageUrl.value : this.imageUrl,
    imageUpdatedAt: imageUpdatedAt.present
        ? imageUpdatedAt.value
        : this.imageUpdatedAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  Product copyWithCompanion(ProductsCompanion data) {
    return Product(
      id: data.id.present ? data.id.value : this.id,
      barcode: data.barcode.present ? data.barcode.value : this.barcode,
      sku: data.sku.present ? data.sku.value : this.sku,
      name: data.name.present ? data.name.value : this.name,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      unit: data.unit.present ? data.unit.value : this.unit,
      price: data.price.present ? data.price.value : this.price,
      cost: data.cost.present ? data.cost.value : this.cost,
      stock: data.stock.present ? data.stock.value : this.stock,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      isQuickKey: data.isQuickKey.present
          ? data.isQuickKey.value
          : this.isQuickKey,
      isVatable: data.isVatable.present ? data.isVatable.value : this.isVatable,
      earnsPoints: data.earnsPoints.present
          ? data.earnsPoints.value
          : this.earnsPoints,
      tracksExpiry: data.tracksExpiry.present
          ? data.tracksExpiry.value
          : this.tracksExpiry,
      expiryAlertDays: data.expiryAlertDays.present
          ? data.expiryAlertDays.value
          : this.expiryAlertDays,
      defaultShelfLifeDays: data.defaultShelfLifeDays.present
          ? data.defaultShelfLifeDays.value
          : this.defaultShelfLifeDays,
      primaryLocationId: data.primaryLocationId.present
          ? data.primaryLocationId.value
          : this.primaryLocationId,
      imageLocalPath: data.imageLocalPath.present
          ? data.imageLocalPath.value
          : this.imageLocalPath,
      imageStoragePath: data.imageStoragePath.present
          ? data.imageStoragePath.value
          : this.imageStoragePath,
      imageUrl: data.imageUrl.present ? data.imageUrl.value : this.imageUrl,
      imageUpdatedAt: data.imageUpdatedAt.present
          ? data.imageUpdatedAt.value
          : this.imageUpdatedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Product(')
          ..write('id: $id, ')
          ..write('barcode: $barcode, ')
          ..write('sku: $sku, ')
          ..write('name: $name, ')
          ..write('categoryId: $categoryId, ')
          ..write('unit: $unit, ')
          ..write('price: $price, ')
          ..write('cost: $cost, ')
          ..write('stock: $stock, ')
          ..write('isActive: $isActive, ')
          ..write('isQuickKey: $isQuickKey, ')
          ..write('isVatable: $isVatable, ')
          ..write('earnsPoints: $earnsPoints, ')
          ..write('tracksExpiry: $tracksExpiry, ')
          ..write('expiryAlertDays: $expiryAlertDays, ')
          ..write('defaultShelfLifeDays: $defaultShelfLifeDays, ')
          ..write('primaryLocationId: $primaryLocationId, ')
          ..write('imageLocalPath: $imageLocalPath, ')
          ..write('imageStoragePath: $imageStoragePath, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('imageUpdatedAt: $imageUpdatedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    barcode,
    sku,
    name,
    categoryId,
    unit,
    price,
    cost,
    stock,
    isActive,
    isQuickKey,
    isVatable,
    earnsPoints,
    tracksExpiry,
    expiryAlertDays,
    defaultShelfLifeDays,
    primaryLocationId,
    imageLocalPath,
    imageStoragePath,
    imageUrl,
    imageUpdatedAt,
    createdAt,
    updatedAt,
    syncStatus,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Product &&
          other.id == this.id &&
          other.barcode == this.barcode &&
          other.sku == this.sku &&
          other.name == this.name &&
          other.categoryId == this.categoryId &&
          other.unit == this.unit &&
          other.price == this.price &&
          other.cost == this.cost &&
          other.stock == this.stock &&
          other.isActive == this.isActive &&
          other.isQuickKey == this.isQuickKey &&
          other.isVatable == this.isVatable &&
          other.earnsPoints == this.earnsPoints &&
          other.tracksExpiry == this.tracksExpiry &&
          other.expiryAlertDays == this.expiryAlertDays &&
          other.defaultShelfLifeDays == this.defaultShelfLifeDays &&
          other.primaryLocationId == this.primaryLocationId &&
          other.imageLocalPath == this.imageLocalPath &&
          other.imageStoragePath == this.imageStoragePath &&
          other.imageUrl == this.imageUrl &&
          other.imageUpdatedAt == this.imageUpdatedAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class ProductsCompanion extends UpdateCompanion<Product> {
  final Value<String> id;
  final Value<String?> barcode;
  final Value<String?> sku;
  final Value<String> name;
  final Value<String?> categoryId;
  final Value<String> unit;
  final Value<double> price;
  final Value<double?> cost;
  final Value<int> stock;
  final Value<bool> isActive;
  final Value<bool> isQuickKey;
  final Value<bool> isVatable;
  final Value<bool> earnsPoints;
  final Value<bool> tracksExpiry;
  final Value<int?> expiryAlertDays;
  final Value<int?> defaultShelfLifeDays;
  final Value<String?> primaryLocationId;
  final Value<String?> imageLocalPath;
  final Value<String?> imageStoragePath;
  final Value<String?> imageUrl;
  final Value<DateTime?> imageUpdatedAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const ProductsCompanion({
    this.id = const Value.absent(),
    this.barcode = const Value.absent(),
    this.sku = const Value.absent(),
    this.name = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.unit = const Value.absent(),
    this.price = const Value.absent(),
    this.cost = const Value.absent(),
    this.stock = const Value.absent(),
    this.isActive = const Value.absent(),
    this.isQuickKey = const Value.absent(),
    this.isVatable = const Value.absent(),
    this.earnsPoints = const Value.absent(),
    this.tracksExpiry = const Value.absent(),
    this.expiryAlertDays = const Value.absent(),
    this.defaultShelfLifeDays = const Value.absent(),
    this.primaryLocationId = const Value.absent(),
    this.imageLocalPath = const Value.absent(),
    this.imageStoragePath = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.imageUpdatedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductsCompanion.insert({
    required String id,
    this.barcode = const Value.absent(),
    this.sku = const Value.absent(),
    required String name,
    this.categoryId = const Value.absent(),
    this.unit = const Value.absent(),
    required double price,
    this.cost = const Value.absent(),
    this.stock = const Value.absent(),
    this.isActive = const Value.absent(),
    this.isQuickKey = const Value.absent(),
    this.isVatable = const Value.absent(),
    this.earnsPoints = const Value.absent(),
    this.tracksExpiry = const Value.absent(),
    this.expiryAlertDays = const Value.absent(),
    this.defaultShelfLifeDays = const Value.absent(),
    this.primaryLocationId = const Value.absent(),
    this.imageLocalPath = const Value.absent(),
    this.imageStoragePath = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.imageUpdatedAt = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       price = Value(price),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Product> custom({
    Expression<String>? id,
    Expression<String>? barcode,
    Expression<String>? sku,
    Expression<String>? name,
    Expression<String>? categoryId,
    Expression<String>? unit,
    Expression<double>? price,
    Expression<double>? cost,
    Expression<int>? stock,
    Expression<bool>? isActive,
    Expression<bool>? isQuickKey,
    Expression<bool>? isVatable,
    Expression<bool>? earnsPoints,
    Expression<bool>? tracksExpiry,
    Expression<int>? expiryAlertDays,
    Expression<int>? defaultShelfLifeDays,
    Expression<String>? primaryLocationId,
    Expression<String>? imageLocalPath,
    Expression<String>? imageStoragePath,
    Expression<String>? imageUrl,
    Expression<DateTime>? imageUpdatedAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (barcode != null) 'barcode': barcode,
      if (sku != null) 'sku': sku,
      if (name != null) 'name': name,
      if (categoryId != null) 'category_id': categoryId,
      if (unit != null) 'unit': unit,
      if (price != null) 'price': price,
      if (cost != null) 'cost': cost,
      if (stock != null) 'stock': stock,
      if (isActive != null) 'is_active': isActive,
      if (isQuickKey != null) 'is_quick_key': isQuickKey,
      if (isVatable != null) 'is_vatable': isVatable,
      if (earnsPoints != null) 'earns_points': earnsPoints,
      if (tracksExpiry != null) 'tracks_expiry': tracksExpiry,
      if (expiryAlertDays != null) 'expiry_alert_days': expiryAlertDays,
      if (defaultShelfLifeDays != null)
        'default_shelf_life_days': defaultShelfLifeDays,
      if (primaryLocationId != null) 'primary_location_id': primaryLocationId,
      if (imageLocalPath != null) 'image_local_path': imageLocalPath,
      if (imageStoragePath != null) 'image_storage_path': imageStoragePath,
      if (imageUrl != null) 'image_url': imageUrl,
      if (imageUpdatedAt != null) 'image_updated_at': imageUpdatedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductsCompanion copyWith({
    Value<String>? id,
    Value<String?>? barcode,
    Value<String?>? sku,
    Value<String>? name,
    Value<String?>? categoryId,
    Value<String>? unit,
    Value<double>? price,
    Value<double?>? cost,
    Value<int>? stock,
    Value<bool>? isActive,
    Value<bool>? isQuickKey,
    Value<bool>? isVatable,
    Value<bool>? earnsPoints,
    Value<bool>? tracksExpiry,
    Value<int?>? expiryAlertDays,
    Value<int?>? defaultShelfLifeDays,
    Value<String?>? primaryLocationId,
    Value<String?>? imageLocalPath,
    Value<String?>? imageStoragePath,
    Value<String?>? imageUrl,
    Value<DateTime?>? imageUpdatedAt,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return ProductsCompanion(
      id: id ?? this.id,
      barcode: barcode ?? this.barcode,
      sku: sku ?? this.sku,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      unit: unit ?? this.unit,
      price: price ?? this.price,
      cost: cost ?? this.cost,
      stock: stock ?? this.stock,
      isActive: isActive ?? this.isActive,
      isQuickKey: isQuickKey ?? this.isQuickKey,
      isVatable: isVatable ?? this.isVatable,
      earnsPoints: earnsPoints ?? this.earnsPoints,
      tracksExpiry: tracksExpiry ?? this.tracksExpiry,
      expiryAlertDays: expiryAlertDays ?? this.expiryAlertDays,
      defaultShelfLifeDays: defaultShelfLifeDays ?? this.defaultShelfLifeDays,
      primaryLocationId: primaryLocationId ?? this.primaryLocationId,
      imageLocalPath: imageLocalPath ?? this.imageLocalPath,
      imageStoragePath: imageStoragePath ?? this.imageStoragePath,
      imageUrl: imageUrl ?? this.imageUrl,
      imageUpdatedAt: imageUpdatedAt ?? this.imageUpdatedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (barcode.present) {
      map['barcode'] = Variable<String>(barcode.value);
    }
    if (sku.present) {
      map['sku'] = Variable<String>(sku.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (price.present) {
      map['price'] = Variable<double>(price.value);
    }
    if (cost.present) {
      map['cost'] = Variable<double>(cost.value);
    }
    if (stock.present) {
      map['stock'] = Variable<int>(stock.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (isQuickKey.present) {
      map['is_quick_key'] = Variable<bool>(isQuickKey.value);
    }
    if (isVatable.present) {
      map['is_vatable'] = Variable<bool>(isVatable.value);
    }
    if (earnsPoints.present) {
      map['earns_points'] = Variable<bool>(earnsPoints.value);
    }
    if (tracksExpiry.present) {
      map['tracks_expiry'] = Variable<bool>(tracksExpiry.value);
    }
    if (expiryAlertDays.present) {
      map['expiry_alert_days'] = Variable<int>(expiryAlertDays.value);
    }
    if (defaultShelfLifeDays.present) {
      map['default_shelf_life_days'] = Variable<int>(
        defaultShelfLifeDays.value,
      );
    }
    if (primaryLocationId.present) {
      map['primary_location_id'] = Variable<String>(primaryLocationId.value);
    }
    if (imageLocalPath.present) {
      map['image_local_path'] = Variable<String>(imageLocalPath.value);
    }
    if (imageStoragePath.present) {
      map['image_storage_path'] = Variable<String>(imageStoragePath.value);
    }
    if (imageUrl.present) {
      map['image_url'] = Variable<String>(imageUrl.value);
    }
    if (imageUpdatedAt.present) {
      map['image_updated_at'] = Variable<DateTime>(imageUpdatedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductsCompanion(')
          ..write('id: $id, ')
          ..write('barcode: $barcode, ')
          ..write('sku: $sku, ')
          ..write('name: $name, ')
          ..write('categoryId: $categoryId, ')
          ..write('unit: $unit, ')
          ..write('price: $price, ')
          ..write('cost: $cost, ')
          ..write('stock: $stock, ')
          ..write('isActive: $isActive, ')
          ..write('isQuickKey: $isQuickKey, ')
          ..write('isVatable: $isVatable, ')
          ..write('earnsPoints: $earnsPoints, ')
          ..write('tracksExpiry: $tracksExpiry, ')
          ..write('expiryAlertDays: $expiryAlertDays, ')
          ..write('defaultShelfLifeDays: $defaultShelfLifeDays, ')
          ..write('primaryLocationId: $primaryLocationId, ')
          ..write('imageLocalPath: $imageLocalPath, ')
          ..write('imageStoragePath: $imageStoragePath, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('imageUpdatedAt: $imageUpdatedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProductBatchesTable extends ProductBatches
    with TableInfo<$ProductBatchesTable, ProductBatch> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductBatchesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES products (id)',
    ),
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<int> quantity = GeneratedColumn<int>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _expiryDateMeta = const VerificationMeta(
    'expiryDate',
  );
  @override
  late final GeneratedColumn<DateTime> expiryDate = GeneratedColumn<DateTime>(
    'expiry_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _receivedAtMeta = const VerificationMeta(
    'receivedAt',
  );
  @override
  late final GeneratedColumn<DateTime> receivedAt = GeneratedColumn<DateTime>(
    'received_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lotCodeMeta = const VerificationMeta(
    'lotCode',
  );
  @override
  late final GeneratedColumn<String> lotCode = GeneratedColumn<String>(
    'lot_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _locationIdMeta = const VerificationMeta(
    'locationId',
  );
  @override
  late final GeneratedColumn<String> locationId = GeneratedColumn<String>(
    'location_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES storage_locations (id)',
    ),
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
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    productId,
    quantity,
    expiryDate,
    receivedAt,
    lotCode,
    locationId,
    createdAt,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'product_batches';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProductBatch> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    }
    if (data.containsKey('expiry_date')) {
      context.handle(
        _expiryDateMeta,
        expiryDate.isAcceptableOrUnknown(data['expiry_date']!, _expiryDateMeta),
      );
    } else if (isInserting) {
      context.missing(_expiryDateMeta);
    }
    if (data.containsKey('received_at')) {
      context.handle(
        _receivedAtMeta,
        receivedAt.isAcceptableOrUnknown(data['received_at']!, _receivedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_receivedAtMeta);
    }
    if (data.containsKey('lot_code')) {
      context.handle(
        _lotCodeMeta,
        lotCode.isAcceptableOrUnknown(data['lot_code']!, _lotCodeMeta),
      );
    }
    if (data.containsKey('location_id')) {
      context.handle(
        _locationIdMeta,
        locationId.isAcceptableOrUnknown(data['location_id']!, _locationIdMeta),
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
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProductBatch map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductBatch(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity'],
      )!,
      expiryDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expiry_date'],
      )!,
      receivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}received_at'],
      )!,
      lotCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lot_code'],
      ),
      locationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $ProductBatchesTable createAlias(String alias) {
    return $ProductBatchesTable(attachedDatabase, alias);
  }
}

class ProductBatch extends DataClass implements Insertable<ProductBatch> {
  final String id;
  final String productId;
  final int quantity;
  final DateTime expiryDate;
  final DateTime receivedAt;
  final String? lotCode;
  final String? locationId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String syncStatus;
  const ProductBatch({
    required this.id,
    required this.productId,
    required this.quantity,
    required this.expiryDate,
    required this.receivedAt,
    this.lotCode,
    this.locationId,
    required this.createdAt,
    required this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['product_id'] = Variable<String>(productId);
    map['quantity'] = Variable<int>(quantity);
    map['expiry_date'] = Variable<DateTime>(expiryDate);
    map['received_at'] = Variable<DateTime>(receivedAt);
    if (!nullToAbsent || lotCode != null) {
      map['lot_code'] = Variable<String>(lotCode);
    }
    if (!nullToAbsent || locationId != null) {
      map['location_id'] = Variable<String>(locationId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  ProductBatchesCompanion toCompanion(bool nullToAbsent) {
    return ProductBatchesCompanion(
      id: Value(id),
      productId: Value(productId),
      quantity: Value(quantity),
      expiryDate: Value(expiryDate),
      receivedAt: Value(receivedAt),
      lotCode: lotCode == null && nullToAbsent
          ? const Value.absent()
          : Value(lotCode),
      locationId: locationId == null && nullToAbsent
          ? const Value.absent()
          : Value(locationId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory ProductBatch.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductBatch(
      id: serializer.fromJson<String>(json['id']),
      productId: serializer.fromJson<String>(json['productId']),
      quantity: serializer.fromJson<int>(json['quantity']),
      expiryDate: serializer.fromJson<DateTime>(json['expiryDate']),
      receivedAt: serializer.fromJson<DateTime>(json['receivedAt']),
      lotCode: serializer.fromJson<String?>(json['lotCode']),
      locationId: serializer.fromJson<String?>(json['locationId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'productId': serializer.toJson<String>(productId),
      'quantity': serializer.toJson<int>(quantity),
      'expiryDate': serializer.toJson<DateTime>(expiryDate),
      'receivedAt': serializer.toJson<DateTime>(receivedAt),
      'lotCode': serializer.toJson<String?>(lotCode),
      'locationId': serializer.toJson<String?>(locationId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  ProductBatch copyWith({
    String? id,
    String? productId,
    int? quantity,
    DateTime? expiryDate,
    DateTime? receivedAt,
    Value<String?> lotCode = const Value.absent(),
    Value<String?> locationId = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    String? syncStatus,
  }) => ProductBatch(
    id: id ?? this.id,
    productId: productId ?? this.productId,
    quantity: quantity ?? this.quantity,
    expiryDate: expiryDate ?? this.expiryDate,
    receivedAt: receivedAt ?? this.receivedAt,
    lotCode: lotCode.present ? lotCode.value : this.lotCode,
    locationId: locationId.present ? locationId.value : this.locationId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  ProductBatch copyWithCompanion(ProductBatchesCompanion data) {
    return ProductBatch(
      id: data.id.present ? data.id.value : this.id,
      productId: data.productId.present ? data.productId.value : this.productId,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      expiryDate: data.expiryDate.present
          ? data.expiryDate.value
          : this.expiryDate,
      receivedAt: data.receivedAt.present
          ? data.receivedAt.value
          : this.receivedAt,
      lotCode: data.lotCode.present ? data.lotCode.value : this.lotCode,
      locationId: data.locationId.present
          ? data.locationId.value
          : this.locationId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductBatch(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('quantity: $quantity, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('lotCode: $lotCode, ')
          ..write('locationId: $locationId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    productId,
    quantity,
    expiryDate,
    receivedAt,
    lotCode,
    locationId,
    createdAt,
    updatedAt,
    syncStatus,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductBatch &&
          other.id == this.id &&
          other.productId == this.productId &&
          other.quantity == this.quantity &&
          other.expiryDate == this.expiryDate &&
          other.receivedAt == this.receivedAt &&
          other.lotCode == this.lotCode &&
          other.locationId == this.locationId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class ProductBatchesCompanion extends UpdateCompanion<ProductBatch> {
  final Value<String> id;
  final Value<String> productId;
  final Value<int> quantity;
  final Value<DateTime> expiryDate;
  final Value<DateTime> receivedAt;
  final Value<String?> lotCode;
  final Value<String?> locationId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const ProductBatchesCompanion({
    this.id = const Value.absent(),
    this.productId = const Value.absent(),
    this.quantity = const Value.absent(),
    this.expiryDate = const Value.absent(),
    this.receivedAt = const Value.absent(),
    this.lotCode = const Value.absent(),
    this.locationId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductBatchesCompanion.insert({
    required String id,
    required String productId,
    this.quantity = const Value.absent(),
    required DateTime expiryDate,
    required DateTime receivedAt,
    this.lotCode = const Value.absent(),
    this.locationId = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       productId = Value(productId),
       expiryDate = Value(expiryDate),
       receivedAt = Value(receivedAt),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ProductBatch> custom({
    Expression<String>? id,
    Expression<String>? productId,
    Expression<int>? quantity,
    Expression<DateTime>? expiryDate,
    Expression<DateTime>? receivedAt,
    Expression<String>? lotCode,
    Expression<String>? locationId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (productId != null) 'product_id': productId,
      if (quantity != null) 'quantity': quantity,
      if (expiryDate != null) 'expiry_date': expiryDate,
      if (receivedAt != null) 'received_at': receivedAt,
      if (lotCode != null) 'lot_code': lotCode,
      if (locationId != null) 'location_id': locationId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductBatchesCompanion copyWith({
    Value<String>? id,
    Value<String>? productId,
    Value<int>? quantity,
    Value<DateTime>? expiryDate,
    Value<DateTime>? receivedAt,
    Value<String?>? lotCode,
    Value<String?>? locationId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return ProductBatchesCompanion(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      quantity: quantity ?? this.quantity,
      expiryDate: expiryDate ?? this.expiryDate,
      receivedAt: receivedAt ?? this.receivedAt,
      lotCode: lotCode ?? this.lotCode,
      locationId: locationId ?? this.locationId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (expiryDate.present) {
      map['expiry_date'] = Variable<DateTime>(expiryDate.value);
    }
    if (receivedAt.present) {
      map['received_at'] = Variable<DateTime>(receivedAt.value);
    }
    if (lotCode.present) {
      map['lot_code'] = Variable<String>(lotCode.value);
    }
    if (locationId.present) {
      map['location_id'] = Variable<String>(locationId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductBatchesCompanion(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('quantity: $quantity, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('lotCode: $lotCode, ')
          ..write('locationId: $locationId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProductStockByLocationTable extends ProductStockByLocation
    with TableInfo<$ProductStockByLocationTable, ProductLocationStock> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductStockByLocationTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES products (id)',
    ),
  );
  static const VerificationMeta _locationIdMeta = const VerificationMeta(
    'locationId',
  );
  @override
  late final GeneratedColumn<String> locationId = GeneratedColumn<String>(
    'location_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES storage_locations (id)',
    ),
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<int> quantity = GeneratedColumn<int>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    productId,
    locationId,
    quantity,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'product_stock_by_location';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProductLocationStock> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('location_id')) {
      context.handle(
        _locationIdMeta,
        locationId.isAcceptableOrUnknown(data['location_id']!, _locationIdMeta),
      );
    } else if (isInserting) {
      context.missing(_locationIdMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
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
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProductLocationStock map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductLocationStock(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      )!,
      locationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location_id'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $ProductStockByLocationTable createAlias(String alias) {
    return $ProductStockByLocationTable(attachedDatabase, alias);
  }
}

class ProductLocationStock extends DataClass
    implements Insertable<ProductLocationStock> {
  final String id;
  final String productId;
  final String locationId;
  final int quantity;
  final DateTime updatedAt;
  final String syncStatus;
  const ProductLocationStock({
    required this.id,
    required this.productId,
    required this.locationId,
    required this.quantity,
    required this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['product_id'] = Variable<String>(productId);
    map['location_id'] = Variable<String>(locationId);
    map['quantity'] = Variable<int>(quantity);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  ProductStockByLocationCompanion toCompanion(bool nullToAbsent) {
    return ProductStockByLocationCompanion(
      id: Value(id),
      productId: Value(productId),
      locationId: Value(locationId),
      quantity: Value(quantity),
      updatedAt: Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory ProductLocationStock.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductLocationStock(
      id: serializer.fromJson<String>(json['id']),
      productId: serializer.fromJson<String>(json['productId']),
      locationId: serializer.fromJson<String>(json['locationId']),
      quantity: serializer.fromJson<int>(json['quantity']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'productId': serializer.toJson<String>(productId),
      'locationId': serializer.toJson<String>(locationId),
      'quantity': serializer.toJson<int>(quantity),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  ProductLocationStock copyWith({
    String? id,
    String? productId,
    String? locationId,
    int? quantity,
    DateTime? updatedAt,
    String? syncStatus,
  }) => ProductLocationStock(
    id: id ?? this.id,
    productId: productId ?? this.productId,
    locationId: locationId ?? this.locationId,
    quantity: quantity ?? this.quantity,
    updatedAt: updatedAt ?? this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  ProductLocationStock copyWithCompanion(ProductStockByLocationCompanion data) {
    return ProductLocationStock(
      id: data.id.present ? data.id.value : this.id,
      productId: data.productId.present ? data.productId.value : this.productId,
      locationId: data.locationId.present
          ? data.locationId.value
          : this.locationId,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductLocationStock(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('locationId: $locationId, ')
          ..write('quantity: $quantity, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, productId, locationId, quantity, updatedAt, syncStatus);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductLocationStock &&
          other.id == this.id &&
          other.productId == this.productId &&
          other.locationId == this.locationId &&
          other.quantity == this.quantity &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class ProductStockByLocationCompanion
    extends UpdateCompanion<ProductLocationStock> {
  final Value<String> id;
  final Value<String> productId;
  final Value<String> locationId;
  final Value<int> quantity;
  final Value<DateTime> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const ProductStockByLocationCompanion({
    this.id = const Value.absent(),
    this.productId = const Value.absent(),
    this.locationId = const Value.absent(),
    this.quantity = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductStockByLocationCompanion.insert({
    required String id,
    required String productId,
    required String locationId,
    this.quantity = const Value.absent(),
    required DateTime updatedAt,
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       productId = Value(productId),
       locationId = Value(locationId),
       updatedAt = Value(updatedAt);
  static Insertable<ProductLocationStock> custom({
    Expression<String>? id,
    Expression<String>? productId,
    Expression<String>? locationId,
    Expression<int>? quantity,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (productId != null) 'product_id': productId,
      if (locationId != null) 'location_id': locationId,
      if (quantity != null) 'quantity': quantity,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductStockByLocationCompanion copyWith({
    Value<String>? id,
    Value<String>? productId,
    Value<String>? locationId,
    Value<int>? quantity,
    Value<DateTime>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return ProductStockByLocationCompanion(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      locationId: locationId ?? this.locationId,
      quantity: quantity ?? this.quantity,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (locationId.present) {
      map['location_id'] = Variable<String>(locationId.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductStockByLocationCompanion(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('locationId: $locationId, ')
          ..write('quantity: $quantity, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProductLocationAssignmentsTable extends ProductLocationAssignments
    with
        TableInfo<$ProductLocationAssignmentsTable, ProductLocationAssignment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductLocationAssignmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES products (id)',
    ),
  );
  static const VerificationMeta _locationIdMeta = const VerificationMeta(
    'locationId',
  );
  @override
  late final GeneratedColumn<String> locationId = GeneratedColumn<String>(
    'location_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES storage_locations (id)',
    ),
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
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    productId,
    locationId,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'product_location_assignments';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProductLocationAssignment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('location_id')) {
      context.handle(
        _locationIdMeta,
        locationId.isAcceptableOrUnknown(data['location_id']!, _locationIdMeta),
      );
    } else if (isInserting) {
      context.missing(_locationIdMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProductLocationAssignment map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductLocationAssignment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      )!,
      locationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location_id'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $ProductLocationAssignmentsTable createAlias(String alias) {
    return $ProductLocationAssignmentsTable(attachedDatabase, alias);
  }
}

class ProductLocationAssignment extends DataClass
    implements Insertable<ProductLocationAssignment> {
  final String id;
  final String productId;
  final String locationId;
  final DateTime updatedAt;
  final String syncStatus;
  const ProductLocationAssignment({
    required this.id,
    required this.productId,
    required this.locationId,
    required this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['product_id'] = Variable<String>(productId);
    map['location_id'] = Variable<String>(locationId);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  ProductLocationAssignmentsCompanion toCompanion(bool nullToAbsent) {
    return ProductLocationAssignmentsCompanion(
      id: Value(id),
      productId: Value(productId),
      locationId: Value(locationId),
      updatedAt: Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory ProductLocationAssignment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductLocationAssignment(
      id: serializer.fromJson<String>(json['id']),
      productId: serializer.fromJson<String>(json['productId']),
      locationId: serializer.fromJson<String>(json['locationId']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'productId': serializer.toJson<String>(productId),
      'locationId': serializer.toJson<String>(locationId),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  ProductLocationAssignment copyWith({
    String? id,
    String? productId,
    String? locationId,
    DateTime? updatedAt,
    String? syncStatus,
  }) => ProductLocationAssignment(
    id: id ?? this.id,
    productId: productId ?? this.productId,
    locationId: locationId ?? this.locationId,
    updatedAt: updatedAt ?? this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  ProductLocationAssignment copyWithCompanion(
    ProductLocationAssignmentsCompanion data,
  ) {
    return ProductLocationAssignment(
      id: data.id.present ? data.id.value : this.id,
      productId: data.productId.present ? data.productId.value : this.productId,
      locationId: data.locationId.present
          ? data.locationId.value
          : this.locationId,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductLocationAssignment(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('locationId: $locationId, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, productId, locationId, updatedAt, syncStatus);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductLocationAssignment &&
          other.id == this.id &&
          other.productId == this.productId &&
          other.locationId == this.locationId &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class ProductLocationAssignmentsCompanion
    extends UpdateCompanion<ProductLocationAssignment> {
  final Value<String> id;
  final Value<String> productId;
  final Value<String> locationId;
  final Value<DateTime> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const ProductLocationAssignmentsCompanion({
    this.id = const Value.absent(),
    this.productId = const Value.absent(),
    this.locationId = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductLocationAssignmentsCompanion.insert({
    required String id,
    required String productId,
    required String locationId,
    required DateTime updatedAt,
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       productId = Value(productId),
       locationId = Value(locationId),
       updatedAt = Value(updatedAt);
  static Insertable<ProductLocationAssignment> custom({
    Expression<String>? id,
    Expression<String>? productId,
    Expression<String>? locationId,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (productId != null) 'product_id': productId,
      if (locationId != null) 'location_id': locationId,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductLocationAssignmentsCompanion copyWith({
    Value<String>? id,
    Value<String>? productId,
    Value<String>? locationId,
    Value<DateTime>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return ProductLocationAssignmentsCompanion(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      locationId: locationId ?? this.locationId,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (locationId.present) {
      map['location_id'] = Variable<String>(locationId.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductLocationAssignmentsCompanion(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('locationId: $locationId, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SalesTable extends Sales with TableInfo<$SalesTable, Sale> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SalesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalAmountMeta = const VerificationMeta(
    'totalAmount',
  );
  @override
  late final GeneratedColumn<double> totalAmount = GeneratedColumn<double>(
    'total_amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cashReceivedMeta = const VerificationMeta(
    'cashReceived',
  );
  @override
  late final GeneratedColumn<double> cashReceived = GeneratedColumn<double>(
    'cash_received',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _changeAmountMeta = const VerificationMeta(
    'changeAmount',
  );
  @override
  late final GeneratedColumn<double> changeAmount = GeneratedColumn<double>(
    'change_amount',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _paymentMethodMeta = const VerificationMeta(
    'paymentMethod',
  );
  @override
  late final GeneratedColumn<String> paymentMethod = GeneratedColumn<String>(
    'payment_method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('cash'),
  );
  static const VerificationMeta _vatRateMeta = const VerificationMeta(
    'vatRate',
  );
  @override
  late final GeneratedColumn<double> vatRate = GeneratedColumn<double>(
    'vat_rate',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vatableAmountMeta = const VerificationMeta(
    'vatableAmount',
  );
  @override
  late final GeneratedColumn<double> vatableAmount = GeneratedColumn<double>(
    'vatable_amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _vatAmountMeta = const VerificationMeta(
    'vatAmount',
  );
  @override
  late final GeneratedColumn<double> vatAmount = GeneratedColumn<double>(
    'vat_amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _exemptAmountMeta = const VerificationMeta(
    'exemptAmount',
  );
  @override
  late final GeneratedColumn<double> exemptAmount = GeneratedColumn<double>(
    'exempt_amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _receiptNoMeta = const VerificationMeta(
    'receiptNo',
  );
  @override
  late final GeneratedColumn<String> receiptNo = GeneratedColumn<String>(
    'receipt_no',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _receiptSeqMeta = const VerificationMeta(
    'receiptSeq',
  );
  @override
  late final GeneratedColumn<int> receiptSeq = GeneratedColumn<int>(
    'receipt_seq',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _customerCodeMeta = const VerificationMeta(
    'customerCode',
  );
  @override
  late final GeneratedColumn<String> customerCode = GeneratedColumn<String>(
    'customer_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _customerNameMeta = const VerificationMeta(
    'customerName',
  );
  @override
  late final GeneratedColumn<String> customerName = GeneratedColumn<String>(
    'customer_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pointsRedeemedMeta = const VerificationMeta(
    'pointsRedeemed',
  );
  @override
  late final GeneratedColumn<int> pointsRedeemed = GeneratedColumn<int>(
    'points_redeemed',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _pointsEarnedMeta = const VerificationMeta(
    'pointsEarned',
  );
  @override
  late final GeneratedColumn<int> pointsEarned = GeneratedColumn<int>(
    'points_earned',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _pointsDiscountMeta = const VerificationMeta(
    'pointsDiscount',
  );
  @override
  late final GeneratedColumn<double> pointsDiscount = GeneratedColumn<double>(
    'points_discount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _earnBahtPerPointMeta = const VerificationMeta(
    'earnBahtPerPoint',
  );
  @override
  late final GeneratedColumn<int> earnBahtPerPoint = GeneratedColumn<int>(
    'earn_baht_per_point',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _redeemBahtPerPointMeta =
      const VerificationMeta('redeemBahtPerPoint');
  @override
  late final GeneratedColumn<int> redeemBahtPerPoint = GeneratedColumn<int>(
    'redeem_baht_per_point',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _customerGroupMeta = const VerificationMeta(
    'customerGroup',
  );
  @override
  late final GeneratedColumn<String> customerGroup = GeneratedColumn<String>(
    'customer_group',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _promoDiscountMeta = const VerificationMeta(
    'promoDiscount',
  );
  @override
  late final GeneratedColumn<double> promoDiscount = GeneratedColumn<double>(
    'promo_discount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _appliedPromotionsJsonMeta =
      const VerificationMeta('appliedPromotionsJson');
  @override
  late final GeneratedColumn<String> appliedPromotionsJson =
      GeneratedColumn<String>(
        'applied_promotions_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      );
  static const VerificationMeta _subtotalAmountMeta = const VerificationMeta(
    'subtotalAmount',
  );
  @override
  late final GeneratedColumn<double> subtotalAmount = GeneratedColumn<double>(
    'subtotal_amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lineManualDiscountMeta =
      const VerificationMeta('lineManualDiscount');
  @override
  late final GeneratedColumn<double> lineManualDiscount =
      GeneratedColumn<double>(
        'line_manual_discount',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  static const VerificationMeta _billManualDiscountMeta =
      const VerificationMeta('billManualDiscount');
  @override
  late final GeneratedColumn<double> billManualDiscount =
      GeneratedColumn<double>(
        'bill_manual_discount',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  static const VerificationMeta _manualDiscountMeta = const VerificationMeta(
    'manualDiscount',
  );
  @override
  late final GeneratedColumn<double> manualDiscount = GeneratedColumn<double>(
    'manual_discount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _billManualDiscountReasonMeta =
      const VerificationMeta('billManualDiscountReason');
  @override
  late final GeneratedColumn<String> billManualDiscountReason =
      GeneratedColumn<String>(
        'bill_manual_discount_reason',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _manualDiscountApprovedByUidMeta =
      const VerificationMeta('manualDiscountApprovedByUid');
  @override
  late final GeneratedColumn<String> manualDiscountApprovedByUid =
      GeneratedColumn<String>(
        'manual_discount_approved_by_uid',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _manualDiscountApprovedByNameMeta =
      const VerificationMeta('manualDiscountApprovedByName');
  @override
  late final GeneratedColumn<String> manualDiscountApprovedByName =
      GeneratedColumn<String>(
        'manual_discount_approved_by_name',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _couponCodeMeta = const VerificationMeta(
    'couponCode',
  );
  @override
  late final GeneratedColumn<String> couponCode = GeneratedColumn<String>(
    'coupon_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _couponCampaignIdMeta = const VerificationMeta(
    'couponCampaignId',
  );
  @override
  late final GeneratedColumn<String> couponCampaignId = GeneratedColumn<String>(
    'coupon_campaign_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _couponNameMeta = const VerificationMeta(
    'couponName',
  );
  @override
  late final GeneratedColumn<String> couponName = GeneratedColumn<String>(
    'coupon_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _couponDiscountMeta = const VerificationMeta(
    'couponDiscount',
  );
  @override
  late final GeneratedColumn<double> couponDiscount = GeneratedColumn<double>(
    'coupon_discount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _receiptCouponCodeMeta = const VerificationMeta(
    'receiptCouponCode',
  );
  @override
  late final GeneratedColumn<String> receiptCouponCode =
      GeneratedColumn<String>(
        'receipt_coupon_code',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _laundryJsonMeta = const VerificationMeta(
    'laundryJson',
  );
  @override
  late final GeneratedColumn<String> laundryJson = GeneratedColumn<String>(
    'laundry_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('completed'),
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
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _syncedAtMeta = const VerificationMeta(
    'syncedAt',
  );
  @override
  late final GeneratedColumn<DateTime> syncedAt = GeneratedColumn<DateTime>(
    'synced_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    totalAmount,
    cashReceived,
    changeAmount,
    paymentMethod,
    vatRate,
    vatableAmount,
    vatAmount,
    exemptAmount,
    receiptNo,
    receiptSeq,
    customerId,
    customerCode,
    customerName,
    pointsRedeemed,
    pointsEarned,
    pointsDiscount,
    earnBahtPerPoint,
    redeemBahtPerPoint,
    customerGroup,
    promoDiscount,
    appliedPromotionsJson,
    subtotalAmount,
    lineManualDiscount,
    billManualDiscount,
    manualDiscount,
    billManualDiscountReason,
    manualDiscountApprovedByUid,
    manualDiscountApprovedByName,
    couponCode,
    couponCampaignId,
    couponName,
    couponDiscount,
    receiptCouponCode,
    laundryJson,
    status,
    createdAt,
    syncStatus,
    syncedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sales';
  @override
  VerificationContext validateIntegrity(
    Insertable<Sale> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('total_amount')) {
      context.handle(
        _totalAmountMeta,
        totalAmount.isAcceptableOrUnknown(
          data['total_amount']!,
          _totalAmountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalAmountMeta);
    }
    if (data.containsKey('cash_received')) {
      context.handle(
        _cashReceivedMeta,
        cashReceived.isAcceptableOrUnknown(
          data['cash_received']!,
          _cashReceivedMeta,
        ),
      );
    }
    if (data.containsKey('change_amount')) {
      context.handle(
        _changeAmountMeta,
        changeAmount.isAcceptableOrUnknown(
          data['change_amount']!,
          _changeAmountMeta,
        ),
      );
    }
    if (data.containsKey('payment_method')) {
      context.handle(
        _paymentMethodMeta,
        paymentMethod.isAcceptableOrUnknown(
          data['payment_method']!,
          _paymentMethodMeta,
        ),
      );
    }
    if (data.containsKey('vat_rate')) {
      context.handle(
        _vatRateMeta,
        vatRate.isAcceptableOrUnknown(data['vat_rate']!, _vatRateMeta),
      );
    }
    if (data.containsKey('vatable_amount')) {
      context.handle(
        _vatableAmountMeta,
        vatableAmount.isAcceptableOrUnknown(
          data['vatable_amount']!,
          _vatableAmountMeta,
        ),
      );
    }
    if (data.containsKey('vat_amount')) {
      context.handle(
        _vatAmountMeta,
        vatAmount.isAcceptableOrUnknown(data['vat_amount']!, _vatAmountMeta),
      );
    }
    if (data.containsKey('exempt_amount')) {
      context.handle(
        _exemptAmountMeta,
        exemptAmount.isAcceptableOrUnknown(
          data['exempt_amount']!,
          _exemptAmountMeta,
        ),
      );
    }
    if (data.containsKey('receipt_no')) {
      context.handle(
        _receiptNoMeta,
        receiptNo.isAcceptableOrUnknown(data['receipt_no']!, _receiptNoMeta),
      );
    }
    if (data.containsKey('receipt_seq')) {
      context.handle(
        _receiptSeqMeta,
        receiptSeq.isAcceptableOrUnknown(data['receipt_seq']!, _receiptSeqMeta),
      );
    }
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    }
    if (data.containsKey('customer_code')) {
      context.handle(
        _customerCodeMeta,
        customerCode.isAcceptableOrUnknown(
          data['customer_code']!,
          _customerCodeMeta,
        ),
      );
    }
    if (data.containsKey('customer_name')) {
      context.handle(
        _customerNameMeta,
        customerName.isAcceptableOrUnknown(
          data['customer_name']!,
          _customerNameMeta,
        ),
      );
    }
    if (data.containsKey('points_redeemed')) {
      context.handle(
        _pointsRedeemedMeta,
        pointsRedeemed.isAcceptableOrUnknown(
          data['points_redeemed']!,
          _pointsRedeemedMeta,
        ),
      );
    }
    if (data.containsKey('points_earned')) {
      context.handle(
        _pointsEarnedMeta,
        pointsEarned.isAcceptableOrUnknown(
          data['points_earned']!,
          _pointsEarnedMeta,
        ),
      );
    }
    if (data.containsKey('points_discount')) {
      context.handle(
        _pointsDiscountMeta,
        pointsDiscount.isAcceptableOrUnknown(
          data['points_discount']!,
          _pointsDiscountMeta,
        ),
      );
    }
    if (data.containsKey('earn_baht_per_point')) {
      context.handle(
        _earnBahtPerPointMeta,
        earnBahtPerPoint.isAcceptableOrUnknown(
          data['earn_baht_per_point']!,
          _earnBahtPerPointMeta,
        ),
      );
    }
    if (data.containsKey('redeem_baht_per_point')) {
      context.handle(
        _redeemBahtPerPointMeta,
        redeemBahtPerPoint.isAcceptableOrUnknown(
          data['redeem_baht_per_point']!,
          _redeemBahtPerPointMeta,
        ),
      );
    }
    if (data.containsKey('customer_group')) {
      context.handle(
        _customerGroupMeta,
        customerGroup.isAcceptableOrUnknown(
          data['customer_group']!,
          _customerGroupMeta,
        ),
      );
    }
    if (data.containsKey('promo_discount')) {
      context.handle(
        _promoDiscountMeta,
        promoDiscount.isAcceptableOrUnknown(
          data['promo_discount']!,
          _promoDiscountMeta,
        ),
      );
    }
    if (data.containsKey('applied_promotions_json')) {
      context.handle(
        _appliedPromotionsJsonMeta,
        appliedPromotionsJson.isAcceptableOrUnknown(
          data['applied_promotions_json']!,
          _appliedPromotionsJsonMeta,
        ),
      );
    }
    if (data.containsKey('subtotal_amount')) {
      context.handle(
        _subtotalAmountMeta,
        subtotalAmount.isAcceptableOrUnknown(
          data['subtotal_amount']!,
          _subtotalAmountMeta,
        ),
      );
    }
    if (data.containsKey('line_manual_discount')) {
      context.handle(
        _lineManualDiscountMeta,
        lineManualDiscount.isAcceptableOrUnknown(
          data['line_manual_discount']!,
          _lineManualDiscountMeta,
        ),
      );
    }
    if (data.containsKey('bill_manual_discount')) {
      context.handle(
        _billManualDiscountMeta,
        billManualDiscount.isAcceptableOrUnknown(
          data['bill_manual_discount']!,
          _billManualDiscountMeta,
        ),
      );
    }
    if (data.containsKey('manual_discount')) {
      context.handle(
        _manualDiscountMeta,
        manualDiscount.isAcceptableOrUnknown(
          data['manual_discount']!,
          _manualDiscountMeta,
        ),
      );
    }
    if (data.containsKey('bill_manual_discount_reason')) {
      context.handle(
        _billManualDiscountReasonMeta,
        billManualDiscountReason.isAcceptableOrUnknown(
          data['bill_manual_discount_reason']!,
          _billManualDiscountReasonMeta,
        ),
      );
    }
    if (data.containsKey('manual_discount_approved_by_uid')) {
      context.handle(
        _manualDiscountApprovedByUidMeta,
        manualDiscountApprovedByUid.isAcceptableOrUnknown(
          data['manual_discount_approved_by_uid']!,
          _manualDiscountApprovedByUidMeta,
        ),
      );
    }
    if (data.containsKey('manual_discount_approved_by_name')) {
      context.handle(
        _manualDiscountApprovedByNameMeta,
        manualDiscountApprovedByName.isAcceptableOrUnknown(
          data['manual_discount_approved_by_name']!,
          _manualDiscountApprovedByNameMeta,
        ),
      );
    }
    if (data.containsKey('coupon_code')) {
      context.handle(
        _couponCodeMeta,
        couponCode.isAcceptableOrUnknown(data['coupon_code']!, _couponCodeMeta),
      );
    }
    if (data.containsKey('coupon_campaign_id')) {
      context.handle(
        _couponCampaignIdMeta,
        couponCampaignId.isAcceptableOrUnknown(
          data['coupon_campaign_id']!,
          _couponCampaignIdMeta,
        ),
      );
    }
    if (data.containsKey('coupon_name')) {
      context.handle(
        _couponNameMeta,
        couponName.isAcceptableOrUnknown(data['coupon_name']!, _couponNameMeta),
      );
    }
    if (data.containsKey('coupon_discount')) {
      context.handle(
        _couponDiscountMeta,
        couponDiscount.isAcceptableOrUnknown(
          data['coupon_discount']!,
          _couponDiscountMeta,
        ),
      );
    }
    if (data.containsKey('receipt_coupon_code')) {
      context.handle(
        _receiptCouponCodeMeta,
        receiptCouponCode.isAcceptableOrUnknown(
          data['receipt_coupon_code']!,
          _receiptCouponCodeMeta,
        ),
      );
    }
    if (data.containsKey('laundry_json')) {
      context.handle(
        _laundryJsonMeta,
        laundryJson.isAcceptableOrUnknown(
          data['laundry_json']!,
          _laundryJsonMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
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
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    if (data.containsKey('synced_at')) {
      context.handle(
        _syncedAtMeta,
        syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Sale map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Sale(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      totalAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_amount'],
      )!,
      cashReceived: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cash_received'],
      ),
      changeAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}change_amount'],
      ),
      paymentMethod: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payment_method'],
      )!,
      vatRate: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}vat_rate'],
      ),
      vatableAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}vatable_amount'],
      )!,
      vatAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}vat_amount'],
      )!,
      exemptAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}exempt_amount'],
      )!,
      receiptNo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}receipt_no'],
      ),
      receiptSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}receipt_seq'],
      ),
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_id'],
      ),
      customerCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_code'],
      ),
      customerName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_name'],
      ),
      pointsRedeemed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}points_redeemed'],
      )!,
      pointsEarned: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}points_earned'],
      )!,
      pointsDiscount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}points_discount'],
      )!,
      earnBahtPerPoint: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}earn_baht_per_point'],
      ),
      redeemBahtPerPoint: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}redeem_baht_per_point'],
      ),
      customerGroup: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_group'],
      ),
      promoDiscount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}promo_discount'],
      )!,
      appliedPromotionsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}applied_promotions_json'],
      )!,
      subtotalAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}subtotal_amount'],
      )!,
      lineManualDiscount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}line_manual_discount'],
      )!,
      billManualDiscount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}bill_manual_discount'],
      )!,
      manualDiscount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}manual_discount'],
      )!,
      billManualDiscountReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bill_manual_discount_reason'],
      ),
      manualDiscountApprovedByUid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}manual_discount_approved_by_uid'],
      ),
      manualDiscountApprovedByName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}manual_discount_approved_by_name'],
      ),
      couponCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}coupon_code'],
      ),
      couponCampaignId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}coupon_campaign_id'],
      ),
      couponName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}coupon_name'],
      ),
      couponDiscount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}coupon_discount'],
      )!,
      receiptCouponCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}receipt_coupon_code'],
      ),
      laundryJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}laundry_json'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
      syncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}synced_at'],
      ),
    );
  }

  @override
  $SalesTable createAlias(String alias) {
    return $SalesTable(attachedDatabase, alias);
  }
}

class Sale extends DataClass implements Insertable<Sale> {
  final String id;
  final double totalAmount;
  final double? cashReceived;
  final double? changeAmount;
  final String paymentMethod;
  final double? vatRate;
  final double vatableAmount;
  final double vatAmount;
  final double exemptAmount;
  final String? receiptNo;
  final int? receiptSeq;
  final String? customerId;
  final String? customerCode;
  final String? customerName;
  final int pointsRedeemed;
  final int pointsEarned;
  final double pointsDiscount;
  final int? earnBahtPerPoint;
  final int? redeemBahtPerPoint;
  final String? customerGroup;
  final double promoDiscount;
  final String appliedPromotionsJson;
  final double subtotalAmount;
  final double lineManualDiscount;
  final double billManualDiscount;
  final double manualDiscount;
  final String? billManualDiscountReason;
  final String? manualDiscountApprovedByUid;
  final String? manualDiscountApprovedByName;
  final String? couponCode;
  final String? couponCampaignId;
  final String? couponName;
  final double couponDiscount;
  final String? receiptCouponCode;
  final String laundryJson;
  final String status;
  final DateTime createdAt;
  final String syncStatus;
  final DateTime? syncedAt;
  const Sale({
    required this.id,
    required this.totalAmount,
    this.cashReceived,
    this.changeAmount,
    required this.paymentMethod,
    this.vatRate,
    required this.vatableAmount,
    required this.vatAmount,
    required this.exemptAmount,
    this.receiptNo,
    this.receiptSeq,
    this.customerId,
    this.customerCode,
    this.customerName,
    required this.pointsRedeemed,
    required this.pointsEarned,
    required this.pointsDiscount,
    this.earnBahtPerPoint,
    this.redeemBahtPerPoint,
    this.customerGroup,
    required this.promoDiscount,
    required this.appliedPromotionsJson,
    required this.subtotalAmount,
    required this.lineManualDiscount,
    required this.billManualDiscount,
    required this.manualDiscount,
    this.billManualDiscountReason,
    this.manualDiscountApprovedByUid,
    this.manualDiscountApprovedByName,
    this.couponCode,
    this.couponCampaignId,
    this.couponName,
    required this.couponDiscount,
    this.receiptCouponCode,
    required this.laundryJson,
    required this.status,
    required this.createdAt,
    required this.syncStatus,
    this.syncedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['total_amount'] = Variable<double>(totalAmount);
    if (!nullToAbsent || cashReceived != null) {
      map['cash_received'] = Variable<double>(cashReceived);
    }
    if (!nullToAbsent || changeAmount != null) {
      map['change_amount'] = Variable<double>(changeAmount);
    }
    map['payment_method'] = Variable<String>(paymentMethod);
    if (!nullToAbsent || vatRate != null) {
      map['vat_rate'] = Variable<double>(vatRate);
    }
    map['vatable_amount'] = Variable<double>(vatableAmount);
    map['vat_amount'] = Variable<double>(vatAmount);
    map['exempt_amount'] = Variable<double>(exemptAmount);
    if (!nullToAbsent || receiptNo != null) {
      map['receipt_no'] = Variable<String>(receiptNo);
    }
    if (!nullToAbsent || receiptSeq != null) {
      map['receipt_seq'] = Variable<int>(receiptSeq);
    }
    if (!nullToAbsent || customerId != null) {
      map['customer_id'] = Variable<String>(customerId);
    }
    if (!nullToAbsent || customerCode != null) {
      map['customer_code'] = Variable<String>(customerCode);
    }
    if (!nullToAbsent || customerName != null) {
      map['customer_name'] = Variable<String>(customerName);
    }
    map['points_redeemed'] = Variable<int>(pointsRedeemed);
    map['points_earned'] = Variable<int>(pointsEarned);
    map['points_discount'] = Variable<double>(pointsDiscount);
    if (!nullToAbsent || earnBahtPerPoint != null) {
      map['earn_baht_per_point'] = Variable<int>(earnBahtPerPoint);
    }
    if (!nullToAbsent || redeemBahtPerPoint != null) {
      map['redeem_baht_per_point'] = Variable<int>(redeemBahtPerPoint);
    }
    if (!nullToAbsent || customerGroup != null) {
      map['customer_group'] = Variable<String>(customerGroup);
    }
    map['promo_discount'] = Variable<double>(promoDiscount);
    map['applied_promotions_json'] = Variable<String>(appliedPromotionsJson);
    map['subtotal_amount'] = Variable<double>(subtotalAmount);
    map['line_manual_discount'] = Variable<double>(lineManualDiscount);
    map['bill_manual_discount'] = Variable<double>(billManualDiscount);
    map['manual_discount'] = Variable<double>(manualDiscount);
    if (!nullToAbsent || billManualDiscountReason != null) {
      map['bill_manual_discount_reason'] = Variable<String>(
        billManualDiscountReason,
      );
    }
    if (!nullToAbsent || manualDiscountApprovedByUid != null) {
      map['manual_discount_approved_by_uid'] = Variable<String>(
        manualDiscountApprovedByUid,
      );
    }
    if (!nullToAbsent || manualDiscountApprovedByName != null) {
      map['manual_discount_approved_by_name'] = Variable<String>(
        manualDiscountApprovedByName,
      );
    }
    if (!nullToAbsent || couponCode != null) {
      map['coupon_code'] = Variable<String>(couponCode);
    }
    if (!nullToAbsent || couponCampaignId != null) {
      map['coupon_campaign_id'] = Variable<String>(couponCampaignId);
    }
    if (!nullToAbsent || couponName != null) {
      map['coupon_name'] = Variable<String>(couponName);
    }
    map['coupon_discount'] = Variable<double>(couponDiscount);
    if (!nullToAbsent || receiptCouponCode != null) {
      map['receipt_coupon_code'] = Variable<String>(receiptCouponCode);
    }
    map['laundry_json'] = Variable<String>(laundryJson);
    map['status'] = Variable<String>(status);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['sync_status'] = Variable<String>(syncStatus);
    if (!nullToAbsent || syncedAt != null) {
      map['synced_at'] = Variable<DateTime>(syncedAt);
    }
    return map;
  }

  SalesCompanion toCompanion(bool nullToAbsent) {
    return SalesCompanion(
      id: Value(id),
      totalAmount: Value(totalAmount),
      cashReceived: cashReceived == null && nullToAbsent
          ? const Value.absent()
          : Value(cashReceived),
      changeAmount: changeAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(changeAmount),
      paymentMethod: Value(paymentMethod),
      vatRate: vatRate == null && nullToAbsent
          ? const Value.absent()
          : Value(vatRate),
      vatableAmount: Value(vatableAmount),
      vatAmount: Value(vatAmount),
      exemptAmount: Value(exemptAmount),
      receiptNo: receiptNo == null && nullToAbsent
          ? const Value.absent()
          : Value(receiptNo),
      receiptSeq: receiptSeq == null && nullToAbsent
          ? const Value.absent()
          : Value(receiptSeq),
      customerId: customerId == null && nullToAbsent
          ? const Value.absent()
          : Value(customerId),
      customerCode: customerCode == null && nullToAbsent
          ? const Value.absent()
          : Value(customerCode),
      customerName: customerName == null && nullToAbsent
          ? const Value.absent()
          : Value(customerName),
      pointsRedeemed: Value(pointsRedeemed),
      pointsEarned: Value(pointsEarned),
      pointsDiscount: Value(pointsDiscount),
      earnBahtPerPoint: earnBahtPerPoint == null && nullToAbsent
          ? const Value.absent()
          : Value(earnBahtPerPoint),
      redeemBahtPerPoint: redeemBahtPerPoint == null && nullToAbsent
          ? const Value.absent()
          : Value(redeemBahtPerPoint),
      customerGroup: customerGroup == null && nullToAbsent
          ? const Value.absent()
          : Value(customerGroup),
      promoDiscount: Value(promoDiscount),
      appliedPromotionsJson: Value(appliedPromotionsJson),
      subtotalAmount: Value(subtotalAmount),
      lineManualDiscount: Value(lineManualDiscount),
      billManualDiscount: Value(billManualDiscount),
      manualDiscount: Value(manualDiscount),
      billManualDiscountReason: billManualDiscountReason == null && nullToAbsent
          ? const Value.absent()
          : Value(billManualDiscountReason),
      manualDiscountApprovedByUid:
          manualDiscountApprovedByUid == null && nullToAbsent
          ? const Value.absent()
          : Value(manualDiscountApprovedByUid),
      manualDiscountApprovedByName:
          manualDiscountApprovedByName == null && nullToAbsent
          ? const Value.absent()
          : Value(manualDiscountApprovedByName),
      couponCode: couponCode == null && nullToAbsent
          ? const Value.absent()
          : Value(couponCode),
      couponCampaignId: couponCampaignId == null && nullToAbsent
          ? const Value.absent()
          : Value(couponCampaignId),
      couponName: couponName == null && nullToAbsent
          ? const Value.absent()
          : Value(couponName),
      couponDiscount: Value(couponDiscount),
      receiptCouponCode: receiptCouponCode == null && nullToAbsent
          ? const Value.absent()
          : Value(receiptCouponCode),
      laundryJson: Value(laundryJson),
      status: Value(status),
      createdAt: Value(createdAt),
      syncStatus: Value(syncStatus),
      syncedAt: syncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(syncedAt),
    );
  }

  factory Sale.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Sale(
      id: serializer.fromJson<String>(json['id']),
      totalAmount: serializer.fromJson<double>(json['totalAmount']),
      cashReceived: serializer.fromJson<double?>(json['cashReceived']),
      changeAmount: serializer.fromJson<double?>(json['changeAmount']),
      paymentMethod: serializer.fromJson<String>(json['paymentMethod']),
      vatRate: serializer.fromJson<double?>(json['vatRate']),
      vatableAmount: serializer.fromJson<double>(json['vatableAmount']),
      vatAmount: serializer.fromJson<double>(json['vatAmount']),
      exemptAmount: serializer.fromJson<double>(json['exemptAmount']),
      receiptNo: serializer.fromJson<String?>(json['receiptNo']),
      receiptSeq: serializer.fromJson<int?>(json['receiptSeq']),
      customerId: serializer.fromJson<String?>(json['customerId']),
      customerCode: serializer.fromJson<String?>(json['customerCode']),
      customerName: serializer.fromJson<String?>(json['customerName']),
      pointsRedeemed: serializer.fromJson<int>(json['pointsRedeemed']),
      pointsEarned: serializer.fromJson<int>(json['pointsEarned']),
      pointsDiscount: serializer.fromJson<double>(json['pointsDiscount']),
      earnBahtPerPoint: serializer.fromJson<int?>(json['earnBahtPerPoint']),
      redeemBahtPerPoint: serializer.fromJson<int?>(json['redeemBahtPerPoint']),
      customerGroup: serializer.fromJson<String?>(json['customerGroup']),
      promoDiscount: serializer.fromJson<double>(json['promoDiscount']),
      appliedPromotionsJson: serializer.fromJson<String>(
        json['appliedPromotionsJson'],
      ),
      subtotalAmount: serializer.fromJson<double>(json['subtotalAmount']),
      lineManualDiscount: serializer.fromJson<double>(
        json['lineManualDiscount'],
      ),
      billManualDiscount: serializer.fromJson<double>(
        json['billManualDiscount'],
      ),
      manualDiscount: serializer.fromJson<double>(json['manualDiscount']),
      billManualDiscountReason: serializer.fromJson<String?>(
        json['billManualDiscountReason'],
      ),
      manualDiscountApprovedByUid: serializer.fromJson<String?>(
        json['manualDiscountApprovedByUid'],
      ),
      manualDiscountApprovedByName: serializer.fromJson<String?>(
        json['manualDiscountApprovedByName'],
      ),
      couponCode: serializer.fromJson<String?>(json['couponCode']),
      couponCampaignId: serializer.fromJson<String?>(json['couponCampaignId']),
      couponName: serializer.fromJson<String?>(json['couponName']),
      couponDiscount: serializer.fromJson<double>(json['couponDiscount']),
      receiptCouponCode: serializer.fromJson<String?>(
        json['receiptCouponCode'],
      ),
      laundryJson: serializer.fromJson<String>(json['laundryJson']),
      status: serializer.fromJson<String>(json['status']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      syncedAt: serializer.fromJson<DateTime?>(json['syncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'totalAmount': serializer.toJson<double>(totalAmount),
      'cashReceived': serializer.toJson<double?>(cashReceived),
      'changeAmount': serializer.toJson<double?>(changeAmount),
      'paymentMethod': serializer.toJson<String>(paymentMethod),
      'vatRate': serializer.toJson<double?>(vatRate),
      'vatableAmount': serializer.toJson<double>(vatableAmount),
      'vatAmount': serializer.toJson<double>(vatAmount),
      'exemptAmount': serializer.toJson<double>(exemptAmount),
      'receiptNo': serializer.toJson<String?>(receiptNo),
      'receiptSeq': serializer.toJson<int?>(receiptSeq),
      'customerId': serializer.toJson<String?>(customerId),
      'customerCode': serializer.toJson<String?>(customerCode),
      'customerName': serializer.toJson<String?>(customerName),
      'pointsRedeemed': serializer.toJson<int>(pointsRedeemed),
      'pointsEarned': serializer.toJson<int>(pointsEarned),
      'pointsDiscount': serializer.toJson<double>(pointsDiscount),
      'earnBahtPerPoint': serializer.toJson<int?>(earnBahtPerPoint),
      'redeemBahtPerPoint': serializer.toJson<int?>(redeemBahtPerPoint),
      'customerGroup': serializer.toJson<String?>(customerGroup),
      'promoDiscount': serializer.toJson<double>(promoDiscount),
      'appliedPromotionsJson': serializer.toJson<String>(appliedPromotionsJson),
      'subtotalAmount': serializer.toJson<double>(subtotalAmount),
      'lineManualDiscount': serializer.toJson<double>(lineManualDiscount),
      'billManualDiscount': serializer.toJson<double>(billManualDiscount),
      'manualDiscount': serializer.toJson<double>(manualDiscount),
      'billManualDiscountReason': serializer.toJson<String?>(
        billManualDiscountReason,
      ),
      'manualDiscountApprovedByUid': serializer.toJson<String?>(
        manualDiscountApprovedByUid,
      ),
      'manualDiscountApprovedByName': serializer.toJson<String?>(
        manualDiscountApprovedByName,
      ),
      'couponCode': serializer.toJson<String?>(couponCode),
      'couponCampaignId': serializer.toJson<String?>(couponCampaignId),
      'couponName': serializer.toJson<String?>(couponName),
      'couponDiscount': serializer.toJson<double>(couponDiscount),
      'receiptCouponCode': serializer.toJson<String?>(receiptCouponCode),
      'laundryJson': serializer.toJson<String>(laundryJson),
      'status': serializer.toJson<String>(status),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'syncedAt': serializer.toJson<DateTime?>(syncedAt),
    };
  }

  Sale copyWith({
    String? id,
    double? totalAmount,
    Value<double?> cashReceived = const Value.absent(),
    Value<double?> changeAmount = const Value.absent(),
    String? paymentMethod,
    Value<double?> vatRate = const Value.absent(),
    double? vatableAmount,
    double? vatAmount,
    double? exemptAmount,
    Value<String?> receiptNo = const Value.absent(),
    Value<int?> receiptSeq = const Value.absent(),
    Value<String?> customerId = const Value.absent(),
    Value<String?> customerCode = const Value.absent(),
    Value<String?> customerName = const Value.absent(),
    int? pointsRedeemed,
    int? pointsEarned,
    double? pointsDiscount,
    Value<int?> earnBahtPerPoint = const Value.absent(),
    Value<int?> redeemBahtPerPoint = const Value.absent(),
    Value<String?> customerGroup = const Value.absent(),
    double? promoDiscount,
    String? appliedPromotionsJson,
    double? subtotalAmount,
    double? lineManualDiscount,
    double? billManualDiscount,
    double? manualDiscount,
    Value<String?> billManualDiscountReason = const Value.absent(),
    Value<String?> manualDiscountApprovedByUid = const Value.absent(),
    Value<String?> manualDiscountApprovedByName = const Value.absent(),
    Value<String?> couponCode = const Value.absent(),
    Value<String?> couponCampaignId = const Value.absent(),
    Value<String?> couponName = const Value.absent(),
    double? couponDiscount,
    Value<String?> receiptCouponCode = const Value.absent(),
    String? laundryJson,
    String? status,
    DateTime? createdAt,
    String? syncStatus,
    Value<DateTime?> syncedAt = const Value.absent(),
  }) => Sale(
    id: id ?? this.id,
    totalAmount: totalAmount ?? this.totalAmount,
    cashReceived: cashReceived.present ? cashReceived.value : this.cashReceived,
    changeAmount: changeAmount.present ? changeAmount.value : this.changeAmount,
    paymentMethod: paymentMethod ?? this.paymentMethod,
    vatRate: vatRate.present ? vatRate.value : this.vatRate,
    vatableAmount: vatableAmount ?? this.vatableAmount,
    vatAmount: vatAmount ?? this.vatAmount,
    exemptAmount: exemptAmount ?? this.exemptAmount,
    receiptNo: receiptNo.present ? receiptNo.value : this.receiptNo,
    receiptSeq: receiptSeq.present ? receiptSeq.value : this.receiptSeq,
    customerId: customerId.present ? customerId.value : this.customerId,
    customerCode: customerCode.present ? customerCode.value : this.customerCode,
    customerName: customerName.present ? customerName.value : this.customerName,
    pointsRedeemed: pointsRedeemed ?? this.pointsRedeemed,
    pointsEarned: pointsEarned ?? this.pointsEarned,
    pointsDiscount: pointsDiscount ?? this.pointsDiscount,
    earnBahtPerPoint: earnBahtPerPoint.present
        ? earnBahtPerPoint.value
        : this.earnBahtPerPoint,
    redeemBahtPerPoint: redeemBahtPerPoint.present
        ? redeemBahtPerPoint.value
        : this.redeemBahtPerPoint,
    customerGroup: customerGroup.present
        ? customerGroup.value
        : this.customerGroup,
    promoDiscount: promoDiscount ?? this.promoDiscount,
    appliedPromotionsJson: appliedPromotionsJson ?? this.appliedPromotionsJson,
    subtotalAmount: subtotalAmount ?? this.subtotalAmount,
    lineManualDiscount: lineManualDiscount ?? this.lineManualDiscount,
    billManualDiscount: billManualDiscount ?? this.billManualDiscount,
    manualDiscount: manualDiscount ?? this.manualDiscount,
    billManualDiscountReason: billManualDiscountReason.present
        ? billManualDiscountReason.value
        : this.billManualDiscountReason,
    manualDiscountApprovedByUid: manualDiscountApprovedByUid.present
        ? manualDiscountApprovedByUid.value
        : this.manualDiscountApprovedByUid,
    manualDiscountApprovedByName: manualDiscountApprovedByName.present
        ? manualDiscountApprovedByName.value
        : this.manualDiscountApprovedByName,
    couponCode: couponCode.present ? couponCode.value : this.couponCode,
    couponCampaignId: couponCampaignId.present
        ? couponCampaignId.value
        : this.couponCampaignId,
    couponName: couponName.present ? couponName.value : this.couponName,
    couponDiscount: couponDiscount ?? this.couponDiscount,
    receiptCouponCode: receiptCouponCode.present
        ? receiptCouponCode.value
        : this.receiptCouponCode,
    laundryJson: laundryJson ?? this.laundryJson,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
    syncStatus: syncStatus ?? this.syncStatus,
    syncedAt: syncedAt.present ? syncedAt.value : this.syncedAt,
  );
  Sale copyWithCompanion(SalesCompanion data) {
    return Sale(
      id: data.id.present ? data.id.value : this.id,
      totalAmount: data.totalAmount.present
          ? data.totalAmount.value
          : this.totalAmount,
      cashReceived: data.cashReceived.present
          ? data.cashReceived.value
          : this.cashReceived,
      changeAmount: data.changeAmount.present
          ? data.changeAmount.value
          : this.changeAmount,
      paymentMethod: data.paymentMethod.present
          ? data.paymentMethod.value
          : this.paymentMethod,
      vatRate: data.vatRate.present ? data.vatRate.value : this.vatRate,
      vatableAmount: data.vatableAmount.present
          ? data.vatableAmount.value
          : this.vatableAmount,
      vatAmount: data.vatAmount.present ? data.vatAmount.value : this.vatAmount,
      exemptAmount: data.exemptAmount.present
          ? data.exemptAmount.value
          : this.exemptAmount,
      receiptNo: data.receiptNo.present ? data.receiptNo.value : this.receiptNo,
      receiptSeq: data.receiptSeq.present
          ? data.receiptSeq.value
          : this.receiptSeq,
      customerId: data.customerId.present
          ? data.customerId.value
          : this.customerId,
      customerCode: data.customerCode.present
          ? data.customerCode.value
          : this.customerCode,
      customerName: data.customerName.present
          ? data.customerName.value
          : this.customerName,
      pointsRedeemed: data.pointsRedeemed.present
          ? data.pointsRedeemed.value
          : this.pointsRedeemed,
      pointsEarned: data.pointsEarned.present
          ? data.pointsEarned.value
          : this.pointsEarned,
      pointsDiscount: data.pointsDiscount.present
          ? data.pointsDiscount.value
          : this.pointsDiscount,
      earnBahtPerPoint: data.earnBahtPerPoint.present
          ? data.earnBahtPerPoint.value
          : this.earnBahtPerPoint,
      redeemBahtPerPoint: data.redeemBahtPerPoint.present
          ? data.redeemBahtPerPoint.value
          : this.redeemBahtPerPoint,
      customerGroup: data.customerGroup.present
          ? data.customerGroup.value
          : this.customerGroup,
      promoDiscount: data.promoDiscount.present
          ? data.promoDiscount.value
          : this.promoDiscount,
      appliedPromotionsJson: data.appliedPromotionsJson.present
          ? data.appliedPromotionsJson.value
          : this.appliedPromotionsJson,
      subtotalAmount: data.subtotalAmount.present
          ? data.subtotalAmount.value
          : this.subtotalAmount,
      lineManualDiscount: data.lineManualDiscount.present
          ? data.lineManualDiscount.value
          : this.lineManualDiscount,
      billManualDiscount: data.billManualDiscount.present
          ? data.billManualDiscount.value
          : this.billManualDiscount,
      manualDiscount: data.manualDiscount.present
          ? data.manualDiscount.value
          : this.manualDiscount,
      billManualDiscountReason: data.billManualDiscountReason.present
          ? data.billManualDiscountReason.value
          : this.billManualDiscountReason,
      manualDiscountApprovedByUid: data.manualDiscountApprovedByUid.present
          ? data.manualDiscountApprovedByUid.value
          : this.manualDiscountApprovedByUid,
      manualDiscountApprovedByName: data.manualDiscountApprovedByName.present
          ? data.manualDiscountApprovedByName.value
          : this.manualDiscountApprovedByName,
      couponCode: data.couponCode.present
          ? data.couponCode.value
          : this.couponCode,
      couponCampaignId: data.couponCampaignId.present
          ? data.couponCampaignId.value
          : this.couponCampaignId,
      couponName: data.couponName.present
          ? data.couponName.value
          : this.couponName,
      couponDiscount: data.couponDiscount.present
          ? data.couponDiscount.value
          : this.couponDiscount,
      receiptCouponCode: data.receiptCouponCode.present
          ? data.receiptCouponCode.value
          : this.receiptCouponCode,
      laundryJson: data.laundryJson.present
          ? data.laundryJson.value
          : this.laundryJson,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Sale(')
          ..write('id: $id, ')
          ..write('totalAmount: $totalAmount, ')
          ..write('cashReceived: $cashReceived, ')
          ..write('changeAmount: $changeAmount, ')
          ..write('paymentMethod: $paymentMethod, ')
          ..write('vatRate: $vatRate, ')
          ..write('vatableAmount: $vatableAmount, ')
          ..write('vatAmount: $vatAmount, ')
          ..write('exemptAmount: $exemptAmount, ')
          ..write('receiptNo: $receiptNo, ')
          ..write('receiptSeq: $receiptSeq, ')
          ..write('customerId: $customerId, ')
          ..write('customerCode: $customerCode, ')
          ..write('customerName: $customerName, ')
          ..write('pointsRedeemed: $pointsRedeemed, ')
          ..write('pointsEarned: $pointsEarned, ')
          ..write('pointsDiscount: $pointsDiscount, ')
          ..write('earnBahtPerPoint: $earnBahtPerPoint, ')
          ..write('redeemBahtPerPoint: $redeemBahtPerPoint, ')
          ..write('customerGroup: $customerGroup, ')
          ..write('promoDiscount: $promoDiscount, ')
          ..write('appliedPromotionsJson: $appliedPromotionsJson, ')
          ..write('subtotalAmount: $subtotalAmount, ')
          ..write('lineManualDiscount: $lineManualDiscount, ')
          ..write('billManualDiscount: $billManualDiscount, ')
          ..write('manualDiscount: $manualDiscount, ')
          ..write('billManualDiscountReason: $billManualDiscountReason, ')
          ..write('manualDiscountApprovedByUid: $manualDiscountApprovedByUid, ')
          ..write(
            'manualDiscountApprovedByName: $manualDiscountApprovedByName, ',
          )
          ..write('couponCode: $couponCode, ')
          ..write('couponCampaignId: $couponCampaignId, ')
          ..write('couponName: $couponName, ')
          ..write('couponDiscount: $couponDiscount, ')
          ..write('receiptCouponCode: $receiptCouponCode, ')
          ..write('laundryJson: $laundryJson, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('syncedAt: $syncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    totalAmount,
    cashReceived,
    changeAmount,
    paymentMethod,
    vatRate,
    vatableAmount,
    vatAmount,
    exemptAmount,
    receiptNo,
    receiptSeq,
    customerId,
    customerCode,
    customerName,
    pointsRedeemed,
    pointsEarned,
    pointsDiscount,
    earnBahtPerPoint,
    redeemBahtPerPoint,
    customerGroup,
    promoDiscount,
    appliedPromotionsJson,
    subtotalAmount,
    lineManualDiscount,
    billManualDiscount,
    manualDiscount,
    billManualDiscountReason,
    manualDiscountApprovedByUid,
    manualDiscountApprovedByName,
    couponCode,
    couponCampaignId,
    couponName,
    couponDiscount,
    receiptCouponCode,
    laundryJson,
    status,
    createdAt,
    syncStatus,
    syncedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Sale &&
          other.id == this.id &&
          other.totalAmount == this.totalAmount &&
          other.cashReceived == this.cashReceived &&
          other.changeAmount == this.changeAmount &&
          other.paymentMethod == this.paymentMethod &&
          other.vatRate == this.vatRate &&
          other.vatableAmount == this.vatableAmount &&
          other.vatAmount == this.vatAmount &&
          other.exemptAmount == this.exemptAmount &&
          other.receiptNo == this.receiptNo &&
          other.receiptSeq == this.receiptSeq &&
          other.customerId == this.customerId &&
          other.customerCode == this.customerCode &&
          other.customerName == this.customerName &&
          other.pointsRedeemed == this.pointsRedeemed &&
          other.pointsEarned == this.pointsEarned &&
          other.pointsDiscount == this.pointsDiscount &&
          other.earnBahtPerPoint == this.earnBahtPerPoint &&
          other.redeemBahtPerPoint == this.redeemBahtPerPoint &&
          other.customerGroup == this.customerGroup &&
          other.promoDiscount == this.promoDiscount &&
          other.appliedPromotionsJson == this.appliedPromotionsJson &&
          other.subtotalAmount == this.subtotalAmount &&
          other.lineManualDiscount == this.lineManualDiscount &&
          other.billManualDiscount == this.billManualDiscount &&
          other.manualDiscount == this.manualDiscount &&
          other.billManualDiscountReason == this.billManualDiscountReason &&
          other.manualDiscountApprovedByUid ==
              this.manualDiscountApprovedByUid &&
          other.manualDiscountApprovedByName ==
              this.manualDiscountApprovedByName &&
          other.couponCode == this.couponCode &&
          other.couponCampaignId == this.couponCampaignId &&
          other.couponName == this.couponName &&
          other.couponDiscount == this.couponDiscount &&
          other.receiptCouponCode == this.receiptCouponCode &&
          other.laundryJson == this.laundryJson &&
          other.status == this.status &&
          other.createdAt == this.createdAt &&
          other.syncStatus == this.syncStatus &&
          other.syncedAt == this.syncedAt);
}

class SalesCompanion extends UpdateCompanion<Sale> {
  final Value<String> id;
  final Value<double> totalAmount;
  final Value<double?> cashReceived;
  final Value<double?> changeAmount;
  final Value<String> paymentMethod;
  final Value<double?> vatRate;
  final Value<double> vatableAmount;
  final Value<double> vatAmount;
  final Value<double> exemptAmount;
  final Value<String?> receiptNo;
  final Value<int?> receiptSeq;
  final Value<String?> customerId;
  final Value<String?> customerCode;
  final Value<String?> customerName;
  final Value<int> pointsRedeemed;
  final Value<int> pointsEarned;
  final Value<double> pointsDiscount;
  final Value<int?> earnBahtPerPoint;
  final Value<int?> redeemBahtPerPoint;
  final Value<String?> customerGroup;
  final Value<double> promoDiscount;
  final Value<String> appliedPromotionsJson;
  final Value<double> subtotalAmount;
  final Value<double> lineManualDiscount;
  final Value<double> billManualDiscount;
  final Value<double> manualDiscount;
  final Value<String?> billManualDiscountReason;
  final Value<String?> manualDiscountApprovedByUid;
  final Value<String?> manualDiscountApprovedByName;
  final Value<String?> couponCode;
  final Value<String?> couponCampaignId;
  final Value<String?> couponName;
  final Value<double> couponDiscount;
  final Value<String?> receiptCouponCode;
  final Value<String> laundryJson;
  final Value<String> status;
  final Value<DateTime> createdAt;
  final Value<String> syncStatus;
  final Value<DateTime?> syncedAt;
  final Value<int> rowid;
  const SalesCompanion({
    this.id = const Value.absent(),
    this.totalAmount = const Value.absent(),
    this.cashReceived = const Value.absent(),
    this.changeAmount = const Value.absent(),
    this.paymentMethod = const Value.absent(),
    this.vatRate = const Value.absent(),
    this.vatableAmount = const Value.absent(),
    this.vatAmount = const Value.absent(),
    this.exemptAmount = const Value.absent(),
    this.receiptNo = const Value.absent(),
    this.receiptSeq = const Value.absent(),
    this.customerId = const Value.absent(),
    this.customerCode = const Value.absent(),
    this.customerName = const Value.absent(),
    this.pointsRedeemed = const Value.absent(),
    this.pointsEarned = const Value.absent(),
    this.pointsDiscount = const Value.absent(),
    this.earnBahtPerPoint = const Value.absent(),
    this.redeemBahtPerPoint = const Value.absent(),
    this.customerGroup = const Value.absent(),
    this.promoDiscount = const Value.absent(),
    this.appliedPromotionsJson = const Value.absent(),
    this.subtotalAmount = const Value.absent(),
    this.lineManualDiscount = const Value.absent(),
    this.billManualDiscount = const Value.absent(),
    this.manualDiscount = const Value.absent(),
    this.billManualDiscountReason = const Value.absent(),
    this.manualDiscountApprovedByUid = const Value.absent(),
    this.manualDiscountApprovedByName = const Value.absent(),
    this.couponCode = const Value.absent(),
    this.couponCampaignId = const Value.absent(),
    this.couponName = const Value.absent(),
    this.couponDiscount = const Value.absent(),
    this.receiptCouponCode = const Value.absent(),
    this.laundryJson = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SalesCompanion.insert({
    required String id,
    required double totalAmount,
    this.cashReceived = const Value.absent(),
    this.changeAmount = const Value.absent(),
    this.paymentMethod = const Value.absent(),
    this.vatRate = const Value.absent(),
    this.vatableAmount = const Value.absent(),
    this.vatAmount = const Value.absent(),
    this.exemptAmount = const Value.absent(),
    this.receiptNo = const Value.absent(),
    this.receiptSeq = const Value.absent(),
    this.customerId = const Value.absent(),
    this.customerCode = const Value.absent(),
    this.customerName = const Value.absent(),
    this.pointsRedeemed = const Value.absent(),
    this.pointsEarned = const Value.absent(),
    this.pointsDiscount = const Value.absent(),
    this.earnBahtPerPoint = const Value.absent(),
    this.redeemBahtPerPoint = const Value.absent(),
    this.customerGroup = const Value.absent(),
    this.promoDiscount = const Value.absent(),
    this.appliedPromotionsJson = const Value.absent(),
    this.subtotalAmount = const Value.absent(),
    this.lineManualDiscount = const Value.absent(),
    this.billManualDiscount = const Value.absent(),
    this.manualDiscount = const Value.absent(),
    this.billManualDiscountReason = const Value.absent(),
    this.manualDiscountApprovedByUid = const Value.absent(),
    this.manualDiscountApprovedByName = const Value.absent(),
    this.couponCode = const Value.absent(),
    this.couponCampaignId = const Value.absent(),
    this.couponName = const Value.absent(),
    this.couponDiscount = const Value.absent(),
    this.receiptCouponCode = const Value.absent(),
    this.laundryJson = const Value.absent(),
    this.status = const Value.absent(),
    required DateTime createdAt,
    this.syncStatus = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       totalAmount = Value(totalAmount),
       createdAt = Value(createdAt);
  static Insertable<Sale> custom({
    Expression<String>? id,
    Expression<double>? totalAmount,
    Expression<double>? cashReceived,
    Expression<double>? changeAmount,
    Expression<String>? paymentMethod,
    Expression<double>? vatRate,
    Expression<double>? vatableAmount,
    Expression<double>? vatAmount,
    Expression<double>? exemptAmount,
    Expression<String>? receiptNo,
    Expression<int>? receiptSeq,
    Expression<String>? customerId,
    Expression<String>? customerCode,
    Expression<String>? customerName,
    Expression<int>? pointsRedeemed,
    Expression<int>? pointsEarned,
    Expression<double>? pointsDiscount,
    Expression<int>? earnBahtPerPoint,
    Expression<int>? redeemBahtPerPoint,
    Expression<String>? customerGroup,
    Expression<double>? promoDiscount,
    Expression<String>? appliedPromotionsJson,
    Expression<double>? subtotalAmount,
    Expression<double>? lineManualDiscount,
    Expression<double>? billManualDiscount,
    Expression<double>? manualDiscount,
    Expression<String>? billManualDiscountReason,
    Expression<String>? manualDiscountApprovedByUid,
    Expression<String>? manualDiscountApprovedByName,
    Expression<String>? couponCode,
    Expression<String>? couponCampaignId,
    Expression<String>? couponName,
    Expression<double>? couponDiscount,
    Expression<String>? receiptCouponCode,
    Expression<String>? laundryJson,
    Expression<String>? status,
    Expression<DateTime>? createdAt,
    Expression<String>? syncStatus,
    Expression<DateTime>? syncedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (totalAmount != null) 'total_amount': totalAmount,
      if (cashReceived != null) 'cash_received': cashReceived,
      if (changeAmount != null) 'change_amount': changeAmount,
      if (paymentMethod != null) 'payment_method': paymentMethod,
      if (vatRate != null) 'vat_rate': vatRate,
      if (vatableAmount != null) 'vatable_amount': vatableAmount,
      if (vatAmount != null) 'vat_amount': vatAmount,
      if (exemptAmount != null) 'exempt_amount': exemptAmount,
      if (receiptNo != null) 'receipt_no': receiptNo,
      if (receiptSeq != null) 'receipt_seq': receiptSeq,
      if (customerId != null) 'customer_id': customerId,
      if (customerCode != null) 'customer_code': customerCode,
      if (customerName != null) 'customer_name': customerName,
      if (pointsRedeemed != null) 'points_redeemed': pointsRedeemed,
      if (pointsEarned != null) 'points_earned': pointsEarned,
      if (pointsDiscount != null) 'points_discount': pointsDiscount,
      if (earnBahtPerPoint != null) 'earn_baht_per_point': earnBahtPerPoint,
      if (redeemBahtPerPoint != null)
        'redeem_baht_per_point': redeemBahtPerPoint,
      if (customerGroup != null) 'customer_group': customerGroup,
      if (promoDiscount != null) 'promo_discount': promoDiscount,
      if (appliedPromotionsJson != null)
        'applied_promotions_json': appliedPromotionsJson,
      if (subtotalAmount != null) 'subtotal_amount': subtotalAmount,
      if (lineManualDiscount != null)
        'line_manual_discount': lineManualDiscount,
      if (billManualDiscount != null)
        'bill_manual_discount': billManualDiscount,
      if (manualDiscount != null) 'manual_discount': manualDiscount,
      if (billManualDiscountReason != null)
        'bill_manual_discount_reason': billManualDiscountReason,
      if (manualDiscountApprovedByUid != null)
        'manual_discount_approved_by_uid': manualDiscountApprovedByUid,
      if (manualDiscountApprovedByName != null)
        'manual_discount_approved_by_name': manualDiscountApprovedByName,
      if (couponCode != null) 'coupon_code': couponCode,
      if (couponCampaignId != null) 'coupon_campaign_id': couponCampaignId,
      if (couponName != null) 'coupon_name': couponName,
      if (couponDiscount != null) 'coupon_discount': couponDiscount,
      if (receiptCouponCode != null) 'receipt_coupon_code': receiptCouponCode,
      if (laundryJson != null) 'laundry_json': laundryJson,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SalesCompanion copyWith({
    Value<String>? id,
    Value<double>? totalAmount,
    Value<double?>? cashReceived,
    Value<double?>? changeAmount,
    Value<String>? paymentMethod,
    Value<double?>? vatRate,
    Value<double>? vatableAmount,
    Value<double>? vatAmount,
    Value<double>? exemptAmount,
    Value<String?>? receiptNo,
    Value<int?>? receiptSeq,
    Value<String?>? customerId,
    Value<String?>? customerCode,
    Value<String?>? customerName,
    Value<int>? pointsRedeemed,
    Value<int>? pointsEarned,
    Value<double>? pointsDiscount,
    Value<int?>? earnBahtPerPoint,
    Value<int?>? redeemBahtPerPoint,
    Value<String?>? customerGroup,
    Value<double>? promoDiscount,
    Value<String>? appliedPromotionsJson,
    Value<double>? subtotalAmount,
    Value<double>? lineManualDiscount,
    Value<double>? billManualDiscount,
    Value<double>? manualDiscount,
    Value<String?>? billManualDiscountReason,
    Value<String?>? manualDiscountApprovedByUid,
    Value<String?>? manualDiscountApprovedByName,
    Value<String?>? couponCode,
    Value<String?>? couponCampaignId,
    Value<String?>? couponName,
    Value<double>? couponDiscount,
    Value<String?>? receiptCouponCode,
    Value<String>? laundryJson,
    Value<String>? status,
    Value<DateTime>? createdAt,
    Value<String>? syncStatus,
    Value<DateTime?>? syncedAt,
    Value<int>? rowid,
  }) {
    return SalesCompanion(
      id: id ?? this.id,
      totalAmount: totalAmount ?? this.totalAmount,
      cashReceived: cashReceived ?? this.cashReceived,
      changeAmount: changeAmount ?? this.changeAmount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      vatRate: vatRate ?? this.vatRate,
      vatableAmount: vatableAmount ?? this.vatableAmount,
      vatAmount: vatAmount ?? this.vatAmount,
      exemptAmount: exemptAmount ?? this.exemptAmount,
      receiptNo: receiptNo ?? this.receiptNo,
      receiptSeq: receiptSeq ?? this.receiptSeq,
      customerId: customerId ?? this.customerId,
      customerCode: customerCode ?? this.customerCode,
      customerName: customerName ?? this.customerName,
      pointsRedeemed: pointsRedeemed ?? this.pointsRedeemed,
      pointsEarned: pointsEarned ?? this.pointsEarned,
      pointsDiscount: pointsDiscount ?? this.pointsDiscount,
      earnBahtPerPoint: earnBahtPerPoint ?? this.earnBahtPerPoint,
      redeemBahtPerPoint: redeemBahtPerPoint ?? this.redeemBahtPerPoint,
      customerGroup: customerGroup ?? this.customerGroup,
      promoDiscount: promoDiscount ?? this.promoDiscount,
      appliedPromotionsJson:
          appliedPromotionsJson ?? this.appliedPromotionsJson,
      subtotalAmount: subtotalAmount ?? this.subtotalAmount,
      lineManualDiscount: lineManualDiscount ?? this.lineManualDiscount,
      billManualDiscount: billManualDiscount ?? this.billManualDiscount,
      manualDiscount: manualDiscount ?? this.manualDiscount,
      billManualDiscountReason:
          billManualDiscountReason ?? this.billManualDiscountReason,
      manualDiscountApprovedByUid:
          manualDiscountApprovedByUid ?? this.manualDiscountApprovedByUid,
      manualDiscountApprovedByName:
          manualDiscountApprovedByName ?? this.manualDiscountApprovedByName,
      couponCode: couponCode ?? this.couponCode,
      couponCampaignId: couponCampaignId ?? this.couponCampaignId,
      couponName: couponName ?? this.couponName,
      couponDiscount: couponDiscount ?? this.couponDiscount,
      receiptCouponCode: receiptCouponCode ?? this.receiptCouponCode,
      laundryJson: laundryJson ?? this.laundryJson,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      syncStatus: syncStatus ?? this.syncStatus,
      syncedAt: syncedAt ?? this.syncedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (totalAmount.present) {
      map['total_amount'] = Variable<double>(totalAmount.value);
    }
    if (cashReceived.present) {
      map['cash_received'] = Variable<double>(cashReceived.value);
    }
    if (changeAmount.present) {
      map['change_amount'] = Variable<double>(changeAmount.value);
    }
    if (paymentMethod.present) {
      map['payment_method'] = Variable<String>(paymentMethod.value);
    }
    if (vatRate.present) {
      map['vat_rate'] = Variable<double>(vatRate.value);
    }
    if (vatableAmount.present) {
      map['vatable_amount'] = Variable<double>(vatableAmount.value);
    }
    if (vatAmount.present) {
      map['vat_amount'] = Variable<double>(vatAmount.value);
    }
    if (exemptAmount.present) {
      map['exempt_amount'] = Variable<double>(exemptAmount.value);
    }
    if (receiptNo.present) {
      map['receipt_no'] = Variable<String>(receiptNo.value);
    }
    if (receiptSeq.present) {
      map['receipt_seq'] = Variable<int>(receiptSeq.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (customerCode.present) {
      map['customer_code'] = Variable<String>(customerCode.value);
    }
    if (customerName.present) {
      map['customer_name'] = Variable<String>(customerName.value);
    }
    if (pointsRedeemed.present) {
      map['points_redeemed'] = Variable<int>(pointsRedeemed.value);
    }
    if (pointsEarned.present) {
      map['points_earned'] = Variable<int>(pointsEarned.value);
    }
    if (pointsDiscount.present) {
      map['points_discount'] = Variable<double>(pointsDiscount.value);
    }
    if (earnBahtPerPoint.present) {
      map['earn_baht_per_point'] = Variable<int>(earnBahtPerPoint.value);
    }
    if (redeemBahtPerPoint.present) {
      map['redeem_baht_per_point'] = Variable<int>(redeemBahtPerPoint.value);
    }
    if (customerGroup.present) {
      map['customer_group'] = Variable<String>(customerGroup.value);
    }
    if (promoDiscount.present) {
      map['promo_discount'] = Variable<double>(promoDiscount.value);
    }
    if (appliedPromotionsJson.present) {
      map['applied_promotions_json'] = Variable<String>(
        appliedPromotionsJson.value,
      );
    }
    if (subtotalAmount.present) {
      map['subtotal_amount'] = Variable<double>(subtotalAmount.value);
    }
    if (lineManualDiscount.present) {
      map['line_manual_discount'] = Variable<double>(lineManualDiscount.value);
    }
    if (billManualDiscount.present) {
      map['bill_manual_discount'] = Variable<double>(billManualDiscount.value);
    }
    if (manualDiscount.present) {
      map['manual_discount'] = Variable<double>(manualDiscount.value);
    }
    if (billManualDiscountReason.present) {
      map['bill_manual_discount_reason'] = Variable<String>(
        billManualDiscountReason.value,
      );
    }
    if (manualDiscountApprovedByUid.present) {
      map['manual_discount_approved_by_uid'] = Variable<String>(
        manualDiscountApprovedByUid.value,
      );
    }
    if (manualDiscountApprovedByName.present) {
      map['manual_discount_approved_by_name'] = Variable<String>(
        manualDiscountApprovedByName.value,
      );
    }
    if (couponCode.present) {
      map['coupon_code'] = Variable<String>(couponCode.value);
    }
    if (couponCampaignId.present) {
      map['coupon_campaign_id'] = Variable<String>(couponCampaignId.value);
    }
    if (couponName.present) {
      map['coupon_name'] = Variable<String>(couponName.value);
    }
    if (couponDiscount.present) {
      map['coupon_discount'] = Variable<double>(couponDiscount.value);
    }
    if (receiptCouponCode.present) {
      map['receipt_coupon_code'] = Variable<String>(receiptCouponCode.value);
    }
    if (laundryJson.present) {
      map['laundry_json'] = Variable<String>(laundryJson.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<DateTime>(syncedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SalesCompanion(')
          ..write('id: $id, ')
          ..write('totalAmount: $totalAmount, ')
          ..write('cashReceived: $cashReceived, ')
          ..write('changeAmount: $changeAmount, ')
          ..write('paymentMethod: $paymentMethod, ')
          ..write('vatRate: $vatRate, ')
          ..write('vatableAmount: $vatableAmount, ')
          ..write('vatAmount: $vatAmount, ')
          ..write('exemptAmount: $exemptAmount, ')
          ..write('receiptNo: $receiptNo, ')
          ..write('receiptSeq: $receiptSeq, ')
          ..write('customerId: $customerId, ')
          ..write('customerCode: $customerCode, ')
          ..write('customerName: $customerName, ')
          ..write('pointsRedeemed: $pointsRedeemed, ')
          ..write('pointsEarned: $pointsEarned, ')
          ..write('pointsDiscount: $pointsDiscount, ')
          ..write('earnBahtPerPoint: $earnBahtPerPoint, ')
          ..write('redeemBahtPerPoint: $redeemBahtPerPoint, ')
          ..write('customerGroup: $customerGroup, ')
          ..write('promoDiscount: $promoDiscount, ')
          ..write('appliedPromotionsJson: $appliedPromotionsJson, ')
          ..write('subtotalAmount: $subtotalAmount, ')
          ..write('lineManualDiscount: $lineManualDiscount, ')
          ..write('billManualDiscount: $billManualDiscount, ')
          ..write('manualDiscount: $manualDiscount, ')
          ..write('billManualDiscountReason: $billManualDiscountReason, ')
          ..write('manualDiscountApprovedByUid: $manualDiscountApprovedByUid, ')
          ..write(
            'manualDiscountApprovedByName: $manualDiscountApprovedByName, ',
          )
          ..write('couponCode: $couponCode, ')
          ..write('couponCampaignId: $couponCampaignId, ')
          ..write('couponName: $couponName, ')
          ..write('couponDiscount: $couponDiscount, ')
          ..write('receiptCouponCode: $receiptCouponCode, ')
          ..write('laundryJson: $laundryJson, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SaleItemsTable extends SaleItems
    with TableInfo<$SaleItemsTable, SaleItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SaleItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _saleIdMeta = const VerificationMeta('saleId');
  @override
  late final GeneratedColumn<String> saleId = GeneratedColumn<String>(
    'sale_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sales (id)',
    ),
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES products (id)',
    ),
  );
  static const VerificationMeta _productNameMeta = const VerificationMeta(
    'productName',
  );
  @override
  late final GeneratedColumn<String> productName = GeneratedColumn<String>(
    'product_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _barcodeMeta = const VerificationMeta(
    'barcode',
  );
  @override
  late final GeneratedColumn<String> barcode = GeneratedColumn<String>(
    'barcode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _unitPriceMeta = const VerificationMeta(
    'unitPrice',
  );
  @override
  late final GeneratedColumn<double> unitPrice = GeneratedColumn<double>(
    'unit_price',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<int> quantity = GeneratedColumn<int>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subtotalMeta = const VerificationMeta(
    'subtotal',
  );
  @override
  late final GeneratedColumn<double> subtotal = GeneratedColumn<double>(
    'subtotal',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _manualDiscountMeta = const VerificationMeta(
    'manualDiscount',
  );
  @override
  late final GeneratedColumn<double> manualDiscount = GeneratedColumn<double>(
    'manual_discount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _manualDiscountReasonMeta =
      const VerificationMeta('manualDiscountReason');
  @override
  late final GeneratedColumn<String> manualDiscountReason =
      GeneratedColumn<String>(
        'manual_discount_reason',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _manualDiscountKindMeta =
      const VerificationMeta('manualDiscountKind');
  @override
  late final GeneratedColumn<String> manualDiscountKind =
      GeneratedColumn<String>(
        'manual_discount_kind',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _manualDiscountValueMeta =
      const VerificationMeta('manualDiscountValue');
  @override
  late final GeneratedColumn<double> manualDiscountValue =
      GeneratedColumn<double>(
        'manual_discount_value',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  static const VerificationMeta _isVatableMeta = const VerificationMeta(
    'isVatable',
  );
  @override
  late final GeneratedColumn<bool> isVatable = GeneratedColumn<bool>(
    'is_vatable',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_vatable" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    saleId,
    productId,
    productName,
    barcode,
    unitPrice,
    quantity,
    subtotal,
    manualDiscount,
    manualDiscountReason,
    manualDiscountKind,
    manualDiscountValue,
    isVatable,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sale_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<SaleItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('sale_id')) {
      context.handle(
        _saleIdMeta,
        saleId.isAcceptableOrUnknown(data['sale_id']!, _saleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_saleIdMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    }
    if (data.containsKey('product_name')) {
      context.handle(
        _productNameMeta,
        productName.isAcceptableOrUnknown(
          data['product_name']!,
          _productNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_productNameMeta);
    }
    if (data.containsKey('barcode')) {
      context.handle(
        _barcodeMeta,
        barcode.isAcceptableOrUnknown(data['barcode']!, _barcodeMeta),
      );
    }
    if (data.containsKey('unit_price')) {
      context.handle(
        _unitPriceMeta,
        unitPrice.isAcceptableOrUnknown(data['unit_price']!, _unitPriceMeta),
      );
    } else if (isInserting) {
      context.missing(_unitPriceMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('subtotal')) {
      context.handle(
        _subtotalMeta,
        subtotal.isAcceptableOrUnknown(data['subtotal']!, _subtotalMeta),
      );
    } else if (isInserting) {
      context.missing(_subtotalMeta);
    }
    if (data.containsKey('manual_discount')) {
      context.handle(
        _manualDiscountMeta,
        manualDiscount.isAcceptableOrUnknown(
          data['manual_discount']!,
          _manualDiscountMeta,
        ),
      );
    }
    if (data.containsKey('manual_discount_reason')) {
      context.handle(
        _manualDiscountReasonMeta,
        manualDiscountReason.isAcceptableOrUnknown(
          data['manual_discount_reason']!,
          _manualDiscountReasonMeta,
        ),
      );
    }
    if (data.containsKey('manual_discount_kind')) {
      context.handle(
        _manualDiscountKindMeta,
        manualDiscountKind.isAcceptableOrUnknown(
          data['manual_discount_kind']!,
          _manualDiscountKindMeta,
        ),
      );
    }
    if (data.containsKey('manual_discount_value')) {
      context.handle(
        _manualDiscountValueMeta,
        manualDiscountValue.isAcceptableOrUnknown(
          data['manual_discount_value']!,
          _manualDiscountValueMeta,
        ),
      );
    }
    if (data.containsKey('is_vatable')) {
      context.handle(
        _isVatableMeta,
        isVatable.isAcceptableOrUnknown(data['is_vatable']!, _isVatableMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SaleItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SaleItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      saleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sale_id'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      ),
      productName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_name'],
      )!,
      barcode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}barcode'],
      ),
      unitPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}unit_price'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity'],
      )!,
      subtotal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}subtotal'],
      )!,
      manualDiscount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}manual_discount'],
      )!,
      manualDiscountReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}manual_discount_reason'],
      ),
      manualDiscountKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}manual_discount_kind'],
      ),
      manualDiscountValue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}manual_discount_value'],
      )!,
      isVatable: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_vatable'],
      )!,
    );
  }

  @override
  $SaleItemsTable createAlias(String alias) {
    return $SaleItemsTable(attachedDatabase, alias);
  }
}

class SaleItem extends DataClass implements Insertable<SaleItem> {
  final String id;
  final String saleId;
  final String? productId;
  final String productName;
  final String? barcode;
  final double unitPrice;
  final int quantity;
  final double subtotal;
  final double manualDiscount;
  final String? manualDiscountReason;
  final String? manualDiscountKind;
  final double manualDiscountValue;
  final bool isVatable;
  const SaleItem({
    required this.id,
    required this.saleId,
    this.productId,
    required this.productName,
    this.barcode,
    required this.unitPrice,
    required this.quantity,
    required this.subtotal,
    required this.manualDiscount,
    this.manualDiscountReason,
    this.manualDiscountKind,
    required this.manualDiscountValue,
    required this.isVatable,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['sale_id'] = Variable<String>(saleId);
    if (!nullToAbsent || productId != null) {
      map['product_id'] = Variable<String>(productId);
    }
    map['product_name'] = Variable<String>(productName);
    if (!nullToAbsent || barcode != null) {
      map['barcode'] = Variable<String>(barcode);
    }
    map['unit_price'] = Variable<double>(unitPrice);
    map['quantity'] = Variable<int>(quantity);
    map['subtotal'] = Variable<double>(subtotal);
    map['manual_discount'] = Variable<double>(manualDiscount);
    if (!nullToAbsent || manualDiscountReason != null) {
      map['manual_discount_reason'] = Variable<String>(manualDiscountReason);
    }
    if (!nullToAbsent || manualDiscountKind != null) {
      map['manual_discount_kind'] = Variable<String>(manualDiscountKind);
    }
    map['manual_discount_value'] = Variable<double>(manualDiscountValue);
    map['is_vatable'] = Variable<bool>(isVatable);
    return map;
  }

  SaleItemsCompanion toCompanion(bool nullToAbsent) {
    return SaleItemsCompanion(
      id: Value(id),
      saleId: Value(saleId),
      productId: productId == null && nullToAbsent
          ? const Value.absent()
          : Value(productId),
      productName: Value(productName),
      barcode: barcode == null && nullToAbsent
          ? const Value.absent()
          : Value(barcode),
      unitPrice: Value(unitPrice),
      quantity: Value(quantity),
      subtotal: Value(subtotal),
      manualDiscount: Value(manualDiscount),
      manualDiscountReason: manualDiscountReason == null && nullToAbsent
          ? const Value.absent()
          : Value(manualDiscountReason),
      manualDiscountKind: manualDiscountKind == null && nullToAbsent
          ? const Value.absent()
          : Value(manualDiscountKind),
      manualDiscountValue: Value(manualDiscountValue),
      isVatable: Value(isVatable),
    );
  }

  factory SaleItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SaleItem(
      id: serializer.fromJson<String>(json['id']),
      saleId: serializer.fromJson<String>(json['saleId']),
      productId: serializer.fromJson<String?>(json['productId']),
      productName: serializer.fromJson<String>(json['productName']),
      barcode: serializer.fromJson<String?>(json['barcode']),
      unitPrice: serializer.fromJson<double>(json['unitPrice']),
      quantity: serializer.fromJson<int>(json['quantity']),
      subtotal: serializer.fromJson<double>(json['subtotal']),
      manualDiscount: serializer.fromJson<double>(json['manualDiscount']),
      manualDiscountReason: serializer.fromJson<String?>(
        json['manualDiscountReason'],
      ),
      manualDiscountKind: serializer.fromJson<String?>(
        json['manualDiscountKind'],
      ),
      manualDiscountValue: serializer.fromJson<double>(
        json['manualDiscountValue'],
      ),
      isVatable: serializer.fromJson<bool>(json['isVatable']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'saleId': serializer.toJson<String>(saleId),
      'productId': serializer.toJson<String?>(productId),
      'productName': serializer.toJson<String>(productName),
      'barcode': serializer.toJson<String?>(barcode),
      'unitPrice': serializer.toJson<double>(unitPrice),
      'quantity': serializer.toJson<int>(quantity),
      'subtotal': serializer.toJson<double>(subtotal),
      'manualDiscount': serializer.toJson<double>(manualDiscount),
      'manualDiscountReason': serializer.toJson<String?>(manualDiscountReason),
      'manualDiscountKind': serializer.toJson<String?>(manualDiscountKind),
      'manualDiscountValue': serializer.toJson<double>(manualDiscountValue),
      'isVatable': serializer.toJson<bool>(isVatable),
    };
  }

  SaleItem copyWith({
    String? id,
    String? saleId,
    Value<String?> productId = const Value.absent(),
    String? productName,
    Value<String?> barcode = const Value.absent(),
    double? unitPrice,
    int? quantity,
    double? subtotal,
    double? manualDiscount,
    Value<String?> manualDiscountReason = const Value.absent(),
    Value<String?> manualDiscountKind = const Value.absent(),
    double? manualDiscountValue,
    bool? isVatable,
  }) => SaleItem(
    id: id ?? this.id,
    saleId: saleId ?? this.saleId,
    productId: productId.present ? productId.value : this.productId,
    productName: productName ?? this.productName,
    barcode: barcode.present ? barcode.value : this.barcode,
    unitPrice: unitPrice ?? this.unitPrice,
    quantity: quantity ?? this.quantity,
    subtotal: subtotal ?? this.subtotal,
    manualDiscount: manualDiscount ?? this.manualDiscount,
    manualDiscountReason: manualDiscountReason.present
        ? manualDiscountReason.value
        : this.manualDiscountReason,
    manualDiscountKind: manualDiscountKind.present
        ? manualDiscountKind.value
        : this.manualDiscountKind,
    manualDiscountValue: manualDiscountValue ?? this.manualDiscountValue,
    isVatable: isVatable ?? this.isVatable,
  );
  SaleItem copyWithCompanion(SaleItemsCompanion data) {
    return SaleItem(
      id: data.id.present ? data.id.value : this.id,
      saleId: data.saleId.present ? data.saleId.value : this.saleId,
      productId: data.productId.present ? data.productId.value : this.productId,
      productName: data.productName.present
          ? data.productName.value
          : this.productName,
      barcode: data.barcode.present ? data.barcode.value : this.barcode,
      unitPrice: data.unitPrice.present ? data.unitPrice.value : this.unitPrice,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      subtotal: data.subtotal.present ? data.subtotal.value : this.subtotal,
      manualDiscount: data.manualDiscount.present
          ? data.manualDiscount.value
          : this.manualDiscount,
      manualDiscountReason: data.manualDiscountReason.present
          ? data.manualDiscountReason.value
          : this.manualDiscountReason,
      manualDiscountKind: data.manualDiscountKind.present
          ? data.manualDiscountKind.value
          : this.manualDiscountKind,
      manualDiscountValue: data.manualDiscountValue.present
          ? data.manualDiscountValue.value
          : this.manualDiscountValue,
      isVatable: data.isVatable.present ? data.isVatable.value : this.isVatable,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SaleItem(')
          ..write('id: $id, ')
          ..write('saleId: $saleId, ')
          ..write('productId: $productId, ')
          ..write('productName: $productName, ')
          ..write('barcode: $barcode, ')
          ..write('unitPrice: $unitPrice, ')
          ..write('quantity: $quantity, ')
          ..write('subtotal: $subtotal, ')
          ..write('manualDiscount: $manualDiscount, ')
          ..write('manualDiscountReason: $manualDiscountReason, ')
          ..write('manualDiscountKind: $manualDiscountKind, ')
          ..write('manualDiscountValue: $manualDiscountValue, ')
          ..write('isVatable: $isVatable')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    saleId,
    productId,
    productName,
    barcode,
    unitPrice,
    quantity,
    subtotal,
    manualDiscount,
    manualDiscountReason,
    manualDiscountKind,
    manualDiscountValue,
    isVatable,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SaleItem &&
          other.id == this.id &&
          other.saleId == this.saleId &&
          other.productId == this.productId &&
          other.productName == this.productName &&
          other.barcode == this.barcode &&
          other.unitPrice == this.unitPrice &&
          other.quantity == this.quantity &&
          other.subtotal == this.subtotal &&
          other.manualDiscount == this.manualDiscount &&
          other.manualDiscountReason == this.manualDiscountReason &&
          other.manualDiscountKind == this.manualDiscountKind &&
          other.manualDiscountValue == this.manualDiscountValue &&
          other.isVatable == this.isVatable);
}

class SaleItemsCompanion extends UpdateCompanion<SaleItem> {
  final Value<String> id;
  final Value<String> saleId;
  final Value<String?> productId;
  final Value<String> productName;
  final Value<String?> barcode;
  final Value<double> unitPrice;
  final Value<int> quantity;
  final Value<double> subtotal;
  final Value<double> manualDiscount;
  final Value<String?> manualDiscountReason;
  final Value<String?> manualDiscountKind;
  final Value<double> manualDiscountValue;
  final Value<bool> isVatable;
  final Value<int> rowid;
  const SaleItemsCompanion({
    this.id = const Value.absent(),
    this.saleId = const Value.absent(),
    this.productId = const Value.absent(),
    this.productName = const Value.absent(),
    this.barcode = const Value.absent(),
    this.unitPrice = const Value.absent(),
    this.quantity = const Value.absent(),
    this.subtotal = const Value.absent(),
    this.manualDiscount = const Value.absent(),
    this.manualDiscountReason = const Value.absent(),
    this.manualDiscountKind = const Value.absent(),
    this.manualDiscountValue = const Value.absent(),
    this.isVatable = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SaleItemsCompanion.insert({
    required String id,
    required String saleId,
    this.productId = const Value.absent(),
    required String productName,
    this.barcode = const Value.absent(),
    required double unitPrice,
    required int quantity,
    required double subtotal,
    this.manualDiscount = const Value.absent(),
    this.manualDiscountReason = const Value.absent(),
    this.manualDiscountKind = const Value.absent(),
    this.manualDiscountValue = const Value.absent(),
    this.isVatable = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       saleId = Value(saleId),
       productName = Value(productName),
       unitPrice = Value(unitPrice),
       quantity = Value(quantity),
       subtotal = Value(subtotal);
  static Insertable<SaleItem> custom({
    Expression<String>? id,
    Expression<String>? saleId,
    Expression<String>? productId,
    Expression<String>? productName,
    Expression<String>? barcode,
    Expression<double>? unitPrice,
    Expression<int>? quantity,
    Expression<double>? subtotal,
    Expression<double>? manualDiscount,
    Expression<String>? manualDiscountReason,
    Expression<String>? manualDiscountKind,
    Expression<double>? manualDiscountValue,
    Expression<bool>? isVatable,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (saleId != null) 'sale_id': saleId,
      if (productId != null) 'product_id': productId,
      if (productName != null) 'product_name': productName,
      if (barcode != null) 'barcode': barcode,
      if (unitPrice != null) 'unit_price': unitPrice,
      if (quantity != null) 'quantity': quantity,
      if (subtotal != null) 'subtotal': subtotal,
      if (manualDiscount != null) 'manual_discount': manualDiscount,
      if (manualDiscountReason != null)
        'manual_discount_reason': manualDiscountReason,
      if (manualDiscountKind != null)
        'manual_discount_kind': manualDiscountKind,
      if (manualDiscountValue != null)
        'manual_discount_value': manualDiscountValue,
      if (isVatable != null) 'is_vatable': isVatable,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SaleItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? saleId,
    Value<String?>? productId,
    Value<String>? productName,
    Value<String?>? barcode,
    Value<double>? unitPrice,
    Value<int>? quantity,
    Value<double>? subtotal,
    Value<double>? manualDiscount,
    Value<String?>? manualDiscountReason,
    Value<String?>? manualDiscountKind,
    Value<double>? manualDiscountValue,
    Value<bool>? isVatable,
    Value<int>? rowid,
  }) {
    return SaleItemsCompanion(
      id: id ?? this.id,
      saleId: saleId ?? this.saleId,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      barcode: barcode ?? this.barcode,
      unitPrice: unitPrice ?? this.unitPrice,
      quantity: quantity ?? this.quantity,
      subtotal: subtotal ?? this.subtotal,
      manualDiscount: manualDiscount ?? this.manualDiscount,
      manualDiscountReason: manualDiscountReason ?? this.manualDiscountReason,
      manualDiscountKind: manualDiscountKind ?? this.manualDiscountKind,
      manualDiscountValue: manualDiscountValue ?? this.manualDiscountValue,
      isVatable: isVatable ?? this.isVatable,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (saleId.present) {
      map['sale_id'] = Variable<String>(saleId.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (productName.present) {
      map['product_name'] = Variable<String>(productName.value);
    }
    if (barcode.present) {
      map['barcode'] = Variable<String>(barcode.value);
    }
    if (unitPrice.present) {
      map['unit_price'] = Variable<double>(unitPrice.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (subtotal.present) {
      map['subtotal'] = Variable<double>(subtotal.value);
    }
    if (manualDiscount.present) {
      map['manual_discount'] = Variable<double>(manualDiscount.value);
    }
    if (manualDiscountReason.present) {
      map['manual_discount_reason'] = Variable<String>(
        manualDiscountReason.value,
      );
    }
    if (manualDiscountKind.present) {
      map['manual_discount_kind'] = Variable<String>(manualDiscountKind.value);
    }
    if (manualDiscountValue.present) {
      map['manual_discount_value'] = Variable<double>(
        manualDiscountValue.value,
      );
    }
    if (isVatable.present) {
      map['is_vatable'] = Variable<bool>(isVatable.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SaleItemsCompanion(')
          ..write('id: $id, ')
          ..write('saleId: $saleId, ')
          ..write('productId: $productId, ')
          ..write('productName: $productName, ')
          ..write('barcode: $barcode, ')
          ..write('unitPrice: $unitPrice, ')
          ..write('quantity: $quantity, ')
          ..write('subtotal: $subtotal, ')
          ..write('manualDiscount: $manualDiscount, ')
          ..write('manualDiscountReason: $manualDiscountReason, ')
          ..write('manualDiscountKind: $manualDiscountKind, ')
          ..write('manualDiscountValue: $manualDiscountValue, ')
          ..write('isVatable: $isVatable, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StockMovementsTable extends StockMovements
    with TableInfo<$StockMovementsTable, StockMovement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StockMovementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES products (id)',
    ),
  );
  static const VerificationMeta _quantityDeltaMeta = const VerificationMeta(
    'quantityDelta',
  );
  @override
  late final GeneratedColumn<int> quantityDelta = GeneratedColumn<int>(
    'quantity_delta',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _referenceTypeMeta = const VerificationMeta(
    'referenceType',
  );
  @override
  late final GeneratedColumn<String> referenceType = GeneratedColumn<String>(
    'reference_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _referenceIdMeta = const VerificationMeta(
    'referenceId',
  );
  @override
  late final GeneratedColumn<String> referenceId = GeneratedColumn<String>(
    'reference_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _batchIdMeta = const VerificationMeta(
    'batchId',
  );
  @override
  late final GeneratedColumn<String> batchId = GeneratedColumn<String>(
    'batch_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES product_batches (id)',
    ),
  );
  static const VerificationMeta _locationIdMeta = const VerificationMeta(
    'locationId',
  );
  @override
  late final GeneratedColumn<String> locationId = GeneratedColumn<String>(
    'location_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES storage_locations (id)',
    ),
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
    productId,
    quantityDelta,
    referenceType,
    referenceId,
    batchId,
    locationId,
    note,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stock_movements';
  @override
  VerificationContext validateIntegrity(
    Insertable<StockMovement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('quantity_delta')) {
      context.handle(
        _quantityDeltaMeta,
        quantityDelta.isAcceptableOrUnknown(
          data['quantity_delta']!,
          _quantityDeltaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_quantityDeltaMeta);
    }
    if (data.containsKey('reference_type')) {
      context.handle(
        _referenceTypeMeta,
        referenceType.isAcceptableOrUnknown(
          data['reference_type']!,
          _referenceTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_referenceTypeMeta);
    }
    if (data.containsKey('reference_id')) {
      context.handle(
        _referenceIdMeta,
        referenceId.isAcceptableOrUnknown(
          data['reference_id']!,
          _referenceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_referenceIdMeta);
    }
    if (data.containsKey('batch_id')) {
      context.handle(
        _batchIdMeta,
        batchId.isAcceptableOrUnknown(data['batch_id']!, _batchIdMeta),
      );
    }
    if (data.containsKey('location_id')) {
      context.handle(
        _locationIdMeta,
        locationId.isAcceptableOrUnknown(data['location_id']!, _locationIdMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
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
  StockMovement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StockMovement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      )!,
      quantityDelta: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity_delta'],
      )!,
      referenceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference_type'],
      )!,
      referenceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference_id'],
      )!,
      batchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}batch_id'],
      ),
      locationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location_id'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $StockMovementsTable createAlias(String alias) {
    return $StockMovementsTable(attachedDatabase, alias);
  }
}

class StockMovement extends DataClass implements Insertable<StockMovement> {
  final String id;
  final String productId;
  final int quantityDelta;
  final String referenceType;
  final String referenceId;
  final String? batchId;
  final String? locationId;
  final String? note;
  final DateTime createdAt;
  const StockMovement({
    required this.id,
    required this.productId,
    required this.quantityDelta,
    required this.referenceType,
    required this.referenceId,
    this.batchId,
    this.locationId,
    this.note,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['product_id'] = Variable<String>(productId);
    map['quantity_delta'] = Variable<int>(quantityDelta);
    map['reference_type'] = Variable<String>(referenceType);
    map['reference_id'] = Variable<String>(referenceId);
    if (!nullToAbsent || batchId != null) {
      map['batch_id'] = Variable<String>(batchId);
    }
    if (!nullToAbsent || locationId != null) {
      map['location_id'] = Variable<String>(locationId);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  StockMovementsCompanion toCompanion(bool nullToAbsent) {
    return StockMovementsCompanion(
      id: Value(id),
      productId: Value(productId),
      quantityDelta: Value(quantityDelta),
      referenceType: Value(referenceType),
      referenceId: Value(referenceId),
      batchId: batchId == null && nullToAbsent
          ? const Value.absent()
          : Value(batchId),
      locationId: locationId == null && nullToAbsent
          ? const Value.absent()
          : Value(locationId),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdAt: Value(createdAt),
    );
  }

  factory StockMovement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StockMovement(
      id: serializer.fromJson<String>(json['id']),
      productId: serializer.fromJson<String>(json['productId']),
      quantityDelta: serializer.fromJson<int>(json['quantityDelta']),
      referenceType: serializer.fromJson<String>(json['referenceType']),
      referenceId: serializer.fromJson<String>(json['referenceId']),
      batchId: serializer.fromJson<String?>(json['batchId']),
      locationId: serializer.fromJson<String?>(json['locationId']),
      note: serializer.fromJson<String?>(json['note']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'productId': serializer.toJson<String>(productId),
      'quantityDelta': serializer.toJson<int>(quantityDelta),
      'referenceType': serializer.toJson<String>(referenceType),
      'referenceId': serializer.toJson<String>(referenceId),
      'batchId': serializer.toJson<String?>(batchId),
      'locationId': serializer.toJson<String?>(locationId),
      'note': serializer.toJson<String?>(note),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  StockMovement copyWith({
    String? id,
    String? productId,
    int? quantityDelta,
    String? referenceType,
    String? referenceId,
    Value<String?> batchId = const Value.absent(),
    Value<String?> locationId = const Value.absent(),
    Value<String?> note = const Value.absent(),
    DateTime? createdAt,
  }) => StockMovement(
    id: id ?? this.id,
    productId: productId ?? this.productId,
    quantityDelta: quantityDelta ?? this.quantityDelta,
    referenceType: referenceType ?? this.referenceType,
    referenceId: referenceId ?? this.referenceId,
    batchId: batchId.present ? batchId.value : this.batchId,
    locationId: locationId.present ? locationId.value : this.locationId,
    note: note.present ? note.value : this.note,
    createdAt: createdAt ?? this.createdAt,
  );
  StockMovement copyWithCompanion(StockMovementsCompanion data) {
    return StockMovement(
      id: data.id.present ? data.id.value : this.id,
      productId: data.productId.present ? data.productId.value : this.productId,
      quantityDelta: data.quantityDelta.present
          ? data.quantityDelta.value
          : this.quantityDelta,
      referenceType: data.referenceType.present
          ? data.referenceType.value
          : this.referenceType,
      referenceId: data.referenceId.present
          ? data.referenceId.value
          : this.referenceId,
      batchId: data.batchId.present ? data.batchId.value : this.batchId,
      locationId: data.locationId.present
          ? data.locationId.value
          : this.locationId,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StockMovement(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('quantityDelta: $quantityDelta, ')
          ..write('referenceType: $referenceType, ')
          ..write('referenceId: $referenceId, ')
          ..write('batchId: $batchId, ')
          ..write('locationId: $locationId, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    productId,
    quantityDelta,
    referenceType,
    referenceId,
    batchId,
    locationId,
    note,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StockMovement &&
          other.id == this.id &&
          other.productId == this.productId &&
          other.quantityDelta == this.quantityDelta &&
          other.referenceType == this.referenceType &&
          other.referenceId == this.referenceId &&
          other.batchId == this.batchId &&
          other.locationId == this.locationId &&
          other.note == this.note &&
          other.createdAt == this.createdAt);
}

class StockMovementsCompanion extends UpdateCompanion<StockMovement> {
  final Value<String> id;
  final Value<String> productId;
  final Value<int> quantityDelta;
  final Value<String> referenceType;
  final Value<String> referenceId;
  final Value<String?> batchId;
  final Value<String?> locationId;
  final Value<String?> note;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const StockMovementsCompanion({
    this.id = const Value.absent(),
    this.productId = const Value.absent(),
    this.quantityDelta = const Value.absent(),
    this.referenceType = const Value.absent(),
    this.referenceId = const Value.absent(),
    this.batchId = const Value.absent(),
    this.locationId = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StockMovementsCompanion.insert({
    required String id,
    required String productId,
    required int quantityDelta,
    required String referenceType,
    required String referenceId,
    this.batchId = const Value.absent(),
    this.locationId = const Value.absent(),
    this.note = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       productId = Value(productId),
       quantityDelta = Value(quantityDelta),
       referenceType = Value(referenceType),
       referenceId = Value(referenceId),
       createdAt = Value(createdAt);
  static Insertable<StockMovement> custom({
    Expression<String>? id,
    Expression<String>? productId,
    Expression<int>? quantityDelta,
    Expression<String>? referenceType,
    Expression<String>? referenceId,
    Expression<String>? batchId,
    Expression<String>? locationId,
    Expression<String>? note,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (productId != null) 'product_id': productId,
      if (quantityDelta != null) 'quantity_delta': quantityDelta,
      if (referenceType != null) 'reference_type': referenceType,
      if (referenceId != null) 'reference_id': referenceId,
      if (batchId != null) 'batch_id': batchId,
      if (locationId != null) 'location_id': locationId,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StockMovementsCompanion copyWith({
    Value<String>? id,
    Value<String>? productId,
    Value<int>? quantityDelta,
    Value<String>? referenceType,
    Value<String>? referenceId,
    Value<String?>? batchId,
    Value<String?>? locationId,
    Value<String?>? note,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return StockMovementsCompanion(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      quantityDelta: quantityDelta ?? this.quantityDelta,
      referenceType: referenceType ?? this.referenceType,
      referenceId: referenceId ?? this.referenceId,
      batchId: batchId ?? this.batchId,
      locationId: locationId ?? this.locationId,
      note: note ?? this.note,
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
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (quantityDelta.present) {
      map['quantity_delta'] = Variable<int>(quantityDelta.value);
    }
    if (referenceType.present) {
      map['reference_type'] = Variable<String>(referenceType.value);
    }
    if (referenceId.present) {
      map['reference_id'] = Variable<String>(referenceId.value);
    }
    if (batchId.present) {
      map['batch_id'] = Variable<String>(batchId.value);
    }
    if (locationId.present) {
      map['location_id'] = Variable<String>(locationId.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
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
    return (StringBuffer('StockMovementsCompanion(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('quantityDelta: $quantityDelta, ')
          ..write('referenceType: $referenceType, ')
          ..write('referenceId: $referenceId, ')
          ..write('batchId: $batchId, ')
          ..write('locationId: $locationId, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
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
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
    entityType,
    entityId,
    payload,
    createdAt,
    retryCount,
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
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
        _entityTypeMeta,
        entityType.isAcceptableOrUnknown(data['entity_type']!, _entityTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('retry_count')) {
      context.handle(
        _retryCountMeta,
        retryCount.isAcceptableOrUnknown(data['retry_count']!, _retryCountMeta),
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
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      entityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_type'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      retryCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}retry_count'],
      )!,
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
  final String id;
  final String entityType;
  final String entityId;
  final String payload;
  final DateTime createdAt;
  final int retryCount;
  final String? lastError;
  const SyncOutboxData({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.payload,
    required this.createdAt,
    required this.retryCount,
    this.lastError,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['payload'] = Variable<String>(payload);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['retry_count'] = Variable<int>(retryCount);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    return map;
  }

  SyncOutboxCompanion toCompanion(bool nullToAbsent) {
    return SyncOutboxCompanion(
      id: Value(id),
      entityType: Value(entityType),
      entityId: Value(entityId),
      payload: Value(payload),
      createdAt: Value(createdAt),
      retryCount: Value(retryCount),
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
      id: serializer.fromJson<String>(json['id']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      payload: serializer.fromJson<String>(json['payload']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      retryCount: serializer.fromJson<int>(json['retryCount']),
      lastError: serializer.fromJson<String?>(json['lastError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'payload': serializer.toJson<String>(payload),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'retryCount': serializer.toJson<int>(retryCount),
      'lastError': serializer.toJson<String?>(lastError),
    };
  }

  SyncOutboxData copyWith({
    String? id,
    String? entityType,
    String? entityId,
    String? payload,
    DateTime? createdAt,
    int? retryCount,
    Value<String?> lastError = const Value.absent(),
  }) => SyncOutboxData(
    id: id ?? this.id,
    entityType: entityType ?? this.entityType,
    entityId: entityId ?? this.entityId,
    payload: payload ?? this.payload,
    createdAt: createdAt ?? this.createdAt,
    retryCount: retryCount ?? this.retryCount,
    lastError: lastError.present ? lastError.value : this.lastError,
  );
  SyncOutboxData copyWithCompanion(SyncOutboxCompanion data) {
    return SyncOutboxData(
      id: data.id.present ? data.id.value : this.id,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      payload: data.payload.present ? data.payload.value : this.payload,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      retryCount: data.retryCount.present
          ? data.retryCount.value
          : this.retryCount,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxData(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt, ')
          ..write('retryCount: $retryCount, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    entityType,
    entityId,
    payload,
    createdAt,
    retryCount,
    lastError,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncOutboxData &&
          other.id == this.id &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.payload == this.payload &&
          other.createdAt == this.createdAt &&
          other.retryCount == this.retryCount &&
          other.lastError == this.lastError);
}

class SyncOutboxCompanion extends UpdateCompanion<SyncOutboxData> {
  final Value<String> id;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<String> payload;
  final Value<DateTime> createdAt;
  final Value<int> retryCount;
  final Value<String?> lastError;
  final Value<int> rowid;
  const SyncOutboxCompanion({
    this.id = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.payload = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.lastError = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncOutboxCompanion.insert({
    required String id,
    required String entityType,
    required String entityId,
    required String payload,
    required DateTime createdAt,
    this.retryCount = const Value.absent(),
    this.lastError = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       entityType = Value(entityType),
       entityId = Value(entityId),
       payload = Value(payload),
       createdAt = Value(createdAt);
  static Insertable<SyncOutboxData> custom({
    Expression<String>? id,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? payload,
    Expression<DateTime>? createdAt,
    Expression<int>? retryCount,
    Expression<String>? lastError,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (payload != null) 'payload': payload,
      if (createdAt != null) 'created_at': createdAt,
      if (retryCount != null) 'retry_count': retryCount,
      if (lastError != null) 'last_error': lastError,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncOutboxCompanion copyWith({
    Value<String>? id,
    Value<String>? entityType,
    Value<String>? entityId,
    Value<String>? payload,
    Value<DateTime>? createdAt,
    Value<int>? retryCount,
    Value<String?>? lastError,
    Value<int>? rowid,
  }) {
    return SyncOutboxCompanion(
      id: id ?? this.id,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      payload: payload ?? this.payload,
      createdAt: createdAt ?? this.createdAt,
      retryCount: retryCount ?? this.retryCount,
      lastError: lastError ?? this.lastError,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxCompanion(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt, ')
          ..write('retryCount: $retryCount, ')
          ..write('lastError: $lastError, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncLogsTable extends SyncLogs with TableInfo<$SyncLogsTable, SyncLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _finishedAtMeta = const VerificationMeta(
    'finishedAt',
  );
  @override
  late final GeneratedColumn<DateTime> finishedAt = GeneratedColumn<DateTime>(
    'finished_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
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
  static const VerificationMeta _didPullMeta = const VerificationMeta(
    'didPull',
  );
  @override
  late final GeneratedColumn<bool> didPull = GeneratedColumn<bool>(
    'did_pull',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("did_pull" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  static const VerificationMeta _pushedSummaryJsonMeta = const VerificationMeta(
    'pushedSummaryJson',
  );
  @override
  late final GeneratedColumn<String> pushedSummaryJson =
      GeneratedColumn<String>(
        'pushed_summary_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _failedCountMeta = const VerificationMeta(
    'failedCount',
  );
  @override
  late final GeneratedColumn<int> failedCount = GeneratedColumn<int>(
    'failed_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _errorMessageMeta = const VerificationMeta(
    'errorMessage',
  );
  @override
  late final GeneratedColumn<String> errorMessage = GeneratedColumn<String>(
    'error_message',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    startedAt,
    finishedAt,
    trigger,
    didPull,
    status,
    pushedSummaryJson,
    failedCount,
    errorMessage,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('finished_at')) {
      context.handle(
        _finishedAtMeta,
        finishedAt.isAcceptableOrUnknown(data['finished_at']!, _finishedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_finishedAtMeta);
    }
    if (data.containsKey('trigger')) {
      context.handle(
        _triggerMeta,
        trigger.isAcceptableOrUnknown(data['trigger']!, _triggerMeta),
      );
    } else if (isInserting) {
      context.missing(_triggerMeta);
    }
    if (data.containsKey('did_pull')) {
      context.handle(
        _didPullMeta,
        didPull.isAcceptableOrUnknown(data['did_pull']!, _didPullMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('pushed_summary_json')) {
      context.handle(
        _pushedSummaryJsonMeta,
        pushedSummaryJson.isAcceptableOrUnknown(
          data['pushed_summary_json']!,
          _pushedSummaryJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_pushedSummaryJsonMeta);
    }
    if (data.containsKey('failed_count')) {
      context.handle(
        _failedCountMeta,
        failedCount.isAcceptableOrUnknown(
          data['failed_count']!,
          _failedCountMeta,
        ),
      );
    }
    if (data.containsKey('error_message')) {
      context.handle(
        _errorMessageMeta,
        errorMessage.isAcceptableOrUnknown(
          data['error_message']!,
          _errorMessageMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      finishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}finished_at'],
      )!,
      trigger: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trigger'],
      )!,
      didPull: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}did_pull'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      pushedSummaryJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pushed_summary_json'],
      )!,
      failedCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}failed_count'],
      )!,
      errorMessage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_message'],
      ),
    );
  }

  @override
  $SyncLogsTable createAlias(String alias) {
    return $SyncLogsTable(attachedDatabase, alias);
  }
}

class SyncLog extends DataClass implements Insertable<SyncLog> {
  final String id;
  final DateTime startedAt;
  final DateTime finishedAt;

  /// `all` หรือ bucket id เช่น `products`, `sales`
  final String trigger;
  final bool didPull;

  /// `success` | `failure`
  final String status;

  /// JSON map: entityType → count ที่ push สำเร็จ เช่น `{"sale":2,"product":1}`
  final String pushedSummaryJson;
  final int failedCount;
  final String? errorMessage;
  const SyncLog({
    required this.id,
    required this.startedAt,
    required this.finishedAt,
    required this.trigger,
    required this.didPull,
    required this.status,
    required this.pushedSummaryJson,
    required this.failedCount,
    this.errorMessage,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['started_at'] = Variable<DateTime>(startedAt);
    map['finished_at'] = Variable<DateTime>(finishedAt);
    map['trigger'] = Variable<String>(trigger);
    map['did_pull'] = Variable<bool>(didPull);
    map['status'] = Variable<String>(status);
    map['pushed_summary_json'] = Variable<String>(pushedSummaryJson);
    map['failed_count'] = Variable<int>(failedCount);
    if (!nullToAbsent || errorMessage != null) {
      map['error_message'] = Variable<String>(errorMessage);
    }
    return map;
  }

  SyncLogsCompanion toCompanion(bool nullToAbsent) {
    return SyncLogsCompanion(
      id: Value(id),
      startedAt: Value(startedAt),
      finishedAt: Value(finishedAt),
      trigger: Value(trigger),
      didPull: Value(didPull),
      status: Value(status),
      pushedSummaryJson: Value(pushedSummaryJson),
      failedCount: Value(failedCount),
      errorMessage: errorMessage == null && nullToAbsent
          ? const Value.absent()
          : Value(errorMessage),
    );
  }

  factory SyncLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncLog(
      id: serializer.fromJson<String>(json['id']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      finishedAt: serializer.fromJson<DateTime>(json['finishedAt']),
      trigger: serializer.fromJson<String>(json['trigger']),
      didPull: serializer.fromJson<bool>(json['didPull']),
      status: serializer.fromJson<String>(json['status']),
      pushedSummaryJson: serializer.fromJson<String>(json['pushedSummaryJson']),
      failedCount: serializer.fromJson<int>(json['failedCount']),
      errorMessage: serializer.fromJson<String?>(json['errorMessage']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'finishedAt': serializer.toJson<DateTime>(finishedAt),
      'trigger': serializer.toJson<String>(trigger),
      'didPull': serializer.toJson<bool>(didPull),
      'status': serializer.toJson<String>(status),
      'pushedSummaryJson': serializer.toJson<String>(pushedSummaryJson),
      'failedCount': serializer.toJson<int>(failedCount),
      'errorMessage': serializer.toJson<String?>(errorMessage),
    };
  }

  SyncLog copyWith({
    String? id,
    DateTime? startedAt,
    DateTime? finishedAt,
    String? trigger,
    bool? didPull,
    String? status,
    String? pushedSummaryJson,
    int? failedCount,
    Value<String?> errorMessage = const Value.absent(),
  }) => SyncLog(
    id: id ?? this.id,
    startedAt: startedAt ?? this.startedAt,
    finishedAt: finishedAt ?? this.finishedAt,
    trigger: trigger ?? this.trigger,
    didPull: didPull ?? this.didPull,
    status: status ?? this.status,
    pushedSummaryJson: pushedSummaryJson ?? this.pushedSummaryJson,
    failedCount: failedCount ?? this.failedCount,
    errorMessage: errorMessage.present ? errorMessage.value : this.errorMessage,
  );
  SyncLog copyWithCompanion(SyncLogsCompanion data) {
    return SyncLog(
      id: data.id.present ? data.id.value : this.id,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      finishedAt: data.finishedAt.present
          ? data.finishedAt.value
          : this.finishedAt,
      trigger: data.trigger.present ? data.trigger.value : this.trigger,
      didPull: data.didPull.present ? data.didPull.value : this.didPull,
      status: data.status.present ? data.status.value : this.status,
      pushedSummaryJson: data.pushedSummaryJson.present
          ? data.pushedSummaryJson.value
          : this.pushedSummaryJson,
      failedCount: data.failedCount.present
          ? data.failedCount.value
          : this.failedCount,
      errorMessage: data.errorMessage.present
          ? data.errorMessage.value
          : this.errorMessage,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncLog(')
          ..write('id: $id, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('trigger: $trigger, ')
          ..write('didPull: $didPull, ')
          ..write('status: $status, ')
          ..write('pushedSummaryJson: $pushedSummaryJson, ')
          ..write('failedCount: $failedCount, ')
          ..write('errorMessage: $errorMessage')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    startedAt,
    finishedAt,
    trigger,
    didPull,
    status,
    pushedSummaryJson,
    failedCount,
    errorMessage,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncLog &&
          other.id == this.id &&
          other.startedAt == this.startedAt &&
          other.finishedAt == this.finishedAt &&
          other.trigger == this.trigger &&
          other.didPull == this.didPull &&
          other.status == this.status &&
          other.pushedSummaryJson == this.pushedSummaryJson &&
          other.failedCount == this.failedCount &&
          other.errorMessage == this.errorMessage);
}

class SyncLogsCompanion extends UpdateCompanion<SyncLog> {
  final Value<String> id;
  final Value<DateTime> startedAt;
  final Value<DateTime> finishedAt;
  final Value<String> trigger;
  final Value<bool> didPull;
  final Value<String> status;
  final Value<String> pushedSummaryJson;
  final Value<int> failedCount;
  final Value<String?> errorMessage;
  final Value<int> rowid;
  const SyncLogsCompanion({
    this.id = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.finishedAt = const Value.absent(),
    this.trigger = const Value.absent(),
    this.didPull = const Value.absent(),
    this.status = const Value.absent(),
    this.pushedSummaryJson = const Value.absent(),
    this.failedCount = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncLogsCompanion.insert({
    required String id,
    required DateTime startedAt,
    required DateTime finishedAt,
    required String trigger,
    this.didPull = const Value.absent(),
    required String status,
    required String pushedSummaryJson,
    this.failedCount = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       startedAt = Value(startedAt),
       finishedAt = Value(finishedAt),
       trigger = Value(trigger),
       status = Value(status),
       pushedSummaryJson = Value(pushedSummaryJson);
  static Insertable<SyncLog> custom({
    Expression<String>? id,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? finishedAt,
    Expression<String>? trigger,
    Expression<bool>? didPull,
    Expression<String>? status,
    Expression<String>? pushedSummaryJson,
    Expression<int>? failedCount,
    Expression<String>? errorMessage,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (startedAt != null) 'started_at': startedAt,
      if (finishedAt != null) 'finished_at': finishedAt,
      if (trigger != null) 'trigger': trigger,
      if (didPull != null) 'did_pull': didPull,
      if (status != null) 'status': status,
      if (pushedSummaryJson != null) 'pushed_summary_json': pushedSummaryJson,
      if (failedCount != null) 'failed_count': failedCount,
      if (errorMessage != null) 'error_message': errorMessage,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncLogsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? startedAt,
    Value<DateTime>? finishedAt,
    Value<String>? trigger,
    Value<bool>? didPull,
    Value<String>? status,
    Value<String>? pushedSummaryJson,
    Value<int>? failedCount,
    Value<String?>? errorMessage,
    Value<int>? rowid,
  }) {
    return SyncLogsCompanion(
      id: id ?? this.id,
      startedAt: startedAt ?? this.startedAt,
      finishedAt: finishedAt ?? this.finishedAt,
      trigger: trigger ?? this.trigger,
      didPull: didPull ?? this.didPull,
      status: status ?? this.status,
      pushedSummaryJson: pushedSummaryJson ?? this.pushedSummaryJson,
      failedCount: failedCount ?? this.failedCount,
      errorMessage: errorMessage ?? this.errorMessage,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (finishedAt.present) {
      map['finished_at'] = Variable<DateTime>(finishedAt.value);
    }
    if (trigger.present) {
      map['trigger'] = Variable<String>(trigger.value);
    }
    if (didPull.present) {
      map['did_pull'] = Variable<bool>(didPull.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (pushedSummaryJson.present) {
      map['pushed_summary_json'] = Variable<String>(pushedSummaryJson.value);
    }
    if (failedCount.present) {
      map['failed_count'] = Variable<int>(failedCount.value);
    }
    if (errorMessage.present) {
      map['error_message'] = Variable<String>(errorMessage.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncLogsCompanion(')
          ..write('id: $id, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('trigger: $trigger, ')
          ..write('didPull: $didPull, ')
          ..write('status: $status, ')
          ..write('pushedSummaryJson: $pushedSummaryJson, ')
          ..write('failedCount: $failedCount, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncHistoryItemsTable extends SyncHistoryItems
    with TableInfo<$SyncHistoryItemsTable, SyncHistoryItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncHistoryItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bucketIdMeta = const VerificationMeta(
    'bucketId',
  );
  @override
  late final GeneratedColumn<String> bucketId = GeneratedColumn<String>(
    'bucket_id',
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
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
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
  static const VerificationMeta _subtitleMeta = const VerificationMeta(
    'subtitle',
  );
  @override
  late final GeneratedColumn<String> subtitle = GeneratedColumn<String>(
    'subtitle',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _directionMeta = const VerificationMeta(
    'direction',
  );
  @override
  late final GeneratedColumn<String> direction = GeneratedColumn<String>(
    'direction',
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
  static const VerificationMeta _errorMessageMeta = const VerificationMeta(
    'errorMessage',
  );
  @override
  late final GeneratedColumn<String> errorMessage = GeneratedColumn<String>(
    'error_message',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncedAtMeta = const VerificationMeta(
    'syncedAt',
  );
  @override
  late final GeneratedColumn<DateTime> syncedAt = GeneratedColumn<DateTime>(
    'synced_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    bucketId,
    entityType,
    entityId,
    title,
    subtitle,
    direction,
    status,
    errorMessage,
    syncedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_history_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncHistoryItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('bucket_id')) {
      context.handle(
        _bucketIdMeta,
        bucketId.isAcceptableOrUnknown(data['bucket_id']!, _bucketIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bucketIdMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
        _entityTypeMeta,
        entityType.isAcceptableOrUnknown(data['entity_type']!, _entityTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('subtitle')) {
      context.handle(
        _subtitleMeta,
        subtitle.isAcceptableOrUnknown(data['subtitle']!, _subtitleMeta),
      );
    }
    if (data.containsKey('direction')) {
      context.handle(
        _directionMeta,
        direction.isAcceptableOrUnknown(data['direction']!, _directionMeta),
      );
    } else if (isInserting) {
      context.missing(_directionMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('error_message')) {
      context.handle(
        _errorMessageMeta,
        errorMessage.isAcceptableOrUnknown(
          data['error_message']!,
          _errorMessageMeta,
        ),
      );
    }
    if (data.containsKey('synced_at')) {
      context.handle(
        _syncedAtMeta,
        syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_syncedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncHistoryItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncHistoryItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      bucketId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bucket_id'],
      )!,
      entityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_type'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      subtitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subtitle'],
      ),
      direction: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}direction'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      errorMessage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_message'],
      ),
      syncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}synced_at'],
      )!,
    );
  }

  @override
  $SyncHistoryItemsTable createAlias(String alias) {
    return $SyncHistoryItemsTable(attachedDatabase, alias);
  }
}

class SyncHistoryItem extends DataClass implements Insertable<SyncHistoryItem> {
  final String id;

  /// Matches `SyncEntityBucket.id` (e.g. `products`, `categories`, `sales`).
  final String bucketId;

  /// Entity type (e.g. `product`, `product_stock`, `category`, `sale`).
  final String entityType;
  final String entityId;

  /// Human-readable name (e.g. product name, category name, bill id).
  final String title;
  final String? subtitle;

  /// `push` | `pull`
  final String direction;

  /// `success` | `failure`
  final String status;
  final String? errorMessage;
  final DateTime syncedAt;
  const SyncHistoryItem({
    required this.id,
    required this.bucketId,
    required this.entityType,
    required this.entityId,
    required this.title,
    this.subtitle,
    required this.direction,
    required this.status,
    this.errorMessage,
    required this.syncedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['bucket_id'] = Variable<String>(bucketId);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || subtitle != null) {
      map['subtitle'] = Variable<String>(subtitle);
    }
    map['direction'] = Variable<String>(direction);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || errorMessage != null) {
      map['error_message'] = Variable<String>(errorMessage);
    }
    map['synced_at'] = Variable<DateTime>(syncedAt);
    return map;
  }

  SyncHistoryItemsCompanion toCompanion(bool nullToAbsent) {
    return SyncHistoryItemsCompanion(
      id: Value(id),
      bucketId: Value(bucketId),
      entityType: Value(entityType),
      entityId: Value(entityId),
      title: Value(title),
      subtitle: subtitle == null && nullToAbsent
          ? const Value.absent()
          : Value(subtitle),
      direction: Value(direction),
      status: Value(status),
      errorMessage: errorMessage == null && nullToAbsent
          ? const Value.absent()
          : Value(errorMessage),
      syncedAt: Value(syncedAt),
    );
  }

  factory SyncHistoryItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncHistoryItem(
      id: serializer.fromJson<String>(json['id']),
      bucketId: serializer.fromJson<String>(json['bucketId']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      title: serializer.fromJson<String>(json['title']),
      subtitle: serializer.fromJson<String?>(json['subtitle']),
      direction: serializer.fromJson<String>(json['direction']),
      status: serializer.fromJson<String>(json['status']),
      errorMessage: serializer.fromJson<String?>(json['errorMessage']),
      syncedAt: serializer.fromJson<DateTime>(json['syncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'bucketId': serializer.toJson<String>(bucketId),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'title': serializer.toJson<String>(title),
      'subtitle': serializer.toJson<String?>(subtitle),
      'direction': serializer.toJson<String>(direction),
      'status': serializer.toJson<String>(status),
      'errorMessage': serializer.toJson<String?>(errorMessage),
      'syncedAt': serializer.toJson<DateTime>(syncedAt),
    };
  }

  SyncHistoryItem copyWith({
    String? id,
    String? bucketId,
    String? entityType,
    String? entityId,
    String? title,
    Value<String?> subtitle = const Value.absent(),
    String? direction,
    String? status,
    Value<String?> errorMessage = const Value.absent(),
    DateTime? syncedAt,
  }) => SyncHistoryItem(
    id: id ?? this.id,
    bucketId: bucketId ?? this.bucketId,
    entityType: entityType ?? this.entityType,
    entityId: entityId ?? this.entityId,
    title: title ?? this.title,
    subtitle: subtitle.present ? subtitle.value : this.subtitle,
    direction: direction ?? this.direction,
    status: status ?? this.status,
    errorMessage: errorMessage.present ? errorMessage.value : this.errorMessage,
    syncedAt: syncedAt ?? this.syncedAt,
  );
  SyncHistoryItem copyWithCompanion(SyncHistoryItemsCompanion data) {
    return SyncHistoryItem(
      id: data.id.present ? data.id.value : this.id,
      bucketId: data.bucketId.present ? data.bucketId.value : this.bucketId,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      title: data.title.present ? data.title.value : this.title,
      subtitle: data.subtitle.present ? data.subtitle.value : this.subtitle,
      direction: data.direction.present ? data.direction.value : this.direction,
      status: data.status.present ? data.status.value : this.status,
      errorMessage: data.errorMessage.present
          ? data.errorMessage.value
          : this.errorMessage,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncHistoryItem(')
          ..write('id: $id, ')
          ..write('bucketId: $bucketId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('title: $title, ')
          ..write('subtitle: $subtitle, ')
          ..write('direction: $direction, ')
          ..write('status: $status, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('syncedAt: $syncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    bucketId,
    entityType,
    entityId,
    title,
    subtitle,
    direction,
    status,
    errorMessage,
    syncedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncHistoryItem &&
          other.id == this.id &&
          other.bucketId == this.bucketId &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.title == this.title &&
          other.subtitle == this.subtitle &&
          other.direction == this.direction &&
          other.status == this.status &&
          other.errorMessage == this.errorMessage &&
          other.syncedAt == this.syncedAt);
}

class SyncHistoryItemsCompanion extends UpdateCompanion<SyncHistoryItem> {
  final Value<String> id;
  final Value<String> bucketId;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<String> title;
  final Value<String?> subtitle;
  final Value<String> direction;
  final Value<String> status;
  final Value<String?> errorMessage;
  final Value<DateTime> syncedAt;
  final Value<int> rowid;
  const SyncHistoryItemsCompanion({
    this.id = const Value.absent(),
    this.bucketId = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.title = const Value.absent(),
    this.subtitle = const Value.absent(),
    this.direction = const Value.absent(),
    this.status = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncHistoryItemsCompanion.insert({
    required String id,
    required String bucketId,
    required String entityType,
    required String entityId,
    required String title,
    this.subtitle = const Value.absent(),
    required String direction,
    required String status,
    this.errorMessage = const Value.absent(),
    required DateTime syncedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       bucketId = Value(bucketId),
       entityType = Value(entityType),
       entityId = Value(entityId),
       title = Value(title),
       direction = Value(direction),
       status = Value(status),
       syncedAt = Value(syncedAt);
  static Insertable<SyncHistoryItem> custom({
    Expression<String>? id,
    Expression<String>? bucketId,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? title,
    Expression<String>? subtitle,
    Expression<String>? direction,
    Expression<String>? status,
    Expression<String>? errorMessage,
    Expression<DateTime>? syncedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bucketId != null) 'bucket_id': bucketId,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (title != null) 'title': title,
      if (subtitle != null) 'subtitle': subtitle,
      if (direction != null) 'direction': direction,
      if (status != null) 'status': status,
      if (errorMessage != null) 'error_message': errorMessage,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncHistoryItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? bucketId,
    Value<String>? entityType,
    Value<String>? entityId,
    Value<String>? title,
    Value<String?>? subtitle,
    Value<String>? direction,
    Value<String>? status,
    Value<String?>? errorMessage,
    Value<DateTime>? syncedAt,
    Value<int>? rowid,
  }) {
    return SyncHistoryItemsCompanion(
      id: id ?? this.id,
      bucketId: bucketId ?? this.bucketId,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      direction: direction ?? this.direction,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      syncedAt: syncedAt ?? this.syncedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (bucketId.present) {
      map['bucket_id'] = Variable<String>(bucketId.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (subtitle.present) {
      map['subtitle'] = Variable<String>(subtitle.value);
    }
    if (direction.present) {
      map['direction'] = Variable<String>(direction.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (errorMessage.present) {
      map['error_message'] = Variable<String>(errorMessage.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<DateTime>(syncedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncHistoryItemsCompanion(')
          ..write('id: $id, ')
          ..write('bucketId: $bucketId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('title: $title, ')
          ..write('subtitle: $subtitle, ')
          ..write('direction: $direction, ')
          ..write('status: $status, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StaffTable extends Staff with TableInfo<$StaffTable, StaffData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StaffTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _pinHashMeta = const VerificationMeta(
    'pinHash',
  );
  @override
  late final GeneratedColumn<String> pinHash = GeneratedColumn<String>(
    'pin_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
    name,
    pinHash,
    role,
    isActive,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'staff';
  @override
  VerificationContext validateIntegrity(
    Insertable<StaffData> instance, {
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
    if (data.containsKey('pin_hash')) {
      context.handle(
        _pinHashMeta,
        pinHash.isAcceptableOrUnknown(data['pin_hash']!, _pinHashMeta),
      );
    } else if (isInserting) {
      context.missing(_pinHashMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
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
  StaffData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StaffData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      pinHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pin_hash'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $StaffTable createAlias(String alias) {
    return $StaffTable(attachedDatabase, alias);
  }
}

class StaffData extends DataClass implements Insertable<StaffData> {
  final String id;
  final String name;
  final String pinHash;
  final String role;
  final bool isActive;
  final DateTime createdAt;
  const StaffData({
    required this.id,
    required this.name,
    required this.pinHash,
    required this.role,
    required this.isActive,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['pin_hash'] = Variable<String>(pinHash);
    map['role'] = Variable<String>(role);
    map['is_active'] = Variable<bool>(isActive);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  StaffCompanion toCompanion(bool nullToAbsent) {
    return StaffCompanion(
      id: Value(id),
      name: Value(name),
      pinHash: Value(pinHash),
      role: Value(role),
      isActive: Value(isActive),
      createdAt: Value(createdAt),
    );
  }

  factory StaffData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StaffData(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      pinHash: serializer.fromJson<String>(json['pinHash']),
      role: serializer.fromJson<String>(json['role']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'pinHash': serializer.toJson<String>(pinHash),
      'role': serializer.toJson<String>(role),
      'isActive': serializer.toJson<bool>(isActive),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  StaffData copyWith({
    String? id,
    String? name,
    String? pinHash,
    String? role,
    bool? isActive,
    DateTime? createdAt,
  }) => StaffData(
    id: id ?? this.id,
    name: name ?? this.name,
    pinHash: pinHash ?? this.pinHash,
    role: role ?? this.role,
    isActive: isActive ?? this.isActive,
    createdAt: createdAt ?? this.createdAt,
  );
  StaffData copyWithCompanion(StaffCompanion data) {
    return StaffData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      pinHash: data.pinHash.present ? data.pinHash.value : this.pinHash,
      role: data.role.present ? data.role.value : this.role,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StaffData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('pinHash: $pinHash, ')
          ..write('role: $role, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, pinHash, role, isActive, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StaffData &&
          other.id == this.id &&
          other.name == this.name &&
          other.pinHash == this.pinHash &&
          other.role == this.role &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt);
}

class StaffCompanion extends UpdateCompanion<StaffData> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> pinHash;
  final Value<String> role;
  final Value<bool> isActive;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const StaffCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.pinHash = const Value.absent(),
    this.role = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StaffCompanion.insert({
    required String id,
    required String name,
    required String pinHash,
    required String role,
    this.isActive = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       pinHash = Value(pinHash),
       role = Value(role),
       createdAt = Value(createdAt);
  static Insertable<StaffData> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? pinHash,
    Expression<String>? role,
    Expression<bool>? isActive,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (pinHash != null) 'pin_hash': pinHash,
      if (role != null) 'role': role,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StaffCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? pinHash,
    Value<String>? role,
    Value<bool>? isActive,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return StaffCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      pinHash: pinHash ?? this.pinHash,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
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
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (pinHash.present) {
      map['pin_hash'] = Variable<String>(pinHash.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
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
    return (StringBuffer('StaffCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('pinHash: $pinHash, ')
          ..write('role: $role, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CustomersTable extends Customers
    with TableInfo<$CustomersTable, Customer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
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
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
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
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
  static const VerificationMeta _pointsBalanceMeta = const VerificationMeta(
    'pointsBalance',
  );
  @override
  late final GeneratedColumn<int> pointsBalance = GeneratedColumn<int>(
    'points_balance',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _customerGroupMeta = const VerificationMeta(
    'customerGroup',
  );
  @override
  late final GeneratedColumn<String> customerGroup = GeneratedColumn<String>(
    'customer_group',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('general'),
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
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    code,
    name,
    phone,
    email,
    note,
    isActive,
    pointsBalance,
    customerGroup,
    createdAt,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'customers';
  @override
  VerificationContext validateIntegrity(
    Insertable<Customer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    } else if (isInserting) {
      context.missing(_phoneMeta);
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('points_balance')) {
      context.handle(
        _pointsBalanceMeta,
        pointsBalance.isAcceptableOrUnknown(
          data['points_balance']!,
          _pointsBalanceMeta,
        ),
      );
    }
    if (data.containsKey('customer_group')) {
      context.handle(
        _customerGroupMeta,
        customerGroup.isAcceptableOrUnknown(
          data['customer_group']!,
          _customerGroupMeta,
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Customer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Customer(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      )!,
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      pointsBalance: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}points_balance'],
      )!,
      customerGroup: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_group'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $CustomersTable createAlias(String alias) {
    return $CustomersTable(attachedDatabase, alias);
  }
}

class Customer extends DataClass implements Insertable<Customer> {
  final String id;
  final String code;
  final String name;
  final String phone;
  final String? email;
  final String note;
  final bool isActive;
  final int pointsBalance;
  final String customerGroup;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String syncStatus;
  const Customer({
    required this.id,
    required this.code,
    required this.name,
    required this.phone,
    this.email,
    required this.note,
    required this.isActive,
    required this.pointsBalance,
    required this.customerGroup,
    required this.createdAt,
    required this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['code'] = Variable<String>(code);
    map['name'] = Variable<String>(name);
    map['phone'] = Variable<String>(phone);
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    map['note'] = Variable<String>(note);
    map['is_active'] = Variable<bool>(isActive);
    map['points_balance'] = Variable<int>(pointsBalance);
    map['customer_group'] = Variable<String>(customerGroup);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  CustomersCompanion toCompanion(bool nullToAbsent) {
    return CustomersCompanion(
      id: Value(id),
      code: Value(code),
      name: Value(name),
      phone: Value(phone),
      email: email == null && nullToAbsent
          ? const Value.absent()
          : Value(email),
      note: Value(note),
      isActive: Value(isActive),
      pointsBalance: Value(pointsBalance),
      customerGroup: Value(customerGroup),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory Customer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Customer(
      id: serializer.fromJson<String>(json['id']),
      code: serializer.fromJson<String>(json['code']),
      name: serializer.fromJson<String>(json['name']),
      phone: serializer.fromJson<String>(json['phone']),
      email: serializer.fromJson<String?>(json['email']),
      note: serializer.fromJson<String>(json['note']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      pointsBalance: serializer.fromJson<int>(json['pointsBalance']),
      customerGroup: serializer.fromJson<String>(json['customerGroup']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'code': serializer.toJson<String>(code),
      'name': serializer.toJson<String>(name),
      'phone': serializer.toJson<String>(phone),
      'email': serializer.toJson<String?>(email),
      'note': serializer.toJson<String>(note),
      'isActive': serializer.toJson<bool>(isActive),
      'pointsBalance': serializer.toJson<int>(pointsBalance),
      'customerGroup': serializer.toJson<String>(customerGroup),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  Customer copyWith({
    String? id,
    String? code,
    String? name,
    String? phone,
    Value<String?> email = const Value.absent(),
    String? note,
    bool? isActive,
    int? pointsBalance,
    String? customerGroup,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? syncStatus,
  }) => Customer(
    id: id ?? this.id,
    code: code ?? this.code,
    name: name ?? this.name,
    phone: phone ?? this.phone,
    email: email.present ? email.value : this.email,
    note: note ?? this.note,
    isActive: isActive ?? this.isActive,
    pointsBalance: pointsBalance ?? this.pointsBalance,
    customerGroup: customerGroup ?? this.customerGroup,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  Customer copyWithCompanion(CustomersCompanion data) {
    return Customer(
      id: data.id.present ? data.id.value : this.id,
      code: data.code.present ? data.code.value : this.code,
      name: data.name.present ? data.name.value : this.name,
      phone: data.phone.present ? data.phone.value : this.phone,
      email: data.email.present ? data.email.value : this.email,
      note: data.note.present ? data.note.value : this.note,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      pointsBalance: data.pointsBalance.present
          ? data.pointsBalance.value
          : this.pointsBalance,
      customerGroup: data.customerGroup.present
          ? data.customerGroup.value
          : this.customerGroup,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Customer(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('email: $email, ')
          ..write('note: $note, ')
          ..write('isActive: $isActive, ')
          ..write('pointsBalance: $pointsBalance, ')
          ..write('customerGroup: $customerGroup, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    code,
    name,
    phone,
    email,
    note,
    isActive,
    pointsBalance,
    customerGroup,
    createdAt,
    updatedAt,
    syncStatus,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Customer &&
          other.id == this.id &&
          other.code == this.code &&
          other.name == this.name &&
          other.phone == this.phone &&
          other.email == this.email &&
          other.note == this.note &&
          other.isActive == this.isActive &&
          other.pointsBalance == this.pointsBalance &&
          other.customerGroup == this.customerGroup &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class CustomersCompanion extends UpdateCompanion<Customer> {
  final Value<String> id;
  final Value<String> code;
  final Value<String> name;
  final Value<String> phone;
  final Value<String?> email;
  final Value<String> note;
  final Value<bool> isActive;
  final Value<int> pointsBalance;
  final Value<String> customerGroup;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const CustomersCompanion({
    this.id = const Value.absent(),
    this.code = const Value.absent(),
    this.name = const Value.absent(),
    this.phone = const Value.absent(),
    this.email = const Value.absent(),
    this.note = const Value.absent(),
    this.isActive = const Value.absent(),
    this.pointsBalance = const Value.absent(),
    this.customerGroup = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomersCompanion.insert({
    required String id,
    required String code,
    required String name,
    required String phone,
    this.email = const Value.absent(),
    this.note = const Value.absent(),
    this.isActive = const Value.absent(),
    this.pointsBalance = const Value.absent(),
    this.customerGroup = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       code = Value(code),
       name = Value(name),
       phone = Value(phone),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Customer> custom({
    Expression<String>? id,
    Expression<String>? code,
    Expression<String>? name,
    Expression<String>? phone,
    Expression<String>? email,
    Expression<String>? note,
    Expression<bool>? isActive,
    Expression<int>? pointsBalance,
    Expression<String>? customerGroup,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (code != null) 'code': code,
      if (name != null) 'name': name,
      if (phone != null) 'phone': phone,
      if (email != null) 'email': email,
      if (note != null) 'note': note,
      if (isActive != null) 'is_active': isActive,
      if (pointsBalance != null) 'points_balance': pointsBalance,
      if (customerGroup != null) 'customer_group': customerGroup,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomersCompanion copyWith({
    Value<String>? id,
    Value<String>? code,
    Value<String>? name,
    Value<String>? phone,
    Value<String?>? email,
    Value<String>? note,
    Value<bool>? isActive,
    Value<int>? pointsBalance,
    Value<String>? customerGroup,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return CustomersCompanion(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      note: note ?? this.note,
      isActive: isActive ?? this.isActive,
      pointsBalance: pointsBalance ?? this.pointsBalance,
      customerGroup: customerGroup ?? this.customerGroup,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (pointsBalance.present) {
      map['points_balance'] = Variable<int>(pointsBalance.value);
    }
    if (customerGroup.present) {
      map['customer_group'] = Variable<String>(customerGroup.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomersCompanion(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('email: $email, ')
          ..write('note: $note, ')
          ..write('isActive: $isActive, ')
          ..write('pointsBalance: $pointsBalance, ')
          ..write('customerGroup: $customerGroup, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LoyaltySettingsTable extends LoyaltySettings
    with TableInfo<$LoyaltySettingsTable, LoyaltySetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LoyaltySettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _earnEnabledMeta = const VerificationMeta(
    'earnEnabled',
  );
  @override
  late final GeneratedColumn<bool> earnEnabled = GeneratedColumn<bool>(
    'earn_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("earn_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _earnBahtPerPointMeta = const VerificationMeta(
    'earnBahtPerPoint',
  );
  @override
  late final GeneratedColumn<int> earnBahtPerPoint = GeneratedColumn<int>(
    'earn_baht_per_point',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(25),
  );
  static const VerificationMeta _redeemEnabledMeta = const VerificationMeta(
    'redeemEnabled',
  );
  @override
  late final GeneratedColumn<bool> redeemEnabled = GeneratedColumn<bool>(
    'redeem_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("redeem_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _redeemBahtPerPointMeta =
      const VerificationMeta('redeemBahtPerPoint');
  @override
  late final GeneratedColumn<int> redeemBahtPerPoint = GeneratedColumn<int>(
    'redeem_baht_per_point',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('synced'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    earnEnabled,
    earnBahtPerPoint,
    redeemEnabled,
    redeemBahtPerPoint,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'loyalty_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<LoyaltySetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('earn_enabled')) {
      context.handle(
        _earnEnabledMeta,
        earnEnabled.isAcceptableOrUnknown(
          data['earn_enabled']!,
          _earnEnabledMeta,
        ),
      );
    }
    if (data.containsKey('earn_baht_per_point')) {
      context.handle(
        _earnBahtPerPointMeta,
        earnBahtPerPoint.isAcceptableOrUnknown(
          data['earn_baht_per_point']!,
          _earnBahtPerPointMeta,
        ),
      );
    }
    if (data.containsKey('redeem_enabled')) {
      context.handle(
        _redeemEnabledMeta,
        redeemEnabled.isAcceptableOrUnknown(
          data['redeem_enabled']!,
          _redeemEnabledMeta,
        ),
      );
    }
    if (data.containsKey('redeem_baht_per_point')) {
      context.handle(
        _redeemBahtPerPointMeta,
        redeemBahtPerPoint.isAcceptableOrUnknown(
          data['redeem_baht_per_point']!,
          _redeemBahtPerPointMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LoyaltySetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LoyaltySetting(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      earnEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}earn_enabled'],
      )!,
      earnBahtPerPoint: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}earn_baht_per_point'],
      )!,
      redeemEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}redeem_enabled'],
      )!,
      redeemBahtPerPoint: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}redeem_baht_per_point'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $LoyaltySettingsTable createAlias(String alias) {
    return $LoyaltySettingsTable(attachedDatabase, alias);
  }
}

class LoyaltySetting extends DataClass implements Insertable<LoyaltySetting> {
  final String id;
  final bool earnEnabled;
  final int earnBahtPerPoint;
  final bool redeemEnabled;
  final int redeemBahtPerPoint;
  final DateTime? updatedAt;
  final String syncStatus;
  const LoyaltySetting({
    required this.id,
    required this.earnEnabled,
    required this.earnBahtPerPoint,
    required this.redeemEnabled,
    required this.redeemBahtPerPoint,
    this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['earn_enabled'] = Variable<bool>(earnEnabled);
    map['earn_baht_per_point'] = Variable<int>(earnBahtPerPoint);
    map['redeem_enabled'] = Variable<bool>(redeemEnabled);
    map['redeem_baht_per_point'] = Variable<int>(redeemBahtPerPoint);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  LoyaltySettingsCompanion toCompanion(bool nullToAbsent) {
    return LoyaltySettingsCompanion(
      id: Value(id),
      earnEnabled: Value(earnEnabled),
      earnBahtPerPoint: Value(earnBahtPerPoint),
      redeemEnabled: Value(redeemEnabled),
      redeemBahtPerPoint: Value(redeemBahtPerPoint),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory LoyaltySetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LoyaltySetting(
      id: serializer.fromJson<String>(json['id']),
      earnEnabled: serializer.fromJson<bool>(json['earnEnabled']),
      earnBahtPerPoint: serializer.fromJson<int>(json['earnBahtPerPoint']),
      redeemEnabled: serializer.fromJson<bool>(json['redeemEnabled']),
      redeemBahtPerPoint: serializer.fromJson<int>(json['redeemBahtPerPoint']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'earnEnabled': serializer.toJson<bool>(earnEnabled),
      'earnBahtPerPoint': serializer.toJson<int>(earnBahtPerPoint),
      'redeemEnabled': serializer.toJson<bool>(redeemEnabled),
      'redeemBahtPerPoint': serializer.toJson<int>(redeemBahtPerPoint),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  LoyaltySetting copyWith({
    String? id,
    bool? earnEnabled,
    int? earnBahtPerPoint,
    bool? redeemEnabled,
    int? redeemBahtPerPoint,
    Value<DateTime?> updatedAt = const Value.absent(),
    String? syncStatus,
  }) => LoyaltySetting(
    id: id ?? this.id,
    earnEnabled: earnEnabled ?? this.earnEnabled,
    earnBahtPerPoint: earnBahtPerPoint ?? this.earnBahtPerPoint,
    redeemEnabled: redeemEnabled ?? this.redeemEnabled,
    redeemBahtPerPoint: redeemBahtPerPoint ?? this.redeemBahtPerPoint,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  LoyaltySetting copyWithCompanion(LoyaltySettingsCompanion data) {
    return LoyaltySetting(
      id: data.id.present ? data.id.value : this.id,
      earnEnabled: data.earnEnabled.present
          ? data.earnEnabled.value
          : this.earnEnabled,
      earnBahtPerPoint: data.earnBahtPerPoint.present
          ? data.earnBahtPerPoint.value
          : this.earnBahtPerPoint,
      redeemEnabled: data.redeemEnabled.present
          ? data.redeemEnabled.value
          : this.redeemEnabled,
      redeemBahtPerPoint: data.redeemBahtPerPoint.present
          ? data.redeemBahtPerPoint.value
          : this.redeemBahtPerPoint,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LoyaltySetting(')
          ..write('id: $id, ')
          ..write('earnEnabled: $earnEnabled, ')
          ..write('earnBahtPerPoint: $earnBahtPerPoint, ')
          ..write('redeemEnabled: $redeemEnabled, ')
          ..write('redeemBahtPerPoint: $redeemBahtPerPoint, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    earnEnabled,
    earnBahtPerPoint,
    redeemEnabled,
    redeemBahtPerPoint,
    updatedAt,
    syncStatus,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LoyaltySetting &&
          other.id == this.id &&
          other.earnEnabled == this.earnEnabled &&
          other.earnBahtPerPoint == this.earnBahtPerPoint &&
          other.redeemEnabled == this.redeemEnabled &&
          other.redeemBahtPerPoint == this.redeemBahtPerPoint &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class LoyaltySettingsCompanion extends UpdateCompanion<LoyaltySetting> {
  final Value<String> id;
  final Value<bool> earnEnabled;
  final Value<int> earnBahtPerPoint;
  final Value<bool> redeemEnabled;
  final Value<int> redeemBahtPerPoint;
  final Value<DateTime?> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const LoyaltySettingsCompanion({
    this.id = const Value.absent(),
    this.earnEnabled = const Value.absent(),
    this.earnBahtPerPoint = const Value.absent(),
    this.redeemEnabled = const Value.absent(),
    this.redeemBahtPerPoint = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LoyaltySettingsCompanion.insert({
    required String id,
    this.earnEnabled = const Value.absent(),
    this.earnBahtPerPoint = const Value.absent(),
    this.redeemEnabled = const Value.absent(),
    this.redeemBahtPerPoint = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<LoyaltySetting> custom({
    Expression<String>? id,
    Expression<bool>? earnEnabled,
    Expression<int>? earnBahtPerPoint,
    Expression<bool>? redeemEnabled,
    Expression<int>? redeemBahtPerPoint,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (earnEnabled != null) 'earn_enabled': earnEnabled,
      if (earnBahtPerPoint != null) 'earn_baht_per_point': earnBahtPerPoint,
      if (redeemEnabled != null) 'redeem_enabled': redeemEnabled,
      if (redeemBahtPerPoint != null)
        'redeem_baht_per_point': redeemBahtPerPoint,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LoyaltySettingsCompanion copyWith({
    Value<String>? id,
    Value<bool>? earnEnabled,
    Value<int>? earnBahtPerPoint,
    Value<bool>? redeemEnabled,
    Value<int>? redeemBahtPerPoint,
    Value<DateTime?>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return LoyaltySettingsCompanion(
      id: id ?? this.id,
      earnEnabled: earnEnabled ?? this.earnEnabled,
      earnBahtPerPoint: earnBahtPerPoint ?? this.earnBahtPerPoint,
      redeemEnabled: redeemEnabled ?? this.redeemEnabled,
      redeemBahtPerPoint: redeemBahtPerPoint ?? this.redeemBahtPerPoint,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (earnEnabled.present) {
      map['earn_enabled'] = Variable<bool>(earnEnabled.value);
    }
    if (earnBahtPerPoint.present) {
      map['earn_baht_per_point'] = Variable<int>(earnBahtPerPoint.value);
    }
    if (redeemEnabled.present) {
      map['redeem_enabled'] = Variable<bool>(redeemEnabled.value);
    }
    if (redeemBahtPerPoint.present) {
      map['redeem_baht_per_point'] = Variable<int>(redeemBahtPerPoint.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LoyaltySettingsCompanion(')
          ..write('id: $id, ')
          ..write('earnEnabled: $earnEnabled, ')
          ..write('earnBahtPerPoint: $earnBahtPerPoint, ')
          ..write('redeemEnabled: $redeemEnabled, ')
          ..write('redeemBahtPerPoint: $redeemBahtPerPoint, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ManualDiscountSettingsTable extends ManualDiscountSettings
    with TableInfo<$ManualDiscountSettingsTable, ManualDiscountSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ManualDiscountSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _requireReasonMeta = const VerificationMeta(
    'requireReason',
  );
  @override
  late final GeneratedColumn<bool> requireReason = GeneratedColumn<bool>(
    'require_reason',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("require_reason" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _cashierMaxLineMeta = const VerificationMeta(
    'cashierMaxLine',
  );
  @override
  late final GeneratedColumn<double> cashierMaxLine = GeneratedColumn<double>(
    'cashier_max_line',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(20),
  );
  static const VerificationMeta _cashierMaxBillMeta = const VerificationMeta(
    'cashierMaxBill',
  );
  @override
  late final GeneratedColumn<double> cashierMaxBill = GeneratedColumn<double>(
    'cashier_max_bill',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(50),
  );
  static const VerificationMeta _cashierMaxTotalMeta = const VerificationMeta(
    'cashierMaxTotal',
  );
  @override
  late final GeneratedColumn<double> cashierMaxTotal = GeneratedColumn<double>(
    'cashier_max_total',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(50),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('synced'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    enabled,
    requireReason,
    cashierMaxLine,
    cashierMaxBill,
    cashierMaxTotal,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'manual_discount_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<ManualDiscountSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('require_reason')) {
      context.handle(
        _requireReasonMeta,
        requireReason.isAcceptableOrUnknown(
          data['require_reason']!,
          _requireReasonMeta,
        ),
      );
    }
    if (data.containsKey('cashier_max_line')) {
      context.handle(
        _cashierMaxLineMeta,
        cashierMaxLine.isAcceptableOrUnknown(
          data['cashier_max_line']!,
          _cashierMaxLineMeta,
        ),
      );
    }
    if (data.containsKey('cashier_max_bill')) {
      context.handle(
        _cashierMaxBillMeta,
        cashierMaxBill.isAcceptableOrUnknown(
          data['cashier_max_bill']!,
          _cashierMaxBillMeta,
        ),
      );
    }
    if (data.containsKey('cashier_max_total')) {
      context.handle(
        _cashierMaxTotalMeta,
        cashierMaxTotal.isAcceptableOrUnknown(
          data['cashier_max_total']!,
          _cashierMaxTotalMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ManualDiscountSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ManualDiscountSetting(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      requireReason: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}require_reason'],
      )!,
      cashierMaxLine: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cashier_max_line'],
      )!,
      cashierMaxBill: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cashier_max_bill'],
      )!,
      cashierMaxTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cashier_max_total'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $ManualDiscountSettingsTable createAlias(String alias) {
    return $ManualDiscountSettingsTable(attachedDatabase, alias);
  }
}

class ManualDiscountSetting extends DataClass
    implements Insertable<ManualDiscountSetting> {
  final String id;
  final bool enabled;
  final bool requireReason;
  final double cashierMaxLine;
  final double cashierMaxBill;
  final double cashierMaxTotal;
  final DateTime? updatedAt;
  final String syncStatus;
  const ManualDiscountSetting({
    required this.id,
    required this.enabled,
    required this.requireReason,
    required this.cashierMaxLine,
    required this.cashierMaxBill,
    required this.cashierMaxTotal,
    this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['enabled'] = Variable<bool>(enabled);
    map['require_reason'] = Variable<bool>(requireReason);
    map['cashier_max_line'] = Variable<double>(cashierMaxLine);
    map['cashier_max_bill'] = Variable<double>(cashierMaxBill);
    map['cashier_max_total'] = Variable<double>(cashierMaxTotal);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  ManualDiscountSettingsCompanion toCompanion(bool nullToAbsent) {
    return ManualDiscountSettingsCompanion(
      id: Value(id),
      enabled: Value(enabled),
      requireReason: Value(requireReason),
      cashierMaxLine: Value(cashierMaxLine),
      cashierMaxBill: Value(cashierMaxBill),
      cashierMaxTotal: Value(cashierMaxTotal),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory ManualDiscountSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ManualDiscountSetting(
      id: serializer.fromJson<String>(json['id']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      requireReason: serializer.fromJson<bool>(json['requireReason']),
      cashierMaxLine: serializer.fromJson<double>(json['cashierMaxLine']),
      cashierMaxBill: serializer.fromJson<double>(json['cashierMaxBill']),
      cashierMaxTotal: serializer.fromJson<double>(json['cashierMaxTotal']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'enabled': serializer.toJson<bool>(enabled),
      'requireReason': serializer.toJson<bool>(requireReason),
      'cashierMaxLine': serializer.toJson<double>(cashierMaxLine),
      'cashierMaxBill': serializer.toJson<double>(cashierMaxBill),
      'cashierMaxTotal': serializer.toJson<double>(cashierMaxTotal),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  ManualDiscountSetting copyWith({
    String? id,
    bool? enabled,
    bool? requireReason,
    double? cashierMaxLine,
    double? cashierMaxBill,
    double? cashierMaxTotal,
    Value<DateTime?> updatedAt = const Value.absent(),
    String? syncStatus,
  }) => ManualDiscountSetting(
    id: id ?? this.id,
    enabled: enabled ?? this.enabled,
    requireReason: requireReason ?? this.requireReason,
    cashierMaxLine: cashierMaxLine ?? this.cashierMaxLine,
    cashierMaxBill: cashierMaxBill ?? this.cashierMaxBill,
    cashierMaxTotal: cashierMaxTotal ?? this.cashierMaxTotal,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  ManualDiscountSetting copyWithCompanion(
    ManualDiscountSettingsCompanion data,
  ) {
    return ManualDiscountSetting(
      id: data.id.present ? data.id.value : this.id,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      requireReason: data.requireReason.present
          ? data.requireReason.value
          : this.requireReason,
      cashierMaxLine: data.cashierMaxLine.present
          ? data.cashierMaxLine.value
          : this.cashierMaxLine,
      cashierMaxBill: data.cashierMaxBill.present
          ? data.cashierMaxBill.value
          : this.cashierMaxBill,
      cashierMaxTotal: data.cashierMaxTotal.present
          ? data.cashierMaxTotal.value
          : this.cashierMaxTotal,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ManualDiscountSetting(')
          ..write('id: $id, ')
          ..write('enabled: $enabled, ')
          ..write('requireReason: $requireReason, ')
          ..write('cashierMaxLine: $cashierMaxLine, ')
          ..write('cashierMaxBill: $cashierMaxBill, ')
          ..write('cashierMaxTotal: $cashierMaxTotal, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    enabled,
    requireReason,
    cashierMaxLine,
    cashierMaxBill,
    cashierMaxTotal,
    updatedAt,
    syncStatus,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ManualDiscountSetting &&
          other.id == this.id &&
          other.enabled == this.enabled &&
          other.requireReason == this.requireReason &&
          other.cashierMaxLine == this.cashierMaxLine &&
          other.cashierMaxBill == this.cashierMaxBill &&
          other.cashierMaxTotal == this.cashierMaxTotal &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class ManualDiscountSettingsCompanion
    extends UpdateCompanion<ManualDiscountSetting> {
  final Value<String> id;
  final Value<bool> enabled;
  final Value<bool> requireReason;
  final Value<double> cashierMaxLine;
  final Value<double> cashierMaxBill;
  final Value<double> cashierMaxTotal;
  final Value<DateTime?> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const ManualDiscountSettingsCompanion({
    this.id = const Value.absent(),
    this.enabled = const Value.absent(),
    this.requireReason = const Value.absent(),
    this.cashierMaxLine = const Value.absent(),
    this.cashierMaxBill = const Value.absent(),
    this.cashierMaxTotal = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ManualDiscountSettingsCompanion.insert({
    required String id,
    this.enabled = const Value.absent(),
    this.requireReason = const Value.absent(),
    this.cashierMaxLine = const Value.absent(),
    this.cashierMaxBill = const Value.absent(),
    this.cashierMaxTotal = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<ManualDiscountSetting> custom({
    Expression<String>? id,
    Expression<bool>? enabled,
    Expression<bool>? requireReason,
    Expression<double>? cashierMaxLine,
    Expression<double>? cashierMaxBill,
    Expression<double>? cashierMaxTotal,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (enabled != null) 'enabled': enabled,
      if (requireReason != null) 'require_reason': requireReason,
      if (cashierMaxLine != null) 'cashier_max_line': cashierMaxLine,
      if (cashierMaxBill != null) 'cashier_max_bill': cashierMaxBill,
      if (cashierMaxTotal != null) 'cashier_max_total': cashierMaxTotal,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ManualDiscountSettingsCompanion copyWith({
    Value<String>? id,
    Value<bool>? enabled,
    Value<bool>? requireReason,
    Value<double>? cashierMaxLine,
    Value<double>? cashierMaxBill,
    Value<double>? cashierMaxTotal,
    Value<DateTime?>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return ManualDiscountSettingsCompanion(
      id: id ?? this.id,
      enabled: enabled ?? this.enabled,
      requireReason: requireReason ?? this.requireReason,
      cashierMaxLine: cashierMaxLine ?? this.cashierMaxLine,
      cashierMaxBill: cashierMaxBill ?? this.cashierMaxBill,
      cashierMaxTotal: cashierMaxTotal ?? this.cashierMaxTotal,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (requireReason.present) {
      map['require_reason'] = Variable<bool>(requireReason.value);
    }
    if (cashierMaxLine.present) {
      map['cashier_max_line'] = Variable<double>(cashierMaxLine.value);
    }
    if (cashierMaxBill.present) {
      map['cashier_max_bill'] = Variable<double>(cashierMaxBill.value);
    }
    if (cashierMaxTotal.present) {
      map['cashier_max_total'] = Variable<double>(cashierMaxTotal.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ManualDiscountSettingsCompanion(')
          ..write('id: $id, ')
          ..write('enabled: $enabled, ')
          ..write('requireReason: $requireReason, ')
          ..write('cashierMaxLine: $cashierMaxLine, ')
          ..write('cashierMaxBill: $cashierMaxBill, ')
          ..write('cashierMaxTotal: $cashierMaxTotal, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MoneyServiceSettingsTable extends MoneyServiceSettings
    with TableInfo<$MoneyServiceSettingsTable, MoneyServiceSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MoneyServiceSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('synced'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    payloadJson,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'money_service_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<MoneyServiceSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MoneyServiceSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MoneyServiceSetting(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $MoneyServiceSettingsTable createAlias(String alias) {
    return $MoneyServiceSettingsTable(attachedDatabase, alias);
  }
}

class MoneyServiceSetting extends DataClass
    implements Insertable<MoneyServiceSetting> {
  final String id;
  final String payloadJson;
  final DateTime? updatedAt;
  final String syncStatus;
  const MoneyServiceSetting({
    required this.id,
    required this.payloadJson,
    this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['payload_json'] = Variable<String>(payloadJson);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  MoneyServiceSettingsCompanion toCompanion(bool nullToAbsent) {
    return MoneyServiceSettingsCompanion(
      id: Value(id),
      payloadJson: Value(payloadJson),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory MoneyServiceSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MoneyServiceSetting(
      id: serializer.fromJson<String>(json['id']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  MoneyServiceSetting copyWith({
    String? id,
    String? payloadJson,
    Value<DateTime?> updatedAt = const Value.absent(),
    String? syncStatus,
  }) => MoneyServiceSetting(
    id: id ?? this.id,
    payloadJson: payloadJson ?? this.payloadJson,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  MoneyServiceSetting copyWithCompanion(MoneyServiceSettingsCompanion data) {
    return MoneyServiceSetting(
      id: data.id.present ? data.id.value : this.id,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MoneyServiceSetting(')
          ..write('id: $id, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, payloadJson, updatedAt, syncStatus);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MoneyServiceSetting &&
          other.id == this.id &&
          other.payloadJson == this.payloadJson &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class MoneyServiceSettingsCompanion
    extends UpdateCompanion<MoneyServiceSetting> {
  final Value<String> id;
  final Value<String> payloadJson;
  final Value<DateTime?> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const MoneyServiceSettingsCompanion({
    this.id = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MoneyServiceSettingsCompanion.insert({
    required String id,
    required String payloadJson,
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       payloadJson = Value(payloadJson);
  static Insertable<MoneyServiceSetting> custom({
    Expression<String>? id,
    Expression<String>? payloadJson,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MoneyServiceSettingsCompanion copyWith({
    Value<String>? id,
    Value<String>? payloadJson,
    Value<DateTime?>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return MoneyServiceSettingsCompanion(
      id: id ?? this.id,
      payloadJson: payloadJson ?? this.payloadJson,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MoneyServiceSettingsCompanion(')
          ..write('id: $id, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MoneyServiceOrdersTable extends MoneyServiceOrders
    with TableInfo<$MoneyServiceOrdersTable, MoneyServiceOrder> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MoneyServiceOrdersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _orderNoMeta = const VerificationMeta(
    'orderNo',
  );
  @override
  late final GeneratedColumn<String> orderNo = GeneratedColumn<String>(
    'order_no',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _orderSeqMeta = const VerificationMeta(
    'orderSeq',
  );
  @override
  late final GeneratedColumn<int> orderSeq = GeneratedColumn<int>(
    'order_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _principalSatangMeta = const VerificationMeta(
    'principalSatang',
  );
  @override
  late final GeneratedColumn<int> principalSatang = GeneratedColumn<int>(
    'principal_satang',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _feeSatangMeta = const VerificationMeta(
    'feeSatang',
  );
  @override
  late final GeneratedColumn<int> feeSatang = GeneratedColumn<int>(
    'fee_satang',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _feeDiscountSatangMeta = const VerificationMeta(
    'feeDiscountSatang',
  );
  @override
  late final GeneratedColumn<int> feeDiscountSatang = GeneratedColumn<int>(
    'fee_discount_satang',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalSatangMeta = const VerificationMeta(
    'totalSatang',
  );
  @override
  late final GeneratedColumn<int> totalSatang = GeneratedColumn<int>(
    'total_satang',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _paymentMethodMeta = const VerificationMeta(
    'paymentMethod',
  );
  @override
  late final GeneratedColumn<String> paymentMethod = GeneratedColumn<String>(
    'payment_method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('cash'),
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _carrierIdMeta = const VerificationMeta(
    'carrierId',
  );
  @override
  late final GeneratedColumn<String> carrierId = GeneratedColumn<String>(
    'carrier_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _carrierNameMeta = const VerificationMeta(
    'carrierName',
  );
  @override
  late final GeneratedColumn<String> carrierName = GeneratedColumn<String>(
    'carrier_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bankNameMeta = const VerificationMeta(
    'bankName',
  );
  @override
  late final GeneratedColumn<String> bankName = GeneratedColumn<String>(
    'bank_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bankAccountNumberMeta = const VerificationMeta(
    'bankAccountNumber',
  );
  @override
  late final GeneratedColumn<String> bankAccountNumber =
      GeneratedColumn<String>(
        'bank_account_number',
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
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('confirmed'),
  );
  static const VerificationMeta _cashierUidMeta = const VerificationMeta(
    'cashierUid',
  );
  @override
  late final GeneratedColumn<String> cashierUid = GeneratedColumn<String>(
    'cashier_uid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cashierNameMeta = const VerificationMeta(
    'cashierName',
  );
  @override
  late final GeneratedColumn<String> cashierName = GeneratedColumn<String>(
    'cashier_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    orderNo,
    orderSeq,
    type,
    principalSatang,
    feeSatang,
    feeDiscountSatang,
    totalSatang,
    paymentMethod,
    phone,
    carrierId,
    carrierName,
    bankName,
    bankAccountNumber,
    note,
    status,
    cashierUid,
    cashierName,
    createdAt,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'money_service_orders';
  @override
  VerificationContext validateIntegrity(
    Insertable<MoneyServiceOrder> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('order_no')) {
      context.handle(
        _orderNoMeta,
        orderNo.isAcceptableOrUnknown(data['order_no']!, _orderNoMeta),
      );
    } else if (isInserting) {
      context.missing(_orderNoMeta);
    }
    if (data.containsKey('order_seq')) {
      context.handle(
        _orderSeqMeta,
        orderSeq.isAcceptableOrUnknown(data['order_seq']!, _orderSeqMeta),
      );
    } else if (isInserting) {
      context.missing(_orderSeqMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('principal_satang')) {
      context.handle(
        _principalSatangMeta,
        principalSatang.isAcceptableOrUnknown(
          data['principal_satang']!,
          _principalSatangMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_principalSatangMeta);
    }
    if (data.containsKey('fee_satang')) {
      context.handle(
        _feeSatangMeta,
        feeSatang.isAcceptableOrUnknown(data['fee_satang']!, _feeSatangMeta),
      );
    } else if (isInserting) {
      context.missing(_feeSatangMeta);
    }
    if (data.containsKey('fee_discount_satang')) {
      context.handle(
        _feeDiscountSatangMeta,
        feeDiscountSatang.isAcceptableOrUnknown(
          data['fee_discount_satang']!,
          _feeDiscountSatangMeta,
        ),
      );
    }
    if (data.containsKey('total_satang')) {
      context.handle(
        _totalSatangMeta,
        totalSatang.isAcceptableOrUnknown(
          data['total_satang']!,
          _totalSatangMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalSatangMeta);
    }
    if (data.containsKey('payment_method')) {
      context.handle(
        _paymentMethodMeta,
        paymentMethod.isAcceptableOrUnknown(
          data['payment_method']!,
          _paymentMethodMeta,
        ),
      );
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('carrier_id')) {
      context.handle(
        _carrierIdMeta,
        carrierId.isAcceptableOrUnknown(data['carrier_id']!, _carrierIdMeta),
      );
    }
    if (data.containsKey('carrier_name')) {
      context.handle(
        _carrierNameMeta,
        carrierName.isAcceptableOrUnknown(
          data['carrier_name']!,
          _carrierNameMeta,
        ),
      );
    }
    if (data.containsKey('bank_name')) {
      context.handle(
        _bankNameMeta,
        bankName.isAcceptableOrUnknown(data['bank_name']!, _bankNameMeta),
      );
    }
    if (data.containsKey('bank_account_number')) {
      context.handle(
        _bankAccountNumberMeta,
        bankAccountNumber.isAcceptableOrUnknown(
          data['bank_account_number']!,
          _bankAccountNumberMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('cashier_uid')) {
      context.handle(
        _cashierUidMeta,
        cashierUid.isAcceptableOrUnknown(data['cashier_uid']!, _cashierUidMeta),
      );
    }
    if (data.containsKey('cashier_name')) {
      context.handle(
        _cashierNameMeta,
        cashierName.isAcceptableOrUnknown(
          data['cashier_name']!,
          _cashierNameMeta,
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MoneyServiceOrder map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MoneyServiceOrder(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      orderNo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}order_no'],
      )!,
      orderSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_seq'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      principalSatang: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}principal_satang'],
      )!,
      feeSatang: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fee_satang'],
      )!,
      feeDiscountSatang: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fee_discount_satang'],
      )!,
      totalSatang: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_satang'],
      )!,
      paymentMethod: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payment_method'],
      )!,
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      ),
      carrierId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}carrier_id'],
      ),
      carrierName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}carrier_name'],
      ),
      bankName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bank_name'],
      ),
      bankAccountNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bank_account_number'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      cashierUid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cashier_uid'],
      ),
      cashierName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cashier_name'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $MoneyServiceOrdersTable createAlias(String alias) {
    return $MoneyServiceOrdersTable(attachedDatabase, alias);
  }
}

class MoneyServiceOrder extends DataClass
    implements Insertable<MoneyServiceOrder> {
  final String id;
  final String orderNo;
  final int orderSeq;
  final String type;
  final int principalSatang;
  final int feeSatang;

  /// Amount subtracted from the rule-based fee (satang). Final fee is [feeSatang].
  final int feeDiscountSatang;
  final int totalSatang;
  final String paymentMethod;
  final String? phone;
  final String? carrierId;
  final String? carrierName;
  final String? bankName;
  final String? bankAccountNumber;
  final String note;
  final String status;
  final String? cashierUid;
  final String cashierName;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String syncStatus;
  const MoneyServiceOrder({
    required this.id,
    required this.orderNo,
    required this.orderSeq,
    required this.type,
    required this.principalSatang,
    required this.feeSatang,
    required this.feeDiscountSatang,
    required this.totalSatang,
    required this.paymentMethod,
    this.phone,
    this.carrierId,
    this.carrierName,
    this.bankName,
    this.bankAccountNumber,
    required this.note,
    required this.status,
    this.cashierUid,
    required this.cashierName,
    required this.createdAt,
    required this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['order_no'] = Variable<String>(orderNo);
    map['order_seq'] = Variable<int>(orderSeq);
    map['type'] = Variable<String>(type);
    map['principal_satang'] = Variable<int>(principalSatang);
    map['fee_satang'] = Variable<int>(feeSatang);
    map['fee_discount_satang'] = Variable<int>(feeDiscountSatang);
    map['total_satang'] = Variable<int>(totalSatang);
    map['payment_method'] = Variable<String>(paymentMethod);
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    if (!nullToAbsent || carrierId != null) {
      map['carrier_id'] = Variable<String>(carrierId);
    }
    if (!nullToAbsent || carrierName != null) {
      map['carrier_name'] = Variable<String>(carrierName);
    }
    if (!nullToAbsent || bankName != null) {
      map['bank_name'] = Variable<String>(bankName);
    }
    if (!nullToAbsent || bankAccountNumber != null) {
      map['bank_account_number'] = Variable<String>(bankAccountNumber);
    }
    map['note'] = Variable<String>(note);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || cashierUid != null) {
      map['cashier_uid'] = Variable<String>(cashierUid);
    }
    map['cashier_name'] = Variable<String>(cashierName);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  MoneyServiceOrdersCompanion toCompanion(bool nullToAbsent) {
    return MoneyServiceOrdersCompanion(
      id: Value(id),
      orderNo: Value(orderNo),
      orderSeq: Value(orderSeq),
      type: Value(type),
      principalSatang: Value(principalSatang),
      feeSatang: Value(feeSatang),
      feeDiscountSatang: Value(feeDiscountSatang),
      totalSatang: Value(totalSatang),
      paymentMethod: Value(paymentMethod),
      phone: phone == null && nullToAbsent
          ? const Value.absent()
          : Value(phone),
      carrierId: carrierId == null && nullToAbsent
          ? const Value.absent()
          : Value(carrierId),
      carrierName: carrierName == null && nullToAbsent
          ? const Value.absent()
          : Value(carrierName),
      bankName: bankName == null && nullToAbsent
          ? const Value.absent()
          : Value(bankName),
      bankAccountNumber: bankAccountNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(bankAccountNumber),
      note: Value(note),
      status: Value(status),
      cashierUid: cashierUid == null && nullToAbsent
          ? const Value.absent()
          : Value(cashierUid),
      cashierName: Value(cashierName),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory MoneyServiceOrder.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MoneyServiceOrder(
      id: serializer.fromJson<String>(json['id']),
      orderNo: serializer.fromJson<String>(json['orderNo']),
      orderSeq: serializer.fromJson<int>(json['orderSeq']),
      type: serializer.fromJson<String>(json['type']),
      principalSatang: serializer.fromJson<int>(json['principalSatang']),
      feeSatang: serializer.fromJson<int>(json['feeSatang']),
      feeDiscountSatang: serializer.fromJson<int>(json['feeDiscountSatang']),
      totalSatang: serializer.fromJson<int>(json['totalSatang']),
      paymentMethod: serializer.fromJson<String>(json['paymentMethod']),
      phone: serializer.fromJson<String?>(json['phone']),
      carrierId: serializer.fromJson<String?>(json['carrierId']),
      carrierName: serializer.fromJson<String?>(json['carrierName']),
      bankName: serializer.fromJson<String?>(json['bankName']),
      bankAccountNumber: serializer.fromJson<String?>(
        json['bankAccountNumber'],
      ),
      note: serializer.fromJson<String>(json['note']),
      status: serializer.fromJson<String>(json['status']),
      cashierUid: serializer.fromJson<String?>(json['cashierUid']),
      cashierName: serializer.fromJson<String>(json['cashierName']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'orderNo': serializer.toJson<String>(orderNo),
      'orderSeq': serializer.toJson<int>(orderSeq),
      'type': serializer.toJson<String>(type),
      'principalSatang': serializer.toJson<int>(principalSatang),
      'feeSatang': serializer.toJson<int>(feeSatang),
      'feeDiscountSatang': serializer.toJson<int>(feeDiscountSatang),
      'totalSatang': serializer.toJson<int>(totalSatang),
      'paymentMethod': serializer.toJson<String>(paymentMethod),
      'phone': serializer.toJson<String?>(phone),
      'carrierId': serializer.toJson<String?>(carrierId),
      'carrierName': serializer.toJson<String?>(carrierName),
      'bankName': serializer.toJson<String?>(bankName),
      'bankAccountNumber': serializer.toJson<String?>(bankAccountNumber),
      'note': serializer.toJson<String>(note),
      'status': serializer.toJson<String>(status),
      'cashierUid': serializer.toJson<String?>(cashierUid),
      'cashierName': serializer.toJson<String>(cashierName),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  MoneyServiceOrder copyWith({
    String? id,
    String? orderNo,
    int? orderSeq,
    String? type,
    int? principalSatang,
    int? feeSatang,
    int? feeDiscountSatang,
    int? totalSatang,
    String? paymentMethod,
    Value<String?> phone = const Value.absent(),
    Value<String?> carrierId = const Value.absent(),
    Value<String?> carrierName = const Value.absent(),
    Value<String?> bankName = const Value.absent(),
    Value<String?> bankAccountNumber = const Value.absent(),
    String? note,
    String? status,
    Value<String?> cashierUid = const Value.absent(),
    String? cashierName,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? syncStatus,
  }) => MoneyServiceOrder(
    id: id ?? this.id,
    orderNo: orderNo ?? this.orderNo,
    orderSeq: orderSeq ?? this.orderSeq,
    type: type ?? this.type,
    principalSatang: principalSatang ?? this.principalSatang,
    feeSatang: feeSatang ?? this.feeSatang,
    feeDiscountSatang: feeDiscountSatang ?? this.feeDiscountSatang,
    totalSatang: totalSatang ?? this.totalSatang,
    paymentMethod: paymentMethod ?? this.paymentMethod,
    phone: phone.present ? phone.value : this.phone,
    carrierId: carrierId.present ? carrierId.value : this.carrierId,
    carrierName: carrierName.present ? carrierName.value : this.carrierName,
    bankName: bankName.present ? bankName.value : this.bankName,
    bankAccountNumber: bankAccountNumber.present
        ? bankAccountNumber.value
        : this.bankAccountNumber,
    note: note ?? this.note,
    status: status ?? this.status,
    cashierUid: cashierUid.present ? cashierUid.value : this.cashierUid,
    cashierName: cashierName ?? this.cashierName,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  MoneyServiceOrder copyWithCompanion(MoneyServiceOrdersCompanion data) {
    return MoneyServiceOrder(
      id: data.id.present ? data.id.value : this.id,
      orderNo: data.orderNo.present ? data.orderNo.value : this.orderNo,
      orderSeq: data.orderSeq.present ? data.orderSeq.value : this.orderSeq,
      type: data.type.present ? data.type.value : this.type,
      principalSatang: data.principalSatang.present
          ? data.principalSatang.value
          : this.principalSatang,
      feeSatang: data.feeSatang.present ? data.feeSatang.value : this.feeSatang,
      feeDiscountSatang: data.feeDiscountSatang.present
          ? data.feeDiscountSatang.value
          : this.feeDiscountSatang,
      totalSatang: data.totalSatang.present
          ? data.totalSatang.value
          : this.totalSatang,
      paymentMethod: data.paymentMethod.present
          ? data.paymentMethod.value
          : this.paymentMethod,
      phone: data.phone.present ? data.phone.value : this.phone,
      carrierId: data.carrierId.present ? data.carrierId.value : this.carrierId,
      carrierName: data.carrierName.present
          ? data.carrierName.value
          : this.carrierName,
      bankName: data.bankName.present ? data.bankName.value : this.bankName,
      bankAccountNumber: data.bankAccountNumber.present
          ? data.bankAccountNumber.value
          : this.bankAccountNumber,
      note: data.note.present ? data.note.value : this.note,
      status: data.status.present ? data.status.value : this.status,
      cashierUid: data.cashierUid.present
          ? data.cashierUid.value
          : this.cashierUid,
      cashierName: data.cashierName.present
          ? data.cashierName.value
          : this.cashierName,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MoneyServiceOrder(')
          ..write('id: $id, ')
          ..write('orderNo: $orderNo, ')
          ..write('orderSeq: $orderSeq, ')
          ..write('type: $type, ')
          ..write('principalSatang: $principalSatang, ')
          ..write('feeSatang: $feeSatang, ')
          ..write('feeDiscountSatang: $feeDiscountSatang, ')
          ..write('totalSatang: $totalSatang, ')
          ..write('paymentMethod: $paymentMethod, ')
          ..write('phone: $phone, ')
          ..write('carrierId: $carrierId, ')
          ..write('carrierName: $carrierName, ')
          ..write('bankName: $bankName, ')
          ..write('bankAccountNumber: $bankAccountNumber, ')
          ..write('note: $note, ')
          ..write('status: $status, ')
          ..write('cashierUid: $cashierUid, ')
          ..write('cashierName: $cashierName, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    orderNo,
    orderSeq,
    type,
    principalSatang,
    feeSatang,
    feeDiscountSatang,
    totalSatang,
    paymentMethod,
    phone,
    carrierId,
    carrierName,
    bankName,
    bankAccountNumber,
    note,
    status,
    cashierUid,
    cashierName,
    createdAt,
    updatedAt,
    syncStatus,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MoneyServiceOrder &&
          other.id == this.id &&
          other.orderNo == this.orderNo &&
          other.orderSeq == this.orderSeq &&
          other.type == this.type &&
          other.principalSatang == this.principalSatang &&
          other.feeSatang == this.feeSatang &&
          other.feeDiscountSatang == this.feeDiscountSatang &&
          other.totalSatang == this.totalSatang &&
          other.paymentMethod == this.paymentMethod &&
          other.phone == this.phone &&
          other.carrierId == this.carrierId &&
          other.carrierName == this.carrierName &&
          other.bankName == this.bankName &&
          other.bankAccountNumber == this.bankAccountNumber &&
          other.note == this.note &&
          other.status == this.status &&
          other.cashierUid == this.cashierUid &&
          other.cashierName == this.cashierName &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class MoneyServiceOrdersCompanion extends UpdateCompanion<MoneyServiceOrder> {
  final Value<String> id;
  final Value<String> orderNo;
  final Value<int> orderSeq;
  final Value<String> type;
  final Value<int> principalSatang;
  final Value<int> feeSatang;
  final Value<int> feeDiscountSatang;
  final Value<int> totalSatang;
  final Value<String> paymentMethod;
  final Value<String?> phone;
  final Value<String?> carrierId;
  final Value<String?> carrierName;
  final Value<String?> bankName;
  final Value<String?> bankAccountNumber;
  final Value<String> note;
  final Value<String> status;
  final Value<String?> cashierUid;
  final Value<String> cashierName;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const MoneyServiceOrdersCompanion({
    this.id = const Value.absent(),
    this.orderNo = const Value.absent(),
    this.orderSeq = const Value.absent(),
    this.type = const Value.absent(),
    this.principalSatang = const Value.absent(),
    this.feeSatang = const Value.absent(),
    this.feeDiscountSatang = const Value.absent(),
    this.totalSatang = const Value.absent(),
    this.paymentMethod = const Value.absent(),
    this.phone = const Value.absent(),
    this.carrierId = const Value.absent(),
    this.carrierName = const Value.absent(),
    this.bankName = const Value.absent(),
    this.bankAccountNumber = const Value.absent(),
    this.note = const Value.absent(),
    this.status = const Value.absent(),
    this.cashierUid = const Value.absent(),
    this.cashierName = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MoneyServiceOrdersCompanion.insert({
    required String id,
    required String orderNo,
    required int orderSeq,
    required String type,
    required int principalSatang,
    required int feeSatang,
    this.feeDiscountSatang = const Value.absent(),
    required int totalSatang,
    this.paymentMethod = const Value.absent(),
    this.phone = const Value.absent(),
    this.carrierId = const Value.absent(),
    this.carrierName = const Value.absent(),
    this.bankName = const Value.absent(),
    this.bankAccountNumber = const Value.absent(),
    this.note = const Value.absent(),
    this.status = const Value.absent(),
    this.cashierUid = const Value.absent(),
    this.cashierName = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       orderNo = Value(orderNo),
       orderSeq = Value(orderSeq),
       type = Value(type),
       principalSatang = Value(principalSatang),
       feeSatang = Value(feeSatang),
       totalSatang = Value(totalSatang),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<MoneyServiceOrder> custom({
    Expression<String>? id,
    Expression<String>? orderNo,
    Expression<int>? orderSeq,
    Expression<String>? type,
    Expression<int>? principalSatang,
    Expression<int>? feeSatang,
    Expression<int>? feeDiscountSatang,
    Expression<int>? totalSatang,
    Expression<String>? paymentMethod,
    Expression<String>? phone,
    Expression<String>? carrierId,
    Expression<String>? carrierName,
    Expression<String>? bankName,
    Expression<String>? bankAccountNumber,
    Expression<String>? note,
    Expression<String>? status,
    Expression<String>? cashierUid,
    Expression<String>? cashierName,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (orderNo != null) 'order_no': orderNo,
      if (orderSeq != null) 'order_seq': orderSeq,
      if (type != null) 'type': type,
      if (principalSatang != null) 'principal_satang': principalSatang,
      if (feeSatang != null) 'fee_satang': feeSatang,
      if (feeDiscountSatang != null) 'fee_discount_satang': feeDiscountSatang,
      if (totalSatang != null) 'total_satang': totalSatang,
      if (paymentMethod != null) 'payment_method': paymentMethod,
      if (phone != null) 'phone': phone,
      if (carrierId != null) 'carrier_id': carrierId,
      if (carrierName != null) 'carrier_name': carrierName,
      if (bankName != null) 'bank_name': bankName,
      if (bankAccountNumber != null) 'bank_account_number': bankAccountNumber,
      if (note != null) 'note': note,
      if (status != null) 'status': status,
      if (cashierUid != null) 'cashier_uid': cashierUid,
      if (cashierName != null) 'cashier_name': cashierName,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MoneyServiceOrdersCompanion copyWith({
    Value<String>? id,
    Value<String>? orderNo,
    Value<int>? orderSeq,
    Value<String>? type,
    Value<int>? principalSatang,
    Value<int>? feeSatang,
    Value<int>? feeDiscountSatang,
    Value<int>? totalSatang,
    Value<String>? paymentMethod,
    Value<String?>? phone,
    Value<String?>? carrierId,
    Value<String?>? carrierName,
    Value<String?>? bankName,
    Value<String?>? bankAccountNumber,
    Value<String>? note,
    Value<String>? status,
    Value<String?>? cashierUid,
    Value<String>? cashierName,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return MoneyServiceOrdersCompanion(
      id: id ?? this.id,
      orderNo: orderNo ?? this.orderNo,
      orderSeq: orderSeq ?? this.orderSeq,
      type: type ?? this.type,
      principalSatang: principalSatang ?? this.principalSatang,
      feeSatang: feeSatang ?? this.feeSatang,
      feeDiscountSatang: feeDiscountSatang ?? this.feeDiscountSatang,
      totalSatang: totalSatang ?? this.totalSatang,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      phone: phone ?? this.phone,
      carrierId: carrierId ?? this.carrierId,
      carrierName: carrierName ?? this.carrierName,
      bankName: bankName ?? this.bankName,
      bankAccountNumber: bankAccountNumber ?? this.bankAccountNumber,
      note: note ?? this.note,
      status: status ?? this.status,
      cashierUid: cashierUid ?? this.cashierUid,
      cashierName: cashierName ?? this.cashierName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (orderNo.present) {
      map['order_no'] = Variable<String>(orderNo.value);
    }
    if (orderSeq.present) {
      map['order_seq'] = Variable<int>(orderSeq.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (principalSatang.present) {
      map['principal_satang'] = Variable<int>(principalSatang.value);
    }
    if (feeSatang.present) {
      map['fee_satang'] = Variable<int>(feeSatang.value);
    }
    if (feeDiscountSatang.present) {
      map['fee_discount_satang'] = Variable<int>(feeDiscountSatang.value);
    }
    if (totalSatang.present) {
      map['total_satang'] = Variable<int>(totalSatang.value);
    }
    if (paymentMethod.present) {
      map['payment_method'] = Variable<String>(paymentMethod.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (carrierId.present) {
      map['carrier_id'] = Variable<String>(carrierId.value);
    }
    if (carrierName.present) {
      map['carrier_name'] = Variable<String>(carrierName.value);
    }
    if (bankName.present) {
      map['bank_name'] = Variable<String>(bankName.value);
    }
    if (bankAccountNumber.present) {
      map['bank_account_number'] = Variable<String>(bankAccountNumber.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (cashierUid.present) {
      map['cashier_uid'] = Variable<String>(cashierUid.value);
    }
    if (cashierName.present) {
      map['cashier_name'] = Variable<String>(cashierName.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MoneyServiceOrdersCompanion(')
          ..write('id: $id, ')
          ..write('orderNo: $orderNo, ')
          ..write('orderSeq: $orderSeq, ')
          ..write('type: $type, ')
          ..write('principalSatang: $principalSatang, ')
          ..write('feeSatang: $feeSatang, ')
          ..write('feeDiscountSatang: $feeDiscountSatang, ')
          ..write('totalSatang: $totalSatang, ')
          ..write('paymentMethod: $paymentMethod, ')
          ..write('phone: $phone, ')
          ..write('carrierId: $carrierId, ')
          ..write('carrierName: $carrierName, ')
          ..write('bankName: $bankName, ')
          ..write('bankAccountNumber: $bankAccountNumber, ')
          ..write('note: $note, ')
          ..write('status: $status, ')
          ..write('cashierUid: $cashierUid, ')
          ..write('cashierName: $cashierName, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PromotionsTable extends Promotions
    with TableInfo<$PromotionsTable, Promotion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PromotionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _startsAtMeta = const VerificationMeta(
    'startsAt',
  );
  @override
  late final GeneratedColumn<DateTime> startsAt = GeneratedColumn<DateTime>(
    'starts_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endsAtMeta = const VerificationMeta('endsAt');
  @override
  late final GeneratedColumn<DateTime> endsAt = GeneratedColumn<DateTime>(
    'ends_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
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
  static const VerificationMeta _customerGroupMeta = const VerificationMeta(
    'customerGroup',
  );
  @override
  late final GeneratedColumn<String> customerGroup = GeneratedColumn<String>(
    'customer_group',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _discountTypeMeta = const VerificationMeta(
    'discountType',
  );
  @override
  late final GeneratedColumn<String> discountType = GeneratedColumn<String>(
    'discount_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountSatangMeta = const VerificationMeta(
    'amountSatang',
  );
  @override
  late final GeneratedColumn<int> amountSatang = GeneratedColumn<int>(
    'amount_satang',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _percentMeta = const VerificationMeta(
    'percent',
  );
  @override
  late final GeneratedColumn<int> percent = GeneratedColumn<int>(
    'percent',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _specialPriceSatangMeta =
      const VerificationMeta('specialPriceSatang');
  @override
  late final GeneratedColumn<int> specialPriceSatang = GeneratedColumn<int>(
    'special_price_satang',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _minSpendSatangMeta = const VerificationMeta(
    'minSpendSatang',
  );
  @override
  late final GeneratedColumn<int> minSpendSatang = GeneratedColumn<int>(
    'min_spend_satang',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('synced'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    isActive,
    startsAt,
    endsAt,
    kind,
    customerGroup,
    productId,
    categoryId,
    discountType,
    amountSatang,
    percent,
    specialPriceSatang,
    minSpendSatang,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'promotions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Promotion> instance, {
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
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('starts_at')) {
      context.handle(
        _startsAtMeta,
        startsAt.isAcceptableOrUnknown(data['starts_at']!, _startsAtMeta),
      );
    }
    if (data.containsKey('ends_at')) {
      context.handle(
        _endsAtMeta,
        endsAt.isAcceptableOrUnknown(data['ends_at']!, _endsAtMeta),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('customer_group')) {
      context.handle(
        _customerGroupMeta,
        customerGroup.isAcceptableOrUnknown(
          data['customer_group']!,
          _customerGroupMeta,
        ),
      );
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('discount_type')) {
      context.handle(
        _discountTypeMeta,
        discountType.isAcceptableOrUnknown(
          data['discount_type']!,
          _discountTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_discountTypeMeta);
    }
    if (data.containsKey('amount_satang')) {
      context.handle(
        _amountSatangMeta,
        amountSatang.isAcceptableOrUnknown(
          data['amount_satang']!,
          _amountSatangMeta,
        ),
      );
    }
    if (data.containsKey('percent')) {
      context.handle(
        _percentMeta,
        percent.isAcceptableOrUnknown(data['percent']!, _percentMeta),
      );
    }
    if (data.containsKey('special_price_satang')) {
      context.handle(
        _specialPriceSatangMeta,
        specialPriceSatang.isAcceptableOrUnknown(
          data['special_price_satang']!,
          _specialPriceSatangMeta,
        ),
      );
    }
    if (data.containsKey('min_spend_satang')) {
      context.handle(
        _minSpendSatangMeta,
        minSpendSatang.isAcceptableOrUnknown(
          data['min_spend_satang']!,
          _minSpendSatangMeta,
        ),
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
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Promotion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Promotion(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      startsAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}starts_at'],
      ),
      endsAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ends_at'],
      ),
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      customerGroup: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_group'],
      ),
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      ),
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      ),
      discountType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}discount_type'],
      )!,
      amountSatang: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_satang'],
      ),
      percent: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}percent'],
      ),
      specialPriceSatang: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}special_price_satang'],
      ),
      minSpendSatang: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}min_spend_satang'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $PromotionsTable createAlias(String alias) {
    return $PromotionsTable(attachedDatabase, alias);
  }
}

class Promotion extends DataClass implements Insertable<Promotion> {
  final String id;
  final String name;
  final bool isActive;
  final DateTime? startsAt;
  final DateTime? endsAt;
  final String kind;
  final String? customerGroup;
  final String? productId;
  final String? categoryId;
  final String discountType;
  final int? amountSatang;
  final int? percent;
  final int? specialPriceSatang;
  final int? minSpendSatang;
  final DateTime updatedAt;
  final String syncStatus;
  const Promotion({
    required this.id,
    required this.name,
    required this.isActive,
    this.startsAt,
    this.endsAt,
    required this.kind,
    this.customerGroup,
    this.productId,
    this.categoryId,
    required this.discountType,
    this.amountSatang,
    this.percent,
    this.specialPriceSatang,
    this.minSpendSatang,
    required this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['is_active'] = Variable<bool>(isActive);
    if (!nullToAbsent || startsAt != null) {
      map['starts_at'] = Variable<DateTime>(startsAt);
    }
    if (!nullToAbsent || endsAt != null) {
      map['ends_at'] = Variable<DateTime>(endsAt);
    }
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || customerGroup != null) {
      map['customer_group'] = Variable<String>(customerGroup);
    }
    if (!nullToAbsent || productId != null) {
      map['product_id'] = Variable<String>(productId);
    }
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    map['discount_type'] = Variable<String>(discountType);
    if (!nullToAbsent || amountSatang != null) {
      map['amount_satang'] = Variable<int>(amountSatang);
    }
    if (!nullToAbsent || percent != null) {
      map['percent'] = Variable<int>(percent);
    }
    if (!nullToAbsent || specialPriceSatang != null) {
      map['special_price_satang'] = Variable<int>(specialPriceSatang);
    }
    if (!nullToAbsent || minSpendSatang != null) {
      map['min_spend_satang'] = Variable<int>(minSpendSatang);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  PromotionsCompanion toCompanion(bool nullToAbsent) {
    return PromotionsCompanion(
      id: Value(id),
      name: Value(name),
      isActive: Value(isActive),
      startsAt: startsAt == null && nullToAbsent
          ? const Value.absent()
          : Value(startsAt),
      endsAt: endsAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endsAt),
      kind: Value(kind),
      customerGroup: customerGroup == null && nullToAbsent
          ? const Value.absent()
          : Value(customerGroup),
      productId: productId == null && nullToAbsent
          ? const Value.absent()
          : Value(productId),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      discountType: Value(discountType),
      amountSatang: amountSatang == null && nullToAbsent
          ? const Value.absent()
          : Value(amountSatang),
      percent: percent == null && nullToAbsent
          ? const Value.absent()
          : Value(percent),
      specialPriceSatang: specialPriceSatang == null && nullToAbsent
          ? const Value.absent()
          : Value(specialPriceSatang),
      minSpendSatang: minSpendSatang == null && nullToAbsent
          ? const Value.absent()
          : Value(minSpendSatang),
      updatedAt: Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory Promotion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Promotion(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      startsAt: serializer.fromJson<DateTime?>(json['startsAt']),
      endsAt: serializer.fromJson<DateTime?>(json['endsAt']),
      kind: serializer.fromJson<String>(json['kind']),
      customerGroup: serializer.fromJson<String?>(json['customerGroup']),
      productId: serializer.fromJson<String?>(json['productId']),
      categoryId: serializer.fromJson<String?>(json['categoryId']),
      discountType: serializer.fromJson<String>(json['discountType']),
      amountSatang: serializer.fromJson<int?>(json['amountSatang']),
      percent: serializer.fromJson<int?>(json['percent']),
      specialPriceSatang: serializer.fromJson<int?>(json['specialPriceSatang']),
      minSpendSatang: serializer.fromJson<int?>(json['minSpendSatang']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'isActive': serializer.toJson<bool>(isActive),
      'startsAt': serializer.toJson<DateTime?>(startsAt),
      'endsAt': serializer.toJson<DateTime?>(endsAt),
      'kind': serializer.toJson<String>(kind),
      'customerGroup': serializer.toJson<String?>(customerGroup),
      'productId': serializer.toJson<String?>(productId),
      'categoryId': serializer.toJson<String?>(categoryId),
      'discountType': serializer.toJson<String>(discountType),
      'amountSatang': serializer.toJson<int?>(amountSatang),
      'percent': serializer.toJson<int?>(percent),
      'specialPriceSatang': serializer.toJson<int?>(specialPriceSatang),
      'minSpendSatang': serializer.toJson<int?>(minSpendSatang),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  Promotion copyWith({
    String? id,
    String? name,
    bool? isActive,
    Value<DateTime?> startsAt = const Value.absent(),
    Value<DateTime?> endsAt = const Value.absent(),
    String? kind,
    Value<String?> customerGroup = const Value.absent(),
    Value<String?> productId = const Value.absent(),
    Value<String?> categoryId = const Value.absent(),
    String? discountType,
    Value<int?> amountSatang = const Value.absent(),
    Value<int?> percent = const Value.absent(),
    Value<int?> specialPriceSatang = const Value.absent(),
    Value<int?> minSpendSatang = const Value.absent(),
    DateTime? updatedAt,
    String? syncStatus,
  }) => Promotion(
    id: id ?? this.id,
    name: name ?? this.name,
    isActive: isActive ?? this.isActive,
    startsAt: startsAt.present ? startsAt.value : this.startsAt,
    endsAt: endsAt.present ? endsAt.value : this.endsAt,
    kind: kind ?? this.kind,
    customerGroup: customerGroup.present
        ? customerGroup.value
        : this.customerGroup,
    productId: productId.present ? productId.value : this.productId,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    discountType: discountType ?? this.discountType,
    amountSatang: amountSatang.present ? amountSatang.value : this.amountSatang,
    percent: percent.present ? percent.value : this.percent,
    specialPriceSatang: specialPriceSatang.present
        ? specialPriceSatang.value
        : this.specialPriceSatang,
    minSpendSatang: minSpendSatang.present
        ? minSpendSatang.value
        : this.minSpendSatang,
    updatedAt: updatedAt ?? this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  Promotion copyWithCompanion(PromotionsCompanion data) {
    return Promotion(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      startsAt: data.startsAt.present ? data.startsAt.value : this.startsAt,
      endsAt: data.endsAt.present ? data.endsAt.value : this.endsAt,
      kind: data.kind.present ? data.kind.value : this.kind,
      customerGroup: data.customerGroup.present
          ? data.customerGroup.value
          : this.customerGroup,
      productId: data.productId.present ? data.productId.value : this.productId,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      discountType: data.discountType.present
          ? data.discountType.value
          : this.discountType,
      amountSatang: data.amountSatang.present
          ? data.amountSatang.value
          : this.amountSatang,
      percent: data.percent.present ? data.percent.value : this.percent,
      specialPriceSatang: data.specialPriceSatang.present
          ? data.specialPriceSatang.value
          : this.specialPriceSatang,
      minSpendSatang: data.minSpendSatang.present
          ? data.minSpendSatang.value
          : this.minSpendSatang,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Promotion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('isActive: $isActive, ')
          ..write('startsAt: $startsAt, ')
          ..write('endsAt: $endsAt, ')
          ..write('kind: $kind, ')
          ..write('customerGroup: $customerGroup, ')
          ..write('productId: $productId, ')
          ..write('categoryId: $categoryId, ')
          ..write('discountType: $discountType, ')
          ..write('amountSatang: $amountSatang, ')
          ..write('percent: $percent, ')
          ..write('specialPriceSatang: $specialPriceSatang, ')
          ..write('minSpendSatang: $minSpendSatang, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    isActive,
    startsAt,
    endsAt,
    kind,
    customerGroup,
    productId,
    categoryId,
    discountType,
    amountSatang,
    percent,
    specialPriceSatang,
    minSpendSatang,
    updatedAt,
    syncStatus,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Promotion &&
          other.id == this.id &&
          other.name == this.name &&
          other.isActive == this.isActive &&
          other.startsAt == this.startsAt &&
          other.endsAt == this.endsAt &&
          other.kind == this.kind &&
          other.customerGroup == this.customerGroup &&
          other.productId == this.productId &&
          other.categoryId == this.categoryId &&
          other.discountType == this.discountType &&
          other.amountSatang == this.amountSatang &&
          other.percent == this.percent &&
          other.specialPriceSatang == this.specialPriceSatang &&
          other.minSpendSatang == this.minSpendSatang &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class PromotionsCompanion extends UpdateCompanion<Promotion> {
  final Value<String> id;
  final Value<String> name;
  final Value<bool> isActive;
  final Value<DateTime?> startsAt;
  final Value<DateTime?> endsAt;
  final Value<String> kind;
  final Value<String?> customerGroup;
  final Value<String?> productId;
  final Value<String?> categoryId;
  final Value<String> discountType;
  final Value<int?> amountSatang;
  final Value<int?> percent;
  final Value<int?> specialPriceSatang;
  final Value<int?> minSpendSatang;
  final Value<DateTime> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const PromotionsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.isActive = const Value.absent(),
    this.startsAt = const Value.absent(),
    this.endsAt = const Value.absent(),
    this.kind = const Value.absent(),
    this.customerGroup = const Value.absent(),
    this.productId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.discountType = const Value.absent(),
    this.amountSatang = const Value.absent(),
    this.percent = const Value.absent(),
    this.specialPriceSatang = const Value.absent(),
    this.minSpendSatang = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PromotionsCompanion.insert({
    required String id,
    required String name,
    this.isActive = const Value.absent(),
    this.startsAt = const Value.absent(),
    this.endsAt = const Value.absent(),
    required String kind,
    this.customerGroup = const Value.absent(),
    this.productId = const Value.absent(),
    this.categoryId = const Value.absent(),
    required String discountType,
    this.amountSatang = const Value.absent(),
    this.percent = const Value.absent(),
    this.specialPriceSatang = const Value.absent(),
    this.minSpendSatang = const Value.absent(),
    required DateTime updatedAt,
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       kind = Value(kind),
       discountType = Value(discountType),
       updatedAt = Value(updatedAt);
  static Insertable<Promotion> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<bool>? isActive,
    Expression<DateTime>? startsAt,
    Expression<DateTime>? endsAt,
    Expression<String>? kind,
    Expression<String>? customerGroup,
    Expression<String>? productId,
    Expression<String>? categoryId,
    Expression<String>? discountType,
    Expression<int>? amountSatang,
    Expression<int>? percent,
    Expression<int>? specialPriceSatang,
    Expression<int>? minSpendSatang,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (isActive != null) 'is_active': isActive,
      if (startsAt != null) 'starts_at': startsAt,
      if (endsAt != null) 'ends_at': endsAt,
      if (kind != null) 'kind': kind,
      if (customerGroup != null) 'customer_group': customerGroup,
      if (productId != null) 'product_id': productId,
      if (categoryId != null) 'category_id': categoryId,
      if (discountType != null) 'discount_type': discountType,
      if (amountSatang != null) 'amount_satang': amountSatang,
      if (percent != null) 'percent': percent,
      if (specialPriceSatang != null)
        'special_price_satang': specialPriceSatang,
      if (minSpendSatang != null) 'min_spend_satang': minSpendSatang,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PromotionsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<bool>? isActive,
    Value<DateTime?>? startsAt,
    Value<DateTime?>? endsAt,
    Value<String>? kind,
    Value<String?>? customerGroup,
    Value<String?>? productId,
    Value<String?>? categoryId,
    Value<String>? discountType,
    Value<int?>? amountSatang,
    Value<int?>? percent,
    Value<int?>? specialPriceSatang,
    Value<int?>? minSpendSatang,
    Value<DateTime>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return PromotionsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      isActive: isActive ?? this.isActive,
      startsAt: startsAt ?? this.startsAt,
      endsAt: endsAt ?? this.endsAt,
      kind: kind ?? this.kind,
      customerGroup: customerGroup ?? this.customerGroup,
      productId: productId ?? this.productId,
      categoryId: categoryId ?? this.categoryId,
      discountType: discountType ?? this.discountType,
      amountSatang: amountSatang ?? this.amountSatang,
      percent: percent ?? this.percent,
      specialPriceSatang: specialPriceSatang ?? this.specialPriceSatang,
      minSpendSatang: minSpendSatang ?? this.minSpendSatang,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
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
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (startsAt.present) {
      map['starts_at'] = Variable<DateTime>(startsAt.value);
    }
    if (endsAt.present) {
      map['ends_at'] = Variable<DateTime>(endsAt.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (customerGroup.present) {
      map['customer_group'] = Variable<String>(customerGroup.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (discountType.present) {
      map['discount_type'] = Variable<String>(discountType.value);
    }
    if (amountSatang.present) {
      map['amount_satang'] = Variable<int>(amountSatang.value);
    }
    if (percent.present) {
      map['percent'] = Variable<int>(percent.value);
    }
    if (specialPriceSatang.present) {
      map['special_price_satang'] = Variable<int>(specialPriceSatang.value);
    }
    if (minSpendSatang.present) {
      map['min_spend_satang'] = Variable<int>(minSpendSatang.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PromotionsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('isActive: $isActive, ')
          ..write('startsAt: $startsAt, ')
          ..write('endsAt: $endsAt, ')
          ..write('kind: $kind, ')
          ..write('customerGroup: $customerGroup, ')
          ..write('productId: $productId, ')
          ..write('categoryId: $categoryId, ')
          ..write('discountType: $discountType, ')
          ..write('amountSatang: $amountSatang, ')
          ..write('percent: $percent, ')
          ..write('specialPriceSatang: $specialPriceSatang, ')
          ..write('minSpendSatang: $minSpendSatang, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CouponCampaignsTable extends CouponCampaigns
    with TableInfo<$CouponCampaignsTable, CouponCampaign> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CouponCampaignsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _startsAtMeta = const VerificationMeta(
    'startsAt',
  );
  @override
  late final GeneratedColumn<DateTime> startsAt = GeneratedColumn<DateTime>(
    'starts_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endsAtMeta = const VerificationMeta('endsAt');
  @override
  late final GeneratedColumn<DateTime> endsAt = GeneratedColumn<DateTime>(
    'ends_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _codeModeMeta = const VerificationMeta(
    'codeMode',
  );
  @override
  late final GeneratedColumn<String> codeMode = GeneratedColumn<String>(
    'code_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sharedCodeMeta = const VerificationMeta(
    'sharedCode',
  );
  @override
  late final GeneratedColumn<String> sharedCode = GeneratedColumn<String>(
    'shared_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _audienceMeta = const VerificationMeta(
    'audience',
  );
  @override
  late final GeneratedColumn<String> audience = GeneratedColumn<String>(
    'audience',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customerGroupMeta = const VerificationMeta(
    'customerGroup',
  );
  @override
  late final GeneratedColumn<String> customerGroup = GeneratedColumn<String>(
    'customer_group',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _assignedCustomerIdMeta =
      const VerificationMeta('assignedCustomerId');
  @override
  late final GeneratedColumn<String> assignedCustomerId =
      GeneratedColumn<String>(
        'assigned_customer_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _scopeMeta = const VerificationMeta('scope');
  @override
  late final GeneratedColumn<String> scope = GeneratedColumn<String>(
    'scope',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _discountTypeMeta = const VerificationMeta(
    'discountType',
  );
  @override
  late final GeneratedColumn<String> discountType = GeneratedColumn<String>(
    'discount_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountSatangMeta = const VerificationMeta(
    'amountSatang',
  );
  @override
  late final GeneratedColumn<int> amountSatang = GeneratedColumn<int>(
    'amount_satang',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _percentMeta = const VerificationMeta(
    'percent',
  );
  @override
  late final GeneratedColumn<int> percent = GeneratedColumn<int>(
    'percent',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _maxDiscountSatangMeta = const VerificationMeta(
    'maxDiscountSatang',
  );
  @override
  late final GeneratedColumn<int> maxDiscountSatang = GeneratedColumn<int>(
    'max_discount_satang',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _minSpendSatangMeta = const VerificationMeta(
    'minSpendSatang',
  );
  @override
  late final GeneratedColumn<int> minSpendSatang = GeneratedColumn<int>(
    'min_spend_satang',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _maxUsesMeta = const VerificationMeta(
    'maxUses',
  );
  @override
  late final GeneratedColumn<int> maxUses = GeneratedColumn<int>(
    'max_uses',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _maxUsesPerCustomerMeta =
      const VerificationMeta('maxUsesPerCustomer');
  @override
  late final GeneratedColumn<int> maxUsesPerCustomer = GeneratedColumn<int>(
    'max_uses_per_customer',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('synced'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    isActive,
    startsAt,
    endsAt,
    codeMode,
    sharedCode,
    audience,
    customerGroup,
    assignedCustomerId,
    scope,
    productId,
    categoryId,
    discountType,
    amountSatang,
    percent,
    maxDiscountSatang,
    minSpendSatang,
    maxUses,
    maxUsesPerCustomer,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'coupon_campaigns';
  @override
  VerificationContext validateIntegrity(
    Insertable<CouponCampaign> instance, {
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
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('starts_at')) {
      context.handle(
        _startsAtMeta,
        startsAt.isAcceptableOrUnknown(data['starts_at']!, _startsAtMeta),
      );
    }
    if (data.containsKey('ends_at')) {
      context.handle(
        _endsAtMeta,
        endsAt.isAcceptableOrUnknown(data['ends_at']!, _endsAtMeta),
      );
    }
    if (data.containsKey('code_mode')) {
      context.handle(
        _codeModeMeta,
        codeMode.isAcceptableOrUnknown(data['code_mode']!, _codeModeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeModeMeta);
    }
    if (data.containsKey('shared_code')) {
      context.handle(
        _sharedCodeMeta,
        sharedCode.isAcceptableOrUnknown(data['shared_code']!, _sharedCodeMeta),
      );
    }
    if (data.containsKey('audience')) {
      context.handle(
        _audienceMeta,
        audience.isAcceptableOrUnknown(data['audience']!, _audienceMeta),
      );
    } else if (isInserting) {
      context.missing(_audienceMeta);
    }
    if (data.containsKey('customer_group')) {
      context.handle(
        _customerGroupMeta,
        customerGroup.isAcceptableOrUnknown(
          data['customer_group']!,
          _customerGroupMeta,
        ),
      );
    }
    if (data.containsKey('assigned_customer_id')) {
      context.handle(
        _assignedCustomerIdMeta,
        assignedCustomerId.isAcceptableOrUnknown(
          data['assigned_customer_id']!,
          _assignedCustomerIdMeta,
        ),
      );
    }
    if (data.containsKey('scope')) {
      context.handle(
        _scopeMeta,
        scope.isAcceptableOrUnknown(data['scope']!, _scopeMeta),
      );
    } else if (isInserting) {
      context.missing(_scopeMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('discount_type')) {
      context.handle(
        _discountTypeMeta,
        discountType.isAcceptableOrUnknown(
          data['discount_type']!,
          _discountTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_discountTypeMeta);
    }
    if (data.containsKey('amount_satang')) {
      context.handle(
        _amountSatangMeta,
        amountSatang.isAcceptableOrUnknown(
          data['amount_satang']!,
          _amountSatangMeta,
        ),
      );
    }
    if (data.containsKey('percent')) {
      context.handle(
        _percentMeta,
        percent.isAcceptableOrUnknown(data['percent']!, _percentMeta),
      );
    }
    if (data.containsKey('max_discount_satang')) {
      context.handle(
        _maxDiscountSatangMeta,
        maxDiscountSatang.isAcceptableOrUnknown(
          data['max_discount_satang']!,
          _maxDiscountSatangMeta,
        ),
      );
    }
    if (data.containsKey('min_spend_satang')) {
      context.handle(
        _minSpendSatangMeta,
        minSpendSatang.isAcceptableOrUnknown(
          data['min_spend_satang']!,
          _minSpendSatangMeta,
        ),
      );
    }
    if (data.containsKey('max_uses')) {
      context.handle(
        _maxUsesMeta,
        maxUses.isAcceptableOrUnknown(data['max_uses']!, _maxUsesMeta),
      );
    }
    if (data.containsKey('max_uses_per_customer')) {
      context.handle(
        _maxUsesPerCustomerMeta,
        maxUsesPerCustomer.isAcceptableOrUnknown(
          data['max_uses_per_customer']!,
          _maxUsesPerCustomerMeta,
        ),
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
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CouponCampaign map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CouponCampaign(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      startsAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}starts_at'],
      ),
      endsAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ends_at'],
      ),
      codeMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code_mode'],
      )!,
      sharedCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shared_code'],
      ),
      audience: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audience'],
      )!,
      customerGroup: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_group'],
      ),
      assignedCustomerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}assigned_customer_id'],
      ),
      scope: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scope'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      ),
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      ),
      discountType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}discount_type'],
      )!,
      amountSatang: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_satang'],
      ),
      percent: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}percent'],
      ),
      maxDiscountSatang: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_discount_satang'],
      ),
      minSpendSatang: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}min_spend_satang'],
      ),
      maxUses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_uses'],
      ),
      maxUsesPerCustomer: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_uses_per_customer'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $CouponCampaignsTable createAlias(String alias) {
    return $CouponCampaignsTable(attachedDatabase, alias);
  }
}

class CouponCampaign extends DataClass implements Insertable<CouponCampaign> {
  final String id;
  final String name;
  final bool isActive;
  final DateTime? startsAt;
  final DateTime? endsAt;
  final String codeMode;
  final String? sharedCode;
  final String audience;
  final String? customerGroup;
  final String? assignedCustomerId;
  final String scope;
  final String? productId;
  final String? categoryId;
  final String discountType;
  final int? amountSatang;
  final int? percent;
  final int? maxDiscountSatang;
  final int? minSpendSatang;
  final int? maxUses;
  final int? maxUsesPerCustomer;
  final DateTime updatedAt;
  final String syncStatus;
  const CouponCampaign({
    required this.id,
    required this.name,
    required this.isActive,
    this.startsAt,
    this.endsAt,
    required this.codeMode,
    this.sharedCode,
    required this.audience,
    this.customerGroup,
    this.assignedCustomerId,
    required this.scope,
    this.productId,
    this.categoryId,
    required this.discountType,
    this.amountSatang,
    this.percent,
    this.maxDiscountSatang,
    this.minSpendSatang,
    this.maxUses,
    this.maxUsesPerCustomer,
    required this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['is_active'] = Variable<bool>(isActive);
    if (!nullToAbsent || startsAt != null) {
      map['starts_at'] = Variable<DateTime>(startsAt);
    }
    if (!nullToAbsent || endsAt != null) {
      map['ends_at'] = Variable<DateTime>(endsAt);
    }
    map['code_mode'] = Variable<String>(codeMode);
    if (!nullToAbsent || sharedCode != null) {
      map['shared_code'] = Variable<String>(sharedCode);
    }
    map['audience'] = Variable<String>(audience);
    if (!nullToAbsent || customerGroup != null) {
      map['customer_group'] = Variable<String>(customerGroup);
    }
    if (!nullToAbsent || assignedCustomerId != null) {
      map['assigned_customer_id'] = Variable<String>(assignedCustomerId);
    }
    map['scope'] = Variable<String>(scope);
    if (!nullToAbsent || productId != null) {
      map['product_id'] = Variable<String>(productId);
    }
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    map['discount_type'] = Variable<String>(discountType);
    if (!nullToAbsent || amountSatang != null) {
      map['amount_satang'] = Variable<int>(amountSatang);
    }
    if (!nullToAbsent || percent != null) {
      map['percent'] = Variable<int>(percent);
    }
    if (!nullToAbsent || maxDiscountSatang != null) {
      map['max_discount_satang'] = Variable<int>(maxDiscountSatang);
    }
    if (!nullToAbsent || minSpendSatang != null) {
      map['min_spend_satang'] = Variable<int>(minSpendSatang);
    }
    if (!nullToAbsent || maxUses != null) {
      map['max_uses'] = Variable<int>(maxUses);
    }
    if (!nullToAbsent || maxUsesPerCustomer != null) {
      map['max_uses_per_customer'] = Variable<int>(maxUsesPerCustomer);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  CouponCampaignsCompanion toCompanion(bool nullToAbsent) {
    return CouponCampaignsCompanion(
      id: Value(id),
      name: Value(name),
      isActive: Value(isActive),
      startsAt: startsAt == null && nullToAbsent
          ? const Value.absent()
          : Value(startsAt),
      endsAt: endsAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endsAt),
      codeMode: Value(codeMode),
      sharedCode: sharedCode == null && nullToAbsent
          ? const Value.absent()
          : Value(sharedCode),
      audience: Value(audience),
      customerGroup: customerGroup == null && nullToAbsent
          ? const Value.absent()
          : Value(customerGroup),
      assignedCustomerId: assignedCustomerId == null && nullToAbsent
          ? const Value.absent()
          : Value(assignedCustomerId),
      scope: Value(scope),
      productId: productId == null && nullToAbsent
          ? const Value.absent()
          : Value(productId),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      discountType: Value(discountType),
      amountSatang: amountSatang == null && nullToAbsent
          ? const Value.absent()
          : Value(amountSatang),
      percent: percent == null && nullToAbsent
          ? const Value.absent()
          : Value(percent),
      maxDiscountSatang: maxDiscountSatang == null && nullToAbsent
          ? const Value.absent()
          : Value(maxDiscountSatang),
      minSpendSatang: minSpendSatang == null && nullToAbsent
          ? const Value.absent()
          : Value(minSpendSatang),
      maxUses: maxUses == null && nullToAbsent
          ? const Value.absent()
          : Value(maxUses),
      maxUsesPerCustomer: maxUsesPerCustomer == null && nullToAbsent
          ? const Value.absent()
          : Value(maxUsesPerCustomer),
      updatedAt: Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory CouponCampaign.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CouponCampaign(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      startsAt: serializer.fromJson<DateTime?>(json['startsAt']),
      endsAt: serializer.fromJson<DateTime?>(json['endsAt']),
      codeMode: serializer.fromJson<String>(json['codeMode']),
      sharedCode: serializer.fromJson<String?>(json['sharedCode']),
      audience: serializer.fromJson<String>(json['audience']),
      customerGroup: serializer.fromJson<String?>(json['customerGroup']),
      assignedCustomerId: serializer.fromJson<String?>(
        json['assignedCustomerId'],
      ),
      scope: serializer.fromJson<String>(json['scope']),
      productId: serializer.fromJson<String?>(json['productId']),
      categoryId: serializer.fromJson<String?>(json['categoryId']),
      discountType: serializer.fromJson<String>(json['discountType']),
      amountSatang: serializer.fromJson<int?>(json['amountSatang']),
      percent: serializer.fromJson<int?>(json['percent']),
      maxDiscountSatang: serializer.fromJson<int?>(json['maxDiscountSatang']),
      minSpendSatang: serializer.fromJson<int?>(json['minSpendSatang']),
      maxUses: serializer.fromJson<int?>(json['maxUses']),
      maxUsesPerCustomer: serializer.fromJson<int?>(json['maxUsesPerCustomer']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'isActive': serializer.toJson<bool>(isActive),
      'startsAt': serializer.toJson<DateTime?>(startsAt),
      'endsAt': serializer.toJson<DateTime?>(endsAt),
      'codeMode': serializer.toJson<String>(codeMode),
      'sharedCode': serializer.toJson<String?>(sharedCode),
      'audience': serializer.toJson<String>(audience),
      'customerGroup': serializer.toJson<String?>(customerGroup),
      'assignedCustomerId': serializer.toJson<String?>(assignedCustomerId),
      'scope': serializer.toJson<String>(scope),
      'productId': serializer.toJson<String?>(productId),
      'categoryId': serializer.toJson<String?>(categoryId),
      'discountType': serializer.toJson<String>(discountType),
      'amountSatang': serializer.toJson<int?>(amountSatang),
      'percent': serializer.toJson<int?>(percent),
      'maxDiscountSatang': serializer.toJson<int?>(maxDiscountSatang),
      'minSpendSatang': serializer.toJson<int?>(minSpendSatang),
      'maxUses': serializer.toJson<int?>(maxUses),
      'maxUsesPerCustomer': serializer.toJson<int?>(maxUsesPerCustomer),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  CouponCampaign copyWith({
    String? id,
    String? name,
    bool? isActive,
    Value<DateTime?> startsAt = const Value.absent(),
    Value<DateTime?> endsAt = const Value.absent(),
    String? codeMode,
    Value<String?> sharedCode = const Value.absent(),
    String? audience,
    Value<String?> customerGroup = const Value.absent(),
    Value<String?> assignedCustomerId = const Value.absent(),
    String? scope,
    Value<String?> productId = const Value.absent(),
    Value<String?> categoryId = const Value.absent(),
    String? discountType,
    Value<int?> amountSatang = const Value.absent(),
    Value<int?> percent = const Value.absent(),
    Value<int?> maxDiscountSatang = const Value.absent(),
    Value<int?> minSpendSatang = const Value.absent(),
    Value<int?> maxUses = const Value.absent(),
    Value<int?> maxUsesPerCustomer = const Value.absent(),
    DateTime? updatedAt,
    String? syncStatus,
  }) => CouponCampaign(
    id: id ?? this.id,
    name: name ?? this.name,
    isActive: isActive ?? this.isActive,
    startsAt: startsAt.present ? startsAt.value : this.startsAt,
    endsAt: endsAt.present ? endsAt.value : this.endsAt,
    codeMode: codeMode ?? this.codeMode,
    sharedCode: sharedCode.present ? sharedCode.value : this.sharedCode,
    audience: audience ?? this.audience,
    customerGroup: customerGroup.present
        ? customerGroup.value
        : this.customerGroup,
    assignedCustomerId: assignedCustomerId.present
        ? assignedCustomerId.value
        : this.assignedCustomerId,
    scope: scope ?? this.scope,
    productId: productId.present ? productId.value : this.productId,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    discountType: discountType ?? this.discountType,
    amountSatang: amountSatang.present ? amountSatang.value : this.amountSatang,
    percent: percent.present ? percent.value : this.percent,
    maxDiscountSatang: maxDiscountSatang.present
        ? maxDiscountSatang.value
        : this.maxDiscountSatang,
    minSpendSatang: minSpendSatang.present
        ? minSpendSatang.value
        : this.minSpendSatang,
    maxUses: maxUses.present ? maxUses.value : this.maxUses,
    maxUsesPerCustomer: maxUsesPerCustomer.present
        ? maxUsesPerCustomer.value
        : this.maxUsesPerCustomer,
    updatedAt: updatedAt ?? this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  CouponCampaign copyWithCompanion(CouponCampaignsCompanion data) {
    return CouponCampaign(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      startsAt: data.startsAt.present ? data.startsAt.value : this.startsAt,
      endsAt: data.endsAt.present ? data.endsAt.value : this.endsAt,
      codeMode: data.codeMode.present ? data.codeMode.value : this.codeMode,
      sharedCode: data.sharedCode.present
          ? data.sharedCode.value
          : this.sharedCode,
      audience: data.audience.present ? data.audience.value : this.audience,
      customerGroup: data.customerGroup.present
          ? data.customerGroup.value
          : this.customerGroup,
      assignedCustomerId: data.assignedCustomerId.present
          ? data.assignedCustomerId.value
          : this.assignedCustomerId,
      scope: data.scope.present ? data.scope.value : this.scope,
      productId: data.productId.present ? data.productId.value : this.productId,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      discountType: data.discountType.present
          ? data.discountType.value
          : this.discountType,
      amountSatang: data.amountSatang.present
          ? data.amountSatang.value
          : this.amountSatang,
      percent: data.percent.present ? data.percent.value : this.percent,
      maxDiscountSatang: data.maxDiscountSatang.present
          ? data.maxDiscountSatang.value
          : this.maxDiscountSatang,
      minSpendSatang: data.minSpendSatang.present
          ? data.minSpendSatang.value
          : this.minSpendSatang,
      maxUses: data.maxUses.present ? data.maxUses.value : this.maxUses,
      maxUsesPerCustomer: data.maxUsesPerCustomer.present
          ? data.maxUsesPerCustomer.value
          : this.maxUsesPerCustomer,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CouponCampaign(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('isActive: $isActive, ')
          ..write('startsAt: $startsAt, ')
          ..write('endsAt: $endsAt, ')
          ..write('codeMode: $codeMode, ')
          ..write('sharedCode: $sharedCode, ')
          ..write('audience: $audience, ')
          ..write('customerGroup: $customerGroup, ')
          ..write('assignedCustomerId: $assignedCustomerId, ')
          ..write('scope: $scope, ')
          ..write('productId: $productId, ')
          ..write('categoryId: $categoryId, ')
          ..write('discountType: $discountType, ')
          ..write('amountSatang: $amountSatang, ')
          ..write('percent: $percent, ')
          ..write('maxDiscountSatang: $maxDiscountSatang, ')
          ..write('minSpendSatang: $minSpendSatang, ')
          ..write('maxUses: $maxUses, ')
          ..write('maxUsesPerCustomer: $maxUsesPerCustomer, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    name,
    isActive,
    startsAt,
    endsAt,
    codeMode,
    sharedCode,
    audience,
    customerGroup,
    assignedCustomerId,
    scope,
    productId,
    categoryId,
    discountType,
    amountSatang,
    percent,
    maxDiscountSatang,
    minSpendSatang,
    maxUses,
    maxUsesPerCustomer,
    updatedAt,
    syncStatus,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CouponCampaign &&
          other.id == this.id &&
          other.name == this.name &&
          other.isActive == this.isActive &&
          other.startsAt == this.startsAt &&
          other.endsAt == this.endsAt &&
          other.codeMode == this.codeMode &&
          other.sharedCode == this.sharedCode &&
          other.audience == this.audience &&
          other.customerGroup == this.customerGroup &&
          other.assignedCustomerId == this.assignedCustomerId &&
          other.scope == this.scope &&
          other.productId == this.productId &&
          other.categoryId == this.categoryId &&
          other.discountType == this.discountType &&
          other.amountSatang == this.amountSatang &&
          other.percent == this.percent &&
          other.maxDiscountSatang == this.maxDiscountSatang &&
          other.minSpendSatang == this.minSpendSatang &&
          other.maxUses == this.maxUses &&
          other.maxUsesPerCustomer == this.maxUsesPerCustomer &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class CouponCampaignsCompanion extends UpdateCompanion<CouponCampaign> {
  final Value<String> id;
  final Value<String> name;
  final Value<bool> isActive;
  final Value<DateTime?> startsAt;
  final Value<DateTime?> endsAt;
  final Value<String> codeMode;
  final Value<String?> sharedCode;
  final Value<String> audience;
  final Value<String?> customerGroup;
  final Value<String?> assignedCustomerId;
  final Value<String> scope;
  final Value<String?> productId;
  final Value<String?> categoryId;
  final Value<String> discountType;
  final Value<int?> amountSatang;
  final Value<int?> percent;
  final Value<int?> maxDiscountSatang;
  final Value<int?> minSpendSatang;
  final Value<int?> maxUses;
  final Value<int?> maxUsesPerCustomer;
  final Value<DateTime> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const CouponCampaignsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.isActive = const Value.absent(),
    this.startsAt = const Value.absent(),
    this.endsAt = const Value.absent(),
    this.codeMode = const Value.absent(),
    this.sharedCode = const Value.absent(),
    this.audience = const Value.absent(),
    this.customerGroup = const Value.absent(),
    this.assignedCustomerId = const Value.absent(),
    this.scope = const Value.absent(),
    this.productId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.discountType = const Value.absent(),
    this.amountSatang = const Value.absent(),
    this.percent = const Value.absent(),
    this.maxDiscountSatang = const Value.absent(),
    this.minSpendSatang = const Value.absent(),
    this.maxUses = const Value.absent(),
    this.maxUsesPerCustomer = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CouponCampaignsCompanion.insert({
    required String id,
    required String name,
    this.isActive = const Value.absent(),
    this.startsAt = const Value.absent(),
    this.endsAt = const Value.absent(),
    required String codeMode,
    this.sharedCode = const Value.absent(),
    required String audience,
    this.customerGroup = const Value.absent(),
    this.assignedCustomerId = const Value.absent(),
    required String scope,
    this.productId = const Value.absent(),
    this.categoryId = const Value.absent(),
    required String discountType,
    this.amountSatang = const Value.absent(),
    this.percent = const Value.absent(),
    this.maxDiscountSatang = const Value.absent(),
    this.minSpendSatang = const Value.absent(),
    this.maxUses = const Value.absent(),
    this.maxUsesPerCustomer = const Value.absent(),
    required DateTime updatedAt,
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       codeMode = Value(codeMode),
       audience = Value(audience),
       scope = Value(scope),
       discountType = Value(discountType),
       updatedAt = Value(updatedAt);
  static Insertable<CouponCampaign> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<bool>? isActive,
    Expression<DateTime>? startsAt,
    Expression<DateTime>? endsAt,
    Expression<String>? codeMode,
    Expression<String>? sharedCode,
    Expression<String>? audience,
    Expression<String>? customerGroup,
    Expression<String>? assignedCustomerId,
    Expression<String>? scope,
    Expression<String>? productId,
    Expression<String>? categoryId,
    Expression<String>? discountType,
    Expression<int>? amountSatang,
    Expression<int>? percent,
    Expression<int>? maxDiscountSatang,
    Expression<int>? minSpendSatang,
    Expression<int>? maxUses,
    Expression<int>? maxUsesPerCustomer,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (isActive != null) 'is_active': isActive,
      if (startsAt != null) 'starts_at': startsAt,
      if (endsAt != null) 'ends_at': endsAt,
      if (codeMode != null) 'code_mode': codeMode,
      if (sharedCode != null) 'shared_code': sharedCode,
      if (audience != null) 'audience': audience,
      if (customerGroup != null) 'customer_group': customerGroup,
      if (assignedCustomerId != null)
        'assigned_customer_id': assignedCustomerId,
      if (scope != null) 'scope': scope,
      if (productId != null) 'product_id': productId,
      if (categoryId != null) 'category_id': categoryId,
      if (discountType != null) 'discount_type': discountType,
      if (amountSatang != null) 'amount_satang': amountSatang,
      if (percent != null) 'percent': percent,
      if (maxDiscountSatang != null) 'max_discount_satang': maxDiscountSatang,
      if (minSpendSatang != null) 'min_spend_satang': minSpendSatang,
      if (maxUses != null) 'max_uses': maxUses,
      if (maxUsesPerCustomer != null)
        'max_uses_per_customer': maxUsesPerCustomer,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CouponCampaignsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<bool>? isActive,
    Value<DateTime?>? startsAt,
    Value<DateTime?>? endsAt,
    Value<String>? codeMode,
    Value<String?>? sharedCode,
    Value<String>? audience,
    Value<String?>? customerGroup,
    Value<String?>? assignedCustomerId,
    Value<String>? scope,
    Value<String?>? productId,
    Value<String?>? categoryId,
    Value<String>? discountType,
    Value<int?>? amountSatang,
    Value<int?>? percent,
    Value<int?>? maxDiscountSatang,
    Value<int?>? minSpendSatang,
    Value<int?>? maxUses,
    Value<int?>? maxUsesPerCustomer,
    Value<DateTime>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return CouponCampaignsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      isActive: isActive ?? this.isActive,
      startsAt: startsAt ?? this.startsAt,
      endsAt: endsAt ?? this.endsAt,
      codeMode: codeMode ?? this.codeMode,
      sharedCode: sharedCode ?? this.sharedCode,
      audience: audience ?? this.audience,
      customerGroup: customerGroup ?? this.customerGroup,
      assignedCustomerId: assignedCustomerId ?? this.assignedCustomerId,
      scope: scope ?? this.scope,
      productId: productId ?? this.productId,
      categoryId: categoryId ?? this.categoryId,
      discountType: discountType ?? this.discountType,
      amountSatang: amountSatang ?? this.amountSatang,
      percent: percent ?? this.percent,
      maxDiscountSatang: maxDiscountSatang ?? this.maxDiscountSatang,
      minSpendSatang: minSpendSatang ?? this.minSpendSatang,
      maxUses: maxUses ?? this.maxUses,
      maxUsesPerCustomer: maxUsesPerCustomer ?? this.maxUsesPerCustomer,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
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
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (startsAt.present) {
      map['starts_at'] = Variable<DateTime>(startsAt.value);
    }
    if (endsAt.present) {
      map['ends_at'] = Variable<DateTime>(endsAt.value);
    }
    if (codeMode.present) {
      map['code_mode'] = Variable<String>(codeMode.value);
    }
    if (sharedCode.present) {
      map['shared_code'] = Variable<String>(sharedCode.value);
    }
    if (audience.present) {
      map['audience'] = Variable<String>(audience.value);
    }
    if (customerGroup.present) {
      map['customer_group'] = Variable<String>(customerGroup.value);
    }
    if (assignedCustomerId.present) {
      map['assigned_customer_id'] = Variable<String>(assignedCustomerId.value);
    }
    if (scope.present) {
      map['scope'] = Variable<String>(scope.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (discountType.present) {
      map['discount_type'] = Variable<String>(discountType.value);
    }
    if (amountSatang.present) {
      map['amount_satang'] = Variable<int>(amountSatang.value);
    }
    if (percent.present) {
      map['percent'] = Variable<int>(percent.value);
    }
    if (maxDiscountSatang.present) {
      map['max_discount_satang'] = Variable<int>(maxDiscountSatang.value);
    }
    if (minSpendSatang.present) {
      map['min_spend_satang'] = Variable<int>(minSpendSatang.value);
    }
    if (maxUses.present) {
      map['max_uses'] = Variable<int>(maxUses.value);
    }
    if (maxUsesPerCustomer.present) {
      map['max_uses_per_customer'] = Variable<int>(maxUsesPerCustomer.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CouponCampaignsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('isActive: $isActive, ')
          ..write('startsAt: $startsAt, ')
          ..write('endsAt: $endsAt, ')
          ..write('codeMode: $codeMode, ')
          ..write('sharedCode: $sharedCode, ')
          ..write('audience: $audience, ')
          ..write('customerGroup: $customerGroup, ')
          ..write('assignedCustomerId: $assignedCustomerId, ')
          ..write('scope: $scope, ')
          ..write('productId: $productId, ')
          ..write('categoryId: $categoryId, ')
          ..write('discountType: $discountType, ')
          ..write('amountSatang: $amountSatang, ')
          ..write('percent: $percent, ')
          ..write('maxDiscountSatang: $maxDiscountSatang, ')
          ..write('minSpendSatang: $minSpendSatang, ')
          ..write('maxUses: $maxUses, ')
          ..write('maxUsesPerCustomer: $maxUsesPerCustomer, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CouponsTable extends Coupons with TableInfo<$CouponsTable, Coupon> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CouponsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _campaignIdMeta = const VerificationMeta(
    'campaignId',
  );
  @override
  late final GeneratedColumn<String> campaignId = GeneratedColumn<String>(
    'campaign_id',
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
    defaultValue: const Constant('unused'),
  );
  static const VerificationMeta _assignedCustomerIdMeta =
      const VerificationMeta('assignedCustomerId');
  @override
  late final GeneratedColumn<String> assignedCustomerId =
      GeneratedColumn<String>(
        'assigned_customer_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _usedSaleIdMeta = const VerificationMeta(
    'usedSaleId',
  );
  @override
  late final GeneratedColumn<String> usedSaleId = GeneratedColumn<String>(
    'used_sale_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _usedAtMeta = const VerificationMeta('usedAt');
  @override
  late final GeneratedColumn<DateTime> usedAt = GeneratedColumn<DateTime>(
    'used_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _usedCountMeta = const VerificationMeta(
    'usedCount',
  );
  @override
  late final GeneratedColumn<int> usedCount = GeneratedColumn<int>(
    'used_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('synced'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    code,
    campaignId,
    status,
    assignedCustomerId,
    usedSaleId,
    usedAt,
    usedCount,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'coupons';
  @override
  VerificationContext validateIntegrity(
    Insertable<Coupon> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('campaign_id')) {
      context.handle(
        _campaignIdMeta,
        campaignId.isAcceptableOrUnknown(data['campaign_id']!, _campaignIdMeta),
      );
    } else if (isInserting) {
      context.missing(_campaignIdMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('assigned_customer_id')) {
      context.handle(
        _assignedCustomerIdMeta,
        assignedCustomerId.isAcceptableOrUnknown(
          data['assigned_customer_id']!,
          _assignedCustomerIdMeta,
        ),
      );
    }
    if (data.containsKey('used_sale_id')) {
      context.handle(
        _usedSaleIdMeta,
        usedSaleId.isAcceptableOrUnknown(
          data['used_sale_id']!,
          _usedSaleIdMeta,
        ),
      );
    }
    if (data.containsKey('used_at')) {
      context.handle(
        _usedAtMeta,
        usedAt.isAcceptableOrUnknown(data['used_at']!, _usedAtMeta),
      );
    }
    if (data.containsKey('used_count')) {
      context.handle(
        _usedCountMeta,
        usedCount.isAcceptableOrUnknown(data['used_count']!, _usedCountMeta),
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
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {code};
  @override
  Coupon map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Coupon(
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      campaignId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}campaign_id'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      assignedCustomerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}assigned_customer_id'],
      ),
      usedSaleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}used_sale_id'],
      ),
      usedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}used_at'],
      ),
      usedCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}used_count'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $CouponsTable createAlias(String alias) {
    return $CouponsTable(attachedDatabase, alias);
  }
}

class Coupon extends DataClass implements Insertable<Coupon> {
  final String code;
  final String campaignId;
  final String status;
  final String? assignedCustomerId;
  final String? usedSaleId;
  final DateTime? usedAt;
  final int usedCount;
  final DateTime updatedAt;
  final String syncStatus;
  const Coupon({
    required this.code,
    required this.campaignId,
    required this.status,
    this.assignedCustomerId,
    this.usedSaleId,
    this.usedAt,
    required this.usedCount,
    required this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['code'] = Variable<String>(code);
    map['campaign_id'] = Variable<String>(campaignId);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || assignedCustomerId != null) {
      map['assigned_customer_id'] = Variable<String>(assignedCustomerId);
    }
    if (!nullToAbsent || usedSaleId != null) {
      map['used_sale_id'] = Variable<String>(usedSaleId);
    }
    if (!nullToAbsent || usedAt != null) {
      map['used_at'] = Variable<DateTime>(usedAt);
    }
    map['used_count'] = Variable<int>(usedCount);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  CouponsCompanion toCompanion(bool nullToAbsent) {
    return CouponsCompanion(
      code: Value(code),
      campaignId: Value(campaignId),
      status: Value(status),
      assignedCustomerId: assignedCustomerId == null && nullToAbsent
          ? const Value.absent()
          : Value(assignedCustomerId),
      usedSaleId: usedSaleId == null && nullToAbsent
          ? const Value.absent()
          : Value(usedSaleId),
      usedAt: usedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(usedAt),
      usedCount: Value(usedCount),
      updatedAt: Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory Coupon.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Coupon(
      code: serializer.fromJson<String>(json['code']),
      campaignId: serializer.fromJson<String>(json['campaignId']),
      status: serializer.fromJson<String>(json['status']),
      assignedCustomerId: serializer.fromJson<String?>(
        json['assignedCustomerId'],
      ),
      usedSaleId: serializer.fromJson<String?>(json['usedSaleId']),
      usedAt: serializer.fromJson<DateTime?>(json['usedAt']),
      usedCount: serializer.fromJson<int>(json['usedCount']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'code': serializer.toJson<String>(code),
      'campaignId': serializer.toJson<String>(campaignId),
      'status': serializer.toJson<String>(status),
      'assignedCustomerId': serializer.toJson<String?>(assignedCustomerId),
      'usedSaleId': serializer.toJson<String?>(usedSaleId),
      'usedAt': serializer.toJson<DateTime?>(usedAt),
      'usedCount': serializer.toJson<int>(usedCount),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  Coupon copyWith({
    String? code,
    String? campaignId,
    String? status,
    Value<String?> assignedCustomerId = const Value.absent(),
    Value<String?> usedSaleId = const Value.absent(),
    Value<DateTime?> usedAt = const Value.absent(),
    int? usedCount,
    DateTime? updatedAt,
    String? syncStatus,
  }) => Coupon(
    code: code ?? this.code,
    campaignId: campaignId ?? this.campaignId,
    status: status ?? this.status,
    assignedCustomerId: assignedCustomerId.present
        ? assignedCustomerId.value
        : this.assignedCustomerId,
    usedSaleId: usedSaleId.present ? usedSaleId.value : this.usedSaleId,
    usedAt: usedAt.present ? usedAt.value : this.usedAt,
    usedCount: usedCount ?? this.usedCount,
    updatedAt: updatedAt ?? this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  Coupon copyWithCompanion(CouponsCompanion data) {
    return Coupon(
      code: data.code.present ? data.code.value : this.code,
      campaignId: data.campaignId.present
          ? data.campaignId.value
          : this.campaignId,
      status: data.status.present ? data.status.value : this.status,
      assignedCustomerId: data.assignedCustomerId.present
          ? data.assignedCustomerId.value
          : this.assignedCustomerId,
      usedSaleId: data.usedSaleId.present
          ? data.usedSaleId.value
          : this.usedSaleId,
      usedAt: data.usedAt.present ? data.usedAt.value : this.usedAt,
      usedCount: data.usedCount.present ? data.usedCount.value : this.usedCount,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Coupon(')
          ..write('code: $code, ')
          ..write('campaignId: $campaignId, ')
          ..write('status: $status, ')
          ..write('assignedCustomerId: $assignedCustomerId, ')
          ..write('usedSaleId: $usedSaleId, ')
          ..write('usedAt: $usedAt, ')
          ..write('usedCount: $usedCount, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    code,
    campaignId,
    status,
    assignedCustomerId,
    usedSaleId,
    usedAt,
    usedCount,
    updatedAt,
    syncStatus,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Coupon &&
          other.code == this.code &&
          other.campaignId == this.campaignId &&
          other.status == this.status &&
          other.assignedCustomerId == this.assignedCustomerId &&
          other.usedSaleId == this.usedSaleId &&
          other.usedAt == this.usedAt &&
          other.usedCount == this.usedCount &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class CouponsCompanion extends UpdateCompanion<Coupon> {
  final Value<String> code;
  final Value<String> campaignId;
  final Value<String> status;
  final Value<String?> assignedCustomerId;
  final Value<String?> usedSaleId;
  final Value<DateTime?> usedAt;
  final Value<int> usedCount;
  final Value<DateTime> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const CouponsCompanion({
    this.code = const Value.absent(),
    this.campaignId = const Value.absent(),
    this.status = const Value.absent(),
    this.assignedCustomerId = const Value.absent(),
    this.usedSaleId = const Value.absent(),
    this.usedAt = const Value.absent(),
    this.usedCount = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CouponsCompanion.insert({
    required String code,
    required String campaignId,
    this.status = const Value.absent(),
    this.assignedCustomerId = const Value.absent(),
    this.usedSaleId = const Value.absent(),
    this.usedAt = const Value.absent(),
    this.usedCount = const Value.absent(),
    required DateTime updatedAt,
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : code = Value(code),
       campaignId = Value(campaignId),
       updatedAt = Value(updatedAt);
  static Insertable<Coupon> custom({
    Expression<String>? code,
    Expression<String>? campaignId,
    Expression<String>? status,
    Expression<String>? assignedCustomerId,
    Expression<String>? usedSaleId,
    Expression<DateTime>? usedAt,
    Expression<int>? usedCount,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (code != null) 'code': code,
      if (campaignId != null) 'campaign_id': campaignId,
      if (status != null) 'status': status,
      if (assignedCustomerId != null)
        'assigned_customer_id': assignedCustomerId,
      if (usedSaleId != null) 'used_sale_id': usedSaleId,
      if (usedAt != null) 'used_at': usedAt,
      if (usedCount != null) 'used_count': usedCount,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CouponsCompanion copyWith({
    Value<String>? code,
    Value<String>? campaignId,
    Value<String>? status,
    Value<String?>? assignedCustomerId,
    Value<String?>? usedSaleId,
    Value<DateTime?>? usedAt,
    Value<int>? usedCount,
    Value<DateTime>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return CouponsCompanion(
      code: code ?? this.code,
      campaignId: campaignId ?? this.campaignId,
      status: status ?? this.status,
      assignedCustomerId: assignedCustomerId ?? this.assignedCustomerId,
      usedSaleId: usedSaleId ?? this.usedSaleId,
      usedAt: usedAt ?? this.usedAt,
      usedCount: usedCount ?? this.usedCount,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (campaignId.present) {
      map['campaign_id'] = Variable<String>(campaignId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (assignedCustomerId.present) {
      map['assigned_customer_id'] = Variable<String>(assignedCustomerId.value);
    }
    if (usedSaleId.present) {
      map['used_sale_id'] = Variable<String>(usedSaleId.value);
    }
    if (usedAt.present) {
      map['used_at'] = Variable<DateTime>(usedAt.value);
    }
    if (usedCount.present) {
      map['used_count'] = Variable<int>(usedCount.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CouponsCompanion(')
          ..write('code: $code, ')
          ..write('campaignId: $campaignId, ')
          ..write('status: $status, ')
          ..write('assignedCustomerId: $assignedCustomerId, ')
          ..write('usedSaleId: $usedSaleId, ')
          ..write('usedAt: $usedAt, ')
          ..write('usedCount: $usedCount, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CouponRedemptionsTable extends CouponRedemptions
    with TableInfo<$CouponRedemptionsTable, CouponRedemption> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CouponRedemptionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _campaignIdMeta = const VerificationMeta(
    'campaignId',
  );
  @override
  late final GeneratedColumn<String> campaignId = GeneratedColumn<String>(
    'campaign_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _saleIdMeta = const VerificationMeta('saleId');
  @override
  late final GeneratedColumn<String> saleId = GeneratedColumn<String>(
    'sale_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _discountSatangMeta = const VerificationMeta(
    'discountSatang',
  );
  @override
  late final GeneratedColumn<int> discountSatang = GeneratedColumn<int>(
    'discount_satang',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    campaignId,
    code,
    customerId,
    saleId,
    discountSatang,
    kind,
    createdAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'coupon_redemptions';
  @override
  VerificationContext validateIntegrity(
    Insertable<CouponRedemption> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('campaign_id')) {
      context.handle(
        _campaignIdMeta,
        campaignId.isAcceptableOrUnknown(data['campaign_id']!, _campaignIdMeta),
      );
    } else if (isInserting) {
      context.missing(_campaignIdMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_customerIdMeta);
    }
    if (data.containsKey('sale_id')) {
      context.handle(
        _saleIdMeta,
        saleId.isAcceptableOrUnknown(data['sale_id']!, _saleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_saleIdMeta);
    }
    if (data.containsKey('discount_satang')) {
      context.handle(
        _discountSatangMeta,
        discountSatang.isAcceptableOrUnknown(
          data['discount_satang']!,
          _discountSatangMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_discountSatangMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CouponRedemption map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CouponRedemption(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      campaignId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}campaign_id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_id'],
      )!,
      saleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sale_id'],
      )!,
      discountSatang: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}discount_satang'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $CouponRedemptionsTable createAlias(String alias) {
    return $CouponRedemptionsTable(attachedDatabase, alias);
  }
}

class CouponRedemption extends DataClass
    implements Insertable<CouponRedemption> {
  final String id;
  final String campaignId;
  final String code;
  final String customerId;
  final String saleId;
  final int discountSatang;
  final String kind;
  final DateTime createdAt;
  final String syncStatus;
  const CouponRedemption({
    required this.id,
    required this.campaignId,
    required this.code,
    required this.customerId,
    required this.saleId,
    required this.discountSatang,
    required this.kind,
    required this.createdAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['campaign_id'] = Variable<String>(campaignId);
    map['code'] = Variable<String>(code);
    map['customer_id'] = Variable<String>(customerId);
    map['sale_id'] = Variable<String>(saleId);
    map['discount_satang'] = Variable<int>(discountSatang);
    map['kind'] = Variable<String>(kind);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  CouponRedemptionsCompanion toCompanion(bool nullToAbsent) {
    return CouponRedemptionsCompanion(
      id: Value(id),
      campaignId: Value(campaignId),
      code: Value(code),
      customerId: Value(customerId),
      saleId: Value(saleId),
      discountSatang: Value(discountSatang),
      kind: Value(kind),
      createdAt: Value(createdAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory CouponRedemption.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CouponRedemption(
      id: serializer.fromJson<String>(json['id']),
      campaignId: serializer.fromJson<String>(json['campaignId']),
      code: serializer.fromJson<String>(json['code']),
      customerId: serializer.fromJson<String>(json['customerId']),
      saleId: serializer.fromJson<String>(json['saleId']),
      discountSatang: serializer.fromJson<int>(json['discountSatang']),
      kind: serializer.fromJson<String>(json['kind']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'campaignId': serializer.toJson<String>(campaignId),
      'code': serializer.toJson<String>(code),
      'customerId': serializer.toJson<String>(customerId),
      'saleId': serializer.toJson<String>(saleId),
      'discountSatang': serializer.toJson<int>(discountSatang),
      'kind': serializer.toJson<String>(kind),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  CouponRedemption copyWith({
    String? id,
    String? campaignId,
    String? code,
    String? customerId,
    String? saleId,
    int? discountSatang,
    String? kind,
    DateTime? createdAt,
    String? syncStatus,
  }) => CouponRedemption(
    id: id ?? this.id,
    campaignId: campaignId ?? this.campaignId,
    code: code ?? this.code,
    customerId: customerId ?? this.customerId,
    saleId: saleId ?? this.saleId,
    discountSatang: discountSatang ?? this.discountSatang,
    kind: kind ?? this.kind,
    createdAt: createdAt ?? this.createdAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  CouponRedemption copyWithCompanion(CouponRedemptionsCompanion data) {
    return CouponRedemption(
      id: data.id.present ? data.id.value : this.id,
      campaignId: data.campaignId.present
          ? data.campaignId.value
          : this.campaignId,
      code: data.code.present ? data.code.value : this.code,
      customerId: data.customerId.present
          ? data.customerId.value
          : this.customerId,
      saleId: data.saleId.present ? data.saleId.value : this.saleId,
      discountSatang: data.discountSatang.present
          ? data.discountSatang.value
          : this.discountSatang,
      kind: data.kind.present ? data.kind.value : this.kind,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CouponRedemption(')
          ..write('id: $id, ')
          ..write('campaignId: $campaignId, ')
          ..write('code: $code, ')
          ..write('customerId: $customerId, ')
          ..write('saleId: $saleId, ')
          ..write('discountSatang: $discountSatang, ')
          ..write('kind: $kind, ')
          ..write('createdAt: $createdAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    campaignId,
    code,
    customerId,
    saleId,
    discountSatang,
    kind,
    createdAt,
    syncStatus,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CouponRedemption &&
          other.id == this.id &&
          other.campaignId == this.campaignId &&
          other.code == this.code &&
          other.customerId == this.customerId &&
          other.saleId == this.saleId &&
          other.discountSatang == this.discountSatang &&
          other.kind == this.kind &&
          other.createdAt == this.createdAt &&
          other.syncStatus == this.syncStatus);
}

class CouponRedemptionsCompanion extends UpdateCompanion<CouponRedemption> {
  final Value<String> id;
  final Value<String> campaignId;
  final Value<String> code;
  final Value<String> customerId;
  final Value<String> saleId;
  final Value<int> discountSatang;
  final Value<String> kind;
  final Value<DateTime> createdAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const CouponRedemptionsCompanion({
    this.id = const Value.absent(),
    this.campaignId = const Value.absent(),
    this.code = const Value.absent(),
    this.customerId = const Value.absent(),
    this.saleId = const Value.absent(),
    this.discountSatang = const Value.absent(),
    this.kind = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CouponRedemptionsCompanion.insert({
    required String id,
    required String campaignId,
    required String code,
    required String customerId,
    required String saleId,
    required int discountSatang,
    required String kind,
    required DateTime createdAt,
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       campaignId = Value(campaignId),
       code = Value(code),
       customerId = Value(customerId),
       saleId = Value(saleId),
       discountSatang = Value(discountSatang),
       kind = Value(kind),
       createdAt = Value(createdAt);
  static Insertable<CouponRedemption> custom({
    Expression<String>? id,
    Expression<String>? campaignId,
    Expression<String>? code,
    Expression<String>? customerId,
    Expression<String>? saleId,
    Expression<int>? discountSatang,
    Expression<String>? kind,
    Expression<DateTime>? createdAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (campaignId != null) 'campaign_id': campaignId,
      if (code != null) 'code': code,
      if (customerId != null) 'customer_id': customerId,
      if (saleId != null) 'sale_id': saleId,
      if (discountSatang != null) 'discount_satang': discountSatang,
      if (kind != null) 'kind': kind,
      if (createdAt != null) 'created_at': createdAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CouponRedemptionsCompanion copyWith({
    Value<String>? id,
    Value<String>? campaignId,
    Value<String>? code,
    Value<String>? customerId,
    Value<String>? saleId,
    Value<int>? discountSatang,
    Value<String>? kind,
    Value<DateTime>? createdAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return CouponRedemptionsCompanion(
      id: id ?? this.id,
      campaignId: campaignId ?? this.campaignId,
      code: code ?? this.code,
      customerId: customerId ?? this.customerId,
      saleId: saleId ?? this.saleId,
      discountSatang: discountSatang ?? this.discountSatang,
      kind: kind ?? this.kind,
      createdAt: createdAt ?? this.createdAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (campaignId.present) {
      map['campaign_id'] = Variable<String>(campaignId.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (saleId.present) {
      map['sale_id'] = Variable<String>(saleId.value);
    }
    if (discountSatang.present) {
      map['discount_satang'] = Variable<int>(discountSatang.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CouponRedemptionsCompanion(')
          ..write('id: $id, ')
          ..write('campaignId: $campaignId, ')
          ..write('code: $code, ')
          ..write('customerId: $customerId, ')
          ..write('saleId: $saleId, ')
          ..write('discountSatang: $discountSatang, ')
          ..write('kind: $kind, ')
          ..write('createdAt: $createdAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReceiptCouponSettingsTable extends ReceiptCouponSettings
    with TableInfo<$ReceiptCouponSettingsTable, ReceiptCouponSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReceiptCouponSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _campaignIdMeta = const VerificationMeta(
    'campaignId',
  );
  @override
  late final GeneratedColumn<String> campaignId = GeneratedColumn<String>(
    'campaign_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _minSpendMeta = const VerificationMeta(
    'minSpend',
  );
  @override
  late final GeneratedColumn<double> minSpend = GeneratedColumn<double>(
    'min_spend',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(300),
  );
  static const VerificationMeta _audienceMeta = const VerificationMeta(
    'audience',
  );
  @override
  late final GeneratedColumn<String> audience = GeneratedColumn<String>(
    'audience',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('members'),
  );
  static const VerificationMeta _headerTextMeta = const VerificationMeta(
    'headerText',
  );
  @override
  late final GeneratedColumn<String> headerText = GeneratedColumn<String>(
    'header_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    enabled,
    campaignId,
    minSpend,
    audience,
    headerText,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'receipt_coupon_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReceiptCouponSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('campaign_id')) {
      context.handle(
        _campaignIdMeta,
        campaignId.isAcceptableOrUnknown(data['campaign_id']!, _campaignIdMeta),
      );
    }
    if (data.containsKey('min_spend')) {
      context.handle(
        _minSpendMeta,
        minSpend.isAcceptableOrUnknown(data['min_spend']!, _minSpendMeta),
      );
    }
    if (data.containsKey('audience')) {
      context.handle(
        _audienceMeta,
        audience.isAcceptableOrUnknown(data['audience']!, _audienceMeta),
      );
    }
    if (data.containsKey('header_text')) {
      context.handle(
        _headerTextMeta,
        headerText.isAcceptableOrUnknown(data['header_text']!, _headerTextMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReceiptCouponSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReceiptCouponSetting(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      campaignId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}campaign_id'],
      ),
      minSpend: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}min_spend'],
      )!,
      audience: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audience'],
      )!,
      headerText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}header_text'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
    );
  }

  @override
  $ReceiptCouponSettingsTable createAlias(String alias) {
    return $ReceiptCouponSettingsTable(attachedDatabase, alias);
  }
}

class ReceiptCouponSetting extends DataClass
    implements Insertable<ReceiptCouponSetting> {
  final String id;
  final bool enabled;
  final String? campaignId;
  final double minSpend;
  final String audience;
  final String headerText;
  final DateTime? updatedAt;
  const ReceiptCouponSetting({
    required this.id,
    required this.enabled,
    this.campaignId,
    required this.minSpend,
    required this.audience,
    required this.headerText,
    this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['enabled'] = Variable<bool>(enabled);
    if (!nullToAbsent || campaignId != null) {
      map['campaign_id'] = Variable<String>(campaignId);
    }
    map['min_spend'] = Variable<double>(minSpend);
    map['audience'] = Variable<String>(audience);
    map['header_text'] = Variable<String>(headerText);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  ReceiptCouponSettingsCompanion toCompanion(bool nullToAbsent) {
    return ReceiptCouponSettingsCompanion(
      id: Value(id),
      enabled: Value(enabled),
      campaignId: campaignId == null && nullToAbsent
          ? const Value.absent()
          : Value(campaignId),
      minSpend: Value(minSpend),
      audience: Value(audience),
      headerText: Value(headerText),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
    );
  }

  factory ReceiptCouponSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReceiptCouponSetting(
      id: serializer.fromJson<String>(json['id']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      campaignId: serializer.fromJson<String?>(json['campaignId']),
      minSpend: serializer.fromJson<double>(json['minSpend']),
      audience: serializer.fromJson<String>(json['audience']),
      headerText: serializer.fromJson<String>(json['headerText']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'enabled': serializer.toJson<bool>(enabled),
      'campaignId': serializer.toJson<String?>(campaignId),
      'minSpend': serializer.toJson<double>(minSpend),
      'audience': serializer.toJson<String>(audience),
      'headerText': serializer.toJson<String>(headerText),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  ReceiptCouponSetting copyWith({
    String? id,
    bool? enabled,
    Value<String?> campaignId = const Value.absent(),
    double? minSpend,
    String? audience,
    String? headerText,
    Value<DateTime?> updatedAt = const Value.absent(),
  }) => ReceiptCouponSetting(
    id: id ?? this.id,
    enabled: enabled ?? this.enabled,
    campaignId: campaignId.present ? campaignId.value : this.campaignId,
    minSpend: minSpend ?? this.minSpend,
    audience: audience ?? this.audience,
    headerText: headerText ?? this.headerText,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
  );
  ReceiptCouponSetting copyWithCompanion(ReceiptCouponSettingsCompanion data) {
    return ReceiptCouponSetting(
      id: data.id.present ? data.id.value : this.id,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      campaignId: data.campaignId.present
          ? data.campaignId.value
          : this.campaignId,
      minSpend: data.minSpend.present ? data.minSpend.value : this.minSpend,
      audience: data.audience.present ? data.audience.value : this.audience,
      headerText: data.headerText.present
          ? data.headerText.value
          : this.headerText,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReceiptCouponSetting(')
          ..write('id: $id, ')
          ..write('enabled: $enabled, ')
          ..write('campaignId: $campaignId, ')
          ..write('minSpend: $minSpend, ')
          ..write('audience: $audience, ')
          ..write('headerText: $headerText, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    enabled,
    campaignId,
    minSpend,
    audience,
    headerText,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReceiptCouponSetting &&
          other.id == this.id &&
          other.enabled == this.enabled &&
          other.campaignId == this.campaignId &&
          other.minSpend == this.minSpend &&
          other.audience == this.audience &&
          other.headerText == this.headerText &&
          other.updatedAt == this.updatedAt);
}

class ReceiptCouponSettingsCompanion
    extends UpdateCompanion<ReceiptCouponSetting> {
  final Value<String> id;
  final Value<bool> enabled;
  final Value<String?> campaignId;
  final Value<double> minSpend;
  final Value<String> audience;
  final Value<String> headerText;
  final Value<DateTime?> updatedAt;
  final Value<int> rowid;
  const ReceiptCouponSettingsCompanion({
    this.id = const Value.absent(),
    this.enabled = const Value.absent(),
    this.campaignId = const Value.absent(),
    this.minSpend = const Value.absent(),
    this.audience = const Value.absent(),
    this.headerText = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReceiptCouponSettingsCompanion.insert({
    required String id,
    this.enabled = const Value.absent(),
    this.campaignId = const Value.absent(),
    this.minSpend = const Value.absent(),
    this.audience = const Value.absent(),
    this.headerText = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<ReceiptCouponSetting> custom({
    Expression<String>? id,
    Expression<bool>? enabled,
    Expression<String>? campaignId,
    Expression<double>? minSpend,
    Expression<String>? audience,
    Expression<String>? headerText,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (enabled != null) 'enabled': enabled,
      if (campaignId != null) 'campaign_id': campaignId,
      if (minSpend != null) 'min_spend': minSpend,
      if (audience != null) 'audience': audience,
      if (headerText != null) 'header_text': headerText,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReceiptCouponSettingsCompanion copyWith({
    Value<String>? id,
    Value<bool>? enabled,
    Value<String?>? campaignId,
    Value<double>? minSpend,
    Value<String>? audience,
    Value<String>? headerText,
    Value<DateTime?>? updatedAt,
    Value<int>? rowid,
  }) {
    return ReceiptCouponSettingsCompanion(
      id: id ?? this.id,
      enabled: enabled ?? this.enabled,
      campaignId: campaignId ?? this.campaignId,
      minSpend: minSpend ?? this.minSpend,
      audience: audience ?? this.audience,
      headerText: headerText ?? this.headerText,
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
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (campaignId.present) {
      map['campaign_id'] = Variable<String>(campaignId.value);
    }
    if (minSpend.present) {
      map['min_spend'] = Variable<double>(minSpend.value);
    }
    if (audience.present) {
      map['audience'] = Variable<String>(audience.value);
    }
    if (headerText.present) {
      map['header_text'] = Variable<String>(headerText.value);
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
    return (StringBuffer('ReceiptCouponSettingsCompanion(')
          ..write('id: $id, ')
          ..write('enabled: $enabled, ')
          ..write('campaignId: $campaignId, ')
          ..write('minSpend: $minSpend, ')
          ..write('audience: $audience, ')
          ..write('headerText: $headerText, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LaundryServicesTable extends LaundryServices
    with TableInfo<$LaundryServicesTable, LaundryService> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LaundryServicesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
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
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _goalMeta = const VerificationMeta('goal');
  @override
  late final GeneratedColumn<int> goal = GeneratedColumn<int>(
    'goal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(10),
  );
  static const VerificationMeta _rewardProductIdMeta = const VerificationMeta(
    'rewardProductId',
  );
  @override
  late final GeneratedColumn<String> rewardProductId = GeneratedColumn<String>(
    'reward_product_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _rewardProductNameMeta = const VerificationMeta(
    'rewardProductName',
  );
  @override
  late final GeneratedColumn<String> rewardProductName =
      GeneratedColumn<String>(
        'reward_product_name',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  static const VerificationMeta _rewardQuantityMeta = const VerificationMeta(
    'rewardQuantity',
  );
  @override
  late final GeneratedColumn<int> rewardQuantity = GeneratedColumn<int>(
    'reward_quantity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('purple'),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    productId,
    name,
    enabled,
    goal,
    rewardProductId,
    rewardProductName,
    rewardQuantity,
    color,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'laundry_services';
  @override
  VerificationContext validateIntegrity(
    Insertable<LaundryService> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('goal')) {
      context.handle(
        _goalMeta,
        goal.isAcceptableOrUnknown(data['goal']!, _goalMeta),
      );
    }
    if (data.containsKey('reward_product_id')) {
      context.handle(
        _rewardProductIdMeta,
        rewardProductId.isAcceptableOrUnknown(
          data['reward_product_id']!,
          _rewardProductIdMeta,
        ),
      );
    }
    if (data.containsKey('reward_product_name')) {
      context.handle(
        _rewardProductNameMeta,
        rewardProductName.isAcceptableOrUnknown(
          data['reward_product_name']!,
          _rewardProductNameMeta,
        ),
      );
    }
    if (data.containsKey('reward_quantity')) {
      context.handle(
        _rewardQuantityMeta,
        rewardQuantity.isAcceptableOrUnknown(
          data['reward_quantity']!,
          _rewardQuantityMeta,
        ),
      );
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {productId};
  @override
  LaundryService map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LaundryService(
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      goal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}goal'],
      )!,
      rewardProductId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reward_product_id'],
      )!,
      rewardProductName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reward_product_name'],
      )!,
      rewardQuantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reward_quantity'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
    );
  }

  @override
  $LaundryServicesTable createAlias(String alias) {
    return $LaundryServicesTable(attachedDatabase, alias);
  }
}

class LaundryService extends DataClass implements Insertable<LaundryService> {
  final String productId;
  final String name;
  final bool enabled;
  final int goal;
  final String rewardProductId;
  final String rewardProductName;
  final int rewardQuantity;
  final String color;
  final DateTime? updatedAt;
  const LaundryService({
    required this.productId,
    required this.name,
    required this.enabled,
    required this.goal,
    required this.rewardProductId,
    required this.rewardProductName,
    required this.rewardQuantity,
    required this.color,
    this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['product_id'] = Variable<String>(productId);
    map['name'] = Variable<String>(name);
    map['enabled'] = Variable<bool>(enabled);
    map['goal'] = Variable<int>(goal);
    map['reward_product_id'] = Variable<String>(rewardProductId);
    map['reward_product_name'] = Variable<String>(rewardProductName);
    map['reward_quantity'] = Variable<int>(rewardQuantity);
    map['color'] = Variable<String>(color);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  LaundryServicesCompanion toCompanion(bool nullToAbsent) {
    return LaundryServicesCompanion(
      productId: Value(productId),
      name: Value(name),
      enabled: Value(enabled),
      goal: Value(goal),
      rewardProductId: Value(rewardProductId),
      rewardProductName: Value(rewardProductName),
      rewardQuantity: Value(rewardQuantity),
      color: Value(color),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
    );
  }

  factory LaundryService.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LaundryService(
      productId: serializer.fromJson<String>(json['productId']),
      name: serializer.fromJson<String>(json['name']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      goal: serializer.fromJson<int>(json['goal']),
      rewardProductId: serializer.fromJson<String>(json['rewardProductId']),
      rewardProductName: serializer.fromJson<String>(json['rewardProductName']),
      rewardQuantity: serializer.fromJson<int>(json['rewardQuantity']),
      color: serializer.fromJson<String>(json['color']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'productId': serializer.toJson<String>(productId),
      'name': serializer.toJson<String>(name),
      'enabled': serializer.toJson<bool>(enabled),
      'goal': serializer.toJson<int>(goal),
      'rewardProductId': serializer.toJson<String>(rewardProductId),
      'rewardProductName': serializer.toJson<String>(rewardProductName),
      'rewardQuantity': serializer.toJson<int>(rewardQuantity),
      'color': serializer.toJson<String>(color),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  LaundryService copyWith({
    String? productId,
    String? name,
    bool? enabled,
    int? goal,
    String? rewardProductId,
    String? rewardProductName,
    int? rewardQuantity,
    String? color,
    Value<DateTime?> updatedAt = const Value.absent(),
  }) => LaundryService(
    productId: productId ?? this.productId,
    name: name ?? this.name,
    enabled: enabled ?? this.enabled,
    goal: goal ?? this.goal,
    rewardProductId: rewardProductId ?? this.rewardProductId,
    rewardProductName: rewardProductName ?? this.rewardProductName,
    rewardQuantity: rewardQuantity ?? this.rewardQuantity,
    color: color ?? this.color,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
  );
  LaundryService copyWithCompanion(LaundryServicesCompanion data) {
    return LaundryService(
      productId: data.productId.present ? data.productId.value : this.productId,
      name: data.name.present ? data.name.value : this.name,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      goal: data.goal.present ? data.goal.value : this.goal,
      rewardProductId: data.rewardProductId.present
          ? data.rewardProductId.value
          : this.rewardProductId,
      rewardProductName: data.rewardProductName.present
          ? data.rewardProductName.value
          : this.rewardProductName,
      rewardQuantity: data.rewardQuantity.present
          ? data.rewardQuantity.value
          : this.rewardQuantity,
      color: data.color.present ? data.color.value : this.color,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LaundryService(')
          ..write('productId: $productId, ')
          ..write('name: $name, ')
          ..write('enabled: $enabled, ')
          ..write('goal: $goal, ')
          ..write('rewardProductId: $rewardProductId, ')
          ..write('rewardProductName: $rewardProductName, ')
          ..write('rewardQuantity: $rewardQuantity, ')
          ..write('color: $color, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    productId,
    name,
    enabled,
    goal,
    rewardProductId,
    rewardProductName,
    rewardQuantity,
    color,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LaundryService &&
          other.productId == this.productId &&
          other.name == this.name &&
          other.enabled == this.enabled &&
          other.goal == this.goal &&
          other.rewardProductId == this.rewardProductId &&
          other.rewardProductName == this.rewardProductName &&
          other.rewardQuantity == this.rewardQuantity &&
          other.color == this.color &&
          other.updatedAt == this.updatedAt);
}

class LaundryServicesCompanion extends UpdateCompanion<LaundryService> {
  final Value<String> productId;
  final Value<String> name;
  final Value<bool> enabled;
  final Value<int> goal;
  final Value<String> rewardProductId;
  final Value<String> rewardProductName;
  final Value<int> rewardQuantity;
  final Value<String> color;
  final Value<DateTime?> updatedAt;
  final Value<int> rowid;
  const LaundryServicesCompanion({
    this.productId = const Value.absent(),
    this.name = const Value.absent(),
    this.enabled = const Value.absent(),
    this.goal = const Value.absent(),
    this.rewardProductId = const Value.absent(),
    this.rewardProductName = const Value.absent(),
    this.rewardQuantity = const Value.absent(),
    this.color = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LaundryServicesCompanion.insert({
    required String productId,
    required String name,
    this.enabled = const Value.absent(),
    this.goal = const Value.absent(),
    this.rewardProductId = const Value.absent(),
    this.rewardProductName = const Value.absent(),
    this.rewardQuantity = const Value.absent(),
    this.color = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : productId = Value(productId),
       name = Value(name);
  static Insertable<LaundryService> custom({
    Expression<String>? productId,
    Expression<String>? name,
    Expression<bool>? enabled,
    Expression<int>? goal,
    Expression<String>? rewardProductId,
    Expression<String>? rewardProductName,
    Expression<int>? rewardQuantity,
    Expression<String>? color,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (productId != null) 'product_id': productId,
      if (name != null) 'name': name,
      if (enabled != null) 'enabled': enabled,
      if (goal != null) 'goal': goal,
      if (rewardProductId != null) 'reward_product_id': rewardProductId,
      if (rewardProductName != null) 'reward_product_name': rewardProductName,
      if (rewardQuantity != null) 'reward_quantity': rewardQuantity,
      if (color != null) 'color': color,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LaundryServicesCompanion copyWith({
    Value<String>? productId,
    Value<String>? name,
    Value<bool>? enabled,
    Value<int>? goal,
    Value<String>? rewardProductId,
    Value<String>? rewardProductName,
    Value<int>? rewardQuantity,
    Value<String>? color,
    Value<DateTime?>? updatedAt,
    Value<int>? rowid,
  }) {
    return LaundryServicesCompanion(
      productId: productId ?? this.productId,
      name: name ?? this.name,
      enabled: enabled ?? this.enabled,
      goal: goal ?? this.goal,
      rewardProductId: rewardProductId ?? this.rewardProductId,
      rewardProductName: rewardProductName ?? this.rewardProductName,
      rewardQuantity: rewardQuantity ?? this.rewardQuantity,
      color: color ?? this.color,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (goal.present) {
      map['goal'] = Variable<int>(goal.value);
    }
    if (rewardProductId.present) {
      map['reward_product_id'] = Variable<String>(rewardProductId.value);
    }
    if (rewardProductName.present) {
      map['reward_product_name'] = Variable<String>(rewardProductName.value);
    }
    if (rewardQuantity.present) {
      map['reward_quantity'] = Variable<int>(rewardQuantity.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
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
    return (StringBuffer('LaundryServicesCompanion(')
          ..write('productId: $productId, ')
          ..write('name: $name, ')
          ..write('enabled: $enabled, ')
          ..write('goal: $goal, ')
          ..write('rewardProductId: $rewardProductId, ')
          ..write('rewardProductName: $rewardProductName, ')
          ..write('rewardQuantity: $rewardQuantity, ')
          ..write('color: $color, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LaundryCardsTable extends LaundryCards
    with TableInfo<$LaundryCardsTable, LaundryCard> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LaundryCardsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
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
  static const VerificationMeta _balanceMeta = const VerificationMeta(
    'balance',
  );
  @override
  late final GeneratedColumn<int> balance = GeneratedColumn<int>(
    'balance',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    customerId,
    productId,
    name,
    balance,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'laundry_cards';
  @override
  VerificationContext validateIntegrity(
    Insertable<LaundryCard> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_customerIdMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('balance')) {
      context.handle(
        _balanceMeta,
        balance.isAcceptableOrUnknown(data['balance']!, _balanceMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {customerId, productId};
  @override
  LaundryCard map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LaundryCard(
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_id'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      balance: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}balance'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
    );
  }

  @override
  $LaundryCardsTable createAlias(String alias) {
    return $LaundryCardsTable(attachedDatabase, alias);
  }
}

class LaundryCard extends DataClass implements Insertable<LaundryCard> {
  final String customerId;
  final String productId;
  final String name;
  final int balance;
  final DateTime? updatedAt;
  const LaundryCard({
    required this.customerId,
    required this.productId,
    required this.name,
    required this.balance,
    this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['customer_id'] = Variable<String>(customerId);
    map['product_id'] = Variable<String>(productId);
    map['name'] = Variable<String>(name);
    map['balance'] = Variable<int>(balance);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  LaundryCardsCompanion toCompanion(bool nullToAbsent) {
    return LaundryCardsCompanion(
      customerId: Value(customerId),
      productId: Value(productId),
      name: Value(name),
      balance: Value(balance),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
    );
  }

  factory LaundryCard.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LaundryCard(
      customerId: serializer.fromJson<String>(json['customerId']),
      productId: serializer.fromJson<String>(json['productId']),
      name: serializer.fromJson<String>(json['name']),
      balance: serializer.fromJson<int>(json['balance']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'customerId': serializer.toJson<String>(customerId),
      'productId': serializer.toJson<String>(productId),
      'name': serializer.toJson<String>(name),
      'balance': serializer.toJson<int>(balance),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  LaundryCard copyWith({
    String? customerId,
    String? productId,
    String? name,
    int? balance,
    Value<DateTime?> updatedAt = const Value.absent(),
  }) => LaundryCard(
    customerId: customerId ?? this.customerId,
    productId: productId ?? this.productId,
    name: name ?? this.name,
    balance: balance ?? this.balance,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
  );
  LaundryCard copyWithCompanion(LaundryCardsCompanion data) {
    return LaundryCard(
      customerId: data.customerId.present
          ? data.customerId.value
          : this.customerId,
      productId: data.productId.present ? data.productId.value : this.productId,
      name: data.name.present ? data.name.value : this.name,
      balance: data.balance.present ? data.balance.value : this.balance,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LaundryCard(')
          ..write('customerId: $customerId, ')
          ..write('productId: $productId, ')
          ..write('name: $name, ')
          ..write('balance: $balance, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(customerId, productId, name, balance, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LaundryCard &&
          other.customerId == this.customerId &&
          other.productId == this.productId &&
          other.name == this.name &&
          other.balance == this.balance &&
          other.updatedAt == this.updatedAt);
}

class LaundryCardsCompanion extends UpdateCompanion<LaundryCard> {
  final Value<String> customerId;
  final Value<String> productId;
  final Value<String> name;
  final Value<int> balance;
  final Value<DateTime?> updatedAt;
  final Value<int> rowid;
  const LaundryCardsCompanion({
    this.customerId = const Value.absent(),
    this.productId = const Value.absent(),
    this.name = const Value.absent(),
    this.balance = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LaundryCardsCompanion.insert({
    required String customerId,
    required String productId,
    required String name,
    this.balance = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : customerId = Value(customerId),
       productId = Value(productId),
       name = Value(name);
  static Insertable<LaundryCard> custom({
    Expression<String>? customerId,
    Expression<String>? productId,
    Expression<String>? name,
    Expression<int>? balance,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (customerId != null) 'customer_id': customerId,
      if (productId != null) 'product_id': productId,
      if (name != null) 'name': name,
      if (balance != null) 'balance': balance,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LaundryCardsCompanion copyWith({
    Value<String>? customerId,
    Value<String>? productId,
    Value<String>? name,
    Value<int>? balance,
    Value<DateTime?>? updatedAt,
    Value<int>? rowid,
  }) {
    return LaundryCardsCompanion(
      customerId: customerId ?? this.customerId,
      productId: productId ?? this.productId,
      name: name ?? this.name,
      balance: balance ?? this.balance,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (balance.present) {
      map['balance'] = Variable<int>(balance.value);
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
    return (StringBuffer('LaundryCardsCompanion(')
          ..write('customerId: $customerId, ')
          ..write('productId: $productId, ')
          ..write('name: $name, ')
          ..write('balance: $balance, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $StorageLocationsTable storageLocations = $StorageLocationsTable(
    this,
  );
  late final $ProductsTable products = $ProductsTable(this);
  late final $ProductBatchesTable productBatches = $ProductBatchesTable(this);
  late final $ProductStockByLocationTable productStockByLocation =
      $ProductStockByLocationTable(this);
  late final $ProductLocationAssignmentsTable productLocationAssignments =
      $ProductLocationAssignmentsTable(this);
  late final $SalesTable sales = $SalesTable(this);
  late final $SaleItemsTable saleItems = $SaleItemsTable(this);
  late final $StockMovementsTable stockMovements = $StockMovementsTable(this);
  late final $SyncOutboxTable syncOutbox = $SyncOutboxTable(this);
  late final $SyncLogsTable syncLogs = $SyncLogsTable(this);
  late final $SyncHistoryItemsTable syncHistoryItems = $SyncHistoryItemsTable(
    this,
  );
  late final $StaffTable staff = $StaffTable(this);
  late final $CustomersTable customers = $CustomersTable(this);
  late final $LoyaltySettingsTable loyaltySettings = $LoyaltySettingsTable(
    this,
  );
  late final $ManualDiscountSettingsTable manualDiscountSettings =
      $ManualDiscountSettingsTable(this);
  late final $MoneyServiceSettingsTable moneyServiceSettings =
      $MoneyServiceSettingsTable(this);
  late final $MoneyServiceOrdersTable moneyServiceOrders =
      $MoneyServiceOrdersTable(this);
  late final $PromotionsTable promotions = $PromotionsTable(this);
  late final $CouponCampaignsTable couponCampaigns = $CouponCampaignsTable(
    this,
  );
  late final $CouponsTable coupons = $CouponsTable(this);
  late final $CouponRedemptionsTable couponRedemptions =
      $CouponRedemptionsTable(this);
  late final $ReceiptCouponSettingsTable receiptCouponSettings =
      $ReceiptCouponSettingsTable(this);
  late final $LaundryServicesTable laundryServices = $LaundryServicesTable(
    this,
  );
  late final $LaundryCardsTable laundryCards = $LaundryCardsTable(this);
  late final Index idxStorageLocationsCode = Index(
    'idx_storage_locations_code',
    'CREATE UNIQUE INDEX idx_storage_locations_code ON storage_locations (code)',
  );
  late final Index idxProductsBarcode = Index(
    'idx_products_barcode',
    'CREATE UNIQUE INDEX idx_products_barcode ON products (barcode)',
  );
  late final Index idxProductsSku = Index(
    'idx_products_sku',
    'CREATE UNIQUE INDEX idx_products_sku ON products (sku)',
  );
  late final Index idxProductsCategoryId = Index(
    'idx_products_category_id',
    'CREATE INDEX idx_products_category_id ON products (category_id)',
  );
  late final Index idxProductBatchesProductId = Index(
    'idx_product_batches_product_id',
    'CREATE INDEX idx_product_batches_product_id ON product_batches (product_id)',
  );
  late final Index idxProductBatchesExpiryDate = Index(
    'idx_product_batches_expiry_date',
    'CREATE INDEX idx_product_batches_expiry_date ON product_batches (expiry_date)',
  );
  late final Index idxProductStockByLocationProduct = Index(
    'idx_product_stock_by_location_product',
    'CREATE INDEX idx_product_stock_by_location_product ON product_stock_by_location (product_id)',
  );
  late final Index idxProductStockByLocationUnique = Index(
    'idx_product_stock_by_location_unique',
    'CREATE UNIQUE INDEX idx_product_stock_by_location_unique ON product_stock_by_location (product_id, location_id)',
  );
  late final Index idxProductLocationAssignmentsProduct = Index(
    'idx_product_location_assignments_product',
    'CREATE INDEX idx_product_location_assignments_product ON product_location_assignments (product_id)',
  );
  late final Index idxProductLocationAssignmentsUnique = Index(
    'idx_product_location_assignments_unique',
    'CREATE UNIQUE INDEX idx_product_location_assignments_unique ON product_location_assignments (product_id, location_id)',
  );
  late final Index idxSaleItemsSaleId = Index(
    'idx_sale_items_sale_id',
    'CREATE INDEX idx_sale_items_sale_id ON sale_items (sale_id)',
  );
  late final Index idxStockMovementsProductId = Index(
    'idx_stock_movements_product_id',
    'CREATE INDEX idx_stock_movements_product_id ON stock_movements (product_id)',
  );
  late final Index idxStockMovementsReference = Index(
    'idx_stock_movements_reference',
    'CREATE INDEX idx_stock_movements_reference ON stock_movements (reference_type, reference_id)',
  );
  late final Index idxSyncOutboxEntity = Index(
    'idx_sync_outbox_entity',
    'CREATE INDEX idx_sync_outbox_entity ON sync_outbox (entity_type, entity_id)',
  );
  late final Index idxSyncLogsFinishedAt = Index(
    'idx_sync_logs_finished_at',
    'CREATE INDEX idx_sync_logs_finished_at ON sync_logs (finished_at)',
  );
  late final Index idxSyncHistoryItemsBucketSyncedAt = Index(
    'idx_sync_history_items_bucket_synced_at',
    'CREATE INDEX idx_sync_history_items_bucket_synced_at ON sync_history_items (bucket_id, synced_at)',
  );
  late final CategoryDao categoryDao = CategoryDao(this as AppDatabase);
  late final StorageLocationDao storageLocationDao = StorageLocationDao(
    this as AppDatabase,
  );
  late final LocationCountDao locationCountDao = LocationCountDao(
    this as AppDatabase,
  );
  late final ProductDao productDao = ProductDao(this as AppDatabase);
  late final ProductBatchDao productBatchDao = ProductBatchDao(
    this as AppDatabase,
  );
  late final ProductStockByLocationDao productStockByLocationDao =
      ProductStockByLocationDao(this as AppDatabase);
  late final ProductLocationAssignmentDao productLocationAssignmentDao =
      ProductLocationAssignmentDao(this as AppDatabase);
  late final SaleDao saleDao = SaleDao(this as AppDatabase);
  late final StaffDao staffDao = StaffDao(this as AppDatabase);
  late final CustomerDao customerDao = CustomerDao(this as AppDatabase);
  late final ManualDiscountSettingsDao manualDiscountSettingsDao =
      ManualDiscountSettingsDao(this as AppDatabase);
  late final MoneyServiceDao moneyServiceDao = MoneyServiceDao(
    this as AppDatabase,
  );
  late final PromotionDao promotionDao = PromotionDao(this as AppDatabase);
  late final CouponDao couponDao = CouponDao(this as AppDatabase);
  late final LaundryDao laundryDao = LaundryDao(this as AppDatabase);
  late final SyncOutboxDao syncOutboxDao = SyncOutboxDao(this as AppDatabase);
  late final SyncLogDao syncLogDao = SyncLogDao(this as AppDatabase);
  late final SyncEntityDao syncEntityDao = SyncEntityDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    categories,
    storageLocations,
    products,
    productBatches,
    productStockByLocation,
    productLocationAssignments,
    sales,
    saleItems,
    stockMovements,
    syncOutbox,
    syncLogs,
    syncHistoryItems,
    staff,
    customers,
    loyaltySettings,
    manualDiscountSettings,
    moneyServiceSettings,
    moneyServiceOrders,
    promotions,
    couponCampaigns,
    coupons,
    couponRedemptions,
    receiptCouponSettings,
    laundryServices,
    laundryCards,
    idxStorageLocationsCode,
    idxProductsBarcode,
    idxProductsSku,
    idxProductsCategoryId,
    idxProductBatchesProductId,
    idxProductBatchesExpiryDate,
    idxProductStockByLocationProduct,
    idxProductStockByLocationUnique,
    idxProductLocationAssignmentsProduct,
    idxProductLocationAssignmentsUnique,
    idxSaleItemsSaleId,
    idxStockMovementsProductId,
    idxStockMovementsReference,
    idxSyncOutboxEntity,
    idxSyncLogsFinishedAt,
    idxSyncHistoryItemsBucketSyncedAt,
  ];
}

typedef $$CategoriesTableCreateCompanionBuilder =
    CategoriesCompanion Function({
      required String id,
      required String name,
      Value<int> sortOrder,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$CategoriesTableUpdateCompanionBuilder =
    CategoriesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<int> sortOrder,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$CategoriesTableReferences
    extends BaseReferences<_$AppDatabase, $CategoriesTable, Category> {
  $$CategoriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ProductsTable, List<Product>> _productsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.products,
    aliasName: 'categories__id__products__category_id',
  );

  $$ProductsTableProcessedTableManager get productsRefs {
    final manager = $$ProductsTableTableManager(
      $_db,
      $_db.products,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_productsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableFilterComposer({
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

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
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

  Expression<bool> productsRefs(
    Expression<bool> Function($$ProductsTableFilterComposer f) f,
  ) {
    final $$ProductsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableFilterComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableOrderingComposer({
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

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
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

class $$CategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableAnnotationComposer({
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

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> productsRefs<T extends Object>(
    Expression<T> Function($$ProductsTableAnnotationComposer a) f,
  ) {
    final $$ProductsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableAnnotationComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoriesTable,
          Category,
          $$CategoriesTableFilterComposer,
          $$CategoriesTableOrderingComposer,
          $$CategoriesTableAnnotationComposer,
          $$CategoriesTableCreateCompanionBuilder,
          $$CategoriesTableUpdateCompanionBuilder,
          (Category, $$CategoriesTableReferences),
          Category,
          PrefetchHooks Function({bool productsRefs})
        > {
  $$CategoriesTableTableManager(_$AppDatabase db, $CategoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion(
                id: id,
                name: name,
                sortOrder: sortOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<int> sortOrder = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion.insert(
                id: id,
                name: name,
                sortOrder: sortOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$CategoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({productsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (productsRefs) db.products],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (productsRefs)
                    await $_getPrefetchedData<
                      Category,
                      $CategoriesTable,
                      Product
                    >(
                      currentTable: table,
                      referencedTable: $$CategoriesTableReferences
                          ._productsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$CategoriesTableReferences(
                            db,
                            table,
                            p0,
                          ).productsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.categoryId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoriesTable,
      Category,
      $$CategoriesTableFilterComposer,
      $$CategoriesTableOrderingComposer,
      $$CategoriesTableAnnotationComposer,
      $$CategoriesTableCreateCompanionBuilder,
      $$CategoriesTableUpdateCompanionBuilder,
      (Category, $$CategoriesTableReferences),
      Category,
      PrefetchHooks Function({bool productsRefs})
    >;
typedef $$StorageLocationsTableCreateCompanionBuilder =
    StorageLocationsCompanion Function({
      required String id,
      required String code,
      required String name,
      Value<String?> zone,
      Value<int> sortOrder,
      Value<bool> isActive,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });
typedef $$StorageLocationsTableUpdateCompanionBuilder =
    StorageLocationsCompanion Function({
      Value<String> id,
      Value<String> code,
      Value<String> name,
      Value<String?> zone,
      Value<int> sortOrder,
      Value<bool> isActive,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });

final class $$StorageLocationsTableReferences
    extends
        BaseReferences<_$AppDatabase, $StorageLocationsTable, StorageLocation> {
  $$StorageLocationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$ProductsTable, List<Product>> _productsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.products,
    aliasName: 'storage_locations__id__products__primary_location_id',
  );

  $$ProductsTableProcessedTableManager get productsRefs {
    final manager = $$ProductsTableTableManager($_db, $_db.products).filter(
      (f) => f.primaryLocationId.id.sqlEquals($_itemColumn<String>('id')!),
    );

    final cache = $_typedResult.readTableOrNull(_productsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ProductBatchesTable, List<ProductBatch>>
  _productBatchesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.productBatches,
    aliasName: 'storage_locations__id__product_batches__location_id',
  );

  $$ProductBatchesTableProcessedTableManager get productBatchesRefs {
    final manager = $$ProductBatchesTableTableManager(
      $_db,
      $_db.productBatches,
    ).filter((f) => f.locationId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_productBatchesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $ProductStockByLocationTable,
    List<ProductLocationStock>
  >
  _productStockByLocationRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.productStockByLocation,
        aliasName:
            'storage_locations__id__product_stock_by_location__location_id',
      );

  $$ProductStockByLocationTableProcessedTableManager
  get productStockByLocationRefs {
    final manager = $$ProductStockByLocationTableTableManager(
      $_db,
      $_db.productStockByLocation,
    ).filter((f) => f.locationId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _productStockByLocationRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $ProductLocationAssignmentsTable,
    List<ProductLocationAssignment>
  >
  _productLocationAssignmentsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.productLocationAssignments,
        aliasName:
            'storage_locations__id__product_location_assignments__location_id',
      );

  $$ProductLocationAssignmentsTableProcessedTableManager
  get productLocationAssignmentsRefs {
    final manager = $$ProductLocationAssignmentsTableTableManager(
      $_db,
      $_db.productLocationAssignments,
    ).filter((f) => f.locationId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _productLocationAssignmentsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$StockMovementsTable, List<StockMovement>>
  _stockMovementsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.stockMovements,
    aliasName: 'storage_locations__id__stock_movements__location_id',
  );

  $$StockMovementsTableProcessedTableManager get stockMovementsRefs {
    final manager = $$StockMovementsTableTableManager(
      $_db,
      $_db.stockMovements,
    ).filter((f) => f.locationId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_stockMovementsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$StorageLocationsTableFilterComposer
    extends Composer<_$AppDatabase, $StorageLocationsTable> {
  $$StorageLocationsTableFilterComposer({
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

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get zone => $composableBuilder(
    column: $table.zone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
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

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> productsRefs(
    Expression<bool> Function($$ProductsTableFilterComposer f) f,
  ) {
    final $$ProductsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.primaryLocationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableFilterComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> productBatchesRefs(
    Expression<bool> Function($$ProductBatchesTableFilterComposer f) f,
  ) {
    final $$ProductBatchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.productBatches,
      getReferencedColumn: (t) => t.locationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductBatchesTableFilterComposer(
            $db: $db,
            $table: $db.productBatches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> productStockByLocationRefs(
    Expression<bool> Function($$ProductStockByLocationTableFilterComposer f) f,
  ) {
    final $$ProductStockByLocationTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.productStockByLocation,
          getReferencedColumn: (t) => t.locationId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ProductStockByLocationTableFilterComposer(
                $db: $db,
                $table: $db.productStockByLocation,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> productLocationAssignmentsRefs(
    Expression<bool> Function($$ProductLocationAssignmentsTableFilterComposer f)
    f,
  ) {
    final $$ProductLocationAssignmentsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.productLocationAssignments,
          getReferencedColumn: (t) => t.locationId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ProductLocationAssignmentsTableFilterComposer(
                $db: $db,
                $table: $db.productLocationAssignments,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> stockMovementsRefs(
    Expression<bool> Function($$StockMovementsTableFilterComposer f) f,
  ) {
    final $$StockMovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockMovements,
      getReferencedColumn: (t) => t.locationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockMovementsTableFilterComposer(
            $db: $db,
            $table: $db.stockMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$StorageLocationsTableOrderingComposer
    extends Composer<_$AppDatabase, $StorageLocationsTable> {
  $$StorageLocationsTableOrderingComposer({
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

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get zone => $composableBuilder(
    column: $table.zone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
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

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StorageLocationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StorageLocationsTable> {
  $$StorageLocationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get zone =>
      $composableBuilder(column: $table.zone, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );

  Expression<T> productsRefs<T extends Object>(
    Expression<T> Function($$ProductsTableAnnotationComposer a) f,
  ) {
    final $$ProductsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.primaryLocationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableAnnotationComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> productBatchesRefs<T extends Object>(
    Expression<T> Function($$ProductBatchesTableAnnotationComposer a) f,
  ) {
    final $$ProductBatchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.productBatches,
      getReferencedColumn: (t) => t.locationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductBatchesTableAnnotationComposer(
            $db: $db,
            $table: $db.productBatches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> productStockByLocationRefs<T extends Object>(
    Expression<T> Function($$ProductStockByLocationTableAnnotationComposer a) f,
  ) {
    final $$ProductStockByLocationTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.productStockByLocation,
          getReferencedColumn: (t) => t.locationId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ProductStockByLocationTableAnnotationComposer(
                $db: $db,
                $table: $db.productStockByLocation,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> productLocationAssignmentsRefs<T extends Object>(
    Expression<T> Function(
      $$ProductLocationAssignmentsTableAnnotationComposer a,
    )
    f,
  ) {
    final $$ProductLocationAssignmentsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.productLocationAssignments,
          getReferencedColumn: (t) => t.locationId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ProductLocationAssignmentsTableAnnotationComposer(
                $db: $db,
                $table: $db.productLocationAssignments,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> stockMovementsRefs<T extends Object>(
    Expression<T> Function($$StockMovementsTableAnnotationComposer a) f,
  ) {
    final $$StockMovementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockMovements,
      getReferencedColumn: (t) => t.locationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockMovementsTableAnnotationComposer(
            $db: $db,
            $table: $db.stockMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$StorageLocationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StorageLocationsTable,
          StorageLocation,
          $$StorageLocationsTableFilterComposer,
          $$StorageLocationsTableOrderingComposer,
          $$StorageLocationsTableAnnotationComposer,
          $$StorageLocationsTableCreateCompanionBuilder,
          $$StorageLocationsTableUpdateCompanionBuilder,
          (StorageLocation, $$StorageLocationsTableReferences),
          StorageLocation,
          PrefetchHooks Function({
            bool productsRefs,
            bool productBatchesRefs,
            bool productStockByLocationRefs,
            bool productLocationAssignmentsRefs,
            bool stockMovementsRefs,
          })
        > {
  $$StorageLocationsTableTableManager(
    _$AppDatabase db,
    $StorageLocationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StorageLocationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StorageLocationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StorageLocationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> zone = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StorageLocationsCompanion(
                id: id,
                code: code,
                name: name,
                zone: zone,
                sortOrder: sortOrder,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String code,
                required String name,
                Value<String?> zone = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StorageLocationsCompanion.insert(
                id: id,
                code: code,
                name: name,
                zone: zone,
                sortOrder: sortOrder,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$StorageLocationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                productsRefs = false,
                productBatchesRefs = false,
                productStockByLocationRefs = false,
                productLocationAssignmentsRefs = false,
                stockMovementsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (productsRefs) db.products,
                    if (productBatchesRefs) db.productBatches,
                    if (productStockByLocationRefs) db.productStockByLocation,
                    if (productLocationAssignmentsRefs)
                      db.productLocationAssignments,
                    if (stockMovementsRefs) db.stockMovements,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (productsRefs)
                        await $_getPrefetchedData<
                          StorageLocation,
                          $StorageLocationsTable,
                          Product
                        >(
                          currentTable: table,
                          referencedTable: $$StorageLocationsTableReferences
                              ._productsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StorageLocationsTableReferences(
                                db,
                                table,
                                p0,
                              ).productsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.primaryLocationId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (productBatchesRefs)
                        await $_getPrefetchedData<
                          StorageLocation,
                          $StorageLocationsTable,
                          ProductBatch
                        >(
                          currentTable: table,
                          referencedTable: $$StorageLocationsTableReferences
                              ._productBatchesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StorageLocationsTableReferences(
                                db,
                                table,
                                p0,
                              ).productBatchesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.locationId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (productStockByLocationRefs)
                        await $_getPrefetchedData<
                          StorageLocation,
                          $StorageLocationsTable,
                          ProductLocationStock
                        >(
                          currentTable: table,
                          referencedTable: $$StorageLocationsTableReferences
                              ._productStockByLocationRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StorageLocationsTableReferences(
                                db,
                                table,
                                p0,
                              ).productStockByLocationRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.locationId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (productLocationAssignmentsRefs)
                        await $_getPrefetchedData<
                          StorageLocation,
                          $StorageLocationsTable,
                          ProductLocationAssignment
                        >(
                          currentTable: table,
                          referencedTable: $$StorageLocationsTableReferences
                              ._productLocationAssignmentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StorageLocationsTableReferences(
                                db,
                                table,
                                p0,
                              ).productLocationAssignmentsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.locationId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (stockMovementsRefs)
                        await $_getPrefetchedData<
                          StorageLocation,
                          $StorageLocationsTable,
                          StockMovement
                        >(
                          currentTable: table,
                          referencedTable: $$StorageLocationsTableReferences
                              ._stockMovementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StorageLocationsTableReferences(
                                db,
                                table,
                                p0,
                              ).stockMovementsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.locationId == item.id,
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

typedef $$StorageLocationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StorageLocationsTable,
      StorageLocation,
      $$StorageLocationsTableFilterComposer,
      $$StorageLocationsTableOrderingComposer,
      $$StorageLocationsTableAnnotationComposer,
      $$StorageLocationsTableCreateCompanionBuilder,
      $$StorageLocationsTableUpdateCompanionBuilder,
      (StorageLocation, $$StorageLocationsTableReferences),
      StorageLocation,
      PrefetchHooks Function({
        bool productsRefs,
        bool productBatchesRefs,
        bool productStockByLocationRefs,
        bool productLocationAssignmentsRefs,
        bool stockMovementsRefs,
      })
    >;
typedef $$ProductsTableCreateCompanionBuilder =
    ProductsCompanion Function({
      required String id,
      Value<String?> barcode,
      Value<String?> sku,
      required String name,
      Value<String?> categoryId,
      Value<String> unit,
      required double price,
      Value<double?> cost,
      Value<int> stock,
      Value<bool> isActive,
      Value<bool> isQuickKey,
      Value<bool> isVatable,
      Value<bool> earnsPoints,
      Value<bool> tracksExpiry,
      Value<int?> expiryAlertDays,
      Value<int?> defaultShelfLifeDays,
      Value<String?> primaryLocationId,
      Value<String?> imageLocalPath,
      Value<String?> imageStoragePath,
      Value<String?> imageUrl,
      Value<DateTime?> imageUpdatedAt,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });
typedef $$ProductsTableUpdateCompanionBuilder =
    ProductsCompanion Function({
      Value<String> id,
      Value<String?> barcode,
      Value<String?> sku,
      Value<String> name,
      Value<String?> categoryId,
      Value<String> unit,
      Value<double> price,
      Value<double?> cost,
      Value<int> stock,
      Value<bool> isActive,
      Value<bool> isQuickKey,
      Value<bool> isVatable,
      Value<bool> earnsPoints,
      Value<bool> tracksExpiry,
      Value<int?> expiryAlertDays,
      Value<int?> defaultShelfLifeDays,
      Value<String?> primaryLocationId,
      Value<String?> imageLocalPath,
      Value<String?> imageStoragePath,
      Value<String?> imageUrl,
      Value<DateTime?> imageUpdatedAt,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });

final class $$ProductsTableReferences
    extends BaseReferences<_$AppDatabase, $ProductsTable, Product> {
  $$ProductsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CategoriesTable _categoryIdTable(_$AppDatabase db) =>
      db.categories.createAlias('products__category_id__categories__id');

  $$CategoriesTableProcessedTableManager? get categoryId {
    final $_column = $_itemColumn<String>('category_id');
    if ($_column == null) return null;
    final manager = $$CategoriesTableTableManager(
      $_db,
      $_db.categories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $StorageLocationsTable _primaryLocationIdTable(_$AppDatabase db) => db
      .storageLocations
      .createAlias('products__primary_location_id__storage_locations__id');

  $$StorageLocationsTableProcessedTableManager? get primaryLocationId {
    final $_column = $_itemColumn<String>('primary_location_id');
    if ($_column == null) return null;
    final manager = $$StorageLocationsTableTableManager(
      $_db,
      $_db.storageLocations,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_primaryLocationIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ProductBatchesTable, List<ProductBatch>>
  _productBatchesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.productBatches,
    aliasName: 'products__id__product_batches__product_id',
  );

  $$ProductBatchesTableProcessedTableManager get productBatchesRefs {
    final manager = $$ProductBatchesTableTableManager(
      $_db,
      $_db.productBatches,
    ).filter((f) => f.productId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_productBatchesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $ProductStockByLocationTable,
    List<ProductLocationStock>
  >
  _productStockByLocationRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.productStockByLocation,
        aliasName: 'products__id__product_stock_by_location__product_id',
      );

  $$ProductStockByLocationTableProcessedTableManager
  get productStockByLocationRefs {
    final manager = $$ProductStockByLocationTableTableManager(
      $_db,
      $_db.productStockByLocation,
    ).filter((f) => f.productId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _productStockByLocationRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $ProductLocationAssignmentsTable,
    List<ProductLocationAssignment>
  >
  _productLocationAssignmentsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.productLocationAssignments,
        aliasName: 'products__id__product_location_assignments__product_id',
      );

  $$ProductLocationAssignmentsTableProcessedTableManager
  get productLocationAssignmentsRefs {
    final manager = $$ProductLocationAssignmentsTableTableManager(
      $_db,
      $_db.productLocationAssignments,
    ).filter((f) => f.productId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _productLocationAssignmentsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SaleItemsTable, List<SaleItem>>
  _saleItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.saleItems,
    aliasName: 'products__id__sale_items__product_id',
  );

  $$SaleItemsTableProcessedTableManager get saleItemsRefs {
    final manager = $$SaleItemsTableTableManager(
      $_db,
      $_db.saleItems,
    ).filter((f) => f.productId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_saleItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$StockMovementsTable, List<StockMovement>>
  _stockMovementsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.stockMovements,
    aliasName: 'products__id__stock_movements__product_id',
  );

  $$StockMovementsTableProcessedTableManager get stockMovementsRefs {
    final manager = $$StockMovementsTableTableManager(
      $_db,
      $_db.stockMovements,
    ).filter((f) => f.productId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_stockMovementsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProductsTableFilterComposer
    extends Composer<_$AppDatabase, $ProductsTable> {
  $$ProductsTableFilterComposer({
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

  ColumnFilters<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sku => $composableBuilder(
    column: $table.sku,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cost => $composableBuilder(
    column: $table.cost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stock => $composableBuilder(
    column: $table.stock,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isQuickKey => $composableBuilder(
    column: $table.isQuickKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isVatable => $composableBuilder(
    column: $table.isVatable,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get earnsPoints => $composableBuilder(
    column: $table.earnsPoints,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get tracksExpiry => $composableBuilder(
    column: $table.tracksExpiry,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expiryAlertDays => $composableBuilder(
    column: $table.expiryAlertDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get defaultShelfLifeDays => $composableBuilder(
    column: $table.defaultShelfLifeDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageLocalPath => $composableBuilder(
    column: $table.imageLocalPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageStoragePath => $composableBuilder(
    column: $table.imageStoragePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get imageUpdatedAt => $composableBuilder(
    column: $table.imageUpdatedAt,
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

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );

  $$CategoriesTableFilterComposer get categoryId {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableFilterComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StorageLocationsTableFilterComposer get primaryLocationId {
    final $$StorageLocationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.primaryLocationId,
      referencedTable: $db.storageLocations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StorageLocationsTableFilterComposer(
            $db: $db,
            $table: $db.storageLocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> productBatchesRefs(
    Expression<bool> Function($$ProductBatchesTableFilterComposer f) f,
  ) {
    final $$ProductBatchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.productBatches,
      getReferencedColumn: (t) => t.productId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductBatchesTableFilterComposer(
            $db: $db,
            $table: $db.productBatches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> productStockByLocationRefs(
    Expression<bool> Function($$ProductStockByLocationTableFilterComposer f) f,
  ) {
    final $$ProductStockByLocationTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.productStockByLocation,
          getReferencedColumn: (t) => t.productId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ProductStockByLocationTableFilterComposer(
                $db: $db,
                $table: $db.productStockByLocation,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> productLocationAssignmentsRefs(
    Expression<bool> Function($$ProductLocationAssignmentsTableFilterComposer f)
    f,
  ) {
    final $$ProductLocationAssignmentsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.productLocationAssignments,
          getReferencedColumn: (t) => t.productId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ProductLocationAssignmentsTableFilterComposer(
                $db: $db,
                $table: $db.productLocationAssignments,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> saleItemsRefs(
    Expression<bool> Function($$SaleItemsTableFilterComposer f) f,
  ) {
    final $$SaleItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.saleItems,
      getReferencedColumn: (t) => t.productId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SaleItemsTableFilterComposer(
            $db: $db,
            $table: $db.saleItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> stockMovementsRefs(
    Expression<bool> Function($$StockMovementsTableFilterComposer f) f,
  ) {
    final $$StockMovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockMovements,
      getReferencedColumn: (t) => t.productId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockMovementsTableFilterComposer(
            $db: $db,
            $table: $db.stockMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProductsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductsTable> {
  $$ProductsTableOrderingComposer({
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

  ColumnOrderings<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sku => $composableBuilder(
    column: $table.sku,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cost => $composableBuilder(
    column: $table.cost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stock => $composableBuilder(
    column: $table.stock,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isQuickKey => $composableBuilder(
    column: $table.isQuickKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isVatable => $composableBuilder(
    column: $table.isVatable,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get earnsPoints => $composableBuilder(
    column: $table.earnsPoints,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get tracksExpiry => $composableBuilder(
    column: $table.tracksExpiry,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expiryAlertDays => $composableBuilder(
    column: $table.expiryAlertDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get defaultShelfLifeDays => $composableBuilder(
    column: $table.defaultShelfLifeDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageLocalPath => $composableBuilder(
    column: $table.imageLocalPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageStoragePath => $composableBuilder(
    column: $table.imageStoragePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get imageUpdatedAt => $composableBuilder(
    column: $table.imageUpdatedAt,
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

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  $$CategoriesTableOrderingComposer get categoryId {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StorageLocationsTableOrderingComposer get primaryLocationId {
    final $$StorageLocationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.primaryLocationId,
      referencedTable: $db.storageLocations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StorageLocationsTableOrderingComposer(
            $db: $db,
            $table: $db.storageLocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProductsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductsTable> {
  $$ProductsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get barcode =>
      $composableBuilder(column: $table.barcode, builder: (column) => column);

  GeneratedColumn<String> get sku =>
      $composableBuilder(column: $table.sku, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<double> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  GeneratedColumn<double> get cost =>
      $composableBuilder(column: $table.cost, builder: (column) => column);

  GeneratedColumn<int> get stock =>
      $composableBuilder(column: $table.stock, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<bool> get isQuickKey => $composableBuilder(
    column: $table.isQuickKey,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isVatable =>
      $composableBuilder(column: $table.isVatable, builder: (column) => column);

  GeneratedColumn<bool> get earnsPoints => $composableBuilder(
    column: $table.earnsPoints,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get tracksExpiry => $composableBuilder(
    column: $table.tracksExpiry,
    builder: (column) => column,
  );

  GeneratedColumn<int> get expiryAlertDays => $composableBuilder(
    column: $table.expiryAlertDays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get defaultShelfLifeDays => $composableBuilder(
    column: $table.defaultShelfLifeDays,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imageLocalPath => $composableBuilder(
    column: $table.imageLocalPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imageStoragePath => $composableBuilder(
    column: $table.imageStoragePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imageUrl =>
      $composableBuilder(column: $table.imageUrl, builder: (column) => column);

  GeneratedColumn<DateTime> get imageUpdatedAt => $composableBuilder(
    column: $table.imageUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );

  $$CategoriesTableAnnotationComposer get categoryId {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StorageLocationsTableAnnotationComposer get primaryLocationId {
    final $$StorageLocationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.primaryLocationId,
      referencedTable: $db.storageLocations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StorageLocationsTableAnnotationComposer(
            $db: $db,
            $table: $db.storageLocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> productBatchesRefs<T extends Object>(
    Expression<T> Function($$ProductBatchesTableAnnotationComposer a) f,
  ) {
    final $$ProductBatchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.productBatches,
      getReferencedColumn: (t) => t.productId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductBatchesTableAnnotationComposer(
            $db: $db,
            $table: $db.productBatches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> productStockByLocationRefs<T extends Object>(
    Expression<T> Function($$ProductStockByLocationTableAnnotationComposer a) f,
  ) {
    final $$ProductStockByLocationTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.productStockByLocation,
          getReferencedColumn: (t) => t.productId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ProductStockByLocationTableAnnotationComposer(
                $db: $db,
                $table: $db.productStockByLocation,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> productLocationAssignmentsRefs<T extends Object>(
    Expression<T> Function(
      $$ProductLocationAssignmentsTableAnnotationComposer a,
    )
    f,
  ) {
    final $$ProductLocationAssignmentsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.productLocationAssignments,
          getReferencedColumn: (t) => t.productId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ProductLocationAssignmentsTableAnnotationComposer(
                $db: $db,
                $table: $db.productLocationAssignments,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> saleItemsRefs<T extends Object>(
    Expression<T> Function($$SaleItemsTableAnnotationComposer a) f,
  ) {
    final $$SaleItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.saleItems,
      getReferencedColumn: (t) => t.productId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SaleItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.saleItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> stockMovementsRefs<T extends Object>(
    Expression<T> Function($$StockMovementsTableAnnotationComposer a) f,
  ) {
    final $$StockMovementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockMovements,
      getReferencedColumn: (t) => t.productId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockMovementsTableAnnotationComposer(
            $db: $db,
            $table: $db.stockMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProductsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductsTable,
          Product,
          $$ProductsTableFilterComposer,
          $$ProductsTableOrderingComposer,
          $$ProductsTableAnnotationComposer,
          $$ProductsTableCreateCompanionBuilder,
          $$ProductsTableUpdateCompanionBuilder,
          (Product, $$ProductsTableReferences),
          Product,
          PrefetchHooks Function({
            bool categoryId,
            bool primaryLocationId,
            bool productBatchesRefs,
            bool productStockByLocationRefs,
            bool productLocationAssignmentsRefs,
            bool saleItemsRefs,
            bool stockMovementsRefs,
          })
        > {
  $$ProductsTableTableManager(_$AppDatabase db, $ProductsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> barcode = const Value.absent(),
                Value<String?> sku = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<double> price = const Value.absent(),
                Value<double?> cost = const Value.absent(),
                Value<int> stock = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<bool> isQuickKey = const Value.absent(),
                Value<bool> isVatable = const Value.absent(),
                Value<bool> earnsPoints = const Value.absent(),
                Value<bool> tracksExpiry = const Value.absent(),
                Value<int?> expiryAlertDays = const Value.absent(),
                Value<int?> defaultShelfLifeDays = const Value.absent(),
                Value<String?> primaryLocationId = const Value.absent(),
                Value<String?> imageLocalPath = const Value.absent(),
                Value<String?> imageStoragePath = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                Value<DateTime?> imageUpdatedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductsCompanion(
                id: id,
                barcode: barcode,
                sku: sku,
                name: name,
                categoryId: categoryId,
                unit: unit,
                price: price,
                cost: cost,
                stock: stock,
                isActive: isActive,
                isQuickKey: isQuickKey,
                isVatable: isVatable,
                earnsPoints: earnsPoints,
                tracksExpiry: tracksExpiry,
                expiryAlertDays: expiryAlertDays,
                defaultShelfLifeDays: defaultShelfLifeDays,
                primaryLocationId: primaryLocationId,
                imageLocalPath: imageLocalPath,
                imageStoragePath: imageStoragePath,
                imageUrl: imageUrl,
                imageUpdatedAt: imageUpdatedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> barcode = const Value.absent(),
                Value<String?> sku = const Value.absent(),
                required String name,
                Value<String?> categoryId = const Value.absent(),
                Value<String> unit = const Value.absent(),
                required double price,
                Value<double?> cost = const Value.absent(),
                Value<int> stock = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<bool> isQuickKey = const Value.absent(),
                Value<bool> isVatable = const Value.absent(),
                Value<bool> earnsPoints = const Value.absent(),
                Value<bool> tracksExpiry = const Value.absent(),
                Value<int?> expiryAlertDays = const Value.absent(),
                Value<int?> defaultShelfLifeDays = const Value.absent(),
                Value<String?> primaryLocationId = const Value.absent(),
                Value<String?> imageLocalPath = const Value.absent(),
                Value<String?> imageStoragePath = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                Value<DateTime?> imageUpdatedAt = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductsCompanion.insert(
                id: id,
                barcode: barcode,
                sku: sku,
                name: name,
                categoryId: categoryId,
                unit: unit,
                price: price,
                cost: cost,
                stock: stock,
                isActive: isActive,
                isQuickKey: isQuickKey,
                isVatable: isVatable,
                earnsPoints: earnsPoints,
                tracksExpiry: tracksExpiry,
                expiryAlertDays: expiryAlertDays,
                defaultShelfLifeDays: defaultShelfLifeDays,
                primaryLocationId: primaryLocationId,
                imageLocalPath: imageLocalPath,
                imageStoragePath: imageStoragePath,
                imageUrl: imageUrl,
                imageUpdatedAt: imageUpdatedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ProductsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                categoryId = false,
                primaryLocationId = false,
                productBatchesRefs = false,
                productStockByLocationRefs = false,
                productLocationAssignmentsRefs = false,
                saleItemsRefs = false,
                stockMovementsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (productBatchesRefs) db.productBatches,
                    if (productStockByLocationRefs) db.productStockByLocation,
                    if (productLocationAssignmentsRefs)
                      db.productLocationAssignments,
                    if (saleItemsRefs) db.saleItems,
                    if (stockMovementsRefs) db.stockMovements,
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
                        if (categoryId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.categoryId,
                                    referencedTable: $$ProductsTableReferences
                                        ._categoryIdTable(db),
                                    referencedColumn: $$ProductsTableReferences
                                        ._categoryIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }
                        if (primaryLocationId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.primaryLocationId,
                                    referencedTable: $$ProductsTableReferences
                                        ._primaryLocationIdTable(db),
                                    referencedColumn: $$ProductsTableReferences
                                        ._primaryLocationIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (productBatchesRefs)
                        await $_getPrefetchedData<
                          Product,
                          $ProductsTable,
                          ProductBatch
                        >(
                          currentTable: table,
                          referencedTable: $$ProductsTableReferences
                              ._productBatchesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProductsTableReferences(
                                db,
                                table,
                                p0,
                              ).productBatchesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.productId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (productStockByLocationRefs)
                        await $_getPrefetchedData<
                          Product,
                          $ProductsTable,
                          ProductLocationStock
                        >(
                          currentTable: table,
                          referencedTable: $$ProductsTableReferences
                              ._productStockByLocationRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProductsTableReferences(
                                db,
                                table,
                                p0,
                              ).productStockByLocationRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.productId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (productLocationAssignmentsRefs)
                        await $_getPrefetchedData<
                          Product,
                          $ProductsTable,
                          ProductLocationAssignment
                        >(
                          currentTable: table,
                          referencedTable: $$ProductsTableReferences
                              ._productLocationAssignmentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProductsTableReferences(
                                db,
                                table,
                                p0,
                              ).productLocationAssignmentsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.productId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (saleItemsRefs)
                        await $_getPrefetchedData<
                          Product,
                          $ProductsTable,
                          SaleItem
                        >(
                          currentTable: table,
                          referencedTable: $$ProductsTableReferences
                              ._saleItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProductsTableReferences(
                                db,
                                table,
                                p0,
                              ).saleItemsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.productId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (stockMovementsRefs)
                        await $_getPrefetchedData<
                          Product,
                          $ProductsTable,
                          StockMovement
                        >(
                          currentTable: table,
                          referencedTable: $$ProductsTableReferences
                              ._stockMovementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProductsTableReferences(
                                db,
                                table,
                                p0,
                              ).stockMovementsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.productId == item.id,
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

typedef $$ProductsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductsTable,
      Product,
      $$ProductsTableFilterComposer,
      $$ProductsTableOrderingComposer,
      $$ProductsTableAnnotationComposer,
      $$ProductsTableCreateCompanionBuilder,
      $$ProductsTableUpdateCompanionBuilder,
      (Product, $$ProductsTableReferences),
      Product,
      PrefetchHooks Function({
        bool categoryId,
        bool primaryLocationId,
        bool productBatchesRefs,
        bool productStockByLocationRefs,
        bool productLocationAssignmentsRefs,
        bool saleItemsRefs,
        bool stockMovementsRefs,
      })
    >;
typedef $$ProductBatchesTableCreateCompanionBuilder =
    ProductBatchesCompanion Function({
      required String id,
      required String productId,
      Value<int> quantity,
      required DateTime expiryDate,
      required DateTime receivedAt,
      Value<String?> lotCode,
      Value<String?> locationId,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });
typedef $$ProductBatchesTableUpdateCompanionBuilder =
    ProductBatchesCompanion Function({
      Value<String> id,
      Value<String> productId,
      Value<int> quantity,
      Value<DateTime> expiryDate,
      Value<DateTime> receivedAt,
      Value<String?> lotCode,
      Value<String?> locationId,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });

final class $$ProductBatchesTableReferences
    extends BaseReferences<_$AppDatabase, $ProductBatchesTable, ProductBatch> {
  $$ProductBatchesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProductsTable _productIdTable(_$AppDatabase db) =>
      db.products.createAlias('product_batches__product_id__products__id');

  $$ProductsTableProcessedTableManager get productId {
    final $_column = $_itemColumn<String>('product_id')!;

    final manager = $$ProductsTableTableManager(
      $_db,
      $_db.products,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $StorageLocationsTable _locationIdTable(_$AppDatabase db) => db
      .storageLocations
      .createAlias('product_batches__location_id__storage_locations__id');

  $$StorageLocationsTableProcessedTableManager? get locationId {
    final $_column = $_itemColumn<String>('location_id');
    if ($_column == null) return null;
    final manager = $$StorageLocationsTableTableManager(
      $_db,
      $_db.storageLocations,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_locationIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$StockMovementsTable, List<StockMovement>>
  _stockMovementsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.stockMovements,
    aliasName: 'product_batches__id__stock_movements__batch_id',
  );

  $$StockMovementsTableProcessedTableManager get stockMovementsRefs {
    final manager = $$StockMovementsTableTableManager(
      $_db,
      $_db.stockMovements,
    ).filter((f) => f.batchId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_stockMovementsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProductBatchesTableFilterComposer
    extends Composer<_$AppDatabase, $ProductBatchesTable> {
  $$ProductBatchesTableFilterComposer({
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

  ColumnFilters<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lotCode => $composableBuilder(
    column: $table.lotCode,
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

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );

  $$ProductsTableFilterComposer get productId {
    final $$ProductsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableFilterComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StorageLocationsTableFilterComposer get locationId {
    final $$StorageLocationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.locationId,
      referencedTable: $db.storageLocations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StorageLocationsTableFilterComposer(
            $db: $db,
            $table: $db.storageLocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> stockMovementsRefs(
    Expression<bool> Function($$StockMovementsTableFilterComposer f) f,
  ) {
    final $$StockMovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockMovements,
      getReferencedColumn: (t) => t.batchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockMovementsTableFilterComposer(
            $db: $db,
            $table: $db.stockMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProductBatchesTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductBatchesTable> {
  $$ProductBatchesTableOrderingComposer({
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

  ColumnOrderings<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lotCode => $composableBuilder(
    column: $table.lotCode,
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

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProductsTableOrderingComposer get productId {
    final $$ProductsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableOrderingComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StorageLocationsTableOrderingComposer get locationId {
    final $$StorageLocationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.locationId,
      referencedTable: $db.storageLocations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StorageLocationsTableOrderingComposer(
            $db: $db,
            $table: $db.storageLocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProductBatchesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductBatchesTable> {
  $$ProductBatchesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<DateTime> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lotCode =>
      $composableBuilder(column: $table.lotCode, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );

  $$ProductsTableAnnotationComposer get productId {
    final $$ProductsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableAnnotationComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StorageLocationsTableAnnotationComposer get locationId {
    final $$StorageLocationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.locationId,
      referencedTable: $db.storageLocations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StorageLocationsTableAnnotationComposer(
            $db: $db,
            $table: $db.storageLocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> stockMovementsRefs<T extends Object>(
    Expression<T> Function($$StockMovementsTableAnnotationComposer a) f,
  ) {
    final $$StockMovementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockMovements,
      getReferencedColumn: (t) => t.batchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockMovementsTableAnnotationComposer(
            $db: $db,
            $table: $db.stockMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProductBatchesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductBatchesTable,
          ProductBatch,
          $$ProductBatchesTableFilterComposer,
          $$ProductBatchesTableOrderingComposer,
          $$ProductBatchesTableAnnotationComposer,
          $$ProductBatchesTableCreateCompanionBuilder,
          $$ProductBatchesTableUpdateCompanionBuilder,
          (ProductBatch, $$ProductBatchesTableReferences),
          ProductBatch,
          PrefetchHooks Function({
            bool productId,
            bool locationId,
            bool stockMovementsRefs,
          })
        > {
  $$ProductBatchesTableTableManager(
    _$AppDatabase db,
    $ProductBatchesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductBatchesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductBatchesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductBatchesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> productId = const Value.absent(),
                Value<int> quantity = const Value.absent(),
                Value<DateTime> expiryDate = const Value.absent(),
                Value<DateTime> receivedAt = const Value.absent(),
                Value<String?> lotCode = const Value.absent(),
                Value<String?> locationId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductBatchesCompanion(
                id: id,
                productId: productId,
                quantity: quantity,
                expiryDate: expiryDate,
                receivedAt: receivedAt,
                lotCode: lotCode,
                locationId: locationId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String productId,
                Value<int> quantity = const Value.absent(),
                required DateTime expiryDate,
                required DateTime receivedAt,
                Value<String?> lotCode = const Value.absent(),
                Value<String?> locationId = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductBatchesCompanion.insert(
                id: id,
                productId: productId,
                quantity: quantity,
                expiryDate: expiryDate,
                receivedAt: receivedAt,
                lotCode: lotCode,
                locationId: locationId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ProductBatchesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                productId = false,
                locationId = false,
                stockMovementsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (stockMovementsRefs) db.stockMovements,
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
                        if (productId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.productId,
                                    referencedTable:
                                        $$ProductBatchesTableReferences
                                            ._productIdTable(db),
                                    referencedColumn:
                                        $$ProductBatchesTableReferences
                                            ._productIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (locationId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.locationId,
                                    referencedTable:
                                        $$ProductBatchesTableReferences
                                            ._locationIdTable(db),
                                    referencedColumn:
                                        $$ProductBatchesTableReferences
                                            ._locationIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (stockMovementsRefs)
                        await $_getPrefetchedData<
                          ProductBatch,
                          $ProductBatchesTable,
                          StockMovement
                        >(
                          currentTable: table,
                          referencedTable: $$ProductBatchesTableReferences
                              ._stockMovementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProductBatchesTableReferences(
                                db,
                                table,
                                p0,
                              ).stockMovementsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.batchId == item.id,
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

typedef $$ProductBatchesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductBatchesTable,
      ProductBatch,
      $$ProductBatchesTableFilterComposer,
      $$ProductBatchesTableOrderingComposer,
      $$ProductBatchesTableAnnotationComposer,
      $$ProductBatchesTableCreateCompanionBuilder,
      $$ProductBatchesTableUpdateCompanionBuilder,
      (ProductBatch, $$ProductBatchesTableReferences),
      ProductBatch,
      PrefetchHooks Function({
        bool productId,
        bool locationId,
        bool stockMovementsRefs,
      })
    >;
typedef $$ProductStockByLocationTableCreateCompanionBuilder =
    ProductStockByLocationCompanion Function({
      required String id,
      required String productId,
      required String locationId,
      Value<int> quantity,
      required DateTime updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });
typedef $$ProductStockByLocationTableUpdateCompanionBuilder =
    ProductStockByLocationCompanion Function({
      Value<String> id,
      Value<String> productId,
      Value<String> locationId,
      Value<int> quantity,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });

final class $$ProductStockByLocationTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ProductStockByLocationTable,
          ProductLocationStock
        > {
  $$ProductStockByLocationTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProductsTable _productIdTable(_$AppDatabase db) => db.products
      .createAlias('product_stock_by_location__product_id__products__id');

  $$ProductsTableProcessedTableManager get productId {
    final $_column = $_itemColumn<String>('product_id')!;

    final manager = $$ProductsTableTableManager(
      $_db,
      $_db.products,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $StorageLocationsTable _locationIdTable(_$AppDatabase db) =>
      db.storageLocations.createAlias(
        'product_stock_by_location__location_id__storage_locations__id',
      );

  $$StorageLocationsTableProcessedTableManager get locationId {
    final $_column = $_itemColumn<String>('location_id')!;

    final manager = $$StorageLocationsTableTableManager(
      $_db,
      $_db.storageLocations,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_locationIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ProductStockByLocationTableFilterComposer
    extends Composer<_$AppDatabase, $ProductStockByLocationTable> {
  $$ProductStockByLocationTableFilterComposer({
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

  ColumnFilters<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );

  $$ProductsTableFilterComposer get productId {
    final $$ProductsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableFilterComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StorageLocationsTableFilterComposer get locationId {
    final $$StorageLocationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.locationId,
      referencedTable: $db.storageLocations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StorageLocationsTableFilterComposer(
            $db: $db,
            $table: $db.storageLocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProductStockByLocationTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductStockByLocationTable> {
  $$ProductStockByLocationTableOrderingComposer({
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

  ColumnOrderings<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProductsTableOrderingComposer get productId {
    final $$ProductsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableOrderingComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StorageLocationsTableOrderingComposer get locationId {
    final $$StorageLocationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.locationId,
      referencedTable: $db.storageLocations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StorageLocationsTableOrderingComposer(
            $db: $db,
            $table: $db.storageLocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProductStockByLocationTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductStockByLocationTable> {
  $$ProductStockByLocationTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );

  $$ProductsTableAnnotationComposer get productId {
    final $$ProductsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableAnnotationComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StorageLocationsTableAnnotationComposer get locationId {
    final $$StorageLocationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.locationId,
      referencedTable: $db.storageLocations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StorageLocationsTableAnnotationComposer(
            $db: $db,
            $table: $db.storageLocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProductStockByLocationTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductStockByLocationTable,
          ProductLocationStock,
          $$ProductStockByLocationTableFilterComposer,
          $$ProductStockByLocationTableOrderingComposer,
          $$ProductStockByLocationTableAnnotationComposer,
          $$ProductStockByLocationTableCreateCompanionBuilder,
          $$ProductStockByLocationTableUpdateCompanionBuilder,
          (ProductLocationStock, $$ProductStockByLocationTableReferences),
          ProductLocationStock,
          PrefetchHooks Function({bool productId, bool locationId})
        > {
  $$ProductStockByLocationTableTableManager(
    _$AppDatabase db,
    $ProductStockByLocationTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductStockByLocationTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ProductStockByLocationTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ProductStockByLocationTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> productId = const Value.absent(),
                Value<String> locationId = const Value.absent(),
                Value<int> quantity = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductStockByLocationCompanion(
                id: id,
                productId: productId,
                locationId: locationId,
                quantity: quantity,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String productId,
                required String locationId,
                Value<int> quantity = const Value.absent(),
                required DateTime updatedAt,
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductStockByLocationCompanion.insert(
                id: id,
                productId: productId,
                locationId: locationId,
                quantity: quantity,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ProductStockByLocationTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({productId = false, locationId = false}) {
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
                    if (productId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.productId,
                                referencedTable:
                                    $$ProductStockByLocationTableReferences
                                        ._productIdTable(db),
                                referencedColumn:
                                    $$ProductStockByLocationTableReferences
                                        ._productIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (locationId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.locationId,
                                referencedTable:
                                    $$ProductStockByLocationTableReferences
                                        ._locationIdTable(db),
                                referencedColumn:
                                    $$ProductStockByLocationTableReferences
                                        ._locationIdTable(db)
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

typedef $$ProductStockByLocationTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductStockByLocationTable,
      ProductLocationStock,
      $$ProductStockByLocationTableFilterComposer,
      $$ProductStockByLocationTableOrderingComposer,
      $$ProductStockByLocationTableAnnotationComposer,
      $$ProductStockByLocationTableCreateCompanionBuilder,
      $$ProductStockByLocationTableUpdateCompanionBuilder,
      (ProductLocationStock, $$ProductStockByLocationTableReferences),
      ProductLocationStock,
      PrefetchHooks Function({bool productId, bool locationId})
    >;
typedef $$ProductLocationAssignmentsTableCreateCompanionBuilder =
    ProductLocationAssignmentsCompanion Function({
      required String id,
      required String productId,
      required String locationId,
      required DateTime updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });
typedef $$ProductLocationAssignmentsTableUpdateCompanionBuilder =
    ProductLocationAssignmentsCompanion Function({
      Value<String> id,
      Value<String> productId,
      Value<String> locationId,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });

final class $$ProductLocationAssignmentsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ProductLocationAssignmentsTable,
          ProductLocationAssignment
        > {
  $$ProductLocationAssignmentsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProductsTable _productIdTable(_$AppDatabase db) => db.products
      .createAlias('product_location_assignments__product_id__products__id');

  $$ProductsTableProcessedTableManager get productId {
    final $_column = $_itemColumn<String>('product_id')!;

    final manager = $$ProductsTableTableManager(
      $_db,
      $_db.products,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $StorageLocationsTable _locationIdTable(_$AppDatabase db) =>
      db.storageLocations.createAlias(
        'product_location_assignments__location_id__storage_locations__id',
      );

  $$StorageLocationsTableProcessedTableManager get locationId {
    final $_column = $_itemColumn<String>('location_id')!;

    final manager = $$StorageLocationsTableTableManager(
      $_db,
      $_db.storageLocations,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_locationIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ProductLocationAssignmentsTableFilterComposer
    extends Composer<_$AppDatabase, $ProductLocationAssignmentsTable> {
  $$ProductLocationAssignmentsTableFilterComposer({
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

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );

  $$ProductsTableFilterComposer get productId {
    final $$ProductsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableFilterComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StorageLocationsTableFilterComposer get locationId {
    final $$StorageLocationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.locationId,
      referencedTable: $db.storageLocations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StorageLocationsTableFilterComposer(
            $db: $db,
            $table: $db.storageLocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProductLocationAssignmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductLocationAssignmentsTable> {
  $$ProductLocationAssignmentsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProductsTableOrderingComposer get productId {
    final $$ProductsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableOrderingComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StorageLocationsTableOrderingComposer get locationId {
    final $$StorageLocationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.locationId,
      referencedTable: $db.storageLocations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StorageLocationsTableOrderingComposer(
            $db: $db,
            $table: $db.storageLocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProductLocationAssignmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductLocationAssignmentsTable> {
  $$ProductLocationAssignmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );

  $$ProductsTableAnnotationComposer get productId {
    final $$ProductsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableAnnotationComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StorageLocationsTableAnnotationComposer get locationId {
    final $$StorageLocationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.locationId,
      referencedTable: $db.storageLocations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StorageLocationsTableAnnotationComposer(
            $db: $db,
            $table: $db.storageLocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProductLocationAssignmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductLocationAssignmentsTable,
          ProductLocationAssignment,
          $$ProductLocationAssignmentsTableFilterComposer,
          $$ProductLocationAssignmentsTableOrderingComposer,
          $$ProductLocationAssignmentsTableAnnotationComposer,
          $$ProductLocationAssignmentsTableCreateCompanionBuilder,
          $$ProductLocationAssignmentsTableUpdateCompanionBuilder,
          (
            ProductLocationAssignment,
            $$ProductLocationAssignmentsTableReferences,
          ),
          ProductLocationAssignment,
          PrefetchHooks Function({bool productId, bool locationId})
        > {
  $$ProductLocationAssignmentsTableTableManager(
    _$AppDatabase db,
    $ProductLocationAssignmentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductLocationAssignmentsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ProductLocationAssignmentsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ProductLocationAssignmentsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> productId = const Value.absent(),
                Value<String> locationId = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductLocationAssignmentsCompanion(
                id: id,
                productId: productId,
                locationId: locationId,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String productId,
                required String locationId,
                required DateTime updatedAt,
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductLocationAssignmentsCompanion.insert(
                id: id,
                productId: productId,
                locationId: locationId,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ProductLocationAssignmentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({productId = false, locationId = false}) {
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
                    if (productId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.productId,
                                referencedTable:
                                    $$ProductLocationAssignmentsTableReferences
                                        ._productIdTable(db),
                                referencedColumn:
                                    $$ProductLocationAssignmentsTableReferences
                                        ._productIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (locationId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.locationId,
                                referencedTable:
                                    $$ProductLocationAssignmentsTableReferences
                                        ._locationIdTable(db),
                                referencedColumn:
                                    $$ProductLocationAssignmentsTableReferences
                                        ._locationIdTable(db)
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

typedef $$ProductLocationAssignmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductLocationAssignmentsTable,
      ProductLocationAssignment,
      $$ProductLocationAssignmentsTableFilterComposer,
      $$ProductLocationAssignmentsTableOrderingComposer,
      $$ProductLocationAssignmentsTableAnnotationComposer,
      $$ProductLocationAssignmentsTableCreateCompanionBuilder,
      $$ProductLocationAssignmentsTableUpdateCompanionBuilder,
      (ProductLocationAssignment, $$ProductLocationAssignmentsTableReferences),
      ProductLocationAssignment,
      PrefetchHooks Function({bool productId, bool locationId})
    >;
typedef $$SalesTableCreateCompanionBuilder =
    SalesCompanion Function({
      required String id,
      required double totalAmount,
      Value<double?> cashReceived,
      Value<double?> changeAmount,
      Value<String> paymentMethod,
      Value<double?> vatRate,
      Value<double> vatableAmount,
      Value<double> vatAmount,
      Value<double> exemptAmount,
      Value<String?> receiptNo,
      Value<int?> receiptSeq,
      Value<String?> customerId,
      Value<String?> customerCode,
      Value<String?> customerName,
      Value<int> pointsRedeemed,
      Value<int> pointsEarned,
      Value<double> pointsDiscount,
      Value<int?> earnBahtPerPoint,
      Value<int?> redeemBahtPerPoint,
      Value<String?> customerGroup,
      Value<double> promoDiscount,
      Value<String> appliedPromotionsJson,
      Value<double> subtotalAmount,
      Value<double> lineManualDiscount,
      Value<double> billManualDiscount,
      Value<double> manualDiscount,
      Value<String?> billManualDiscountReason,
      Value<String?> manualDiscountApprovedByUid,
      Value<String?> manualDiscountApprovedByName,
      Value<String?> couponCode,
      Value<String?> couponCampaignId,
      Value<String?> couponName,
      Value<double> couponDiscount,
      Value<String?> receiptCouponCode,
      Value<String> laundryJson,
      Value<String> status,
      required DateTime createdAt,
      Value<String> syncStatus,
      Value<DateTime?> syncedAt,
      Value<int> rowid,
    });
typedef $$SalesTableUpdateCompanionBuilder =
    SalesCompanion Function({
      Value<String> id,
      Value<double> totalAmount,
      Value<double?> cashReceived,
      Value<double?> changeAmount,
      Value<String> paymentMethod,
      Value<double?> vatRate,
      Value<double> vatableAmount,
      Value<double> vatAmount,
      Value<double> exemptAmount,
      Value<String?> receiptNo,
      Value<int?> receiptSeq,
      Value<String?> customerId,
      Value<String?> customerCode,
      Value<String?> customerName,
      Value<int> pointsRedeemed,
      Value<int> pointsEarned,
      Value<double> pointsDiscount,
      Value<int?> earnBahtPerPoint,
      Value<int?> redeemBahtPerPoint,
      Value<String?> customerGroup,
      Value<double> promoDiscount,
      Value<String> appliedPromotionsJson,
      Value<double> subtotalAmount,
      Value<double> lineManualDiscount,
      Value<double> billManualDiscount,
      Value<double> manualDiscount,
      Value<String?> billManualDiscountReason,
      Value<String?> manualDiscountApprovedByUid,
      Value<String?> manualDiscountApprovedByName,
      Value<String?> couponCode,
      Value<String?> couponCampaignId,
      Value<String?> couponName,
      Value<double> couponDiscount,
      Value<String?> receiptCouponCode,
      Value<String> laundryJson,
      Value<String> status,
      Value<DateTime> createdAt,
      Value<String> syncStatus,
      Value<DateTime?> syncedAt,
      Value<int> rowid,
    });

final class $$SalesTableReferences
    extends BaseReferences<_$AppDatabase, $SalesTable, Sale> {
  $$SalesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SaleItemsTable, List<SaleItem>>
  _saleItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.saleItems,
    aliasName: 'sales__id__sale_items__sale_id',
  );

  $$SaleItemsTableProcessedTableManager get saleItemsRefs {
    final manager = $$SaleItemsTableTableManager(
      $_db,
      $_db.saleItems,
    ).filter((f) => f.saleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_saleItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SalesTableFilterComposer extends Composer<_$AppDatabase, $SalesTable> {
  $$SalesTableFilterComposer({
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

  ColumnFilters<double> get totalAmount => $composableBuilder(
    column: $table.totalAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cashReceived => $composableBuilder(
    column: $table.cashReceived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get changeAmount => $composableBuilder(
    column: $table.changeAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get vatRate => $composableBuilder(
    column: $table.vatRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get vatableAmount => $composableBuilder(
    column: $table.vatableAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get vatAmount => $composableBuilder(
    column: $table.vatAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get exemptAmount => $composableBuilder(
    column: $table.exemptAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get receiptNo => $composableBuilder(
    column: $table.receiptNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get receiptSeq => $composableBuilder(
    column: $table.receiptSeq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerCode => $composableBuilder(
    column: $table.customerCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerName => $composableBuilder(
    column: $table.customerName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pointsRedeemed => $composableBuilder(
    column: $table.pointsRedeemed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pointsEarned => $composableBuilder(
    column: $table.pointsEarned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get pointsDiscount => $composableBuilder(
    column: $table.pointsDiscount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get earnBahtPerPoint => $composableBuilder(
    column: $table.earnBahtPerPoint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get redeemBahtPerPoint => $composableBuilder(
    column: $table.redeemBahtPerPoint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerGroup => $composableBuilder(
    column: $table.customerGroup,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get promoDiscount => $composableBuilder(
    column: $table.promoDiscount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get appliedPromotionsJson => $composableBuilder(
    column: $table.appliedPromotionsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get subtotalAmount => $composableBuilder(
    column: $table.subtotalAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lineManualDiscount => $composableBuilder(
    column: $table.lineManualDiscount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get billManualDiscount => $composableBuilder(
    column: $table.billManualDiscount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get manualDiscount => $composableBuilder(
    column: $table.manualDiscount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get billManualDiscountReason => $composableBuilder(
    column: $table.billManualDiscountReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get manualDiscountApprovedByUid => $composableBuilder(
    column: $table.manualDiscountApprovedByUid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get manualDiscountApprovedByName => $composableBuilder(
    column: $table.manualDiscountApprovedByName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get couponCode => $composableBuilder(
    column: $table.couponCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get couponCampaignId => $composableBuilder(
    column: $table.couponCampaignId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get couponName => $composableBuilder(
    column: $table.couponName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get couponDiscount => $composableBuilder(
    column: $table.couponDiscount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get receiptCouponCode => $composableBuilder(
    column: $table.receiptCouponCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get laundryJson => $composableBuilder(
    column: $table.laundryJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> saleItemsRefs(
    Expression<bool> Function($$SaleItemsTableFilterComposer f) f,
  ) {
    final $$SaleItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.saleItems,
      getReferencedColumn: (t) => t.saleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SaleItemsTableFilterComposer(
            $db: $db,
            $table: $db.saleItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SalesTableOrderingComposer
    extends Composer<_$AppDatabase, $SalesTable> {
  $$SalesTableOrderingComposer({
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

  ColumnOrderings<double> get totalAmount => $composableBuilder(
    column: $table.totalAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cashReceived => $composableBuilder(
    column: $table.cashReceived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get changeAmount => $composableBuilder(
    column: $table.changeAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get vatRate => $composableBuilder(
    column: $table.vatRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get vatableAmount => $composableBuilder(
    column: $table.vatableAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get vatAmount => $composableBuilder(
    column: $table.vatAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get exemptAmount => $composableBuilder(
    column: $table.exemptAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get receiptNo => $composableBuilder(
    column: $table.receiptNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get receiptSeq => $composableBuilder(
    column: $table.receiptSeq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerCode => $composableBuilder(
    column: $table.customerCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerName => $composableBuilder(
    column: $table.customerName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pointsRedeemed => $composableBuilder(
    column: $table.pointsRedeemed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pointsEarned => $composableBuilder(
    column: $table.pointsEarned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get pointsDiscount => $composableBuilder(
    column: $table.pointsDiscount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get earnBahtPerPoint => $composableBuilder(
    column: $table.earnBahtPerPoint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get redeemBahtPerPoint => $composableBuilder(
    column: $table.redeemBahtPerPoint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerGroup => $composableBuilder(
    column: $table.customerGroup,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get promoDiscount => $composableBuilder(
    column: $table.promoDiscount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get appliedPromotionsJson => $composableBuilder(
    column: $table.appliedPromotionsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get subtotalAmount => $composableBuilder(
    column: $table.subtotalAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lineManualDiscount => $composableBuilder(
    column: $table.lineManualDiscount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get billManualDiscount => $composableBuilder(
    column: $table.billManualDiscount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get manualDiscount => $composableBuilder(
    column: $table.manualDiscount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get billManualDiscountReason => $composableBuilder(
    column: $table.billManualDiscountReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get manualDiscountApprovedByUid => $composableBuilder(
    column: $table.manualDiscountApprovedByUid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get manualDiscountApprovedByName =>
      $composableBuilder(
        column: $table.manualDiscountApprovedByName,
        builder: (column) => ColumnOrderings(column),
      );

  ColumnOrderings<String> get couponCode => $composableBuilder(
    column: $table.couponCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get couponCampaignId => $composableBuilder(
    column: $table.couponCampaignId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get couponName => $composableBuilder(
    column: $table.couponName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get couponDiscount => $composableBuilder(
    column: $table.couponDiscount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get receiptCouponCode => $composableBuilder(
    column: $table.receiptCouponCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get laundryJson => $composableBuilder(
    column: $table.laundryJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SalesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SalesTable> {
  $$SalesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get totalAmount => $composableBuilder(
    column: $table.totalAmount,
    builder: (column) => column,
  );

  GeneratedColumn<double> get cashReceived => $composableBuilder(
    column: $table.cashReceived,
    builder: (column) => column,
  );

  GeneratedColumn<double> get changeAmount => $composableBuilder(
    column: $table.changeAmount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => column,
  );

  GeneratedColumn<double> get vatRate =>
      $composableBuilder(column: $table.vatRate, builder: (column) => column);

  GeneratedColumn<double> get vatableAmount => $composableBuilder(
    column: $table.vatableAmount,
    builder: (column) => column,
  );

  GeneratedColumn<double> get vatAmount =>
      $composableBuilder(column: $table.vatAmount, builder: (column) => column);

  GeneratedColumn<double> get exemptAmount => $composableBuilder(
    column: $table.exemptAmount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get receiptNo =>
      $composableBuilder(column: $table.receiptNo, builder: (column) => column);

  GeneratedColumn<int> get receiptSeq => $composableBuilder(
    column: $table.receiptSeq,
    builder: (column) => column,
  );

  GeneratedColumn<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get customerCode => $composableBuilder(
    column: $table.customerCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get customerName => $composableBuilder(
    column: $table.customerName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pointsRedeemed => $composableBuilder(
    column: $table.pointsRedeemed,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pointsEarned => $composableBuilder(
    column: $table.pointsEarned,
    builder: (column) => column,
  );

  GeneratedColumn<double> get pointsDiscount => $composableBuilder(
    column: $table.pointsDiscount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get earnBahtPerPoint => $composableBuilder(
    column: $table.earnBahtPerPoint,
    builder: (column) => column,
  );

  GeneratedColumn<int> get redeemBahtPerPoint => $composableBuilder(
    column: $table.redeemBahtPerPoint,
    builder: (column) => column,
  );

  GeneratedColumn<String> get customerGroup => $composableBuilder(
    column: $table.customerGroup,
    builder: (column) => column,
  );

  GeneratedColumn<double> get promoDiscount => $composableBuilder(
    column: $table.promoDiscount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get appliedPromotionsJson => $composableBuilder(
    column: $table.appliedPromotionsJson,
    builder: (column) => column,
  );

  GeneratedColumn<double> get subtotalAmount => $composableBuilder(
    column: $table.subtotalAmount,
    builder: (column) => column,
  );

  GeneratedColumn<double> get lineManualDiscount => $composableBuilder(
    column: $table.lineManualDiscount,
    builder: (column) => column,
  );

  GeneratedColumn<double> get billManualDiscount => $composableBuilder(
    column: $table.billManualDiscount,
    builder: (column) => column,
  );

  GeneratedColumn<double> get manualDiscount => $composableBuilder(
    column: $table.manualDiscount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get billManualDiscountReason => $composableBuilder(
    column: $table.billManualDiscountReason,
    builder: (column) => column,
  );

  GeneratedColumn<String> get manualDiscountApprovedByUid => $composableBuilder(
    column: $table.manualDiscountApprovedByUid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get manualDiscountApprovedByName =>
      $composableBuilder(
        column: $table.manualDiscountApprovedByName,
        builder: (column) => column,
      );

  GeneratedColumn<String> get couponCode => $composableBuilder(
    column: $table.couponCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get couponCampaignId => $composableBuilder(
    column: $table.couponCampaignId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get couponName => $composableBuilder(
    column: $table.couponName,
    builder: (column) => column,
  );

  GeneratedColumn<double> get couponDiscount => $composableBuilder(
    column: $table.couponDiscount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get receiptCouponCode => $composableBuilder(
    column: $table.receiptCouponCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get laundryJson => $composableBuilder(
    column: $table.laundryJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => column);

  Expression<T> saleItemsRefs<T extends Object>(
    Expression<T> Function($$SaleItemsTableAnnotationComposer a) f,
  ) {
    final $$SaleItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.saleItems,
      getReferencedColumn: (t) => t.saleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SaleItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.saleItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SalesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SalesTable,
          Sale,
          $$SalesTableFilterComposer,
          $$SalesTableOrderingComposer,
          $$SalesTableAnnotationComposer,
          $$SalesTableCreateCompanionBuilder,
          $$SalesTableUpdateCompanionBuilder,
          (Sale, $$SalesTableReferences),
          Sale,
          PrefetchHooks Function({bool saleItemsRefs})
        > {
  $$SalesTableTableManager(_$AppDatabase db, $SalesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SalesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SalesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SalesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<double> totalAmount = const Value.absent(),
                Value<double?> cashReceived = const Value.absent(),
                Value<double?> changeAmount = const Value.absent(),
                Value<String> paymentMethod = const Value.absent(),
                Value<double?> vatRate = const Value.absent(),
                Value<double> vatableAmount = const Value.absent(),
                Value<double> vatAmount = const Value.absent(),
                Value<double> exemptAmount = const Value.absent(),
                Value<String?> receiptNo = const Value.absent(),
                Value<int?> receiptSeq = const Value.absent(),
                Value<String?> customerId = const Value.absent(),
                Value<String?> customerCode = const Value.absent(),
                Value<String?> customerName = const Value.absent(),
                Value<int> pointsRedeemed = const Value.absent(),
                Value<int> pointsEarned = const Value.absent(),
                Value<double> pointsDiscount = const Value.absent(),
                Value<int?> earnBahtPerPoint = const Value.absent(),
                Value<int?> redeemBahtPerPoint = const Value.absent(),
                Value<String?> customerGroup = const Value.absent(),
                Value<double> promoDiscount = const Value.absent(),
                Value<String> appliedPromotionsJson = const Value.absent(),
                Value<double> subtotalAmount = const Value.absent(),
                Value<double> lineManualDiscount = const Value.absent(),
                Value<double> billManualDiscount = const Value.absent(),
                Value<double> manualDiscount = const Value.absent(),
                Value<String?> billManualDiscountReason = const Value.absent(),
                Value<String?> manualDiscountApprovedByUid =
                    const Value.absent(),
                Value<String?> manualDiscountApprovedByName =
                    const Value.absent(),
                Value<String?> couponCode = const Value.absent(),
                Value<String?> couponCampaignId = const Value.absent(),
                Value<String?> couponName = const Value.absent(),
                Value<double> couponDiscount = const Value.absent(),
                Value<String?> receiptCouponCode = const Value.absent(),
                Value<String> laundryJson = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<DateTime?> syncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SalesCompanion(
                id: id,
                totalAmount: totalAmount,
                cashReceived: cashReceived,
                changeAmount: changeAmount,
                paymentMethod: paymentMethod,
                vatRate: vatRate,
                vatableAmount: vatableAmount,
                vatAmount: vatAmount,
                exemptAmount: exemptAmount,
                receiptNo: receiptNo,
                receiptSeq: receiptSeq,
                customerId: customerId,
                customerCode: customerCode,
                customerName: customerName,
                pointsRedeemed: pointsRedeemed,
                pointsEarned: pointsEarned,
                pointsDiscount: pointsDiscount,
                earnBahtPerPoint: earnBahtPerPoint,
                redeemBahtPerPoint: redeemBahtPerPoint,
                customerGroup: customerGroup,
                promoDiscount: promoDiscount,
                appliedPromotionsJson: appliedPromotionsJson,
                subtotalAmount: subtotalAmount,
                lineManualDiscount: lineManualDiscount,
                billManualDiscount: billManualDiscount,
                manualDiscount: manualDiscount,
                billManualDiscountReason: billManualDiscountReason,
                manualDiscountApprovedByUid: manualDiscountApprovedByUid,
                manualDiscountApprovedByName: manualDiscountApprovedByName,
                couponCode: couponCode,
                couponCampaignId: couponCampaignId,
                couponName: couponName,
                couponDiscount: couponDiscount,
                receiptCouponCode: receiptCouponCode,
                laundryJson: laundryJson,
                status: status,
                createdAt: createdAt,
                syncStatus: syncStatus,
                syncedAt: syncedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required double totalAmount,
                Value<double?> cashReceived = const Value.absent(),
                Value<double?> changeAmount = const Value.absent(),
                Value<String> paymentMethod = const Value.absent(),
                Value<double?> vatRate = const Value.absent(),
                Value<double> vatableAmount = const Value.absent(),
                Value<double> vatAmount = const Value.absent(),
                Value<double> exemptAmount = const Value.absent(),
                Value<String?> receiptNo = const Value.absent(),
                Value<int?> receiptSeq = const Value.absent(),
                Value<String?> customerId = const Value.absent(),
                Value<String?> customerCode = const Value.absent(),
                Value<String?> customerName = const Value.absent(),
                Value<int> pointsRedeemed = const Value.absent(),
                Value<int> pointsEarned = const Value.absent(),
                Value<double> pointsDiscount = const Value.absent(),
                Value<int?> earnBahtPerPoint = const Value.absent(),
                Value<int?> redeemBahtPerPoint = const Value.absent(),
                Value<String?> customerGroup = const Value.absent(),
                Value<double> promoDiscount = const Value.absent(),
                Value<String> appliedPromotionsJson = const Value.absent(),
                Value<double> subtotalAmount = const Value.absent(),
                Value<double> lineManualDiscount = const Value.absent(),
                Value<double> billManualDiscount = const Value.absent(),
                Value<double> manualDiscount = const Value.absent(),
                Value<String?> billManualDiscountReason = const Value.absent(),
                Value<String?> manualDiscountApprovedByUid =
                    const Value.absent(),
                Value<String?> manualDiscountApprovedByName =
                    const Value.absent(),
                Value<String?> couponCode = const Value.absent(),
                Value<String?> couponCampaignId = const Value.absent(),
                Value<String?> couponName = const Value.absent(),
                Value<double> couponDiscount = const Value.absent(),
                Value<String?> receiptCouponCode = const Value.absent(),
                Value<String> laundryJson = const Value.absent(),
                Value<String> status = const Value.absent(),
                required DateTime createdAt,
                Value<String> syncStatus = const Value.absent(),
                Value<DateTime?> syncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SalesCompanion.insert(
                id: id,
                totalAmount: totalAmount,
                cashReceived: cashReceived,
                changeAmount: changeAmount,
                paymentMethod: paymentMethod,
                vatRate: vatRate,
                vatableAmount: vatableAmount,
                vatAmount: vatAmount,
                exemptAmount: exemptAmount,
                receiptNo: receiptNo,
                receiptSeq: receiptSeq,
                customerId: customerId,
                customerCode: customerCode,
                customerName: customerName,
                pointsRedeemed: pointsRedeemed,
                pointsEarned: pointsEarned,
                pointsDiscount: pointsDiscount,
                earnBahtPerPoint: earnBahtPerPoint,
                redeemBahtPerPoint: redeemBahtPerPoint,
                customerGroup: customerGroup,
                promoDiscount: promoDiscount,
                appliedPromotionsJson: appliedPromotionsJson,
                subtotalAmount: subtotalAmount,
                lineManualDiscount: lineManualDiscount,
                billManualDiscount: billManualDiscount,
                manualDiscount: manualDiscount,
                billManualDiscountReason: billManualDiscountReason,
                manualDiscountApprovedByUid: manualDiscountApprovedByUid,
                manualDiscountApprovedByName: manualDiscountApprovedByName,
                couponCode: couponCode,
                couponCampaignId: couponCampaignId,
                couponName: couponName,
                couponDiscount: couponDiscount,
                receiptCouponCode: receiptCouponCode,
                laundryJson: laundryJson,
                status: status,
                createdAt: createdAt,
                syncStatus: syncStatus,
                syncedAt: syncedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$SalesTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: ({saleItemsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (saleItemsRefs) db.saleItems],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (saleItemsRefs)
                    await $_getPrefetchedData<Sale, $SalesTable, SaleItem>(
                      currentTable: table,
                      referencedTable: $$SalesTableReferences
                          ._saleItemsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$SalesTableReferences(db, table, p0).saleItemsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.saleId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$SalesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SalesTable,
      Sale,
      $$SalesTableFilterComposer,
      $$SalesTableOrderingComposer,
      $$SalesTableAnnotationComposer,
      $$SalesTableCreateCompanionBuilder,
      $$SalesTableUpdateCompanionBuilder,
      (Sale, $$SalesTableReferences),
      Sale,
      PrefetchHooks Function({bool saleItemsRefs})
    >;
typedef $$SaleItemsTableCreateCompanionBuilder =
    SaleItemsCompanion Function({
      required String id,
      required String saleId,
      Value<String?> productId,
      required String productName,
      Value<String?> barcode,
      required double unitPrice,
      required int quantity,
      required double subtotal,
      Value<double> manualDiscount,
      Value<String?> manualDiscountReason,
      Value<String?> manualDiscountKind,
      Value<double> manualDiscountValue,
      Value<bool> isVatable,
      Value<int> rowid,
    });
typedef $$SaleItemsTableUpdateCompanionBuilder =
    SaleItemsCompanion Function({
      Value<String> id,
      Value<String> saleId,
      Value<String?> productId,
      Value<String> productName,
      Value<String?> barcode,
      Value<double> unitPrice,
      Value<int> quantity,
      Value<double> subtotal,
      Value<double> manualDiscount,
      Value<String?> manualDiscountReason,
      Value<String?> manualDiscountKind,
      Value<double> manualDiscountValue,
      Value<bool> isVatable,
      Value<int> rowid,
    });

final class $$SaleItemsTableReferences
    extends BaseReferences<_$AppDatabase, $SaleItemsTable, SaleItem> {
  $$SaleItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SalesTable _saleIdTable(_$AppDatabase db) =>
      db.sales.createAlias('sale_items__sale_id__sales__id');

  $$SalesTableProcessedTableManager get saleId {
    final $_column = $_itemColumn<String>('sale_id')!;

    final manager = $$SalesTableTableManager(
      $_db,
      $_db.sales,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_saleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ProductsTable _productIdTable(_$AppDatabase db) =>
      db.products.createAlias('sale_items__product_id__products__id');

  $$ProductsTableProcessedTableManager? get productId {
    final $_column = $_itemColumn<String>('product_id');
    if ($_column == null) return null;
    final manager = $$ProductsTableTableManager(
      $_db,
      $_db.products,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SaleItemsTableFilterComposer
    extends Composer<_$AppDatabase, $SaleItemsTable> {
  $$SaleItemsTableFilterComposer({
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

  ColumnFilters<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get unitPrice => $composableBuilder(
    column: $table.unitPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get subtotal => $composableBuilder(
    column: $table.subtotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get manualDiscount => $composableBuilder(
    column: $table.manualDiscount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get manualDiscountReason => $composableBuilder(
    column: $table.manualDiscountReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get manualDiscountKind => $composableBuilder(
    column: $table.manualDiscountKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get manualDiscountValue => $composableBuilder(
    column: $table.manualDiscountValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isVatable => $composableBuilder(
    column: $table.isVatable,
    builder: (column) => ColumnFilters(column),
  );

  $$SalesTableFilterComposer get saleId {
    final $$SalesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.saleId,
      referencedTable: $db.sales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SalesTableFilterComposer(
            $db: $db,
            $table: $db.sales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductsTableFilterComposer get productId {
    final $$ProductsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableFilterComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SaleItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $SaleItemsTable> {
  $$SaleItemsTableOrderingComposer({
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

  ColumnOrderings<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get unitPrice => $composableBuilder(
    column: $table.unitPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get subtotal => $composableBuilder(
    column: $table.subtotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get manualDiscount => $composableBuilder(
    column: $table.manualDiscount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get manualDiscountReason => $composableBuilder(
    column: $table.manualDiscountReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get manualDiscountKind => $composableBuilder(
    column: $table.manualDiscountKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get manualDiscountValue => $composableBuilder(
    column: $table.manualDiscountValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isVatable => $composableBuilder(
    column: $table.isVatable,
    builder: (column) => ColumnOrderings(column),
  );

  $$SalesTableOrderingComposer get saleId {
    final $$SalesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.saleId,
      referencedTable: $db.sales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SalesTableOrderingComposer(
            $db: $db,
            $table: $db.sales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductsTableOrderingComposer get productId {
    final $$ProductsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableOrderingComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SaleItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SaleItemsTable> {
  $$SaleItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get barcode =>
      $composableBuilder(column: $table.barcode, builder: (column) => column);

  GeneratedColumn<double> get unitPrice =>
      $composableBuilder(column: $table.unitPrice, builder: (column) => column);

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<double> get subtotal =>
      $composableBuilder(column: $table.subtotal, builder: (column) => column);

  GeneratedColumn<double> get manualDiscount => $composableBuilder(
    column: $table.manualDiscount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get manualDiscountReason => $composableBuilder(
    column: $table.manualDiscountReason,
    builder: (column) => column,
  );

  GeneratedColumn<String> get manualDiscountKind => $composableBuilder(
    column: $table.manualDiscountKind,
    builder: (column) => column,
  );

  GeneratedColumn<double> get manualDiscountValue => $composableBuilder(
    column: $table.manualDiscountValue,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isVatable =>
      $composableBuilder(column: $table.isVatable, builder: (column) => column);

  $$SalesTableAnnotationComposer get saleId {
    final $$SalesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.saleId,
      referencedTable: $db.sales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SalesTableAnnotationComposer(
            $db: $db,
            $table: $db.sales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductsTableAnnotationComposer get productId {
    final $$ProductsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableAnnotationComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SaleItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SaleItemsTable,
          SaleItem,
          $$SaleItemsTableFilterComposer,
          $$SaleItemsTableOrderingComposer,
          $$SaleItemsTableAnnotationComposer,
          $$SaleItemsTableCreateCompanionBuilder,
          $$SaleItemsTableUpdateCompanionBuilder,
          (SaleItem, $$SaleItemsTableReferences),
          SaleItem,
          PrefetchHooks Function({bool saleId, bool productId})
        > {
  $$SaleItemsTableTableManager(_$AppDatabase db, $SaleItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SaleItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SaleItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SaleItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> saleId = const Value.absent(),
                Value<String?> productId = const Value.absent(),
                Value<String> productName = const Value.absent(),
                Value<String?> barcode = const Value.absent(),
                Value<double> unitPrice = const Value.absent(),
                Value<int> quantity = const Value.absent(),
                Value<double> subtotal = const Value.absent(),
                Value<double> manualDiscount = const Value.absent(),
                Value<String?> manualDiscountReason = const Value.absent(),
                Value<String?> manualDiscountKind = const Value.absent(),
                Value<double> manualDiscountValue = const Value.absent(),
                Value<bool> isVatable = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SaleItemsCompanion(
                id: id,
                saleId: saleId,
                productId: productId,
                productName: productName,
                barcode: barcode,
                unitPrice: unitPrice,
                quantity: quantity,
                subtotal: subtotal,
                manualDiscount: manualDiscount,
                manualDiscountReason: manualDiscountReason,
                manualDiscountKind: manualDiscountKind,
                manualDiscountValue: manualDiscountValue,
                isVatable: isVatable,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String saleId,
                Value<String?> productId = const Value.absent(),
                required String productName,
                Value<String?> barcode = const Value.absent(),
                required double unitPrice,
                required int quantity,
                required double subtotal,
                Value<double> manualDiscount = const Value.absent(),
                Value<String?> manualDiscountReason = const Value.absent(),
                Value<String?> manualDiscountKind = const Value.absent(),
                Value<double> manualDiscountValue = const Value.absent(),
                Value<bool> isVatable = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SaleItemsCompanion.insert(
                id: id,
                saleId: saleId,
                productId: productId,
                productName: productName,
                barcode: barcode,
                unitPrice: unitPrice,
                quantity: quantity,
                subtotal: subtotal,
                manualDiscount: manualDiscount,
                manualDiscountReason: manualDiscountReason,
                manualDiscountKind: manualDiscountKind,
                manualDiscountValue: manualDiscountValue,
                isVatable: isVatable,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$SaleItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({saleId = false, productId = false}) {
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
                    if (saleId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.saleId,
                                referencedTable: $$SaleItemsTableReferences
                                    ._saleIdTable(db),
                                referencedColumn: $$SaleItemsTableReferences
                                    ._saleIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (productId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.productId,
                                referencedTable: $$SaleItemsTableReferences
                                    ._productIdTable(db),
                                referencedColumn: $$SaleItemsTableReferences
                                    ._productIdTable(db)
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

typedef $$SaleItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SaleItemsTable,
      SaleItem,
      $$SaleItemsTableFilterComposer,
      $$SaleItemsTableOrderingComposer,
      $$SaleItemsTableAnnotationComposer,
      $$SaleItemsTableCreateCompanionBuilder,
      $$SaleItemsTableUpdateCompanionBuilder,
      (SaleItem, $$SaleItemsTableReferences),
      SaleItem,
      PrefetchHooks Function({bool saleId, bool productId})
    >;
typedef $$StockMovementsTableCreateCompanionBuilder =
    StockMovementsCompanion Function({
      required String id,
      required String productId,
      required int quantityDelta,
      required String referenceType,
      required String referenceId,
      Value<String?> batchId,
      Value<String?> locationId,
      Value<String?> note,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$StockMovementsTableUpdateCompanionBuilder =
    StockMovementsCompanion Function({
      Value<String> id,
      Value<String> productId,
      Value<int> quantityDelta,
      Value<String> referenceType,
      Value<String> referenceId,
      Value<String?> batchId,
      Value<String?> locationId,
      Value<String?> note,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$StockMovementsTableReferences
    extends BaseReferences<_$AppDatabase, $StockMovementsTable, StockMovement> {
  $$StockMovementsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProductsTable _productIdTable(_$AppDatabase db) =>
      db.products.createAlias('stock_movements__product_id__products__id');

  $$ProductsTableProcessedTableManager get productId {
    final $_column = $_itemColumn<String>('product_id')!;

    final manager = $$ProductsTableTableManager(
      $_db,
      $_db.products,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ProductBatchesTable _batchIdTable(_$AppDatabase db) => db
      .productBatches
      .createAlias('stock_movements__batch_id__product_batches__id');

  $$ProductBatchesTableProcessedTableManager? get batchId {
    final $_column = $_itemColumn<String>('batch_id');
    if ($_column == null) return null;
    final manager = $$ProductBatchesTableTableManager(
      $_db,
      $_db.productBatches,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_batchIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $StorageLocationsTable _locationIdTable(_$AppDatabase db) => db
      .storageLocations
      .createAlias('stock_movements__location_id__storage_locations__id');

  $$StorageLocationsTableProcessedTableManager? get locationId {
    final $_column = $_itemColumn<String>('location_id');
    if ($_column == null) return null;
    final manager = $$StorageLocationsTableTableManager(
      $_db,
      $_db.storageLocations,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_locationIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$StockMovementsTableFilterComposer
    extends Composer<_$AppDatabase, $StockMovementsTable> {
  $$StockMovementsTableFilterComposer({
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

  ColumnFilters<int> get quantityDelta => $composableBuilder(
    column: $table.quantityDelta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referenceType => $composableBuilder(
    column: $table.referenceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referenceId => $composableBuilder(
    column: $table.referenceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ProductsTableFilterComposer get productId {
    final $$ProductsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableFilterComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductBatchesTableFilterComposer get batchId {
    final $$ProductBatchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.batchId,
      referencedTable: $db.productBatches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductBatchesTableFilterComposer(
            $db: $db,
            $table: $db.productBatches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StorageLocationsTableFilterComposer get locationId {
    final $$StorageLocationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.locationId,
      referencedTable: $db.storageLocations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StorageLocationsTableFilterComposer(
            $db: $db,
            $table: $db.storageLocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StockMovementsTableOrderingComposer
    extends Composer<_$AppDatabase, $StockMovementsTable> {
  $$StockMovementsTableOrderingComposer({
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

  ColumnOrderings<int> get quantityDelta => $composableBuilder(
    column: $table.quantityDelta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referenceType => $composableBuilder(
    column: $table.referenceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referenceId => $composableBuilder(
    column: $table.referenceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProductsTableOrderingComposer get productId {
    final $$ProductsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableOrderingComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductBatchesTableOrderingComposer get batchId {
    final $$ProductBatchesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.batchId,
      referencedTable: $db.productBatches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductBatchesTableOrderingComposer(
            $db: $db,
            $table: $db.productBatches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StorageLocationsTableOrderingComposer get locationId {
    final $$StorageLocationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.locationId,
      referencedTable: $db.storageLocations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StorageLocationsTableOrderingComposer(
            $db: $db,
            $table: $db.storageLocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StockMovementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StockMovementsTable> {
  $$StockMovementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get quantityDelta => $composableBuilder(
    column: $table.quantityDelta,
    builder: (column) => column,
  );

  GeneratedColumn<String> get referenceType => $composableBuilder(
    column: $table.referenceType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get referenceId => $composableBuilder(
    column: $table.referenceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ProductsTableAnnotationComposer get productId {
    final $$ProductsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableAnnotationComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductBatchesTableAnnotationComposer get batchId {
    final $$ProductBatchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.batchId,
      referencedTable: $db.productBatches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductBatchesTableAnnotationComposer(
            $db: $db,
            $table: $db.productBatches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StorageLocationsTableAnnotationComposer get locationId {
    final $$StorageLocationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.locationId,
      referencedTable: $db.storageLocations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StorageLocationsTableAnnotationComposer(
            $db: $db,
            $table: $db.storageLocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StockMovementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StockMovementsTable,
          StockMovement,
          $$StockMovementsTableFilterComposer,
          $$StockMovementsTableOrderingComposer,
          $$StockMovementsTableAnnotationComposer,
          $$StockMovementsTableCreateCompanionBuilder,
          $$StockMovementsTableUpdateCompanionBuilder,
          (StockMovement, $$StockMovementsTableReferences),
          StockMovement,
          PrefetchHooks Function({
            bool productId,
            bool batchId,
            bool locationId,
          })
        > {
  $$StockMovementsTableTableManager(
    _$AppDatabase db,
    $StockMovementsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StockMovementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StockMovementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StockMovementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> productId = const Value.absent(),
                Value<int> quantityDelta = const Value.absent(),
                Value<String> referenceType = const Value.absent(),
                Value<String> referenceId = const Value.absent(),
                Value<String?> batchId = const Value.absent(),
                Value<String?> locationId = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StockMovementsCompanion(
                id: id,
                productId: productId,
                quantityDelta: quantityDelta,
                referenceType: referenceType,
                referenceId: referenceId,
                batchId: batchId,
                locationId: locationId,
                note: note,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String productId,
                required int quantityDelta,
                required String referenceType,
                required String referenceId,
                Value<String?> batchId = const Value.absent(),
                Value<String?> locationId = const Value.absent(),
                Value<String?> note = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => StockMovementsCompanion.insert(
                id: id,
                productId: productId,
                quantityDelta: quantityDelta,
                referenceType: referenceType,
                referenceId: referenceId,
                batchId: batchId,
                locationId: locationId,
                note: note,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$StockMovementsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({productId = false, batchId = false, locationId = false}) {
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
                        if (productId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.productId,
                                    referencedTable:
                                        $$StockMovementsTableReferences
                                            ._productIdTable(db),
                                    referencedColumn:
                                        $$StockMovementsTableReferences
                                            ._productIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (batchId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.batchId,
                                    referencedTable:
                                        $$StockMovementsTableReferences
                                            ._batchIdTable(db),
                                    referencedColumn:
                                        $$StockMovementsTableReferences
                                            ._batchIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (locationId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.locationId,
                                    referencedTable:
                                        $$StockMovementsTableReferences
                                            ._locationIdTable(db),
                                    referencedColumn:
                                        $$StockMovementsTableReferences
                                            ._locationIdTable(db)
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

typedef $$StockMovementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StockMovementsTable,
      StockMovement,
      $$StockMovementsTableFilterComposer,
      $$StockMovementsTableOrderingComposer,
      $$StockMovementsTableAnnotationComposer,
      $$StockMovementsTableCreateCompanionBuilder,
      $$StockMovementsTableUpdateCompanionBuilder,
      (StockMovement, $$StockMovementsTableReferences),
      StockMovement,
      PrefetchHooks Function({bool productId, bool batchId, bool locationId})
    >;
typedef $$SyncOutboxTableCreateCompanionBuilder =
    SyncOutboxCompanion Function({
      required String id,
      required String entityType,
      required String entityId,
      required String payload,
      required DateTime createdAt,
      Value<int> retryCount,
      Value<String?> lastError,
      Value<int> rowid,
    });
typedef $$SyncOutboxTableUpdateCompanionBuilder =
    SyncOutboxCompanion Function({
      Value<String> id,
      Value<String> entityType,
      Value<String> entityId,
      Value<String> payload,
      Value<DateTime> createdAt,
      Value<int> retryCount,
      Value<String?> lastError,
      Value<int> rowid,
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
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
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
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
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
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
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
                Value<String> id = const Value.absent(),
                Value<String> entityType = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncOutboxCompanion(
                id: id,
                entityType: entityType,
                entityId: entityId,
                payload: payload,
                createdAt: createdAt,
                retryCount: retryCount,
                lastError: lastError,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String entityType,
                required String entityId,
                required String payload,
                required DateTime createdAt,
                Value<int> retryCount = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncOutboxCompanion.insert(
                id: id,
                entityType: entityType,
                entityId: entityId,
                payload: payload,
                createdAt: createdAt,
                retryCount: retryCount,
                lastError: lastError,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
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
typedef $$SyncLogsTableCreateCompanionBuilder =
    SyncLogsCompanion Function({
      required String id,
      required DateTime startedAt,
      required DateTime finishedAt,
      required String trigger,
      Value<bool> didPull,
      required String status,
      required String pushedSummaryJson,
      Value<int> failedCount,
      Value<String?> errorMessage,
      Value<int> rowid,
    });
typedef $$SyncLogsTableUpdateCompanionBuilder =
    SyncLogsCompanion Function({
      Value<String> id,
      Value<DateTime> startedAt,
      Value<DateTime> finishedAt,
      Value<String> trigger,
      Value<bool> didPull,
      Value<String> status,
      Value<String> pushedSummaryJson,
      Value<int> failedCount,
      Value<String?> errorMessage,
      Value<int> rowid,
    });

class $$SyncLogsTableFilterComposer
    extends Composer<_$AppDatabase, $SyncLogsTable> {
  $$SyncLogsTableFilterComposer({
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

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trigger => $composableBuilder(
    column: $table.trigger,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get didPull => $composableBuilder(
    column: $table.didPull,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pushedSummaryJson => $composableBuilder(
    column: $table.pushedSummaryJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get failedCount => $composableBuilder(
    column: $table.failedCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncLogsTable> {
  $$SyncLogsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trigger => $composableBuilder(
    column: $table.trigger,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get didPull => $composableBuilder(
    column: $table.didPull,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pushedSummaryJson => $composableBuilder(
    column: $table.pushedSummaryJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get failedCount => $composableBuilder(
    column: $table.failedCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncLogsTable> {
  $$SyncLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get trigger =>
      $composableBuilder(column: $table.trigger, builder: (column) => column);

  GeneratedColumn<bool> get didPull =>
      $composableBuilder(column: $table.didPull, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get pushedSummaryJson => $composableBuilder(
    column: $table.pushedSummaryJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get failedCount => $composableBuilder(
    column: $table.failedCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => column,
  );
}

class $$SyncLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncLogsTable,
          SyncLog,
          $$SyncLogsTableFilterComposer,
          $$SyncLogsTableOrderingComposer,
          $$SyncLogsTableAnnotationComposer,
          $$SyncLogsTableCreateCompanionBuilder,
          $$SyncLogsTableUpdateCompanionBuilder,
          (SyncLog, BaseReferences<_$AppDatabase, $SyncLogsTable, SyncLog>),
          SyncLog,
          PrefetchHooks Function()
        > {
  $$SyncLogsTableTableManager(_$AppDatabase db, $SyncLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime> finishedAt = const Value.absent(),
                Value<String> trigger = const Value.absent(),
                Value<bool> didPull = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> pushedSummaryJson = const Value.absent(),
                Value<int> failedCount = const Value.absent(),
                Value<String?> errorMessage = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncLogsCompanion(
                id: id,
                startedAt: startedAt,
                finishedAt: finishedAt,
                trigger: trigger,
                didPull: didPull,
                status: status,
                pushedSummaryJson: pushedSummaryJson,
                failedCount: failedCount,
                errorMessage: errorMessage,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime startedAt,
                required DateTime finishedAt,
                required String trigger,
                Value<bool> didPull = const Value.absent(),
                required String status,
                required String pushedSummaryJson,
                Value<int> failedCount = const Value.absent(),
                Value<String?> errorMessage = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncLogsCompanion.insert(
                id: id,
                startedAt: startedAt,
                finishedAt: finishedAt,
                trigger: trigger,
                didPull: didPull,
                status: status,
                pushedSummaryJson: pushedSummaryJson,
                failedCount: failedCount,
                errorMessage: errorMessage,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncLogsTable,
      SyncLog,
      $$SyncLogsTableFilterComposer,
      $$SyncLogsTableOrderingComposer,
      $$SyncLogsTableAnnotationComposer,
      $$SyncLogsTableCreateCompanionBuilder,
      $$SyncLogsTableUpdateCompanionBuilder,
      (SyncLog, BaseReferences<_$AppDatabase, $SyncLogsTable, SyncLog>),
      SyncLog,
      PrefetchHooks Function()
    >;
typedef $$SyncHistoryItemsTableCreateCompanionBuilder =
    SyncHistoryItemsCompanion Function({
      required String id,
      required String bucketId,
      required String entityType,
      required String entityId,
      required String title,
      Value<String?> subtitle,
      required String direction,
      required String status,
      Value<String?> errorMessage,
      required DateTime syncedAt,
      Value<int> rowid,
    });
typedef $$SyncHistoryItemsTableUpdateCompanionBuilder =
    SyncHistoryItemsCompanion Function({
      Value<String> id,
      Value<String> bucketId,
      Value<String> entityType,
      Value<String> entityId,
      Value<String> title,
      Value<String?> subtitle,
      Value<String> direction,
      Value<String> status,
      Value<String?> errorMessage,
      Value<DateTime> syncedAt,
      Value<int> rowid,
    });

class $$SyncHistoryItemsTableFilterComposer
    extends Composer<_$AppDatabase, $SyncHistoryItemsTable> {
  $$SyncHistoryItemsTableFilterComposer({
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

  ColumnFilters<String> get bucketId => $composableBuilder(
    column: $table.bucketId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subtitle => $composableBuilder(
    column: $table.subtitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncHistoryItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncHistoryItemsTable> {
  $$SyncHistoryItemsTableOrderingComposer({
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

  ColumnOrderings<String> get bucketId => $composableBuilder(
    column: $table.bucketId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subtitle => $composableBuilder(
    column: $table.subtitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncHistoryItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncHistoryItemsTable> {
  $$SyncHistoryItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get bucketId =>
      $composableBuilder(column: $table.bucketId, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get subtitle =>
      $composableBuilder(column: $table.subtitle, builder: (column) => column);

  GeneratedColumn<String> get direction =>
      $composableBuilder(column: $table.direction, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => column);
}

class $$SyncHistoryItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncHistoryItemsTable,
          SyncHistoryItem,
          $$SyncHistoryItemsTableFilterComposer,
          $$SyncHistoryItemsTableOrderingComposer,
          $$SyncHistoryItemsTableAnnotationComposer,
          $$SyncHistoryItemsTableCreateCompanionBuilder,
          $$SyncHistoryItemsTableUpdateCompanionBuilder,
          (
            SyncHistoryItem,
            BaseReferences<
              _$AppDatabase,
              $SyncHistoryItemsTable,
              SyncHistoryItem
            >,
          ),
          SyncHistoryItem,
          PrefetchHooks Function()
        > {
  $$SyncHistoryItemsTableTableManager(
    _$AppDatabase db,
    $SyncHistoryItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncHistoryItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncHistoryItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncHistoryItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> bucketId = const Value.absent(),
                Value<String> entityType = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> subtitle = const Value.absent(),
                Value<String> direction = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> errorMessage = const Value.absent(),
                Value<DateTime> syncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncHistoryItemsCompanion(
                id: id,
                bucketId: bucketId,
                entityType: entityType,
                entityId: entityId,
                title: title,
                subtitle: subtitle,
                direction: direction,
                status: status,
                errorMessage: errorMessage,
                syncedAt: syncedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String bucketId,
                required String entityType,
                required String entityId,
                required String title,
                Value<String?> subtitle = const Value.absent(),
                required String direction,
                required String status,
                Value<String?> errorMessage = const Value.absent(),
                required DateTime syncedAt,
                Value<int> rowid = const Value.absent(),
              }) => SyncHistoryItemsCompanion.insert(
                id: id,
                bucketId: bucketId,
                entityType: entityType,
                entityId: entityId,
                title: title,
                subtitle: subtitle,
                direction: direction,
                status: status,
                errorMessage: errorMessage,
                syncedAt: syncedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncHistoryItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncHistoryItemsTable,
      SyncHistoryItem,
      $$SyncHistoryItemsTableFilterComposer,
      $$SyncHistoryItemsTableOrderingComposer,
      $$SyncHistoryItemsTableAnnotationComposer,
      $$SyncHistoryItemsTableCreateCompanionBuilder,
      $$SyncHistoryItemsTableUpdateCompanionBuilder,
      (
        SyncHistoryItem,
        BaseReferences<_$AppDatabase, $SyncHistoryItemsTable, SyncHistoryItem>,
      ),
      SyncHistoryItem,
      PrefetchHooks Function()
    >;
typedef $$StaffTableCreateCompanionBuilder =
    StaffCompanion Function({
      required String id,
      required String name,
      required String pinHash,
      required String role,
      Value<bool> isActive,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$StaffTableUpdateCompanionBuilder =
    StaffCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> pinHash,
      Value<String> role,
      Value<bool> isActive,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$StaffTableFilterComposer extends Composer<_$AppDatabase, $StaffTable> {
  $$StaffTableFilterComposer({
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

  ColumnFilters<String> get pinHash => $composableBuilder(
    column: $table.pinHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StaffTableOrderingComposer
    extends Composer<_$AppDatabase, $StaffTable> {
  $$StaffTableOrderingComposer({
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

  ColumnOrderings<String> get pinHash => $composableBuilder(
    column: $table.pinHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StaffTableAnnotationComposer
    extends Composer<_$AppDatabase, $StaffTable> {
  $$StaffTableAnnotationComposer({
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

  GeneratedColumn<String> get pinHash =>
      $composableBuilder(column: $table.pinHash, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$StaffTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StaffTable,
          StaffData,
          $$StaffTableFilterComposer,
          $$StaffTableOrderingComposer,
          $$StaffTableAnnotationComposer,
          $$StaffTableCreateCompanionBuilder,
          $$StaffTableUpdateCompanionBuilder,
          (StaffData, BaseReferences<_$AppDatabase, $StaffTable, StaffData>),
          StaffData,
          PrefetchHooks Function()
        > {
  $$StaffTableTableManager(_$AppDatabase db, $StaffTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StaffTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StaffTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StaffTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> pinHash = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StaffCompanion(
                id: id,
                name: name,
                pinHash: pinHash,
                role: role,
                isActive: isActive,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String pinHash,
                required String role,
                Value<bool> isActive = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => StaffCompanion.insert(
                id: id,
                name: name,
                pinHash: pinHash,
                role: role,
                isActive: isActive,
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

typedef $$StaffTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StaffTable,
      StaffData,
      $$StaffTableFilterComposer,
      $$StaffTableOrderingComposer,
      $$StaffTableAnnotationComposer,
      $$StaffTableCreateCompanionBuilder,
      $$StaffTableUpdateCompanionBuilder,
      (StaffData, BaseReferences<_$AppDatabase, $StaffTable, StaffData>),
      StaffData,
      PrefetchHooks Function()
    >;
typedef $$CustomersTableCreateCompanionBuilder =
    CustomersCompanion Function({
      required String id,
      required String code,
      required String name,
      required String phone,
      Value<String?> email,
      Value<String> note,
      Value<bool> isActive,
      Value<int> pointsBalance,
      Value<String> customerGroup,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });
typedef $$CustomersTableUpdateCompanionBuilder =
    CustomersCompanion Function({
      Value<String> id,
      Value<String> code,
      Value<String> name,
      Value<String> phone,
      Value<String?> email,
      Value<String> note,
      Value<bool> isActive,
      Value<int> pointsBalance,
      Value<String> customerGroup,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });

class $$CustomersTableFilterComposer
    extends Composer<_$AppDatabase, $CustomersTable> {
  $$CustomersTableFilterComposer({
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

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pointsBalance => $composableBuilder(
    column: $table.pointsBalance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerGroup => $composableBuilder(
    column: $table.customerGroup,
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

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CustomersTableOrderingComposer
    extends Composer<_$AppDatabase, $CustomersTable> {
  $$CustomersTableOrderingComposer({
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

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pointsBalance => $composableBuilder(
    column: $table.pointsBalance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerGroup => $composableBuilder(
    column: $table.customerGroup,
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

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CustomersTableAnnotationComposer
    extends Composer<_$AppDatabase, $CustomersTable> {
  $$CustomersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<int> get pointsBalance => $composableBuilder(
    column: $table.pointsBalance,
    builder: (column) => column,
  );

  GeneratedColumn<String> get customerGroup => $composableBuilder(
    column: $table.customerGroup,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$CustomersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CustomersTable,
          Customer,
          $$CustomersTableFilterComposer,
          $$CustomersTableOrderingComposer,
          $$CustomersTableAnnotationComposer,
          $$CustomersTableCreateCompanionBuilder,
          $$CustomersTableUpdateCompanionBuilder,
          (Customer, BaseReferences<_$AppDatabase, $CustomersTable, Customer>),
          Customer,
          PrefetchHooks Function()
        > {
  $$CustomersTableTableManager(_$AppDatabase db, $CustomersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> phone = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<int> pointsBalance = const Value.absent(),
                Value<String> customerGroup = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomersCompanion(
                id: id,
                code: code,
                name: name,
                phone: phone,
                email: email,
                note: note,
                isActive: isActive,
                pointsBalance: pointsBalance,
                customerGroup: customerGroup,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String code,
                required String name,
                required String phone,
                Value<String?> email = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<int> pointsBalance = const Value.absent(),
                Value<String> customerGroup = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomersCompanion.insert(
                id: id,
                code: code,
                name: name,
                phone: phone,
                email: email,
                note: note,
                isActive: isActive,
                pointsBalance: pointsBalance,
                customerGroup: customerGroup,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CustomersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CustomersTable,
      Customer,
      $$CustomersTableFilterComposer,
      $$CustomersTableOrderingComposer,
      $$CustomersTableAnnotationComposer,
      $$CustomersTableCreateCompanionBuilder,
      $$CustomersTableUpdateCompanionBuilder,
      (Customer, BaseReferences<_$AppDatabase, $CustomersTable, Customer>),
      Customer,
      PrefetchHooks Function()
    >;
typedef $$LoyaltySettingsTableCreateCompanionBuilder =
    LoyaltySettingsCompanion Function({
      required String id,
      Value<bool> earnEnabled,
      Value<int> earnBahtPerPoint,
      Value<bool> redeemEnabled,
      Value<int> redeemBahtPerPoint,
      Value<DateTime?> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });
typedef $$LoyaltySettingsTableUpdateCompanionBuilder =
    LoyaltySettingsCompanion Function({
      Value<String> id,
      Value<bool> earnEnabled,
      Value<int> earnBahtPerPoint,
      Value<bool> redeemEnabled,
      Value<int> redeemBahtPerPoint,
      Value<DateTime?> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });

class $$LoyaltySettingsTableFilterComposer
    extends Composer<_$AppDatabase, $LoyaltySettingsTable> {
  $$LoyaltySettingsTableFilterComposer({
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

  ColumnFilters<bool> get earnEnabled => $composableBuilder(
    column: $table.earnEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get earnBahtPerPoint => $composableBuilder(
    column: $table.earnBahtPerPoint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get redeemEnabled => $composableBuilder(
    column: $table.redeemEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get redeemBahtPerPoint => $composableBuilder(
    column: $table.redeemBahtPerPoint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LoyaltySettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $LoyaltySettingsTable> {
  $$LoyaltySettingsTableOrderingComposer({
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

  ColumnOrderings<bool> get earnEnabled => $composableBuilder(
    column: $table.earnEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get earnBahtPerPoint => $composableBuilder(
    column: $table.earnBahtPerPoint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get redeemEnabled => $composableBuilder(
    column: $table.redeemEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get redeemBahtPerPoint => $composableBuilder(
    column: $table.redeemBahtPerPoint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LoyaltySettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LoyaltySettingsTable> {
  $$LoyaltySettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get earnEnabled => $composableBuilder(
    column: $table.earnEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get earnBahtPerPoint => $composableBuilder(
    column: $table.earnBahtPerPoint,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get redeemEnabled => $composableBuilder(
    column: $table.redeemEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get redeemBahtPerPoint => $composableBuilder(
    column: $table.redeemBahtPerPoint,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$LoyaltySettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LoyaltySettingsTable,
          LoyaltySetting,
          $$LoyaltySettingsTableFilterComposer,
          $$LoyaltySettingsTableOrderingComposer,
          $$LoyaltySettingsTableAnnotationComposer,
          $$LoyaltySettingsTableCreateCompanionBuilder,
          $$LoyaltySettingsTableUpdateCompanionBuilder,
          (
            LoyaltySetting,
            BaseReferences<
              _$AppDatabase,
              $LoyaltySettingsTable,
              LoyaltySetting
            >,
          ),
          LoyaltySetting,
          PrefetchHooks Function()
        > {
  $$LoyaltySettingsTableTableManager(
    _$AppDatabase db,
    $LoyaltySettingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LoyaltySettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LoyaltySettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LoyaltySettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> earnEnabled = const Value.absent(),
                Value<int> earnBahtPerPoint = const Value.absent(),
                Value<bool> redeemEnabled = const Value.absent(),
                Value<int> redeemBahtPerPoint = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LoyaltySettingsCompanion(
                id: id,
                earnEnabled: earnEnabled,
                earnBahtPerPoint: earnBahtPerPoint,
                redeemEnabled: redeemEnabled,
                redeemBahtPerPoint: redeemBahtPerPoint,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<bool> earnEnabled = const Value.absent(),
                Value<int> earnBahtPerPoint = const Value.absent(),
                Value<bool> redeemEnabled = const Value.absent(),
                Value<int> redeemBahtPerPoint = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LoyaltySettingsCompanion.insert(
                id: id,
                earnEnabled: earnEnabled,
                earnBahtPerPoint: earnBahtPerPoint,
                redeemEnabled: redeemEnabled,
                redeemBahtPerPoint: redeemBahtPerPoint,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LoyaltySettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LoyaltySettingsTable,
      LoyaltySetting,
      $$LoyaltySettingsTableFilterComposer,
      $$LoyaltySettingsTableOrderingComposer,
      $$LoyaltySettingsTableAnnotationComposer,
      $$LoyaltySettingsTableCreateCompanionBuilder,
      $$LoyaltySettingsTableUpdateCompanionBuilder,
      (
        LoyaltySetting,
        BaseReferences<_$AppDatabase, $LoyaltySettingsTable, LoyaltySetting>,
      ),
      LoyaltySetting,
      PrefetchHooks Function()
    >;
typedef $$ManualDiscountSettingsTableCreateCompanionBuilder =
    ManualDiscountSettingsCompanion Function({
      required String id,
      Value<bool> enabled,
      Value<bool> requireReason,
      Value<double> cashierMaxLine,
      Value<double> cashierMaxBill,
      Value<double> cashierMaxTotal,
      Value<DateTime?> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });
typedef $$ManualDiscountSettingsTableUpdateCompanionBuilder =
    ManualDiscountSettingsCompanion Function({
      Value<String> id,
      Value<bool> enabled,
      Value<bool> requireReason,
      Value<double> cashierMaxLine,
      Value<double> cashierMaxBill,
      Value<double> cashierMaxTotal,
      Value<DateTime?> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });

class $$ManualDiscountSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $ManualDiscountSettingsTable> {
  $$ManualDiscountSettingsTableFilterComposer({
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

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get requireReason => $composableBuilder(
    column: $table.requireReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cashierMaxLine => $composableBuilder(
    column: $table.cashierMaxLine,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cashierMaxBill => $composableBuilder(
    column: $table.cashierMaxBill,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cashierMaxTotal => $composableBuilder(
    column: $table.cashierMaxTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ManualDiscountSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $ManualDiscountSettingsTable> {
  $$ManualDiscountSettingsTableOrderingComposer({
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

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get requireReason => $composableBuilder(
    column: $table.requireReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cashierMaxLine => $composableBuilder(
    column: $table.cashierMaxLine,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cashierMaxBill => $composableBuilder(
    column: $table.cashierMaxBill,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cashierMaxTotal => $composableBuilder(
    column: $table.cashierMaxTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ManualDiscountSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ManualDiscountSettingsTable> {
  $$ManualDiscountSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<bool> get requireReason => $composableBuilder(
    column: $table.requireReason,
    builder: (column) => column,
  );

  GeneratedColumn<double> get cashierMaxLine => $composableBuilder(
    column: $table.cashierMaxLine,
    builder: (column) => column,
  );

  GeneratedColumn<double> get cashierMaxBill => $composableBuilder(
    column: $table.cashierMaxBill,
    builder: (column) => column,
  );

  GeneratedColumn<double> get cashierMaxTotal => $composableBuilder(
    column: $table.cashierMaxTotal,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$ManualDiscountSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ManualDiscountSettingsTable,
          ManualDiscountSetting,
          $$ManualDiscountSettingsTableFilterComposer,
          $$ManualDiscountSettingsTableOrderingComposer,
          $$ManualDiscountSettingsTableAnnotationComposer,
          $$ManualDiscountSettingsTableCreateCompanionBuilder,
          $$ManualDiscountSettingsTableUpdateCompanionBuilder,
          (
            ManualDiscountSetting,
            BaseReferences<
              _$AppDatabase,
              $ManualDiscountSettingsTable,
              ManualDiscountSetting
            >,
          ),
          ManualDiscountSetting,
          PrefetchHooks Function()
        > {
  $$ManualDiscountSettingsTableTableManager(
    _$AppDatabase db,
    $ManualDiscountSettingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ManualDiscountSettingsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ManualDiscountSettingsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ManualDiscountSettingsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<bool> requireReason = const Value.absent(),
                Value<double> cashierMaxLine = const Value.absent(),
                Value<double> cashierMaxBill = const Value.absent(),
                Value<double> cashierMaxTotal = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ManualDiscountSettingsCompanion(
                id: id,
                enabled: enabled,
                requireReason: requireReason,
                cashierMaxLine: cashierMaxLine,
                cashierMaxBill: cashierMaxBill,
                cashierMaxTotal: cashierMaxTotal,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<bool> enabled = const Value.absent(),
                Value<bool> requireReason = const Value.absent(),
                Value<double> cashierMaxLine = const Value.absent(),
                Value<double> cashierMaxBill = const Value.absent(),
                Value<double> cashierMaxTotal = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ManualDiscountSettingsCompanion.insert(
                id: id,
                enabled: enabled,
                requireReason: requireReason,
                cashierMaxLine: cashierMaxLine,
                cashierMaxBill: cashierMaxBill,
                cashierMaxTotal: cashierMaxTotal,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ManualDiscountSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ManualDiscountSettingsTable,
      ManualDiscountSetting,
      $$ManualDiscountSettingsTableFilterComposer,
      $$ManualDiscountSettingsTableOrderingComposer,
      $$ManualDiscountSettingsTableAnnotationComposer,
      $$ManualDiscountSettingsTableCreateCompanionBuilder,
      $$ManualDiscountSettingsTableUpdateCompanionBuilder,
      (
        ManualDiscountSetting,
        BaseReferences<
          _$AppDatabase,
          $ManualDiscountSettingsTable,
          ManualDiscountSetting
        >,
      ),
      ManualDiscountSetting,
      PrefetchHooks Function()
    >;
typedef $$MoneyServiceSettingsTableCreateCompanionBuilder =
    MoneyServiceSettingsCompanion Function({
      required String id,
      required String payloadJson,
      Value<DateTime?> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });
typedef $$MoneyServiceSettingsTableUpdateCompanionBuilder =
    MoneyServiceSettingsCompanion Function({
      Value<String> id,
      Value<String> payloadJson,
      Value<DateTime?> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });

class $$MoneyServiceSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $MoneyServiceSettingsTable> {
  $$MoneyServiceSettingsTableFilterComposer({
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

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MoneyServiceSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $MoneyServiceSettingsTable> {
  $$MoneyServiceSettingsTableOrderingComposer({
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

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MoneyServiceSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MoneyServiceSettingsTable> {
  $$MoneyServiceSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$MoneyServiceSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MoneyServiceSettingsTable,
          MoneyServiceSetting,
          $$MoneyServiceSettingsTableFilterComposer,
          $$MoneyServiceSettingsTableOrderingComposer,
          $$MoneyServiceSettingsTableAnnotationComposer,
          $$MoneyServiceSettingsTableCreateCompanionBuilder,
          $$MoneyServiceSettingsTableUpdateCompanionBuilder,
          (
            MoneyServiceSetting,
            BaseReferences<
              _$AppDatabase,
              $MoneyServiceSettingsTable,
              MoneyServiceSetting
            >,
          ),
          MoneyServiceSetting,
          PrefetchHooks Function()
        > {
  $$MoneyServiceSettingsTableTableManager(
    _$AppDatabase db,
    $MoneyServiceSettingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MoneyServiceSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MoneyServiceSettingsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$MoneyServiceSettingsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MoneyServiceSettingsCompanion(
                id: id,
                payloadJson: payloadJson,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String payloadJson,
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MoneyServiceSettingsCompanion.insert(
                id: id,
                payloadJson: payloadJson,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MoneyServiceSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MoneyServiceSettingsTable,
      MoneyServiceSetting,
      $$MoneyServiceSettingsTableFilterComposer,
      $$MoneyServiceSettingsTableOrderingComposer,
      $$MoneyServiceSettingsTableAnnotationComposer,
      $$MoneyServiceSettingsTableCreateCompanionBuilder,
      $$MoneyServiceSettingsTableUpdateCompanionBuilder,
      (
        MoneyServiceSetting,
        BaseReferences<
          _$AppDatabase,
          $MoneyServiceSettingsTable,
          MoneyServiceSetting
        >,
      ),
      MoneyServiceSetting,
      PrefetchHooks Function()
    >;
typedef $$MoneyServiceOrdersTableCreateCompanionBuilder =
    MoneyServiceOrdersCompanion Function({
      required String id,
      required String orderNo,
      required int orderSeq,
      required String type,
      required int principalSatang,
      required int feeSatang,
      Value<int> feeDiscountSatang,
      required int totalSatang,
      Value<String> paymentMethod,
      Value<String?> phone,
      Value<String?> carrierId,
      Value<String?> carrierName,
      Value<String?> bankName,
      Value<String?> bankAccountNumber,
      Value<String> note,
      Value<String> status,
      Value<String?> cashierUid,
      Value<String> cashierName,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });
typedef $$MoneyServiceOrdersTableUpdateCompanionBuilder =
    MoneyServiceOrdersCompanion Function({
      Value<String> id,
      Value<String> orderNo,
      Value<int> orderSeq,
      Value<String> type,
      Value<int> principalSatang,
      Value<int> feeSatang,
      Value<int> feeDiscountSatang,
      Value<int> totalSatang,
      Value<String> paymentMethod,
      Value<String?> phone,
      Value<String?> carrierId,
      Value<String?> carrierName,
      Value<String?> bankName,
      Value<String?> bankAccountNumber,
      Value<String> note,
      Value<String> status,
      Value<String?> cashierUid,
      Value<String> cashierName,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });

class $$MoneyServiceOrdersTableFilterComposer
    extends Composer<_$AppDatabase, $MoneyServiceOrdersTable> {
  $$MoneyServiceOrdersTableFilterComposer({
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

  ColumnFilters<String> get orderNo => $composableBuilder(
    column: $table.orderNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orderSeq => $composableBuilder(
    column: $table.orderSeq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get principalSatang => $composableBuilder(
    column: $table.principalSatang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get feeSatang => $composableBuilder(
    column: $table.feeSatang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get feeDiscountSatang => $composableBuilder(
    column: $table.feeDiscountSatang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalSatang => $composableBuilder(
    column: $table.totalSatang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get carrierId => $composableBuilder(
    column: $table.carrierId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get carrierName => $composableBuilder(
    column: $table.carrierName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bankName => $composableBuilder(
    column: $table.bankName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bankAccountNumber => $composableBuilder(
    column: $table.bankAccountNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cashierUid => $composableBuilder(
    column: $table.cashierUid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cashierName => $composableBuilder(
    column: $table.cashierName,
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

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MoneyServiceOrdersTableOrderingComposer
    extends Composer<_$AppDatabase, $MoneyServiceOrdersTable> {
  $$MoneyServiceOrdersTableOrderingComposer({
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

  ColumnOrderings<String> get orderNo => $composableBuilder(
    column: $table.orderNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orderSeq => $composableBuilder(
    column: $table.orderSeq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get principalSatang => $composableBuilder(
    column: $table.principalSatang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get feeSatang => $composableBuilder(
    column: $table.feeSatang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get feeDiscountSatang => $composableBuilder(
    column: $table.feeDiscountSatang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalSatang => $composableBuilder(
    column: $table.totalSatang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get carrierId => $composableBuilder(
    column: $table.carrierId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get carrierName => $composableBuilder(
    column: $table.carrierName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bankName => $composableBuilder(
    column: $table.bankName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bankAccountNumber => $composableBuilder(
    column: $table.bankAccountNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cashierUid => $composableBuilder(
    column: $table.cashierUid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cashierName => $composableBuilder(
    column: $table.cashierName,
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

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MoneyServiceOrdersTableAnnotationComposer
    extends Composer<_$AppDatabase, $MoneyServiceOrdersTable> {
  $$MoneyServiceOrdersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get orderNo =>
      $composableBuilder(column: $table.orderNo, builder: (column) => column);

  GeneratedColumn<int> get orderSeq =>
      $composableBuilder(column: $table.orderSeq, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get principalSatang => $composableBuilder(
    column: $table.principalSatang,
    builder: (column) => column,
  );

  GeneratedColumn<int> get feeSatang =>
      $composableBuilder(column: $table.feeSatang, builder: (column) => column);

  GeneratedColumn<int> get feeDiscountSatang => $composableBuilder(
    column: $table.feeDiscountSatang,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalSatang => $composableBuilder(
    column: $table.totalSatang,
    builder: (column) => column,
  );

  GeneratedColumn<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => column,
  );

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get carrierId =>
      $composableBuilder(column: $table.carrierId, builder: (column) => column);

  GeneratedColumn<String> get carrierName => $composableBuilder(
    column: $table.carrierName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bankName =>
      $composableBuilder(column: $table.bankName, builder: (column) => column);

  GeneratedColumn<String> get bankAccountNumber => $composableBuilder(
    column: $table.bankAccountNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get cashierUid => $composableBuilder(
    column: $table.cashierUid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cashierName => $composableBuilder(
    column: $table.cashierName,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$MoneyServiceOrdersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MoneyServiceOrdersTable,
          MoneyServiceOrder,
          $$MoneyServiceOrdersTableFilterComposer,
          $$MoneyServiceOrdersTableOrderingComposer,
          $$MoneyServiceOrdersTableAnnotationComposer,
          $$MoneyServiceOrdersTableCreateCompanionBuilder,
          $$MoneyServiceOrdersTableUpdateCompanionBuilder,
          (
            MoneyServiceOrder,
            BaseReferences<
              _$AppDatabase,
              $MoneyServiceOrdersTable,
              MoneyServiceOrder
            >,
          ),
          MoneyServiceOrder,
          PrefetchHooks Function()
        > {
  $$MoneyServiceOrdersTableTableManager(
    _$AppDatabase db,
    $MoneyServiceOrdersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MoneyServiceOrdersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MoneyServiceOrdersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MoneyServiceOrdersTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> orderNo = const Value.absent(),
                Value<int> orderSeq = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<int> principalSatang = const Value.absent(),
                Value<int> feeSatang = const Value.absent(),
                Value<int> feeDiscountSatang = const Value.absent(),
                Value<int> totalSatang = const Value.absent(),
                Value<String> paymentMethod = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String?> carrierId = const Value.absent(),
                Value<String?> carrierName = const Value.absent(),
                Value<String?> bankName = const Value.absent(),
                Value<String?> bankAccountNumber = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> cashierUid = const Value.absent(),
                Value<String> cashierName = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MoneyServiceOrdersCompanion(
                id: id,
                orderNo: orderNo,
                orderSeq: orderSeq,
                type: type,
                principalSatang: principalSatang,
                feeSatang: feeSatang,
                feeDiscountSatang: feeDiscountSatang,
                totalSatang: totalSatang,
                paymentMethod: paymentMethod,
                phone: phone,
                carrierId: carrierId,
                carrierName: carrierName,
                bankName: bankName,
                bankAccountNumber: bankAccountNumber,
                note: note,
                status: status,
                cashierUid: cashierUid,
                cashierName: cashierName,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String orderNo,
                required int orderSeq,
                required String type,
                required int principalSatang,
                required int feeSatang,
                Value<int> feeDiscountSatang = const Value.absent(),
                required int totalSatang,
                Value<String> paymentMethod = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String?> carrierId = const Value.absent(),
                Value<String?> carrierName = const Value.absent(),
                Value<String?> bankName = const Value.absent(),
                Value<String?> bankAccountNumber = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> cashierUid = const Value.absent(),
                Value<String> cashierName = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MoneyServiceOrdersCompanion.insert(
                id: id,
                orderNo: orderNo,
                orderSeq: orderSeq,
                type: type,
                principalSatang: principalSatang,
                feeSatang: feeSatang,
                feeDiscountSatang: feeDiscountSatang,
                totalSatang: totalSatang,
                paymentMethod: paymentMethod,
                phone: phone,
                carrierId: carrierId,
                carrierName: carrierName,
                bankName: bankName,
                bankAccountNumber: bankAccountNumber,
                note: note,
                status: status,
                cashierUid: cashierUid,
                cashierName: cashierName,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MoneyServiceOrdersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MoneyServiceOrdersTable,
      MoneyServiceOrder,
      $$MoneyServiceOrdersTableFilterComposer,
      $$MoneyServiceOrdersTableOrderingComposer,
      $$MoneyServiceOrdersTableAnnotationComposer,
      $$MoneyServiceOrdersTableCreateCompanionBuilder,
      $$MoneyServiceOrdersTableUpdateCompanionBuilder,
      (
        MoneyServiceOrder,
        BaseReferences<
          _$AppDatabase,
          $MoneyServiceOrdersTable,
          MoneyServiceOrder
        >,
      ),
      MoneyServiceOrder,
      PrefetchHooks Function()
    >;
typedef $$PromotionsTableCreateCompanionBuilder =
    PromotionsCompanion Function({
      required String id,
      required String name,
      Value<bool> isActive,
      Value<DateTime?> startsAt,
      Value<DateTime?> endsAt,
      required String kind,
      Value<String?> customerGroup,
      Value<String?> productId,
      Value<String?> categoryId,
      required String discountType,
      Value<int?> amountSatang,
      Value<int?> percent,
      Value<int?> specialPriceSatang,
      Value<int?> minSpendSatang,
      required DateTime updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });
typedef $$PromotionsTableUpdateCompanionBuilder =
    PromotionsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<bool> isActive,
      Value<DateTime?> startsAt,
      Value<DateTime?> endsAt,
      Value<String> kind,
      Value<String?> customerGroup,
      Value<String?> productId,
      Value<String?> categoryId,
      Value<String> discountType,
      Value<int?> amountSatang,
      Value<int?> percent,
      Value<int?> specialPriceSatang,
      Value<int?> minSpendSatang,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });

class $$PromotionsTableFilterComposer
    extends Composer<_$AppDatabase, $PromotionsTable> {
  $$PromotionsTableFilterComposer({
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

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startsAt => $composableBuilder(
    column: $table.startsAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endsAt => $composableBuilder(
    column: $table.endsAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerGroup => $composableBuilder(
    column: $table.customerGroup,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get discountType => $composableBuilder(
    column: $table.discountType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountSatang => $composableBuilder(
    column: $table.amountSatang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get percent => $composableBuilder(
    column: $table.percent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get specialPriceSatang => $composableBuilder(
    column: $table.specialPriceSatang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minSpendSatang => $composableBuilder(
    column: $table.minSpendSatang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PromotionsTableOrderingComposer
    extends Composer<_$AppDatabase, $PromotionsTable> {
  $$PromotionsTableOrderingComposer({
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

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startsAt => $composableBuilder(
    column: $table.startsAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endsAt => $composableBuilder(
    column: $table.endsAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerGroup => $composableBuilder(
    column: $table.customerGroup,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get discountType => $composableBuilder(
    column: $table.discountType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountSatang => $composableBuilder(
    column: $table.amountSatang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get percent => $composableBuilder(
    column: $table.percent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get specialPriceSatang => $composableBuilder(
    column: $table.specialPriceSatang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minSpendSatang => $composableBuilder(
    column: $table.minSpendSatang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PromotionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PromotionsTable> {
  $$PromotionsTableAnnotationComposer({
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

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<DateTime> get startsAt =>
      $composableBuilder(column: $table.startsAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endsAt =>
      $composableBuilder(column: $table.endsAt, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get customerGroup => $composableBuilder(
    column: $table.customerGroup,
    builder: (column) => column,
  );

  GeneratedColumn<String> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get discountType => $composableBuilder(
    column: $table.discountType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get amountSatang => $composableBuilder(
    column: $table.amountSatang,
    builder: (column) => column,
  );

  GeneratedColumn<int> get percent =>
      $composableBuilder(column: $table.percent, builder: (column) => column);

  GeneratedColumn<int> get specialPriceSatang => $composableBuilder(
    column: $table.specialPriceSatang,
    builder: (column) => column,
  );

  GeneratedColumn<int> get minSpendSatang => $composableBuilder(
    column: $table.minSpendSatang,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$PromotionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PromotionsTable,
          Promotion,
          $$PromotionsTableFilterComposer,
          $$PromotionsTableOrderingComposer,
          $$PromotionsTableAnnotationComposer,
          $$PromotionsTableCreateCompanionBuilder,
          $$PromotionsTableUpdateCompanionBuilder,
          (
            Promotion,
            BaseReferences<_$AppDatabase, $PromotionsTable, Promotion>,
          ),
          Promotion,
          PrefetchHooks Function()
        > {
  $$PromotionsTableTableManager(_$AppDatabase db, $PromotionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PromotionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PromotionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PromotionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime?> startsAt = const Value.absent(),
                Value<DateTime?> endsAt = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> customerGroup = const Value.absent(),
                Value<String?> productId = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<String> discountType = const Value.absent(),
                Value<int?> amountSatang = const Value.absent(),
                Value<int?> percent = const Value.absent(),
                Value<int?> specialPriceSatang = const Value.absent(),
                Value<int?> minSpendSatang = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PromotionsCompanion(
                id: id,
                name: name,
                isActive: isActive,
                startsAt: startsAt,
                endsAt: endsAt,
                kind: kind,
                customerGroup: customerGroup,
                productId: productId,
                categoryId: categoryId,
                discountType: discountType,
                amountSatang: amountSatang,
                percent: percent,
                specialPriceSatang: specialPriceSatang,
                minSpendSatang: minSpendSatang,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<bool> isActive = const Value.absent(),
                Value<DateTime?> startsAt = const Value.absent(),
                Value<DateTime?> endsAt = const Value.absent(),
                required String kind,
                Value<String?> customerGroup = const Value.absent(),
                Value<String?> productId = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                required String discountType,
                Value<int?> amountSatang = const Value.absent(),
                Value<int?> percent = const Value.absent(),
                Value<int?> specialPriceSatang = const Value.absent(),
                Value<int?> minSpendSatang = const Value.absent(),
                required DateTime updatedAt,
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PromotionsCompanion.insert(
                id: id,
                name: name,
                isActive: isActive,
                startsAt: startsAt,
                endsAt: endsAt,
                kind: kind,
                customerGroup: customerGroup,
                productId: productId,
                categoryId: categoryId,
                discountType: discountType,
                amountSatang: amountSatang,
                percent: percent,
                specialPriceSatang: specialPriceSatang,
                minSpendSatang: minSpendSatang,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PromotionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PromotionsTable,
      Promotion,
      $$PromotionsTableFilterComposer,
      $$PromotionsTableOrderingComposer,
      $$PromotionsTableAnnotationComposer,
      $$PromotionsTableCreateCompanionBuilder,
      $$PromotionsTableUpdateCompanionBuilder,
      (Promotion, BaseReferences<_$AppDatabase, $PromotionsTable, Promotion>),
      Promotion,
      PrefetchHooks Function()
    >;
typedef $$CouponCampaignsTableCreateCompanionBuilder =
    CouponCampaignsCompanion Function({
      required String id,
      required String name,
      Value<bool> isActive,
      Value<DateTime?> startsAt,
      Value<DateTime?> endsAt,
      required String codeMode,
      Value<String?> sharedCode,
      required String audience,
      Value<String?> customerGroup,
      Value<String?> assignedCustomerId,
      required String scope,
      Value<String?> productId,
      Value<String?> categoryId,
      required String discountType,
      Value<int?> amountSatang,
      Value<int?> percent,
      Value<int?> maxDiscountSatang,
      Value<int?> minSpendSatang,
      Value<int?> maxUses,
      Value<int?> maxUsesPerCustomer,
      required DateTime updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });
typedef $$CouponCampaignsTableUpdateCompanionBuilder =
    CouponCampaignsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<bool> isActive,
      Value<DateTime?> startsAt,
      Value<DateTime?> endsAt,
      Value<String> codeMode,
      Value<String?> sharedCode,
      Value<String> audience,
      Value<String?> customerGroup,
      Value<String?> assignedCustomerId,
      Value<String> scope,
      Value<String?> productId,
      Value<String?> categoryId,
      Value<String> discountType,
      Value<int?> amountSatang,
      Value<int?> percent,
      Value<int?> maxDiscountSatang,
      Value<int?> minSpendSatang,
      Value<int?> maxUses,
      Value<int?> maxUsesPerCustomer,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });

class $$CouponCampaignsTableFilterComposer
    extends Composer<_$AppDatabase, $CouponCampaignsTable> {
  $$CouponCampaignsTableFilterComposer({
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

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startsAt => $composableBuilder(
    column: $table.startsAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endsAt => $composableBuilder(
    column: $table.endsAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get codeMode => $composableBuilder(
    column: $table.codeMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sharedCode => $composableBuilder(
    column: $table.sharedCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audience => $composableBuilder(
    column: $table.audience,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerGroup => $composableBuilder(
    column: $table.customerGroup,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get assignedCustomerId => $composableBuilder(
    column: $table.assignedCustomerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scope => $composableBuilder(
    column: $table.scope,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get discountType => $composableBuilder(
    column: $table.discountType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountSatang => $composableBuilder(
    column: $table.amountSatang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get percent => $composableBuilder(
    column: $table.percent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxDiscountSatang => $composableBuilder(
    column: $table.maxDiscountSatang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minSpendSatang => $composableBuilder(
    column: $table.minSpendSatang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxUses => $composableBuilder(
    column: $table.maxUses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxUsesPerCustomer => $composableBuilder(
    column: $table.maxUsesPerCustomer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CouponCampaignsTableOrderingComposer
    extends Composer<_$AppDatabase, $CouponCampaignsTable> {
  $$CouponCampaignsTableOrderingComposer({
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

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startsAt => $composableBuilder(
    column: $table.startsAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endsAt => $composableBuilder(
    column: $table.endsAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get codeMode => $composableBuilder(
    column: $table.codeMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sharedCode => $composableBuilder(
    column: $table.sharedCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audience => $composableBuilder(
    column: $table.audience,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerGroup => $composableBuilder(
    column: $table.customerGroup,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get assignedCustomerId => $composableBuilder(
    column: $table.assignedCustomerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scope => $composableBuilder(
    column: $table.scope,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get discountType => $composableBuilder(
    column: $table.discountType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountSatang => $composableBuilder(
    column: $table.amountSatang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get percent => $composableBuilder(
    column: $table.percent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxDiscountSatang => $composableBuilder(
    column: $table.maxDiscountSatang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minSpendSatang => $composableBuilder(
    column: $table.minSpendSatang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxUses => $composableBuilder(
    column: $table.maxUses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxUsesPerCustomer => $composableBuilder(
    column: $table.maxUsesPerCustomer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CouponCampaignsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CouponCampaignsTable> {
  $$CouponCampaignsTableAnnotationComposer({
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

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<DateTime> get startsAt =>
      $composableBuilder(column: $table.startsAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endsAt =>
      $composableBuilder(column: $table.endsAt, builder: (column) => column);

  GeneratedColumn<String> get codeMode =>
      $composableBuilder(column: $table.codeMode, builder: (column) => column);

  GeneratedColumn<String> get sharedCode => $composableBuilder(
    column: $table.sharedCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get audience =>
      $composableBuilder(column: $table.audience, builder: (column) => column);

  GeneratedColumn<String> get customerGroup => $composableBuilder(
    column: $table.customerGroup,
    builder: (column) => column,
  );

  GeneratedColumn<String> get assignedCustomerId => $composableBuilder(
    column: $table.assignedCustomerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get scope =>
      $composableBuilder(column: $table.scope, builder: (column) => column);

  GeneratedColumn<String> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get discountType => $composableBuilder(
    column: $table.discountType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get amountSatang => $composableBuilder(
    column: $table.amountSatang,
    builder: (column) => column,
  );

  GeneratedColumn<int> get percent =>
      $composableBuilder(column: $table.percent, builder: (column) => column);

  GeneratedColumn<int> get maxDiscountSatang => $composableBuilder(
    column: $table.maxDiscountSatang,
    builder: (column) => column,
  );

  GeneratedColumn<int> get minSpendSatang => $composableBuilder(
    column: $table.minSpendSatang,
    builder: (column) => column,
  );

  GeneratedColumn<int> get maxUses =>
      $composableBuilder(column: $table.maxUses, builder: (column) => column);

  GeneratedColumn<int> get maxUsesPerCustomer => $composableBuilder(
    column: $table.maxUsesPerCustomer,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$CouponCampaignsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CouponCampaignsTable,
          CouponCampaign,
          $$CouponCampaignsTableFilterComposer,
          $$CouponCampaignsTableOrderingComposer,
          $$CouponCampaignsTableAnnotationComposer,
          $$CouponCampaignsTableCreateCompanionBuilder,
          $$CouponCampaignsTableUpdateCompanionBuilder,
          (
            CouponCampaign,
            BaseReferences<
              _$AppDatabase,
              $CouponCampaignsTable,
              CouponCampaign
            >,
          ),
          CouponCampaign,
          PrefetchHooks Function()
        > {
  $$CouponCampaignsTableTableManager(
    _$AppDatabase db,
    $CouponCampaignsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CouponCampaignsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CouponCampaignsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CouponCampaignsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime?> startsAt = const Value.absent(),
                Value<DateTime?> endsAt = const Value.absent(),
                Value<String> codeMode = const Value.absent(),
                Value<String?> sharedCode = const Value.absent(),
                Value<String> audience = const Value.absent(),
                Value<String?> customerGroup = const Value.absent(),
                Value<String?> assignedCustomerId = const Value.absent(),
                Value<String> scope = const Value.absent(),
                Value<String?> productId = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<String> discountType = const Value.absent(),
                Value<int?> amountSatang = const Value.absent(),
                Value<int?> percent = const Value.absent(),
                Value<int?> maxDiscountSatang = const Value.absent(),
                Value<int?> minSpendSatang = const Value.absent(),
                Value<int?> maxUses = const Value.absent(),
                Value<int?> maxUsesPerCustomer = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CouponCampaignsCompanion(
                id: id,
                name: name,
                isActive: isActive,
                startsAt: startsAt,
                endsAt: endsAt,
                codeMode: codeMode,
                sharedCode: sharedCode,
                audience: audience,
                customerGroup: customerGroup,
                assignedCustomerId: assignedCustomerId,
                scope: scope,
                productId: productId,
                categoryId: categoryId,
                discountType: discountType,
                amountSatang: amountSatang,
                percent: percent,
                maxDiscountSatang: maxDiscountSatang,
                minSpendSatang: minSpendSatang,
                maxUses: maxUses,
                maxUsesPerCustomer: maxUsesPerCustomer,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<bool> isActive = const Value.absent(),
                Value<DateTime?> startsAt = const Value.absent(),
                Value<DateTime?> endsAt = const Value.absent(),
                required String codeMode,
                Value<String?> sharedCode = const Value.absent(),
                required String audience,
                Value<String?> customerGroup = const Value.absent(),
                Value<String?> assignedCustomerId = const Value.absent(),
                required String scope,
                Value<String?> productId = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                required String discountType,
                Value<int?> amountSatang = const Value.absent(),
                Value<int?> percent = const Value.absent(),
                Value<int?> maxDiscountSatang = const Value.absent(),
                Value<int?> minSpendSatang = const Value.absent(),
                Value<int?> maxUses = const Value.absent(),
                Value<int?> maxUsesPerCustomer = const Value.absent(),
                required DateTime updatedAt,
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CouponCampaignsCompanion.insert(
                id: id,
                name: name,
                isActive: isActive,
                startsAt: startsAt,
                endsAt: endsAt,
                codeMode: codeMode,
                sharedCode: sharedCode,
                audience: audience,
                customerGroup: customerGroup,
                assignedCustomerId: assignedCustomerId,
                scope: scope,
                productId: productId,
                categoryId: categoryId,
                discountType: discountType,
                amountSatang: amountSatang,
                percent: percent,
                maxDiscountSatang: maxDiscountSatang,
                minSpendSatang: minSpendSatang,
                maxUses: maxUses,
                maxUsesPerCustomer: maxUsesPerCustomer,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CouponCampaignsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CouponCampaignsTable,
      CouponCampaign,
      $$CouponCampaignsTableFilterComposer,
      $$CouponCampaignsTableOrderingComposer,
      $$CouponCampaignsTableAnnotationComposer,
      $$CouponCampaignsTableCreateCompanionBuilder,
      $$CouponCampaignsTableUpdateCompanionBuilder,
      (
        CouponCampaign,
        BaseReferences<_$AppDatabase, $CouponCampaignsTable, CouponCampaign>,
      ),
      CouponCampaign,
      PrefetchHooks Function()
    >;
typedef $$CouponsTableCreateCompanionBuilder =
    CouponsCompanion Function({
      required String code,
      required String campaignId,
      Value<String> status,
      Value<String?> assignedCustomerId,
      Value<String?> usedSaleId,
      Value<DateTime?> usedAt,
      Value<int> usedCount,
      required DateTime updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });
typedef $$CouponsTableUpdateCompanionBuilder =
    CouponsCompanion Function({
      Value<String> code,
      Value<String> campaignId,
      Value<String> status,
      Value<String?> assignedCustomerId,
      Value<String?> usedSaleId,
      Value<DateTime?> usedAt,
      Value<int> usedCount,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });

class $$CouponsTableFilterComposer
    extends Composer<_$AppDatabase, $CouponsTable> {
  $$CouponsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get campaignId => $composableBuilder(
    column: $table.campaignId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get assignedCustomerId => $composableBuilder(
    column: $table.assignedCustomerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get usedSaleId => $composableBuilder(
    column: $table.usedSaleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get usedAt => $composableBuilder(
    column: $table.usedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get usedCount => $composableBuilder(
    column: $table.usedCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CouponsTableOrderingComposer
    extends Composer<_$AppDatabase, $CouponsTable> {
  $$CouponsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get campaignId => $composableBuilder(
    column: $table.campaignId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get assignedCustomerId => $composableBuilder(
    column: $table.assignedCustomerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get usedSaleId => $composableBuilder(
    column: $table.usedSaleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get usedAt => $composableBuilder(
    column: $table.usedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get usedCount => $composableBuilder(
    column: $table.usedCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CouponsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CouponsTable> {
  $$CouponsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get campaignId => $composableBuilder(
    column: $table.campaignId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get assignedCustomerId => $composableBuilder(
    column: $table.assignedCustomerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get usedSaleId => $composableBuilder(
    column: $table.usedSaleId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get usedAt =>
      $composableBuilder(column: $table.usedAt, builder: (column) => column);

  GeneratedColumn<int> get usedCount =>
      $composableBuilder(column: $table.usedCount, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$CouponsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CouponsTable,
          Coupon,
          $$CouponsTableFilterComposer,
          $$CouponsTableOrderingComposer,
          $$CouponsTableAnnotationComposer,
          $$CouponsTableCreateCompanionBuilder,
          $$CouponsTableUpdateCompanionBuilder,
          (Coupon, BaseReferences<_$AppDatabase, $CouponsTable, Coupon>),
          Coupon,
          PrefetchHooks Function()
        > {
  $$CouponsTableTableManager(_$AppDatabase db, $CouponsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CouponsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CouponsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CouponsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> code = const Value.absent(),
                Value<String> campaignId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> assignedCustomerId = const Value.absent(),
                Value<String?> usedSaleId = const Value.absent(),
                Value<DateTime?> usedAt = const Value.absent(),
                Value<int> usedCount = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CouponsCompanion(
                code: code,
                campaignId: campaignId,
                status: status,
                assignedCustomerId: assignedCustomerId,
                usedSaleId: usedSaleId,
                usedAt: usedAt,
                usedCount: usedCount,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String code,
                required String campaignId,
                Value<String> status = const Value.absent(),
                Value<String?> assignedCustomerId = const Value.absent(),
                Value<String?> usedSaleId = const Value.absent(),
                Value<DateTime?> usedAt = const Value.absent(),
                Value<int> usedCount = const Value.absent(),
                required DateTime updatedAt,
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CouponsCompanion.insert(
                code: code,
                campaignId: campaignId,
                status: status,
                assignedCustomerId: assignedCustomerId,
                usedSaleId: usedSaleId,
                usedAt: usedAt,
                usedCount: usedCount,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CouponsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CouponsTable,
      Coupon,
      $$CouponsTableFilterComposer,
      $$CouponsTableOrderingComposer,
      $$CouponsTableAnnotationComposer,
      $$CouponsTableCreateCompanionBuilder,
      $$CouponsTableUpdateCompanionBuilder,
      (Coupon, BaseReferences<_$AppDatabase, $CouponsTable, Coupon>),
      Coupon,
      PrefetchHooks Function()
    >;
typedef $$CouponRedemptionsTableCreateCompanionBuilder =
    CouponRedemptionsCompanion Function({
      required String id,
      required String campaignId,
      required String code,
      required String customerId,
      required String saleId,
      required int discountSatang,
      required String kind,
      required DateTime createdAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });
typedef $$CouponRedemptionsTableUpdateCompanionBuilder =
    CouponRedemptionsCompanion Function({
      Value<String> id,
      Value<String> campaignId,
      Value<String> code,
      Value<String> customerId,
      Value<String> saleId,
      Value<int> discountSatang,
      Value<String> kind,
      Value<DateTime> createdAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });

class $$CouponRedemptionsTableFilterComposer
    extends Composer<_$AppDatabase, $CouponRedemptionsTable> {
  $$CouponRedemptionsTableFilterComposer({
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

  ColumnFilters<String> get campaignId => $composableBuilder(
    column: $table.campaignId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get saleId => $composableBuilder(
    column: $table.saleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get discountSatang => $composableBuilder(
    column: $table.discountSatang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CouponRedemptionsTableOrderingComposer
    extends Composer<_$AppDatabase, $CouponRedemptionsTable> {
  $$CouponRedemptionsTableOrderingComposer({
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

  ColumnOrderings<String> get campaignId => $composableBuilder(
    column: $table.campaignId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get saleId => $composableBuilder(
    column: $table.saleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get discountSatang => $composableBuilder(
    column: $table.discountSatang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CouponRedemptionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CouponRedemptionsTable> {
  $$CouponRedemptionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get campaignId => $composableBuilder(
    column: $table.campaignId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get saleId =>
      $composableBuilder(column: $table.saleId, builder: (column) => column);

  GeneratedColumn<int> get discountSatang => $composableBuilder(
    column: $table.discountSatang,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$CouponRedemptionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CouponRedemptionsTable,
          CouponRedemption,
          $$CouponRedemptionsTableFilterComposer,
          $$CouponRedemptionsTableOrderingComposer,
          $$CouponRedemptionsTableAnnotationComposer,
          $$CouponRedemptionsTableCreateCompanionBuilder,
          $$CouponRedemptionsTableUpdateCompanionBuilder,
          (
            CouponRedemption,
            BaseReferences<
              _$AppDatabase,
              $CouponRedemptionsTable,
              CouponRedemption
            >,
          ),
          CouponRedemption,
          PrefetchHooks Function()
        > {
  $$CouponRedemptionsTableTableManager(
    _$AppDatabase db,
    $CouponRedemptionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CouponRedemptionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CouponRedemptionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CouponRedemptionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> campaignId = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String> customerId = const Value.absent(),
                Value<String> saleId = const Value.absent(),
                Value<int> discountSatang = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CouponRedemptionsCompanion(
                id: id,
                campaignId: campaignId,
                code: code,
                customerId: customerId,
                saleId: saleId,
                discountSatang: discountSatang,
                kind: kind,
                createdAt: createdAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String campaignId,
                required String code,
                required String customerId,
                required String saleId,
                required int discountSatang,
                required String kind,
                required DateTime createdAt,
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CouponRedemptionsCompanion.insert(
                id: id,
                campaignId: campaignId,
                code: code,
                customerId: customerId,
                saleId: saleId,
                discountSatang: discountSatang,
                kind: kind,
                createdAt: createdAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CouponRedemptionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CouponRedemptionsTable,
      CouponRedemption,
      $$CouponRedemptionsTableFilterComposer,
      $$CouponRedemptionsTableOrderingComposer,
      $$CouponRedemptionsTableAnnotationComposer,
      $$CouponRedemptionsTableCreateCompanionBuilder,
      $$CouponRedemptionsTableUpdateCompanionBuilder,
      (
        CouponRedemption,
        BaseReferences<
          _$AppDatabase,
          $CouponRedemptionsTable,
          CouponRedemption
        >,
      ),
      CouponRedemption,
      PrefetchHooks Function()
    >;
typedef $$ReceiptCouponSettingsTableCreateCompanionBuilder =
    ReceiptCouponSettingsCompanion Function({
      required String id,
      Value<bool> enabled,
      Value<String?> campaignId,
      Value<double> minSpend,
      Value<String> audience,
      Value<String> headerText,
      Value<DateTime?> updatedAt,
      Value<int> rowid,
    });
typedef $$ReceiptCouponSettingsTableUpdateCompanionBuilder =
    ReceiptCouponSettingsCompanion Function({
      Value<String> id,
      Value<bool> enabled,
      Value<String?> campaignId,
      Value<double> minSpend,
      Value<String> audience,
      Value<String> headerText,
      Value<DateTime?> updatedAt,
      Value<int> rowid,
    });

class $$ReceiptCouponSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $ReceiptCouponSettingsTable> {
  $$ReceiptCouponSettingsTableFilterComposer({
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

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get campaignId => $composableBuilder(
    column: $table.campaignId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get minSpend => $composableBuilder(
    column: $table.minSpend,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audience => $composableBuilder(
    column: $table.audience,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get headerText => $composableBuilder(
    column: $table.headerText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReceiptCouponSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReceiptCouponSettingsTable> {
  $$ReceiptCouponSettingsTableOrderingComposer({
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

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get campaignId => $composableBuilder(
    column: $table.campaignId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get minSpend => $composableBuilder(
    column: $table.minSpend,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audience => $composableBuilder(
    column: $table.audience,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get headerText => $composableBuilder(
    column: $table.headerText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReceiptCouponSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReceiptCouponSettingsTable> {
  $$ReceiptCouponSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<String> get campaignId => $composableBuilder(
    column: $table.campaignId,
    builder: (column) => column,
  );

  GeneratedColumn<double> get minSpend =>
      $composableBuilder(column: $table.minSpend, builder: (column) => column);

  GeneratedColumn<String> get audience =>
      $composableBuilder(column: $table.audience, builder: (column) => column);

  GeneratedColumn<String> get headerText => $composableBuilder(
    column: $table.headerText,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ReceiptCouponSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReceiptCouponSettingsTable,
          ReceiptCouponSetting,
          $$ReceiptCouponSettingsTableFilterComposer,
          $$ReceiptCouponSettingsTableOrderingComposer,
          $$ReceiptCouponSettingsTableAnnotationComposer,
          $$ReceiptCouponSettingsTableCreateCompanionBuilder,
          $$ReceiptCouponSettingsTableUpdateCompanionBuilder,
          (
            ReceiptCouponSetting,
            BaseReferences<
              _$AppDatabase,
              $ReceiptCouponSettingsTable,
              ReceiptCouponSetting
            >,
          ),
          ReceiptCouponSetting,
          PrefetchHooks Function()
        > {
  $$ReceiptCouponSettingsTableTableManager(
    _$AppDatabase db,
    $ReceiptCouponSettingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReceiptCouponSettingsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ReceiptCouponSettingsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ReceiptCouponSettingsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<String?> campaignId = const Value.absent(),
                Value<double> minSpend = const Value.absent(),
                Value<String> audience = const Value.absent(),
                Value<String> headerText = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReceiptCouponSettingsCompanion(
                id: id,
                enabled: enabled,
                campaignId: campaignId,
                minSpend: minSpend,
                audience: audience,
                headerText: headerText,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<bool> enabled = const Value.absent(),
                Value<String?> campaignId = const Value.absent(),
                Value<double> minSpend = const Value.absent(),
                Value<String> audience = const Value.absent(),
                Value<String> headerText = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReceiptCouponSettingsCompanion.insert(
                id: id,
                enabled: enabled,
                campaignId: campaignId,
                minSpend: minSpend,
                audience: audience,
                headerText: headerText,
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

typedef $$ReceiptCouponSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReceiptCouponSettingsTable,
      ReceiptCouponSetting,
      $$ReceiptCouponSettingsTableFilterComposer,
      $$ReceiptCouponSettingsTableOrderingComposer,
      $$ReceiptCouponSettingsTableAnnotationComposer,
      $$ReceiptCouponSettingsTableCreateCompanionBuilder,
      $$ReceiptCouponSettingsTableUpdateCompanionBuilder,
      (
        ReceiptCouponSetting,
        BaseReferences<
          _$AppDatabase,
          $ReceiptCouponSettingsTable,
          ReceiptCouponSetting
        >,
      ),
      ReceiptCouponSetting,
      PrefetchHooks Function()
    >;
typedef $$LaundryServicesTableCreateCompanionBuilder =
    LaundryServicesCompanion Function({
      required String productId,
      required String name,
      Value<bool> enabled,
      Value<int> goal,
      Value<String> rewardProductId,
      Value<String> rewardProductName,
      Value<int> rewardQuantity,
      Value<String> color,
      Value<DateTime?> updatedAt,
      Value<int> rowid,
    });
typedef $$LaundryServicesTableUpdateCompanionBuilder =
    LaundryServicesCompanion Function({
      Value<String> productId,
      Value<String> name,
      Value<bool> enabled,
      Value<int> goal,
      Value<String> rewardProductId,
      Value<String> rewardProductName,
      Value<int> rewardQuantity,
      Value<String> color,
      Value<DateTime?> updatedAt,
      Value<int> rowid,
    });

class $$LaundryServicesTableFilterComposer
    extends Composer<_$AppDatabase, $LaundryServicesTable> {
  $$LaundryServicesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get goal => $composableBuilder(
    column: $table.goal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rewardProductId => $composableBuilder(
    column: $table.rewardProductId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rewardProductName => $composableBuilder(
    column: $table.rewardProductName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rewardQuantity => $composableBuilder(
    column: $table.rewardQuantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LaundryServicesTableOrderingComposer
    extends Composer<_$AppDatabase, $LaundryServicesTable> {
  $$LaundryServicesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get goal => $composableBuilder(
    column: $table.goal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rewardProductId => $composableBuilder(
    column: $table.rewardProductId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rewardProductName => $composableBuilder(
    column: $table.rewardProductName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rewardQuantity => $composableBuilder(
    column: $table.rewardQuantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LaundryServicesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LaundryServicesTable> {
  $$LaundryServicesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<int> get goal =>
      $composableBuilder(column: $table.goal, builder: (column) => column);

  GeneratedColumn<String> get rewardProductId => $composableBuilder(
    column: $table.rewardProductId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rewardProductName => $composableBuilder(
    column: $table.rewardProductName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rewardQuantity => $composableBuilder(
    column: $table.rewardQuantity,
    builder: (column) => column,
  );

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LaundryServicesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LaundryServicesTable,
          LaundryService,
          $$LaundryServicesTableFilterComposer,
          $$LaundryServicesTableOrderingComposer,
          $$LaundryServicesTableAnnotationComposer,
          $$LaundryServicesTableCreateCompanionBuilder,
          $$LaundryServicesTableUpdateCompanionBuilder,
          (
            LaundryService,
            BaseReferences<
              _$AppDatabase,
              $LaundryServicesTable,
              LaundryService
            >,
          ),
          LaundryService,
          PrefetchHooks Function()
        > {
  $$LaundryServicesTableTableManager(
    _$AppDatabase db,
    $LaundryServicesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LaundryServicesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LaundryServicesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LaundryServicesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> productId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<int> goal = const Value.absent(),
                Value<String> rewardProductId = const Value.absent(),
                Value<String> rewardProductName = const Value.absent(),
                Value<int> rewardQuantity = const Value.absent(),
                Value<String> color = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LaundryServicesCompanion(
                productId: productId,
                name: name,
                enabled: enabled,
                goal: goal,
                rewardProductId: rewardProductId,
                rewardProductName: rewardProductName,
                rewardQuantity: rewardQuantity,
                color: color,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String productId,
                required String name,
                Value<bool> enabled = const Value.absent(),
                Value<int> goal = const Value.absent(),
                Value<String> rewardProductId = const Value.absent(),
                Value<String> rewardProductName = const Value.absent(),
                Value<int> rewardQuantity = const Value.absent(),
                Value<String> color = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LaundryServicesCompanion.insert(
                productId: productId,
                name: name,
                enabled: enabled,
                goal: goal,
                rewardProductId: rewardProductId,
                rewardProductName: rewardProductName,
                rewardQuantity: rewardQuantity,
                color: color,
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

typedef $$LaundryServicesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LaundryServicesTable,
      LaundryService,
      $$LaundryServicesTableFilterComposer,
      $$LaundryServicesTableOrderingComposer,
      $$LaundryServicesTableAnnotationComposer,
      $$LaundryServicesTableCreateCompanionBuilder,
      $$LaundryServicesTableUpdateCompanionBuilder,
      (
        LaundryService,
        BaseReferences<_$AppDatabase, $LaundryServicesTable, LaundryService>,
      ),
      LaundryService,
      PrefetchHooks Function()
    >;
typedef $$LaundryCardsTableCreateCompanionBuilder =
    LaundryCardsCompanion Function({
      required String customerId,
      required String productId,
      required String name,
      Value<int> balance,
      Value<DateTime?> updatedAt,
      Value<int> rowid,
    });
typedef $$LaundryCardsTableUpdateCompanionBuilder =
    LaundryCardsCompanion Function({
      Value<String> customerId,
      Value<String> productId,
      Value<String> name,
      Value<int> balance,
      Value<DateTime?> updatedAt,
      Value<int> rowid,
    });

class $$LaundryCardsTableFilterComposer
    extends Composer<_$AppDatabase, $LaundryCardsTable> {
  $$LaundryCardsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get balance => $composableBuilder(
    column: $table.balance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LaundryCardsTableOrderingComposer
    extends Composer<_$AppDatabase, $LaundryCardsTable> {
  $$LaundryCardsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get balance => $composableBuilder(
    column: $table.balance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LaundryCardsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LaundryCardsTable> {
  $$LaundryCardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get balance =>
      $composableBuilder(column: $table.balance, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LaundryCardsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LaundryCardsTable,
          LaundryCard,
          $$LaundryCardsTableFilterComposer,
          $$LaundryCardsTableOrderingComposer,
          $$LaundryCardsTableAnnotationComposer,
          $$LaundryCardsTableCreateCompanionBuilder,
          $$LaundryCardsTableUpdateCompanionBuilder,
          (
            LaundryCard,
            BaseReferences<_$AppDatabase, $LaundryCardsTable, LaundryCard>,
          ),
          LaundryCard,
          PrefetchHooks Function()
        > {
  $$LaundryCardsTableTableManager(_$AppDatabase db, $LaundryCardsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LaundryCardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LaundryCardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LaundryCardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> customerId = const Value.absent(),
                Value<String> productId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> balance = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LaundryCardsCompanion(
                customerId: customerId,
                productId: productId,
                name: name,
                balance: balance,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String customerId,
                required String productId,
                required String name,
                Value<int> balance = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LaundryCardsCompanion.insert(
                customerId: customerId,
                productId: productId,
                name: name,
                balance: balance,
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

typedef $$LaundryCardsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LaundryCardsTable,
      LaundryCard,
      $$LaundryCardsTableFilterComposer,
      $$LaundryCardsTableOrderingComposer,
      $$LaundryCardsTableAnnotationComposer,
      $$LaundryCardsTableCreateCompanionBuilder,
      $$LaundryCardsTableUpdateCompanionBuilder,
      (
        LaundryCard,
        BaseReferences<_$AppDatabase, $LaundryCardsTable, LaundryCard>,
      ),
      LaundryCard,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db, _db.categories);
  $$StorageLocationsTableTableManager get storageLocations =>
      $$StorageLocationsTableTableManager(_db, _db.storageLocations);
  $$ProductsTableTableManager get products =>
      $$ProductsTableTableManager(_db, _db.products);
  $$ProductBatchesTableTableManager get productBatches =>
      $$ProductBatchesTableTableManager(_db, _db.productBatches);
  $$ProductStockByLocationTableTableManager get productStockByLocation =>
      $$ProductStockByLocationTableTableManager(
        _db,
        _db.productStockByLocation,
      );
  $$ProductLocationAssignmentsTableTableManager
  get productLocationAssignments =>
      $$ProductLocationAssignmentsTableTableManager(
        _db,
        _db.productLocationAssignments,
      );
  $$SalesTableTableManager get sales =>
      $$SalesTableTableManager(_db, _db.sales);
  $$SaleItemsTableTableManager get saleItems =>
      $$SaleItemsTableTableManager(_db, _db.saleItems);
  $$StockMovementsTableTableManager get stockMovements =>
      $$StockMovementsTableTableManager(_db, _db.stockMovements);
  $$SyncOutboxTableTableManager get syncOutbox =>
      $$SyncOutboxTableTableManager(_db, _db.syncOutbox);
  $$SyncLogsTableTableManager get syncLogs =>
      $$SyncLogsTableTableManager(_db, _db.syncLogs);
  $$SyncHistoryItemsTableTableManager get syncHistoryItems =>
      $$SyncHistoryItemsTableTableManager(_db, _db.syncHistoryItems);
  $$StaffTableTableManager get staff =>
      $$StaffTableTableManager(_db, _db.staff);
  $$CustomersTableTableManager get customers =>
      $$CustomersTableTableManager(_db, _db.customers);
  $$LoyaltySettingsTableTableManager get loyaltySettings =>
      $$LoyaltySettingsTableTableManager(_db, _db.loyaltySettings);
  $$ManualDiscountSettingsTableTableManager get manualDiscountSettings =>
      $$ManualDiscountSettingsTableTableManager(
        _db,
        _db.manualDiscountSettings,
      );
  $$MoneyServiceSettingsTableTableManager get moneyServiceSettings =>
      $$MoneyServiceSettingsTableTableManager(_db, _db.moneyServiceSettings);
  $$MoneyServiceOrdersTableTableManager get moneyServiceOrders =>
      $$MoneyServiceOrdersTableTableManager(_db, _db.moneyServiceOrders);
  $$PromotionsTableTableManager get promotions =>
      $$PromotionsTableTableManager(_db, _db.promotions);
  $$CouponCampaignsTableTableManager get couponCampaigns =>
      $$CouponCampaignsTableTableManager(_db, _db.couponCampaigns);
  $$CouponsTableTableManager get coupons =>
      $$CouponsTableTableManager(_db, _db.coupons);
  $$CouponRedemptionsTableTableManager get couponRedemptions =>
      $$CouponRedemptionsTableTableManager(_db, _db.couponRedemptions);
  $$ReceiptCouponSettingsTableTableManager get receiptCouponSettings =>
      $$ReceiptCouponSettingsTableTableManager(_db, _db.receiptCouponSettings);
  $$LaundryServicesTableTableManager get laundryServices =>
      $$LaundryServicesTableTableManager(_db, _db.laundryServices);
  $$LaundryCardsTableTableManager get laundryCards =>
      $$LaundryCardsTableTableManager(_db, _db.laundryCards);
}
