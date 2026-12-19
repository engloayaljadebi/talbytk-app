// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ProductRecordsTable extends ProductRecords
    with TableInfo<$ProductRecordsTable, ProductRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerUserIdMeta = const VerificationMeta(
    'ownerUserId',
  );
  @override
  late final GeneratedColumn<String> ownerUserId = GeneratedColumn<String>(
    'owner_user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supplierIdMeta = const VerificationMeta(
    'supplierId',
  );
  @override
  late final GeneratedColumn<String> supplierId = GeneratedColumn<String>(
    'supplier_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _supplierNameMeta = const VerificationMeta(
    'supplierName',
  );
  @override
  late final GeneratedColumn<String> supplierName = GeneratedColumn<String>(
    'supplier_name',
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
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _brandMeta = const VerificationMeta('brand');
  @override
  late final GeneratedColumn<String> brand = GeneratedColumn<String>(
    'brand',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
  static const VerificationMeta _isAvailableMeta = const VerificationMeta(
    'isAvailable',
  );
  @override
  late final GeneratedColumn<bool> isAvailable = GeneratedColumn<bool>(
    'is_available',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_available" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _discountMeta = const VerificationMeta(
    'discount',
  );
  @override
  late final GeneratedColumn<double> discount = GeneratedColumn<double>(
    'discount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _ratingMeta = const VerificationMeta('rating');
  @override
  late final GeneratedColumn<double> rating = GeneratedColumn<double>(
    'rating',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _colorsJsonMeta = const VerificationMeta(
    'colorsJson',
  );
  @override
  late final GeneratedColumn<String> colorsJson = GeneratedColumn<String>(
    'colors_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _localImagePathMeta = const VerificationMeta(
    'localImagePath',
  );
  @override
  late final GeneratedColumn<String> localImagePath = GeneratedColumn<String>(
    'local_image_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _remoteImageUrlMeta = const VerificationMeta(
    'remoteImageUrl',
  );
  @override
  late final GeneratedColumn<String> remoteImageUrl = GeneratedColumn<String>(
    'remote_image_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverVersionMeta = const VerificationMeta(
    'serverVersion',
  );
  @override
  late final GeneratedColumn<int> serverVersion = GeneratedColumn<int>(
    'server_version',
    aliasedName,
    true,
    type: DriftSqlType.int,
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
    defaultValue: const Constant('pendingCreate'),
  );
  static const VerificationMeta _syncErrorMeta = const VerificationMeta(
    'syncError',
  );
  @override
  late final GeneratedColumn<String> syncError = GeneratedColumn<String>(
    'sync_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncAttemptsMeta = const VerificationMeta(
    'syncAttempts',
  );
  @override
  late final GeneratedColumn<int> syncAttempts = GeneratedColumn<int>(
    'sync_attempts',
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
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerUserId,
    supplierId,
    supplierName,
    name,
    category,
    brand,
    description,
    price,
    quantity,
    isAvailable,
    discount,
    rating,
    colorsJson,
    localImagePath,
    remoteImageUrl,
    serverVersion,
    syncStatus,
    syncError,
    syncAttempts,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'product_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProductRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_user_id')) {
      context.handle(
        _ownerUserIdMeta,
        ownerUserId.isAcceptableOrUnknown(
          data['owner_user_id']!,
          _ownerUserIdMeta,
        ),
      );
    }
    if (data.containsKey('supplier_id')) {
      context.handle(
        _supplierIdMeta,
        supplierId.isAcceptableOrUnknown(data['supplier_id']!, _supplierIdMeta),
      );
    } else if (isInserting) {
      context.missing(_supplierIdMeta);
    }
    if (data.containsKey('supplier_name')) {
      context.handle(
        _supplierNameMeta,
        supplierName.isAcceptableOrUnknown(
          data['supplier_name']!,
          _supplierNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_supplierNameMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('brand')) {
      context.handle(
        _brandMeta,
        brand.isAcceptableOrUnknown(data['brand']!, _brandMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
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
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    }
    if (data.containsKey('is_available')) {
      context.handle(
        _isAvailableMeta,
        isAvailable.isAcceptableOrUnknown(
          data['is_available']!,
          _isAvailableMeta,
        ),
      );
    }
    if (data.containsKey('discount')) {
      context.handle(
        _discountMeta,
        discount.isAcceptableOrUnknown(data['discount']!, _discountMeta),
      );
    }
    if (data.containsKey('rating')) {
      context.handle(
        _ratingMeta,
        rating.isAcceptableOrUnknown(data['rating']!, _ratingMeta),
      );
    }
    if (data.containsKey('colors_json')) {
      context.handle(
        _colorsJsonMeta,
        colorsJson.isAcceptableOrUnknown(data['colors_json']!, _colorsJsonMeta),
      );
    }
    if (data.containsKey('local_image_path')) {
      context.handle(
        _localImagePathMeta,
        localImagePath.isAcceptableOrUnknown(
          data['local_image_path']!,
          _localImagePathMeta,
        ),
      );
    }
    if (data.containsKey('remote_image_url')) {
      context.handle(
        _remoteImageUrlMeta,
        remoteImageUrl.isAcceptableOrUnknown(
          data['remote_image_url']!,
          _remoteImageUrlMeta,
        ),
      );
    }
    if (data.containsKey('server_version')) {
      context.handle(
        _serverVersionMeta,
        serverVersion.isAcceptableOrUnknown(
          data['server_version']!,
          _serverVersionMeta,
        ),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    if (data.containsKey('sync_error')) {
      context.handle(
        _syncErrorMeta,
        syncError.isAcceptableOrUnknown(data['sync_error']!, _syncErrorMeta),
      );
    }
    if (data.containsKey('sync_attempts')) {
      context.handle(
        _syncAttemptsMeta,
        syncAttempts.isAcceptableOrUnknown(
          data['sync_attempts']!,
          _syncAttemptsMeta,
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
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {ownerUserId, id},
  ];
  @override
  ProductRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_user_id'],
      ),
      supplierId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}supplier_id'],
      )!,
      supplierName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}supplier_name'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      brand: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}brand'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      price: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}price'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity'],
      )!,
      isAvailable: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_available'],
      )!,
      discount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}discount'],
      )!,
      rating: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rating'],
      )!,
      colorsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}colors_json'],
      )!,
      localImagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_image_path'],
      ),
      remoteImageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_image_url'],
      ),
      serverVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_version'],
      ),
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
      syncError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_error'],
      ),
      syncAttempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sync_attempts'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $ProductRecordsTable createAlias(String alias) {
    return $ProductRecordsTable(attachedDatabase, alias);
  }
}

class ProductRecord extends DataClass implements Insertable<ProductRecord> {
  final String id;

  /// NULL identifies historical records with unknown ownership.
  final String? ownerUserId;
  final String supplierId;
  final String supplierName;
  final String name;
  final String category;
  final String brand;
  final String description;
  final double price;
  final int quantity;
  final bool isAvailable;
  final double discount;
  final double rating;
  final String colorsJson;
  final String? localImagePath;
  final String? remoteImageUrl;

  /// Last optimistic-concurrency version confirmed by Laravel.
  final int? serverVersion;
  final String syncStatus;
  final String? syncError;
  final int syncAttempts;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const ProductRecord({
    required this.id,
    this.ownerUserId,
    required this.supplierId,
    required this.supplierName,
    required this.name,
    required this.category,
    required this.brand,
    required this.description,
    required this.price,
    required this.quantity,
    required this.isAvailable,
    required this.discount,
    required this.rating,
    required this.colorsJson,
    this.localImagePath,
    this.remoteImageUrl,
    this.serverVersion,
    required this.syncStatus,
    this.syncError,
    required this.syncAttempts,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || ownerUserId != null) {
      map['owner_user_id'] = Variable<String>(ownerUserId);
    }
    map['supplier_id'] = Variable<String>(supplierId);
    map['supplier_name'] = Variable<String>(supplierName);
    map['name'] = Variable<String>(name);
    map['category'] = Variable<String>(category);
    map['brand'] = Variable<String>(brand);
    map['description'] = Variable<String>(description);
    map['price'] = Variable<double>(price);
    map['quantity'] = Variable<int>(quantity);
    map['is_available'] = Variable<bool>(isAvailable);
    map['discount'] = Variable<double>(discount);
    map['rating'] = Variable<double>(rating);
    map['colors_json'] = Variable<String>(colorsJson);
    if (!nullToAbsent || localImagePath != null) {
      map['local_image_path'] = Variable<String>(localImagePath);
    }
    if (!nullToAbsent || remoteImageUrl != null) {
      map['remote_image_url'] = Variable<String>(remoteImageUrl);
    }
    if (!nullToAbsent || serverVersion != null) {
      map['server_version'] = Variable<int>(serverVersion);
    }
    map['sync_status'] = Variable<String>(syncStatus);
    if (!nullToAbsent || syncError != null) {
      map['sync_error'] = Variable<String>(syncError);
    }
    map['sync_attempts'] = Variable<int>(syncAttempts);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  ProductRecordsCompanion toCompanion(bool nullToAbsent) {
    return ProductRecordsCompanion(
      id: Value(id),
      ownerUserId: ownerUserId == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerUserId),
      supplierId: Value(supplierId),
      supplierName: Value(supplierName),
      name: Value(name),
      category: Value(category),
      brand: Value(brand),
      description: Value(description),
      price: Value(price),
      quantity: Value(quantity),
      isAvailable: Value(isAvailable),
      discount: Value(discount),
      rating: Value(rating),
      colorsJson: Value(colorsJson),
      localImagePath: localImagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(localImagePath),
      remoteImageUrl: remoteImageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteImageUrl),
      serverVersion: serverVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(serverVersion),
      syncStatus: Value(syncStatus),
      syncError: syncError == null && nullToAbsent
          ? const Value.absent()
          : Value(syncError),
      syncAttempts: Value(syncAttempts),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory ProductRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductRecord(
      id: serializer.fromJson<String>(json['id']),
      ownerUserId: serializer.fromJson<String?>(json['ownerUserId']),
      supplierId: serializer.fromJson<String>(json['supplierId']),
      supplierName: serializer.fromJson<String>(json['supplierName']),
      name: serializer.fromJson<String>(json['name']),
      category: serializer.fromJson<String>(json['category']),
      brand: serializer.fromJson<String>(json['brand']),
      description: serializer.fromJson<String>(json['description']),
      price: serializer.fromJson<double>(json['price']),
      quantity: serializer.fromJson<int>(json['quantity']),
      isAvailable: serializer.fromJson<bool>(json['isAvailable']),
      discount: serializer.fromJson<double>(json['discount']),
      rating: serializer.fromJson<double>(json['rating']),
      colorsJson: serializer.fromJson<String>(json['colorsJson']),
      localImagePath: serializer.fromJson<String?>(json['localImagePath']),
      remoteImageUrl: serializer.fromJson<String?>(json['remoteImageUrl']),
      serverVersion: serializer.fromJson<int?>(json['serverVersion']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      syncError: serializer.fromJson<String?>(json['syncError']),
      syncAttempts: serializer.fromJson<int>(json['syncAttempts']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'ownerUserId': serializer.toJson<String?>(ownerUserId),
      'supplierId': serializer.toJson<String>(supplierId),
      'supplierName': serializer.toJson<String>(supplierName),
      'name': serializer.toJson<String>(name),
      'category': serializer.toJson<String>(category),
      'brand': serializer.toJson<String>(brand),
      'description': serializer.toJson<String>(description),
      'price': serializer.toJson<double>(price),
      'quantity': serializer.toJson<int>(quantity),
      'isAvailable': serializer.toJson<bool>(isAvailable),
      'discount': serializer.toJson<double>(discount),
      'rating': serializer.toJson<double>(rating),
      'colorsJson': serializer.toJson<String>(colorsJson),
      'localImagePath': serializer.toJson<String?>(localImagePath),
      'remoteImageUrl': serializer.toJson<String?>(remoteImageUrl),
      'serverVersion': serializer.toJson<int?>(serverVersion),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'syncError': serializer.toJson<String?>(syncError),
      'syncAttempts': serializer.toJson<int>(syncAttempts),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  ProductRecord copyWith({
    String? id,
    Value<String?> ownerUserId = const Value.absent(),
    String? supplierId,
    String? supplierName,
    String? name,
    String? category,
    String? brand,
    String? description,
    double? price,
    int? quantity,
    bool? isAvailable,
    double? discount,
    double? rating,
    String? colorsJson,
    Value<String?> localImagePath = const Value.absent(),
    Value<String?> remoteImageUrl = const Value.absent(),
    Value<int?> serverVersion = const Value.absent(),
    String? syncStatus,
    Value<String?> syncError = const Value.absent(),
    int? syncAttempts,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => ProductRecord(
    id: id ?? this.id,
    ownerUserId: ownerUserId.present ? ownerUserId.value : this.ownerUserId,
    supplierId: supplierId ?? this.supplierId,
    supplierName: supplierName ?? this.supplierName,
    name: name ?? this.name,
    category: category ?? this.category,
    brand: brand ?? this.brand,
    description: description ?? this.description,
    price: price ?? this.price,
    quantity: quantity ?? this.quantity,
    isAvailable: isAvailable ?? this.isAvailable,
    discount: discount ?? this.discount,
    rating: rating ?? this.rating,
    colorsJson: colorsJson ?? this.colorsJson,
    localImagePath: localImagePath.present
        ? localImagePath.value
        : this.localImagePath,
    remoteImageUrl: remoteImageUrl.present
        ? remoteImageUrl.value
        : this.remoteImageUrl,
    serverVersion: serverVersion.present
        ? serverVersion.value
        : this.serverVersion,
    syncStatus: syncStatus ?? this.syncStatus,
    syncError: syncError.present ? syncError.value : this.syncError,
    syncAttempts: syncAttempts ?? this.syncAttempts,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  ProductRecord copyWithCompanion(ProductRecordsCompanion data) {
    return ProductRecord(
      id: data.id.present ? data.id.value : this.id,
      ownerUserId: data.ownerUserId.present
          ? data.ownerUserId.value
          : this.ownerUserId,
      supplierId: data.supplierId.present
          ? data.supplierId.value
          : this.supplierId,
      supplierName: data.supplierName.present
          ? data.supplierName.value
          : this.supplierName,
      name: data.name.present ? data.name.value : this.name,
      category: data.category.present ? data.category.value : this.category,
      brand: data.brand.present ? data.brand.value : this.brand,
      description: data.description.present
          ? data.description.value
          : this.description,
      price: data.price.present ? data.price.value : this.price,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      isAvailable: data.isAvailable.present
          ? data.isAvailable.value
          : this.isAvailable,
      discount: data.discount.present ? data.discount.value : this.discount,
      rating: data.rating.present ? data.rating.value : this.rating,
      colorsJson: data.colorsJson.present
          ? data.colorsJson.value
          : this.colorsJson,
      localImagePath: data.localImagePath.present
          ? data.localImagePath.value
          : this.localImagePath,
      remoteImageUrl: data.remoteImageUrl.present
          ? data.remoteImageUrl.value
          : this.remoteImageUrl,
      serverVersion: data.serverVersion.present
          ? data.serverVersion.value
          : this.serverVersion,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      syncError: data.syncError.present ? data.syncError.value : this.syncError,
      syncAttempts: data.syncAttempts.present
          ? data.syncAttempts.value
          : this.syncAttempts,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductRecord(')
          ..write('id: $id, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('supplierId: $supplierId, ')
          ..write('supplierName: $supplierName, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('brand: $brand, ')
          ..write('description: $description, ')
          ..write('price: $price, ')
          ..write('quantity: $quantity, ')
          ..write('isAvailable: $isAvailable, ')
          ..write('discount: $discount, ')
          ..write('rating: $rating, ')
          ..write('colorsJson: $colorsJson, ')
          ..write('localImagePath: $localImagePath, ')
          ..write('remoteImageUrl: $remoteImageUrl, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('syncError: $syncError, ')
          ..write('syncAttempts: $syncAttempts, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    ownerUserId,
    supplierId,
    supplierName,
    name,
    category,
    brand,
    description,
    price,
    quantity,
    isAvailable,
    discount,
    rating,
    colorsJson,
    localImagePath,
    remoteImageUrl,
    serverVersion,
    syncStatus,
    syncError,
    syncAttempts,
    createdAt,
    updatedAt,
    deletedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductRecord &&
          other.id == this.id &&
          other.ownerUserId == this.ownerUserId &&
          other.supplierId == this.supplierId &&
          other.supplierName == this.supplierName &&
          other.name == this.name &&
          other.category == this.category &&
          other.brand == this.brand &&
          other.description == this.description &&
          other.price == this.price &&
          other.quantity == this.quantity &&
          other.isAvailable == this.isAvailable &&
          other.discount == this.discount &&
          other.rating == this.rating &&
          other.colorsJson == this.colorsJson &&
          other.localImagePath == this.localImagePath &&
          other.remoteImageUrl == this.remoteImageUrl &&
          other.serverVersion == this.serverVersion &&
          other.syncStatus == this.syncStatus &&
          other.syncError == this.syncError &&
          other.syncAttempts == this.syncAttempts &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class ProductRecordsCompanion extends UpdateCompanion<ProductRecord> {
  final Value<String> id;
  final Value<String?> ownerUserId;
  final Value<String> supplierId;
  final Value<String> supplierName;
  final Value<String> name;
  final Value<String> category;
  final Value<String> brand;
  final Value<String> description;
  final Value<double> price;
  final Value<int> quantity;
  final Value<bool> isAvailable;
  final Value<double> discount;
  final Value<double> rating;
  final Value<String> colorsJson;
  final Value<String?> localImagePath;
  final Value<String?> remoteImageUrl;
  final Value<int?> serverVersion;
  final Value<String> syncStatus;
  final Value<String?> syncError;
  final Value<int> syncAttempts;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const ProductRecordsCompanion({
    this.id = const Value.absent(),
    this.ownerUserId = const Value.absent(),
    this.supplierId = const Value.absent(),
    this.supplierName = const Value.absent(),
    this.name = const Value.absent(),
    this.category = const Value.absent(),
    this.brand = const Value.absent(),
    this.description = const Value.absent(),
    this.price = const Value.absent(),
    this.quantity = const Value.absent(),
    this.isAvailable = const Value.absent(),
    this.discount = const Value.absent(),
    this.rating = const Value.absent(),
    this.colorsJson = const Value.absent(),
    this.localImagePath = const Value.absent(),
    this.remoteImageUrl = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.syncError = const Value.absent(),
    this.syncAttempts = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductRecordsCompanion.insert({
    required String id,
    this.ownerUserId = const Value.absent(),
    required String supplierId,
    required String supplierName,
    required String name,
    this.category = const Value.absent(),
    this.brand = const Value.absent(),
    this.description = const Value.absent(),
    required double price,
    this.quantity = const Value.absent(),
    this.isAvailable = const Value.absent(),
    this.discount = const Value.absent(),
    this.rating = const Value.absent(),
    this.colorsJson = const Value.absent(),
    this.localImagePath = const Value.absent(),
    this.remoteImageUrl = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.syncError = const Value.absent(),
    this.syncAttempts = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       supplierId = Value(supplierId),
       supplierName = Value(supplierName),
       name = Value(name),
       price = Value(price),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ProductRecord> custom({
    Expression<String>? id,
    Expression<String>? ownerUserId,
    Expression<String>? supplierId,
    Expression<String>? supplierName,
    Expression<String>? name,
    Expression<String>? category,
    Expression<String>? brand,
    Expression<String>? description,
    Expression<double>? price,
    Expression<int>? quantity,
    Expression<bool>? isAvailable,
    Expression<double>? discount,
    Expression<double>? rating,
    Expression<String>? colorsJson,
    Expression<String>? localImagePath,
    Expression<String>? remoteImageUrl,
    Expression<int>? serverVersion,
    Expression<String>? syncStatus,
    Expression<String>? syncError,
    Expression<int>? syncAttempts,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerUserId != null) 'owner_user_id': ownerUserId,
      if (supplierId != null) 'supplier_id': supplierId,
      if (supplierName != null) 'supplier_name': supplierName,
      if (name != null) 'name': name,
      if (category != null) 'category': category,
      if (brand != null) 'brand': brand,
      if (description != null) 'description': description,
      if (price != null) 'price': price,
      if (quantity != null) 'quantity': quantity,
      if (isAvailable != null) 'is_available': isAvailable,
      if (discount != null) 'discount': discount,
      if (rating != null) 'rating': rating,
      if (colorsJson != null) 'colors_json': colorsJson,
      if (localImagePath != null) 'local_image_path': localImagePath,
      if (remoteImageUrl != null) 'remote_image_url': remoteImageUrl,
      if (serverVersion != null) 'server_version': serverVersion,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (syncError != null) 'sync_error': syncError,
      if (syncAttempts != null) 'sync_attempts': syncAttempts,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductRecordsCompanion copyWith({
    Value<String>? id,
    Value<String?>? ownerUserId,
    Value<String>? supplierId,
    Value<String>? supplierName,
    Value<String>? name,
    Value<String>? category,
    Value<String>? brand,
    Value<String>? description,
    Value<double>? price,
    Value<int>? quantity,
    Value<bool>? isAvailable,
    Value<double>? discount,
    Value<double>? rating,
    Value<String>? colorsJson,
    Value<String?>? localImagePath,
    Value<String?>? remoteImageUrl,
    Value<int?>? serverVersion,
    Value<String>? syncStatus,
    Value<String?>? syncError,
    Value<int>? syncAttempts,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return ProductRecordsCompanion(
      id: id ?? this.id,
      ownerUserId: ownerUserId ?? this.ownerUserId,
      supplierId: supplierId ?? this.supplierId,
      supplierName: supplierName ?? this.supplierName,
      name: name ?? this.name,
      category: category ?? this.category,
      brand: brand ?? this.brand,
      description: description ?? this.description,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      isAvailable: isAvailable ?? this.isAvailable,
      discount: discount ?? this.discount,
      rating: rating ?? this.rating,
      colorsJson: colorsJson ?? this.colorsJson,
      localImagePath: localImagePath ?? this.localImagePath,
      remoteImageUrl: remoteImageUrl ?? this.remoteImageUrl,
      serverVersion: serverVersion ?? this.serverVersion,
      syncStatus: syncStatus ?? this.syncStatus,
      syncError: syncError ?? this.syncError,
      syncAttempts: syncAttempts ?? this.syncAttempts,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerUserId.present) {
      map['owner_user_id'] = Variable<String>(ownerUserId.value);
    }
    if (supplierId.present) {
      map['supplier_id'] = Variable<String>(supplierId.value);
    }
    if (supplierName.present) {
      map['supplier_name'] = Variable<String>(supplierName.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (brand.present) {
      map['brand'] = Variable<String>(brand.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (price.present) {
      map['price'] = Variable<double>(price.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (isAvailable.present) {
      map['is_available'] = Variable<bool>(isAvailable.value);
    }
    if (discount.present) {
      map['discount'] = Variable<double>(discount.value);
    }
    if (rating.present) {
      map['rating'] = Variable<double>(rating.value);
    }
    if (colorsJson.present) {
      map['colors_json'] = Variable<String>(colorsJson.value);
    }
    if (localImagePath.present) {
      map['local_image_path'] = Variable<String>(localImagePath.value);
    }
    if (remoteImageUrl.present) {
      map['remote_image_url'] = Variable<String>(remoteImageUrl.value);
    }
    if (serverVersion.present) {
      map['server_version'] = Variable<int>(serverVersion.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (syncError.present) {
      map['sync_error'] = Variable<String>(syncError.value);
    }
    if (syncAttempts.present) {
      map['sync_attempts'] = Variable<int>(syncAttempts.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductRecordsCompanion(')
          ..write('id: $id, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('supplierId: $supplierId, ')
          ..write('supplierName: $supplierName, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('brand: $brand, ')
          ..write('description: $description, ')
          ..write('price: $price, ')
          ..write('quantity: $quantity, ')
          ..write('isAvailable: $isAvailable, ')
          ..write('discount: $discount, ')
          ..write('rating: $rating, ')
          ..write('colorsJson: $colorsJson, ')
          ..write('localImagePath: $localImagePath, ')
          ..write('remoteImageUrl: $remoteImageUrl, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('syncError: $syncError, ')
          ..write('syncAttempts: $syncAttempts, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProductPublishAttemptRecordsTable extends ProductPublishAttemptRecords
    with
        TableInfo<
          $ProductPublishAttemptRecordsTable,
          ProductPublishAttemptRecord
        > {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductPublishAttemptRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idempotencyKeyMeta = const VerificationMeta(
    'idempotencyKey',
  );
  @override
  late final GeneratedColumn<String> idempotencyKey = GeneratedColumn<String>(
    'idempotency_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _clientProductIdMeta = const VerificationMeta(
    'clientProductId',
  );
  @override
  late final GeneratedColumn<String> clientProductId = GeneratedColumn<String>(
    'client_product_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerUserIdMeta = const VerificationMeta(
    'ownerUserId',
  );
  @override
  late final GeneratedColumn<String> ownerUserId = GeneratedColumn<String>(
    'owner_user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supplierIdMeta = const VerificationMeta(
    'supplierId',
  );
  @override
  late final GeneratedColumn<String> supplierId = GeneratedColumn<String>(
    'supplier_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _supplierNameMeta = const VerificationMeta(
    'supplierName',
  );
  @override
  late final GeneratedColumn<String> supplierName = GeneratedColumn<String>(
    'supplier_name',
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
  static const VerificationMeta _brandMeta = const VerificationMeta('brand');
  @override
  late final GeneratedColumn<String> brand = GeneratedColumn<String>(
    'brand',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
  static const VerificationMeta _isAvailableMeta = const VerificationMeta(
    'isAvailable',
  );
  @override
  late final GeneratedColumn<bool> isAvailable = GeneratedColumn<bool>(
    'is_available',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_available" IN (0, 1))',
    ),
  );
  static const VerificationMeta _localImagePathMeta = const VerificationMeta(
    'localImagePath',
  );
  @override
  late final GeneratedColumn<String> localImagePath = GeneratedColumn<String>(
    'local_image_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(ProductPublishAttemptStatuses.pending),
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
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
  static const VerificationMeta _nextAttemptAtMeta = const VerificationMeta(
    'nextAttemptAt',
  );
  @override
  late final GeneratedColumn<DateTime> nextAttemptAt =
      GeneratedColumn<DateTime>(
        'next_attempt_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _serverProductIdMeta = const VerificationMeta(
    'serverProductId',
  );
  @override
  late final GeneratedColumn<String> serverProductId = GeneratedColumn<String>(
    'server_product_id',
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
    idempotencyKey,
    clientProductId,
    ownerUserId,
    supplierId,
    supplierName,
    name,
    category,
    brand,
    description,
    price,
    quantity,
    isAvailable,
    localImagePath,
    status,
    attempts,
    lastError,
    nextAttemptAt,
    serverProductId,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'product_publish_attempt_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProductPublishAttemptRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('idempotency_key')) {
      context.handle(
        _idempotencyKeyMeta,
        idempotencyKey.isAcceptableOrUnknown(
          data['idempotency_key']!,
          _idempotencyKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_idempotencyKeyMeta);
    }
    if (data.containsKey('client_product_id')) {
      context.handle(
        _clientProductIdMeta,
        clientProductId.isAcceptableOrUnknown(
          data['client_product_id']!,
          _clientProductIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_clientProductIdMeta);
    }
    if (data.containsKey('owner_user_id')) {
      context.handle(
        _ownerUserIdMeta,
        ownerUserId.isAcceptableOrUnknown(
          data['owner_user_id']!,
          _ownerUserIdMeta,
        ),
      );
    }
    if (data.containsKey('supplier_id')) {
      context.handle(
        _supplierIdMeta,
        supplierId.isAcceptableOrUnknown(data['supplier_id']!, _supplierIdMeta),
      );
    } else if (isInserting) {
      context.missing(_supplierIdMeta);
    }
    if (data.containsKey('supplier_name')) {
      context.handle(
        _supplierNameMeta,
        supplierName.isAcceptableOrUnknown(
          data['supplier_name']!,
          _supplierNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_supplierNameMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('brand')) {
      context.handle(
        _brandMeta,
        brand.isAcceptableOrUnknown(data['brand']!, _brandMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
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
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('is_available')) {
      context.handle(
        _isAvailableMeta,
        isAvailable.isAcceptableOrUnknown(
          data['is_available']!,
          _isAvailableMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_isAvailableMeta);
    }
    if (data.containsKey('local_image_path')) {
      context.handle(
        _localImagePathMeta,
        localImagePath.isAcceptableOrUnknown(
          data['local_image_path']!,
          _localImagePathMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('next_attempt_at')) {
      context.handle(
        _nextAttemptAtMeta,
        nextAttemptAt.isAcceptableOrUnknown(
          data['next_attempt_at']!,
          _nextAttemptAtMeta,
        ),
      );
    }
    if (data.containsKey('server_product_id')) {
      context.handle(
        _serverProductIdMeta,
        serverProductId.isAcceptableOrUnknown(
          data['server_product_id']!,
          _serverProductIdMeta,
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {idempotencyKey};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {ownerUserId, clientProductId},
  ];
  @override
  ProductPublishAttemptRecord map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductPublishAttemptRecord(
      idempotencyKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idempotency_key'],
      )!,
      clientProductId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client_product_id'],
      )!,
      ownerUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_user_id'],
      ),
      supplierId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}supplier_id'],
      )!,
      supplierName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}supplier_name'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      brand: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}brand'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      price: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}price'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity'],
      )!,
      isAvailable: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_available'],
      )!,
      localImagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_image_path'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      nextAttemptAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_attempt_at'],
      ),
      serverProductId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_product_id'],
      ),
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
  $ProductPublishAttemptRecordsTable createAlias(String alias) {
    return $ProductPublishAttemptRecordsTable(attachedDatabase, alias);
  }
}

class ProductPublishAttemptRecord extends DataClass
    implements Insertable<ProductPublishAttemptRecord> {
  final String idempotencyKey;

  /// Temporary client-side identity of the logical publication.
  final String clientProductId;

  /// NULL identifies historical attempts with unknown ownership.
  final String? ownerUserId;
  final String supplierId;
  final String supplierName;
  final String name;
  final String category;
  final String brand;
  final String description;
  final double price;
  final int quantity;
  final bool isAvailable;

  /// Persisted local image path is needed so a retry after process restart
  /// sends the same image content again.
  final String? localImagePath;
  final String status;
  final int attempts;
  final String? lastError;
  final DateTime? nextAttemptAt;
  final String? serverProductId;
  final DateTime createdAt;
  final DateTime updatedAt;
  const ProductPublishAttemptRecord({
    required this.idempotencyKey,
    required this.clientProductId,
    this.ownerUserId,
    required this.supplierId,
    required this.supplierName,
    required this.name,
    required this.category,
    required this.brand,
    required this.description,
    required this.price,
    required this.quantity,
    required this.isAvailable,
    this.localImagePath,
    required this.status,
    required this.attempts,
    this.lastError,
    this.nextAttemptAt,
    this.serverProductId,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['idempotency_key'] = Variable<String>(idempotencyKey);
    map['client_product_id'] = Variable<String>(clientProductId);
    if (!nullToAbsent || ownerUserId != null) {
      map['owner_user_id'] = Variable<String>(ownerUserId);
    }
    map['supplier_id'] = Variable<String>(supplierId);
    map['supplier_name'] = Variable<String>(supplierName);
    map['name'] = Variable<String>(name);
    map['category'] = Variable<String>(category);
    map['brand'] = Variable<String>(brand);
    map['description'] = Variable<String>(description);
    map['price'] = Variable<double>(price);
    map['quantity'] = Variable<int>(quantity);
    map['is_available'] = Variable<bool>(isAvailable);
    if (!nullToAbsent || localImagePath != null) {
      map['local_image_path'] = Variable<String>(localImagePath);
    }
    map['status'] = Variable<String>(status);
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    if (!nullToAbsent || nextAttemptAt != null) {
      map['next_attempt_at'] = Variable<DateTime>(nextAttemptAt);
    }
    if (!nullToAbsent || serverProductId != null) {
      map['server_product_id'] = Variable<String>(serverProductId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ProductPublishAttemptRecordsCompanion toCompanion(bool nullToAbsent) {
    return ProductPublishAttemptRecordsCompanion(
      idempotencyKey: Value(idempotencyKey),
      clientProductId: Value(clientProductId),
      ownerUserId: ownerUserId == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerUserId),
      supplierId: Value(supplierId),
      supplierName: Value(supplierName),
      name: Value(name),
      category: Value(category),
      brand: Value(brand),
      description: Value(description),
      price: Value(price),
      quantity: Value(quantity),
      isAvailable: Value(isAvailable),
      localImagePath: localImagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(localImagePath),
      status: Value(status),
      attempts: Value(attempts),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      nextAttemptAt: nextAttemptAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextAttemptAt),
      serverProductId: serverProductId == null && nullToAbsent
          ? const Value.absent()
          : Value(serverProductId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ProductPublishAttemptRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductPublishAttemptRecord(
      idempotencyKey: serializer.fromJson<String>(json['idempotencyKey']),
      clientProductId: serializer.fromJson<String>(json['clientProductId']),
      ownerUserId: serializer.fromJson<String?>(json['ownerUserId']),
      supplierId: serializer.fromJson<String>(json['supplierId']),
      supplierName: serializer.fromJson<String>(json['supplierName']),
      name: serializer.fromJson<String>(json['name']),
      category: serializer.fromJson<String>(json['category']),
      brand: serializer.fromJson<String>(json['brand']),
      description: serializer.fromJson<String>(json['description']),
      price: serializer.fromJson<double>(json['price']),
      quantity: serializer.fromJson<int>(json['quantity']),
      isAvailable: serializer.fromJson<bool>(json['isAvailable']),
      localImagePath: serializer.fromJson<String?>(json['localImagePath']),
      status: serializer.fromJson<String>(json['status']),
      attempts: serializer.fromJson<int>(json['attempts']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      nextAttemptAt: serializer.fromJson<DateTime?>(json['nextAttemptAt']),
      serverProductId: serializer.fromJson<String?>(json['serverProductId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'idempotencyKey': serializer.toJson<String>(idempotencyKey),
      'clientProductId': serializer.toJson<String>(clientProductId),
      'ownerUserId': serializer.toJson<String?>(ownerUserId),
      'supplierId': serializer.toJson<String>(supplierId),
      'supplierName': serializer.toJson<String>(supplierName),
      'name': serializer.toJson<String>(name),
      'category': serializer.toJson<String>(category),
      'brand': serializer.toJson<String>(brand),
      'description': serializer.toJson<String>(description),
      'price': serializer.toJson<double>(price),
      'quantity': serializer.toJson<int>(quantity),
      'isAvailable': serializer.toJson<bool>(isAvailable),
      'localImagePath': serializer.toJson<String?>(localImagePath),
      'status': serializer.toJson<String>(status),
      'attempts': serializer.toJson<int>(attempts),
      'lastError': serializer.toJson<String?>(lastError),
      'nextAttemptAt': serializer.toJson<DateTime?>(nextAttemptAt),
      'serverProductId': serializer.toJson<String?>(serverProductId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ProductPublishAttemptRecord copyWith({
    String? idempotencyKey,
    String? clientProductId,
    Value<String?> ownerUserId = const Value.absent(),
    String? supplierId,
    String? supplierName,
    String? name,
    String? category,
    String? brand,
    String? description,
    double? price,
    int? quantity,
    bool? isAvailable,
    Value<String?> localImagePath = const Value.absent(),
    String? status,
    int? attempts,
    Value<String?> lastError = const Value.absent(),
    Value<DateTime?> nextAttemptAt = const Value.absent(),
    Value<String?> serverProductId = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => ProductPublishAttemptRecord(
    idempotencyKey: idempotencyKey ?? this.idempotencyKey,
    clientProductId: clientProductId ?? this.clientProductId,
    ownerUserId: ownerUserId.present ? ownerUserId.value : this.ownerUserId,
    supplierId: supplierId ?? this.supplierId,
    supplierName: supplierName ?? this.supplierName,
    name: name ?? this.name,
    category: category ?? this.category,
    brand: brand ?? this.brand,
    description: description ?? this.description,
    price: price ?? this.price,
    quantity: quantity ?? this.quantity,
    isAvailable: isAvailable ?? this.isAvailable,
    localImagePath: localImagePath.present
        ? localImagePath.value
        : this.localImagePath,
    status: status ?? this.status,
    attempts: attempts ?? this.attempts,
    lastError: lastError.present ? lastError.value : this.lastError,
    nextAttemptAt: nextAttemptAt.present
        ? nextAttemptAt.value
        : this.nextAttemptAt,
    serverProductId: serverProductId.present
        ? serverProductId.value
        : this.serverProductId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ProductPublishAttemptRecord copyWithCompanion(
    ProductPublishAttemptRecordsCompanion data,
  ) {
    return ProductPublishAttemptRecord(
      idempotencyKey: data.idempotencyKey.present
          ? data.idempotencyKey.value
          : this.idempotencyKey,
      clientProductId: data.clientProductId.present
          ? data.clientProductId.value
          : this.clientProductId,
      ownerUserId: data.ownerUserId.present
          ? data.ownerUserId.value
          : this.ownerUserId,
      supplierId: data.supplierId.present
          ? data.supplierId.value
          : this.supplierId,
      supplierName: data.supplierName.present
          ? data.supplierName.value
          : this.supplierName,
      name: data.name.present ? data.name.value : this.name,
      category: data.category.present ? data.category.value : this.category,
      brand: data.brand.present ? data.brand.value : this.brand,
      description: data.description.present
          ? data.description.value
          : this.description,
      price: data.price.present ? data.price.value : this.price,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      isAvailable: data.isAvailable.present
          ? data.isAvailable.value
          : this.isAvailable,
      localImagePath: data.localImagePath.present
          ? data.localImagePath.value
          : this.localImagePath,
      status: data.status.present ? data.status.value : this.status,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      nextAttemptAt: data.nextAttemptAt.present
          ? data.nextAttemptAt.value
          : this.nextAttemptAt,
      serverProductId: data.serverProductId.present
          ? data.serverProductId.value
          : this.serverProductId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductPublishAttemptRecord(')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('clientProductId: $clientProductId, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('supplierId: $supplierId, ')
          ..write('supplierName: $supplierName, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('brand: $brand, ')
          ..write('description: $description, ')
          ..write('price: $price, ')
          ..write('quantity: $quantity, ')
          ..write('isAvailable: $isAvailable, ')
          ..write('localImagePath: $localImagePath, ')
          ..write('status: $status, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('serverProductId: $serverProductId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    idempotencyKey,
    clientProductId,
    ownerUserId,
    supplierId,
    supplierName,
    name,
    category,
    brand,
    description,
    price,
    quantity,
    isAvailable,
    localImagePath,
    status,
    attempts,
    lastError,
    nextAttemptAt,
    serverProductId,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductPublishAttemptRecord &&
          other.idempotencyKey == this.idempotencyKey &&
          other.clientProductId == this.clientProductId &&
          other.ownerUserId == this.ownerUserId &&
          other.supplierId == this.supplierId &&
          other.supplierName == this.supplierName &&
          other.name == this.name &&
          other.category == this.category &&
          other.brand == this.brand &&
          other.description == this.description &&
          other.price == this.price &&
          other.quantity == this.quantity &&
          other.isAvailable == this.isAvailable &&
          other.localImagePath == this.localImagePath &&
          other.status == this.status &&
          other.attempts == this.attempts &&
          other.lastError == this.lastError &&
          other.nextAttemptAt == this.nextAttemptAt &&
          other.serverProductId == this.serverProductId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ProductPublishAttemptRecordsCompanion
    extends UpdateCompanion<ProductPublishAttemptRecord> {
  final Value<String> idempotencyKey;
  final Value<String> clientProductId;
  final Value<String?> ownerUserId;
  final Value<String> supplierId;
  final Value<String> supplierName;
  final Value<String> name;
  final Value<String> category;
  final Value<String> brand;
  final Value<String> description;
  final Value<double> price;
  final Value<int> quantity;
  final Value<bool> isAvailable;
  final Value<String?> localImagePath;
  final Value<String> status;
  final Value<int> attempts;
  final Value<String?> lastError;
  final Value<DateTime?> nextAttemptAt;
  final Value<String?> serverProductId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ProductPublishAttemptRecordsCompanion({
    this.idempotencyKey = const Value.absent(),
    this.clientProductId = const Value.absent(),
    this.ownerUserId = const Value.absent(),
    this.supplierId = const Value.absent(),
    this.supplierName = const Value.absent(),
    this.name = const Value.absent(),
    this.category = const Value.absent(),
    this.brand = const Value.absent(),
    this.description = const Value.absent(),
    this.price = const Value.absent(),
    this.quantity = const Value.absent(),
    this.isAvailable = const Value.absent(),
    this.localImagePath = const Value.absent(),
    this.status = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.serverProductId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductPublishAttemptRecordsCompanion.insert({
    required String idempotencyKey,
    required String clientProductId,
    this.ownerUserId = const Value.absent(),
    required String supplierId,
    required String supplierName,
    required String name,
    required String category,
    this.brand = const Value.absent(),
    this.description = const Value.absent(),
    required double price,
    required int quantity,
    required bool isAvailable,
    this.localImagePath = const Value.absent(),
    this.status = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.serverProductId = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : idempotencyKey = Value(idempotencyKey),
       clientProductId = Value(clientProductId),
       supplierId = Value(supplierId),
       supplierName = Value(supplierName),
       name = Value(name),
       category = Value(category),
       price = Value(price),
       quantity = Value(quantity),
       isAvailable = Value(isAvailable),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ProductPublishAttemptRecord> custom({
    Expression<String>? idempotencyKey,
    Expression<String>? clientProductId,
    Expression<String>? ownerUserId,
    Expression<String>? supplierId,
    Expression<String>? supplierName,
    Expression<String>? name,
    Expression<String>? category,
    Expression<String>? brand,
    Expression<String>? description,
    Expression<double>? price,
    Expression<int>? quantity,
    Expression<bool>? isAvailable,
    Expression<String>? localImagePath,
    Expression<String>? status,
    Expression<int>? attempts,
    Expression<String>? lastError,
    Expression<DateTime>? nextAttemptAt,
    Expression<String>? serverProductId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (idempotencyKey != null) 'idempotency_key': idempotencyKey,
      if (clientProductId != null) 'client_product_id': clientProductId,
      if (ownerUserId != null) 'owner_user_id': ownerUserId,
      if (supplierId != null) 'supplier_id': supplierId,
      if (supplierName != null) 'supplier_name': supplierName,
      if (name != null) 'name': name,
      if (category != null) 'category': category,
      if (brand != null) 'brand': brand,
      if (description != null) 'description': description,
      if (price != null) 'price': price,
      if (quantity != null) 'quantity': quantity,
      if (isAvailable != null) 'is_available': isAvailable,
      if (localImagePath != null) 'local_image_path': localImagePath,
      if (status != null) 'status': status,
      if (attempts != null) 'attempts': attempts,
      if (lastError != null) 'last_error': lastError,
      if (nextAttemptAt != null) 'next_attempt_at': nextAttemptAt,
      if (serverProductId != null) 'server_product_id': serverProductId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductPublishAttemptRecordsCompanion copyWith({
    Value<String>? idempotencyKey,
    Value<String>? clientProductId,
    Value<String?>? ownerUserId,
    Value<String>? supplierId,
    Value<String>? supplierName,
    Value<String>? name,
    Value<String>? category,
    Value<String>? brand,
    Value<String>? description,
    Value<double>? price,
    Value<int>? quantity,
    Value<bool>? isAvailable,
    Value<String?>? localImagePath,
    Value<String>? status,
    Value<int>? attempts,
    Value<String?>? lastError,
    Value<DateTime?>? nextAttemptAt,
    Value<String?>? serverProductId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ProductPublishAttemptRecordsCompanion(
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      clientProductId: clientProductId ?? this.clientProductId,
      ownerUserId: ownerUserId ?? this.ownerUserId,
      supplierId: supplierId ?? this.supplierId,
      supplierName: supplierName ?? this.supplierName,
      name: name ?? this.name,
      category: category ?? this.category,
      brand: brand ?? this.brand,
      description: description ?? this.description,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      isAvailable: isAvailable ?? this.isAvailable,
      localImagePath: localImagePath ?? this.localImagePath,
      status: status ?? this.status,
      attempts: attempts ?? this.attempts,
      lastError: lastError ?? this.lastError,
      nextAttemptAt: nextAttemptAt ?? this.nextAttemptAt,
      serverProductId: serverProductId ?? this.serverProductId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (idempotencyKey.present) {
      map['idempotency_key'] = Variable<String>(idempotencyKey.value);
    }
    if (clientProductId.present) {
      map['client_product_id'] = Variable<String>(clientProductId.value);
    }
    if (ownerUserId.present) {
      map['owner_user_id'] = Variable<String>(ownerUserId.value);
    }
    if (supplierId.present) {
      map['supplier_id'] = Variable<String>(supplierId.value);
    }
    if (supplierName.present) {
      map['supplier_name'] = Variable<String>(supplierName.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (brand.present) {
      map['brand'] = Variable<String>(brand.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (price.present) {
      map['price'] = Variable<double>(price.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (isAvailable.present) {
      map['is_available'] = Variable<bool>(isAvailable.value);
    }
    if (localImagePath.present) {
      map['local_image_path'] = Variable<String>(localImagePath.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (nextAttemptAt.present) {
      map['next_attempt_at'] = Variable<DateTime>(nextAttemptAt.value);
    }
    if (serverProductId.present) {
      map['server_product_id'] = Variable<String>(serverProductId.value);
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
    return (StringBuffer('ProductPublishAttemptRecordsCompanion(')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('clientProductId: $clientProductId, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('supplierId: $supplierId, ')
          ..write('supplierName: $supplierName, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('brand: $brand, ')
          ..write('description: $description, ')
          ..write('price: $price, ')
          ..write('quantity: $quantity, ')
          ..write('isAvailable: $isAvailable, ')
          ..write('localImagePath: $localImagePath, ')
          ..write('status: $status, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('serverProductId: $serverProductId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProductDiscoveryRecordsTable extends ProductDiscoveryRecords
    with TableInfo<$ProductDiscoveryRecordsTable, ProductDiscoveryRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductDiscoveryRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _supplierIdMeta = const VerificationMeta(
    'supplierId',
  );
  @override
  late final GeneratedColumn<String> supplierId = GeneratedColumn<String>(
    'supplier_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _supplierNameMeta = const VerificationMeta(
    'supplierName',
  );
  @override
  late final GeneratedColumn<String> supplierName = GeneratedColumn<String>(
    'supplier_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _supplierGovernorateMeta =
      const VerificationMeta('supplierGovernorate');
  @override
  late final GeneratedColumn<String> supplierGovernorate =
      GeneratedColumn<String>(
        'supplier_governorate',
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
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _brandMeta = const VerificationMeta('brand');
  @override
  late final GeneratedColumn<String> brand = GeneratedColumn<String>(
    'brand',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
  static const VerificationMeta _isAvailableMeta = const VerificationMeta(
    'isAvailable',
  );
  @override
  late final GeneratedColumn<bool> isAvailable = GeneratedColumn<bool>(
    'is_available',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_available" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _discountMeta = const VerificationMeta(
    'discount',
  );
  @override
  late final GeneratedColumn<double> discount = GeneratedColumn<double>(
    'discount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _ratingMeta = const VerificationMeta('rating');
  @override
  late final GeneratedColumn<double> rating = GeneratedColumn<double>(
    'rating',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _colorsJsonMeta = const VerificationMeta(
    'colorsJson',
  );
  @override
  late final GeneratedColumn<String> colorsJson = GeneratedColumn<String>(
    'colors_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _remoteImageUrlMeta = const VerificationMeta(
    'remoteImageUrl',
  );
  @override
  late final GeneratedColumn<String> remoteImageUrl = GeneratedColumn<String>(
    'remote_image_url',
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
    supplierId,
    supplierName,
    supplierGovernorate,
    name,
    category,
    brand,
    description,
    price,
    quantity,
    isAvailable,
    discount,
    rating,
    colorsJson,
    remoteImageUrl,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'product_discovery_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProductDiscoveryRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('supplier_id')) {
      context.handle(
        _supplierIdMeta,
        supplierId.isAcceptableOrUnknown(data['supplier_id']!, _supplierIdMeta),
      );
    } else if (isInserting) {
      context.missing(_supplierIdMeta);
    }
    if (data.containsKey('supplier_name')) {
      context.handle(
        _supplierNameMeta,
        supplierName.isAcceptableOrUnknown(
          data['supplier_name']!,
          _supplierNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_supplierNameMeta);
    }
    if (data.containsKey('supplier_governorate')) {
      context.handle(
        _supplierGovernorateMeta,
        supplierGovernorate.isAcceptableOrUnknown(
          data['supplier_governorate']!,
          _supplierGovernorateMeta,
        ),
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
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('brand')) {
      context.handle(
        _brandMeta,
        brand.isAcceptableOrUnknown(data['brand']!, _brandMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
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
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    }
    if (data.containsKey('is_available')) {
      context.handle(
        _isAvailableMeta,
        isAvailable.isAcceptableOrUnknown(
          data['is_available']!,
          _isAvailableMeta,
        ),
      );
    }
    if (data.containsKey('discount')) {
      context.handle(
        _discountMeta,
        discount.isAcceptableOrUnknown(data['discount']!, _discountMeta),
      );
    }
    if (data.containsKey('rating')) {
      context.handle(
        _ratingMeta,
        rating.isAcceptableOrUnknown(data['rating']!, _ratingMeta),
      );
    }
    if (data.containsKey('colors_json')) {
      context.handle(
        _colorsJsonMeta,
        colorsJson.isAcceptableOrUnknown(data['colors_json']!, _colorsJsonMeta),
      );
    }
    if (data.containsKey('remote_image_url')) {
      context.handle(
        _remoteImageUrlMeta,
        remoteImageUrl.isAcceptableOrUnknown(
          data['remote_image_url']!,
          _remoteImageUrlMeta,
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProductDiscoveryRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductDiscoveryRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      supplierId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}supplier_id'],
      )!,
      supplierName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}supplier_name'],
      )!,
      supplierGovernorate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}supplier_governorate'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      brand: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}brand'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      price: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}price'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity'],
      )!,
      isAvailable: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_available'],
      )!,
      discount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}discount'],
      )!,
      rating: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rating'],
      )!,
      colorsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}colors_json'],
      )!,
      remoteImageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_image_url'],
      ),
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
  $ProductDiscoveryRecordsTable createAlias(String alias) {
    return $ProductDiscoveryRecordsTable(attachedDatabase, alias);
  }
}

class ProductDiscoveryRecord extends DataClass
    implements Insertable<ProductDiscoveryRecord> {
  final String id;
  final String supplierId;
  final String supplierName;

  /// Primary supplier location governorate returned by Laravel.
  final String? supplierGovernorate;
  final String name;
  final String category;
  final String brand;
  final String description;
  final double price;
  final int quantity;
  final bool isAvailable;
  final double discount;
  final double rating;
  final String colorsJson;
  final String? remoteImageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  const ProductDiscoveryRecord({
    required this.id,
    required this.supplierId,
    required this.supplierName,
    this.supplierGovernorate,
    required this.name,
    required this.category,
    required this.brand,
    required this.description,
    required this.price,
    required this.quantity,
    required this.isAvailable,
    required this.discount,
    required this.rating,
    required this.colorsJson,
    this.remoteImageUrl,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['supplier_id'] = Variable<String>(supplierId);
    map['supplier_name'] = Variable<String>(supplierName);
    if (!nullToAbsent || supplierGovernorate != null) {
      map['supplier_governorate'] = Variable<String>(supplierGovernorate);
    }
    map['name'] = Variable<String>(name);
    map['category'] = Variable<String>(category);
    map['brand'] = Variable<String>(brand);
    map['description'] = Variable<String>(description);
    map['price'] = Variable<double>(price);
    map['quantity'] = Variable<int>(quantity);
    map['is_available'] = Variable<bool>(isAvailable);
    map['discount'] = Variable<double>(discount);
    map['rating'] = Variable<double>(rating);
    map['colors_json'] = Variable<String>(colorsJson);
    if (!nullToAbsent || remoteImageUrl != null) {
      map['remote_image_url'] = Variable<String>(remoteImageUrl);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ProductDiscoveryRecordsCompanion toCompanion(bool nullToAbsent) {
    return ProductDiscoveryRecordsCompanion(
      id: Value(id),
      supplierId: Value(supplierId),
      supplierName: Value(supplierName),
      supplierGovernorate: supplierGovernorate == null && nullToAbsent
          ? const Value.absent()
          : Value(supplierGovernorate),
      name: Value(name),
      category: Value(category),
      brand: Value(brand),
      description: Value(description),
      price: Value(price),
      quantity: Value(quantity),
      isAvailable: Value(isAvailable),
      discount: Value(discount),
      rating: Value(rating),
      colorsJson: Value(colorsJson),
      remoteImageUrl: remoteImageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteImageUrl),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ProductDiscoveryRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductDiscoveryRecord(
      id: serializer.fromJson<String>(json['id']),
      supplierId: serializer.fromJson<String>(json['supplierId']),
      supplierName: serializer.fromJson<String>(json['supplierName']),
      supplierGovernorate: serializer.fromJson<String?>(
        json['supplierGovernorate'],
      ),
      name: serializer.fromJson<String>(json['name']),
      category: serializer.fromJson<String>(json['category']),
      brand: serializer.fromJson<String>(json['brand']),
      description: serializer.fromJson<String>(json['description']),
      price: serializer.fromJson<double>(json['price']),
      quantity: serializer.fromJson<int>(json['quantity']),
      isAvailable: serializer.fromJson<bool>(json['isAvailable']),
      discount: serializer.fromJson<double>(json['discount']),
      rating: serializer.fromJson<double>(json['rating']),
      colorsJson: serializer.fromJson<String>(json['colorsJson']),
      remoteImageUrl: serializer.fromJson<String?>(json['remoteImageUrl']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'supplierId': serializer.toJson<String>(supplierId),
      'supplierName': serializer.toJson<String>(supplierName),
      'supplierGovernorate': serializer.toJson<String?>(supplierGovernorate),
      'name': serializer.toJson<String>(name),
      'category': serializer.toJson<String>(category),
      'brand': serializer.toJson<String>(brand),
      'description': serializer.toJson<String>(description),
      'price': serializer.toJson<double>(price),
      'quantity': serializer.toJson<int>(quantity),
      'isAvailable': serializer.toJson<bool>(isAvailable),
      'discount': serializer.toJson<double>(discount),
      'rating': serializer.toJson<double>(rating),
      'colorsJson': serializer.toJson<String>(colorsJson),
      'remoteImageUrl': serializer.toJson<String?>(remoteImageUrl),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ProductDiscoveryRecord copyWith({
    String? id,
    String? supplierId,
    String? supplierName,
    Value<String?> supplierGovernorate = const Value.absent(),
    String? name,
    String? category,
    String? brand,
    String? description,
    double? price,
    int? quantity,
    bool? isAvailable,
    double? discount,
    double? rating,
    String? colorsJson,
    Value<String?> remoteImageUrl = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => ProductDiscoveryRecord(
    id: id ?? this.id,
    supplierId: supplierId ?? this.supplierId,
    supplierName: supplierName ?? this.supplierName,
    supplierGovernorate: supplierGovernorate.present
        ? supplierGovernorate.value
        : this.supplierGovernorate,
    name: name ?? this.name,
    category: category ?? this.category,
    brand: brand ?? this.brand,
    description: description ?? this.description,
    price: price ?? this.price,
    quantity: quantity ?? this.quantity,
    isAvailable: isAvailable ?? this.isAvailable,
    discount: discount ?? this.discount,
    rating: rating ?? this.rating,
    colorsJson: colorsJson ?? this.colorsJson,
    remoteImageUrl: remoteImageUrl.present
        ? remoteImageUrl.value
        : this.remoteImageUrl,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ProductDiscoveryRecord copyWithCompanion(
    ProductDiscoveryRecordsCompanion data,
  ) {
    return ProductDiscoveryRecord(
      id: data.id.present ? data.id.value : this.id,
      supplierId: data.supplierId.present
          ? data.supplierId.value
          : this.supplierId,
      supplierName: data.supplierName.present
          ? data.supplierName.value
          : this.supplierName,
      supplierGovernorate: data.supplierGovernorate.present
          ? data.supplierGovernorate.value
          : this.supplierGovernorate,
      name: data.name.present ? data.name.value : this.name,
      category: data.category.present ? data.category.value : this.category,
      brand: data.brand.present ? data.brand.value : this.brand,
      description: data.description.present
          ? data.description.value
          : this.description,
      price: data.price.present ? data.price.value : this.price,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      isAvailable: data.isAvailable.present
          ? data.isAvailable.value
          : this.isAvailable,
      discount: data.discount.present ? data.discount.value : this.discount,
      rating: data.rating.present ? data.rating.value : this.rating,
      colorsJson: data.colorsJson.present
          ? data.colorsJson.value
          : this.colorsJson,
      remoteImageUrl: data.remoteImageUrl.present
          ? data.remoteImageUrl.value
          : this.remoteImageUrl,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductDiscoveryRecord(')
          ..write('id: $id, ')
          ..write('supplierId: $supplierId, ')
          ..write('supplierName: $supplierName, ')
          ..write('supplierGovernorate: $supplierGovernorate, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('brand: $brand, ')
          ..write('description: $description, ')
          ..write('price: $price, ')
          ..write('quantity: $quantity, ')
          ..write('isAvailable: $isAvailable, ')
          ..write('discount: $discount, ')
          ..write('rating: $rating, ')
          ..write('colorsJson: $colorsJson, ')
          ..write('remoteImageUrl: $remoteImageUrl, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    supplierId,
    supplierName,
    supplierGovernorate,
    name,
    category,
    brand,
    description,
    price,
    quantity,
    isAvailable,
    discount,
    rating,
    colorsJson,
    remoteImageUrl,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductDiscoveryRecord &&
          other.id == this.id &&
          other.supplierId == this.supplierId &&
          other.supplierName == this.supplierName &&
          other.supplierGovernorate == this.supplierGovernorate &&
          other.name == this.name &&
          other.category == this.category &&
          other.brand == this.brand &&
          other.description == this.description &&
          other.price == this.price &&
          other.quantity == this.quantity &&
          other.isAvailable == this.isAvailable &&
          other.discount == this.discount &&
          other.rating == this.rating &&
          other.colorsJson == this.colorsJson &&
          other.remoteImageUrl == this.remoteImageUrl &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ProductDiscoveryRecordsCompanion
    extends UpdateCompanion<ProductDiscoveryRecord> {
  final Value<String> id;
  final Value<String> supplierId;
  final Value<String> supplierName;
  final Value<String?> supplierGovernorate;
  final Value<String> name;
  final Value<String> category;
  final Value<String> brand;
  final Value<String> description;
  final Value<double> price;
  final Value<int> quantity;
  final Value<bool> isAvailable;
  final Value<double> discount;
  final Value<double> rating;
  final Value<String> colorsJson;
  final Value<String?> remoteImageUrl;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ProductDiscoveryRecordsCompanion({
    this.id = const Value.absent(),
    this.supplierId = const Value.absent(),
    this.supplierName = const Value.absent(),
    this.supplierGovernorate = const Value.absent(),
    this.name = const Value.absent(),
    this.category = const Value.absent(),
    this.brand = const Value.absent(),
    this.description = const Value.absent(),
    this.price = const Value.absent(),
    this.quantity = const Value.absent(),
    this.isAvailable = const Value.absent(),
    this.discount = const Value.absent(),
    this.rating = const Value.absent(),
    this.colorsJson = const Value.absent(),
    this.remoteImageUrl = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductDiscoveryRecordsCompanion.insert({
    required String id,
    required String supplierId,
    required String supplierName,
    this.supplierGovernorate = const Value.absent(),
    required String name,
    this.category = const Value.absent(),
    this.brand = const Value.absent(),
    this.description = const Value.absent(),
    required double price,
    this.quantity = const Value.absent(),
    this.isAvailable = const Value.absent(),
    this.discount = const Value.absent(),
    this.rating = const Value.absent(),
    this.colorsJson = const Value.absent(),
    this.remoteImageUrl = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       supplierId = Value(supplierId),
       supplierName = Value(supplierName),
       name = Value(name),
       price = Value(price),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ProductDiscoveryRecord> custom({
    Expression<String>? id,
    Expression<String>? supplierId,
    Expression<String>? supplierName,
    Expression<String>? supplierGovernorate,
    Expression<String>? name,
    Expression<String>? category,
    Expression<String>? brand,
    Expression<String>? description,
    Expression<double>? price,
    Expression<int>? quantity,
    Expression<bool>? isAvailable,
    Expression<double>? discount,
    Expression<double>? rating,
    Expression<String>? colorsJson,
    Expression<String>? remoteImageUrl,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (supplierId != null) 'supplier_id': supplierId,
      if (supplierName != null) 'supplier_name': supplierName,
      if (supplierGovernorate != null)
        'supplier_governorate': supplierGovernorate,
      if (name != null) 'name': name,
      if (category != null) 'category': category,
      if (brand != null) 'brand': brand,
      if (description != null) 'description': description,
      if (price != null) 'price': price,
      if (quantity != null) 'quantity': quantity,
      if (isAvailable != null) 'is_available': isAvailable,
      if (discount != null) 'discount': discount,
      if (rating != null) 'rating': rating,
      if (colorsJson != null) 'colors_json': colorsJson,
      if (remoteImageUrl != null) 'remote_image_url': remoteImageUrl,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductDiscoveryRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? supplierId,
    Value<String>? supplierName,
    Value<String?>? supplierGovernorate,
    Value<String>? name,
    Value<String>? category,
    Value<String>? brand,
    Value<String>? description,
    Value<double>? price,
    Value<int>? quantity,
    Value<bool>? isAvailable,
    Value<double>? discount,
    Value<double>? rating,
    Value<String>? colorsJson,
    Value<String?>? remoteImageUrl,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ProductDiscoveryRecordsCompanion(
      id: id ?? this.id,
      supplierId: supplierId ?? this.supplierId,
      supplierName: supplierName ?? this.supplierName,
      supplierGovernorate: supplierGovernorate ?? this.supplierGovernorate,
      name: name ?? this.name,
      category: category ?? this.category,
      brand: brand ?? this.brand,
      description: description ?? this.description,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      isAvailable: isAvailable ?? this.isAvailable,
      discount: discount ?? this.discount,
      rating: rating ?? this.rating,
      colorsJson: colorsJson ?? this.colorsJson,
      remoteImageUrl: remoteImageUrl ?? this.remoteImageUrl,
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
    if (supplierId.present) {
      map['supplier_id'] = Variable<String>(supplierId.value);
    }
    if (supplierName.present) {
      map['supplier_name'] = Variable<String>(supplierName.value);
    }
    if (supplierGovernorate.present) {
      map['supplier_governorate'] = Variable<String>(supplierGovernorate.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (brand.present) {
      map['brand'] = Variable<String>(brand.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (price.present) {
      map['price'] = Variable<double>(price.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (isAvailable.present) {
      map['is_available'] = Variable<bool>(isAvailable.value);
    }
    if (discount.present) {
      map['discount'] = Variable<double>(discount.value);
    }
    if (rating.present) {
      map['rating'] = Variable<double>(rating.value);
    }
    if (colorsJson.present) {
      map['colors_json'] = Variable<String>(colorsJson.value);
    }
    if (remoteImageUrl.present) {
      map['remote_image_url'] = Variable<String>(remoteImageUrl.value);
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
    return (StringBuffer('ProductDiscoveryRecordsCompanion(')
          ..write('id: $id, ')
          ..write('supplierId: $supplierId, ')
          ..write('supplierName: $supplierName, ')
          ..write('supplierGovernorate: $supplierGovernorate, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('brand: $brand, ')
          ..write('description: $description, ')
          ..write('price: $price, ')
          ..write('quantity: $quantity, ')
          ..write('isAvailable: $isAvailable, ')
          ..write('discount: $discount, ')
          ..write('rating: $rating, ')
          ..write('colorsJson: $colorsJson, ')
          ..write('remoteImageUrl: $remoteImageUrl, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OrderRecordsTable extends OrderRecords
    with TableInfo<$OrderRecordsTable, OrderRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OrderRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerUserIdMeta = const VerificationMeta(
    'ownerUserId',
  );
  @override
  late final GeneratedColumn<String> ownerUserId = GeneratedColumn<String>(
    'owner_user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _orderNumberMeta = const VerificationMeta(
    'orderNumber',
  );
  @override
  late final GeneratedColumn<String> orderNumber = GeneratedColumn<String>(
    'order_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _buyerBusinessIdMeta = const VerificationMeta(
    'buyerBusinessId',
  );
  @override
  late final GeneratedColumn<String> buyerBusinessId = GeneratedColumn<String>(
    'buyer_business_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _buyerBusinessNameMeta = const VerificationMeta(
    'buyerBusinessName',
  );
  @override
  late final GeneratedColumn<String> buyerBusinessName =
      GeneratedColumn<String>(
        'buyer_business_name',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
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
  static const VerificationMeta _aggregateStatusMeta = const VerificationMeta(
    'aggregateStatus',
  );
  @override
  late final GeneratedColumn<String> aggregateStatus = GeneratedColumn<String>(
    'aggregate_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending_responses'),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerUserId,
    orderNumber,
    buyerBusinessId,
    buyerBusinessName,
    status,
    aggregateStatus,
    notes,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'order_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<OrderRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_user_id')) {
      context.handle(
        _ownerUserIdMeta,
        ownerUserId.isAcceptableOrUnknown(
          data['owner_user_id']!,
          _ownerUserIdMeta,
        ),
      );
    }
    if (data.containsKey('order_number')) {
      context.handle(
        _orderNumberMeta,
        orderNumber.isAcceptableOrUnknown(
          data['order_number']!,
          _orderNumberMeta,
        ),
      );
    }
    if (data.containsKey('buyer_business_id')) {
      context.handle(
        _buyerBusinessIdMeta,
        buyerBusinessId.isAcceptableOrUnknown(
          data['buyer_business_id']!,
          _buyerBusinessIdMeta,
        ),
      );
    }
    if (data.containsKey('buyer_business_name')) {
      context.handle(
        _buyerBusinessNameMeta,
        buyerBusinessName.isAcceptableOrUnknown(
          data['buyer_business_name']!,
          _buyerBusinessNameMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('aggregate_status')) {
      context.handle(
        _aggregateStatusMeta,
        aggregateStatus.isAcceptableOrUnknown(
          data['aggregate_status']!,
          _aggregateStatusMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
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
  OrderRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OrderRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_user_id'],
      ),
      orderNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}order_number'],
      ),
      buyerBusinessId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}buyer_business_id'],
      ),
      buyerBusinessName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}buyer_business_name'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      aggregateStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}aggregate_status'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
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
  $OrderRecordsTable createAlias(String alias) {
    return $OrderRecordsTable(attachedDatabase, alias);
  }
}

class OrderRecord extends DataClass implements Insertable<OrderRecord> {
  final String id;

  /// Null is reserved for legacy records with unknown ownership.
  final String? ownerUserId;

  /// Server-issued reference, absent until the order is synchronized.
  final String? orderNumber;

  /// Business identity recorded when the order was submitted.
  final String? buyerBusinessId;

  /// Server-provided commercial name at submission time.
  final String? buyerBusinessName;
  final String status;
  final String aggregateStatus;
  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  const OrderRecord({
    required this.id,
    this.ownerUserId,
    this.orderNumber,
    this.buyerBusinessId,
    this.buyerBusinessName,
    required this.status,
    required this.aggregateStatus,
    required this.notes,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || ownerUserId != null) {
      map['owner_user_id'] = Variable<String>(ownerUserId);
    }
    if (!nullToAbsent || orderNumber != null) {
      map['order_number'] = Variable<String>(orderNumber);
    }
    if (!nullToAbsent || buyerBusinessId != null) {
      map['buyer_business_id'] = Variable<String>(buyerBusinessId);
    }
    if (!nullToAbsent || buyerBusinessName != null) {
      map['buyer_business_name'] = Variable<String>(buyerBusinessName);
    }
    map['status'] = Variable<String>(status);
    map['aggregate_status'] = Variable<String>(aggregateStatus);
    map['notes'] = Variable<String>(notes);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  OrderRecordsCompanion toCompanion(bool nullToAbsent) {
    return OrderRecordsCompanion(
      id: Value(id),
      ownerUserId: ownerUserId == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerUserId),
      orderNumber: orderNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(orderNumber),
      buyerBusinessId: buyerBusinessId == null && nullToAbsent
          ? const Value.absent()
          : Value(buyerBusinessId),
      buyerBusinessName: buyerBusinessName == null && nullToAbsent
          ? const Value.absent()
          : Value(buyerBusinessName),
      status: Value(status),
      aggregateStatus: Value(aggregateStatus),
      notes: Value(notes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory OrderRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OrderRecord(
      id: serializer.fromJson<String>(json['id']),
      ownerUserId: serializer.fromJson<String?>(json['ownerUserId']),
      orderNumber: serializer.fromJson<String?>(json['orderNumber']),
      buyerBusinessId: serializer.fromJson<String?>(json['buyerBusinessId']),
      buyerBusinessName: serializer.fromJson<String?>(
        json['buyerBusinessName'],
      ),
      status: serializer.fromJson<String>(json['status']),
      aggregateStatus: serializer.fromJson<String>(json['aggregateStatus']),
      notes: serializer.fromJson<String>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'ownerUserId': serializer.toJson<String?>(ownerUserId),
      'orderNumber': serializer.toJson<String?>(orderNumber),
      'buyerBusinessId': serializer.toJson<String?>(buyerBusinessId),
      'buyerBusinessName': serializer.toJson<String?>(buyerBusinessName),
      'status': serializer.toJson<String>(status),
      'aggregateStatus': serializer.toJson<String>(aggregateStatus),
      'notes': serializer.toJson<String>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  OrderRecord copyWith({
    String? id,
    Value<String?> ownerUserId = const Value.absent(),
    Value<String?> orderNumber = const Value.absent(),
    Value<String?> buyerBusinessId = const Value.absent(),
    Value<String?> buyerBusinessName = const Value.absent(),
    String? status,
    String? aggregateStatus,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => OrderRecord(
    id: id ?? this.id,
    ownerUserId: ownerUserId.present ? ownerUserId.value : this.ownerUserId,
    orderNumber: orderNumber.present ? orderNumber.value : this.orderNumber,
    buyerBusinessId: buyerBusinessId.present
        ? buyerBusinessId.value
        : this.buyerBusinessId,
    buyerBusinessName: buyerBusinessName.present
        ? buyerBusinessName.value
        : this.buyerBusinessName,
    status: status ?? this.status,
    aggregateStatus: aggregateStatus ?? this.aggregateStatus,
    notes: notes ?? this.notes,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  OrderRecord copyWithCompanion(OrderRecordsCompanion data) {
    return OrderRecord(
      id: data.id.present ? data.id.value : this.id,
      ownerUserId: data.ownerUserId.present
          ? data.ownerUserId.value
          : this.ownerUserId,
      orderNumber: data.orderNumber.present
          ? data.orderNumber.value
          : this.orderNumber,
      buyerBusinessId: data.buyerBusinessId.present
          ? data.buyerBusinessId.value
          : this.buyerBusinessId,
      buyerBusinessName: data.buyerBusinessName.present
          ? data.buyerBusinessName.value
          : this.buyerBusinessName,
      status: data.status.present ? data.status.value : this.status,
      aggregateStatus: data.aggregateStatus.present
          ? data.aggregateStatus.value
          : this.aggregateStatus,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OrderRecord(')
          ..write('id: $id, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('orderNumber: $orderNumber, ')
          ..write('buyerBusinessId: $buyerBusinessId, ')
          ..write('buyerBusinessName: $buyerBusinessName, ')
          ..write('status: $status, ')
          ..write('aggregateStatus: $aggregateStatus, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ownerUserId,
    orderNumber,
    buyerBusinessId,
    buyerBusinessName,
    status,
    aggregateStatus,
    notes,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OrderRecord &&
          other.id == this.id &&
          other.ownerUserId == this.ownerUserId &&
          other.orderNumber == this.orderNumber &&
          other.buyerBusinessId == this.buyerBusinessId &&
          other.buyerBusinessName == this.buyerBusinessName &&
          other.status == this.status &&
          other.aggregateStatus == this.aggregateStatus &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class OrderRecordsCompanion extends UpdateCompanion<OrderRecord> {
  final Value<String> id;
  final Value<String?> ownerUserId;
  final Value<String?> orderNumber;
  final Value<String?> buyerBusinessId;
  final Value<String?> buyerBusinessName;
  final Value<String> status;
  final Value<String> aggregateStatus;
  final Value<String> notes;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const OrderRecordsCompanion({
    this.id = const Value.absent(),
    this.ownerUserId = const Value.absent(),
    this.orderNumber = const Value.absent(),
    this.buyerBusinessId = const Value.absent(),
    this.buyerBusinessName = const Value.absent(),
    this.status = const Value.absent(),
    this.aggregateStatus = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OrderRecordsCompanion.insert({
    required String id,
    this.ownerUserId = const Value.absent(),
    this.orderNumber = const Value.absent(),
    this.buyerBusinessId = const Value.absent(),
    this.buyerBusinessName = const Value.absent(),
    this.status = const Value.absent(),
    this.aggregateStatus = const Value.absent(),
    this.notes = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<OrderRecord> custom({
    Expression<String>? id,
    Expression<String>? ownerUserId,
    Expression<String>? orderNumber,
    Expression<String>? buyerBusinessId,
    Expression<String>? buyerBusinessName,
    Expression<String>? status,
    Expression<String>? aggregateStatus,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerUserId != null) 'owner_user_id': ownerUserId,
      if (orderNumber != null) 'order_number': orderNumber,
      if (buyerBusinessId != null) 'buyer_business_id': buyerBusinessId,
      if (buyerBusinessName != null) 'buyer_business_name': buyerBusinessName,
      if (status != null) 'status': status,
      if (aggregateStatus != null) 'aggregate_status': aggregateStatus,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OrderRecordsCompanion copyWith({
    Value<String>? id,
    Value<String?>? ownerUserId,
    Value<String?>? orderNumber,
    Value<String?>? buyerBusinessId,
    Value<String?>? buyerBusinessName,
    Value<String>? status,
    Value<String>? aggregateStatus,
    Value<String>? notes,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return OrderRecordsCompanion(
      id: id ?? this.id,
      ownerUserId: ownerUserId ?? this.ownerUserId,
      orderNumber: orderNumber ?? this.orderNumber,
      buyerBusinessId: buyerBusinessId ?? this.buyerBusinessId,
      buyerBusinessName: buyerBusinessName ?? this.buyerBusinessName,
      status: status ?? this.status,
      aggregateStatus: aggregateStatus ?? this.aggregateStatus,
      notes: notes ?? this.notes,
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
    if (ownerUserId.present) {
      map['owner_user_id'] = Variable<String>(ownerUserId.value);
    }
    if (orderNumber.present) {
      map['order_number'] = Variable<String>(orderNumber.value);
    }
    if (buyerBusinessId.present) {
      map['buyer_business_id'] = Variable<String>(buyerBusinessId.value);
    }
    if (buyerBusinessName.present) {
      map['buyer_business_name'] = Variable<String>(buyerBusinessName.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (aggregateStatus.present) {
      map['aggregate_status'] = Variable<String>(aggregateStatus.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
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
    return (StringBuffer('OrderRecordsCompanion(')
          ..write('id: $id, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('orderNumber: $orderNumber, ')
          ..write('buyerBusinessId: $buyerBusinessId, ')
          ..write('buyerBusinessName: $buyerBusinessName, ')
          ..write('status: $status, ')
          ..write('aggregateStatus: $aggregateStatus, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OrderItemRecordsTable extends OrderItemRecords
    with TableInfo<$OrderItemRecordsTable, OrderItemRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OrderItemRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _orderIdMeta = const VerificationMeta(
    'orderId',
  );
  @override
  late final GeneratedColumn<String> orderId = GeneratedColumn<String>(
    'order_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES order_records (id) ON DELETE CASCADE',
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
  );
  static const VerificationMeta _supplierIdMeta = const VerificationMeta(
    'supplierId',
  );
  @override
  late final GeneratedColumn<String> supplierId = GeneratedColumn<String>(
    'supplier_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supplierNameMeta = const VerificationMeta(
    'supplierName',
  );
  @override
  late final GeneratedColumn<String> supplierName = GeneratedColumn<String>(
    'supplier_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
  static const VerificationMeta _imageUrlMeta = const VerificationMeta(
    'imageUrl',
  );
  @override
  late final GeneratedColumn<String> imageUrl = GeneratedColumn<String>(
    'image_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _itemTypeMeta = const VerificationMeta(
    'itemType',
  );
  @override
  late final GeneratedColumn<String> itemType = GeneratedColumn<String>(
    'item_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('catalog'),
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    orderId,
    productId,
    supplierId,
    supplierName,
    productName,
    unitPrice,
    quantity,
    imageUrl,
    itemType,
    unit,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'order_item_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<OrderItemRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('order_id')) {
      context.handle(
        _orderIdMeta,
        orderId.isAcceptableOrUnknown(data['order_id']!, _orderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIdMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    }
    if (data.containsKey('supplier_id')) {
      context.handle(
        _supplierIdMeta,
        supplierId.isAcceptableOrUnknown(data['supplier_id']!, _supplierIdMeta),
      );
    }
    if (data.containsKey('supplier_name')) {
      context.handle(
        _supplierNameMeta,
        supplierName.isAcceptableOrUnknown(
          data['supplier_name']!,
          _supplierNameMeta,
        ),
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
    if (data.containsKey('image_url')) {
      context.handle(
        _imageUrlMeta,
        imageUrl.isAcceptableOrUnknown(data['image_url']!, _imageUrlMeta),
      );
    }
    if (data.containsKey('item_type')) {
      context.handle(
        _itemTypeMeta,
        itemType.isAcceptableOrUnknown(data['item_type']!, _itemTypeMeta),
      );
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OrderItemRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OrderItemRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      orderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}order_id'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      ),
      supplierId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}supplier_id'],
      ),
      supplierName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}supplier_name'],
      )!,
      productName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_name'],
      )!,
      unitPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}unit_price'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity'],
      )!,
      imageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_url'],
      )!,
      itemType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_type'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $OrderItemRecordsTable createAlias(String alias) {
    return $OrderItemRecordsTable(attachedDatabase, alias);
  }
}

class OrderItemRecord extends DataClass implements Insertable<OrderItemRecord> {
  final String id;
  final String orderId;
  final String? productId;
  final String? supplierId;
  final String supplierName;
  final String productName;
  final double unitPrice;
  final int quantity;
  final String imageUrl;

  /// 'catalog' for a product-backed item, 'manual' for a typed item.
  final String itemType;
  final String? unit;
  final String? note;
  const OrderItemRecord({
    required this.id,
    required this.orderId,
    this.productId,
    this.supplierId,
    required this.supplierName,
    required this.productName,
    required this.unitPrice,
    required this.quantity,
    required this.imageUrl,
    required this.itemType,
    this.unit,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['order_id'] = Variable<String>(orderId);
    if (!nullToAbsent || productId != null) {
      map['product_id'] = Variable<String>(productId);
    }
    if (!nullToAbsent || supplierId != null) {
      map['supplier_id'] = Variable<String>(supplierId);
    }
    map['supplier_name'] = Variable<String>(supplierName);
    map['product_name'] = Variable<String>(productName);
    map['unit_price'] = Variable<double>(unitPrice);
    map['quantity'] = Variable<int>(quantity);
    map['image_url'] = Variable<String>(imageUrl);
    map['item_type'] = Variable<String>(itemType);
    if (!nullToAbsent || unit != null) {
      map['unit'] = Variable<String>(unit);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  OrderItemRecordsCompanion toCompanion(bool nullToAbsent) {
    return OrderItemRecordsCompanion(
      id: Value(id),
      orderId: Value(orderId),
      productId: productId == null && nullToAbsent
          ? const Value.absent()
          : Value(productId),
      supplierId: supplierId == null && nullToAbsent
          ? const Value.absent()
          : Value(supplierId),
      supplierName: Value(supplierName),
      productName: Value(productName),
      unitPrice: Value(unitPrice),
      quantity: Value(quantity),
      imageUrl: Value(imageUrl),
      itemType: Value(itemType),
      unit: unit == null && nullToAbsent ? const Value.absent() : Value(unit),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory OrderItemRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OrderItemRecord(
      id: serializer.fromJson<String>(json['id']),
      orderId: serializer.fromJson<String>(json['orderId']),
      productId: serializer.fromJson<String?>(json['productId']),
      supplierId: serializer.fromJson<String?>(json['supplierId']),
      supplierName: serializer.fromJson<String>(json['supplierName']),
      productName: serializer.fromJson<String>(json['productName']),
      unitPrice: serializer.fromJson<double>(json['unitPrice']),
      quantity: serializer.fromJson<int>(json['quantity']),
      imageUrl: serializer.fromJson<String>(json['imageUrl']),
      itemType: serializer.fromJson<String>(json['itemType']),
      unit: serializer.fromJson<String?>(json['unit']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'orderId': serializer.toJson<String>(orderId),
      'productId': serializer.toJson<String?>(productId),
      'supplierId': serializer.toJson<String?>(supplierId),
      'supplierName': serializer.toJson<String>(supplierName),
      'productName': serializer.toJson<String>(productName),
      'unitPrice': serializer.toJson<double>(unitPrice),
      'quantity': serializer.toJson<int>(quantity),
      'imageUrl': serializer.toJson<String>(imageUrl),
      'itemType': serializer.toJson<String>(itemType),
      'unit': serializer.toJson<String?>(unit),
      'note': serializer.toJson<String?>(note),
    };
  }

  OrderItemRecord copyWith({
    String? id,
    String? orderId,
    Value<String?> productId = const Value.absent(),
    Value<String?> supplierId = const Value.absent(),
    String? supplierName,
    String? productName,
    double? unitPrice,
    int? quantity,
    String? imageUrl,
    String? itemType,
    Value<String?> unit = const Value.absent(),
    Value<String?> note = const Value.absent(),
  }) => OrderItemRecord(
    id: id ?? this.id,
    orderId: orderId ?? this.orderId,
    productId: productId.present ? productId.value : this.productId,
    supplierId: supplierId.present ? supplierId.value : this.supplierId,
    supplierName: supplierName ?? this.supplierName,
    productName: productName ?? this.productName,
    unitPrice: unitPrice ?? this.unitPrice,
    quantity: quantity ?? this.quantity,
    imageUrl: imageUrl ?? this.imageUrl,
    itemType: itemType ?? this.itemType,
    unit: unit.present ? unit.value : this.unit,
    note: note.present ? note.value : this.note,
  );
  OrderItemRecord copyWithCompanion(OrderItemRecordsCompanion data) {
    return OrderItemRecord(
      id: data.id.present ? data.id.value : this.id,
      orderId: data.orderId.present ? data.orderId.value : this.orderId,
      productId: data.productId.present ? data.productId.value : this.productId,
      supplierId: data.supplierId.present
          ? data.supplierId.value
          : this.supplierId,
      supplierName: data.supplierName.present
          ? data.supplierName.value
          : this.supplierName,
      productName: data.productName.present
          ? data.productName.value
          : this.productName,
      unitPrice: data.unitPrice.present ? data.unitPrice.value : this.unitPrice,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      imageUrl: data.imageUrl.present ? data.imageUrl.value : this.imageUrl,
      itemType: data.itemType.present ? data.itemType.value : this.itemType,
      unit: data.unit.present ? data.unit.value : this.unit,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OrderItemRecord(')
          ..write('id: $id, ')
          ..write('orderId: $orderId, ')
          ..write('productId: $productId, ')
          ..write('supplierId: $supplierId, ')
          ..write('supplierName: $supplierName, ')
          ..write('productName: $productName, ')
          ..write('unitPrice: $unitPrice, ')
          ..write('quantity: $quantity, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('itemType: $itemType, ')
          ..write('unit: $unit, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    orderId,
    productId,
    supplierId,
    supplierName,
    productName,
    unitPrice,
    quantity,
    imageUrl,
    itemType,
    unit,
    note,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OrderItemRecord &&
          other.id == this.id &&
          other.orderId == this.orderId &&
          other.productId == this.productId &&
          other.supplierId == this.supplierId &&
          other.supplierName == this.supplierName &&
          other.productName == this.productName &&
          other.unitPrice == this.unitPrice &&
          other.quantity == this.quantity &&
          other.imageUrl == this.imageUrl &&
          other.itemType == this.itemType &&
          other.unit == this.unit &&
          other.note == this.note);
}

class OrderItemRecordsCompanion extends UpdateCompanion<OrderItemRecord> {
  final Value<String> id;
  final Value<String> orderId;
  final Value<String?> productId;
  final Value<String?> supplierId;
  final Value<String> supplierName;
  final Value<String> productName;
  final Value<double> unitPrice;
  final Value<int> quantity;
  final Value<String> imageUrl;
  final Value<String> itemType;
  final Value<String?> unit;
  final Value<String?> note;
  final Value<int> rowid;
  const OrderItemRecordsCompanion({
    this.id = const Value.absent(),
    this.orderId = const Value.absent(),
    this.productId = const Value.absent(),
    this.supplierId = const Value.absent(),
    this.supplierName = const Value.absent(),
    this.productName = const Value.absent(),
    this.unitPrice = const Value.absent(),
    this.quantity = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.itemType = const Value.absent(),
    this.unit = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OrderItemRecordsCompanion.insert({
    required String id,
    required String orderId,
    this.productId = const Value.absent(),
    this.supplierId = const Value.absent(),
    this.supplierName = const Value.absent(),
    required String productName,
    required double unitPrice,
    required int quantity,
    this.imageUrl = const Value.absent(),
    this.itemType = const Value.absent(),
    this.unit = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       orderId = Value(orderId),
       productName = Value(productName),
       unitPrice = Value(unitPrice),
       quantity = Value(quantity);
  static Insertable<OrderItemRecord> custom({
    Expression<String>? id,
    Expression<String>? orderId,
    Expression<String>? productId,
    Expression<String>? supplierId,
    Expression<String>? supplierName,
    Expression<String>? productName,
    Expression<double>? unitPrice,
    Expression<int>? quantity,
    Expression<String>? imageUrl,
    Expression<String>? itemType,
    Expression<String>? unit,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (orderId != null) 'order_id': orderId,
      if (productId != null) 'product_id': productId,
      if (supplierId != null) 'supplier_id': supplierId,
      if (supplierName != null) 'supplier_name': supplierName,
      if (productName != null) 'product_name': productName,
      if (unitPrice != null) 'unit_price': unitPrice,
      if (quantity != null) 'quantity': quantity,
      if (imageUrl != null) 'image_url': imageUrl,
      if (itemType != null) 'item_type': itemType,
      if (unit != null) 'unit': unit,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OrderItemRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? orderId,
    Value<String?>? productId,
    Value<String?>? supplierId,
    Value<String>? supplierName,
    Value<String>? productName,
    Value<double>? unitPrice,
    Value<int>? quantity,
    Value<String>? imageUrl,
    Value<String>? itemType,
    Value<String?>? unit,
    Value<String?>? note,
    Value<int>? rowid,
  }) {
    return OrderItemRecordsCompanion(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      productId: productId ?? this.productId,
      supplierId: supplierId ?? this.supplierId,
      supplierName: supplierName ?? this.supplierName,
      productName: productName ?? this.productName,
      unitPrice: unitPrice ?? this.unitPrice,
      quantity: quantity ?? this.quantity,
      imageUrl: imageUrl ?? this.imageUrl,
      itemType: itemType ?? this.itemType,
      unit: unit ?? this.unit,
      note: note ?? this.note,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (orderId.present) {
      map['order_id'] = Variable<String>(orderId.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (supplierId.present) {
      map['supplier_id'] = Variable<String>(supplierId.value);
    }
    if (supplierName.present) {
      map['supplier_name'] = Variable<String>(supplierName.value);
    }
    if (productName.present) {
      map['product_name'] = Variable<String>(productName.value);
    }
    if (unitPrice.present) {
      map['unit_price'] = Variable<double>(unitPrice.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (imageUrl.present) {
      map['image_url'] = Variable<String>(imageUrl.value);
    }
    if (itemType.present) {
      map['item_type'] = Variable<String>(itemType.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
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
    return (StringBuffer('OrderItemRecordsCompanion(')
          ..write('id: $id, ')
          ..write('orderId: $orderId, ')
          ..write('productId: $productId, ')
          ..write('supplierId: $supplierId, ')
          ..write('supplierName: $supplierName, ')
          ..write('productName: $productName, ')
          ..write('unitPrice: $unitPrice, ')
          ..write('quantity: $quantity, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('itemType: $itemType, ')
          ..write('unit: $unit, ')
          ..write('note: $note, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CartRecordsTable extends CartRecords
    with TableInfo<$CartRecordsTable, CartRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CartRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerUserIdMeta = const VerificationMeta(
    'ownerUserId',
  );
  @override
  late final GeneratedColumn<String> ownerUserId = GeneratedColumn<String>(
    'owner_user_id',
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
    ownerUserId,
    name,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cart_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<CartRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_user_id')) {
      context.handle(
        _ownerUserIdMeta,
        ownerUserId.isAcceptableOrUnknown(
          data['owner_user_id']!,
          _ownerUserIdMeta,
        ),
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
  CartRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CartRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_user_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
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
  $CartRecordsTable createAlias(String alias) {
    return $CartRecordsTable(attachedDatabase, alias);
  }
}

class CartRecord extends DataClass implements Insertable<CartRecord> {
  final String id;
  final String? ownerUserId;
  final String name;
  final DateTime createdAt;
  final DateTime updatedAt;
  const CartRecord({
    required this.id,
    this.ownerUserId,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || ownerUserId != null) {
      map['owner_user_id'] = Variable<String>(ownerUserId);
    }
    map['name'] = Variable<String>(name);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CartRecordsCompanion toCompanion(bool nullToAbsent) {
    return CartRecordsCompanion(
      id: Value(id),
      ownerUserId: ownerUserId == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerUserId),
      name: Value(name),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory CartRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CartRecord(
      id: serializer.fromJson<String>(json['id']),
      ownerUserId: serializer.fromJson<String?>(json['ownerUserId']),
      name: serializer.fromJson<String>(json['name']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'ownerUserId': serializer.toJson<String?>(ownerUserId),
      'name': serializer.toJson<String>(name),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  CartRecord copyWith({
    String? id,
    Value<String?> ownerUserId = const Value.absent(),
    String? name,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => CartRecord(
    id: id ?? this.id,
    ownerUserId: ownerUserId.present ? ownerUserId.value : this.ownerUserId,
    name: name ?? this.name,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  CartRecord copyWithCompanion(CartRecordsCompanion data) {
    return CartRecord(
      id: data.id.present ? data.id.value : this.id,
      ownerUserId: data.ownerUserId.present
          ? data.ownerUserId.value
          : this.ownerUserId,
      name: data.name.present ? data.name.value : this.name,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CartRecord(')
          ..write('id: $id, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, ownerUserId, name, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CartRecord &&
          other.id == this.id &&
          other.ownerUserId == this.ownerUserId &&
          other.name == this.name &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CartRecordsCompanion extends UpdateCompanion<CartRecord> {
  final Value<String> id;
  final Value<String?> ownerUserId;
  final Value<String> name;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const CartRecordsCompanion({
    this.id = const Value.absent(),
    this.ownerUserId = const Value.absent(),
    this.name = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CartRecordsCompanion.insert({
    required String id,
    this.ownerUserId = const Value.absent(),
    required String name,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<CartRecord> custom({
    Expression<String>? id,
    Expression<String>? ownerUserId,
    Expression<String>? name,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerUserId != null) 'owner_user_id': ownerUserId,
      if (name != null) 'name': name,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CartRecordsCompanion copyWith({
    Value<String>? id,
    Value<String?>? ownerUserId,
    Value<String>? name,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return CartRecordsCompanion(
      id: id ?? this.id,
      ownerUserId: ownerUserId ?? this.ownerUserId,
      name: name ?? this.name,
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
    if (ownerUserId.present) {
      map['owner_user_id'] = Variable<String>(ownerUserId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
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
    return (StringBuffer('CartRecordsCompanion(')
          ..write('id: $id, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CartActiveSelectionRecordsTable extends CartActiveSelectionRecords
    with
        TableInfo<$CartActiveSelectionRecordsTable, CartActiveSelectionRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CartActiveSelectionRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ownerUserIdMeta = const VerificationMeta(
    'ownerUserId',
  );
  @override
  late final GeneratedColumn<String> ownerUserId = GeneratedColumn<String>(
    'owner_user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cartIdMeta = const VerificationMeta('cartId');
  @override
  late final GeneratedColumn<String> cartId = GeneratedColumn<String>(
    'cart_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cart_records (id) ON DELETE CASCADE',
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
  @override
  List<GeneratedColumn> get $columns => [ownerUserId, cartId, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cart_active_selection_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<CartActiveSelectionRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('owner_user_id')) {
      context.handle(
        _ownerUserIdMeta,
        ownerUserId.isAcceptableOrUnknown(
          data['owner_user_id']!,
          _ownerUserIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ownerUserIdMeta);
    }
    if (data.containsKey('cart_id')) {
      context.handle(
        _cartIdMeta,
        cartId.isAcceptableOrUnknown(data['cart_id']!, _cartIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cartIdMeta);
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
  Set<GeneratedColumn> get $primaryKey => {ownerUserId};
  @override
  CartActiveSelectionRecord map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CartActiveSelectionRecord(
      ownerUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_user_id'],
      )!,
      cartId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cart_id'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CartActiveSelectionRecordsTable createAlias(String alias) {
    return $CartActiveSelectionRecordsTable(attachedDatabase, alias);
  }
}

class CartActiveSelectionRecord extends DataClass
    implements Insertable<CartActiveSelectionRecord> {
  final String ownerUserId;
  final String cartId;
  final DateTime updatedAt;
  const CartActiveSelectionRecord({
    required this.ownerUserId,
    required this.cartId,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['owner_user_id'] = Variable<String>(ownerUserId);
    map['cart_id'] = Variable<String>(cartId);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CartActiveSelectionRecordsCompanion toCompanion(bool nullToAbsent) {
    return CartActiveSelectionRecordsCompanion(
      ownerUserId: Value(ownerUserId),
      cartId: Value(cartId),
      updatedAt: Value(updatedAt),
    );
  }

  factory CartActiveSelectionRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CartActiveSelectionRecord(
      ownerUserId: serializer.fromJson<String>(json['ownerUserId']),
      cartId: serializer.fromJson<String>(json['cartId']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ownerUserId': serializer.toJson<String>(ownerUserId),
      'cartId': serializer.toJson<String>(cartId),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  CartActiveSelectionRecord copyWith({
    String? ownerUserId,
    String? cartId,
    DateTime? updatedAt,
  }) => CartActiveSelectionRecord(
    ownerUserId: ownerUserId ?? this.ownerUserId,
    cartId: cartId ?? this.cartId,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  CartActiveSelectionRecord copyWithCompanion(
    CartActiveSelectionRecordsCompanion data,
  ) {
    return CartActiveSelectionRecord(
      ownerUserId: data.ownerUserId.present
          ? data.ownerUserId.value
          : this.ownerUserId,
      cartId: data.cartId.present ? data.cartId.value : this.cartId,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CartActiveSelectionRecord(')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('cartId: $cartId, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(ownerUserId, cartId, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CartActiveSelectionRecord &&
          other.ownerUserId == this.ownerUserId &&
          other.cartId == this.cartId &&
          other.updatedAt == this.updatedAt);
}

class CartActiveSelectionRecordsCompanion
    extends UpdateCompanion<CartActiveSelectionRecord> {
  final Value<String> ownerUserId;
  final Value<String> cartId;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const CartActiveSelectionRecordsCompanion({
    this.ownerUserId = const Value.absent(),
    this.cartId = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CartActiveSelectionRecordsCompanion.insert({
    required String ownerUserId,
    required String cartId,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : ownerUserId = Value(ownerUserId),
       cartId = Value(cartId),
       updatedAt = Value(updatedAt);
  static Insertable<CartActiveSelectionRecord> custom({
    Expression<String>? ownerUserId,
    Expression<String>? cartId,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ownerUserId != null) 'owner_user_id': ownerUserId,
      if (cartId != null) 'cart_id': cartId,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CartActiveSelectionRecordsCompanion copyWith({
    Value<String>? ownerUserId,
    Value<String>? cartId,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return CartActiveSelectionRecordsCompanion(
      ownerUserId: ownerUserId ?? this.ownerUserId,
      cartId: cartId ?? this.cartId,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ownerUserId.present) {
      map['owner_user_id'] = Variable<String>(ownerUserId.value);
    }
    if (cartId.present) {
      map['cart_id'] = Variable<String>(cartId.value);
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
    return (StringBuffer('CartActiveSelectionRecordsCompanion(')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('cartId: $cartId, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CartItemRecordsTable extends CartItemRecords
    with TableInfo<$CartItemRecordsTable, CartItemRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CartItemRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cartIdMeta = const VerificationMeta('cartId');
  @override
  late final GeneratedColumn<String> cartId = GeneratedColumn<String>(
    'cart_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cart_records (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('catalog'),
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
  static const VerificationMeta _supplierIdMeta = const VerificationMeta(
    'supplierId',
  );
  @override
  late final GeneratedColumn<String> supplierId = GeneratedColumn<String>(
    'supplier_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _supplierNameMeta = const VerificationMeta(
    'supplierName',
  );
  @override
  late final GeneratedColumn<String> supplierName = GeneratedColumn<String>(
    'supplier_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  @override
  late final GeneratedColumn<double> price = GeneratedColumn<double>(
    'price',
    aliasedName,
    false,
    type: DriftSqlType.double,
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
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _localImagePathMeta = const VerificationMeta(
    'localImagePath',
  );
  @override
  late final GeneratedColumn<String> localImagePath = GeneratedColumn<String>(
    'local_image_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _brandMeta = const VerificationMeta('brand');
  @override
  late final GeneratedColumn<String> brand = GeneratedColumn<String>(
    'brand',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _isAvailableMeta = const VerificationMeta(
    'isAvailable',
  );
  @override
  late final GeneratedColumn<bool> isAvailable = GeneratedColumn<bool>(
    'is_available',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_available" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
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
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _colorsJsonMeta = const VerificationMeta(
    'colorsJson',
  );
  @override
  late final GeneratedColumn<String> colorsJson = GeneratedColumn<String>(
    'colors_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _productQuantityMeta = const VerificationMeta(
    'productQuantity',
  );
  @override
  late final GeneratedColumn<int> productQuantity = GeneratedColumn<int>(
    'product_quantity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _discountMeta = const VerificationMeta(
    'discount',
  );
  @override
  late final GeneratedColumn<double> discount = GeneratedColumn<double>(
    'discount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _ratingMeta = const VerificationMeta('rating');
  @override
  late final GeneratedColumn<double> rating = GeneratedColumn<double>(
    'rating',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
  static const VerificationMeta _syncErrorMeta = const VerificationMeta(
    'syncError',
  );
  @override
  late final GeneratedColumn<String> syncError = GeneratedColumn<String>(
    'sync_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _productCreatedAtMeta = const VerificationMeta(
    'productCreatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> productCreatedAt =
      GeneratedColumn<DateTime>(
        'product_created_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _productUpdatedAtMeta = const VerificationMeta(
    'productUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> productUpdatedAt =
      GeneratedColumn<DateTime>(
        'product_updated_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _cartQuantityMeta = const VerificationMeta(
    'cartQuantity',
  );
  @override
  late final GeneratedColumn<int> cartQuantity = GeneratedColumn<int>(
    'cart_quantity',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    cartId,
    kind,
    productId,
    supplierId,
    supplierName,
    productName,
    price,
    imageUrl,
    localImagePath,
    category,
    brand,
    isAvailable,
    description,
    colorsJson,
    productQuantity,
    discount,
    rating,
    syncStatus,
    syncError,
    productCreatedAt,
    productUpdatedAt,
    cartQuantity,
    sortOrder,
    updatedAt,
    unit,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cart_item_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<CartItemRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('cart_id')) {
      context.handle(
        _cartIdMeta,
        cartId.isAcceptableOrUnknown(data['cart_id']!, _cartIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cartIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    }
    if (data.containsKey('supplier_id')) {
      context.handle(
        _supplierIdMeta,
        supplierId.isAcceptableOrUnknown(data['supplier_id']!, _supplierIdMeta),
      );
    }
    if (data.containsKey('supplier_name')) {
      context.handle(
        _supplierNameMeta,
        supplierName.isAcceptableOrUnknown(
          data['supplier_name']!,
          _supplierNameMeta,
        ),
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
    if (data.containsKey('price')) {
      context.handle(
        _priceMeta,
        price.isAcceptableOrUnknown(data['price']!, _priceMeta),
      );
    } else if (isInserting) {
      context.missing(_priceMeta);
    }
    if (data.containsKey('image_url')) {
      context.handle(
        _imageUrlMeta,
        imageUrl.isAcceptableOrUnknown(data['image_url']!, _imageUrlMeta),
      );
    }
    if (data.containsKey('local_image_path')) {
      context.handle(
        _localImagePathMeta,
        localImagePath.isAcceptableOrUnknown(
          data['local_image_path']!,
          _localImagePathMeta,
        ),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('brand')) {
      context.handle(
        _brandMeta,
        brand.isAcceptableOrUnknown(data['brand']!, _brandMeta),
      );
    }
    if (data.containsKey('is_available')) {
      context.handle(
        _isAvailableMeta,
        isAvailable.isAcceptableOrUnknown(
          data['is_available']!,
          _isAvailableMeta,
        ),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('colors_json')) {
      context.handle(
        _colorsJsonMeta,
        colorsJson.isAcceptableOrUnknown(data['colors_json']!, _colorsJsonMeta),
      );
    }
    if (data.containsKey('product_quantity')) {
      context.handle(
        _productQuantityMeta,
        productQuantity.isAcceptableOrUnknown(
          data['product_quantity']!,
          _productQuantityMeta,
        ),
      );
    }
    if (data.containsKey('discount')) {
      context.handle(
        _discountMeta,
        discount.isAcceptableOrUnknown(data['discount']!, _discountMeta),
      );
    }
    if (data.containsKey('rating')) {
      context.handle(
        _ratingMeta,
        rating.isAcceptableOrUnknown(data['rating']!, _ratingMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    if (data.containsKey('sync_error')) {
      context.handle(
        _syncErrorMeta,
        syncError.isAcceptableOrUnknown(data['sync_error']!, _syncErrorMeta),
      );
    }
    if (data.containsKey('product_created_at')) {
      context.handle(
        _productCreatedAtMeta,
        productCreatedAt.isAcceptableOrUnknown(
          data['product_created_at']!,
          _productCreatedAtMeta,
        ),
      );
    }
    if (data.containsKey('product_updated_at')) {
      context.handle(
        _productUpdatedAtMeta,
        productUpdatedAt.isAcceptableOrUnknown(
          data['product_updated_at']!,
          _productUpdatedAtMeta,
        ),
      );
    }
    if (data.containsKey('cart_quantity')) {
      context.handle(
        _cartQuantityMeta,
        cartQuantity.isAcceptableOrUnknown(
          data['cart_quantity']!,
          _cartQuantityMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_cartQuantityMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CartItemRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CartItemRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      cartId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cart_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      ),
      supplierId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}supplier_id'],
      )!,
      supplierName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}supplier_name'],
      )!,
      productName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_name'],
      )!,
      price: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}price'],
      )!,
      imageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_url'],
      )!,
      localImagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_image_path'],
      ),
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      brand: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}brand'],
      )!,
      isAvailable: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_available'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      colorsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}colors_json'],
      )!,
      productQuantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}product_quantity'],
      )!,
      discount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}discount'],
      )!,
      rating: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rating'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
      syncError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_error'],
      ),
      productCreatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}product_created_at'],
      ),
      productUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}product_updated_at'],
      ),
      cartQuantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cart_quantity'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $CartItemRecordsTable createAlias(String alias) {
    return $CartItemRecordsTable(attachedDatabase, alias);
  }
}

class CartItemRecord extends DataClass implements Insertable<CartItemRecord> {
  final String id;
  final String cartId;
  final String kind;
  final String? productId;
  final String supplierId;
  final String supplierName;
  final String productName;
  final double price;
  final String imageUrl;
  final String? localImagePath;
  final String category;
  final String brand;
  final bool isAvailable;
  final String description;
  final String colorsJson;
  final int productQuantity;
  final double discount;
  final double rating;
  final String syncStatus;
  final String? syncError;
  final DateTime? productCreatedAt;
  final DateTime? productUpdatedAt;
  final int cartQuantity;
  final int sortOrder;
  final DateTime updatedAt;
  final String? unit;
  final String? note;
  const CartItemRecord({
    required this.id,
    required this.cartId,
    required this.kind,
    this.productId,
    required this.supplierId,
    required this.supplierName,
    required this.productName,
    required this.price,
    required this.imageUrl,
    this.localImagePath,
    required this.category,
    required this.brand,
    required this.isAvailable,
    required this.description,
    required this.colorsJson,
    required this.productQuantity,
    required this.discount,
    required this.rating,
    required this.syncStatus,
    this.syncError,
    this.productCreatedAt,
    this.productUpdatedAt,
    required this.cartQuantity,
    required this.sortOrder,
    required this.updatedAt,
    this.unit,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['cart_id'] = Variable<String>(cartId);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || productId != null) {
      map['product_id'] = Variable<String>(productId);
    }
    map['supplier_id'] = Variable<String>(supplierId);
    map['supplier_name'] = Variable<String>(supplierName);
    map['product_name'] = Variable<String>(productName);
    map['price'] = Variable<double>(price);
    map['image_url'] = Variable<String>(imageUrl);
    if (!nullToAbsent || localImagePath != null) {
      map['local_image_path'] = Variable<String>(localImagePath);
    }
    map['category'] = Variable<String>(category);
    map['brand'] = Variable<String>(brand);
    map['is_available'] = Variable<bool>(isAvailable);
    map['description'] = Variable<String>(description);
    map['colors_json'] = Variable<String>(colorsJson);
    map['product_quantity'] = Variable<int>(productQuantity);
    map['discount'] = Variable<double>(discount);
    map['rating'] = Variable<double>(rating);
    map['sync_status'] = Variable<String>(syncStatus);
    if (!nullToAbsent || syncError != null) {
      map['sync_error'] = Variable<String>(syncError);
    }
    if (!nullToAbsent || productCreatedAt != null) {
      map['product_created_at'] = Variable<DateTime>(productCreatedAt);
    }
    if (!nullToAbsent || productUpdatedAt != null) {
      map['product_updated_at'] = Variable<DateTime>(productUpdatedAt);
    }
    map['cart_quantity'] = Variable<int>(cartQuantity);
    map['sort_order'] = Variable<int>(sortOrder);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || unit != null) {
      map['unit'] = Variable<String>(unit);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  CartItemRecordsCompanion toCompanion(bool nullToAbsent) {
    return CartItemRecordsCompanion(
      id: Value(id),
      cartId: Value(cartId),
      kind: Value(kind),
      productId: productId == null && nullToAbsent
          ? const Value.absent()
          : Value(productId),
      supplierId: Value(supplierId),
      supplierName: Value(supplierName),
      productName: Value(productName),
      price: Value(price),
      imageUrl: Value(imageUrl),
      localImagePath: localImagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(localImagePath),
      category: Value(category),
      brand: Value(brand),
      isAvailable: Value(isAvailable),
      description: Value(description),
      colorsJson: Value(colorsJson),
      productQuantity: Value(productQuantity),
      discount: Value(discount),
      rating: Value(rating),
      syncStatus: Value(syncStatus),
      syncError: syncError == null && nullToAbsent
          ? const Value.absent()
          : Value(syncError),
      productCreatedAt: productCreatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(productCreatedAt),
      productUpdatedAt: productUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(productUpdatedAt),
      cartQuantity: Value(cartQuantity),
      sortOrder: Value(sortOrder),
      updatedAt: Value(updatedAt),
      unit: unit == null && nullToAbsent ? const Value.absent() : Value(unit),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory CartItemRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CartItemRecord(
      id: serializer.fromJson<String>(json['id']),
      cartId: serializer.fromJson<String>(json['cartId']),
      kind: serializer.fromJson<String>(json['kind']),
      productId: serializer.fromJson<String?>(json['productId']),
      supplierId: serializer.fromJson<String>(json['supplierId']),
      supplierName: serializer.fromJson<String>(json['supplierName']),
      productName: serializer.fromJson<String>(json['productName']),
      price: serializer.fromJson<double>(json['price']),
      imageUrl: serializer.fromJson<String>(json['imageUrl']),
      localImagePath: serializer.fromJson<String?>(json['localImagePath']),
      category: serializer.fromJson<String>(json['category']),
      brand: serializer.fromJson<String>(json['brand']),
      isAvailable: serializer.fromJson<bool>(json['isAvailable']),
      description: serializer.fromJson<String>(json['description']),
      colorsJson: serializer.fromJson<String>(json['colorsJson']),
      productQuantity: serializer.fromJson<int>(json['productQuantity']),
      discount: serializer.fromJson<double>(json['discount']),
      rating: serializer.fromJson<double>(json['rating']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      syncError: serializer.fromJson<String?>(json['syncError']),
      productCreatedAt: serializer.fromJson<DateTime?>(
        json['productCreatedAt'],
      ),
      productUpdatedAt: serializer.fromJson<DateTime?>(
        json['productUpdatedAt'],
      ),
      cartQuantity: serializer.fromJson<int>(json['cartQuantity']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      unit: serializer.fromJson<String?>(json['unit']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'cartId': serializer.toJson<String>(cartId),
      'kind': serializer.toJson<String>(kind),
      'productId': serializer.toJson<String?>(productId),
      'supplierId': serializer.toJson<String>(supplierId),
      'supplierName': serializer.toJson<String>(supplierName),
      'productName': serializer.toJson<String>(productName),
      'price': serializer.toJson<double>(price),
      'imageUrl': serializer.toJson<String>(imageUrl),
      'localImagePath': serializer.toJson<String?>(localImagePath),
      'category': serializer.toJson<String>(category),
      'brand': serializer.toJson<String>(brand),
      'isAvailable': serializer.toJson<bool>(isAvailable),
      'description': serializer.toJson<String>(description),
      'colorsJson': serializer.toJson<String>(colorsJson),
      'productQuantity': serializer.toJson<int>(productQuantity),
      'discount': serializer.toJson<double>(discount),
      'rating': serializer.toJson<double>(rating),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'syncError': serializer.toJson<String?>(syncError),
      'productCreatedAt': serializer.toJson<DateTime?>(productCreatedAt),
      'productUpdatedAt': serializer.toJson<DateTime?>(productUpdatedAt),
      'cartQuantity': serializer.toJson<int>(cartQuantity),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'unit': serializer.toJson<String?>(unit),
      'note': serializer.toJson<String?>(note),
    };
  }

  CartItemRecord copyWith({
    String? id,
    String? cartId,
    String? kind,
    Value<String?> productId = const Value.absent(),
    String? supplierId,
    String? supplierName,
    String? productName,
    double? price,
    String? imageUrl,
    Value<String?> localImagePath = const Value.absent(),
    String? category,
    String? brand,
    bool? isAvailable,
    String? description,
    String? colorsJson,
    int? productQuantity,
    double? discount,
    double? rating,
    String? syncStatus,
    Value<String?> syncError = const Value.absent(),
    Value<DateTime?> productCreatedAt = const Value.absent(),
    Value<DateTime?> productUpdatedAt = const Value.absent(),
    int? cartQuantity,
    int? sortOrder,
    DateTime? updatedAt,
    Value<String?> unit = const Value.absent(),
    Value<String?> note = const Value.absent(),
  }) => CartItemRecord(
    id: id ?? this.id,
    cartId: cartId ?? this.cartId,
    kind: kind ?? this.kind,
    productId: productId.present ? productId.value : this.productId,
    supplierId: supplierId ?? this.supplierId,
    supplierName: supplierName ?? this.supplierName,
    productName: productName ?? this.productName,
    price: price ?? this.price,
    imageUrl: imageUrl ?? this.imageUrl,
    localImagePath: localImagePath.present
        ? localImagePath.value
        : this.localImagePath,
    category: category ?? this.category,
    brand: brand ?? this.brand,
    isAvailable: isAvailable ?? this.isAvailable,
    description: description ?? this.description,
    colorsJson: colorsJson ?? this.colorsJson,
    productQuantity: productQuantity ?? this.productQuantity,
    discount: discount ?? this.discount,
    rating: rating ?? this.rating,
    syncStatus: syncStatus ?? this.syncStatus,
    syncError: syncError.present ? syncError.value : this.syncError,
    productCreatedAt: productCreatedAt.present
        ? productCreatedAt.value
        : this.productCreatedAt,
    productUpdatedAt: productUpdatedAt.present
        ? productUpdatedAt.value
        : this.productUpdatedAt,
    cartQuantity: cartQuantity ?? this.cartQuantity,
    sortOrder: sortOrder ?? this.sortOrder,
    updatedAt: updatedAt ?? this.updatedAt,
    unit: unit.present ? unit.value : this.unit,
    note: note.present ? note.value : this.note,
  );
  CartItemRecord copyWithCompanion(CartItemRecordsCompanion data) {
    return CartItemRecord(
      id: data.id.present ? data.id.value : this.id,
      cartId: data.cartId.present ? data.cartId.value : this.cartId,
      kind: data.kind.present ? data.kind.value : this.kind,
      productId: data.productId.present ? data.productId.value : this.productId,
      supplierId: data.supplierId.present
          ? data.supplierId.value
          : this.supplierId,
      supplierName: data.supplierName.present
          ? data.supplierName.value
          : this.supplierName,
      productName: data.productName.present
          ? data.productName.value
          : this.productName,
      price: data.price.present ? data.price.value : this.price,
      imageUrl: data.imageUrl.present ? data.imageUrl.value : this.imageUrl,
      localImagePath: data.localImagePath.present
          ? data.localImagePath.value
          : this.localImagePath,
      category: data.category.present ? data.category.value : this.category,
      brand: data.brand.present ? data.brand.value : this.brand,
      isAvailable: data.isAvailable.present
          ? data.isAvailable.value
          : this.isAvailable,
      description: data.description.present
          ? data.description.value
          : this.description,
      colorsJson: data.colorsJson.present
          ? data.colorsJson.value
          : this.colorsJson,
      productQuantity: data.productQuantity.present
          ? data.productQuantity.value
          : this.productQuantity,
      discount: data.discount.present ? data.discount.value : this.discount,
      rating: data.rating.present ? data.rating.value : this.rating,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      syncError: data.syncError.present ? data.syncError.value : this.syncError,
      productCreatedAt: data.productCreatedAt.present
          ? data.productCreatedAt.value
          : this.productCreatedAt,
      productUpdatedAt: data.productUpdatedAt.present
          ? data.productUpdatedAt.value
          : this.productUpdatedAt,
      cartQuantity: data.cartQuantity.present
          ? data.cartQuantity.value
          : this.cartQuantity,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      unit: data.unit.present ? data.unit.value : this.unit,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CartItemRecord(')
          ..write('id: $id, ')
          ..write('cartId: $cartId, ')
          ..write('kind: $kind, ')
          ..write('productId: $productId, ')
          ..write('supplierId: $supplierId, ')
          ..write('supplierName: $supplierName, ')
          ..write('productName: $productName, ')
          ..write('price: $price, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('localImagePath: $localImagePath, ')
          ..write('category: $category, ')
          ..write('brand: $brand, ')
          ..write('isAvailable: $isAvailable, ')
          ..write('description: $description, ')
          ..write('colorsJson: $colorsJson, ')
          ..write('productQuantity: $productQuantity, ')
          ..write('discount: $discount, ')
          ..write('rating: $rating, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('syncError: $syncError, ')
          ..write('productCreatedAt: $productCreatedAt, ')
          ..write('productUpdatedAt: $productUpdatedAt, ')
          ..write('cartQuantity: $cartQuantity, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('unit: $unit, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    cartId,
    kind,
    productId,
    supplierId,
    supplierName,
    productName,
    price,
    imageUrl,
    localImagePath,
    category,
    brand,
    isAvailable,
    description,
    colorsJson,
    productQuantity,
    discount,
    rating,
    syncStatus,
    syncError,
    productCreatedAt,
    productUpdatedAt,
    cartQuantity,
    sortOrder,
    updatedAt,
    unit,
    note,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CartItemRecord &&
          other.id == this.id &&
          other.cartId == this.cartId &&
          other.kind == this.kind &&
          other.productId == this.productId &&
          other.supplierId == this.supplierId &&
          other.supplierName == this.supplierName &&
          other.productName == this.productName &&
          other.price == this.price &&
          other.imageUrl == this.imageUrl &&
          other.localImagePath == this.localImagePath &&
          other.category == this.category &&
          other.brand == this.brand &&
          other.isAvailable == this.isAvailable &&
          other.description == this.description &&
          other.colorsJson == this.colorsJson &&
          other.productQuantity == this.productQuantity &&
          other.discount == this.discount &&
          other.rating == this.rating &&
          other.syncStatus == this.syncStatus &&
          other.syncError == this.syncError &&
          other.productCreatedAt == this.productCreatedAt &&
          other.productUpdatedAt == this.productUpdatedAt &&
          other.cartQuantity == this.cartQuantity &&
          other.sortOrder == this.sortOrder &&
          other.updatedAt == this.updatedAt &&
          other.unit == this.unit &&
          other.note == this.note);
}

class CartItemRecordsCompanion extends UpdateCompanion<CartItemRecord> {
  final Value<String> id;
  final Value<String> cartId;
  final Value<String> kind;
  final Value<String?> productId;
  final Value<String> supplierId;
  final Value<String> supplierName;
  final Value<String> productName;
  final Value<double> price;
  final Value<String> imageUrl;
  final Value<String?> localImagePath;
  final Value<String> category;
  final Value<String> brand;
  final Value<bool> isAvailable;
  final Value<String> description;
  final Value<String> colorsJson;
  final Value<int> productQuantity;
  final Value<double> discount;
  final Value<double> rating;
  final Value<String> syncStatus;
  final Value<String?> syncError;
  final Value<DateTime?> productCreatedAt;
  final Value<DateTime?> productUpdatedAt;
  final Value<int> cartQuantity;
  final Value<int> sortOrder;
  final Value<DateTime> updatedAt;
  final Value<String?> unit;
  final Value<String?> note;
  final Value<int> rowid;
  const CartItemRecordsCompanion({
    this.id = const Value.absent(),
    this.cartId = const Value.absent(),
    this.kind = const Value.absent(),
    this.productId = const Value.absent(),
    this.supplierId = const Value.absent(),
    this.supplierName = const Value.absent(),
    this.productName = const Value.absent(),
    this.price = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.localImagePath = const Value.absent(),
    this.category = const Value.absent(),
    this.brand = const Value.absent(),
    this.isAvailable = const Value.absent(),
    this.description = const Value.absent(),
    this.colorsJson = const Value.absent(),
    this.productQuantity = const Value.absent(),
    this.discount = const Value.absent(),
    this.rating = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.syncError = const Value.absent(),
    this.productCreatedAt = const Value.absent(),
    this.productUpdatedAt = const Value.absent(),
    this.cartQuantity = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.unit = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CartItemRecordsCompanion.insert({
    required String id,
    required String cartId,
    this.kind = const Value.absent(),
    this.productId = const Value.absent(),
    this.supplierId = const Value.absent(),
    this.supplierName = const Value.absent(),
    required String productName,
    required double price,
    this.imageUrl = const Value.absent(),
    this.localImagePath = const Value.absent(),
    this.category = const Value.absent(),
    this.brand = const Value.absent(),
    this.isAvailable = const Value.absent(),
    this.description = const Value.absent(),
    this.colorsJson = const Value.absent(),
    this.productQuantity = const Value.absent(),
    this.discount = const Value.absent(),
    this.rating = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.syncError = const Value.absent(),
    this.productCreatedAt = const Value.absent(),
    this.productUpdatedAt = const Value.absent(),
    required int cartQuantity,
    required int sortOrder,
    required DateTime updatedAt,
    this.unit = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       cartId = Value(cartId),
       productName = Value(productName),
       price = Value(price),
       cartQuantity = Value(cartQuantity),
       sortOrder = Value(sortOrder),
       updatedAt = Value(updatedAt);
  static Insertable<CartItemRecord> custom({
    Expression<String>? id,
    Expression<String>? cartId,
    Expression<String>? kind,
    Expression<String>? productId,
    Expression<String>? supplierId,
    Expression<String>? supplierName,
    Expression<String>? productName,
    Expression<double>? price,
    Expression<String>? imageUrl,
    Expression<String>? localImagePath,
    Expression<String>? category,
    Expression<String>? brand,
    Expression<bool>? isAvailable,
    Expression<String>? description,
    Expression<String>? colorsJson,
    Expression<int>? productQuantity,
    Expression<double>? discount,
    Expression<double>? rating,
    Expression<String>? syncStatus,
    Expression<String>? syncError,
    Expression<DateTime>? productCreatedAt,
    Expression<DateTime>? productUpdatedAt,
    Expression<int>? cartQuantity,
    Expression<int>? sortOrder,
    Expression<DateTime>? updatedAt,
    Expression<String>? unit,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (cartId != null) 'cart_id': cartId,
      if (kind != null) 'kind': kind,
      if (productId != null) 'product_id': productId,
      if (supplierId != null) 'supplier_id': supplierId,
      if (supplierName != null) 'supplier_name': supplierName,
      if (productName != null) 'product_name': productName,
      if (price != null) 'price': price,
      if (imageUrl != null) 'image_url': imageUrl,
      if (localImagePath != null) 'local_image_path': localImagePath,
      if (category != null) 'category': category,
      if (brand != null) 'brand': brand,
      if (isAvailable != null) 'is_available': isAvailable,
      if (description != null) 'description': description,
      if (colorsJson != null) 'colors_json': colorsJson,
      if (productQuantity != null) 'product_quantity': productQuantity,
      if (discount != null) 'discount': discount,
      if (rating != null) 'rating': rating,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (syncError != null) 'sync_error': syncError,
      if (productCreatedAt != null) 'product_created_at': productCreatedAt,
      if (productUpdatedAt != null) 'product_updated_at': productUpdatedAt,
      if (cartQuantity != null) 'cart_quantity': cartQuantity,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (unit != null) 'unit': unit,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CartItemRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? cartId,
    Value<String>? kind,
    Value<String?>? productId,
    Value<String>? supplierId,
    Value<String>? supplierName,
    Value<String>? productName,
    Value<double>? price,
    Value<String>? imageUrl,
    Value<String?>? localImagePath,
    Value<String>? category,
    Value<String>? brand,
    Value<bool>? isAvailable,
    Value<String>? description,
    Value<String>? colorsJson,
    Value<int>? productQuantity,
    Value<double>? discount,
    Value<double>? rating,
    Value<String>? syncStatus,
    Value<String?>? syncError,
    Value<DateTime?>? productCreatedAt,
    Value<DateTime?>? productUpdatedAt,
    Value<int>? cartQuantity,
    Value<int>? sortOrder,
    Value<DateTime>? updatedAt,
    Value<String?>? unit,
    Value<String?>? note,
    Value<int>? rowid,
  }) {
    return CartItemRecordsCompanion(
      id: id ?? this.id,
      cartId: cartId ?? this.cartId,
      kind: kind ?? this.kind,
      productId: productId ?? this.productId,
      supplierId: supplierId ?? this.supplierId,
      supplierName: supplierName ?? this.supplierName,
      productName: productName ?? this.productName,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      localImagePath: localImagePath ?? this.localImagePath,
      category: category ?? this.category,
      brand: brand ?? this.brand,
      isAvailable: isAvailable ?? this.isAvailable,
      description: description ?? this.description,
      colorsJson: colorsJson ?? this.colorsJson,
      productQuantity: productQuantity ?? this.productQuantity,
      discount: discount ?? this.discount,
      rating: rating ?? this.rating,
      syncStatus: syncStatus ?? this.syncStatus,
      syncError: syncError ?? this.syncError,
      productCreatedAt: productCreatedAt ?? this.productCreatedAt,
      productUpdatedAt: productUpdatedAt ?? this.productUpdatedAt,
      cartQuantity: cartQuantity ?? this.cartQuantity,
      sortOrder: sortOrder ?? this.sortOrder,
      updatedAt: updatedAt ?? this.updatedAt,
      unit: unit ?? this.unit,
      note: note ?? this.note,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (cartId.present) {
      map['cart_id'] = Variable<String>(cartId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (supplierId.present) {
      map['supplier_id'] = Variable<String>(supplierId.value);
    }
    if (supplierName.present) {
      map['supplier_name'] = Variable<String>(supplierName.value);
    }
    if (productName.present) {
      map['product_name'] = Variable<String>(productName.value);
    }
    if (price.present) {
      map['price'] = Variable<double>(price.value);
    }
    if (imageUrl.present) {
      map['image_url'] = Variable<String>(imageUrl.value);
    }
    if (localImagePath.present) {
      map['local_image_path'] = Variable<String>(localImagePath.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (brand.present) {
      map['brand'] = Variable<String>(brand.value);
    }
    if (isAvailable.present) {
      map['is_available'] = Variable<bool>(isAvailable.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (colorsJson.present) {
      map['colors_json'] = Variable<String>(colorsJson.value);
    }
    if (productQuantity.present) {
      map['product_quantity'] = Variable<int>(productQuantity.value);
    }
    if (discount.present) {
      map['discount'] = Variable<double>(discount.value);
    }
    if (rating.present) {
      map['rating'] = Variable<double>(rating.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (syncError.present) {
      map['sync_error'] = Variable<String>(syncError.value);
    }
    if (productCreatedAt.present) {
      map['product_created_at'] = Variable<DateTime>(productCreatedAt.value);
    }
    if (productUpdatedAt.present) {
      map['product_updated_at'] = Variable<DateTime>(productUpdatedAt.value);
    }
    if (cartQuantity.present) {
      map['cart_quantity'] = Variable<int>(cartQuantity.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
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
    return (StringBuffer('CartItemRecordsCompanion(')
          ..write('id: $id, ')
          ..write('cartId: $cartId, ')
          ..write('kind: $kind, ')
          ..write('productId: $productId, ')
          ..write('supplierId: $supplierId, ')
          ..write('supplierName: $supplierName, ')
          ..write('productName: $productName, ')
          ..write('price: $price, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('localImagePath: $localImagePath, ')
          ..write('category: $category, ')
          ..write('brand: $brand, ')
          ..write('isAvailable: $isAvailable, ')
          ..write('description: $description, ')
          ..write('colorsJson: $colorsJson, ')
          ..write('productQuantity: $productQuantity, ')
          ..write('discount: $discount, ')
          ..write('rating: $rating, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('syncError: $syncError, ')
          ..write('productCreatedAt: $productCreatedAt, ')
          ..write('productUpdatedAt: $productUpdatedAt, ')
          ..write('cartQuantity: $cartQuantity, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('unit: $unit, ')
          ..write('note: $note, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NotificationRecordsTable extends NotificationRecords
    with TableInfo<$NotificationRecordsTable, NotificationRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotificationRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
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
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _dataJsonMeta = const VerificationMeta(
    'dataJson',
  );
  @override
  late final GeneratedColumn<String> dataJson = GeneratedColumn<String>(
    'data_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _isReadMeta = const VerificationMeta('isRead');
  @override
  late final GeneratedColumn<bool> isRead = GeneratedColumn<bool>(
    'is_read',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_read" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _readAtMeta = const VerificationMeta('readAt');
  @override
  late final GeneratedColumn<DateTime> readAt = GeneratedColumn<DateTime>(
    'read_at',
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
  @override
  List<GeneratedColumn> get $columns => [
    userId,
    id,
    type,
    title,
    body,
    dataJson,
    isRead,
    readAt,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notification_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<NotificationRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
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
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('data_json')) {
      context.handle(
        _dataJsonMeta,
        dataJson.isAcceptableOrUnknown(data['data_json']!, _dataJsonMeta),
      );
    }
    if (data.containsKey('is_read')) {
      context.handle(
        _isReadMeta,
        isRead.isAcceptableOrUnknown(data['is_read']!, _isReadMeta),
      );
    }
    if (data.containsKey('read_at')) {
      context.handle(
        _readAtMeta,
        readAt.isAcceptableOrUnknown(data['read_at']!, _readAtMeta),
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
  Set<GeneratedColumn> get $primaryKey => {userId, id};
  @override
  NotificationRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NotificationRecord(
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      dataJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}data_json'],
      )!,
      isRead: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_read'],
      )!,
      readAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}read_at'],
      ),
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
  $NotificationRecordsTable createAlias(String alias) {
    return $NotificationRecordsTable(attachedDatabase, alias);
  }
}

class NotificationRecord extends DataClass
    implements Insertable<NotificationRecord> {
  final String userId;
  final String id;
  final String type;
  final String title;
  final String body;
  final String dataJson;
  final bool isRead;
  final DateTime? readAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  const NotificationRecord({
    required this.userId,
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.dataJson,
    required this.isRead,
    this.readAt,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    map['id'] = Variable<String>(id);
    map['type'] = Variable<String>(type);
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    map['data_json'] = Variable<String>(dataJson);
    map['is_read'] = Variable<bool>(isRead);
    if (!nullToAbsent || readAt != null) {
      map['read_at'] = Variable<DateTime>(readAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  NotificationRecordsCompanion toCompanion(bool nullToAbsent) {
    return NotificationRecordsCompanion(
      userId: Value(userId),
      id: Value(id),
      type: Value(type),
      title: Value(title),
      body: Value(body),
      dataJson: Value(dataJson),
      isRead: Value(isRead),
      readAt: readAt == null && nullToAbsent
          ? const Value.absent()
          : Value(readAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory NotificationRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NotificationRecord(
      userId: serializer.fromJson<String>(json['userId']),
      id: serializer.fromJson<String>(json['id']),
      type: serializer.fromJson<String>(json['type']),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      dataJson: serializer.fromJson<String>(json['dataJson']),
      isRead: serializer.fromJson<bool>(json['isRead']),
      readAt: serializer.fromJson<DateTime?>(json['readAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'id': serializer.toJson<String>(id),
      'type': serializer.toJson<String>(type),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
      'dataJson': serializer.toJson<String>(dataJson),
      'isRead': serializer.toJson<bool>(isRead),
      'readAt': serializer.toJson<DateTime?>(readAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  NotificationRecord copyWith({
    String? userId,
    String? id,
    String? type,
    String? title,
    String? body,
    String? dataJson,
    bool? isRead,
    Value<DateTime?> readAt = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => NotificationRecord(
    userId: userId ?? this.userId,
    id: id ?? this.id,
    type: type ?? this.type,
    title: title ?? this.title,
    body: body ?? this.body,
    dataJson: dataJson ?? this.dataJson,
    isRead: isRead ?? this.isRead,
    readAt: readAt.present ? readAt.value : this.readAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  NotificationRecord copyWithCompanion(NotificationRecordsCompanion data) {
    return NotificationRecord(
      userId: data.userId.present ? data.userId.value : this.userId,
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      dataJson: data.dataJson.present ? data.dataJson.value : this.dataJson,
      isRead: data.isRead.present ? data.isRead.value : this.isRead,
      readAt: data.readAt.present ? data.readAt.value : this.readAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NotificationRecord(')
          ..write('userId: $userId, ')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('dataJson: $dataJson, ')
          ..write('isRead: $isRead, ')
          ..write('readAt: $readAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    userId,
    id,
    type,
    title,
    body,
    dataJson,
    isRead,
    readAt,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NotificationRecord &&
          other.userId == this.userId &&
          other.id == this.id &&
          other.type == this.type &&
          other.title == this.title &&
          other.body == this.body &&
          other.dataJson == this.dataJson &&
          other.isRead == this.isRead &&
          other.readAt == this.readAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class NotificationRecordsCompanion extends UpdateCompanion<NotificationRecord> {
  final Value<String> userId;
  final Value<String> id;
  final Value<String> type;
  final Value<String> title;
  final Value<String> body;
  final Value<String> dataJson;
  final Value<bool> isRead;
  final Value<DateTime?> readAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const NotificationRecordsCompanion({
    this.userId = const Value.absent(),
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.dataJson = const Value.absent(),
    this.isRead = const Value.absent(),
    this.readAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NotificationRecordsCompanion.insert({
    required String userId,
    required String id,
    required String type,
    required String title,
    required String body,
    this.dataJson = const Value.absent(),
    this.isRead = const Value.absent(),
    this.readAt = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : userId = Value(userId),
       id = Value(id),
       type = Value(type),
       title = Value(title),
       body = Value(body),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<NotificationRecord> custom({
    Expression<String>? userId,
    Expression<String>? id,
    Expression<String>? type,
    Expression<String>? title,
    Expression<String>? body,
    Expression<String>? dataJson,
    Expression<bool>? isRead,
    Expression<DateTime>? readAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (dataJson != null) 'data_json': dataJson,
      if (isRead != null) 'is_read': isRead,
      if (readAt != null) 'read_at': readAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NotificationRecordsCompanion copyWith({
    Value<String>? userId,
    Value<String>? id,
    Value<String>? type,
    Value<String>? title,
    Value<String>? body,
    Value<String>? dataJson,
    Value<bool>? isRead,
    Value<DateTime?>? readAt,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return NotificationRecordsCompanion(
      userId: userId ?? this.userId,
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      body: body ?? this.body,
      dataJson: dataJson ?? this.dataJson,
      isRead: isRead ?? this.isRead,
      readAt: readAt ?? this.readAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (dataJson.present) {
      map['data_json'] = Variable<String>(dataJson.value);
    }
    if (isRead.present) {
      map['is_read'] = Variable<bool>(isRead.value);
    }
    if (readAt.present) {
      map['read_at'] = Variable<DateTime>(readAt.value);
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
    return (StringBuffer('NotificationRecordsCompanion(')
          ..write('userId: $userId, ')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('dataJson: $dataJson, ')
          ..write('isRead: $isRead, ')
          ..write('readAt: $readAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncOperationsTable extends SyncOperations
    with TableInfo<$SyncOperationsTable, SyncOperation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncOperationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerUserIdMeta = const VerificationMeta(
    'ownerUserId',
  );
  @override
  late final GeneratedColumn<String> ownerUserId = GeneratedColumn<String>(
    'owner_user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(SyncOperationStatuses.pending),
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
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
  static const VerificationMeta _nextAttemptAtMeta = const VerificationMeta(
    'nextAttemptAt',
  );
  @override
  late final GeneratedColumn<DateTime> nextAttemptAt =
      GeneratedColumn<DateTime>(
        'next_attempt_at',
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerUserId,
    entityType,
    entityId,
    operation,
    payloadJson,
    status,
    attempts,
    lastError,
    nextAttemptAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_operations';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncOperation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_user_id')) {
      context.handle(
        _ownerUserIdMeta,
        ownerUserId.isAcceptableOrUnknown(
          data['owner_user_id']!,
          _ownerUserIdMeta,
        ),
      );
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
    if (data.containsKey('operation')) {
      context.handle(
        _operationMeta,
        operation.isAcceptableOrUnknown(data['operation']!, _operationMeta),
      );
    } else if (isInserting) {
      context.missing(_operationMeta);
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
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('next_attempt_at')) {
      context.handle(
        _nextAttemptAtMeta,
        nextAttemptAt.isAcceptableOrUnknown(
          data['next_attempt_at']!,
          _nextAttemptAtMeta,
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
  SyncOperation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncOperation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_user_id'],
      ),
      entityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_type'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      operation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      nextAttemptAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_attempt_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $SyncOperationsTable createAlias(String alias) {
    return $SyncOperationsTable(attachedDatabase, alias);
  }
}

class SyncOperation extends DataClass implements Insertable<SyncOperation> {
  final String id;

  /// Null is reserved for legacy records with unknown ownership.
  final String? ownerUserId;
  final String entityType;
  final String entityId;
  final String operation;
  final String payloadJson;

  /// يحدد هل العملية تنتظر أول محاولة، تحتاج Retry، أو توقفت نهائيًا.
  ///
  /// permanentFailure لا يعني حذف البيانات؛ بل يمنع إعادة المحاولة التلقائية
  /// مع الاحتفاظ بالـpayload والخطأ للتحليل أو المعالجة اليدوية لاحقًا.
  final String status;
  final int attempts;
  final String? lastError;
  final DateTime? nextAttemptAt;
  final DateTime createdAt;
  const SyncOperation({
    required this.id,
    this.ownerUserId,
    required this.entityType,
    required this.entityId,
    required this.operation,
    required this.payloadJson,
    required this.status,
    required this.attempts,
    this.lastError,
    this.nextAttemptAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || ownerUserId != null) {
      map['owner_user_id'] = Variable<String>(ownerUserId);
    }
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['operation'] = Variable<String>(operation);
    map['payload_json'] = Variable<String>(payloadJson);
    map['status'] = Variable<String>(status);
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    if (!nullToAbsent || nextAttemptAt != null) {
      map['next_attempt_at'] = Variable<DateTime>(nextAttemptAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SyncOperationsCompanion toCompanion(bool nullToAbsent) {
    return SyncOperationsCompanion(
      id: Value(id),
      ownerUserId: ownerUserId == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerUserId),
      entityType: Value(entityType),
      entityId: Value(entityId),
      operation: Value(operation),
      payloadJson: Value(payloadJson),
      status: Value(status),
      attempts: Value(attempts),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      nextAttemptAt: nextAttemptAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextAttemptAt),
      createdAt: Value(createdAt),
    );
  }

  factory SyncOperation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncOperation(
      id: serializer.fromJson<String>(json['id']),
      ownerUserId: serializer.fromJson<String?>(json['ownerUserId']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      operation: serializer.fromJson<String>(json['operation']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      status: serializer.fromJson<String>(json['status']),
      attempts: serializer.fromJson<int>(json['attempts']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      nextAttemptAt: serializer.fromJson<DateTime?>(json['nextAttemptAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'ownerUserId': serializer.toJson<String?>(ownerUserId),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'operation': serializer.toJson<String>(operation),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'status': serializer.toJson<String>(status),
      'attempts': serializer.toJson<int>(attempts),
      'lastError': serializer.toJson<String?>(lastError),
      'nextAttemptAt': serializer.toJson<DateTime?>(nextAttemptAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  SyncOperation copyWith({
    String? id,
    Value<String?> ownerUserId = const Value.absent(),
    String? entityType,
    String? entityId,
    String? operation,
    String? payloadJson,
    String? status,
    int? attempts,
    Value<String?> lastError = const Value.absent(),
    Value<DateTime?> nextAttemptAt = const Value.absent(),
    DateTime? createdAt,
  }) => SyncOperation(
    id: id ?? this.id,
    ownerUserId: ownerUserId.present ? ownerUserId.value : this.ownerUserId,
    entityType: entityType ?? this.entityType,
    entityId: entityId ?? this.entityId,
    operation: operation ?? this.operation,
    payloadJson: payloadJson ?? this.payloadJson,
    status: status ?? this.status,
    attempts: attempts ?? this.attempts,
    lastError: lastError.present ? lastError.value : this.lastError,
    nextAttemptAt: nextAttemptAt.present
        ? nextAttemptAt.value
        : this.nextAttemptAt,
    createdAt: createdAt ?? this.createdAt,
  );
  SyncOperation copyWithCompanion(SyncOperationsCompanion data) {
    return SyncOperation(
      id: data.id.present ? data.id.value : this.id,
      ownerUserId: data.ownerUserId.present
          ? data.ownerUserId.value
          : this.ownerUserId,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      operation: data.operation.present ? data.operation.value : this.operation,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      status: data.status.present ? data.status.value : this.status,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      nextAttemptAt: data.nextAttemptAt.present
          ? data.nextAttemptAt.value
          : this.nextAttemptAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncOperation(')
          ..write('id: $id, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('operation: $operation, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('status: $status, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ownerUserId,
    entityType,
    entityId,
    operation,
    payloadJson,
    status,
    attempts,
    lastError,
    nextAttemptAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncOperation &&
          other.id == this.id &&
          other.ownerUserId == this.ownerUserId &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.operation == this.operation &&
          other.payloadJson == this.payloadJson &&
          other.status == this.status &&
          other.attempts == this.attempts &&
          other.lastError == this.lastError &&
          other.nextAttemptAt == this.nextAttemptAt &&
          other.createdAt == this.createdAt);
}

class SyncOperationsCompanion extends UpdateCompanion<SyncOperation> {
  final Value<String> id;
  final Value<String?> ownerUserId;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<String> operation;
  final Value<String> payloadJson;
  final Value<String> status;
  final Value<int> attempts;
  final Value<String?> lastError;
  final Value<DateTime?> nextAttemptAt;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const SyncOperationsCompanion({
    this.id = const Value.absent(),
    this.ownerUserId = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.operation = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.status = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncOperationsCompanion.insert({
    required String id,
    this.ownerUserId = const Value.absent(),
    required String entityType,
    required String entityId,
    required String operation,
    required String payloadJson,
    this.status = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       entityType = Value(entityType),
       entityId = Value(entityId),
       operation = Value(operation),
       payloadJson = Value(payloadJson),
       createdAt = Value(createdAt);
  static Insertable<SyncOperation> custom({
    Expression<String>? id,
    Expression<String>? ownerUserId,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? operation,
    Expression<String>? payloadJson,
    Expression<String>? status,
    Expression<int>? attempts,
    Expression<String>? lastError,
    Expression<DateTime>? nextAttemptAt,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerUserId != null) 'owner_user_id': ownerUserId,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (operation != null) 'operation': operation,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (status != null) 'status': status,
      if (attempts != null) 'attempts': attempts,
      if (lastError != null) 'last_error': lastError,
      if (nextAttemptAt != null) 'next_attempt_at': nextAttemptAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncOperationsCompanion copyWith({
    Value<String>? id,
    Value<String?>? ownerUserId,
    Value<String>? entityType,
    Value<String>? entityId,
    Value<String>? operation,
    Value<String>? payloadJson,
    Value<String>? status,
    Value<int>? attempts,
    Value<String?>? lastError,
    Value<DateTime?>? nextAttemptAt,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return SyncOperationsCompanion(
      id: id ?? this.id,
      ownerUserId: ownerUserId ?? this.ownerUserId,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      operation: operation ?? this.operation,
      payloadJson: payloadJson ?? this.payloadJson,
      status: status ?? this.status,
      attempts: attempts ?? this.attempts,
      lastError: lastError ?? this.lastError,
      nextAttemptAt: nextAttemptAt ?? this.nextAttemptAt,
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
    if (ownerUserId.present) {
      map['owner_user_id'] = Variable<String>(ownerUserId.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (operation.present) {
      map['operation'] = Variable<String>(operation.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (nextAttemptAt.present) {
      map['next_attempt_at'] = Variable<DateTime>(nextAttemptAt.value);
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
    return (StringBuffer('SyncOperationsCompanion(')
          ..write('id: $id, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('operation: $operation, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('status: $status, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EmployeeWorkScheduleRecordsTable extends EmployeeWorkScheduleRecords
    with
        TableInfo<
          $EmployeeWorkScheduleRecordsTable,
          EmployeeWorkScheduleRecord
        > {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EmployeeWorkScheduleRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerUserIdMeta = const VerificationMeta(
    'ownerUserId',
  );
  @override
  late final GeneratedColumn<String> ownerUserId = GeneratedColumn<String>(
    'owner_user_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _businessMembershipIdMeta =
      const VerificationMeta('businessMembershipId');
  @override
  late final GeneratedColumn<String> businessMembershipId =
      GeneratedColumn<String>(
        'business_membership_id',
        aliasedName,
        false,
        additionalChecks: GeneratedColumn.checkTextLength(
          minTextLength: 1,
          maxTextLength: 36,
        ),
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _businessLocationIdMeta =
      const VerificationMeta('businessLocationId');
  @override
  late final GeneratedColumn<String> businessLocationId =
      GeneratedColumn<String>(
        'business_location_id',
        aliasedName,
        false,
        additionalChecks: GeneratedColumn.checkTextLength(
          minTextLength: 1,
          maxTextLength: 36,
        ),
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _dayOfWeekMeta = const VerificationMeta(
    'dayOfWeek',
  );
  @override
  late final GeneratedColumn<int> dayOfWeek = GeneratedColumn<int>(
    'day_of_week',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isRestDayMeta = const VerificationMeta(
    'isRestDay',
  );
  @override
  late final GeneratedColumn<bool> isRestDay = GeneratedColumn<bool>(
    'is_rest_day',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_rest_day" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _startsAtMeta = const VerificationMeta(
    'startsAt',
  );
  @override
  late final GeneratedColumn<String> startsAt = GeneratedColumn<String>(
    'starts_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endsAtMeta = const VerificationMeta('endsAt');
  @override
  late final GeneratedColumn<String> endsAt = GeneratedColumn<String>(
    'ends_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endDayOffsetMeta = const VerificationMeta(
    'endDayOffset',
  );
  @override
  late final GeneratedColumn<int> endDayOffset = GeneratedColumn<int>(
    'end_day_offset',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _effectiveFromMeta = const VerificationMeta(
    'effectiveFrom',
  );
  @override
  late final GeneratedColumn<String> effectiveFrom = GeneratedColumn<String>(
    'effective_from',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 10,
      maxTextLength: 10,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _effectiveToMeta = const VerificationMeta(
    'effectiveTo',
  );
  @override
  late final GeneratedColumn<String> effectiveTo = GeneratedColumn<String>(
    'effective_to',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    ownerUserId,
    businessMembershipId,
    businessLocationId,
    dayOfWeek,
    isRestDay,
    startsAt,
    endsAt,
    endDayOffset,
    effectiveFrom,
    effectiveTo,
    version,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'employee_work_schedule_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<EmployeeWorkScheduleRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_user_id')) {
      context.handle(
        _ownerUserIdMeta,
        ownerUserId.isAcceptableOrUnknown(
          data['owner_user_id']!,
          _ownerUserIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ownerUserIdMeta);
    }
    if (data.containsKey('business_membership_id')) {
      context.handle(
        _businessMembershipIdMeta,
        businessMembershipId.isAcceptableOrUnknown(
          data['business_membership_id']!,
          _businessMembershipIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_businessMembershipIdMeta);
    }
    if (data.containsKey('business_location_id')) {
      context.handle(
        _businessLocationIdMeta,
        businessLocationId.isAcceptableOrUnknown(
          data['business_location_id']!,
          _businessLocationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_businessLocationIdMeta);
    }
    if (data.containsKey('day_of_week')) {
      context.handle(
        _dayOfWeekMeta,
        dayOfWeek.isAcceptableOrUnknown(data['day_of_week']!, _dayOfWeekMeta),
      );
    } else if (isInserting) {
      context.missing(_dayOfWeekMeta);
    }
    if (data.containsKey('is_rest_day')) {
      context.handle(
        _isRestDayMeta,
        isRestDay.isAcceptableOrUnknown(data['is_rest_day']!, _isRestDayMeta),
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
    if (data.containsKey('end_day_offset')) {
      context.handle(
        _endDayOffsetMeta,
        endDayOffset.isAcceptableOrUnknown(
          data['end_day_offset']!,
          _endDayOffsetMeta,
        ),
      );
    }
    if (data.containsKey('effective_from')) {
      context.handle(
        _effectiveFromMeta,
        effectiveFrom.isAcceptableOrUnknown(
          data['effective_from']!,
          _effectiveFromMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_effectiveFromMeta);
    }
    if (data.containsKey('effective_to')) {
      context.handle(
        _effectiveToMeta,
        effectiveTo.isAcceptableOrUnknown(
          data['effective_to']!,
          _effectiveToMeta,
        ),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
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
  EmployeeWorkScheduleRecord map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EmployeeWorkScheduleRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_user_id'],
      )!,
      businessMembershipId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}business_membership_id'],
      )!,
      businessLocationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}business_location_id'],
      )!,
      dayOfWeek: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day_of_week'],
      )!,
      isRestDay: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_rest_day'],
      )!,
      startsAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}starts_at'],
      ),
      endsAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ends_at'],
      ),
      endDayOffset: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_day_offset'],
      )!,
      effectiveFrom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}effective_from'],
      )!,
      effectiveTo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}effective_to'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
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
  $EmployeeWorkScheduleRecordsTable createAlias(String alias) {
    return $EmployeeWorkScheduleRecordsTable(attachedDatabase, alias);
  }
}

class EmployeeWorkScheduleRecord extends DataClass
    implements Insertable<EmployeeWorkScheduleRecord> {
  final String id;

  /// Local account scope. Never inferred from a membership row.
  final String ownerUserId;
  final String businessMembershipId;
  final String businessLocationId;

  /// ISO weekday: 1 = Monday ... 7 = Sunday (matches Laravel).
  final int dayOfWeek;
  final bool isRestDay;

  /// Local wall-clock time in HH:mm:ss format.
  final String? startsAt;
  final String? endsAt;

  /// 0 = ends on the same day; 1 = ends on the following day.
  final int endDayOffset;
  final String effectiveFrom;
  final String? effectiveTo;
  final int version;
  final DateTime createdAt;
  final DateTime updatedAt;
  const EmployeeWorkScheduleRecord({
    required this.id,
    required this.ownerUserId,
    required this.businessMembershipId,
    required this.businessLocationId,
    required this.dayOfWeek,
    required this.isRestDay,
    this.startsAt,
    this.endsAt,
    required this.endDayOffset,
    required this.effectiveFrom,
    this.effectiveTo,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner_user_id'] = Variable<String>(ownerUserId);
    map['business_membership_id'] = Variable<String>(businessMembershipId);
    map['business_location_id'] = Variable<String>(businessLocationId);
    map['day_of_week'] = Variable<int>(dayOfWeek);
    map['is_rest_day'] = Variable<bool>(isRestDay);
    if (!nullToAbsent || startsAt != null) {
      map['starts_at'] = Variable<String>(startsAt);
    }
    if (!nullToAbsent || endsAt != null) {
      map['ends_at'] = Variable<String>(endsAt);
    }
    map['end_day_offset'] = Variable<int>(endDayOffset);
    map['effective_from'] = Variable<String>(effectiveFrom);
    if (!nullToAbsent || effectiveTo != null) {
      map['effective_to'] = Variable<String>(effectiveTo);
    }
    map['version'] = Variable<int>(version);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  EmployeeWorkScheduleRecordsCompanion toCompanion(bool nullToAbsent) {
    return EmployeeWorkScheduleRecordsCompanion(
      id: Value(id),
      ownerUserId: Value(ownerUserId),
      businessMembershipId: Value(businessMembershipId),
      businessLocationId: Value(businessLocationId),
      dayOfWeek: Value(dayOfWeek),
      isRestDay: Value(isRestDay),
      startsAt: startsAt == null && nullToAbsent
          ? const Value.absent()
          : Value(startsAt),
      endsAt: endsAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endsAt),
      endDayOffset: Value(endDayOffset),
      effectiveFrom: Value(effectiveFrom),
      effectiveTo: effectiveTo == null && nullToAbsent
          ? const Value.absent()
          : Value(effectiveTo),
      version: Value(version),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory EmployeeWorkScheduleRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EmployeeWorkScheduleRecord(
      id: serializer.fromJson<String>(json['id']),
      ownerUserId: serializer.fromJson<String>(json['ownerUserId']),
      businessMembershipId: serializer.fromJson<String>(
        json['businessMembershipId'],
      ),
      businessLocationId: serializer.fromJson<String>(
        json['businessLocationId'],
      ),
      dayOfWeek: serializer.fromJson<int>(json['dayOfWeek']),
      isRestDay: serializer.fromJson<bool>(json['isRestDay']),
      startsAt: serializer.fromJson<String?>(json['startsAt']),
      endsAt: serializer.fromJson<String?>(json['endsAt']),
      endDayOffset: serializer.fromJson<int>(json['endDayOffset']),
      effectiveFrom: serializer.fromJson<String>(json['effectiveFrom']),
      effectiveTo: serializer.fromJson<String?>(json['effectiveTo']),
      version: serializer.fromJson<int>(json['version']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'ownerUserId': serializer.toJson<String>(ownerUserId),
      'businessMembershipId': serializer.toJson<String>(businessMembershipId),
      'businessLocationId': serializer.toJson<String>(businessLocationId),
      'dayOfWeek': serializer.toJson<int>(dayOfWeek),
      'isRestDay': serializer.toJson<bool>(isRestDay),
      'startsAt': serializer.toJson<String?>(startsAt),
      'endsAt': serializer.toJson<String?>(endsAt),
      'endDayOffset': serializer.toJson<int>(endDayOffset),
      'effectiveFrom': serializer.toJson<String>(effectiveFrom),
      'effectiveTo': serializer.toJson<String?>(effectiveTo),
      'version': serializer.toJson<int>(version),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  EmployeeWorkScheduleRecord copyWith({
    String? id,
    String? ownerUserId,
    String? businessMembershipId,
    String? businessLocationId,
    int? dayOfWeek,
    bool? isRestDay,
    Value<String?> startsAt = const Value.absent(),
    Value<String?> endsAt = const Value.absent(),
    int? endDayOffset,
    String? effectiveFrom,
    Value<String?> effectiveTo = const Value.absent(),
    int? version,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => EmployeeWorkScheduleRecord(
    id: id ?? this.id,
    ownerUserId: ownerUserId ?? this.ownerUserId,
    businessMembershipId: businessMembershipId ?? this.businessMembershipId,
    businessLocationId: businessLocationId ?? this.businessLocationId,
    dayOfWeek: dayOfWeek ?? this.dayOfWeek,
    isRestDay: isRestDay ?? this.isRestDay,
    startsAt: startsAt.present ? startsAt.value : this.startsAt,
    endsAt: endsAt.present ? endsAt.value : this.endsAt,
    endDayOffset: endDayOffset ?? this.endDayOffset,
    effectiveFrom: effectiveFrom ?? this.effectiveFrom,
    effectiveTo: effectiveTo.present ? effectiveTo.value : this.effectiveTo,
    version: version ?? this.version,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  EmployeeWorkScheduleRecord copyWithCompanion(
    EmployeeWorkScheduleRecordsCompanion data,
  ) {
    return EmployeeWorkScheduleRecord(
      id: data.id.present ? data.id.value : this.id,
      ownerUserId: data.ownerUserId.present
          ? data.ownerUserId.value
          : this.ownerUserId,
      businessMembershipId: data.businessMembershipId.present
          ? data.businessMembershipId.value
          : this.businessMembershipId,
      businessLocationId: data.businessLocationId.present
          ? data.businessLocationId.value
          : this.businessLocationId,
      dayOfWeek: data.dayOfWeek.present ? data.dayOfWeek.value : this.dayOfWeek,
      isRestDay: data.isRestDay.present ? data.isRestDay.value : this.isRestDay,
      startsAt: data.startsAt.present ? data.startsAt.value : this.startsAt,
      endsAt: data.endsAt.present ? data.endsAt.value : this.endsAt,
      endDayOffset: data.endDayOffset.present
          ? data.endDayOffset.value
          : this.endDayOffset,
      effectiveFrom: data.effectiveFrom.present
          ? data.effectiveFrom.value
          : this.effectiveFrom,
      effectiveTo: data.effectiveTo.present
          ? data.effectiveTo.value
          : this.effectiveTo,
      version: data.version.present ? data.version.value : this.version,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EmployeeWorkScheduleRecord(')
          ..write('id: $id, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('businessMembershipId: $businessMembershipId, ')
          ..write('businessLocationId: $businessLocationId, ')
          ..write('dayOfWeek: $dayOfWeek, ')
          ..write('isRestDay: $isRestDay, ')
          ..write('startsAt: $startsAt, ')
          ..write('endsAt: $endsAt, ')
          ..write('endDayOffset: $endDayOffset, ')
          ..write('effectiveFrom: $effectiveFrom, ')
          ..write('effectiveTo: $effectiveTo, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ownerUserId,
    businessMembershipId,
    businessLocationId,
    dayOfWeek,
    isRestDay,
    startsAt,
    endsAt,
    endDayOffset,
    effectiveFrom,
    effectiveTo,
    version,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EmployeeWorkScheduleRecord &&
          other.id == this.id &&
          other.ownerUserId == this.ownerUserId &&
          other.businessMembershipId == this.businessMembershipId &&
          other.businessLocationId == this.businessLocationId &&
          other.dayOfWeek == this.dayOfWeek &&
          other.isRestDay == this.isRestDay &&
          other.startsAt == this.startsAt &&
          other.endsAt == this.endsAt &&
          other.endDayOffset == this.endDayOffset &&
          other.effectiveFrom == this.effectiveFrom &&
          other.effectiveTo == this.effectiveTo &&
          other.version == this.version &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class EmployeeWorkScheduleRecordsCompanion
    extends UpdateCompanion<EmployeeWorkScheduleRecord> {
  final Value<String> id;
  final Value<String> ownerUserId;
  final Value<String> businessMembershipId;
  final Value<String> businessLocationId;
  final Value<int> dayOfWeek;
  final Value<bool> isRestDay;
  final Value<String?> startsAt;
  final Value<String?> endsAt;
  final Value<int> endDayOffset;
  final Value<String> effectiveFrom;
  final Value<String?> effectiveTo;
  final Value<int> version;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const EmployeeWorkScheduleRecordsCompanion({
    this.id = const Value.absent(),
    this.ownerUserId = const Value.absent(),
    this.businessMembershipId = const Value.absent(),
    this.businessLocationId = const Value.absent(),
    this.dayOfWeek = const Value.absent(),
    this.isRestDay = const Value.absent(),
    this.startsAt = const Value.absent(),
    this.endsAt = const Value.absent(),
    this.endDayOffset = const Value.absent(),
    this.effectiveFrom = const Value.absent(),
    this.effectiveTo = const Value.absent(),
    this.version = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EmployeeWorkScheduleRecordsCompanion.insert({
    required String id,
    required String ownerUserId,
    required String businessMembershipId,
    required String businessLocationId,
    required int dayOfWeek,
    this.isRestDay = const Value.absent(),
    this.startsAt = const Value.absent(),
    this.endsAt = const Value.absent(),
    this.endDayOffset = const Value.absent(),
    required String effectiveFrom,
    this.effectiveTo = const Value.absent(),
    this.version = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       ownerUserId = Value(ownerUserId),
       businessMembershipId = Value(businessMembershipId),
       businessLocationId = Value(businessLocationId),
       dayOfWeek = Value(dayOfWeek),
       effectiveFrom = Value(effectiveFrom),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<EmployeeWorkScheduleRecord> custom({
    Expression<String>? id,
    Expression<String>? ownerUserId,
    Expression<String>? businessMembershipId,
    Expression<String>? businessLocationId,
    Expression<int>? dayOfWeek,
    Expression<bool>? isRestDay,
    Expression<String>? startsAt,
    Expression<String>? endsAt,
    Expression<int>? endDayOffset,
    Expression<String>? effectiveFrom,
    Expression<String>? effectiveTo,
    Expression<int>? version,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerUserId != null) 'owner_user_id': ownerUserId,
      if (businessMembershipId != null)
        'business_membership_id': businessMembershipId,
      if (businessLocationId != null)
        'business_location_id': businessLocationId,
      if (dayOfWeek != null) 'day_of_week': dayOfWeek,
      if (isRestDay != null) 'is_rest_day': isRestDay,
      if (startsAt != null) 'starts_at': startsAt,
      if (endsAt != null) 'ends_at': endsAt,
      if (endDayOffset != null) 'end_day_offset': endDayOffset,
      if (effectiveFrom != null) 'effective_from': effectiveFrom,
      if (effectiveTo != null) 'effective_to': effectiveTo,
      if (version != null) 'version': version,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EmployeeWorkScheduleRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? ownerUserId,
    Value<String>? businessMembershipId,
    Value<String>? businessLocationId,
    Value<int>? dayOfWeek,
    Value<bool>? isRestDay,
    Value<String?>? startsAt,
    Value<String?>? endsAt,
    Value<int>? endDayOffset,
    Value<String>? effectiveFrom,
    Value<String?>? effectiveTo,
    Value<int>? version,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return EmployeeWorkScheduleRecordsCompanion(
      id: id ?? this.id,
      ownerUserId: ownerUserId ?? this.ownerUserId,
      businessMembershipId: businessMembershipId ?? this.businessMembershipId,
      businessLocationId: businessLocationId ?? this.businessLocationId,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      isRestDay: isRestDay ?? this.isRestDay,
      startsAt: startsAt ?? this.startsAt,
      endsAt: endsAt ?? this.endsAt,
      endDayOffset: endDayOffset ?? this.endDayOffset,
      effectiveFrom: effectiveFrom ?? this.effectiveFrom,
      effectiveTo: effectiveTo ?? this.effectiveTo,
      version: version ?? this.version,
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
    if (ownerUserId.present) {
      map['owner_user_id'] = Variable<String>(ownerUserId.value);
    }
    if (businessMembershipId.present) {
      map['business_membership_id'] = Variable<String>(
        businessMembershipId.value,
      );
    }
    if (businessLocationId.present) {
      map['business_location_id'] = Variable<String>(businessLocationId.value);
    }
    if (dayOfWeek.present) {
      map['day_of_week'] = Variable<int>(dayOfWeek.value);
    }
    if (isRestDay.present) {
      map['is_rest_day'] = Variable<bool>(isRestDay.value);
    }
    if (startsAt.present) {
      map['starts_at'] = Variable<String>(startsAt.value);
    }
    if (endsAt.present) {
      map['ends_at'] = Variable<String>(endsAt.value);
    }
    if (endDayOffset.present) {
      map['end_day_offset'] = Variable<int>(endDayOffset.value);
    }
    if (effectiveFrom.present) {
      map['effective_from'] = Variable<String>(effectiveFrom.value);
    }
    if (effectiveTo.present) {
      map['effective_to'] = Variable<String>(effectiveTo.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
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
    return (StringBuffer('EmployeeWorkScheduleRecordsCompanion(')
          ..write('id: $id, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('businessMembershipId: $businessMembershipId, ')
          ..write('businessLocationId: $businessLocationId, ')
          ..write('dayOfWeek: $dayOfWeek, ')
          ..write('isRestDay: $isRestDay, ')
          ..write('startsAt: $startsAt, ')
          ..write('endsAt: $endsAt, ')
          ..write('endDayOffset: $endDayOffset, ')
          ..write('effectiveFrom: $effectiveFrom, ')
          ..write('effectiveTo: $effectiveTo, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AttendanceRecordsTable extends AttendanceRecords
    with TableInfo<$AttendanceRecordsTable, AttendanceRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttendanceRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerUserIdMeta = const VerificationMeta(
    'ownerUserId',
  );
  @override
  late final GeneratedColumn<String> ownerUserId = GeneratedColumn<String>(
    'owner_user_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverAttendanceIdMeta =
      const VerificationMeta('serverAttendanceId');
  @override
  late final GeneratedColumn<String> serverAttendanceId =
      GeneratedColumn<String>(
        'server_attendance_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _businessMembershipIdMeta =
      const VerificationMeta('businessMembershipId');
  @override
  late final GeneratedColumn<String> businessMembershipId =
      GeneratedColumn<String>(
        'business_membership_id',
        aliasedName,
        false,
        additionalChecks: GeneratedColumn.checkTextLength(
          minTextLength: 1,
          maxTextLength: 36,
        ),
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _businessLocationIdMeta =
      const VerificationMeta('businessLocationId');
  @override
  late final GeneratedColumn<String> businessLocationId =
      GeneratedColumn<String>(
        'business_location_id',
        aliasedName,
        false,
        additionalChecks: GeneratedColumn.checkTextLength(
          minTextLength: 1,
          maxTextLength: 36,
        ),
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _timezoneAtEventMeta = const VerificationMeta(
    'timezoneAtEvent',
  );
  @override
  late final GeneratedColumn<String> timezoneAtEvent = GeneratedColumn<String>(
    'timezone_at_event',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 64,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workDateMeta = const VerificationMeta(
    'workDate',
  );
  @override
  late final GeneratedColumn<String> workDate = GeneratedColumn<String>(
    'work_date',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 10,
      maxTextLength: 10,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _checkInReportedAtMeta = const VerificationMeta(
    'checkInReportedAt',
  );
  @override
  late final GeneratedColumn<DateTime> checkInReportedAt =
      GeneratedColumn<DateTime>(
        'check_in_reported_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _checkInReceivedAtMeta = const VerificationMeta(
    'checkInReceivedAt',
  );
  @override
  late final GeneratedColumn<DateTime> checkInReceivedAt =
      GeneratedColumn<DateTime>(
        'check_in_received_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _checkInAtMeta = const VerificationMeta(
    'checkInAt',
  );
  @override
  late final GeneratedColumn<DateTime> checkInAt = GeneratedColumn<DateTime>(
    'check_in_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _checkInSourceMeta = const VerificationMeta(
    'checkInSource',
  );
  @override
  late final GeneratedColumn<String> checkInSource = GeneratedColumn<String>(
    'check_in_source',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 20,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _checkInTimeTrustedMeta =
      const VerificationMeta('checkInTimeTrusted');
  @override
  late final GeneratedColumn<bool> checkInTimeTrusted = GeneratedColumn<bool>(
    'check_in_time_trusted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("check_in_time_trusted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _checkInApprovalStatusMeta =
      const VerificationMeta('checkInApprovalStatus');
  @override
  late final GeneratedColumn<String> checkInApprovalStatus =
      GeneratedColumn<String>(
        'check_in_approval_status',
        aliasedName,
        false,
        additionalChecks: GeneratedColumn.checkTextLength(
          minTextLength: 1,
          maxTextLength: 20,
        ),
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(AttendanceApprovalStatuses.pending),
      );
  static const VerificationMeta _checkInApprovedByUserIdMeta =
      const VerificationMeta('checkInApprovedByUserId');
  @override
  late final GeneratedColumn<String> checkInApprovedByUserId =
      GeneratedColumn<String>(
        'check_in_approved_by_user_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _checkInApprovedAtMeta = const VerificationMeta(
    'checkInApprovedAt',
  );
  @override
  late final GeneratedColumn<DateTime> checkInApprovedAt =
      GeneratedColumn<DateTime>(
        'check_in_approved_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _checkInApprovalReasonMeta =
      const VerificationMeta('checkInApprovalReason');
  @override
  late final GeneratedColumn<String> checkInApprovalReason =
      GeneratedColumn<String>(
        'check_in_approval_reason',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _checkOutReportedAtMeta =
      const VerificationMeta('checkOutReportedAt');
  @override
  late final GeneratedColumn<DateTime> checkOutReportedAt =
      GeneratedColumn<DateTime>(
        'check_out_reported_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _checkOutReceivedAtMeta =
      const VerificationMeta('checkOutReceivedAt');
  @override
  late final GeneratedColumn<DateTime> checkOutReceivedAt =
      GeneratedColumn<DateTime>(
        'check_out_received_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _checkOutAtMeta = const VerificationMeta(
    'checkOutAt',
  );
  @override
  late final GeneratedColumn<DateTime> checkOutAt = GeneratedColumn<DateTime>(
    'check_out_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _checkOutSourceMeta = const VerificationMeta(
    'checkOutSource',
  );
  @override
  late final GeneratedColumn<String> checkOutSource = GeneratedColumn<String>(
    'check_out_source',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _checkOutTimeTrustedMeta =
      const VerificationMeta('checkOutTimeTrusted');
  @override
  late final GeneratedColumn<bool> checkOutTimeTrusted = GeneratedColumn<bool>(
    'check_out_time_trusted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("check_out_time_trusted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _checkOutApprovalStatusMeta =
      const VerificationMeta('checkOutApprovalStatus');
  @override
  late final GeneratedColumn<String> checkOutApprovalStatus =
      GeneratedColumn<String>(
        'check_out_approval_status',
        aliasedName,
        false,
        additionalChecks: GeneratedColumn.checkTextLength(
          minTextLength: 1,
          maxTextLength: 20,
        ),
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(AttendanceApprovalStatuses.pending),
      );
  static const VerificationMeta _checkOutApprovedByUserIdMeta =
      const VerificationMeta('checkOutApprovedByUserId');
  @override
  late final GeneratedColumn<String> checkOutApprovedByUserId =
      GeneratedColumn<String>(
        'check_out_approved_by_user_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _checkOutApprovedAtMeta =
      const VerificationMeta('checkOutApprovedAt');
  @override
  late final GeneratedColumn<DateTime> checkOutApprovedAt =
      GeneratedColumn<DateTime>(
        'check_out_approved_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _checkOutApprovalReasonMeta =
      const VerificationMeta('checkOutApprovalReason');
  @override
  late final GeneratedColumn<String> checkOutApprovalReason =
      GeneratedColumn<String>(
        'check_out_approval_reason',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _recordedByUserIdMeta = const VerificationMeta(
    'recordedByUserId',
  );
  @override
  late final GeneratedColumn<String> recordedByUserId = GeneratedColumn<String>(
    'recorded_by_user_id',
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
  static const VerificationMeta _correctedByUserIdMeta = const VerificationMeta(
    'correctedByUserId',
  );
  @override
  late final GeneratedColumn<String> correctedByUserId =
      GeneratedColumn<String>(
        'corrected_by_user_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _correctionReasonMeta = const VerificationMeta(
    'correctionReason',
  );
  @override
  late final GeneratedColumn<String> correctionReason = GeneratedColumn<String>(
    'correction_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _correctedAtMeta = const VerificationMeta(
    'correctedAt',
  );
  @override
  late final GeneratedColumn<DateTime> correctedAt = GeneratedColumn<DateTime>(
    'corrected_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _requiresReviewMeta = const VerificationMeta(
    'requiresReview',
  );
  @override
  late final GeneratedColumn<bool> requiresReview = GeneratedColumn<bool>(
    'requires_review',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("requires_review" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
    ownerUserId,
    serverAttendanceId,
    businessMembershipId,
    businessLocationId,
    timezoneAtEvent,
    workDate,
    checkInReportedAt,
    checkInReceivedAt,
    checkInAt,
    checkInSource,
    checkInTimeTrusted,
    checkInApprovalStatus,
    checkInApprovedByUserId,
    checkInApprovedAt,
    checkInApprovalReason,
    checkOutReportedAt,
    checkOutReceivedAt,
    checkOutAt,
    checkOutSource,
    checkOutTimeTrusted,
    checkOutApprovalStatus,
    checkOutApprovedByUserId,
    checkOutApprovedAt,
    checkOutApprovalReason,
    recordedByUserId,
    notes,
    correctedByUserId,
    correctionReason,
    correctedAt,
    requiresReview,
    version,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attendance_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<AttendanceRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_user_id')) {
      context.handle(
        _ownerUserIdMeta,
        ownerUserId.isAcceptableOrUnknown(
          data['owner_user_id']!,
          _ownerUserIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ownerUserIdMeta);
    }
    if (data.containsKey('server_attendance_id')) {
      context.handle(
        _serverAttendanceIdMeta,
        serverAttendanceId.isAcceptableOrUnknown(
          data['server_attendance_id']!,
          _serverAttendanceIdMeta,
        ),
      );
    }
    if (data.containsKey('business_membership_id')) {
      context.handle(
        _businessMembershipIdMeta,
        businessMembershipId.isAcceptableOrUnknown(
          data['business_membership_id']!,
          _businessMembershipIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_businessMembershipIdMeta);
    }
    if (data.containsKey('business_location_id')) {
      context.handle(
        _businessLocationIdMeta,
        businessLocationId.isAcceptableOrUnknown(
          data['business_location_id']!,
          _businessLocationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_businessLocationIdMeta);
    }
    if (data.containsKey('timezone_at_event')) {
      context.handle(
        _timezoneAtEventMeta,
        timezoneAtEvent.isAcceptableOrUnknown(
          data['timezone_at_event']!,
          _timezoneAtEventMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_timezoneAtEventMeta);
    }
    if (data.containsKey('work_date')) {
      context.handle(
        _workDateMeta,
        workDate.isAcceptableOrUnknown(data['work_date']!, _workDateMeta),
      );
    } else if (isInserting) {
      context.missing(_workDateMeta);
    }
    if (data.containsKey('check_in_reported_at')) {
      context.handle(
        _checkInReportedAtMeta,
        checkInReportedAt.isAcceptableOrUnknown(
          data['check_in_reported_at']!,
          _checkInReportedAtMeta,
        ),
      );
    }
    if (data.containsKey('check_in_received_at')) {
      context.handle(
        _checkInReceivedAtMeta,
        checkInReceivedAt.isAcceptableOrUnknown(
          data['check_in_received_at']!,
          _checkInReceivedAtMeta,
        ),
      );
    }
    if (data.containsKey('check_in_at')) {
      context.handle(
        _checkInAtMeta,
        checkInAt.isAcceptableOrUnknown(data['check_in_at']!, _checkInAtMeta),
      );
    }
    if (data.containsKey('check_in_source')) {
      context.handle(
        _checkInSourceMeta,
        checkInSource.isAcceptableOrUnknown(
          data['check_in_source']!,
          _checkInSourceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_checkInSourceMeta);
    }
    if (data.containsKey('check_in_time_trusted')) {
      context.handle(
        _checkInTimeTrustedMeta,
        checkInTimeTrusted.isAcceptableOrUnknown(
          data['check_in_time_trusted']!,
          _checkInTimeTrustedMeta,
        ),
      );
    }
    if (data.containsKey('check_in_approval_status')) {
      context.handle(
        _checkInApprovalStatusMeta,
        checkInApprovalStatus.isAcceptableOrUnknown(
          data['check_in_approval_status']!,
          _checkInApprovalStatusMeta,
        ),
      );
    }
    if (data.containsKey('check_in_approved_by_user_id')) {
      context.handle(
        _checkInApprovedByUserIdMeta,
        checkInApprovedByUserId.isAcceptableOrUnknown(
          data['check_in_approved_by_user_id']!,
          _checkInApprovedByUserIdMeta,
        ),
      );
    }
    if (data.containsKey('check_in_approved_at')) {
      context.handle(
        _checkInApprovedAtMeta,
        checkInApprovedAt.isAcceptableOrUnknown(
          data['check_in_approved_at']!,
          _checkInApprovedAtMeta,
        ),
      );
    }
    if (data.containsKey('check_in_approval_reason')) {
      context.handle(
        _checkInApprovalReasonMeta,
        checkInApprovalReason.isAcceptableOrUnknown(
          data['check_in_approval_reason']!,
          _checkInApprovalReasonMeta,
        ),
      );
    }
    if (data.containsKey('check_out_reported_at')) {
      context.handle(
        _checkOutReportedAtMeta,
        checkOutReportedAt.isAcceptableOrUnknown(
          data['check_out_reported_at']!,
          _checkOutReportedAtMeta,
        ),
      );
    }
    if (data.containsKey('check_out_received_at')) {
      context.handle(
        _checkOutReceivedAtMeta,
        checkOutReceivedAt.isAcceptableOrUnknown(
          data['check_out_received_at']!,
          _checkOutReceivedAtMeta,
        ),
      );
    }
    if (data.containsKey('check_out_at')) {
      context.handle(
        _checkOutAtMeta,
        checkOutAt.isAcceptableOrUnknown(
          data['check_out_at']!,
          _checkOutAtMeta,
        ),
      );
    }
    if (data.containsKey('check_out_source')) {
      context.handle(
        _checkOutSourceMeta,
        checkOutSource.isAcceptableOrUnknown(
          data['check_out_source']!,
          _checkOutSourceMeta,
        ),
      );
    }
    if (data.containsKey('check_out_time_trusted')) {
      context.handle(
        _checkOutTimeTrustedMeta,
        checkOutTimeTrusted.isAcceptableOrUnknown(
          data['check_out_time_trusted']!,
          _checkOutTimeTrustedMeta,
        ),
      );
    }
    if (data.containsKey('check_out_approval_status')) {
      context.handle(
        _checkOutApprovalStatusMeta,
        checkOutApprovalStatus.isAcceptableOrUnknown(
          data['check_out_approval_status']!,
          _checkOutApprovalStatusMeta,
        ),
      );
    }
    if (data.containsKey('check_out_approved_by_user_id')) {
      context.handle(
        _checkOutApprovedByUserIdMeta,
        checkOutApprovedByUserId.isAcceptableOrUnknown(
          data['check_out_approved_by_user_id']!,
          _checkOutApprovedByUserIdMeta,
        ),
      );
    }
    if (data.containsKey('check_out_approved_at')) {
      context.handle(
        _checkOutApprovedAtMeta,
        checkOutApprovedAt.isAcceptableOrUnknown(
          data['check_out_approved_at']!,
          _checkOutApprovedAtMeta,
        ),
      );
    }
    if (data.containsKey('check_out_approval_reason')) {
      context.handle(
        _checkOutApprovalReasonMeta,
        checkOutApprovalReason.isAcceptableOrUnknown(
          data['check_out_approval_reason']!,
          _checkOutApprovalReasonMeta,
        ),
      );
    }
    if (data.containsKey('recorded_by_user_id')) {
      context.handle(
        _recordedByUserIdMeta,
        recordedByUserId.isAcceptableOrUnknown(
          data['recorded_by_user_id']!,
          _recordedByUserIdMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('corrected_by_user_id')) {
      context.handle(
        _correctedByUserIdMeta,
        correctedByUserId.isAcceptableOrUnknown(
          data['corrected_by_user_id']!,
          _correctedByUserIdMeta,
        ),
      );
    }
    if (data.containsKey('correction_reason')) {
      context.handle(
        _correctionReasonMeta,
        correctionReason.isAcceptableOrUnknown(
          data['correction_reason']!,
          _correctionReasonMeta,
        ),
      );
    }
    if (data.containsKey('corrected_at')) {
      context.handle(
        _correctedAtMeta,
        correctedAt.isAcceptableOrUnknown(
          data['corrected_at']!,
          _correctedAtMeta,
        ),
      );
    }
    if (data.containsKey('requires_review')) {
      context.handle(
        _requiresReviewMeta,
        requiresReview.isAcceptableOrUnknown(
          data['requires_review']!,
          _requiresReviewMeta,
        ),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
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
  AttendanceRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AttendanceRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_user_id'],
      )!,
      serverAttendanceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_attendance_id'],
      ),
      businessMembershipId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}business_membership_id'],
      )!,
      businessLocationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}business_location_id'],
      )!,
      timezoneAtEvent: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}timezone_at_event'],
      )!,
      workDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}work_date'],
      )!,
      checkInReportedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}check_in_reported_at'],
      ),
      checkInReceivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}check_in_received_at'],
      ),
      checkInAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}check_in_at'],
      ),
      checkInSource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}check_in_source'],
      )!,
      checkInTimeTrusted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}check_in_time_trusted'],
      )!,
      checkInApprovalStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}check_in_approval_status'],
      )!,
      checkInApprovedByUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}check_in_approved_by_user_id'],
      ),
      checkInApprovedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}check_in_approved_at'],
      ),
      checkInApprovalReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}check_in_approval_reason'],
      ),
      checkOutReportedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}check_out_reported_at'],
      ),
      checkOutReceivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}check_out_received_at'],
      ),
      checkOutAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}check_out_at'],
      ),
      checkOutSource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}check_out_source'],
      ),
      checkOutTimeTrusted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}check_out_time_trusted'],
      )!,
      checkOutApprovalStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}check_out_approval_status'],
      )!,
      checkOutApprovedByUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}check_out_approved_by_user_id'],
      ),
      checkOutApprovedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}check_out_approved_at'],
      ),
      checkOutApprovalReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}check_out_approval_reason'],
      ),
      recordedByUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recorded_by_user_id'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      correctedByUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}corrected_by_user_id'],
      ),
      correctionReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}correction_reason'],
      ),
      correctedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}corrected_at'],
      ),
      requiresReview: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}requires_review'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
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
  $AttendanceRecordsTable createAlias(String alias) {
    return $AttendanceRecordsTable(attachedDatabase, alias);
  }
}

class AttendanceRecord extends DataClass
    implements Insertable<AttendanceRecord> {
  final String id;

  /// Local account scope for safe account switching and Outbox ownership.
  final String ownerUserId;

  /// Set after the server accepts/reconciles this local record.
  final String? serverAttendanceId;
  final String businessMembershipId;
  final String businessLocationId;

  /// Immutable location timezone snapshot at the time of the punch.
  final String timezoneAtEvent;
  final String workDate;
  final DateTime? checkInReportedAt;
  final DateTime? checkInReceivedAt;
  final DateTime? checkInAt;
  final String checkInSource;
  final bool checkInTimeTrusted;
  final String checkInApprovalStatus;
  final String? checkInApprovedByUserId;
  final DateTime? checkInApprovedAt;
  final String? checkInApprovalReason;
  final DateTime? checkOutReportedAt;
  final DateTime? checkOutReceivedAt;
  final DateTime? checkOutAt;
  final String? checkOutSource;
  final bool checkOutTimeTrusted;
  final String checkOutApprovalStatus;
  final String? checkOutApprovedByUserId;
  final DateTime? checkOutApprovedAt;
  final String? checkOutApprovalReason;
  final String? recordedByUserId;
  final String? notes;
  final String? correctedByUserId;
  final String? correctionReason;
  final DateTime? correctedAt;

  /// Set when an offline grace-period rule requires central review.
  final bool requiresReview;
  final int version;
  final DateTime createdAt;
  final DateTime updatedAt;
  const AttendanceRecord({
    required this.id,
    required this.ownerUserId,
    this.serverAttendanceId,
    required this.businessMembershipId,
    required this.businessLocationId,
    required this.timezoneAtEvent,
    required this.workDate,
    this.checkInReportedAt,
    this.checkInReceivedAt,
    this.checkInAt,
    required this.checkInSource,
    required this.checkInTimeTrusted,
    required this.checkInApprovalStatus,
    this.checkInApprovedByUserId,
    this.checkInApprovedAt,
    this.checkInApprovalReason,
    this.checkOutReportedAt,
    this.checkOutReceivedAt,
    this.checkOutAt,
    this.checkOutSource,
    required this.checkOutTimeTrusted,
    required this.checkOutApprovalStatus,
    this.checkOutApprovedByUserId,
    this.checkOutApprovedAt,
    this.checkOutApprovalReason,
    this.recordedByUserId,
    this.notes,
    this.correctedByUserId,
    this.correctionReason,
    this.correctedAt,
    required this.requiresReview,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner_user_id'] = Variable<String>(ownerUserId);
    if (!nullToAbsent || serverAttendanceId != null) {
      map['server_attendance_id'] = Variable<String>(serverAttendanceId);
    }
    map['business_membership_id'] = Variable<String>(businessMembershipId);
    map['business_location_id'] = Variable<String>(businessLocationId);
    map['timezone_at_event'] = Variable<String>(timezoneAtEvent);
    map['work_date'] = Variable<String>(workDate);
    if (!nullToAbsent || checkInReportedAt != null) {
      map['check_in_reported_at'] = Variable<DateTime>(checkInReportedAt);
    }
    if (!nullToAbsent || checkInReceivedAt != null) {
      map['check_in_received_at'] = Variable<DateTime>(checkInReceivedAt);
    }
    if (!nullToAbsent || checkInAt != null) {
      map['check_in_at'] = Variable<DateTime>(checkInAt);
    }
    map['check_in_source'] = Variable<String>(checkInSource);
    map['check_in_time_trusted'] = Variable<bool>(checkInTimeTrusted);
    map['check_in_approval_status'] = Variable<String>(checkInApprovalStatus);
    if (!nullToAbsent || checkInApprovedByUserId != null) {
      map['check_in_approved_by_user_id'] = Variable<String>(
        checkInApprovedByUserId,
      );
    }
    if (!nullToAbsent || checkInApprovedAt != null) {
      map['check_in_approved_at'] = Variable<DateTime>(checkInApprovedAt);
    }
    if (!nullToAbsent || checkInApprovalReason != null) {
      map['check_in_approval_reason'] = Variable<String>(checkInApprovalReason);
    }
    if (!nullToAbsent || checkOutReportedAt != null) {
      map['check_out_reported_at'] = Variable<DateTime>(checkOutReportedAt);
    }
    if (!nullToAbsent || checkOutReceivedAt != null) {
      map['check_out_received_at'] = Variable<DateTime>(checkOutReceivedAt);
    }
    if (!nullToAbsent || checkOutAt != null) {
      map['check_out_at'] = Variable<DateTime>(checkOutAt);
    }
    if (!nullToAbsent || checkOutSource != null) {
      map['check_out_source'] = Variable<String>(checkOutSource);
    }
    map['check_out_time_trusted'] = Variable<bool>(checkOutTimeTrusted);
    map['check_out_approval_status'] = Variable<String>(checkOutApprovalStatus);
    if (!nullToAbsent || checkOutApprovedByUserId != null) {
      map['check_out_approved_by_user_id'] = Variable<String>(
        checkOutApprovedByUserId,
      );
    }
    if (!nullToAbsent || checkOutApprovedAt != null) {
      map['check_out_approved_at'] = Variable<DateTime>(checkOutApprovedAt);
    }
    if (!nullToAbsent || checkOutApprovalReason != null) {
      map['check_out_approval_reason'] = Variable<String>(
        checkOutApprovalReason,
      );
    }
    if (!nullToAbsent || recordedByUserId != null) {
      map['recorded_by_user_id'] = Variable<String>(recordedByUserId);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || correctedByUserId != null) {
      map['corrected_by_user_id'] = Variable<String>(correctedByUserId);
    }
    if (!nullToAbsent || correctionReason != null) {
      map['correction_reason'] = Variable<String>(correctionReason);
    }
    if (!nullToAbsent || correctedAt != null) {
      map['corrected_at'] = Variable<DateTime>(correctedAt);
    }
    map['requires_review'] = Variable<bool>(requiresReview);
    map['version'] = Variable<int>(version);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  AttendanceRecordsCompanion toCompanion(bool nullToAbsent) {
    return AttendanceRecordsCompanion(
      id: Value(id),
      ownerUserId: Value(ownerUserId),
      serverAttendanceId: serverAttendanceId == null && nullToAbsent
          ? const Value.absent()
          : Value(serverAttendanceId),
      businessMembershipId: Value(businessMembershipId),
      businessLocationId: Value(businessLocationId),
      timezoneAtEvent: Value(timezoneAtEvent),
      workDate: Value(workDate),
      checkInReportedAt: checkInReportedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(checkInReportedAt),
      checkInReceivedAt: checkInReceivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(checkInReceivedAt),
      checkInAt: checkInAt == null && nullToAbsent
          ? const Value.absent()
          : Value(checkInAt),
      checkInSource: Value(checkInSource),
      checkInTimeTrusted: Value(checkInTimeTrusted),
      checkInApprovalStatus: Value(checkInApprovalStatus),
      checkInApprovedByUserId: checkInApprovedByUserId == null && nullToAbsent
          ? const Value.absent()
          : Value(checkInApprovedByUserId),
      checkInApprovedAt: checkInApprovedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(checkInApprovedAt),
      checkInApprovalReason: checkInApprovalReason == null && nullToAbsent
          ? const Value.absent()
          : Value(checkInApprovalReason),
      checkOutReportedAt: checkOutReportedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(checkOutReportedAt),
      checkOutReceivedAt: checkOutReceivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(checkOutReceivedAt),
      checkOutAt: checkOutAt == null && nullToAbsent
          ? const Value.absent()
          : Value(checkOutAt),
      checkOutSource: checkOutSource == null && nullToAbsent
          ? const Value.absent()
          : Value(checkOutSource),
      checkOutTimeTrusted: Value(checkOutTimeTrusted),
      checkOutApprovalStatus: Value(checkOutApprovalStatus),
      checkOutApprovedByUserId: checkOutApprovedByUserId == null && nullToAbsent
          ? const Value.absent()
          : Value(checkOutApprovedByUserId),
      checkOutApprovedAt: checkOutApprovedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(checkOutApprovedAt),
      checkOutApprovalReason: checkOutApprovalReason == null && nullToAbsent
          ? const Value.absent()
          : Value(checkOutApprovalReason),
      recordedByUserId: recordedByUserId == null && nullToAbsent
          ? const Value.absent()
          : Value(recordedByUserId),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      correctedByUserId: correctedByUserId == null && nullToAbsent
          ? const Value.absent()
          : Value(correctedByUserId),
      correctionReason: correctionReason == null && nullToAbsent
          ? const Value.absent()
          : Value(correctionReason),
      correctedAt: correctedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(correctedAt),
      requiresReview: Value(requiresReview),
      version: Value(version),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory AttendanceRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AttendanceRecord(
      id: serializer.fromJson<String>(json['id']),
      ownerUserId: serializer.fromJson<String>(json['ownerUserId']),
      serverAttendanceId: serializer.fromJson<String?>(
        json['serverAttendanceId'],
      ),
      businessMembershipId: serializer.fromJson<String>(
        json['businessMembershipId'],
      ),
      businessLocationId: serializer.fromJson<String>(
        json['businessLocationId'],
      ),
      timezoneAtEvent: serializer.fromJson<String>(json['timezoneAtEvent']),
      workDate: serializer.fromJson<String>(json['workDate']),
      checkInReportedAt: serializer.fromJson<DateTime?>(
        json['checkInReportedAt'],
      ),
      checkInReceivedAt: serializer.fromJson<DateTime?>(
        json['checkInReceivedAt'],
      ),
      checkInAt: serializer.fromJson<DateTime?>(json['checkInAt']),
      checkInSource: serializer.fromJson<String>(json['checkInSource']),
      checkInTimeTrusted: serializer.fromJson<bool>(json['checkInTimeTrusted']),
      checkInApprovalStatus: serializer.fromJson<String>(
        json['checkInApprovalStatus'],
      ),
      checkInApprovedByUserId: serializer.fromJson<String?>(
        json['checkInApprovedByUserId'],
      ),
      checkInApprovedAt: serializer.fromJson<DateTime?>(
        json['checkInApprovedAt'],
      ),
      checkInApprovalReason: serializer.fromJson<String?>(
        json['checkInApprovalReason'],
      ),
      checkOutReportedAt: serializer.fromJson<DateTime?>(
        json['checkOutReportedAt'],
      ),
      checkOutReceivedAt: serializer.fromJson<DateTime?>(
        json['checkOutReceivedAt'],
      ),
      checkOutAt: serializer.fromJson<DateTime?>(json['checkOutAt']),
      checkOutSource: serializer.fromJson<String?>(json['checkOutSource']),
      checkOutTimeTrusted: serializer.fromJson<bool>(
        json['checkOutTimeTrusted'],
      ),
      checkOutApprovalStatus: serializer.fromJson<String>(
        json['checkOutApprovalStatus'],
      ),
      checkOutApprovedByUserId: serializer.fromJson<String?>(
        json['checkOutApprovedByUserId'],
      ),
      checkOutApprovedAt: serializer.fromJson<DateTime?>(
        json['checkOutApprovedAt'],
      ),
      checkOutApprovalReason: serializer.fromJson<String?>(
        json['checkOutApprovalReason'],
      ),
      recordedByUserId: serializer.fromJson<String?>(json['recordedByUserId']),
      notes: serializer.fromJson<String?>(json['notes']),
      correctedByUserId: serializer.fromJson<String?>(
        json['correctedByUserId'],
      ),
      correctionReason: serializer.fromJson<String?>(json['correctionReason']),
      correctedAt: serializer.fromJson<DateTime?>(json['correctedAt']),
      requiresReview: serializer.fromJson<bool>(json['requiresReview']),
      version: serializer.fromJson<int>(json['version']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'ownerUserId': serializer.toJson<String>(ownerUserId),
      'serverAttendanceId': serializer.toJson<String?>(serverAttendanceId),
      'businessMembershipId': serializer.toJson<String>(businessMembershipId),
      'businessLocationId': serializer.toJson<String>(businessLocationId),
      'timezoneAtEvent': serializer.toJson<String>(timezoneAtEvent),
      'workDate': serializer.toJson<String>(workDate),
      'checkInReportedAt': serializer.toJson<DateTime?>(checkInReportedAt),
      'checkInReceivedAt': serializer.toJson<DateTime?>(checkInReceivedAt),
      'checkInAt': serializer.toJson<DateTime?>(checkInAt),
      'checkInSource': serializer.toJson<String>(checkInSource),
      'checkInTimeTrusted': serializer.toJson<bool>(checkInTimeTrusted),
      'checkInApprovalStatus': serializer.toJson<String>(checkInApprovalStatus),
      'checkInApprovedByUserId': serializer.toJson<String?>(
        checkInApprovedByUserId,
      ),
      'checkInApprovedAt': serializer.toJson<DateTime?>(checkInApprovedAt),
      'checkInApprovalReason': serializer.toJson<String?>(
        checkInApprovalReason,
      ),
      'checkOutReportedAt': serializer.toJson<DateTime?>(checkOutReportedAt),
      'checkOutReceivedAt': serializer.toJson<DateTime?>(checkOutReceivedAt),
      'checkOutAt': serializer.toJson<DateTime?>(checkOutAt),
      'checkOutSource': serializer.toJson<String?>(checkOutSource),
      'checkOutTimeTrusted': serializer.toJson<bool>(checkOutTimeTrusted),
      'checkOutApprovalStatus': serializer.toJson<String>(
        checkOutApprovalStatus,
      ),
      'checkOutApprovedByUserId': serializer.toJson<String?>(
        checkOutApprovedByUserId,
      ),
      'checkOutApprovedAt': serializer.toJson<DateTime?>(checkOutApprovedAt),
      'checkOutApprovalReason': serializer.toJson<String?>(
        checkOutApprovalReason,
      ),
      'recordedByUserId': serializer.toJson<String?>(recordedByUserId),
      'notes': serializer.toJson<String?>(notes),
      'correctedByUserId': serializer.toJson<String?>(correctedByUserId),
      'correctionReason': serializer.toJson<String?>(correctionReason),
      'correctedAt': serializer.toJson<DateTime?>(correctedAt),
      'requiresReview': serializer.toJson<bool>(requiresReview),
      'version': serializer.toJson<int>(version),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  AttendanceRecord copyWith({
    String? id,
    String? ownerUserId,
    Value<String?> serverAttendanceId = const Value.absent(),
    String? businessMembershipId,
    String? businessLocationId,
    String? timezoneAtEvent,
    String? workDate,
    Value<DateTime?> checkInReportedAt = const Value.absent(),
    Value<DateTime?> checkInReceivedAt = const Value.absent(),
    Value<DateTime?> checkInAt = const Value.absent(),
    String? checkInSource,
    bool? checkInTimeTrusted,
    String? checkInApprovalStatus,
    Value<String?> checkInApprovedByUserId = const Value.absent(),
    Value<DateTime?> checkInApprovedAt = const Value.absent(),
    Value<String?> checkInApprovalReason = const Value.absent(),
    Value<DateTime?> checkOutReportedAt = const Value.absent(),
    Value<DateTime?> checkOutReceivedAt = const Value.absent(),
    Value<DateTime?> checkOutAt = const Value.absent(),
    Value<String?> checkOutSource = const Value.absent(),
    bool? checkOutTimeTrusted,
    String? checkOutApprovalStatus,
    Value<String?> checkOutApprovedByUserId = const Value.absent(),
    Value<DateTime?> checkOutApprovedAt = const Value.absent(),
    Value<String?> checkOutApprovalReason = const Value.absent(),
    Value<String?> recordedByUserId = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    Value<String?> correctedByUserId = const Value.absent(),
    Value<String?> correctionReason = const Value.absent(),
    Value<DateTime?> correctedAt = const Value.absent(),
    bool? requiresReview,
    int? version,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => AttendanceRecord(
    id: id ?? this.id,
    ownerUserId: ownerUserId ?? this.ownerUserId,
    serverAttendanceId: serverAttendanceId.present
        ? serverAttendanceId.value
        : this.serverAttendanceId,
    businessMembershipId: businessMembershipId ?? this.businessMembershipId,
    businessLocationId: businessLocationId ?? this.businessLocationId,
    timezoneAtEvent: timezoneAtEvent ?? this.timezoneAtEvent,
    workDate: workDate ?? this.workDate,
    checkInReportedAt: checkInReportedAt.present
        ? checkInReportedAt.value
        : this.checkInReportedAt,
    checkInReceivedAt: checkInReceivedAt.present
        ? checkInReceivedAt.value
        : this.checkInReceivedAt,
    checkInAt: checkInAt.present ? checkInAt.value : this.checkInAt,
    checkInSource: checkInSource ?? this.checkInSource,
    checkInTimeTrusted: checkInTimeTrusted ?? this.checkInTimeTrusted,
    checkInApprovalStatus: checkInApprovalStatus ?? this.checkInApprovalStatus,
    checkInApprovedByUserId: checkInApprovedByUserId.present
        ? checkInApprovedByUserId.value
        : this.checkInApprovedByUserId,
    checkInApprovedAt: checkInApprovedAt.present
        ? checkInApprovedAt.value
        : this.checkInApprovedAt,
    checkInApprovalReason: checkInApprovalReason.present
        ? checkInApprovalReason.value
        : this.checkInApprovalReason,
    checkOutReportedAt: checkOutReportedAt.present
        ? checkOutReportedAt.value
        : this.checkOutReportedAt,
    checkOutReceivedAt: checkOutReceivedAt.present
        ? checkOutReceivedAt.value
        : this.checkOutReceivedAt,
    checkOutAt: checkOutAt.present ? checkOutAt.value : this.checkOutAt,
    checkOutSource: checkOutSource.present
        ? checkOutSource.value
        : this.checkOutSource,
    checkOutTimeTrusted: checkOutTimeTrusted ?? this.checkOutTimeTrusted,
    checkOutApprovalStatus:
        checkOutApprovalStatus ?? this.checkOutApprovalStatus,
    checkOutApprovedByUserId: checkOutApprovedByUserId.present
        ? checkOutApprovedByUserId.value
        : this.checkOutApprovedByUserId,
    checkOutApprovedAt: checkOutApprovedAt.present
        ? checkOutApprovedAt.value
        : this.checkOutApprovedAt,
    checkOutApprovalReason: checkOutApprovalReason.present
        ? checkOutApprovalReason.value
        : this.checkOutApprovalReason,
    recordedByUserId: recordedByUserId.present
        ? recordedByUserId.value
        : this.recordedByUserId,
    notes: notes.present ? notes.value : this.notes,
    correctedByUserId: correctedByUserId.present
        ? correctedByUserId.value
        : this.correctedByUserId,
    correctionReason: correctionReason.present
        ? correctionReason.value
        : this.correctionReason,
    correctedAt: correctedAt.present ? correctedAt.value : this.correctedAt,
    requiresReview: requiresReview ?? this.requiresReview,
    version: version ?? this.version,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  AttendanceRecord copyWithCompanion(AttendanceRecordsCompanion data) {
    return AttendanceRecord(
      id: data.id.present ? data.id.value : this.id,
      ownerUserId: data.ownerUserId.present
          ? data.ownerUserId.value
          : this.ownerUserId,
      serverAttendanceId: data.serverAttendanceId.present
          ? data.serverAttendanceId.value
          : this.serverAttendanceId,
      businessMembershipId: data.businessMembershipId.present
          ? data.businessMembershipId.value
          : this.businessMembershipId,
      businessLocationId: data.businessLocationId.present
          ? data.businessLocationId.value
          : this.businessLocationId,
      timezoneAtEvent: data.timezoneAtEvent.present
          ? data.timezoneAtEvent.value
          : this.timezoneAtEvent,
      workDate: data.workDate.present ? data.workDate.value : this.workDate,
      checkInReportedAt: data.checkInReportedAt.present
          ? data.checkInReportedAt.value
          : this.checkInReportedAt,
      checkInReceivedAt: data.checkInReceivedAt.present
          ? data.checkInReceivedAt.value
          : this.checkInReceivedAt,
      checkInAt: data.checkInAt.present ? data.checkInAt.value : this.checkInAt,
      checkInSource: data.checkInSource.present
          ? data.checkInSource.value
          : this.checkInSource,
      checkInTimeTrusted: data.checkInTimeTrusted.present
          ? data.checkInTimeTrusted.value
          : this.checkInTimeTrusted,
      checkInApprovalStatus: data.checkInApprovalStatus.present
          ? data.checkInApprovalStatus.value
          : this.checkInApprovalStatus,
      checkInApprovedByUserId: data.checkInApprovedByUserId.present
          ? data.checkInApprovedByUserId.value
          : this.checkInApprovedByUserId,
      checkInApprovedAt: data.checkInApprovedAt.present
          ? data.checkInApprovedAt.value
          : this.checkInApprovedAt,
      checkInApprovalReason: data.checkInApprovalReason.present
          ? data.checkInApprovalReason.value
          : this.checkInApprovalReason,
      checkOutReportedAt: data.checkOutReportedAt.present
          ? data.checkOutReportedAt.value
          : this.checkOutReportedAt,
      checkOutReceivedAt: data.checkOutReceivedAt.present
          ? data.checkOutReceivedAt.value
          : this.checkOutReceivedAt,
      checkOutAt: data.checkOutAt.present
          ? data.checkOutAt.value
          : this.checkOutAt,
      checkOutSource: data.checkOutSource.present
          ? data.checkOutSource.value
          : this.checkOutSource,
      checkOutTimeTrusted: data.checkOutTimeTrusted.present
          ? data.checkOutTimeTrusted.value
          : this.checkOutTimeTrusted,
      checkOutApprovalStatus: data.checkOutApprovalStatus.present
          ? data.checkOutApprovalStatus.value
          : this.checkOutApprovalStatus,
      checkOutApprovedByUserId: data.checkOutApprovedByUserId.present
          ? data.checkOutApprovedByUserId.value
          : this.checkOutApprovedByUserId,
      checkOutApprovedAt: data.checkOutApprovedAt.present
          ? data.checkOutApprovedAt.value
          : this.checkOutApprovedAt,
      checkOutApprovalReason: data.checkOutApprovalReason.present
          ? data.checkOutApprovalReason.value
          : this.checkOutApprovalReason,
      recordedByUserId: data.recordedByUserId.present
          ? data.recordedByUserId.value
          : this.recordedByUserId,
      notes: data.notes.present ? data.notes.value : this.notes,
      correctedByUserId: data.correctedByUserId.present
          ? data.correctedByUserId.value
          : this.correctedByUserId,
      correctionReason: data.correctionReason.present
          ? data.correctionReason.value
          : this.correctionReason,
      correctedAt: data.correctedAt.present
          ? data.correctedAt.value
          : this.correctedAt,
      requiresReview: data.requiresReview.present
          ? data.requiresReview.value
          : this.requiresReview,
      version: data.version.present ? data.version.value : this.version,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AttendanceRecord(')
          ..write('id: $id, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('serverAttendanceId: $serverAttendanceId, ')
          ..write('businessMembershipId: $businessMembershipId, ')
          ..write('businessLocationId: $businessLocationId, ')
          ..write('timezoneAtEvent: $timezoneAtEvent, ')
          ..write('workDate: $workDate, ')
          ..write('checkInReportedAt: $checkInReportedAt, ')
          ..write('checkInReceivedAt: $checkInReceivedAt, ')
          ..write('checkInAt: $checkInAt, ')
          ..write('checkInSource: $checkInSource, ')
          ..write('checkInTimeTrusted: $checkInTimeTrusted, ')
          ..write('checkInApprovalStatus: $checkInApprovalStatus, ')
          ..write('checkInApprovedByUserId: $checkInApprovedByUserId, ')
          ..write('checkInApprovedAt: $checkInApprovedAt, ')
          ..write('checkInApprovalReason: $checkInApprovalReason, ')
          ..write('checkOutReportedAt: $checkOutReportedAt, ')
          ..write('checkOutReceivedAt: $checkOutReceivedAt, ')
          ..write('checkOutAt: $checkOutAt, ')
          ..write('checkOutSource: $checkOutSource, ')
          ..write('checkOutTimeTrusted: $checkOutTimeTrusted, ')
          ..write('checkOutApprovalStatus: $checkOutApprovalStatus, ')
          ..write('checkOutApprovedByUserId: $checkOutApprovedByUserId, ')
          ..write('checkOutApprovedAt: $checkOutApprovedAt, ')
          ..write('checkOutApprovalReason: $checkOutApprovalReason, ')
          ..write('recordedByUserId: $recordedByUserId, ')
          ..write('notes: $notes, ')
          ..write('correctedByUserId: $correctedByUserId, ')
          ..write('correctionReason: $correctionReason, ')
          ..write('correctedAt: $correctedAt, ')
          ..write('requiresReview: $requiresReview, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    ownerUserId,
    serverAttendanceId,
    businessMembershipId,
    businessLocationId,
    timezoneAtEvent,
    workDate,
    checkInReportedAt,
    checkInReceivedAt,
    checkInAt,
    checkInSource,
    checkInTimeTrusted,
    checkInApprovalStatus,
    checkInApprovedByUserId,
    checkInApprovedAt,
    checkInApprovalReason,
    checkOutReportedAt,
    checkOutReceivedAt,
    checkOutAt,
    checkOutSource,
    checkOutTimeTrusted,
    checkOutApprovalStatus,
    checkOutApprovedByUserId,
    checkOutApprovedAt,
    checkOutApprovalReason,
    recordedByUserId,
    notes,
    correctedByUserId,
    correctionReason,
    correctedAt,
    requiresReview,
    version,
    createdAt,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AttendanceRecord &&
          other.id == this.id &&
          other.ownerUserId == this.ownerUserId &&
          other.serverAttendanceId == this.serverAttendanceId &&
          other.businessMembershipId == this.businessMembershipId &&
          other.businessLocationId == this.businessLocationId &&
          other.timezoneAtEvent == this.timezoneAtEvent &&
          other.workDate == this.workDate &&
          other.checkInReportedAt == this.checkInReportedAt &&
          other.checkInReceivedAt == this.checkInReceivedAt &&
          other.checkInAt == this.checkInAt &&
          other.checkInSource == this.checkInSource &&
          other.checkInTimeTrusted == this.checkInTimeTrusted &&
          other.checkInApprovalStatus == this.checkInApprovalStatus &&
          other.checkInApprovedByUserId == this.checkInApprovedByUserId &&
          other.checkInApprovedAt == this.checkInApprovedAt &&
          other.checkInApprovalReason == this.checkInApprovalReason &&
          other.checkOutReportedAt == this.checkOutReportedAt &&
          other.checkOutReceivedAt == this.checkOutReceivedAt &&
          other.checkOutAt == this.checkOutAt &&
          other.checkOutSource == this.checkOutSource &&
          other.checkOutTimeTrusted == this.checkOutTimeTrusted &&
          other.checkOutApprovalStatus == this.checkOutApprovalStatus &&
          other.checkOutApprovedByUserId == this.checkOutApprovedByUserId &&
          other.checkOutApprovedAt == this.checkOutApprovedAt &&
          other.checkOutApprovalReason == this.checkOutApprovalReason &&
          other.recordedByUserId == this.recordedByUserId &&
          other.notes == this.notes &&
          other.correctedByUserId == this.correctedByUserId &&
          other.correctionReason == this.correctionReason &&
          other.correctedAt == this.correctedAt &&
          other.requiresReview == this.requiresReview &&
          other.version == this.version &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class AttendanceRecordsCompanion extends UpdateCompanion<AttendanceRecord> {
  final Value<String> id;
  final Value<String> ownerUserId;
  final Value<String?> serverAttendanceId;
  final Value<String> businessMembershipId;
  final Value<String> businessLocationId;
  final Value<String> timezoneAtEvent;
  final Value<String> workDate;
  final Value<DateTime?> checkInReportedAt;
  final Value<DateTime?> checkInReceivedAt;
  final Value<DateTime?> checkInAt;
  final Value<String> checkInSource;
  final Value<bool> checkInTimeTrusted;
  final Value<String> checkInApprovalStatus;
  final Value<String?> checkInApprovedByUserId;
  final Value<DateTime?> checkInApprovedAt;
  final Value<String?> checkInApprovalReason;
  final Value<DateTime?> checkOutReportedAt;
  final Value<DateTime?> checkOutReceivedAt;
  final Value<DateTime?> checkOutAt;
  final Value<String?> checkOutSource;
  final Value<bool> checkOutTimeTrusted;
  final Value<String> checkOutApprovalStatus;
  final Value<String?> checkOutApprovedByUserId;
  final Value<DateTime?> checkOutApprovedAt;
  final Value<String?> checkOutApprovalReason;
  final Value<String?> recordedByUserId;
  final Value<String?> notes;
  final Value<String?> correctedByUserId;
  final Value<String?> correctionReason;
  final Value<DateTime?> correctedAt;
  final Value<bool> requiresReview;
  final Value<int> version;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const AttendanceRecordsCompanion({
    this.id = const Value.absent(),
    this.ownerUserId = const Value.absent(),
    this.serverAttendanceId = const Value.absent(),
    this.businessMembershipId = const Value.absent(),
    this.businessLocationId = const Value.absent(),
    this.timezoneAtEvent = const Value.absent(),
    this.workDate = const Value.absent(),
    this.checkInReportedAt = const Value.absent(),
    this.checkInReceivedAt = const Value.absent(),
    this.checkInAt = const Value.absent(),
    this.checkInSource = const Value.absent(),
    this.checkInTimeTrusted = const Value.absent(),
    this.checkInApprovalStatus = const Value.absent(),
    this.checkInApprovedByUserId = const Value.absent(),
    this.checkInApprovedAt = const Value.absent(),
    this.checkInApprovalReason = const Value.absent(),
    this.checkOutReportedAt = const Value.absent(),
    this.checkOutReceivedAt = const Value.absent(),
    this.checkOutAt = const Value.absent(),
    this.checkOutSource = const Value.absent(),
    this.checkOutTimeTrusted = const Value.absent(),
    this.checkOutApprovalStatus = const Value.absent(),
    this.checkOutApprovedByUserId = const Value.absent(),
    this.checkOutApprovedAt = const Value.absent(),
    this.checkOutApprovalReason = const Value.absent(),
    this.recordedByUserId = const Value.absent(),
    this.notes = const Value.absent(),
    this.correctedByUserId = const Value.absent(),
    this.correctionReason = const Value.absent(),
    this.correctedAt = const Value.absent(),
    this.requiresReview = const Value.absent(),
    this.version = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AttendanceRecordsCompanion.insert({
    required String id,
    required String ownerUserId,
    this.serverAttendanceId = const Value.absent(),
    required String businessMembershipId,
    required String businessLocationId,
    required String timezoneAtEvent,
    required String workDate,
    this.checkInReportedAt = const Value.absent(),
    this.checkInReceivedAt = const Value.absent(),
    this.checkInAt = const Value.absent(),
    required String checkInSource,
    this.checkInTimeTrusted = const Value.absent(),
    this.checkInApprovalStatus = const Value.absent(),
    this.checkInApprovedByUserId = const Value.absent(),
    this.checkInApprovedAt = const Value.absent(),
    this.checkInApprovalReason = const Value.absent(),
    this.checkOutReportedAt = const Value.absent(),
    this.checkOutReceivedAt = const Value.absent(),
    this.checkOutAt = const Value.absent(),
    this.checkOutSource = const Value.absent(),
    this.checkOutTimeTrusted = const Value.absent(),
    this.checkOutApprovalStatus = const Value.absent(),
    this.checkOutApprovedByUserId = const Value.absent(),
    this.checkOutApprovedAt = const Value.absent(),
    this.checkOutApprovalReason = const Value.absent(),
    this.recordedByUserId = const Value.absent(),
    this.notes = const Value.absent(),
    this.correctedByUserId = const Value.absent(),
    this.correctionReason = const Value.absent(),
    this.correctedAt = const Value.absent(),
    this.requiresReview = const Value.absent(),
    this.version = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       ownerUserId = Value(ownerUserId),
       businessMembershipId = Value(businessMembershipId),
       businessLocationId = Value(businessLocationId),
       timezoneAtEvent = Value(timezoneAtEvent),
       workDate = Value(workDate),
       checkInSource = Value(checkInSource),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<AttendanceRecord> custom({
    Expression<String>? id,
    Expression<String>? ownerUserId,
    Expression<String>? serverAttendanceId,
    Expression<String>? businessMembershipId,
    Expression<String>? businessLocationId,
    Expression<String>? timezoneAtEvent,
    Expression<String>? workDate,
    Expression<DateTime>? checkInReportedAt,
    Expression<DateTime>? checkInReceivedAt,
    Expression<DateTime>? checkInAt,
    Expression<String>? checkInSource,
    Expression<bool>? checkInTimeTrusted,
    Expression<String>? checkInApprovalStatus,
    Expression<String>? checkInApprovedByUserId,
    Expression<DateTime>? checkInApprovedAt,
    Expression<String>? checkInApprovalReason,
    Expression<DateTime>? checkOutReportedAt,
    Expression<DateTime>? checkOutReceivedAt,
    Expression<DateTime>? checkOutAt,
    Expression<String>? checkOutSource,
    Expression<bool>? checkOutTimeTrusted,
    Expression<String>? checkOutApprovalStatus,
    Expression<String>? checkOutApprovedByUserId,
    Expression<DateTime>? checkOutApprovedAt,
    Expression<String>? checkOutApprovalReason,
    Expression<String>? recordedByUserId,
    Expression<String>? notes,
    Expression<String>? correctedByUserId,
    Expression<String>? correctionReason,
    Expression<DateTime>? correctedAt,
    Expression<bool>? requiresReview,
    Expression<int>? version,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerUserId != null) 'owner_user_id': ownerUserId,
      if (serverAttendanceId != null)
        'server_attendance_id': serverAttendanceId,
      if (businessMembershipId != null)
        'business_membership_id': businessMembershipId,
      if (businessLocationId != null)
        'business_location_id': businessLocationId,
      if (timezoneAtEvent != null) 'timezone_at_event': timezoneAtEvent,
      if (workDate != null) 'work_date': workDate,
      if (checkInReportedAt != null) 'check_in_reported_at': checkInReportedAt,
      if (checkInReceivedAt != null) 'check_in_received_at': checkInReceivedAt,
      if (checkInAt != null) 'check_in_at': checkInAt,
      if (checkInSource != null) 'check_in_source': checkInSource,
      if (checkInTimeTrusted != null)
        'check_in_time_trusted': checkInTimeTrusted,
      if (checkInApprovalStatus != null)
        'check_in_approval_status': checkInApprovalStatus,
      if (checkInApprovedByUserId != null)
        'check_in_approved_by_user_id': checkInApprovedByUserId,
      if (checkInApprovedAt != null) 'check_in_approved_at': checkInApprovedAt,
      if (checkInApprovalReason != null)
        'check_in_approval_reason': checkInApprovalReason,
      if (checkOutReportedAt != null)
        'check_out_reported_at': checkOutReportedAt,
      if (checkOutReceivedAt != null)
        'check_out_received_at': checkOutReceivedAt,
      if (checkOutAt != null) 'check_out_at': checkOutAt,
      if (checkOutSource != null) 'check_out_source': checkOutSource,
      if (checkOutTimeTrusted != null)
        'check_out_time_trusted': checkOutTimeTrusted,
      if (checkOutApprovalStatus != null)
        'check_out_approval_status': checkOutApprovalStatus,
      if (checkOutApprovedByUserId != null)
        'check_out_approved_by_user_id': checkOutApprovedByUserId,
      if (checkOutApprovedAt != null)
        'check_out_approved_at': checkOutApprovedAt,
      if (checkOutApprovalReason != null)
        'check_out_approval_reason': checkOutApprovalReason,
      if (recordedByUserId != null) 'recorded_by_user_id': recordedByUserId,
      if (notes != null) 'notes': notes,
      if (correctedByUserId != null) 'corrected_by_user_id': correctedByUserId,
      if (correctionReason != null) 'correction_reason': correctionReason,
      if (correctedAt != null) 'corrected_at': correctedAt,
      if (requiresReview != null) 'requires_review': requiresReview,
      if (version != null) 'version': version,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AttendanceRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? ownerUserId,
    Value<String?>? serverAttendanceId,
    Value<String>? businessMembershipId,
    Value<String>? businessLocationId,
    Value<String>? timezoneAtEvent,
    Value<String>? workDate,
    Value<DateTime?>? checkInReportedAt,
    Value<DateTime?>? checkInReceivedAt,
    Value<DateTime?>? checkInAt,
    Value<String>? checkInSource,
    Value<bool>? checkInTimeTrusted,
    Value<String>? checkInApprovalStatus,
    Value<String?>? checkInApprovedByUserId,
    Value<DateTime?>? checkInApprovedAt,
    Value<String?>? checkInApprovalReason,
    Value<DateTime?>? checkOutReportedAt,
    Value<DateTime?>? checkOutReceivedAt,
    Value<DateTime?>? checkOutAt,
    Value<String?>? checkOutSource,
    Value<bool>? checkOutTimeTrusted,
    Value<String>? checkOutApprovalStatus,
    Value<String?>? checkOutApprovedByUserId,
    Value<DateTime?>? checkOutApprovedAt,
    Value<String?>? checkOutApprovalReason,
    Value<String?>? recordedByUserId,
    Value<String?>? notes,
    Value<String?>? correctedByUserId,
    Value<String?>? correctionReason,
    Value<DateTime?>? correctedAt,
    Value<bool>? requiresReview,
    Value<int>? version,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return AttendanceRecordsCompanion(
      id: id ?? this.id,
      ownerUserId: ownerUserId ?? this.ownerUserId,
      serverAttendanceId: serverAttendanceId ?? this.serverAttendanceId,
      businessMembershipId: businessMembershipId ?? this.businessMembershipId,
      businessLocationId: businessLocationId ?? this.businessLocationId,
      timezoneAtEvent: timezoneAtEvent ?? this.timezoneAtEvent,
      workDate: workDate ?? this.workDate,
      checkInReportedAt: checkInReportedAt ?? this.checkInReportedAt,
      checkInReceivedAt: checkInReceivedAt ?? this.checkInReceivedAt,
      checkInAt: checkInAt ?? this.checkInAt,
      checkInSource: checkInSource ?? this.checkInSource,
      checkInTimeTrusted: checkInTimeTrusted ?? this.checkInTimeTrusted,
      checkInApprovalStatus:
          checkInApprovalStatus ?? this.checkInApprovalStatus,
      checkInApprovedByUserId:
          checkInApprovedByUserId ?? this.checkInApprovedByUserId,
      checkInApprovedAt: checkInApprovedAt ?? this.checkInApprovedAt,
      checkInApprovalReason:
          checkInApprovalReason ?? this.checkInApprovalReason,
      checkOutReportedAt: checkOutReportedAt ?? this.checkOutReportedAt,
      checkOutReceivedAt: checkOutReceivedAt ?? this.checkOutReceivedAt,
      checkOutAt: checkOutAt ?? this.checkOutAt,
      checkOutSource: checkOutSource ?? this.checkOutSource,
      checkOutTimeTrusted: checkOutTimeTrusted ?? this.checkOutTimeTrusted,
      checkOutApprovalStatus:
          checkOutApprovalStatus ?? this.checkOutApprovalStatus,
      checkOutApprovedByUserId:
          checkOutApprovedByUserId ?? this.checkOutApprovedByUserId,
      checkOutApprovedAt: checkOutApprovedAt ?? this.checkOutApprovedAt,
      checkOutApprovalReason:
          checkOutApprovalReason ?? this.checkOutApprovalReason,
      recordedByUserId: recordedByUserId ?? this.recordedByUserId,
      notes: notes ?? this.notes,
      correctedByUserId: correctedByUserId ?? this.correctedByUserId,
      correctionReason: correctionReason ?? this.correctionReason,
      correctedAt: correctedAt ?? this.correctedAt,
      requiresReview: requiresReview ?? this.requiresReview,
      version: version ?? this.version,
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
    if (ownerUserId.present) {
      map['owner_user_id'] = Variable<String>(ownerUserId.value);
    }
    if (serverAttendanceId.present) {
      map['server_attendance_id'] = Variable<String>(serverAttendanceId.value);
    }
    if (businessMembershipId.present) {
      map['business_membership_id'] = Variable<String>(
        businessMembershipId.value,
      );
    }
    if (businessLocationId.present) {
      map['business_location_id'] = Variable<String>(businessLocationId.value);
    }
    if (timezoneAtEvent.present) {
      map['timezone_at_event'] = Variable<String>(timezoneAtEvent.value);
    }
    if (workDate.present) {
      map['work_date'] = Variable<String>(workDate.value);
    }
    if (checkInReportedAt.present) {
      map['check_in_reported_at'] = Variable<DateTime>(checkInReportedAt.value);
    }
    if (checkInReceivedAt.present) {
      map['check_in_received_at'] = Variable<DateTime>(checkInReceivedAt.value);
    }
    if (checkInAt.present) {
      map['check_in_at'] = Variable<DateTime>(checkInAt.value);
    }
    if (checkInSource.present) {
      map['check_in_source'] = Variable<String>(checkInSource.value);
    }
    if (checkInTimeTrusted.present) {
      map['check_in_time_trusted'] = Variable<bool>(checkInTimeTrusted.value);
    }
    if (checkInApprovalStatus.present) {
      map['check_in_approval_status'] = Variable<String>(
        checkInApprovalStatus.value,
      );
    }
    if (checkInApprovedByUserId.present) {
      map['check_in_approved_by_user_id'] = Variable<String>(
        checkInApprovedByUserId.value,
      );
    }
    if (checkInApprovedAt.present) {
      map['check_in_approved_at'] = Variable<DateTime>(checkInApprovedAt.value);
    }
    if (checkInApprovalReason.present) {
      map['check_in_approval_reason'] = Variable<String>(
        checkInApprovalReason.value,
      );
    }
    if (checkOutReportedAt.present) {
      map['check_out_reported_at'] = Variable<DateTime>(
        checkOutReportedAt.value,
      );
    }
    if (checkOutReceivedAt.present) {
      map['check_out_received_at'] = Variable<DateTime>(
        checkOutReceivedAt.value,
      );
    }
    if (checkOutAt.present) {
      map['check_out_at'] = Variable<DateTime>(checkOutAt.value);
    }
    if (checkOutSource.present) {
      map['check_out_source'] = Variable<String>(checkOutSource.value);
    }
    if (checkOutTimeTrusted.present) {
      map['check_out_time_trusted'] = Variable<bool>(checkOutTimeTrusted.value);
    }
    if (checkOutApprovalStatus.present) {
      map['check_out_approval_status'] = Variable<String>(
        checkOutApprovalStatus.value,
      );
    }
    if (checkOutApprovedByUserId.present) {
      map['check_out_approved_by_user_id'] = Variable<String>(
        checkOutApprovedByUserId.value,
      );
    }
    if (checkOutApprovedAt.present) {
      map['check_out_approved_at'] = Variable<DateTime>(
        checkOutApprovedAt.value,
      );
    }
    if (checkOutApprovalReason.present) {
      map['check_out_approval_reason'] = Variable<String>(
        checkOutApprovalReason.value,
      );
    }
    if (recordedByUserId.present) {
      map['recorded_by_user_id'] = Variable<String>(recordedByUserId.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (correctedByUserId.present) {
      map['corrected_by_user_id'] = Variable<String>(correctedByUserId.value);
    }
    if (correctionReason.present) {
      map['correction_reason'] = Variable<String>(correctionReason.value);
    }
    if (correctedAt.present) {
      map['corrected_at'] = Variable<DateTime>(correctedAt.value);
    }
    if (requiresReview.present) {
      map['requires_review'] = Variable<bool>(requiresReview.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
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
    return (StringBuffer('AttendanceRecordsCompanion(')
          ..write('id: $id, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('serverAttendanceId: $serverAttendanceId, ')
          ..write('businessMembershipId: $businessMembershipId, ')
          ..write('businessLocationId: $businessLocationId, ')
          ..write('timezoneAtEvent: $timezoneAtEvent, ')
          ..write('workDate: $workDate, ')
          ..write('checkInReportedAt: $checkInReportedAt, ')
          ..write('checkInReceivedAt: $checkInReceivedAt, ')
          ..write('checkInAt: $checkInAt, ')
          ..write('checkInSource: $checkInSource, ')
          ..write('checkInTimeTrusted: $checkInTimeTrusted, ')
          ..write('checkInApprovalStatus: $checkInApprovalStatus, ')
          ..write('checkInApprovedByUserId: $checkInApprovedByUserId, ')
          ..write('checkInApprovedAt: $checkInApprovedAt, ')
          ..write('checkInApprovalReason: $checkInApprovalReason, ')
          ..write('checkOutReportedAt: $checkOutReportedAt, ')
          ..write('checkOutReceivedAt: $checkOutReceivedAt, ')
          ..write('checkOutAt: $checkOutAt, ')
          ..write('checkOutSource: $checkOutSource, ')
          ..write('checkOutTimeTrusted: $checkOutTimeTrusted, ')
          ..write('checkOutApprovalStatus: $checkOutApprovalStatus, ')
          ..write('checkOutApprovedByUserId: $checkOutApprovedByUserId, ')
          ..write('checkOutApprovedAt: $checkOutApprovedAt, ')
          ..write('checkOutApprovalReason: $checkOutApprovalReason, ')
          ..write('recordedByUserId: $recordedByUserId, ')
          ..write('notes: $notes, ')
          ..write('correctedByUserId: $correctedByUserId, ')
          ..write('correctionReason: $correctionReason, ')
          ..write('correctedAt: $correctedAt, ')
          ..write('requiresReview: $requiresReview, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EmployeeLeaveRecordsTable extends EmployeeLeaveRecords
    with TableInfo<$EmployeeLeaveRecordsTable, EmployeeLeaveRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EmployeeLeaveRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerUserIdMeta = const VerificationMeta(
    'ownerUserId',
  );
  @override
  late final GeneratedColumn<String> ownerUserId = GeneratedColumn<String>(
    'owner_user_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _businessMembershipIdMeta =
      const VerificationMeta('businessMembershipId');
  @override
  late final GeneratedColumn<String> businessMembershipId =
      GeneratedColumn<String>(
        'business_membership_id',
        aliasedName,
        false,
        additionalChecks: GeneratedColumn.checkTextLength(
          minTextLength: 1,
          maxTextLength: 36,
        ),
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 30,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startsOnMeta = const VerificationMeta(
    'startsOn',
  );
  @override
  late final GeneratedColumn<String> startsOn = GeneratedColumn<String>(
    'starts_on',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 10,
      maxTextLength: 10,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endsOnMeta = const VerificationMeta('endsOn');
  @override
  late final GeneratedColumn<String> endsOn = GeneratedColumn<String>(
    'ends_on',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 10,
      maxTextLength: 10,
    ),
    type: DriftSqlType.string,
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
  static const VerificationMeta _recordedByUserIdMeta = const VerificationMeta(
    'recordedByUserId',
  );
  @override
  late final GeneratedColumn<String> recordedByUserId = GeneratedColumn<String>(
    'recorded_by_user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerUserId,
    businessMembershipId,
    type,
    startsOn,
    endsOn,
    reason,
    recordedByUserId,
    version,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'employee_leave_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<EmployeeLeaveRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_user_id')) {
      context.handle(
        _ownerUserIdMeta,
        ownerUserId.isAcceptableOrUnknown(
          data['owner_user_id']!,
          _ownerUserIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ownerUserIdMeta);
    }
    if (data.containsKey('business_membership_id')) {
      context.handle(
        _businessMembershipIdMeta,
        businessMembershipId.isAcceptableOrUnknown(
          data['business_membership_id']!,
          _businessMembershipIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_businessMembershipIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('starts_on')) {
      context.handle(
        _startsOnMeta,
        startsOn.isAcceptableOrUnknown(data['starts_on']!, _startsOnMeta),
      );
    } else if (isInserting) {
      context.missing(_startsOnMeta);
    }
    if (data.containsKey('ends_on')) {
      context.handle(
        _endsOnMeta,
        endsOn.isAcceptableOrUnknown(data['ends_on']!, _endsOnMeta),
      );
    } else if (isInserting) {
      context.missing(_endsOnMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    if (data.containsKey('recorded_by_user_id')) {
      context.handle(
        _recordedByUserIdMeta,
        recordedByUserId.isAcceptableOrUnknown(
          data['recorded_by_user_id']!,
          _recordedByUserIdMeta,
        ),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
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
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EmployeeLeaveRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EmployeeLeaveRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_user_id'],
      )!,
      businessMembershipId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}business_membership_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      startsOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}starts_on'],
      )!,
      endsOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ends_on'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      ),
      recordedByUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recorded_by_user_id'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $EmployeeLeaveRecordsTable createAlias(String alias) {
    return $EmployeeLeaveRecordsTable(attachedDatabase, alias);
  }
}

class EmployeeLeaveRecord extends DataClass
    implements Insertable<EmployeeLeaveRecord> {
  final String id;
  final String ownerUserId;
  final String businessMembershipId;
  final String type;
  final String startsOn;
  final String endsOn;
  final String? reason;
  final String? recordedByUserId;
  final int version;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const EmployeeLeaveRecord({
    required this.id,
    required this.ownerUserId,
    required this.businessMembershipId,
    required this.type,
    required this.startsOn,
    required this.endsOn,
    this.reason,
    this.recordedByUserId,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner_user_id'] = Variable<String>(ownerUserId);
    map['business_membership_id'] = Variable<String>(businessMembershipId);
    map['type'] = Variable<String>(type);
    map['starts_on'] = Variable<String>(startsOn);
    map['ends_on'] = Variable<String>(endsOn);
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(reason);
    }
    if (!nullToAbsent || recordedByUserId != null) {
      map['recorded_by_user_id'] = Variable<String>(recordedByUserId);
    }
    map['version'] = Variable<int>(version);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  EmployeeLeaveRecordsCompanion toCompanion(bool nullToAbsent) {
    return EmployeeLeaveRecordsCompanion(
      id: Value(id),
      ownerUserId: Value(ownerUserId),
      businessMembershipId: Value(businessMembershipId),
      type: Value(type),
      startsOn: Value(startsOn),
      endsOn: Value(endsOn),
      reason: reason == null && nullToAbsent
          ? const Value.absent()
          : Value(reason),
      recordedByUserId: recordedByUserId == null && nullToAbsent
          ? const Value.absent()
          : Value(recordedByUserId),
      version: Value(version),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory EmployeeLeaveRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EmployeeLeaveRecord(
      id: serializer.fromJson<String>(json['id']),
      ownerUserId: serializer.fromJson<String>(json['ownerUserId']),
      businessMembershipId: serializer.fromJson<String>(
        json['businessMembershipId'],
      ),
      type: serializer.fromJson<String>(json['type']),
      startsOn: serializer.fromJson<String>(json['startsOn']),
      endsOn: serializer.fromJson<String>(json['endsOn']),
      reason: serializer.fromJson<String?>(json['reason']),
      recordedByUserId: serializer.fromJson<String?>(json['recordedByUserId']),
      version: serializer.fromJson<int>(json['version']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'ownerUserId': serializer.toJson<String>(ownerUserId),
      'businessMembershipId': serializer.toJson<String>(businessMembershipId),
      'type': serializer.toJson<String>(type),
      'startsOn': serializer.toJson<String>(startsOn),
      'endsOn': serializer.toJson<String>(endsOn),
      'reason': serializer.toJson<String?>(reason),
      'recordedByUserId': serializer.toJson<String?>(recordedByUserId),
      'version': serializer.toJson<int>(version),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  EmployeeLeaveRecord copyWith({
    String? id,
    String? ownerUserId,
    String? businessMembershipId,
    String? type,
    String? startsOn,
    String? endsOn,
    Value<String?> reason = const Value.absent(),
    Value<String?> recordedByUserId = const Value.absent(),
    int? version,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => EmployeeLeaveRecord(
    id: id ?? this.id,
    ownerUserId: ownerUserId ?? this.ownerUserId,
    businessMembershipId: businessMembershipId ?? this.businessMembershipId,
    type: type ?? this.type,
    startsOn: startsOn ?? this.startsOn,
    endsOn: endsOn ?? this.endsOn,
    reason: reason.present ? reason.value : this.reason,
    recordedByUserId: recordedByUserId.present
        ? recordedByUserId.value
        : this.recordedByUserId,
    version: version ?? this.version,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  EmployeeLeaveRecord copyWithCompanion(EmployeeLeaveRecordsCompanion data) {
    return EmployeeLeaveRecord(
      id: data.id.present ? data.id.value : this.id,
      ownerUserId: data.ownerUserId.present
          ? data.ownerUserId.value
          : this.ownerUserId,
      businessMembershipId: data.businessMembershipId.present
          ? data.businessMembershipId.value
          : this.businessMembershipId,
      type: data.type.present ? data.type.value : this.type,
      startsOn: data.startsOn.present ? data.startsOn.value : this.startsOn,
      endsOn: data.endsOn.present ? data.endsOn.value : this.endsOn,
      reason: data.reason.present ? data.reason.value : this.reason,
      recordedByUserId: data.recordedByUserId.present
          ? data.recordedByUserId.value
          : this.recordedByUserId,
      version: data.version.present ? data.version.value : this.version,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EmployeeLeaveRecord(')
          ..write('id: $id, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('businessMembershipId: $businessMembershipId, ')
          ..write('type: $type, ')
          ..write('startsOn: $startsOn, ')
          ..write('endsOn: $endsOn, ')
          ..write('reason: $reason, ')
          ..write('recordedByUserId: $recordedByUserId, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ownerUserId,
    businessMembershipId,
    type,
    startsOn,
    endsOn,
    reason,
    recordedByUserId,
    version,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EmployeeLeaveRecord &&
          other.id == this.id &&
          other.ownerUserId == this.ownerUserId &&
          other.businessMembershipId == this.businessMembershipId &&
          other.type == this.type &&
          other.startsOn == this.startsOn &&
          other.endsOn == this.endsOn &&
          other.reason == this.reason &&
          other.recordedByUserId == this.recordedByUserId &&
          other.version == this.version &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class EmployeeLeaveRecordsCompanion
    extends UpdateCompanion<EmployeeLeaveRecord> {
  final Value<String> id;
  final Value<String> ownerUserId;
  final Value<String> businessMembershipId;
  final Value<String> type;
  final Value<String> startsOn;
  final Value<String> endsOn;
  final Value<String?> reason;
  final Value<String?> recordedByUserId;
  final Value<int> version;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const EmployeeLeaveRecordsCompanion({
    this.id = const Value.absent(),
    this.ownerUserId = const Value.absent(),
    this.businessMembershipId = const Value.absent(),
    this.type = const Value.absent(),
    this.startsOn = const Value.absent(),
    this.endsOn = const Value.absent(),
    this.reason = const Value.absent(),
    this.recordedByUserId = const Value.absent(),
    this.version = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EmployeeLeaveRecordsCompanion.insert({
    required String id,
    required String ownerUserId,
    required String businessMembershipId,
    required String type,
    required String startsOn,
    required String endsOn,
    this.reason = const Value.absent(),
    this.recordedByUserId = const Value.absent(),
    this.version = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       ownerUserId = Value(ownerUserId),
       businessMembershipId = Value(businessMembershipId),
       type = Value(type),
       startsOn = Value(startsOn),
       endsOn = Value(endsOn),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<EmployeeLeaveRecord> custom({
    Expression<String>? id,
    Expression<String>? ownerUserId,
    Expression<String>? businessMembershipId,
    Expression<String>? type,
    Expression<String>? startsOn,
    Expression<String>? endsOn,
    Expression<String>? reason,
    Expression<String>? recordedByUserId,
    Expression<int>? version,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerUserId != null) 'owner_user_id': ownerUserId,
      if (businessMembershipId != null)
        'business_membership_id': businessMembershipId,
      if (type != null) 'type': type,
      if (startsOn != null) 'starts_on': startsOn,
      if (endsOn != null) 'ends_on': endsOn,
      if (reason != null) 'reason': reason,
      if (recordedByUserId != null) 'recorded_by_user_id': recordedByUserId,
      if (version != null) 'version': version,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EmployeeLeaveRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? ownerUserId,
    Value<String>? businessMembershipId,
    Value<String>? type,
    Value<String>? startsOn,
    Value<String>? endsOn,
    Value<String?>? reason,
    Value<String?>? recordedByUserId,
    Value<int>? version,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return EmployeeLeaveRecordsCompanion(
      id: id ?? this.id,
      ownerUserId: ownerUserId ?? this.ownerUserId,
      businessMembershipId: businessMembershipId ?? this.businessMembershipId,
      type: type ?? this.type,
      startsOn: startsOn ?? this.startsOn,
      endsOn: endsOn ?? this.endsOn,
      reason: reason ?? this.reason,
      recordedByUserId: recordedByUserId ?? this.recordedByUserId,
      version: version ?? this.version,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerUserId.present) {
      map['owner_user_id'] = Variable<String>(ownerUserId.value);
    }
    if (businessMembershipId.present) {
      map['business_membership_id'] = Variable<String>(
        businessMembershipId.value,
      );
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (startsOn.present) {
      map['starts_on'] = Variable<String>(startsOn.value);
    }
    if (endsOn.present) {
      map['ends_on'] = Variable<String>(endsOn.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (recordedByUserId.present) {
      map['recorded_by_user_id'] = Variable<String>(recordedByUserId.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EmployeeLeaveRecordsCompanion(')
          ..write('id: $id, ')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('businessMembershipId: $businessMembershipId, ')
          ..write('type: $type, ')
          ..write('startsOn: $startsOn, ')
          ..write('endsOn: $endsOn, ')
          ..write('reason: $reason, ')
          ..write('recordedByUserId: $recordedByUserId, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BusinessMembershipCacheRecordsTable
    extends BusinessMembershipCacheRecords
    with
        TableInfo<
          $BusinessMembershipCacheRecordsTable,
          BusinessMembershipCacheRecord
        > {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BusinessMembershipCacheRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ownerUserIdMeta = const VerificationMeta(
    'ownerUserId',
  );
  @override
  late final GeneratedColumn<String> ownerUserId = GeneratedColumn<String>(
    'owner_user_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _businessMembershipIdMeta =
      const VerificationMeta('businessMembershipId');
  @override
  late final GeneratedColumn<String> businessMembershipId =
      GeneratedColumn<String>(
        'business_membership_id',
        aliasedName,
        false,
        additionalChecks: GeneratedColumn.checkTextLength(
          minTextLength: 1,
          maxTextLength: 36,
        ),
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _businessIdMeta = const VerificationMeta(
    'businessId',
  );
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
    'business_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 20,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleCodesJsonMeta = const VerificationMeta(
    'roleCodesJson',
  );
  @override
  late final GeneratedColumn<String> roleCodesJson = GeneratedColumn<String>(
    'role_codes_json',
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
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _usernameMeta = const VerificationMeta(
    'username',
  );
  @override
  late final GeneratedColumn<String> username = GeneratedColumn<String>(
    'username',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pinEnrolledMeta = const VerificationMeta(
    'pinEnrolled',
  );
  @override
  late final GeneratedColumn<bool> pinEnrolled = GeneratedColumn<bool>(
    'pin_enrolled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pin_enrolled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _attendancePinVersionMeta =
      const VerificationMeta('attendancePinVersion');
  @override
  late final GeneratedColumn<int> attendancePinVersion = GeneratedColumn<int>(
    'attendance_pin_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _joinedAtMeta = const VerificationMeta(
    'joinedAt',
  );
  @override
  late final GeneratedColumn<DateTime> joinedAt = GeneratedColumn<DateTime>(
    'joined_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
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
  static const VerificationMeta _cacheExpiresAtMeta = const VerificationMeta(
    'cacheExpiresAt',
  );
  @override
  late final GeneratedColumn<DateTime> cacheExpiresAt =
      GeneratedColumn<DateTime>(
        'cache_expires_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _lastSyncedAtMeta = const VerificationMeta(
    'lastSyncedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSyncedAt = GeneratedColumn<DateTime>(
    'last_synced_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    ownerUserId,
    businessMembershipId,
    userId,
    businessId,
    status,
    roleCodesJson,
    displayName,
    username,
    pinEnrolled,
    attendancePinVersion,
    joinedAt,
    version,
    cacheExpiresAt,
    lastSyncedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'business_membership_cache_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<BusinessMembershipCacheRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('owner_user_id')) {
      context.handle(
        _ownerUserIdMeta,
        ownerUserId.isAcceptableOrUnknown(
          data['owner_user_id']!,
          _ownerUserIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ownerUserIdMeta);
    }
    if (data.containsKey('business_membership_id')) {
      context.handle(
        _businessMembershipIdMeta,
        businessMembershipId.isAcceptableOrUnknown(
          data['business_membership_id']!,
          _businessMembershipIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_businessMembershipIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('business_id')) {
      context.handle(
        _businessIdMeta,
        businessId.isAcceptableOrUnknown(data['business_id']!, _businessIdMeta),
      );
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('role_codes_json')) {
      context.handle(
        _roleCodesJsonMeta,
        roleCodesJson.isAcceptableOrUnknown(
          data['role_codes_json']!,
          _roleCodesJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_roleCodesJsonMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    }
    if (data.containsKey('username')) {
      context.handle(
        _usernameMeta,
        username.isAcceptableOrUnknown(data['username']!, _usernameMeta),
      );
    }
    if (data.containsKey('pin_enrolled')) {
      context.handle(
        _pinEnrolledMeta,
        pinEnrolled.isAcceptableOrUnknown(
          data['pin_enrolled']!,
          _pinEnrolledMeta,
        ),
      );
    }
    if (data.containsKey('attendance_pin_version')) {
      context.handle(
        _attendancePinVersionMeta,
        attendancePinVersion.isAcceptableOrUnknown(
          data['attendance_pin_version']!,
          _attendancePinVersionMeta,
        ),
      );
    }
    if (data.containsKey('joined_at')) {
      context.handle(
        _joinedAtMeta,
        joinedAt.isAcceptableOrUnknown(data['joined_at']!, _joinedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_joinedAtMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('cache_expires_at')) {
      context.handle(
        _cacheExpiresAtMeta,
        cacheExpiresAt.isAcceptableOrUnknown(
          data['cache_expires_at']!,
          _cacheExpiresAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_cacheExpiresAtMeta);
    }
    if (data.containsKey('last_synced_at')) {
      context.handle(
        _lastSyncedAtMeta,
        lastSyncedAt.isAcceptableOrUnknown(
          data['last_synced_at']!,
          _lastSyncedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastSyncedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ownerUserId, businessMembershipId};
  @override
  BusinessMembershipCacheRecord map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BusinessMembershipCacheRecord(
      ownerUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_user_id'],
      )!,
      businessMembershipId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}business_membership_id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      businessId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}business_id'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      roleCodesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role_codes_json'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      ),
      username: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}username'],
      ),
      pinEnrolled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pin_enrolled'],
      )!,
      attendancePinVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attendance_pin_version'],
      )!,
      joinedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}joined_at'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      cacheExpiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cache_expires_at'],
      )!,
      lastSyncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_synced_at'],
      )!,
    );
  }

  @override
  $BusinessMembershipCacheRecordsTable createAlias(String alias) {
    return $BusinessMembershipCacheRecordsTable(attachedDatabase, alias);
  }
}

class BusinessMembershipCacheRecord extends DataClass
    implements Insertable<BusinessMembershipCacheRecord> {
  final String ownerUserId;
  final String businessMembershipId;
  final String userId;
  final String businessId;

  /// No default: missing authorization data must remain unknown, not active.
  final String status;
  final String roleCodesJson;
  final String? displayName;
  final String? username;
  final bool pinEnrolled;
  final int attendancePinVersion;
  final DateTime joinedAt;
  final int version;
  final DateTime cacheExpiresAt;
  final DateTime lastSyncedAt;
  const BusinessMembershipCacheRecord({
    required this.ownerUserId,
    required this.businessMembershipId,
    required this.userId,
    required this.businessId,
    required this.status,
    required this.roleCodesJson,
    this.displayName,
    this.username,
    required this.pinEnrolled,
    required this.attendancePinVersion,
    required this.joinedAt,
    required this.version,
    required this.cacheExpiresAt,
    required this.lastSyncedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['owner_user_id'] = Variable<String>(ownerUserId);
    map['business_membership_id'] = Variable<String>(businessMembershipId);
    map['user_id'] = Variable<String>(userId);
    map['business_id'] = Variable<String>(businessId);
    map['status'] = Variable<String>(status);
    map['role_codes_json'] = Variable<String>(roleCodesJson);
    if (!nullToAbsent || displayName != null) {
      map['display_name'] = Variable<String>(displayName);
    }
    if (!nullToAbsent || username != null) {
      map['username'] = Variable<String>(username);
    }
    map['pin_enrolled'] = Variable<bool>(pinEnrolled);
    map['attendance_pin_version'] = Variable<int>(attendancePinVersion);
    map['joined_at'] = Variable<DateTime>(joinedAt);
    map['version'] = Variable<int>(version);
    map['cache_expires_at'] = Variable<DateTime>(cacheExpiresAt);
    map['last_synced_at'] = Variable<DateTime>(lastSyncedAt);
    return map;
  }

  BusinessMembershipCacheRecordsCompanion toCompanion(bool nullToAbsent) {
    return BusinessMembershipCacheRecordsCompanion(
      ownerUserId: Value(ownerUserId),
      businessMembershipId: Value(businessMembershipId),
      userId: Value(userId),
      businessId: Value(businessId),
      status: Value(status),
      roleCodesJson: Value(roleCodesJson),
      displayName: displayName == null && nullToAbsent
          ? const Value.absent()
          : Value(displayName),
      username: username == null && nullToAbsent
          ? const Value.absent()
          : Value(username),
      pinEnrolled: Value(pinEnrolled),
      attendancePinVersion: Value(attendancePinVersion),
      joinedAt: Value(joinedAt),
      version: Value(version),
      cacheExpiresAt: Value(cacheExpiresAt),
      lastSyncedAt: Value(lastSyncedAt),
    );
  }

  factory BusinessMembershipCacheRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BusinessMembershipCacheRecord(
      ownerUserId: serializer.fromJson<String>(json['ownerUserId']),
      businessMembershipId: serializer.fromJson<String>(
        json['businessMembershipId'],
      ),
      userId: serializer.fromJson<String>(json['userId']),
      businessId: serializer.fromJson<String>(json['businessId']),
      status: serializer.fromJson<String>(json['status']),
      roleCodesJson: serializer.fromJson<String>(json['roleCodesJson']),
      displayName: serializer.fromJson<String?>(json['displayName']),
      username: serializer.fromJson<String?>(json['username']),
      pinEnrolled: serializer.fromJson<bool>(json['pinEnrolled']),
      attendancePinVersion: serializer.fromJson<int>(
        json['attendancePinVersion'],
      ),
      joinedAt: serializer.fromJson<DateTime>(json['joinedAt']),
      version: serializer.fromJson<int>(json['version']),
      cacheExpiresAt: serializer.fromJson<DateTime>(json['cacheExpiresAt']),
      lastSyncedAt: serializer.fromJson<DateTime>(json['lastSyncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ownerUserId': serializer.toJson<String>(ownerUserId),
      'businessMembershipId': serializer.toJson<String>(businessMembershipId),
      'userId': serializer.toJson<String>(userId),
      'businessId': serializer.toJson<String>(businessId),
      'status': serializer.toJson<String>(status),
      'roleCodesJson': serializer.toJson<String>(roleCodesJson),
      'displayName': serializer.toJson<String?>(displayName),
      'username': serializer.toJson<String?>(username),
      'pinEnrolled': serializer.toJson<bool>(pinEnrolled),
      'attendancePinVersion': serializer.toJson<int>(attendancePinVersion),
      'joinedAt': serializer.toJson<DateTime>(joinedAt),
      'version': serializer.toJson<int>(version),
      'cacheExpiresAt': serializer.toJson<DateTime>(cacheExpiresAt),
      'lastSyncedAt': serializer.toJson<DateTime>(lastSyncedAt),
    };
  }

  BusinessMembershipCacheRecord copyWith({
    String? ownerUserId,
    String? businessMembershipId,
    String? userId,
    String? businessId,
    String? status,
    String? roleCodesJson,
    Value<String?> displayName = const Value.absent(),
    Value<String?> username = const Value.absent(),
    bool? pinEnrolled,
    int? attendancePinVersion,
    DateTime? joinedAt,
    int? version,
    DateTime? cacheExpiresAt,
    DateTime? lastSyncedAt,
  }) => BusinessMembershipCacheRecord(
    ownerUserId: ownerUserId ?? this.ownerUserId,
    businessMembershipId: businessMembershipId ?? this.businessMembershipId,
    userId: userId ?? this.userId,
    businessId: businessId ?? this.businessId,
    status: status ?? this.status,
    roleCodesJson: roleCodesJson ?? this.roleCodesJson,
    displayName: displayName.present ? displayName.value : this.displayName,
    username: username.present ? username.value : this.username,
    pinEnrolled: pinEnrolled ?? this.pinEnrolled,
    attendancePinVersion: attendancePinVersion ?? this.attendancePinVersion,
    joinedAt: joinedAt ?? this.joinedAt,
    version: version ?? this.version,
    cacheExpiresAt: cacheExpiresAt ?? this.cacheExpiresAt,
    lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
  );
  BusinessMembershipCacheRecord copyWithCompanion(
    BusinessMembershipCacheRecordsCompanion data,
  ) {
    return BusinessMembershipCacheRecord(
      ownerUserId: data.ownerUserId.present
          ? data.ownerUserId.value
          : this.ownerUserId,
      businessMembershipId: data.businessMembershipId.present
          ? data.businessMembershipId.value
          : this.businessMembershipId,
      userId: data.userId.present ? data.userId.value : this.userId,
      businessId: data.businessId.present
          ? data.businessId.value
          : this.businessId,
      status: data.status.present ? data.status.value : this.status,
      roleCodesJson: data.roleCodesJson.present
          ? data.roleCodesJson.value
          : this.roleCodesJson,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      username: data.username.present ? data.username.value : this.username,
      pinEnrolled: data.pinEnrolled.present
          ? data.pinEnrolled.value
          : this.pinEnrolled,
      attendancePinVersion: data.attendancePinVersion.present
          ? data.attendancePinVersion.value
          : this.attendancePinVersion,
      joinedAt: data.joinedAt.present ? data.joinedAt.value : this.joinedAt,
      version: data.version.present ? data.version.value : this.version,
      cacheExpiresAt: data.cacheExpiresAt.present
          ? data.cacheExpiresAt.value
          : this.cacheExpiresAt,
      lastSyncedAt: data.lastSyncedAt.present
          ? data.lastSyncedAt.value
          : this.lastSyncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BusinessMembershipCacheRecord(')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('businessMembershipId: $businessMembershipId, ')
          ..write('userId: $userId, ')
          ..write('businessId: $businessId, ')
          ..write('status: $status, ')
          ..write('roleCodesJson: $roleCodesJson, ')
          ..write('displayName: $displayName, ')
          ..write('username: $username, ')
          ..write('pinEnrolled: $pinEnrolled, ')
          ..write('attendancePinVersion: $attendancePinVersion, ')
          ..write('joinedAt: $joinedAt, ')
          ..write('version: $version, ')
          ..write('cacheExpiresAt: $cacheExpiresAt, ')
          ..write('lastSyncedAt: $lastSyncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    ownerUserId,
    businessMembershipId,
    userId,
    businessId,
    status,
    roleCodesJson,
    displayName,
    username,
    pinEnrolled,
    attendancePinVersion,
    joinedAt,
    version,
    cacheExpiresAt,
    lastSyncedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BusinessMembershipCacheRecord &&
          other.ownerUserId == this.ownerUserId &&
          other.businessMembershipId == this.businessMembershipId &&
          other.userId == this.userId &&
          other.businessId == this.businessId &&
          other.status == this.status &&
          other.roleCodesJson == this.roleCodesJson &&
          other.displayName == this.displayName &&
          other.username == this.username &&
          other.pinEnrolled == this.pinEnrolled &&
          other.attendancePinVersion == this.attendancePinVersion &&
          other.joinedAt == this.joinedAt &&
          other.version == this.version &&
          other.cacheExpiresAt == this.cacheExpiresAt &&
          other.lastSyncedAt == this.lastSyncedAt);
}

class BusinessMembershipCacheRecordsCompanion
    extends UpdateCompanion<BusinessMembershipCacheRecord> {
  final Value<String> ownerUserId;
  final Value<String> businessMembershipId;
  final Value<String> userId;
  final Value<String> businessId;
  final Value<String> status;
  final Value<String> roleCodesJson;
  final Value<String?> displayName;
  final Value<String?> username;
  final Value<bool> pinEnrolled;
  final Value<int> attendancePinVersion;
  final Value<DateTime> joinedAt;
  final Value<int> version;
  final Value<DateTime> cacheExpiresAt;
  final Value<DateTime> lastSyncedAt;
  final Value<int> rowid;
  const BusinessMembershipCacheRecordsCompanion({
    this.ownerUserId = const Value.absent(),
    this.businessMembershipId = const Value.absent(),
    this.userId = const Value.absent(),
    this.businessId = const Value.absent(),
    this.status = const Value.absent(),
    this.roleCodesJson = const Value.absent(),
    this.displayName = const Value.absent(),
    this.username = const Value.absent(),
    this.pinEnrolled = const Value.absent(),
    this.attendancePinVersion = const Value.absent(),
    this.joinedAt = const Value.absent(),
    this.version = const Value.absent(),
    this.cacheExpiresAt = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BusinessMembershipCacheRecordsCompanion.insert({
    required String ownerUserId,
    required String businessMembershipId,
    required String userId,
    required String businessId,
    required String status,
    required String roleCodesJson,
    this.displayName = const Value.absent(),
    this.username = const Value.absent(),
    this.pinEnrolled = const Value.absent(),
    this.attendancePinVersion = const Value.absent(),
    required DateTime joinedAt,
    this.version = const Value.absent(),
    required DateTime cacheExpiresAt,
    required DateTime lastSyncedAt,
    this.rowid = const Value.absent(),
  }) : ownerUserId = Value(ownerUserId),
       businessMembershipId = Value(businessMembershipId),
       userId = Value(userId),
       businessId = Value(businessId),
       status = Value(status),
       roleCodesJson = Value(roleCodesJson),
       joinedAt = Value(joinedAt),
       cacheExpiresAt = Value(cacheExpiresAt),
       lastSyncedAt = Value(lastSyncedAt);
  static Insertable<BusinessMembershipCacheRecord> custom({
    Expression<String>? ownerUserId,
    Expression<String>? businessMembershipId,
    Expression<String>? userId,
    Expression<String>? businessId,
    Expression<String>? status,
    Expression<String>? roleCodesJson,
    Expression<String>? displayName,
    Expression<String>? username,
    Expression<bool>? pinEnrolled,
    Expression<int>? attendancePinVersion,
    Expression<DateTime>? joinedAt,
    Expression<int>? version,
    Expression<DateTime>? cacheExpiresAt,
    Expression<DateTime>? lastSyncedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ownerUserId != null) 'owner_user_id': ownerUserId,
      if (businessMembershipId != null)
        'business_membership_id': businessMembershipId,
      if (userId != null) 'user_id': userId,
      if (businessId != null) 'business_id': businessId,
      if (status != null) 'status': status,
      if (roleCodesJson != null) 'role_codes_json': roleCodesJson,
      if (displayName != null) 'display_name': displayName,
      if (username != null) 'username': username,
      if (pinEnrolled != null) 'pin_enrolled': pinEnrolled,
      if (attendancePinVersion != null)
        'attendance_pin_version': attendancePinVersion,
      if (joinedAt != null) 'joined_at': joinedAt,
      if (version != null) 'version': version,
      if (cacheExpiresAt != null) 'cache_expires_at': cacheExpiresAt,
      if (lastSyncedAt != null) 'last_synced_at': lastSyncedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BusinessMembershipCacheRecordsCompanion copyWith({
    Value<String>? ownerUserId,
    Value<String>? businessMembershipId,
    Value<String>? userId,
    Value<String>? businessId,
    Value<String>? status,
    Value<String>? roleCodesJson,
    Value<String?>? displayName,
    Value<String?>? username,
    Value<bool>? pinEnrolled,
    Value<int>? attendancePinVersion,
    Value<DateTime>? joinedAt,
    Value<int>? version,
    Value<DateTime>? cacheExpiresAt,
    Value<DateTime>? lastSyncedAt,
    Value<int>? rowid,
  }) {
    return BusinessMembershipCacheRecordsCompanion(
      ownerUserId: ownerUserId ?? this.ownerUserId,
      businessMembershipId: businessMembershipId ?? this.businessMembershipId,
      userId: userId ?? this.userId,
      businessId: businessId ?? this.businessId,
      status: status ?? this.status,
      roleCodesJson: roleCodesJson ?? this.roleCodesJson,
      displayName: displayName ?? this.displayName,
      username: username ?? this.username,
      pinEnrolled: pinEnrolled ?? this.pinEnrolled,
      attendancePinVersion: attendancePinVersion ?? this.attendancePinVersion,
      joinedAt: joinedAt ?? this.joinedAt,
      version: version ?? this.version,
      cacheExpiresAt: cacheExpiresAt ?? this.cacheExpiresAt,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ownerUserId.present) {
      map['owner_user_id'] = Variable<String>(ownerUserId.value);
    }
    if (businessMembershipId.present) {
      map['business_membership_id'] = Variable<String>(
        businessMembershipId.value,
      );
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (roleCodesJson.present) {
      map['role_codes_json'] = Variable<String>(roleCodesJson.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (username.present) {
      map['username'] = Variable<String>(username.value);
    }
    if (pinEnrolled.present) {
      map['pin_enrolled'] = Variable<bool>(pinEnrolled.value);
    }
    if (attendancePinVersion.present) {
      map['attendance_pin_version'] = Variable<int>(attendancePinVersion.value);
    }
    if (joinedAt.present) {
      map['joined_at'] = Variable<DateTime>(joinedAt.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (cacheExpiresAt.present) {
      map['cache_expires_at'] = Variable<DateTime>(cacheExpiresAt.value);
    }
    if (lastSyncedAt.present) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BusinessMembershipCacheRecordsCompanion(')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('businessMembershipId: $businessMembershipId, ')
          ..write('userId: $userId, ')
          ..write('businessId: $businessId, ')
          ..write('status: $status, ')
          ..write('roleCodesJson: $roleCodesJson, ')
          ..write('displayName: $displayName, ')
          ..write('username: $username, ')
          ..write('pinEnrolled: $pinEnrolled, ')
          ..write('attendancePinVersion: $attendancePinVersion, ')
          ..write('joinedAt: $joinedAt, ')
          ..write('version: $version, ')
          ..write('cacheExpiresAt: $cacheExpiresAt, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BusinessLocationCacheRecordsTable extends BusinessLocationCacheRecords
    with
        TableInfo<
          $BusinessLocationCacheRecordsTable,
          BusinessLocationCacheRecord
        > {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BusinessLocationCacheRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ownerUserIdMeta = const VerificationMeta(
    'ownerUserId',
  );
  @override
  late final GeneratedColumn<String> ownerUserId = GeneratedColumn<String>(
    'owner_user_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _businessIdMeta = const VerificationMeta(
    'businessId',
  );
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
    'business_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _locationIdMeta = const VerificationMeta(
    'locationId',
  );
  @override
  late final GeneratedColumn<String> locationId = GeneratedColumn<String>(
    'location_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timezoneMeta = const VerificationMeta(
    'timezone',
  );
  @override
  late final GeneratedColumn<String> timezone = GeneratedColumn<String>(
    'timezone',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 64,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _cacheExpiresAtMeta = const VerificationMeta(
    'cacheExpiresAt',
  );
  @override
  late final GeneratedColumn<DateTime> cacheExpiresAt =
      GeneratedColumn<DateTime>(
        'cache_expires_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _lastSyncedAtMeta = const VerificationMeta(
    'lastSyncedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSyncedAt = GeneratedColumn<DateTime>(
    'last_synced_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    ownerUserId,
    businessId,
    locationId,
    timezone,
    name,
    version,
    cacheExpiresAt,
    lastSyncedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'business_location_cache_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<BusinessLocationCacheRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('owner_user_id')) {
      context.handle(
        _ownerUserIdMeta,
        ownerUserId.isAcceptableOrUnknown(
          data['owner_user_id']!,
          _ownerUserIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ownerUserIdMeta);
    }
    if (data.containsKey('business_id')) {
      context.handle(
        _businessIdMeta,
        businessId.isAcceptableOrUnknown(data['business_id']!, _businessIdMeta),
      );
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('location_id')) {
      context.handle(
        _locationIdMeta,
        locationId.isAcceptableOrUnknown(data['location_id']!, _locationIdMeta),
      );
    } else if (isInserting) {
      context.missing(_locationIdMeta);
    }
    if (data.containsKey('timezone')) {
      context.handle(
        _timezoneMeta,
        timezone.isAcceptableOrUnknown(data['timezone']!, _timezoneMeta),
      );
    } else if (isInserting) {
      context.missing(_timezoneMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('cache_expires_at')) {
      context.handle(
        _cacheExpiresAtMeta,
        cacheExpiresAt.isAcceptableOrUnknown(
          data['cache_expires_at']!,
          _cacheExpiresAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_cacheExpiresAtMeta);
    }
    if (data.containsKey('last_synced_at')) {
      context.handle(
        _lastSyncedAtMeta,
        lastSyncedAt.isAcceptableOrUnknown(
          data['last_synced_at']!,
          _lastSyncedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastSyncedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ownerUserId, businessId};
  @override
  BusinessLocationCacheRecord map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BusinessLocationCacheRecord(
      ownerUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_user_id'],
      )!,
      businessId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}business_id'],
      )!,
      locationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location_id'],
      )!,
      timezone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}timezone'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      cacheExpiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cache_expires_at'],
      )!,
      lastSyncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_synced_at'],
      )!,
    );
  }

  @override
  $BusinessLocationCacheRecordsTable createAlias(String alias) {
    return $BusinessLocationCacheRecordsTable(attachedDatabase, alias);
  }
}

class BusinessLocationCacheRecord extends DataClass
    implements Insertable<BusinessLocationCacheRecord> {
  final String ownerUserId;
  final String businessId;
  final String locationId;

  /// No default: an unknown timezone must block time-sensitive attendance.
  final String timezone;
  final String name;
  final int version;
  final DateTime cacheExpiresAt;
  final DateTime lastSyncedAt;
  const BusinessLocationCacheRecord({
    required this.ownerUserId,
    required this.businessId,
    required this.locationId,
    required this.timezone,
    required this.name,
    required this.version,
    required this.cacheExpiresAt,
    required this.lastSyncedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['owner_user_id'] = Variable<String>(ownerUserId);
    map['business_id'] = Variable<String>(businessId);
    map['location_id'] = Variable<String>(locationId);
    map['timezone'] = Variable<String>(timezone);
    map['name'] = Variable<String>(name);
    map['version'] = Variable<int>(version);
    map['cache_expires_at'] = Variable<DateTime>(cacheExpiresAt);
    map['last_synced_at'] = Variable<DateTime>(lastSyncedAt);
    return map;
  }

  BusinessLocationCacheRecordsCompanion toCompanion(bool nullToAbsent) {
    return BusinessLocationCacheRecordsCompanion(
      ownerUserId: Value(ownerUserId),
      businessId: Value(businessId),
      locationId: Value(locationId),
      timezone: Value(timezone),
      name: Value(name),
      version: Value(version),
      cacheExpiresAt: Value(cacheExpiresAt),
      lastSyncedAt: Value(lastSyncedAt),
    );
  }

  factory BusinessLocationCacheRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BusinessLocationCacheRecord(
      ownerUserId: serializer.fromJson<String>(json['ownerUserId']),
      businessId: serializer.fromJson<String>(json['businessId']),
      locationId: serializer.fromJson<String>(json['locationId']),
      timezone: serializer.fromJson<String>(json['timezone']),
      name: serializer.fromJson<String>(json['name']),
      version: serializer.fromJson<int>(json['version']),
      cacheExpiresAt: serializer.fromJson<DateTime>(json['cacheExpiresAt']),
      lastSyncedAt: serializer.fromJson<DateTime>(json['lastSyncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ownerUserId': serializer.toJson<String>(ownerUserId),
      'businessId': serializer.toJson<String>(businessId),
      'locationId': serializer.toJson<String>(locationId),
      'timezone': serializer.toJson<String>(timezone),
      'name': serializer.toJson<String>(name),
      'version': serializer.toJson<int>(version),
      'cacheExpiresAt': serializer.toJson<DateTime>(cacheExpiresAt),
      'lastSyncedAt': serializer.toJson<DateTime>(lastSyncedAt),
    };
  }

  BusinessLocationCacheRecord copyWith({
    String? ownerUserId,
    String? businessId,
    String? locationId,
    String? timezone,
    String? name,
    int? version,
    DateTime? cacheExpiresAt,
    DateTime? lastSyncedAt,
  }) => BusinessLocationCacheRecord(
    ownerUserId: ownerUserId ?? this.ownerUserId,
    businessId: businessId ?? this.businessId,
    locationId: locationId ?? this.locationId,
    timezone: timezone ?? this.timezone,
    name: name ?? this.name,
    version: version ?? this.version,
    cacheExpiresAt: cacheExpiresAt ?? this.cacheExpiresAt,
    lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
  );
  BusinessLocationCacheRecord copyWithCompanion(
    BusinessLocationCacheRecordsCompanion data,
  ) {
    return BusinessLocationCacheRecord(
      ownerUserId: data.ownerUserId.present
          ? data.ownerUserId.value
          : this.ownerUserId,
      businessId: data.businessId.present
          ? data.businessId.value
          : this.businessId,
      locationId: data.locationId.present
          ? data.locationId.value
          : this.locationId,
      timezone: data.timezone.present ? data.timezone.value : this.timezone,
      name: data.name.present ? data.name.value : this.name,
      version: data.version.present ? data.version.value : this.version,
      cacheExpiresAt: data.cacheExpiresAt.present
          ? data.cacheExpiresAt.value
          : this.cacheExpiresAt,
      lastSyncedAt: data.lastSyncedAt.present
          ? data.lastSyncedAt.value
          : this.lastSyncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BusinessLocationCacheRecord(')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('businessId: $businessId, ')
          ..write('locationId: $locationId, ')
          ..write('timezone: $timezone, ')
          ..write('name: $name, ')
          ..write('version: $version, ')
          ..write('cacheExpiresAt: $cacheExpiresAt, ')
          ..write('lastSyncedAt: $lastSyncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    ownerUserId,
    businessId,
    locationId,
    timezone,
    name,
    version,
    cacheExpiresAt,
    lastSyncedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BusinessLocationCacheRecord &&
          other.ownerUserId == this.ownerUserId &&
          other.businessId == this.businessId &&
          other.locationId == this.locationId &&
          other.timezone == this.timezone &&
          other.name == this.name &&
          other.version == this.version &&
          other.cacheExpiresAt == this.cacheExpiresAt &&
          other.lastSyncedAt == this.lastSyncedAt);
}

class BusinessLocationCacheRecordsCompanion
    extends UpdateCompanion<BusinessLocationCacheRecord> {
  final Value<String> ownerUserId;
  final Value<String> businessId;
  final Value<String> locationId;
  final Value<String> timezone;
  final Value<String> name;
  final Value<int> version;
  final Value<DateTime> cacheExpiresAt;
  final Value<DateTime> lastSyncedAt;
  final Value<int> rowid;
  const BusinessLocationCacheRecordsCompanion({
    this.ownerUserId = const Value.absent(),
    this.businessId = const Value.absent(),
    this.locationId = const Value.absent(),
    this.timezone = const Value.absent(),
    this.name = const Value.absent(),
    this.version = const Value.absent(),
    this.cacheExpiresAt = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BusinessLocationCacheRecordsCompanion.insert({
    required String ownerUserId,
    required String businessId,
    required String locationId,
    required String timezone,
    required String name,
    this.version = const Value.absent(),
    required DateTime cacheExpiresAt,
    required DateTime lastSyncedAt,
    this.rowid = const Value.absent(),
  }) : ownerUserId = Value(ownerUserId),
       businessId = Value(businessId),
       locationId = Value(locationId),
       timezone = Value(timezone),
       name = Value(name),
       cacheExpiresAt = Value(cacheExpiresAt),
       lastSyncedAt = Value(lastSyncedAt);
  static Insertable<BusinessLocationCacheRecord> custom({
    Expression<String>? ownerUserId,
    Expression<String>? businessId,
    Expression<String>? locationId,
    Expression<String>? timezone,
    Expression<String>? name,
    Expression<int>? version,
    Expression<DateTime>? cacheExpiresAt,
    Expression<DateTime>? lastSyncedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ownerUserId != null) 'owner_user_id': ownerUserId,
      if (businessId != null) 'business_id': businessId,
      if (locationId != null) 'location_id': locationId,
      if (timezone != null) 'timezone': timezone,
      if (name != null) 'name': name,
      if (version != null) 'version': version,
      if (cacheExpiresAt != null) 'cache_expires_at': cacheExpiresAt,
      if (lastSyncedAt != null) 'last_synced_at': lastSyncedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BusinessLocationCacheRecordsCompanion copyWith({
    Value<String>? ownerUserId,
    Value<String>? businessId,
    Value<String>? locationId,
    Value<String>? timezone,
    Value<String>? name,
    Value<int>? version,
    Value<DateTime>? cacheExpiresAt,
    Value<DateTime>? lastSyncedAt,
    Value<int>? rowid,
  }) {
    return BusinessLocationCacheRecordsCompanion(
      ownerUserId: ownerUserId ?? this.ownerUserId,
      businessId: businessId ?? this.businessId,
      locationId: locationId ?? this.locationId,
      timezone: timezone ?? this.timezone,
      name: name ?? this.name,
      version: version ?? this.version,
      cacheExpiresAt: cacheExpiresAt ?? this.cacheExpiresAt,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ownerUserId.present) {
      map['owner_user_id'] = Variable<String>(ownerUserId.value);
    }
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (locationId.present) {
      map['location_id'] = Variable<String>(locationId.value);
    }
    if (timezone.present) {
      map['timezone'] = Variable<String>(timezone.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (cacheExpiresAt.present) {
      map['cache_expires_at'] = Variable<DateTime>(cacheExpiresAt.value);
    }
    if (lastSyncedAt.present) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BusinessLocationCacheRecordsCompanion(')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('businessId: $businessId, ')
          ..write('locationId: $locationId, ')
          ..write('timezone: $timezone, ')
          ..write('name: $name, ')
          ..write('version: $version, ')
          ..write('cacheExpiresAt: $cacheExpiresAt, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OrderRecipientRecordsTable extends OrderRecipientRecords
    with TableInfo<$OrderRecipientRecordsTable, OrderRecipientRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OrderRecipientRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _orderIdMeta = const VerificationMeta(
    'orderId',
  );
  @override
  late final GeneratedColumn<String> orderId = GeneratedColumn<String>(
    'order_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _supplierIdMeta = const VerificationMeta(
    'supplierId',
  );
  @override
  late final GeneratedColumn<String> supplierId = GeneratedColumn<String>(
    'supplier_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _supplierNameMeta = const VerificationMeta(
    'supplierName',
  );
  @override
  late final GeneratedColumn<String> supplierName = GeneratedColumn<String>(
    'supplier_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [orderId, supplierId, supplierName];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'order_recipient_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<OrderRecipientRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('order_id')) {
      context.handle(
        _orderIdMeta,
        orderId.isAcceptableOrUnknown(data['order_id']!, _orderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIdMeta);
    }
    if (data.containsKey('supplier_id')) {
      context.handle(
        _supplierIdMeta,
        supplierId.isAcceptableOrUnknown(data['supplier_id']!, _supplierIdMeta),
      );
    } else if (isInserting) {
      context.missing(_supplierIdMeta);
    }
    if (data.containsKey('supplier_name')) {
      context.handle(
        _supplierNameMeta,
        supplierName.isAcceptableOrUnknown(
          data['supplier_name']!,
          _supplierNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_supplierNameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {orderId, supplierId};
  @override
  OrderRecipientRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OrderRecipientRecord(
      orderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}order_id'],
      )!,
      supplierId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}supplier_id'],
      )!,
      supplierName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}supplier_name'],
      )!,
    );
  }

  @override
  $OrderRecipientRecordsTable createAlias(String alias) {
    return $OrderRecipientRecordsTable(attachedDatabase, alias);
  }
}

class OrderRecipientRecord extends DataClass
    implements Insertable<OrderRecipientRecord> {
  final String orderId;
  final String supplierId;
  final String supplierName;
  const OrderRecipientRecord({
    required this.orderId,
    required this.supplierId,
    required this.supplierName,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['order_id'] = Variable<String>(orderId);
    map['supplier_id'] = Variable<String>(supplierId);
    map['supplier_name'] = Variable<String>(supplierName);
    return map;
  }

  OrderRecipientRecordsCompanion toCompanion(bool nullToAbsent) {
    return OrderRecipientRecordsCompanion(
      orderId: Value(orderId),
      supplierId: Value(supplierId),
      supplierName: Value(supplierName),
    );
  }

  factory OrderRecipientRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OrderRecipientRecord(
      orderId: serializer.fromJson<String>(json['orderId']),
      supplierId: serializer.fromJson<String>(json['supplierId']),
      supplierName: serializer.fromJson<String>(json['supplierName']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'orderId': serializer.toJson<String>(orderId),
      'supplierId': serializer.toJson<String>(supplierId),
      'supplierName': serializer.toJson<String>(supplierName),
    };
  }

  OrderRecipientRecord copyWith({
    String? orderId,
    String? supplierId,
    String? supplierName,
  }) => OrderRecipientRecord(
    orderId: orderId ?? this.orderId,
    supplierId: supplierId ?? this.supplierId,
    supplierName: supplierName ?? this.supplierName,
  );
  OrderRecipientRecord copyWithCompanion(OrderRecipientRecordsCompanion data) {
    return OrderRecipientRecord(
      orderId: data.orderId.present ? data.orderId.value : this.orderId,
      supplierId: data.supplierId.present
          ? data.supplierId.value
          : this.supplierId,
      supplierName: data.supplierName.present
          ? data.supplierName.value
          : this.supplierName,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OrderRecipientRecord(')
          ..write('orderId: $orderId, ')
          ..write('supplierId: $supplierId, ')
          ..write('supplierName: $supplierName')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(orderId, supplierId, supplierName);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OrderRecipientRecord &&
          other.orderId == this.orderId &&
          other.supplierId == this.supplierId &&
          other.supplierName == this.supplierName);
}

class OrderRecipientRecordsCompanion
    extends UpdateCompanion<OrderRecipientRecord> {
  final Value<String> orderId;
  final Value<String> supplierId;
  final Value<String> supplierName;
  final Value<int> rowid;
  const OrderRecipientRecordsCompanion({
    this.orderId = const Value.absent(),
    this.supplierId = const Value.absent(),
    this.supplierName = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OrderRecipientRecordsCompanion.insert({
    required String orderId,
    required String supplierId,
    required String supplierName,
    this.rowid = const Value.absent(),
  }) : orderId = Value(orderId),
       supplierId = Value(supplierId),
       supplierName = Value(supplierName);
  static Insertable<OrderRecipientRecord> custom({
    Expression<String>? orderId,
    Expression<String>? supplierId,
    Expression<String>? supplierName,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (orderId != null) 'order_id': orderId,
      if (supplierId != null) 'supplier_id': supplierId,
      if (supplierName != null) 'supplier_name': supplierName,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OrderRecipientRecordsCompanion copyWith({
    Value<String>? orderId,
    Value<String>? supplierId,
    Value<String>? supplierName,
    Value<int>? rowid,
  }) {
    return OrderRecipientRecordsCompanion(
      orderId: orderId ?? this.orderId,
      supplierId: supplierId ?? this.supplierId,
      supplierName: supplierName ?? this.supplierName,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (orderId.present) {
      map['order_id'] = Variable<String>(orderId.value);
    }
    if (supplierId.present) {
      map['supplier_id'] = Variable<String>(supplierId.value);
    }
    if (supplierName.present) {
      map['supplier_name'] = Variable<String>(supplierName.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OrderRecipientRecordsCompanion(')
          ..write('orderId: $orderId, ')
          ..write('supplierId: $supplierId, ')
          ..write('supplierName: $supplierName, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AttendanceRestoreEventsTable extends AttendanceRestoreEvents
    with TableInfo<$AttendanceRestoreEventsTable, AttendanceRestoreEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttendanceRestoreEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ownerUserIdMeta = const VerificationMeta(
    'ownerUserId',
  );
  @override
  late final GeneratedColumn<String> ownerUserId = GeneratedColumn<String>(
    'owner_user_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _businessIdMeta = const VerificationMeta(
    'businessId',
  );
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
    'business_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverEventIdMeta = const VerificationMeta(
    'serverEventId',
  );
  @override
  late final GeneratedColumn<String> serverEventId = GeneratedColumn<String>(
    'server_event_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sequenceMeta = const VerificationMeta(
    'sequence',
  );
  @override
  late final GeneratedColumn<int> sequence = GeneratedColumn<int>(
    'sequence',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idempotencyKeyMeta = const VerificationMeta(
    'idempotencyKey',
  );
  @override
  late final GeneratedColumn<String> idempotencyKey = GeneratedColumn<String>(
    'idempotency_key',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _clientAttendanceIdMeta =
      const VerificationMeta('clientAttendanceId');
  @override
  late final GeneratedColumn<String> clientAttendanceId =
      GeneratedColumn<String>(
        'client_attendance_id',
        aliasedName,
        false,
        additionalChecks: GeneratedColumn.checkTextLength(
          minTextLength: 1,
          maxTextLength: 36,
        ),
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _businessMembershipIdMeta =
      const VerificationMeta('businessMembershipId');
  @override
  late final GeneratedColumn<String> businessMembershipId =
      GeneratedColumn<String>(
        'business_membership_id',
        aliasedName,
        false,
        additionalChecks: GeneratedColumn.checkTextLength(
          minTextLength: 1,
          maxTextLength: 36,
        ),
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _businessLocationIdMeta =
      const VerificationMeta('businessLocationId');
  @override
  late final GeneratedColumn<String> businessLocationId =
      GeneratedColumn<String>(
        'business_location_id',
        aliasedName,
        false,
        additionalChecks: GeneratedColumn.checkTextLength(
          minTextLength: 1,
          maxTextLength: 36,
        ),
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _timezoneAtEventMeta = const VerificationMeta(
    'timezoneAtEvent',
  );
  @override
  late final GeneratedColumn<String> timezoneAtEvent = GeneratedColumn<String>(
    'timezone_at_event',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 64,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workDateMeta = const VerificationMeta(
    'workDate',
  );
  @override
  late final GeneratedColumn<String> workDate = GeneratedColumn<String>(
    'work_date',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 10,
      maxTextLength: 10,
    ),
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
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 16,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reportedAtMeta = const VerificationMeta(
    'reportedAt',
  );
  @override
  late final GeneratedColumn<DateTime> reportedAt = GeneratedColumn<DateTime>(
    'reported_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 20,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadSha256Meta = const VerificationMeta(
    'payloadSha256',
  );
  @override
  late final GeneratedColumn<String> payloadSha256 = GeneratedColumn<String>(
    'payload_sha256',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 64,
      maxTextLength: 64,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _acceptedVersionMeta = const VerificationMeta(
    'acceptedVersion',
  );
  @override
  late final GeneratedColumn<int> acceptedVersion = GeneratedColumn<int>(
    'accepted_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _acceptedAtMeta = const VerificationMeta(
    'acceptedAt',
  );
  @override
  late final GeneratedColumn<DateTime> acceptedAt = GeneratedColumn<DateTime>(
    'accepted_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverAttendanceIdAtAcceptMeta =
      const VerificationMeta('serverAttendanceIdAtAccept');
  @override
  late final GeneratedColumn<String> serverAttendanceIdAtAccept =
      GeneratedColumn<String>(
        'server_attendance_id_at_accept',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _attendanceRecordIdMeta =
      const VerificationMeta('attendanceRecordId');
  @override
  late final GeneratedColumn<String> attendanceRecordId =
      GeneratedColumn<String>(
        'attendance_record_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    ownerUserId,
    businessId,
    serverEventId,
    sequence,
    idempotencyKey,
    clientAttendanceId,
    businessMembershipId,
    businessLocationId,
    timezoneAtEvent,
    workDate,
    operation,
    reportedAt,
    source,
    payloadSha256,
    acceptedVersion,
    acceptedAt,
    serverAttendanceIdAtAccept,
    attendanceRecordId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attendance_restore_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<AttendanceRestoreEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('owner_user_id')) {
      context.handle(
        _ownerUserIdMeta,
        ownerUserId.isAcceptableOrUnknown(
          data['owner_user_id']!,
          _ownerUserIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ownerUserIdMeta);
    }
    if (data.containsKey('business_id')) {
      context.handle(
        _businessIdMeta,
        businessId.isAcceptableOrUnknown(data['business_id']!, _businessIdMeta),
      );
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('server_event_id')) {
      context.handle(
        _serverEventIdMeta,
        serverEventId.isAcceptableOrUnknown(
          data['server_event_id']!,
          _serverEventIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_serverEventIdMeta);
    }
    if (data.containsKey('sequence')) {
      context.handle(
        _sequenceMeta,
        sequence.isAcceptableOrUnknown(data['sequence']!, _sequenceMeta),
      );
    } else if (isInserting) {
      context.missing(_sequenceMeta);
    }
    if (data.containsKey('idempotency_key')) {
      context.handle(
        _idempotencyKeyMeta,
        idempotencyKey.isAcceptableOrUnknown(
          data['idempotency_key']!,
          _idempotencyKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_idempotencyKeyMeta);
    }
    if (data.containsKey('client_attendance_id')) {
      context.handle(
        _clientAttendanceIdMeta,
        clientAttendanceId.isAcceptableOrUnknown(
          data['client_attendance_id']!,
          _clientAttendanceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_clientAttendanceIdMeta);
    }
    if (data.containsKey('business_membership_id')) {
      context.handle(
        _businessMembershipIdMeta,
        businessMembershipId.isAcceptableOrUnknown(
          data['business_membership_id']!,
          _businessMembershipIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_businessMembershipIdMeta);
    }
    if (data.containsKey('business_location_id')) {
      context.handle(
        _businessLocationIdMeta,
        businessLocationId.isAcceptableOrUnknown(
          data['business_location_id']!,
          _businessLocationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_businessLocationIdMeta);
    }
    if (data.containsKey('timezone_at_event')) {
      context.handle(
        _timezoneAtEventMeta,
        timezoneAtEvent.isAcceptableOrUnknown(
          data['timezone_at_event']!,
          _timezoneAtEventMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_timezoneAtEventMeta);
    }
    if (data.containsKey('work_date')) {
      context.handle(
        _workDateMeta,
        workDate.isAcceptableOrUnknown(data['work_date']!, _workDateMeta),
      );
    } else if (isInserting) {
      context.missing(_workDateMeta);
    }
    if (data.containsKey('operation')) {
      context.handle(
        _operationMeta,
        operation.isAcceptableOrUnknown(data['operation']!, _operationMeta),
      );
    } else if (isInserting) {
      context.missing(_operationMeta);
    }
    if (data.containsKey('reported_at')) {
      context.handle(
        _reportedAtMeta,
        reportedAt.isAcceptableOrUnknown(data['reported_at']!, _reportedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_reportedAtMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('payload_sha256')) {
      context.handle(
        _payloadSha256Meta,
        payloadSha256.isAcceptableOrUnknown(
          data['payload_sha256']!,
          _payloadSha256Meta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadSha256Meta);
    }
    if (data.containsKey('accepted_version')) {
      context.handle(
        _acceptedVersionMeta,
        acceptedVersion.isAcceptableOrUnknown(
          data['accepted_version']!,
          _acceptedVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_acceptedVersionMeta);
    }
    if (data.containsKey('accepted_at')) {
      context.handle(
        _acceptedAtMeta,
        acceptedAt.isAcceptableOrUnknown(data['accepted_at']!, _acceptedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_acceptedAtMeta);
    }
    if (data.containsKey('server_attendance_id_at_accept')) {
      context.handle(
        _serverAttendanceIdAtAcceptMeta,
        serverAttendanceIdAtAccept.isAcceptableOrUnknown(
          data['server_attendance_id_at_accept']!,
          _serverAttendanceIdAtAcceptMeta,
        ),
      );
    }
    if (data.containsKey('attendance_record_id')) {
      context.handle(
        _attendanceRecordIdMeta,
        attendanceRecordId.isAcceptableOrUnknown(
          data['attendance_record_id']!,
          _attendanceRecordIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ownerUserId, serverEventId};
  @override
  AttendanceRestoreEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AttendanceRestoreEvent(
      ownerUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_user_id'],
      )!,
      businessId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}business_id'],
      )!,
      serverEventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_event_id'],
      )!,
      sequence: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sequence'],
      )!,
      idempotencyKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idempotency_key'],
      )!,
      clientAttendanceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client_attendance_id'],
      )!,
      businessMembershipId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}business_membership_id'],
      )!,
      businessLocationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}business_location_id'],
      )!,
      timezoneAtEvent: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}timezone_at_event'],
      )!,
      workDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}work_date'],
      )!,
      operation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation'],
      )!,
      reportedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}reported_at'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      payloadSha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_sha256'],
      )!,
      acceptedVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}accepted_version'],
      )!,
      acceptedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}accepted_at'],
      )!,
      serverAttendanceIdAtAccept: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_attendance_id_at_accept'],
      ),
      attendanceRecordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attendance_record_id'],
      ),
    );
  }

  @override
  $AttendanceRestoreEventsTable createAlias(String alias) {
    return $AttendanceRestoreEventsTable(attachedDatabase, alias);
  }
}

class AttendanceRestoreEvent extends DataClass
    implements Insertable<AttendanceRestoreEvent> {
  final String ownerUserId;
  final String businessId;
  final String serverEventId;
  final int sequence;
  final String idempotencyKey;
  final String clientAttendanceId;
  final String businessMembershipId;
  final String businessLocationId;
  final String timezoneAtEvent;
  final String workDate;
  final String operation;
  final DateTime reportedAt;
  final String source;
  final String payloadSha256;
  final int acceptedVersion;
  final DateTime acceptedAt;
  final String? serverAttendanceIdAtAccept;
  final String? attendanceRecordId;
  const AttendanceRestoreEvent({
    required this.ownerUserId,
    required this.businessId,
    required this.serverEventId,
    required this.sequence,
    required this.idempotencyKey,
    required this.clientAttendanceId,
    required this.businessMembershipId,
    required this.businessLocationId,
    required this.timezoneAtEvent,
    required this.workDate,
    required this.operation,
    required this.reportedAt,
    required this.source,
    required this.payloadSha256,
    required this.acceptedVersion,
    required this.acceptedAt,
    this.serverAttendanceIdAtAccept,
    this.attendanceRecordId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['owner_user_id'] = Variable<String>(ownerUserId);
    map['business_id'] = Variable<String>(businessId);
    map['server_event_id'] = Variable<String>(serverEventId);
    map['sequence'] = Variable<int>(sequence);
    map['idempotency_key'] = Variable<String>(idempotencyKey);
    map['client_attendance_id'] = Variable<String>(clientAttendanceId);
    map['business_membership_id'] = Variable<String>(businessMembershipId);
    map['business_location_id'] = Variable<String>(businessLocationId);
    map['timezone_at_event'] = Variable<String>(timezoneAtEvent);
    map['work_date'] = Variable<String>(workDate);
    map['operation'] = Variable<String>(operation);
    map['reported_at'] = Variable<DateTime>(reportedAt);
    map['source'] = Variable<String>(source);
    map['payload_sha256'] = Variable<String>(payloadSha256);
    map['accepted_version'] = Variable<int>(acceptedVersion);
    map['accepted_at'] = Variable<DateTime>(acceptedAt);
    if (!nullToAbsent || serverAttendanceIdAtAccept != null) {
      map['server_attendance_id_at_accept'] = Variable<String>(
        serverAttendanceIdAtAccept,
      );
    }
    if (!nullToAbsent || attendanceRecordId != null) {
      map['attendance_record_id'] = Variable<String>(attendanceRecordId);
    }
    return map;
  }

  AttendanceRestoreEventsCompanion toCompanion(bool nullToAbsent) {
    return AttendanceRestoreEventsCompanion(
      ownerUserId: Value(ownerUserId),
      businessId: Value(businessId),
      serverEventId: Value(serverEventId),
      sequence: Value(sequence),
      idempotencyKey: Value(idempotencyKey),
      clientAttendanceId: Value(clientAttendanceId),
      businessMembershipId: Value(businessMembershipId),
      businessLocationId: Value(businessLocationId),
      timezoneAtEvent: Value(timezoneAtEvent),
      workDate: Value(workDate),
      operation: Value(operation),
      reportedAt: Value(reportedAt),
      source: Value(source),
      payloadSha256: Value(payloadSha256),
      acceptedVersion: Value(acceptedVersion),
      acceptedAt: Value(acceptedAt),
      serverAttendanceIdAtAccept:
          serverAttendanceIdAtAccept == null && nullToAbsent
          ? const Value.absent()
          : Value(serverAttendanceIdAtAccept),
      attendanceRecordId: attendanceRecordId == null && nullToAbsent
          ? const Value.absent()
          : Value(attendanceRecordId),
    );
  }

  factory AttendanceRestoreEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AttendanceRestoreEvent(
      ownerUserId: serializer.fromJson<String>(json['ownerUserId']),
      businessId: serializer.fromJson<String>(json['businessId']),
      serverEventId: serializer.fromJson<String>(json['serverEventId']),
      sequence: serializer.fromJson<int>(json['sequence']),
      idempotencyKey: serializer.fromJson<String>(json['idempotencyKey']),
      clientAttendanceId: serializer.fromJson<String>(
        json['clientAttendanceId'],
      ),
      businessMembershipId: serializer.fromJson<String>(
        json['businessMembershipId'],
      ),
      businessLocationId: serializer.fromJson<String>(
        json['businessLocationId'],
      ),
      timezoneAtEvent: serializer.fromJson<String>(json['timezoneAtEvent']),
      workDate: serializer.fromJson<String>(json['workDate']),
      operation: serializer.fromJson<String>(json['operation']),
      reportedAt: serializer.fromJson<DateTime>(json['reportedAt']),
      source: serializer.fromJson<String>(json['source']),
      payloadSha256: serializer.fromJson<String>(json['payloadSha256']),
      acceptedVersion: serializer.fromJson<int>(json['acceptedVersion']),
      acceptedAt: serializer.fromJson<DateTime>(json['acceptedAt']),
      serverAttendanceIdAtAccept: serializer.fromJson<String?>(
        json['serverAttendanceIdAtAccept'],
      ),
      attendanceRecordId: serializer.fromJson<String?>(
        json['attendanceRecordId'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ownerUserId': serializer.toJson<String>(ownerUserId),
      'businessId': serializer.toJson<String>(businessId),
      'serverEventId': serializer.toJson<String>(serverEventId),
      'sequence': serializer.toJson<int>(sequence),
      'idempotencyKey': serializer.toJson<String>(idempotencyKey),
      'clientAttendanceId': serializer.toJson<String>(clientAttendanceId),
      'businessMembershipId': serializer.toJson<String>(businessMembershipId),
      'businessLocationId': serializer.toJson<String>(businessLocationId),
      'timezoneAtEvent': serializer.toJson<String>(timezoneAtEvent),
      'workDate': serializer.toJson<String>(workDate),
      'operation': serializer.toJson<String>(operation),
      'reportedAt': serializer.toJson<DateTime>(reportedAt),
      'source': serializer.toJson<String>(source),
      'payloadSha256': serializer.toJson<String>(payloadSha256),
      'acceptedVersion': serializer.toJson<int>(acceptedVersion),
      'acceptedAt': serializer.toJson<DateTime>(acceptedAt),
      'serverAttendanceIdAtAccept': serializer.toJson<String?>(
        serverAttendanceIdAtAccept,
      ),
      'attendanceRecordId': serializer.toJson<String?>(attendanceRecordId),
    };
  }

  AttendanceRestoreEvent copyWith({
    String? ownerUserId,
    String? businessId,
    String? serverEventId,
    int? sequence,
    String? idempotencyKey,
    String? clientAttendanceId,
    String? businessMembershipId,
    String? businessLocationId,
    String? timezoneAtEvent,
    String? workDate,
    String? operation,
    DateTime? reportedAt,
    String? source,
    String? payloadSha256,
    int? acceptedVersion,
    DateTime? acceptedAt,
    Value<String?> serverAttendanceIdAtAccept = const Value.absent(),
    Value<String?> attendanceRecordId = const Value.absent(),
  }) => AttendanceRestoreEvent(
    ownerUserId: ownerUserId ?? this.ownerUserId,
    businessId: businessId ?? this.businessId,
    serverEventId: serverEventId ?? this.serverEventId,
    sequence: sequence ?? this.sequence,
    idempotencyKey: idempotencyKey ?? this.idempotencyKey,
    clientAttendanceId: clientAttendanceId ?? this.clientAttendanceId,
    businessMembershipId: businessMembershipId ?? this.businessMembershipId,
    businessLocationId: businessLocationId ?? this.businessLocationId,
    timezoneAtEvent: timezoneAtEvent ?? this.timezoneAtEvent,
    workDate: workDate ?? this.workDate,
    operation: operation ?? this.operation,
    reportedAt: reportedAt ?? this.reportedAt,
    source: source ?? this.source,
    payloadSha256: payloadSha256 ?? this.payloadSha256,
    acceptedVersion: acceptedVersion ?? this.acceptedVersion,
    acceptedAt: acceptedAt ?? this.acceptedAt,
    serverAttendanceIdAtAccept: serverAttendanceIdAtAccept.present
        ? serverAttendanceIdAtAccept.value
        : this.serverAttendanceIdAtAccept,
    attendanceRecordId: attendanceRecordId.present
        ? attendanceRecordId.value
        : this.attendanceRecordId,
  );
  AttendanceRestoreEvent copyWithCompanion(
    AttendanceRestoreEventsCompanion data,
  ) {
    return AttendanceRestoreEvent(
      ownerUserId: data.ownerUserId.present
          ? data.ownerUserId.value
          : this.ownerUserId,
      businessId: data.businessId.present
          ? data.businessId.value
          : this.businessId,
      serverEventId: data.serverEventId.present
          ? data.serverEventId.value
          : this.serverEventId,
      sequence: data.sequence.present ? data.sequence.value : this.sequence,
      idempotencyKey: data.idempotencyKey.present
          ? data.idempotencyKey.value
          : this.idempotencyKey,
      clientAttendanceId: data.clientAttendanceId.present
          ? data.clientAttendanceId.value
          : this.clientAttendanceId,
      businessMembershipId: data.businessMembershipId.present
          ? data.businessMembershipId.value
          : this.businessMembershipId,
      businessLocationId: data.businessLocationId.present
          ? data.businessLocationId.value
          : this.businessLocationId,
      timezoneAtEvent: data.timezoneAtEvent.present
          ? data.timezoneAtEvent.value
          : this.timezoneAtEvent,
      workDate: data.workDate.present ? data.workDate.value : this.workDate,
      operation: data.operation.present ? data.operation.value : this.operation,
      reportedAt: data.reportedAt.present
          ? data.reportedAt.value
          : this.reportedAt,
      source: data.source.present ? data.source.value : this.source,
      payloadSha256: data.payloadSha256.present
          ? data.payloadSha256.value
          : this.payloadSha256,
      acceptedVersion: data.acceptedVersion.present
          ? data.acceptedVersion.value
          : this.acceptedVersion,
      acceptedAt: data.acceptedAt.present
          ? data.acceptedAt.value
          : this.acceptedAt,
      serverAttendanceIdAtAccept: data.serverAttendanceIdAtAccept.present
          ? data.serverAttendanceIdAtAccept.value
          : this.serverAttendanceIdAtAccept,
      attendanceRecordId: data.attendanceRecordId.present
          ? data.attendanceRecordId.value
          : this.attendanceRecordId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AttendanceRestoreEvent(')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('businessId: $businessId, ')
          ..write('serverEventId: $serverEventId, ')
          ..write('sequence: $sequence, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('clientAttendanceId: $clientAttendanceId, ')
          ..write('businessMembershipId: $businessMembershipId, ')
          ..write('businessLocationId: $businessLocationId, ')
          ..write('timezoneAtEvent: $timezoneAtEvent, ')
          ..write('workDate: $workDate, ')
          ..write('operation: $operation, ')
          ..write('reportedAt: $reportedAt, ')
          ..write('source: $source, ')
          ..write('payloadSha256: $payloadSha256, ')
          ..write('acceptedVersion: $acceptedVersion, ')
          ..write('acceptedAt: $acceptedAt, ')
          ..write('serverAttendanceIdAtAccept: $serverAttendanceIdAtAccept, ')
          ..write('attendanceRecordId: $attendanceRecordId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    ownerUserId,
    businessId,
    serverEventId,
    sequence,
    idempotencyKey,
    clientAttendanceId,
    businessMembershipId,
    businessLocationId,
    timezoneAtEvent,
    workDate,
    operation,
    reportedAt,
    source,
    payloadSha256,
    acceptedVersion,
    acceptedAt,
    serverAttendanceIdAtAccept,
    attendanceRecordId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AttendanceRestoreEvent &&
          other.ownerUserId == this.ownerUserId &&
          other.businessId == this.businessId &&
          other.serverEventId == this.serverEventId &&
          other.sequence == this.sequence &&
          other.idempotencyKey == this.idempotencyKey &&
          other.clientAttendanceId == this.clientAttendanceId &&
          other.businessMembershipId == this.businessMembershipId &&
          other.businessLocationId == this.businessLocationId &&
          other.timezoneAtEvent == this.timezoneAtEvent &&
          other.workDate == this.workDate &&
          other.operation == this.operation &&
          other.reportedAt == this.reportedAt &&
          other.source == this.source &&
          other.payloadSha256 == this.payloadSha256 &&
          other.acceptedVersion == this.acceptedVersion &&
          other.acceptedAt == this.acceptedAt &&
          other.serverAttendanceIdAtAccept == this.serverAttendanceIdAtAccept &&
          other.attendanceRecordId == this.attendanceRecordId);
}

class AttendanceRestoreEventsCompanion
    extends UpdateCompanion<AttendanceRestoreEvent> {
  final Value<String> ownerUserId;
  final Value<String> businessId;
  final Value<String> serverEventId;
  final Value<int> sequence;
  final Value<String> idempotencyKey;
  final Value<String> clientAttendanceId;
  final Value<String> businessMembershipId;
  final Value<String> businessLocationId;
  final Value<String> timezoneAtEvent;
  final Value<String> workDate;
  final Value<String> operation;
  final Value<DateTime> reportedAt;
  final Value<String> source;
  final Value<String> payloadSha256;
  final Value<int> acceptedVersion;
  final Value<DateTime> acceptedAt;
  final Value<String?> serverAttendanceIdAtAccept;
  final Value<String?> attendanceRecordId;
  final Value<int> rowid;
  const AttendanceRestoreEventsCompanion({
    this.ownerUserId = const Value.absent(),
    this.businessId = const Value.absent(),
    this.serverEventId = const Value.absent(),
    this.sequence = const Value.absent(),
    this.idempotencyKey = const Value.absent(),
    this.clientAttendanceId = const Value.absent(),
    this.businessMembershipId = const Value.absent(),
    this.businessLocationId = const Value.absent(),
    this.timezoneAtEvent = const Value.absent(),
    this.workDate = const Value.absent(),
    this.operation = const Value.absent(),
    this.reportedAt = const Value.absent(),
    this.source = const Value.absent(),
    this.payloadSha256 = const Value.absent(),
    this.acceptedVersion = const Value.absent(),
    this.acceptedAt = const Value.absent(),
    this.serverAttendanceIdAtAccept = const Value.absent(),
    this.attendanceRecordId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AttendanceRestoreEventsCompanion.insert({
    required String ownerUserId,
    required String businessId,
    required String serverEventId,
    required int sequence,
    required String idempotencyKey,
    required String clientAttendanceId,
    required String businessMembershipId,
    required String businessLocationId,
    required String timezoneAtEvent,
    required String workDate,
    required String operation,
    required DateTime reportedAt,
    required String source,
    required String payloadSha256,
    required int acceptedVersion,
    required DateTime acceptedAt,
    this.serverAttendanceIdAtAccept = const Value.absent(),
    this.attendanceRecordId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : ownerUserId = Value(ownerUserId),
       businessId = Value(businessId),
       serverEventId = Value(serverEventId),
       sequence = Value(sequence),
       idempotencyKey = Value(idempotencyKey),
       clientAttendanceId = Value(clientAttendanceId),
       businessMembershipId = Value(businessMembershipId),
       businessLocationId = Value(businessLocationId),
       timezoneAtEvent = Value(timezoneAtEvent),
       workDate = Value(workDate),
       operation = Value(operation),
       reportedAt = Value(reportedAt),
       source = Value(source),
       payloadSha256 = Value(payloadSha256),
       acceptedVersion = Value(acceptedVersion),
       acceptedAt = Value(acceptedAt);
  static Insertable<AttendanceRestoreEvent> custom({
    Expression<String>? ownerUserId,
    Expression<String>? businessId,
    Expression<String>? serverEventId,
    Expression<int>? sequence,
    Expression<String>? idempotencyKey,
    Expression<String>? clientAttendanceId,
    Expression<String>? businessMembershipId,
    Expression<String>? businessLocationId,
    Expression<String>? timezoneAtEvent,
    Expression<String>? workDate,
    Expression<String>? operation,
    Expression<DateTime>? reportedAt,
    Expression<String>? source,
    Expression<String>? payloadSha256,
    Expression<int>? acceptedVersion,
    Expression<DateTime>? acceptedAt,
    Expression<String>? serverAttendanceIdAtAccept,
    Expression<String>? attendanceRecordId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ownerUserId != null) 'owner_user_id': ownerUserId,
      if (businessId != null) 'business_id': businessId,
      if (serverEventId != null) 'server_event_id': serverEventId,
      if (sequence != null) 'sequence': sequence,
      if (idempotencyKey != null) 'idempotency_key': idempotencyKey,
      if (clientAttendanceId != null)
        'client_attendance_id': clientAttendanceId,
      if (businessMembershipId != null)
        'business_membership_id': businessMembershipId,
      if (businessLocationId != null)
        'business_location_id': businessLocationId,
      if (timezoneAtEvent != null) 'timezone_at_event': timezoneAtEvent,
      if (workDate != null) 'work_date': workDate,
      if (operation != null) 'operation': operation,
      if (reportedAt != null) 'reported_at': reportedAt,
      if (source != null) 'source': source,
      if (payloadSha256 != null) 'payload_sha256': payloadSha256,
      if (acceptedVersion != null) 'accepted_version': acceptedVersion,
      if (acceptedAt != null) 'accepted_at': acceptedAt,
      if (serverAttendanceIdAtAccept != null)
        'server_attendance_id_at_accept': serverAttendanceIdAtAccept,
      if (attendanceRecordId != null)
        'attendance_record_id': attendanceRecordId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AttendanceRestoreEventsCompanion copyWith({
    Value<String>? ownerUserId,
    Value<String>? businessId,
    Value<String>? serverEventId,
    Value<int>? sequence,
    Value<String>? idempotencyKey,
    Value<String>? clientAttendanceId,
    Value<String>? businessMembershipId,
    Value<String>? businessLocationId,
    Value<String>? timezoneAtEvent,
    Value<String>? workDate,
    Value<String>? operation,
    Value<DateTime>? reportedAt,
    Value<String>? source,
    Value<String>? payloadSha256,
    Value<int>? acceptedVersion,
    Value<DateTime>? acceptedAt,
    Value<String?>? serverAttendanceIdAtAccept,
    Value<String?>? attendanceRecordId,
    Value<int>? rowid,
  }) {
    return AttendanceRestoreEventsCompanion(
      ownerUserId: ownerUserId ?? this.ownerUserId,
      businessId: businessId ?? this.businessId,
      serverEventId: serverEventId ?? this.serverEventId,
      sequence: sequence ?? this.sequence,
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      clientAttendanceId: clientAttendanceId ?? this.clientAttendanceId,
      businessMembershipId: businessMembershipId ?? this.businessMembershipId,
      businessLocationId: businessLocationId ?? this.businessLocationId,
      timezoneAtEvent: timezoneAtEvent ?? this.timezoneAtEvent,
      workDate: workDate ?? this.workDate,
      operation: operation ?? this.operation,
      reportedAt: reportedAt ?? this.reportedAt,
      source: source ?? this.source,
      payloadSha256: payloadSha256 ?? this.payloadSha256,
      acceptedVersion: acceptedVersion ?? this.acceptedVersion,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      serverAttendanceIdAtAccept:
          serverAttendanceIdAtAccept ?? this.serverAttendanceIdAtAccept,
      attendanceRecordId: attendanceRecordId ?? this.attendanceRecordId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ownerUserId.present) {
      map['owner_user_id'] = Variable<String>(ownerUserId.value);
    }
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (serverEventId.present) {
      map['server_event_id'] = Variable<String>(serverEventId.value);
    }
    if (sequence.present) {
      map['sequence'] = Variable<int>(sequence.value);
    }
    if (idempotencyKey.present) {
      map['idempotency_key'] = Variable<String>(idempotencyKey.value);
    }
    if (clientAttendanceId.present) {
      map['client_attendance_id'] = Variable<String>(clientAttendanceId.value);
    }
    if (businessMembershipId.present) {
      map['business_membership_id'] = Variable<String>(
        businessMembershipId.value,
      );
    }
    if (businessLocationId.present) {
      map['business_location_id'] = Variable<String>(businessLocationId.value);
    }
    if (timezoneAtEvent.present) {
      map['timezone_at_event'] = Variable<String>(timezoneAtEvent.value);
    }
    if (workDate.present) {
      map['work_date'] = Variable<String>(workDate.value);
    }
    if (operation.present) {
      map['operation'] = Variable<String>(operation.value);
    }
    if (reportedAt.present) {
      map['reported_at'] = Variable<DateTime>(reportedAt.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (payloadSha256.present) {
      map['payload_sha256'] = Variable<String>(payloadSha256.value);
    }
    if (acceptedVersion.present) {
      map['accepted_version'] = Variable<int>(acceptedVersion.value);
    }
    if (acceptedAt.present) {
      map['accepted_at'] = Variable<DateTime>(acceptedAt.value);
    }
    if (serverAttendanceIdAtAccept.present) {
      map['server_attendance_id_at_accept'] = Variable<String>(
        serverAttendanceIdAtAccept.value,
      );
    }
    if (attendanceRecordId.present) {
      map['attendance_record_id'] = Variable<String>(attendanceRecordId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttendanceRestoreEventsCompanion(')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('businessId: $businessId, ')
          ..write('serverEventId: $serverEventId, ')
          ..write('sequence: $sequence, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('clientAttendanceId: $clientAttendanceId, ')
          ..write('businessMembershipId: $businessMembershipId, ')
          ..write('businessLocationId: $businessLocationId, ')
          ..write('timezoneAtEvent: $timezoneAtEvent, ')
          ..write('workDate: $workDate, ')
          ..write('operation: $operation, ')
          ..write('reportedAt: $reportedAt, ')
          ..write('source: $source, ')
          ..write('payloadSha256: $payloadSha256, ')
          ..write('acceptedVersion: $acceptedVersion, ')
          ..write('acceptedAt: $acceptedAt, ')
          ..write('serverAttendanceIdAtAccept: $serverAttendanceIdAtAccept, ')
          ..write('attendanceRecordId: $attendanceRecordId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AttendanceRestoreProgressRecordsTable
    extends AttendanceRestoreProgressRecords
    with
        TableInfo<
          $AttendanceRestoreProgressRecordsTable,
          AttendanceRestoreProgressRecord
        > {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttendanceRestoreProgressRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ownerUserIdMeta = const VerificationMeta(
    'ownerUserId',
  );
  @override
  late final GeneratedColumn<String> ownerUserId = GeneratedColumn<String>(
    'owner_user_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _businessIdMeta = const VerificationMeta(
    'businessId',
  );
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
    'business_id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 24,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nextCursorMeta = const VerificationMeta(
    'nextCursor',
  );
  @override
  late final GeneratedColumn<String> nextCursor = GeneratedColumn<String>(
    'next_cursor',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pagesImportedMeta = const VerificationMeta(
    'pagesImported',
  );
  @override
  late final GeneratedColumn<int> pagesImported = GeneratedColumn<int>(
    'pages_imported',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _eventsImportedMeta = const VerificationMeta(
    'eventsImported',
  );
  @override
  late final GeneratedColumn<int> eventsImported = GeneratedColumn<int>(
    'events_imported',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _pendingRecordsMeta = const VerificationMeta(
    'pendingRecords',
  );
  @override
  late final GeneratedColumn<int> pendingRecords = GeneratedColumn<int>(
    'pending_records',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _collisionsMeta = const VerificationMeta(
    'collisions',
  );
  @override
  late final GeneratedColumn<int> collisions = GeneratedColumn<int>(
    'collisions',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _unsupportedLegacyMeta = const VerificationMeta(
    'unsupportedLegacy',
  );
  @override
  late final GeneratedColumn<int> unsupportedLegacy = GeneratedColumn<int>(
    'unsupported_legacy',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _unlinkedEventsMeta = const VerificationMeta(
    'unlinkedEvents',
  );
  @override
  late final GeneratedColumn<int> unlinkedEvents = GeneratedColumn<int>(
    'unlinked_events',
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
  @override
  List<GeneratedColumn> get $columns => [
    ownerUserId,
    businessId,
    status,
    nextCursor,
    pagesImported,
    eventsImported,
    pendingRecords,
    collisions,
    unsupportedLegacy,
    unlinkedEvents,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attendance_restore_progress_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<AttendanceRestoreProgressRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('owner_user_id')) {
      context.handle(
        _ownerUserIdMeta,
        ownerUserId.isAcceptableOrUnknown(
          data['owner_user_id']!,
          _ownerUserIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ownerUserIdMeta);
    }
    if (data.containsKey('business_id')) {
      context.handle(
        _businessIdMeta,
        businessId.isAcceptableOrUnknown(data['business_id']!, _businessIdMeta),
      );
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('next_cursor')) {
      context.handle(
        _nextCursorMeta,
        nextCursor.isAcceptableOrUnknown(data['next_cursor']!, _nextCursorMeta),
      );
    }
    if (data.containsKey('pages_imported')) {
      context.handle(
        _pagesImportedMeta,
        pagesImported.isAcceptableOrUnknown(
          data['pages_imported']!,
          _pagesImportedMeta,
        ),
      );
    }
    if (data.containsKey('events_imported')) {
      context.handle(
        _eventsImportedMeta,
        eventsImported.isAcceptableOrUnknown(
          data['events_imported']!,
          _eventsImportedMeta,
        ),
      );
    }
    if (data.containsKey('pending_records')) {
      context.handle(
        _pendingRecordsMeta,
        pendingRecords.isAcceptableOrUnknown(
          data['pending_records']!,
          _pendingRecordsMeta,
        ),
      );
    }
    if (data.containsKey('collisions')) {
      context.handle(
        _collisionsMeta,
        collisions.isAcceptableOrUnknown(data['collisions']!, _collisionsMeta),
      );
    }
    if (data.containsKey('unsupported_legacy')) {
      context.handle(
        _unsupportedLegacyMeta,
        unsupportedLegacy.isAcceptableOrUnknown(
          data['unsupported_legacy']!,
          _unsupportedLegacyMeta,
        ),
      );
    }
    if (data.containsKey('unlinked_events')) {
      context.handle(
        _unlinkedEventsMeta,
        unlinkedEvents.isAcceptableOrUnknown(
          data['unlinked_events']!,
          _unlinkedEventsMeta,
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ownerUserId, businessId};
  @override
  AttendanceRestoreProgressRecord map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AttendanceRestoreProgressRecord(
      ownerUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_user_id'],
      )!,
      businessId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}business_id'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      nextCursor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}next_cursor'],
      ),
      pagesImported: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pages_imported'],
      )!,
      eventsImported: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}events_imported'],
      )!,
      pendingRecords: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pending_records'],
      )!,
      collisions: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}collisions'],
      )!,
      unsupportedLegacy: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unsupported_legacy'],
      )!,
      unlinkedEvents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unlinked_events'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AttendanceRestoreProgressRecordsTable createAlias(String alias) {
    return $AttendanceRestoreProgressRecordsTable(attachedDatabase, alias);
  }
}

class AttendanceRestoreProgressRecord extends DataClass
    implements Insertable<AttendanceRestoreProgressRecord> {
  final String ownerUserId;
  final String businessId;
  final String status;
  final String? nextCursor;
  final int pagesImported;
  final int eventsImported;
  final int pendingRecords;
  final int collisions;
  final int unsupportedLegacy;
  final int unlinkedEvents;
  final DateTime updatedAt;
  const AttendanceRestoreProgressRecord({
    required this.ownerUserId,
    required this.businessId,
    required this.status,
    this.nextCursor,
    required this.pagesImported,
    required this.eventsImported,
    required this.pendingRecords,
    required this.collisions,
    required this.unsupportedLegacy,
    required this.unlinkedEvents,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['owner_user_id'] = Variable<String>(ownerUserId);
    map['business_id'] = Variable<String>(businessId);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || nextCursor != null) {
      map['next_cursor'] = Variable<String>(nextCursor);
    }
    map['pages_imported'] = Variable<int>(pagesImported);
    map['events_imported'] = Variable<int>(eventsImported);
    map['pending_records'] = Variable<int>(pendingRecords);
    map['collisions'] = Variable<int>(collisions);
    map['unsupported_legacy'] = Variable<int>(unsupportedLegacy);
    map['unlinked_events'] = Variable<int>(unlinkedEvents);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  AttendanceRestoreProgressRecordsCompanion toCompanion(bool nullToAbsent) {
    return AttendanceRestoreProgressRecordsCompanion(
      ownerUserId: Value(ownerUserId),
      businessId: Value(businessId),
      status: Value(status),
      nextCursor: nextCursor == null && nullToAbsent
          ? const Value.absent()
          : Value(nextCursor),
      pagesImported: Value(pagesImported),
      eventsImported: Value(eventsImported),
      pendingRecords: Value(pendingRecords),
      collisions: Value(collisions),
      unsupportedLegacy: Value(unsupportedLegacy),
      unlinkedEvents: Value(unlinkedEvents),
      updatedAt: Value(updatedAt),
    );
  }

  factory AttendanceRestoreProgressRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AttendanceRestoreProgressRecord(
      ownerUserId: serializer.fromJson<String>(json['ownerUserId']),
      businessId: serializer.fromJson<String>(json['businessId']),
      status: serializer.fromJson<String>(json['status']),
      nextCursor: serializer.fromJson<String?>(json['nextCursor']),
      pagesImported: serializer.fromJson<int>(json['pagesImported']),
      eventsImported: serializer.fromJson<int>(json['eventsImported']),
      pendingRecords: serializer.fromJson<int>(json['pendingRecords']),
      collisions: serializer.fromJson<int>(json['collisions']),
      unsupportedLegacy: serializer.fromJson<int>(json['unsupportedLegacy']),
      unlinkedEvents: serializer.fromJson<int>(json['unlinkedEvents']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ownerUserId': serializer.toJson<String>(ownerUserId),
      'businessId': serializer.toJson<String>(businessId),
      'status': serializer.toJson<String>(status),
      'nextCursor': serializer.toJson<String?>(nextCursor),
      'pagesImported': serializer.toJson<int>(pagesImported),
      'eventsImported': serializer.toJson<int>(eventsImported),
      'pendingRecords': serializer.toJson<int>(pendingRecords),
      'collisions': serializer.toJson<int>(collisions),
      'unsupportedLegacy': serializer.toJson<int>(unsupportedLegacy),
      'unlinkedEvents': serializer.toJson<int>(unlinkedEvents),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  AttendanceRestoreProgressRecord copyWith({
    String? ownerUserId,
    String? businessId,
    String? status,
    Value<String?> nextCursor = const Value.absent(),
    int? pagesImported,
    int? eventsImported,
    int? pendingRecords,
    int? collisions,
    int? unsupportedLegacy,
    int? unlinkedEvents,
    DateTime? updatedAt,
  }) => AttendanceRestoreProgressRecord(
    ownerUserId: ownerUserId ?? this.ownerUserId,
    businessId: businessId ?? this.businessId,
    status: status ?? this.status,
    nextCursor: nextCursor.present ? nextCursor.value : this.nextCursor,
    pagesImported: pagesImported ?? this.pagesImported,
    eventsImported: eventsImported ?? this.eventsImported,
    pendingRecords: pendingRecords ?? this.pendingRecords,
    collisions: collisions ?? this.collisions,
    unsupportedLegacy: unsupportedLegacy ?? this.unsupportedLegacy,
    unlinkedEvents: unlinkedEvents ?? this.unlinkedEvents,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  AttendanceRestoreProgressRecord copyWithCompanion(
    AttendanceRestoreProgressRecordsCompanion data,
  ) {
    return AttendanceRestoreProgressRecord(
      ownerUserId: data.ownerUserId.present
          ? data.ownerUserId.value
          : this.ownerUserId,
      businessId: data.businessId.present
          ? data.businessId.value
          : this.businessId,
      status: data.status.present ? data.status.value : this.status,
      nextCursor: data.nextCursor.present
          ? data.nextCursor.value
          : this.nextCursor,
      pagesImported: data.pagesImported.present
          ? data.pagesImported.value
          : this.pagesImported,
      eventsImported: data.eventsImported.present
          ? data.eventsImported.value
          : this.eventsImported,
      pendingRecords: data.pendingRecords.present
          ? data.pendingRecords.value
          : this.pendingRecords,
      collisions: data.collisions.present
          ? data.collisions.value
          : this.collisions,
      unsupportedLegacy: data.unsupportedLegacy.present
          ? data.unsupportedLegacy.value
          : this.unsupportedLegacy,
      unlinkedEvents: data.unlinkedEvents.present
          ? data.unlinkedEvents.value
          : this.unlinkedEvents,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AttendanceRestoreProgressRecord(')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('businessId: $businessId, ')
          ..write('status: $status, ')
          ..write('nextCursor: $nextCursor, ')
          ..write('pagesImported: $pagesImported, ')
          ..write('eventsImported: $eventsImported, ')
          ..write('pendingRecords: $pendingRecords, ')
          ..write('collisions: $collisions, ')
          ..write('unsupportedLegacy: $unsupportedLegacy, ')
          ..write('unlinkedEvents: $unlinkedEvents, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    ownerUserId,
    businessId,
    status,
    nextCursor,
    pagesImported,
    eventsImported,
    pendingRecords,
    collisions,
    unsupportedLegacy,
    unlinkedEvents,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AttendanceRestoreProgressRecord &&
          other.ownerUserId == this.ownerUserId &&
          other.businessId == this.businessId &&
          other.status == this.status &&
          other.nextCursor == this.nextCursor &&
          other.pagesImported == this.pagesImported &&
          other.eventsImported == this.eventsImported &&
          other.pendingRecords == this.pendingRecords &&
          other.collisions == this.collisions &&
          other.unsupportedLegacy == this.unsupportedLegacy &&
          other.unlinkedEvents == this.unlinkedEvents &&
          other.updatedAt == this.updatedAt);
}

class AttendanceRestoreProgressRecordsCompanion
    extends UpdateCompanion<AttendanceRestoreProgressRecord> {
  final Value<String> ownerUserId;
  final Value<String> businessId;
  final Value<String> status;
  final Value<String?> nextCursor;
  final Value<int> pagesImported;
  final Value<int> eventsImported;
  final Value<int> pendingRecords;
  final Value<int> collisions;
  final Value<int> unsupportedLegacy;
  final Value<int> unlinkedEvents;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const AttendanceRestoreProgressRecordsCompanion({
    this.ownerUserId = const Value.absent(),
    this.businessId = const Value.absent(),
    this.status = const Value.absent(),
    this.nextCursor = const Value.absent(),
    this.pagesImported = const Value.absent(),
    this.eventsImported = const Value.absent(),
    this.pendingRecords = const Value.absent(),
    this.collisions = const Value.absent(),
    this.unsupportedLegacy = const Value.absent(),
    this.unlinkedEvents = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AttendanceRestoreProgressRecordsCompanion.insert({
    required String ownerUserId,
    required String businessId,
    required String status,
    this.nextCursor = const Value.absent(),
    this.pagesImported = const Value.absent(),
    this.eventsImported = const Value.absent(),
    this.pendingRecords = const Value.absent(),
    this.collisions = const Value.absent(),
    this.unsupportedLegacy = const Value.absent(),
    this.unlinkedEvents = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : ownerUserId = Value(ownerUserId),
       businessId = Value(businessId),
       status = Value(status),
       updatedAt = Value(updatedAt);
  static Insertable<AttendanceRestoreProgressRecord> custom({
    Expression<String>? ownerUserId,
    Expression<String>? businessId,
    Expression<String>? status,
    Expression<String>? nextCursor,
    Expression<int>? pagesImported,
    Expression<int>? eventsImported,
    Expression<int>? pendingRecords,
    Expression<int>? collisions,
    Expression<int>? unsupportedLegacy,
    Expression<int>? unlinkedEvents,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ownerUserId != null) 'owner_user_id': ownerUserId,
      if (businessId != null) 'business_id': businessId,
      if (status != null) 'status': status,
      if (nextCursor != null) 'next_cursor': nextCursor,
      if (pagesImported != null) 'pages_imported': pagesImported,
      if (eventsImported != null) 'events_imported': eventsImported,
      if (pendingRecords != null) 'pending_records': pendingRecords,
      if (collisions != null) 'collisions': collisions,
      if (unsupportedLegacy != null) 'unsupported_legacy': unsupportedLegacy,
      if (unlinkedEvents != null) 'unlinked_events': unlinkedEvents,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AttendanceRestoreProgressRecordsCompanion copyWith({
    Value<String>? ownerUserId,
    Value<String>? businessId,
    Value<String>? status,
    Value<String?>? nextCursor,
    Value<int>? pagesImported,
    Value<int>? eventsImported,
    Value<int>? pendingRecords,
    Value<int>? collisions,
    Value<int>? unsupportedLegacy,
    Value<int>? unlinkedEvents,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return AttendanceRestoreProgressRecordsCompanion(
      ownerUserId: ownerUserId ?? this.ownerUserId,
      businessId: businessId ?? this.businessId,
      status: status ?? this.status,
      nextCursor: nextCursor ?? this.nextCursor,
      pagesImported: pagesImported ?? this.pagesImported,
      eventsImported: eventsImported ?? this.eventsImported,
      pendingRecords: pendingRecords ?? this.pendingRecords,
      collisions: collisions ?? this.collisions,
      unsupportedLegacy: unsupportedLegacy ?? this.unsupportedLegacy,
      unlinkedEvents: unlinkedEvents ?? this.unlinkedEvents,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ownerUserId.present) {
      map['owner_user_id'] = Variable<String>(ownerUserId.value);
    }
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (nextCursor.present) {
      map['next_cursor'] = Variable<String>(nextCursor.value);
    }
    if (pagesImported.present) {
      map['pages_imported'] = Variable<int>(pagesImported.value);
    }
    if (eventsImported.present) {
      map['events_imported'] = Variable<int>(eventsImported.value);
    }
    if (pendingRecords.present) {
      map['pending_records'] = Variable<int>(pendingRecords.value);
    }
    if (collisions.present) {
      map['collisions'] = Variable<int>(collisions.value);
    }
    if (unsupportedLegacy.present) {
      map['unsupported_legacy'] = Variable<int>(unsupportedLegacy.value);
    }
    if (unlinkedEvents.present) {
      map['unlinked_events'] = Variable<int>(unlinkedEvents.value);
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
    return (StringBuffer('AttendanceRestoreProgressRecordsCompanion(')
          ..write('ownerUserId: $ownerUserId, ')
          ..write('businessId: $businessId, ')
          ..write('status: $status, ')
          ..write('nextCursor: $nextCursor, ')
          ..write('pagesImported: $pagesImported, ')
          ..write('eventsImported: $eventsImported, ')
          ..write('pendingRecords: $pendingRecords, ')
          ..write('collisions: $collisions, ')
          ..write('unsupportedLegacy: $unsupportedLegacy, ')
          ..write('unlinkedEvents: $unlinkedEvents, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ProductRecordsTable productRecords = $ProductRecordsTable(this);
  late final $ProductPublishAttemptRecordsTable productPublishAttemptRecords =
      $ProductPublishAttemptRecordsTable(this);
  late final $ProductDiscoveryRecordsTable productDiscoveryRecords =
      $ProductDiscoveryRecordsTable(this);
  late final $OrderRecordsTable orderRecords = $OrderRecordsTable(this);
  late final $OrderItemRecordsTable orderItemRecords = $OrderItemRecordsTable(
    this,
  );
  late final $CartRecordsTable cartRecords = $CartRecordsTable(this);
  late final $CartActiveSelectionRecordsTable cartActiveSelectionRecords =
      $CartActiveSelectionRecordsTable(this);
  late final $CartItemRecordsTable cartItemRecords = $CartItemRecordsTable(
    this,
  );
  late final $NotificationRecordsTable notificationRecords =
      $NotificationRecordsTable(this);
  late final $SyncOperationsTable syncOperations = $SyncOperationsTable(this);
  late final $EmployeeWorkScheduleRecordsTable employeeWorkScheduleRecords =
      $EmployeeWorkScheduleRecordsTable(this);
  late final $AttendanceRecordsTable attendanceRecords =
      $AttendanceRecordsTable(this);
  late final $EmployeeLeaveRecordsTable employeeLeaveRecords =
      $EmployeeLeaveRecordsTable(this);
  late final $BusinessMembershipCacheRecordsTable
  businessMembershipCacheRecords = $BusinessMembershipCacheRecordsTable(this);
  late final $BusinessLocationCacheRecordsTable businessLocationCacheRecords =
      $BusinessLocationCacheRecordsTable(this);
  late final $OrderRecipientRecordsTable orderRecipientRecords =
      $OrderRecipientRecordsTable(this);
  late final $AttendanceRestoreEventsTable attendanceRestoreEvents =
      $AttendanceRestoreEventsTable(this);
  late final $AttendanceRestoreProgressRecordsTable
  attendanceRestoreProgressRecords = $AttendanceRestoreProgressRecordsTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    productRecords,
    productPublishAttemptRecords,
    productDiscoveryRecords,
    orderRecords,
    orderItemRecords,
    cartRecords,
    cartActiveSelectionRecords,
    cartItemRecords,
    notificationRecords,
    syncOperations,
    employeeWorkScheduleRecords,
    attendanceRecords,
    employeeLeaveRecords,
    businessMembershipCacheRecords,
    businessLocationCacheRecords,
    orderRecipientRecords,
    attendanceRestoreEvents,
    attendanceRestoreProgressRecords,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'order_records',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('order_item_records', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cart_records',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('cart_active_selection_records', kind: UpdateKind.delete),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cart_records',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('cart_item_records', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$ProductRecordsTableCreateCompanionBuilder =
    ProductRecordsCompanion Function({
      required String id,
      Value<String?> ownerUserId,
      required String supplierId,
      required String supplierName,
      required String name,
      Value<String> category,
      Value<String> brand,
      Value<String> description,
      required double price,
      Value<int> quantity,
      Value<bool> isAvailable,
      Value<double> discount,
      Value<double> rating,
      Value<String> colorsJson,
      Value<String?> localImagePath,
      Value<String?> remoteImageUrl,
      Value<int?> serverVersion,
      Value<String> syncStatus,
      Value<String?> syncError,
      Value<int> syncAttempts,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$ProductRecordsTableUpdateCompanionBuilder =
    ProductRecordsCompanion Function({
      Value<String> id,
      Value<String?> ownerUserId,
      Value<String> supplierId,
      Value<String> supplierName,
      Value<String> name,
      Value<String> category,
      Value<String> brand,
      Value<String> description,
      Value<double> price,
      Value<int> quantity,
      Value<bool> isAvailable,
      Value<double> discount,
      Value<double> rating,
      Value<String> colorsJson,
      Value<String?> localImagePath,
      Value<String?> remoteImageUrl,
      Value<int?> serverVersion,
      Value<String> syncStatus,
      Value<String?> syncError,
      Value<int> syncAttempts,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$ProductRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $ProductRecordsTable> {
  $$ProductRecordsTableFilterComposer({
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

  ColumnFilters<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get supplierId => $composableBuilder(
    column: $table.supplierId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get supplierName => $composableBuilder(
    column: $table.supplierName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isAvailable => $composableBuilder(
    column: $table.isAvailable,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get discount => $composableBuilder(
    column: $table.discount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get colorsJson => $composableBuilder(
    column: $table.colorsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localImagePath => $composableBuilder(
    column: $table.localImagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteImageUrl => $composableBuilder(
    column: $table.remoteImageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncError => $composableBuilder(
    column: $table.syncError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get syncAttempts => $composableBuilder(
    column: $table.syncAttempts,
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

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProductRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductRecordsTable> {
  $$ProductRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get supplierId => $composableBuilder(
    column: $table.supplierId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get supplierName => $composableBuilder(
    column: $table.supplierName,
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

  ColumnOrderings<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isAvailable => $composableBuilder(
    column: $table.isAvailable,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get discount => $composableBuilder(
    column: $table.discount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get colorsJson => $composableBuilder(
    column: $table.colorsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localImagePath => $composableBuilder(
    column: $table.localImagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteImageUrl => $composableBuilder(
    column: $table.remoteImageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncError => $composableBuilder(
    column: $table.syncError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get syncAttempts => $composableBuilder(
    column: $table.syncAttempts,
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

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProductRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductRecordsTable> {
  $$ProductRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get supplierId => $composableBuilder(
    column: $table.supplierId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get supplierName => $composableBuilder(
    column: $table.supplierName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get brand =>
      $composableBuilder(column: $table.brand, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<double> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<bool> get isAvailable => $composableBuilder(
    column: $table.isAvailable,
    builder: (column) => column,
  );

  GeneratedColumn<double> get discount =>
      $composableBuilder(column: $table.discount, builder: (column) => column);

  GeneratedColumn<double> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => column);

  GeneratedColumn<String> get colorsJson => $composableBuilder(
    column: $table.colorsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localImagePath => $composableBuilder(
    column: $table.localImagePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get remoteImageUrl => $composableBuilder(
    column: $table.remoteImageUrl,
    builder: (column) => column,
  );

  GeneratedColumn<int> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncError =>
      $composableBuilder(column: $table.syncError, builder: (column) => column);

  GeneratedColumn<int> get syncAttempts => $composableBuilder(
    column: $table.syncAttempts,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$ProductRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductRecordsTable,
          ProductRecord,
          $$ProductRecordsTableFilterComposer,
          $$ProductRecordsTableOrderingComposer,
          $$ProductRecordsTableAnnotationComposer,
          $$ProductRecordsTableCreateCompanionBuilder,
          $$ProductRecordsTableUpdateCompanionBuilder,
          (
            ProductRecord,
            BaseReferences<_$AppDatabase, $ProductRecordsTable, ProductRecord>,
          ),
          ProductRecord,
          PrefetchHooks Function()
        > {
  $$ProductRecordsTableTableManager(
    _$AppDatabase db,
    $ProductRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> ownerUserId = const Value.absent(),
                Value<String> supplierId = const Value.absent(),
                Value<String> supplierName = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> brand = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<double> price = const Value.absent(),
                Value<int> quantity = const Value.absent(),
                Value<bool> isAvailable = const Value.absent(),
                Value<double> discount = const Value.absent(),
                Value<double> rating = const Value.absent(),
                Value<String> colorsJson = const Value.absent(),
                Value<String?> localImagePath = const Value.absent(),
                Value<String?> remoteImageUrl = const Value.absent(),
                Value<int?> serverVersion = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<String?> syncError = const Value.absent(),
                Value<int> syncAttempts = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductRecordsCompanion(
                id: id,
                ownerUserId: ownerUserId,
                supplierId: supplierId,
                supplierName: supplierName,
                name: name,
                category: category,
                brand: brand,
                description: description,
                price: price,
                quantity: quantity,
                isAvailable: isAvailable,
                discount: discount,
                rating: rating,
                colorsJson: colorsJson,
                localImagePath: localImagePath,
                remoteImageUrl: remoteImageUrl,
                serverVersion: serverVersion,
                syncStatus: syncStatus,
                syncError: syncError,
                syncAttempts: syncAttempts,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> ownerUserId = const Value.absent(),
                required String supplierId,
                required String supplierName,
                required String name,
                Value<String> category = const Value.absent(),
                Value<String> brand = const Value.absent(),
                Value<String> description = const Value.absent(),
                required double price,
                Value<int> quantity = const Value.absent(),
                Value<bool> isAvailable = const Value.absent(),
                Value<double> discount = const Value.absent(),
                Value<double> rating = const Value.absent(),
                Value<String> colorsJson = const Value.absent(),
                Value<String?> localImagePath = const Value.absent(),
                Value<String?> remoteImageUrl = const Value.absent(),
                Value<int?> serverVersion = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<String?> syncError = const Value.absent(),
                Value<int> syncAttempts = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductRecordsCompanion.insert(
                id: id,
                ownerUserId: ownerUserId,
                supplierId: supplierId,
                supplierName: supplierName,
                name: name,
                category: category,
                brand: brand,
                description: description,
                price: price,
                quantity: quantity,
                isAvailable: isAvailable,
                discount: discount,
                rating: rating,
                colorsJson: colorsJson,
                localImagePath: localImagePath,
                remoteImageUrl: remoteImageUrl,
                serverVersion: serverVersion,
                syncStatus: syncStatus,
                syncError: syncError,
                syncAttempts: syncAttempts,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProductRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductRecordsTable,
      ProductRecord,
      $$ProductRecordsTableFilterComposer,
      $$ProductRecordsTableOrderingComposer,
      $$ProductRecordsTableAnnotationComposer,
      $$ProductRecordsTableCreateCompanionBuilder,
      $$ProductRecordsTableUpdateCompanionBuilder,
      (
        ProductRecord,
        BaseReferences<_$AppDatabase, $ProductRecordsTable, ProductRecord>,
      ),
      ProductRecord,
      PrefetchHooks Function()
    >;
typedef $$ProductPublishAttemptRecordsTableCreateCompanionBuilder =
    ProductPublishAttemptRecordsCompanion Function({
      required String idempotencyKey,
      required String clientProductId,
      Value<String?> ownerUserId,
      required String supplierId,
      required String supplierName,
      required String name,
      required String category,
      Value<String> brand,
      Value<String> description,
      required double price,
      required int quantity,
      required bool isAvailable,
      Value<String?> localImagePath,
      Value<String> status,
      Value<int> attempts,
      Value<String?> lastError,
      Value<DateTime?> nextAttemptAt,
      Value<String?> serverProductId,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$ProductPublishAttemptRecordsTableUpdateCompanionBuilder =
    ProductPublishAttemptRecordsCompanion Function({
      Value<String> idempotencyKey,
      Value<String> clientProductId,
      Value<String?> ownerUserId,
      Value<String> supplierId,
      Value<String> supplierName,
      Value<String> name,
      Value<String> category,
      Value<String> brand,
      Value<String> description,
      Value<double> price,
      Value<int> quantity,
      Value<bool> isAvailable,
      Value<String?> localImagePath,
      Value<String> status,
      Value<int> attempts,
      Value<String?> lastError,
      Value<DateTime?> nextAttemptAt,
      Value<String?> serverProductId,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$ProductPublishAttemptRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $ProductPublishAttemptRecordsTable> {
  $$ProductPublishAttemptRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get clientProductId => $composableBuilder(
    column: $table.clientProductId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get supplierId => $composableBuilder(
    column: $table.supplierId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get supplierName => $composableBuilder(
    column: $table.supplierName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isAvailable => $composableBuilder(
    column: $table.isAvailable,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localImagePath => $composableBuilder(
    column: $table.localImagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverProductId => $composableBuilder(
    column: $table.serverProductId,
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
}

class $$ProductPublishAttemptRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductPublishAttemptRecordsTable> {
  $$ProductPublishAttemptRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get clientProductId => $composableBuilder(
    column: $table.clientProductId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get supplierId => $composableBuilder(
    column: $table.supplierId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get supplierName => $composableBuilder(
    column: $table.supplierName,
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

  ColumnOrderings<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isAvailable => $composableBuilder(
    column: $table.isAvailable,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localImagePath => $composableBuilder(
    column: $table.localImagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverProductId => $composableBuilder(
    column: $table.serverProductId,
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

class $$ProductPublishAttemptRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductPublishAttemptRecordsTable> {
  $$ProductPublishAttemptRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get clientProductId => $composableBuilder(
    column: $table.clientProductId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get supplierId => $composableBuilder(
    column: $table.supplierId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get supplierName => $composableBuilder(
    column: $table.supplierName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get brand =>
      $composableBuilder(column: $table.brand, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<double> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<bool> get isAvailable => $composableBuilder(
    column: $table.isAvailable,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localImagePath => $composableBuilder(
    column: $table.localImagePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get serverProductId => $composableBuilder(
    column: $table.serverProductId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ProductPublishAttemptRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductPublishAttemptRecordsTable,
          ProductPublishAttemptRecord,
          $$ProductPublishAttemptRecordsTableFilterComposer,
          $$ProductPublishAttemptRecordsTableOrderingComposer,
          $$ProductPublishAttemptRecordsTableAnnotationComposer,
          $$ProductPublishAttemptRecordsTableCreateCompanionBuilder,
          $$ProductPublishAttemptRecordsTableUpdateCompanionBuilder,
          (
            ProductPublishAttemptRecord,
            BaseReferences<
              _$AppDatabase,
              $ProductPublishAttemptRecordsTable,
              ProductPublishAttemptRecord
            >,
          ),
          ProductPublishAttemptRecord,
          PrefetchHooks Function()
        > {
  $$ProductPublishAttemptRecordsTableTableManager(
    _$AppDatabase db,
    $ProductPublishAttemptRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductPublishAttemptRecordsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ProductPublishAttemptRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ProductPublishAttemptRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> idempotencyKey = const Value.absent(),
                Value<String> clientProductId = const Value.absent(),
                Value<String?> ownerUserId = const Value.absent(),
                Value<String> supplierId = const Value.absent(),
                Value<String> supplierName = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> brand = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<double> price = const Value.absent(),
                Value<int> quantity = const Value.absent(),
                Value<bool> isAvailable = const Value.absent(),
                Value<String?> localImagePath = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<DateTime?> nextAttemptAt = const Value.absent(),
                Value<String?> serverProductId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductPublishAttemptRecordsCompanion(
                idempotencyKey: idempotencyKey,
                clientProductId: clientProductId,
                ownerUserId: ownerUserId,
                supplierId: supplierId,
                supplierName: supplierName,
                name: name,
                category: category,
                brand: brand,
                description: description,
                price: price,
                quantity: quantity,
                isAvailable: isAvailable,
                localImagePath: localImagePath,
                status: status,
                attempts: attempts,
                lastError: lastError,
                nextAttemptAt: nextAttemptAt,
                serverProductId: serverProductId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String idempotencyKey,
                required String clientProductId,
                Value<String?> ownerUserId = const Value.absent(),
                required String supplierId,
                required String supplierName,
                required String name,
                required String category,
                Value<String> brand = const Value.absent(),
                Value<String> description = const Value.absent(),
                required double price,
                required int quantity,
                required bool isAvailable,
                Value<String?> localImagePath = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<DateTime?> nextAttemptAt = const Value.absent(),
                Value<String?> serverProductId = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ProductPublishAttemptRecordsCompanion.insert(
                idempotencyKey: idempotencyKey,
                clientProductId: clientProductId,
                ownerUserId: ownerUserId,
                supplierId: supplierId,
                supplierName: supplierName,
                name: name,
                category: category,
                brand: brand,
                description: description,
                price: price,
                quantity: quantity,
                isAvailable: isAvailable,
                localImagePath: localImagePath,
                status: status,
                attempts: attempts,
                lastError: lastError,
                nextAttemptAt: nextAttemptAt,
                serverProductId: serverProductId,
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

typedef $$ProductPublishAttemptRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductPublishAttemptRecordsTable,
      ProductPublishAttemptRecord,
      $$ProductPublishAttemptRecordsTableFilterComposer,
      $$ProductPublishAttemptRecordsTableOrderingComposer,
      $$ProductPublishAttemptRecordsTableAnnotationComposer,
      $$ProductPublishAttemptRecordsTableCreateCompanionBuilder,
      $$ProductPublishAttemptRecordsTableUpdateCompanionBuilder,
      (
        ProductPublishAttemptRecord,
        BaseReferences<
          _$AppDatabase,
          $ProductPublishAttemptRecordsTable,
          ProductPublishAttemptRecord
        >,
      ),
      ProductPublishAttemptRecord,
      PrefetchHooks Function()
    >;
typedef $$ProductDiscoveryRecordsTableCreateCompanionBuilder =
    ProductDiscoveryRecordsCompanion Function({
      required String id,
      required String supplierId,
      required String supplierName,
      Value<String?> supplierGovernorate,
      required String name,
      Value<String> category,
      Value<String> brand,
      Value<String> description,
      required double price,
      Value<int> quantity,
      Value<bool> isAvailable,
      Value<double> discount,
      Value<double> rating,
      Value<String> colorsJson,
      Value<String?> remoteImageUrl,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$ProductDiscoveryRecordsTableUpdateCompanionBuilder =
    ProductDiscoveryRecordsCompanion Function({
      Value<String> id,
      Value<String> supplierId,
      Value<String> supplierName,
      Value<String?> supplierGovernorate,
      Value<String> name,
      Value<String> category,
      Value<String> brand,
      Value<String> description,
      Value<double> price,
      Value<int> quantity,
      Value<bool> isAvailable,
      Value<double> discount,
      Value<double> rating,
      Value<String> colorsJson,
      Value<String?> remoteImageUrl,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$ProductDiscoveryRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $ProductDiscoveryRecordsTable> {
  $$ProductDiscoveryRecordsTableFilterComposer({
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

  ColumnFilters<String> get supplierId => $composableBuilder(
    column: $table.supplierId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get supplierName => $composableBuilder(
    column: $table.supplierName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get supplierGovernorate => $composableBuilder(
    column: $table.supplierGovernorate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isAvailable => $composableBuilder(
    column: $table.isAvailable,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get discount => $composableBuilder(
    column: $table.discount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get colorsJson => $composableBuilder(
    column: $table.colorsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteImageUrl => $composableBuilder(
    column: $table.remoteImageUrl,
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
}

class $$ProductDiscoveryRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductDiscoveryRecordsTable> {
  $$ProductDiscoveryRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get supplierId => $composableBuilder(
    column: $table.supplierId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get supplierName => $composableBuilder(
    column: $table.supplierName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get supplierGovernorate => $composableBuilder(
    column: $table.supplierGovernorate,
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

  ColumnOrderings<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isAvailable => $composableBuilder(
    column: $table.isAvailable,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get discount => $composableBuilder(
    column: $table.discount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get colorsJson => $composableBuilder(
    column: $table.colorsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteImageUrl => $composableBuilder(
    column: $table.remoteImageUrl,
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

class $$ProductDiscoveryRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductDiscoveryRecordsTable> {
  $$ProductDiscoveryRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get supplierId => $composableBuilder(
    column: $table.supplierId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get supplierName => $composableBuilder(
    column: $table.supplierName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get supplierGovernorate => $composableBuilder(
    column: $table.supplierGovernorate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get brand =>
      $composableBuilder(column: $table.brand, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<double> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<bool> get isAvailable => $composableBuilder(
    column: $table.isAvailable,
    builder: (column) => column,
  );

  GeneratedColumn<double> get discount =>
      $composableBuilder(column: $table.discount, builder: (column) => column);

  GeneratedColumn<double> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => column);

  GeneratedColumn<String> get colorsJson => $composableBuilder(
    column: $table.colorsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get remoteImageUrl => $composableBuilder(
    column: $table.remoteImageUrl,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ProductDiscoveryRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductDiscoveryRecordsTable,
          ProductDiscoveryRecord,
          $$ProductDiscoveryRecordsTableFilterComposer,
          $$ProductDiscoveryRecordsTableOrderingComposer,
          $$ProductDiscoveryRecordsTableAnnotationComposer,
          $$ProductDiscoveryRecordsTableCreateCompanionBuilder,
          $$ProductDiscoveryRecordsTableUpdateCompanionBuilder,
          (
            ProductDiscoveryRecord,
            BaseReferences<
              _$AppDatabase,
              $ProductDiscoveryRecordsTable,
              ProductDiscoveryRecord
            >,
          ),
          ProductDiscoveryRecord,
          PrefetchHooks Function()
        > {
  $$ProductDiscoveryRecordsTableTableManager(
    _$AppDatabase db,
    $ProductDiscoveryRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductDiscoveryRecordsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ProductDiscoveryRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ProductDiscoveryRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> supplierId = const Value.absent(),
                Value<String> supplierName = const Value.absent(),
                Value<String?> supplierGovernorate = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> brand = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<double> price = const Value.absent(),
                Value<int> quantity = const Value.absent(),
                Value<bool> isAvailable = const Value.absent(),
                Value<double> discount = const Value.absent(),
                Value<double> rating = const Value.absent(),
                Value<String> colorsJson = const Value.absent(),
                Value<String?> remoteImageUrl = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductDiscoveryRecordsCompanion(
                id: id,
                supplierId: supplierId,
                supplierName: supplierName,
                supplierGovernorate: supplierGovernorate,
                name: name,
                category: category,
                brand: brand,
                description: description,
                price: price,
                quantity: quantity,
                isAvailable: isAvailable,
                discount: discount,
                rating: rating,
                colorsJson: colorsJson,
                remoteImageUrl: remoteImageUrl,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String supplierId,
                required String supplierName,
                Value<String?> supplierGovernorate = const Value.absent(),
                required String name,
                Value<String> category = const Value.absent(),
                Value<String> brand = const Value.absent(),
                Value<String> description = const Value.absent(),
                required double price,
                Value<int> quantity = const Value.absent(),
                Value<bool> isAvailable = const Value.absent(),
                Value<double> discount = const Value.absent(),
                Value<double> rating = const Value.absent(),
                Value<String> colorsJson = const Value.absent(),
                Value<String?> remoteImageUrl = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ProductDiscoveryRecordsCompanion.insert(
                id: id,
                supplierId: supplierId,
                supplierName: supplierName,
                supplierGovernorate: supplierGovernorate,
                name: name,
                category: category,
                brand: brand,
                description: description,
                price: price,
                quantity: quantity,
                isAvailable: isAvailable,
                discount: discount,
                rating: rating,
                colorsJson: colorsJson,
                remoteImageUrl: remoteImageUrl,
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

typedef $$ProductDiscoveryRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductDiscoveryRecordsTable,
      ProductDiscoveryRecord,
      $$ProductDiscoveryRecordsTableFilterComposer,
      $$ProductDiscoveryRecordsTableOrderingComposer,
      $$ProductDiscoveryRecordsTableAnnotationComposer,
      $$ProductDiscoveryRecordsTableCreateCompanionBuilder,
      $$ProductDiscoveryRecordsTableUpdateCompanionBuilder,
      (
        ProductDiscoveryRecord,
        BaseReferences<
          _$AppDatabase,
          $ProductDiscoveryRecordsTable,
          ProductDiscoveryRecord
        >,
      ),
      ProductDiscoveryRecord,
      PrefetchHooks Function()
    >;
typedef $$OrderRecordsTableCreateCompanionBuilder =
    OrderRecordsCompanion Function({
      required String id,
      Value<String?> ownerUserId,
      Value<String?> orderNumber,
      Value<String?> buyerBusinessId,
      Value<String?> buyerBusinessName,
      Value<String> status,
      Value<String> aggregateStatus,
      Value<String> notes,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$OrderRecordsTableUpdateCompanionBuilder =
    OrderRecordsCompanion Function({
      Value<String> id,
      Value<String?> ownerUserId,
      Value<String?> orderNumber,
      Value<String?> buyerBusinessId,
      Value<String?> buyerBusinessName,
      Value<String> status,
      Value<String> aggregateStatus,
      Value<String> notes,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$OrderRecordsTableReferences
    extends BaseReferences<_$AppDatabase, $OrderRecordsTable, OrderRecord> {
  $$OrderRecordsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$OrderItemRecordsTable, List<OrderItemRecord>>
  _orderItemRecordsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.orderItemRecords,
    aliasName: 'order_records__id__order_item_records__order_id',
  );

  $$OrderItemRecordsTableProcessedTableManager get orderItemRecordsRefs {
    final manager = $$OrderItemRecordsTableTableManager(
      $_db,
      $_db.orderItemRecords,
    ).filter((f) => f.orderId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _orderItemRecordsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$OrderRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $OrderRecordsTable> {
  $$OrderRecordsTableFilterComposer({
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

  ColumnFilters<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get orderNumber => $composableBuilder(
    column: $table.orderNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get buyerBusinessId => $composableBuilder(
    column: $table.buyerBusinessId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get buyerBusinessName => $composableBuilder(
    column: $table.buyerBusinessName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aggregateStatus => $composableBuilder(
    column: $table.aggregateStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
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

  Expression<bool> orderItemRecordsRefs(
    Expression<bool> Function($$OrderItemRecordsTableFilterComposer f) f,
  ) {
    final $$OrderItemRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.orderItemRecords,
      getReferencedColumn: (t) => t.orderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrderItemRecordsTableFilterComposer(
            $db: $db,
            $table: $db.orderItemRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$OrderRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $OrderRecordsTable> {
  $$OrderRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get orderNumber => $composableBuilder(
    column: $table.orderNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get buyerBusinessId => $composableBuilder(
    column: $table.buyerBusinessId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get buyerBusinessName => $composableBuilder(
    column: $table.buyerBusinessName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aggregateStatus => $composableBuilder(
    column: $table.aggregateStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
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

class $$OrderRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OrderRecordsTable> {
  $$OrderRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get orderNumber => $composableBuilder(
    column: $table.orderNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get buyerBusinessId => $composableBuilder(
    column: $table.buyerBusinessId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get buyerBusinessName => $composableBuilder(
    column: $table.buyerBusinessName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get aggregateStatus => $composableBuilder(
    column: $table.aggregateStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> orderItemRecordsRefs<T extends Object>(
    Expression<T> Function($$OrderItemRecordsTableAnnotationComposer a) f,
  ) {
    final $$OrderItemRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.orderItemRecords,
      getReferencedColumn: (t) => t.orderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrderItemRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.orderItemRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$OrderRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OrderRecordsTable,
          OrderRecord,
          $$OrderRecordsTableFilterComposer,
          $$OrderRecordsTableOrderingComposer,
          $$OrderRecordsTableAnnotationComposer,
          $$OrderRecordsTableCreateCompanionBuilder,
          $$OrderRecordsTableUpdateCompanionBuilder,
          (OrderRecord, $$OrderRecordsTableReferences),
          OrderRecord,
          PrefetchHooks Function({bool orderItemRecordsRefs})
        > {
  $$OrderRecordsTableTableManager(_$AppDatabase db, $OrderRecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OrderRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OrderRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OrderRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> ownerUserId = const Value.absent(),
                Value<String?> orderNumber = const Value.absent(),
                Value<String?> buyerBusinessId = const Value.absent(),
                Value<String?> buyerBusinessName = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> aggregateStatus = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OrderRecordsCompanion(
                id: id,
                ownerUserId: ownerUserId,
                orderNumber: orderNumber,
                buyerBusinessId: buyerBusinessId,
                buyerBusinessName: buyerBusinessName,
                status: status,
                aggregateStatus: aggregateStatus,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> ownerUserId = const Value.absent(),
                Value<String?> orderNumber = const Value.absent(),
                Value<String?> buyerBusinessId = const Value.absent(),
                Value<String?> buyerBusinessName = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> aggregateStatus = const Value.absent(),
                Value<String> notes = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => OrderRecordsCompanion.insert(
                id: id,
                ownerUserId: ownerUserId,
                orderNumber: orderNumber,
                buyerBusinessId: buyerBusinessId,
                buyerBusinessName: buyerBusinessName,
                status: status,
                aggregateStatus: aggregateStatus,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$OrderRecordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({orderItemRecordsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (orderItemRecordsRefs) db.orderItemRecords,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (orderItemRecordsRefs)
                    await $_getPrefetchedData<
                      OrderRecord,
                      $OrderRecordsTable,
                      OrderItemRecord
                    >(
                      currentTable: table,
                      referencedTable: $$OrderRecordsTableReferences
                          ._orderItemRecordsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$OrderRecordsTableReferences(
                            db,
                            table,
                            p0,
                          ).orderItemRecordsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.orderId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$OrderRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OrderRecordsTable,
      OrderRecord,
      $$OrderRecordsTableFilterComposer,
      $$OrderRecordsTableOrderingComposer,
      $$OrderRecordsTableAnnotationComposer,
      $$OrderRecordsTableCreateCompanionBuilder,
      $$OrderRecordsTableUpdateCompanionBuilder,
      (OrderRecord, $$OrderRecordsTableReferences),
      OrderRecord,
      PrefetchHooks Function({bool orderItemRecordsRefs})
    >;
typedef $$OrderItemRecordsTableCreateCompanionBuilder =
    OrderItemRecordsCompanion Function({
      required String id,
      required String orderId,
      Value<String?> productId,
      Value<String?> supplierId,
      Value<String> supplierName,
      required String productName,
      required double unitPrice,
      required int quantity,
      Value<String> imageUrl,
      Value<String> itemType,
      Value<String?> unit,
      Value<String?> note,
      Value<int> rowid,
    });
typedef $$OrderItemRecordsTableUpdateCompanionBuilder =
    OrderItemRecordsCompanion Function({
      Value<String> id,
      Value<String> orderId,
      Value<String?> productId,
      Value<String?> supplierId,
      Value<String> supplierName,
      Value<String> productName,
      Value<double> unitPrice,
      Value<int> quantity,
      Value<String> imageUrl,
      Value<String> itemType,
      Value<String?> unit,
      Value<String?> note,
      Value<int> rowid,
    });

final class $$OrderItemRecordsTableReferences
    extends
        BaseReferences<_$AppDatabase, $OrderItemRecordsTable, OrderItemRecord> {
  $$OrderItemRecordsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $OrderRecordsTable _orderIdTable(_$AppDatabase db) => db.orderRecords
      .createAlias('order_item_records__order_id__order_records__id');

  $$OrderRecordsTableProcessedTableManager get orderId {
    final $_column = $_itemColumn<String>('order_id')!;

    final manager = $$OrderRecordsTableTableManager(
      $_db,
      $_db.orderRecords,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_orderIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$OrderItemRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $OrderItemRecordsTable> {
  $$OrderItemRecordsTableFilterComposer({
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

  ColumnFilters<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get supplierId => $composableBuilder(
    column: $table.supplierId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get supplierName => $composableBuilder(
    column: $table.supplierName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productName => $composableBuilder(
    column: $table.productName,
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

  ColumnFilters<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemType => $composableBuilder(
    column: $table.itemType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  $$OrderRecordsTableFilterComposer get orderId {
    final $$OrderRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.orderId,
      referencedTable: $db.orderRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrderRecordsTableFilterComposer(
            $db: $db,
            $table: $db.orderRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OrderItemRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $OrderItemRecordsTable> {
  $$OrderItemRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get supplierId => $composableBuilder(
    column: $table.supplierId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get supplierName => $composableBuilder(
    column: $table.supplierName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productName => $composableBuilder(
    column: $table.productName,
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

  ColumnOrderings<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemType => $composableBuilder(
    column: $table.itemType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  $$OrderRecordsTableOrderingComposer get orderId {
    final $$OrderRecordsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.orderId,
      referencedTable: $db.orderRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrderRecordsTableOrderingComposer(
            $db: $db,
            $table: $db.orderRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OrderItemRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OrderItemRecordsTable> {
  $$OrderItemRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumn<String> get supplierId => $composableBuilder(
    column: $table.supplierId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get supplierName => $composableBuilder(
    column: $table.supplierName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => column,
  );

  GeneratedColumn<double> get unitPrice =>
      $composableBuilder(column: $table.unitPrice, builder: (column) => column);

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<String> get imageUrl =>
      $composableBuilder(column: $table.imageUrl, builder: (column) => column);

  GeneratedColumn<String> get itemType =>
      $composableBuilder(column: $table.itemType, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  $$OrderRecordsTableAnnotationComposer get orderId {
    final $$OrderRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.orderId,
      referencedTable: $db.orderRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrderRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.orderRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OrderItemRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OrderItemRecordsTable,
          OrderItemRecord,
          $$OrderItemRecordsTableFilterComposer,
          $$OrderItemRecordsTableOrderingComposer,
          $$OrderItemRecordsTableAnnotationComposer,
          $$OrderItemRecordsTableCreateCompanionBuilder,
          $$OrderItemRecordsTableUpdateCompanionBuilder,
          (OrderItemRecord, $$OrderItemRecordsTableReferences),
          OrderItemRecord,
          PrefetchHooks Function({bool orderId})
        > {
  $$OrderItemRecordsTableTableManager(
    _$AppDatabase db,
    $OrderItemRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OrderItemRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OrderItemRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OrderItemRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> orderId = const Value.absent(),
                Value<String?> productId = const Value.absent(),
                Value<String?> supplierId = const Value.absent(),
                Value<String> supplierName = const Value.absent(),
                Value<String> productName = const Value.absent(),
                Value<double> unitPrice = const Value.absent(),
                Value<int> quantity = const Value.absent(),
                Value<String> imageUrl = const Value.absent(),
                Value<String> itemType = const Value.absent(),
                Value<String?> unit = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OrderItemRecordsCompanion(
                id: id,
                orderId: orderId,
                productId: productId,
                supplierId: supplierId,
                supplierName: supplierName,
                productName: productName,
                unitPrice: unitPrice,
                quantity: quantity,
                imageUrl: imageUrl,
                itemType: itemType,
                unit: unit,
                note: note,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String orderId,
                Value<String?> productId = const Value.absent(),
                Value<String?> supplierId = const Value.absent(),
                Value<String> supplierName = const Value.absent(),
                required String productName,
                required double unitPrice,
                required int quantity,
                Value<String> imageUrl = const Value.absent(),
                Value<String> itemType = const Value.absent(),
                Value<String?> unit = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OrderItemRecordsCompanion.insert(
                id: id,
                orderId: orderId,
                productId: productId,
                supplierId: supplierId,
                supplierName: supplierName,
                productName: productName,
                unitPrice: unitPrice,
                quantity: quantity,
                imageUrl: imageUrl,
                itemType: itemType,
                unit: unit,
                note: note,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$OrderItemRecordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({orderId = false}) {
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
                    if (orderId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.orderId,
                                referencedTable:
                                    $$OrderItemRecordsTableReferences
                                        ._orderIdTable(db),
                                referencedColumn:
                                    $$OrderItemRecordsTableReferences
                                        ._orderIdTable(db)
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

typedef $$OrderItemRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OrderItemRecordsTable,
      OrderItemRecord,
      $$OrderItemRecordsTableFilterComposer,
      $$OrderItemRecordsTableOrderingComposer,
      $$OrderItemRecordsTableAnnotationComposer,
      $$OrderItemRecordsTableCreateCompanionBuilder,
      $$OrderItemRecordsTableUpdateCompanionBuilder,
      (OrderItemRecord, $$OrderItemRecordsTableReferences),
      OrderItemRecord,
      PrefetchHooks Function({bool orderId})
    >;
typedef $$CartRecordsTableCreateCompanionBuilder =
    CartRecordsCompanion Function({
      required String id,
      Value<String?> ownerUserId,
      required String name,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$CartRecordsTableUpdateCompanionBuilder =
    CartRecordsCompanion Function({
      Value<String> id,
      Value<String?> ownerUserId,
      Value<String> name,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$CartRecordsTableReferences
    extends BaseReferences<_$AppDatabase, $CartRecordsTable, CartRecord> {
  $$CartRecordsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<
    $CartActiveSelectionRecordsTable,
    List<CartActiveSelectionRecord>
  >
  _cartActiveSelectionRecordsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.cartActiveSelectionRecords,
        aliasName: 'cart_records__id__cart_active_selection_records__cart_id',
      );

  $$CartActiveSelectionRecordsTableProcessedTableManager
  get cartActiveSelectionRecordsRefs {
    final manager = $$CartActiveSelectionRecordsTableTableManager(
      $_db,
      $_db.cartActiveSelectionRecords,
    ).filter((f) => f.cartId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _cartActiveSelectionRecordsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CartItemRecordsTable, List<CartItemRecord>>
  _cartItemRecordsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.cartItemRecords,
    aliasName: 'cart_records__id__cart_item_records__cart_id',
  );

  $$CartItemRecordsTableProcessedTableManager get cartItemRecordsRefs {
    final manager = $$CartItemRecordsTableTableManager(
      $_db,
      $_db.cartItemRecords,
    ).filter((f) => f.cartId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _cartItemRecordsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CartRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $CartRecordsTable> {
  $$CartRecordsTableFilterComposer({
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

  ColumnFilters<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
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

  Expression<bool> cartActiveSelectionRecordsRefs(
    Expression<bool> Function($$CartActiveSelectionRecordsTableFilterComposer f)
    f,
  ) {
    final $$CartActiveSelectionRecordsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.cartActiveSelectionRecords,
          getReferencedColumn: (t) => t.cartId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CartActiveSelectionRecordsTableFilterComposer(
                $db: $db,
                $table: $db.cartActiveSelectionRecords,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> cartItemRecordsRefs(
    Expression<bool> Function($$CartItemRecordsTableFilterComposer f) f,
  ) {
    final $$CartItemRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cartItemRecords,
      getReferencedColumn: (t) => t.cartId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CartItemRecordsTableFilterComposer(
            $db: $db,
            $table: $db.cartItemRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CartRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $CartRecordsTable> {
  $$CartRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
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

class $$CartRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CartRecordsTable> {
  $$CartRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> cartActiveSelectionRecordsRefs<T extends Object>(
    Expression<T> Function(
      $$CartActiveSelectionRecordsTableAnnotationComposer a,
    )
    f,
  ) {
    final $$CartActiveSelectionRecordsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.cartActiveSelectionRecords,
          getReferencedColumn: (t) => t.cartId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CartActiveSelectionRecordsTableAnnotationComposer(
                $db: $db,
                $table: $db.cartActiveSelectionRecords,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> cartItemRecordsRefs<T extends Object>(
    Expression<T> Function($$CartItemRecordsTableAnnotationComposer a) f,
  ) {
    final $$CartItemRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cartItemRecords,
      getReferencedColumn: (t) => t.cartId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CartItemRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.cartItemRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CartRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CartRecordsTable,
          CartRecord,
          $$CartRecordsTableFilterComposer,
          $$CartRecordsTableOrderingComposer,
          $$CartRecordsTableAnnotationComposer,
          $$CartRecordsTableCreateCompanionBuilder,
          $$CartRecordsTableUpdateCompanionBuilder,
          (CartRecord, $$CartRecordsTableReferences),
          CartRecord,
          PrefetchHooks Function({
            bool cartActiveSelectionRecordsRefs,
            bool cartItemRecordsRefs,
          })
        > {
  $$CartRecordsTableTableManager(_$AppDatabase db, $CartRecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CartRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CartRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CartRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> ownerUserId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CartRecordsCompanion(
                id: id,
                ownerUserId: ownerUserId,
                name: name,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> ownerUserId = const Value.absent(),
                required String name,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => CartRecordsCompanion.insert(
                id: id,
                ownerUserId: ownerUserId,
                name: name,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$CartRecordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                cartActiveSelectionRecordsRefs = false,
                cartItemRecordsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (cartActiveSelectionRecordsRefs)
                      db.cartActiveSelectionRecords,
                    if (cartItemRecordsRefs) db.cartItemRecords,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (cartActiveSelectionRecordsRefs)
                        await $_getPrefetchedData<
                          CartRecord,
                          $CartRecordsTable,
                          CartActiveSelectionRecord
                        >(
                          currentTable: table,
                          referencedTable: $$CartRecordsTableReferences
                              ._cartActiveSelectionRecordsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CartRecordsTableReferences(
                                db,
                                table,
                                p0,
                              ).cartActiveSelectionRecordsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.cartId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (cartItemRecordsRefs)
                        await $_getPrefetchedData<
                          CartRecord,
                          $CartRecordsTable,
                          CartItemRecord
                        >(
                          currentTable: table,
                          referencedTable: $$CartRecordsTableReferences
                              ._cartItemRecordsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CartRecordsTableReferences(
                                db,
                                table,
                                p0,
                              ).cartItemRecordsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.cartId == item.id,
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

typedef $$CartRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CartRecordsTable,
      CartRecord,
      $$CartRecordsTableFilterComposer,
      $$CartRecordsTableOrderingComposer,
      $$CartRecordsTableAnnotationComposer,
      $$CartRecordsTableCreateCompanionBuilder,
      $$CartRecordsTableUpdateCompanionBuilder,
      (CartRecord, $$CartRecordsTableReferences),
      CartRecord,
      PrefetchHooks Function({
        bool cartActiveSelectionRecordsRefs,
        bool cartItemRecordsRefs,
      })
    >;
typedef $$CartActiveSelectionRecordsTableCreateCompanionBuilder =
    CartActiveSelectionRecordsCompanion Function({
      required String ownerUserId,
      required String cartId,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$CartActiveSelectionRecordsTableUpdateCompanionBuilder =
    CartActiveSelectionRecordsCompanion Function({
      Value<String> ownerUserId,
      Value<String> cartId,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$CartActiveSelectionRecordsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $CartActiveSelectionRecordsTable,
          CartActiveSelectionRecord
        > {
  $$CartActiveSelectionRecordsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CartRecordsTable _cartIdTable(_$AppDatabase db) => db.cartRecords
      .createAlias('cart_active_selection_records__cart_id__cart_records__id');

  $$CartRecordsTableProcessedTableManager get cartId {
    final $_column = $_itemColumn<String>('cart_id')!;

    final manager = $$CartRecordsTableTableManager(
      $_db,
      $_db.cartRecords,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cartIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CartActiveSelectionRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $CartActiveSelectionRecordsTable> {
  $$CartActiveSelectionRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CartRecordsTableFilterComposer get cartId {
    final $$CartRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cartId,
      referencedTable: $db.cartRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CartRecordsTableFilterComposer(
            $db: $db,
            $table: $db.cartRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CartActiveSelectionRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $CartActiveSelectionRecordsTable> {
  $$CartActiveSelectionRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CartRecordsTableOrderingComposer get cartId {
    final $$CartRecordsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cartId,
      referencedTable: $db.cartRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CartRecordsTableOrderingComposer(
            $db: $db,
            $table: $db.cartRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CartActiveSelectionRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CartActiveSelectionRecordsTable> {
  $$CartActiveSelectionRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$CartRecordsTableAnnotationComposer get cartId {
    final $$CartRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cartId,
      referencedTable: $db.cartRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CartRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.cartRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CartActiveSelectionRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CartActiveSelectionRecordsTable,
          CartActiveSelectionRecord,
          $$CartActiveSelectionRecordsTableFilterComposer,
          $$CartActiveSelectionRecordsTableOrderingComposer,
          $$CartActiveSelectionRecordsTableAnnotationComposer,
          $$CartActiveSelectionRecordsTableCreateCompanionBuilder,
          $$CartActiveSelectionRecordsTableUpdateCompanionBuilder,
          (
            CartActiveSelectionRecord,
            $$CartActiveSelectionRecordsTableReferences,
          ),
          CartActiveSelectionRecord,
          PrefetchHooks Function({bool cartId})
        > {
  $$CartActiveSelectionRecordsTableTableManager(
    _$AppDatabase db,
    $CartActiveSelectionRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CartActiveSelectionRecordsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$CartActiveSelectionRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CartActiveSelectionRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> ownerUserId = const Value.absent(),
                Value<String> cartId = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CartActiveSelectionRecordsCompanion(
                ownerUserId: ownerUserId,
                cartId: cartId,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String ownerUserId,
                required String cartId,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => CartActiveSelectionRecordsCompanion.insert(
                ownerUserId: ownerUserId,
                cartId: cartId,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$CartActiveSelectionRecordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({cartId = false}) {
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
                    if (cartId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.cartId,
                                referencedTable:
                                    $$CartActiveSelectionRecordsTableReferences
                                        ._cartIdTable(db),
                                referencedColumn:
                                    $$CartActiveSelectionRecordsTableReferences
                                        ._cartIdTable(db)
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

typedef $$CartActiveSelectionRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CartActiveSelectionRecordsTable,
      CartActiveSelectionRecord,
      $$CartActiveSelectionRecordsTableFilterComposer,
      $$CartActiveSelectionRecordsTableOrderingComposer,
      $$CartActiveSelectionRecordsTableAnnotationComposer,
      $$CartActiveSelectionRecordsTableCreateCompanionBuilder,
      $$CartActiveSelectionRecordsTableUpdateCompanionBuilder,
      (CartActiveSelectionRecord, $$CartActiveSelectionRecordsTableReferences),
      CartActiveSelectionRecord,
      PrefetchHooks Function({bool cartId})
    >;
typedef $$CartItemRecordsTableCreateCompanionBuilder =
    CartItemRecordsCompanion Function({
      required String id,
      required String cartId,
      Value<String> kind,
      Value<String?> productId,
      Value<String> supplierId,
      Value<String> supplierName,
      required String productName,
      required double price,
      Value<String> imageUrl,
      Value<String?> localImagePath,
      Value<String> category,
      Value<String> brand,
      Value<bool> isAvailable,
      Value<String> description,
      Value<String> colorsJson,
      Value<int> productQuantity,
      Value<double> discount,
      Value<double> rating,
      Value<String> syncStatus,
      Value<String?> syncError,
      Value<DateTime?> productCreatedAt,
      Value<DateTime?> productUpdatedAt,
      required int cartQuantity,
      required int sortOrder,
      required DateTime updatedAt,
      Value<String?> unit,
      Value<String?> note,
      Value<int> rowid,
    });
typedef $$CartItemRecordsTableUpdateCompanionBuilder =
    CartItemRecordsCompanion Function({
      Value<String> id,
      Value<String> cartId,
      Value<String> kind,
      Value<String?> productId,
      Value<String> supplierId,
      Value<String> supplierName,
      Value<String> productName,
      Value<double> price,
      Value<String> imageUrl,
      Value<String?> localImagePath,
      Value<String> category,
      Value<String> brand,
      Value<bool> isAvailable,
      Value<String> description,
      Value<String> colorsJson,
      Value<int> productQuantity,
      Value<double> discount,
      Value<double> rating,
      Value<String> syncStatus,
      Value<String?> syncError,
      Value<DateTime?> productCreatedAt,
      Value<DateTime?> productUpdatedAt,
      Value<int> cartQuantity,
      Value<int> sortOrder,
      Value<DateTime> updatedAt,
      Value<String?> unit,
      Value<String?> note,
      Value<int> rowid,
    });

final class $$CartItemRecordsTableReferences
    extends
        BaseReferences<_$AppDatabase, $CartItemRecordsTable, CartItemRecord> {
  $$CartItemRecordsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CartRecordsTable _cartIdTable(_$AppDatabase db) => db.cartRecords
      .createAlias('cart_item_records__cart_id__cart_records__id');

  $$CartRecordsTableProcessedTableManager get cartId {
    final $_column = $_itemColumn<String>('cart_id')!;

    final manager = $$CartRecordsTableTableManager(
      $_db,
      $_db.cartRecords,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cartIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CartItemRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $CartItemRecordsTable> {
  $$CartItemRecordsTableFilterComposer({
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

  ColumnFilters<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get supplierId => $composableBuilder(
    column: $table.supplierId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get supplierName => $composableBuilder(
    column: $table.supplierName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localImagePath => $composableBuilder(
    column: $table.localImagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isAvailable => $composableBuilder(
    column: $table.isAvailable,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get colorsJson => $composableBuilder(
    column: $table.colorsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get productQuantity => $composableBuilder(
    column: $table.productQuantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get discount => $composableBuilder(
    column: $table.discount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncError => $composableBuilder(
    column: $table.syncError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get productCreatedAt => $composableBuilder(
    column: $table.productCreatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get productUpdatedAt => $composableBuilder(
    column: $table.productUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cartQuantity => $composableBuilder(
    column: $table.cartQuantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  $$CartRecordsTableFilterComposer get cartId {
    final $$CartRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cartId,
      referencedTable: $db.cartRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CartRecordsTableFilterComposer(
            $db: $db,
            $table: $db.cartRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CartItemRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $CartItemRecordsTable> {
  $$CartItemRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get supplierId => $composableBuilder(
    column: $table.supplierId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get supplierName => $composableBuilder(
    column: $table.supplierName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localImagePath => $composableBuilder(
    column: $table.localImagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isAvailable => $composableBuilder(
    column: $table.isAvailable,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get colorsJson => $composableBuilder(
    column: $table.colorsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get productQuantity => $composableBuilder(
    column: $table.productQuantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get discount => $composableBuilder(
    column: $table.discount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncError => $composableBuilder(
    column: $table.syncError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get productCreatedAt => $composableBuilder(
    column: $table.productCreatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get productUpdatedAt => $composableBuilder(
    column: $table.productUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cartQuantity => $composableBuilder(
    column: $table.cartQuantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  $$CartRecordsTableOrderingComposer get cartId {
    final $$CartRecordsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cartId,
      referencedTable: $db.cartRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CartRecordsTableOrderingComposer(
            $db: $db,
            $table: $db.cartRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CartItemRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CartItemRecordsTable> {
  $$CartItemRecordsTableAnnotationComposer({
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

  GeneratedColumn<String> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumn<String> get supplierId => $composableBuilder(
    column: $table.supplierId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get supplierName => $composableBuilder(
    column: $table.supplierName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => column,
  );

  GeneratedColumn<double> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  GeneratedColumn<String> get imageUrl =>
      $composableBuilder(column: $table.imageUrl, builder: (column) => column);

  GeneratedColumn<String> get localImagePath => $composableBuilder(
    column: $table.localImagePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get brand =>
      $composableBuilder(column: $table.brand, builder: (column) => column);

  GeneratedColumn<bool> get isAvailable => $composableBuilder(
    column: $table.isAvailable,
    builder: (column) => column,
  );

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get colorsJson => $composableBuilder(
    column: $table.colorsJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get productQuantity => $composableBuilder(
    column: $table.productQuantity,
    builder: (column) => column,
  );

  GeneratedColumn<double> get discount =>
      $composableBuilder(column: $table.discount, builder: (column) => column);

  GeneratedColumn<double> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncError =>
      $composableBuilder(column: $table.syncError, builder: (column) => column);

  GeneratedColumn<DateTime> get productCreatedAt => $composableBuilder(
    column: $table.productCreatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get productUpdatedAt => $composableBuilder(
    column: $table.productUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get cartQuantity => $composableBuilder(
    column: $table.cartQuantity,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  $$CartRecordsTableAnnotationComposer get cartId {
    final $$CartRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cartId,
      referencedTable: $db.cartRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CartRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.cartRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CartItemRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CartItemRecordsTable,
          CartItemRecord,
          $$CartItemRecordsTableFilterComposer,
          $$CartItemRecordsTableOrderingComposer,
          $$CartItemRecordsTableAnnotationComposer,
          $$CartItemRecordsTableCreateCompanionBuilder,
          $$CartItemRecordsTableUpdateCompanionBuilder,
          (CartItemRecord, $$CartItemRecordsTableReferences),
          CartItemRecord,
          PrefetchHooks Function({bool cartId})
        > {
  $$CartItemRecordsTableTableManager(
    _$AppDatabase db,
    $CartItemRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CartItemRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CartItemRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CartItemRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> cartId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> productId = const Value.absent(),
                Value<String> supplierId = const Value.absent(),
                Value<String> supplierName = const Value.absent(),
                Value<String> productName = const Value.absent(),
                Value<double> price = const Value.absent(),
                Value<String> imageUrl = const Value.absent(),
                Value<String?> localImagePath = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> brand = const Value.absent(),
                Value<bool> isAvailable = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> colorsJson = const Value.absent(),
                Value<int> productQuantity = const Value.absent(),
                Value<double> discount = const Value.absent(),
                Value<double> rating = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<String?> syncError = const Value.absent(),
                Value<DateTime?> productCreatedAt = const Value.absent(),
                Value<DateTime?> productUpdatedAt = const Value.absent(),
                Value<int> cartQuantity = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String?> unit = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CartItemRecordsCompanion(
                id: id,
                cartId: cartId,
                kind: kind,
                productId: productId,
                supplierId: supplierId,
                supplierName: supplierName,
                productName: productName,
                price: price,
                imageUrl: imageUrl,
                localImagePath: localImagePath,
                category: category,
                brand: brand,
                isAvailable: isAvailable,
                description: description,
                colorsJson: colorsJson,
                productQuantity: productQuantity,
                discount: discount,
                rating: rating,
                syncStatus: syncStatus,
                syncError: syncError,
                productCreatedAt: productCreatedAt,
                productUpdatedAt: productUpdatedAt,
                cartQuantity: cartQuantity,
                sortOrder: sortOrder,
                updatedAt: updatedAt,
                unit: unit,
                note: note,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String cartId,
                Value<String> kind = const Value.absent(),
                Value<String?> productId = const Value.absent(),
                Value<String> supplierId = const Value.absent(),
                Value<String> supplierName = const Value.absent(),
                required String productName,
                required double price,
                Value<String> imageUrl = const Value.absent(),
                Value<String?> localImagePath = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> brand = const Value.absent(),
                Value<bool> isAvailable = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> colorsJson = const Value.absent(),
                Value<int> productQuantity = const Value.absent(),
                Value<double> discount = const Value.absent(),
                Value<double> rating = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<String?> syncError = const Value.absent(),
                Value<DateTime?> productCreatedAt = const Value.absent(),
                Value<DateTime?> productUpdatedAt = const Value.absent(),
                required int cartQuantity,
                required int sortOrder,
                required DateTime updatedAt,
                Value<String?> unit = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CartItemRecordsCompanion.insert(
                id: id,
                cartId: cartId,
                kind: kind,
                productId: productId,
                supplierId: supplierId,
                supplierName: supplierName,
                productName: productName,
                price: price,
                imageUrl: imageUrl,
                localImagePath: localImagePath,
                category: category,
                brand: brand,
                isAvailable: isAvailable,
                description: description,
                colorsJson: colorsJson,
                productQuantity: productQuantity,
                discount: discount,
                rating: rating,
                syncStatus: syncStatus,
                syncError: syncError,
                productCreatedAt: productCreatedAt,
                productUpdatedAt: productUpdatedAt,
                cartQuantity: cartQuantity,
                sortOrder: sortOrder,
                updatedAt: updatedAt,
                unit: unit,
                note: note,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$CartItemRecordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({cartId = false}) {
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
                    if (cartId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.cartId,
                                referencedTable:
                                    $$CartItemRecordsTableReferences
                                        ._cartIdTable(db),
                                referencedColumn:
                                    $$CartItemRecordsTableReferences
                                        ._cartIdTable(db)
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

typedef $$CartItemRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CartItemRecordsTable,
      CartItemRecord,
      $$CartItemRecordsTableFilterComposer,
      $$CartItemRecordsTableOrderingComposer,
      $$CartItemRecordsTableAnnotationComposer,
      $$CartItemRecordsTableCreateCompanionBuilder,
      $$CartItemRecordsTableUpdateCompanionBuilder,
      (CartItemRecord, $$CartItemRecordsTableReferences),
      CartItemRecord,
      PrefetchHooks Function({bool cartId})
    >;
typedef $$NotificationRecordsTableCreateCompanionBuilder =
    NotificationRecordsCompanion Function({
      required String userId,
      required String id,
      required String type,
      required String title,
      required String body,
      Value<String> dataJson,
      Value<bool> isRead,
      Value<DateTime?> readAt,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$NotificationRecordsTableUpdateCompanionBuilder =
    NotificationRecordsCompanion Function({
      Value<String> userId,
      Value<String> id,
      Value<String> type,
      Value<String> title,
      Value<String> body,
      Value<String> dataJson,
      Value<bool> isRead,
      Value<DateTime?> readAt,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$NotificationRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $NotificationRecordsTable> {
  $$NotificationRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dataJson => $composableBuilder(
    column: $table.dataJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isRead => $composableBuilder(
    column: $table.isRead,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get readAt => $composableBuilder(
    column: $table.readAt,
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
}

class $$NotificationRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $NotificationRecordsTable> {
  $$NotificationRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dataJson => $composableBuilder(
    column: $table.dataJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isRead => $composableBuilder(
    column: $table.isRead,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get readAt => $composableBuilder(
    column: $table.readAt,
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

class $$NotificationRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $NotificationRecordsTable> {
  $$NotificationRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get dataJson =>
      $composableBuilder(column: $table.dataJson, builder: (column) => column);

  GeneratedColumn<bool> get isRead =>
      $composableBuilder(column: $table.isRead, builder: (column) => column);

  GeneratedColumn<DateTime> get readAt =>
      $composableBuilder(column: $table.readAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$NotificationRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NotificationRecordsTable,
          NotificationRecord,
          $$NotificationRecordsTableFilterComposer,
          $$NotificationRecordsTableOrderingComposer,
          $$NotificationRecordsTableAnnotationComposer,
          $$NotificationRecordsTableCreateCompanionBuilder,
          $$NotificationRecordsTableUpdateCompanionBuilder,
          (
            NotificationRecord,
            BaseReferences<
              _$AppDatabase,
              $NotificationRecordsTable,
              NotificationRecord
            >,
          ),
          NotificationRecord,
          PrefetchHooks Function()
        > {
  $$NotificationRecordsTableTableManager(
    _$AppDatabase db,
    $NotificationRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotificationRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NotificationRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$NotificationRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> userId = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String> dataJson = const Value.absent(),
                Value<bool> isRead = const Value.absent(),
                Value<DateTime?> readAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NotificationRecordsCompanion(
                userId: userId,
                id: id,
                type: type,
                title: title,
                body: body,
                dataJson: dataJson,
                isRead: isRead,
                readAt: readAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String userId,
                required String id,
                required String type,
                required String title,
                required String body,
                Value<String> dataJson = const Value.absent(),
                Value<bool> isRead = const Value.absent(),
                Value<DateTime?> readAt = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => NotificationRecordsCompanion.insert(
                userId: userId,
                id: id,
                type: type,
                title: title,
                body: body,
                dataJson: dataJson,
                isRead: isRead,
                readAt: readAt,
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

typedef $$NotificationRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NotificationRecordsTable,
      NotificationRecord,
      $$NotificationRecordsTableFilterComposer,
      $$NotificationRecordsTableOrderingComposer,
      $$NotificationRecordsTableAnnotationComposer,
      $$NotificationRecordsTableCreateCompanionBuilder,
      $$NotificationRecordsTableUpdateCompanionBuilder,
      (
        NotificationRecord,
        BaseReferences<
          _$AppDatabase,
          $NotificationRecordsTable,
          NotificationRecord
        >,
      ),
      NotificationRecord,
      PrefetchHooks Function()
    >;
typedef $$SyncOperationsTableCreateCompanionBuilder =
    SyncOperationsCompanion Function({
      required String id,
      Value<String?> ownerUserId,
      required String entityType,
      required String entityId,
      required String operation,
      required String payloadJson,
      Value<String> status,
      Value<int> attempts,
      Value<String?> lastError,
      Value<DateTime?> nextAttemptAt,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$SyncOperationsTableUpdateCompanionBuilder =
    SyncOperationsCompanion Function({
      Value<String> id,
      Value<String?> ownerUserId,
      Value<String> entityType,
      Value<String> entityId,
      Value<String> operation,
      Value<String> payloadJson,
      Value<String> status,
      Value<int> attempts,
      Value<String?> lastError,
      Value<DateTime?> nextAttemptAt,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$SyncOperationsTableFilterComposer
    extends Composer<_$AppDatabase, $SyncOperationsTable> {
  $$SyncOperationsTableFilterComposer({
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

  ColumnFilters<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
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

  ColumnFilters<String> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncOperationsTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncOperationsTable> {
  $$SyncOperationsTableOrderingComposer({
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

  ColumnOrderings<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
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

  ColumnOrderings<String> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncOperationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncOperationsTable> {
  $$SyncOperationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get operation =>
      $composableBuilder(column: $table.operation, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$SyncOperationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncOperationsTable,
          SyncOperation,
          $$SyncOperationsTableFilterComposer,
          $$SyncOperationsTableOrderingComposer,
          $$SyncOperationsTableAnnotationComposer,
          $$SyncOperationsTableCreateCompanionBuilder,
          $$SyncOperationsTableUpdateCompanionBuilder,
          (
            SyncOperation,
            BaseReferences<_$AppDatabase, $SyncOperationsTable, SyncOperation>,
          ),
          SyncOperation,
          PrefetchHooks Function()
        > {
  $$SyncOperationsTableTableManager(
    _$AppDatabase db,
    $SyncOperationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncOperationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncOperationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncOperationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> ownerUserId = const Value.absent(),
                Value<String> entityType = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<String> operation = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<DateTime?> nextAttemptAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncOperationsCompanion(
                id: id,
                ownerUserId: ownerUserId,
                entityType: entityType,
                entityId: entityId,
                operation: operation,
                payloadJson: payloadJson,
                status: status,
                attempts: attempts,
                lastError: lastError,
                nextAttemptAt: nextAttemptAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> ownerUserId = const Value.absent(),
                required String entityType,
                required String entityId,
                required String operation,
                required String payloadJson,
                Value<String> status = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<DateTime?> nextAttemptAt = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => SyncOperationsCompanion.insert(
                id: id,
                ownerUserId: ownerUserId,
                entityType: entityType,
                entityId: entityId,
                operation: operation,
                payloadJson: payloadJson,
                status: status,
                attempts: attempts,
                lastError: lastError,
                nextAttemptAt: nextAttemptAt,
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

typedef $$SyncOperationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncOperationsTable,
      SyncOperation,
      $$SyncOperationsTableFilterComposer,
      $$SyncOperationsTableOrderingComposer,
      $$SyncOperationsTableAnnotationComposer,
      $$SyncOperationsTableCreateCompanionBuilder,
      $$SyncOperationsTableUpdateCompanionBuilder,
      (
        SyncOperation,
        BaseReferences<_$AppDatabase, $SyncOperationsTable, SyncOperation>,
      ),
      SyncOperation,
      PrefetchHooks Function()
    >;
typedef $$EmployeeWorkScheduleRecordsTableCreateCompanionBuilder =
    EmployeeWorkScheduleRecordsCompanion Function({
      required String id,
      required String ownerUserId,
      required String businessMembershipId,
      required String businessLocationId,
      required int dayOfWeek,
      Value<bool> isRestDay,
      Value<String?> startsAt,
      Value<String?> endsAt,
      Value<int> endDayOffset,
      required String effectiveFrom,
      Value<String?> effectiveTo,
      Value<int> version,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$EmployeeWorkScheduleRecordsTableUpdateCompanionBuilder =
    EmployeeWorkScheduleRecordsCompanion Function({
      Value<String> id,
      Value<String> ownerUserId,
      Value<String> businessMembershipId,
      Value<String> businessLocationId,
      Value<int> dayOfWeek,
      Value<bool> isRestDay,
      Value<String?> startsAt,
      Value<String?> endsAt,
      Value<int> endDayOffset,
      Value<String> effectiveFrom,
      Value<String?> effectiveTo,
      Value<int> version,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$EmployeeWorkScheduleRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $EmployeeWorkScheduleRecordsTable> {
  $$EmployeeWorkScheduleRecordsTableFilterComposer({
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

  ColumnFilters<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get businessMembershipId => $composableBuilder(
    column: $table.businessMembershipId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get businessLocationId => $composableBuilder(
    column: $table.businessLocationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dayOfWeek => $composableBuilder(
    column: $table.dayOfWeek,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isRestDay => $composableBuilder(
    column: $table.isRestDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startsAt => $composableBuilder(
    column: $table.startsAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endsAt => $composableBuilder(
    column: $table.endsAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endDayOffset => $composableBuilder(
    column: $table.endDayOffset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get effectiveFrom => $composableBuilder(
    column: $table.effectiveFrom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get effectiveTo => $composableBuilder(
    column: $table.effectiveTo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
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
}

class $$EmployeeWorkScheduleRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $EmployeeWorkScheduleRecordsTable> {
  $$EmployeeWorkScheduleRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get businessMembershipId => $composableBuilder(
    column: $table.businessMembershipId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get businessLocationId => $composableBuilder(
    column: $table.businessLocationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dayOfWeek => $composableBuilder(
    column: $table.dayOfWeek,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isRestDay => $composableBuilder(
    column: $table.isRestDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startsAt => $composableBuilder(
    column: $table.startsAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endsAt => $composableBuilder(
    column: $table.endsAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endDayOffset => $composableBuilder(
    column: $table.endDayOffset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get effectiveFrom => $composableBuilder(
    column: $table.effectiveFrom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get effectiveTo => $composableBuilder(
    column: $table.effectiveTo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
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

class $$EmployeeWorkScheduleRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EmployeeWorkScheduleRecordsTable> {
  $$EmployeeWorkScheduleRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get businessMembershipId => $composableBuilder(
    column: $table.businessMembershipId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get businessLocationId => $composableBuilder(
    column: $table.businessLocationId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dayOfWeek =>
      $composableBuilder(column: $table.dayOfWeek, builder: (column) => column);

  GeneratedColumn<bool> get isRestDay =>
      $composableBuilder(column: $table.isRestDay, builder: (column) => column);

  GeneratedColumn<String> get startsAt =>
      $composableBuilder(column: $table.startsAt, builder: (column) => column);

  GeneratedColumn<String> get endsAt =>
      $composableBuilder(column: $table.endsAt, builder: (column) => column);

  GeneratedColumn<int> get endDayOffset => $composableBuilder(
    column: $table.endDayOffset,
    builder: (column) => column,
  );

  GeneratedColumn<String> get effectiveFrom => $composableBuilder(
    column: $table.effectiveFrom,
    builder: (column) => column,
  );

  GeneratedColumn<String> get effectiveTo => $composableBuilder(
    column: $table.effectiveTo,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$EmployeeWorkScheduleRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EmployeeWorkScheduleRecordsTable,
          EmployeeWorkScheduleRecord,
          $$EmployeeWorkScheduleRecordsTableFilterComposer,
          $$EmployeeWorkScheduleRecordsTableOrderingComposer,
          $$EmployeeWorkScheduleRecordsTableAnnotationComposer,
          $$EmployeeWorkScheduleRecordsTableCreateCompanionBuilder,
          $$EmployeeWorkScheduleRecordsTableUpdateCompanionBuilder,
          (
            EmployeeWorkScheduleRecord,
            BaseReferences<
              _$AppDatabase,
              $EmployeeWorkScheduleRecordsTable,
              EmployeeWorkScheduleRecord
            >,
          ),
          EmployeeWorkScheduleRecord,
          PrefetchHooks Function()
        > {
  $$EmployeeWorkScheduleRecordsTableTableManager(
    _$AppDatabase db,
    $EmployeeWorkScheduleRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EmployeeWorkScheduleRecordsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$EmployeeWorkScheduleRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$EmployeeWorkScheduleRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> ownerUserId = const Value.absent(),
                Value<String> businessMembershipId = const Value.absent(),
                Value<String> businessLocationId = const Value.absent(),
                Value<int> dayOfWeek = const Value.absent(),
                Value<bool> isRestDay = const Value.absent(),
                Value<String?> startsAt = const Value.absent(),
                Value<String?> endsAt = const Value.absent(),
                Value<int> endDayOffset = const Value.absent(),
                Value<String> effectiveFrom = const Value.absent(),
                Value<String?> effectiveTo = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EmployeeWorkScheduleRecordsCompanion(
                id: id,
                ownerUserId: ownerUserId,
                businessMembershipId: businessMembershipId,
                businessLocationId: businessLocationId,
                dayOfWeek: dayOfWeek,
                isRestDay: isRestDay,
                startsAt: startsAt,
                endsAt: endsAt,
                endDayOffset: endDayOffset,
                effectiveFrom: effectiveFrom,
                effectiveTo: effectiveTo,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String ownerUserId,
                required String businessMembershipId,
                required String businessLocationId,
                required int dayOfWeek,
                Value<bool> isRestDay = const Value.absent(),
                Value<String?> startsAt = const Value.absent(),
                Value<String?> endsAt = const Value.absent(),
                Value<int> endDayOffset = const Value.absent(),
                required String effectiveFrom,
                Value<String?> effectiveTo = const Value.absent(),
                Value<int> version = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => EmployeeWorkScheduleRecordsCompanion.insert(
                id: id,
                ownerUserId: ownerUserId,
                businessMembershipId: businessMembershipId,
                businessLocationId: businessLocationId,
                dayOfWeek: dayOfWeek,
                isRestDay: isRestDay,
                startsAt: startsAt,
                endsAt: endsAt,
                endDayOffset: endDayOffset,
                effectiveFrom: effectiveFrom,
                effectiveTo: effectiveTo,
                version: version,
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

typedef $$EmployeeWorkScheduleRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EmployeeWorkScheduleRecordsTable,
      EmployeeWorkScheduleRecord,
      $$EmployeeWorkScheduleRecordsTableFilterComposer,
      $$EmployeeWorkScheduleRecordsTableOrderingComposer,
      $$EmployeeWorkScheduleRecordsTableAnnotationComposer,
      $$EmployeeWorkScheduleRecordsTableCreateCompanionBuilder,
      $$EmployeeWorkScheduleRecordsTableUpdateCompanionBuilder,
      (
        EmployeeWorkScheduleRecord,
        BaseReferences<
          _$AppDatabase,
          $EmployeeWorkScheduleRecordsTable,
          EmployeeWorkScheduleRecord
        >,
      ),
      EmployeeWorkScheduleRecord,
      PrefetchHooks Function()
    >;
typedef $$AttendanceRecordsTableCreateCompanionBuilder =
    AttendanceRecordsCompanion Function({
      required String id,
      required String ownerUserId,
      Value<String?> serverAttendanceId,
      required String businessMembershipId,
      required String businessLocationId,
      required String timezoneAtEvent,
      required String workDate,
      Value<DateTime?> checkInReportedAt,
      Value<DateTime?> checkInReceivedAt,
      Value<DateTime?> checkInAt,
      required String checkInSource,
      Value<bool> checkInTimeTrusted,
      Value<String> checkInApprovalStatus,
      Value<String?> checkInApprovedByUserId,
      Value<DateTime?> checkInApprovedAt,
      Value<String?> checkInApprovalReason,
      Value<DateTime?> checkOutReportedAt,
      Value<DateTime?> checkOutReceivedAt,
      Value<DateTime?> checkOutAt,
      Value<String?> checkOutSource,
      Value<bool> checkOutTimeTrusted,
      Value<String> checkOutApprovalStatus,
      Value<String?> checkOutApprovedByUserId,
      Value<DateTime?> checkOutApprovedAt,
      Value<String?> checkOutApprovalReason,
      Value<String?> recordedByUserId,
      Value<String?> notes,
      Value<String?> correctedByUserId,
      Value<String?> correctionReason,
      Value<DateTime?> correctedAt,
      Value<bool> requiresReview,
      Value<int> version,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$AttendanceRecordsTableUpdateCompanionBuilder =
    AttendanceRecordsCompanion Function({
      Value<String> id,
      Value<String> ownerUserId,
      Value<String?> serverAttendanceId,
      Value<String> businessMembershipId,
      Value<String> businessLocationId,
      Value<String> timezoneAtEvent,
      Value<String> workDate,
      Value<DateTime?> checkInReportedAt,
      Value<DateTime?> checkInReceivedAt,
      Value<DateTime?> checkInAt,
      Value<String> checkInSource,
      Value<bool> checkInTimeTrusted,
      Value<String> checkInApprovalStatus,
      Value<String?> checkInApprovedByUserId,
      Value<DateTime?> checkInApprovedAt,
      Value<String?> checkInApprovalReason,
      Value<DateTime?> checkOutReportedAt,
      Value<DateTime?> checkOutReceivedAt,
      Value<DateTime?> checkOutAt,
      Value<String?> checkOutSource,
      Value<bool> checkOutTimeTrusted,
      Value<String> checkOutApprovalStatus,
      Value<String?> checkOutApprovedByUserId,
      Value<DateTime?> checkOutApprovedAt,
      Value<String?> checkOutApprovalReason,
      Value<String?> recordedByUserId,
      Value<String?> notes,
      Value<String?> correctedByUserId,
      Value<String?> correctionReason,
      Value<DateTime?> correctedAt,
      Value<bool> requiresReview,
      Value<int> version,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$AttendanceRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $AttendanceRecordsTable> {
  $$AttendanceRecordsTableFilterComposer({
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

  ColumnFilters<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverAttendanceId => $composableBuilder(
    column: $table.serverAttendanceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get businessMembershipId => $composableBuilder(
    column: $table.businessMembershipId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get businessLocationId => $composableBuilder(
    column: $table.businessLocationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timezoneAtEvent => $composableBuilder(
    column: $table.timezoneAtEvent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get workDate => $composableBuilder(
    column: $table.workDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get checkInReportedAt => $composableBuilder(
    column: $table.checkInReportedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get checkInReceivedAt => $composableBuilder(
    column: $table.checkInReceivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get checkInAt => $composableBuilder(
    column: $table.checkInAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get checkInSource => $composableBuilder(
    column: $table.checkInSource,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get checkInTimeTrusted => $composableBuilder(
    column: $table.checkInTimeTrusted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get checkInApprovalStatus => $composableBuilder(
    column: $table.checkInApprovalStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get checkInApprovedByUserId => $composableBuilder(
    column: $table.checkInApprovedByUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get checkInApprovedAt => $composableBuilder(
    column: $table.checkInApprovedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get checkInApprovalReason => $composableBuilder(
    column: $table.checkInApprovalReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get checkOutReportedAt => $composableBuilder(
    column: $table.checkOutReportedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get checkOutReceivedAt => $composableBuilder(
    column: $table.checkOutReceivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get checkOutAt => $composableBuilder(
    column: $table.checkOutAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get checkOutSource => $composableBuilder(
    column: $table.checkOutSource,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get checkOutTimeTrusted => $composableBuilder(
    column: $table.checkOutTimeTrusted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get checkOutApprovalStatus => $composableBuilder(
    column: $table.checkOutApprovalStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get checkOutApprovedByUserId => $composableBuilder(
    column: $table.checkOutApprovedByUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get checkOutApprovedAt => $composableBuilder(
    column: $table.checkOutApprovedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get checkOutApprovalReason => $composableBuilder(
    column: $table.checkOutApprovalReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recordedByUserId => $composableBuilder(
    column: $table.recordedByUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get correctedByUserId => $composableBuilder(
    column: $table.correctedByUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get correctionReason => $composableBuilder(
    column: $table.correctionReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get correctedAt => $composableBuilder(
    column: $table.correctedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get requiresReview => $composableBuilder(
    column: $table.requiresReview,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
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
}

class $$AttendanceRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $AttendanceRecordsTable> {
  $$AttendanceRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverAttendanceId => $composableBuilder(
    column: $table.serverAttendanceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get businessMembershipId => $composableBuilder(
    column: $table.businessMembershipId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get businessLocationId => $composableBuilder(
    column: $table.businessLocationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timezoneAtEvent => $composableBuilder(
    column: $table.timezoneAtEvent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get workDate => $composableBuilder(
    column: $table.workDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get checkInReportedAt => $composableBuilder(
    column: $table.checkInReportedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get checkInReceivedAt => $composableBuilder(
    column: $table.checkInReceivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get checkInAt => $composableBuilder(
    column: $table.checkInAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get checkInSource => $composableBuilder(
    column: $table.checkInSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get checkInTimeTrusted => $composableBuilder(
    column: $table.checkInTimeTrusted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get checkInApprovalStatus => $composableBuilder(
    column: $table.checkInApprovalStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get checkInApprovedByUserId => $composableBuilder(
    column: $table.checkInApprovedByUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get checkInApprovedAt => $composableBuilder(
    column: $table.checkInApprovedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get checkInApprovalReason => $composableBuilder(
    column: $table.checkInApprovalReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get checkOutReportedAt => $composableBuilder(
    column: $table.checkOutReportedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get checkOutReceivedAt => $composableBuilder(
    column: $table.checkOutReceivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get checkOutAt => $composableBuilder(
    column: $table.checkOutAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get checkOutSource => $composableBuilder(
    column: $table.checkOutSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get checkOutTimeTrusted => $composableBuilder(
    column: $table.checkOutTimeTrusted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get checkOutApprovalStatus => $composableBuilder(
    column: $table.checkOutApprovalStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get checkOutApprovedByUserId => $composableBuilder(
    column: $table.checkOutApprovedByUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get checkOutApprovedAt => $composableBuilder(
    column: $table.checkOutApprovedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get checkOutApprovalReason => $composableBuilder(
    column: $table.checkOutApprovalReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recordedByUserId => $composableBuilder(
    column: $table.recordedByUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get correctedByUserId => $composableBuilder(
    column: $table.correctedByUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get correctionReason => $composableBuilder(
    column: $table.correctionReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get correctedAt => $composableBuilder(
    column: $table.correctedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get requiresReview => $composableBuilder(
    column: $table.requiresReview,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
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

class $$AttendanceRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AttendanceRecordsTable> {
  $$AttendanceRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get serverAttendanceId => $composableBuilder(
    column: $table.serverAttendanceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get businessMembershipId => $composableBuilder(
    column: $table.businessMembershipId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get businessLocationId => $composableBuilder(
    column: $table.businessLocationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get timezoneAtEvent => $composableBuilder(
    column: $table.timezoneAtEvent,
    builder: (column) => column,
  );

  GeneratedColumn<String> get workDate =>
      $composableBuilder(column: $table.workDate, builder: (column) => column);

  GeneratedColumn<DateTime> get checkInReportedAt => $composableBuilder(
    column: $table.checkInReportedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get checkInReceivedAt => $composableBuilder(
    column: $table.checkInReceivedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get checkInAt =>
      $composableBuilder(column: $table.checkInAt, builder: (column) => column);

  GeneratedColumn<String> get checkInSource => $composableBuilder(
    column: $table.checkInSource,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get checkInTimeTrusted => $composableBuilder(
    column: $table.checkInTimeTrusted,
    builder: (column) => column,
  );

  GeneratedColumn<String> get checkInApprovalStatus => $composableBuilder(
    column: $table.checkInApprovalStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get checkInApprovedByUserId => $composableBuilder(
    column: $table.checkInApprovedByUserId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get checkInApprovedAt => $composableBuilder(
    column: $table.checkInApprovedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get checkInApprovalReason => $composableBuilder(
    column: $table.checkInApprovalReason,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get checkOutReportedAt => $composableBuilder(
    column: $table.checkOutReportedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get checkOutReceivedAt => $composableBuilder(
    column: $table.checkOutReceivedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get checkOutAt => $composableBuilder(
    column: $table.checkOutAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get checkOutSource => $composableBuilder(
    column: $table.checkOutSource,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get checkOutTimeTrusted => $composableBuilder(
    column: $table.checkOutTimeTrusted,
    builder: (column) => column,
  );

  GeneratedColumn<String> get checkOutApprovalStatus => $composableBuilder(
    column: $table.checkOutApprovalStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get checkOutApprovedByUserId => $composableBuilder(
    column: $table.checkOutApprovedByUserId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get checkOutApprovedAt => $composableBuilder(
    column: $table.checkOutApprovedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get checkOutApprovalReason => $composableBuilder(
    column: $table.checkOutApprovalReason,
    builder: (column) => column,
  );

  GeneratedColumn<String> get recordedByUserId => $composableBuilder(
    column: $table.recordedByUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get correctedByUserId => $composableBuilder(
    column: $table.correctedByUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get correctionReason => $composableBuilder(
    column: $table.correctionReason,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get correctedAt => $composableBuilder(
    column: $table.correctedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get requiresReview => $composableBuilder(
    column: $table.requiresReview,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AttendanceRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AttendanceRecordsTable,
          AttendanceRecord,
          $$AttendanceRecordsTableFilterComposer,
          $$AttendanceRecordsTableOrderingComposer,
          $$AttendanceRecordsTableAnnotationComposer,
          $$AttendanceRecordsTableCreateCompanionBuilder,
          $$AttendanceRecordsTableUpdateCompanionBuilder,
          (
            AttendanceRecord,
            BaseReferences<
              _$AppDatabase,
              $AttendanceRecordsTable,
              AttendanceRecord
            >,
          ),
          AttendanceRecord,
          PrefetchHooks Function()
        > {
  $$AttendanceRecordsTableTableManager(
    _$AppDatabase db,
    $AttendanceRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttendanceRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AttendanceRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AttendanceRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> ownerUserId = const Value.absent(),
                Value<String?> serverAttendanceId = const Value.absent(),
                Value<String> businessMembershipId = const Value.absent(),
                Value<String> businessLocationId = const Value.absent(),
                Value<String> timezoneAtEvent = const Value.absent(),
                Value<String> workDate = const Value.absent(),
                Value<DateTime?> checkInReportedAt = const Value.absent(),
                Value<DateTime?> checkInReceivedAt = const Value.absent(),
                Value<DateTime?> checkInAt = const Value.absent(),
                Value<String> checkInSource = const Value.absent(),
                Value<bool> checkInTimeTrusted = const Value.absent(),
                Value<String> checkInApprovalStatus = const Value.absent(),
                Value<String?> checkInApprovedByUserId = const Value.absent(),
                Value<DateTime?> checkInApprovedAt = const Value.absent(),
                Value<String?> checkInApprovalReason = const Value.absent(),
                Value<DateTime?> checkOutReportedAt = const Value.absent(),
                Value<DateTime?> checkOutReceivedAt = const Value.absent(),
                Value<DateTime?> checkOutAt = const Value.absent(),
                Value<String?> checkOutSource = const Value.absent(),
                Value<bool> checkOutTimeTrusted = const Value.absent(),
                Value<String> checkOutApprovalStatus = const Value.absent(),
                Value<String?> checkOutApprovedByUserId = const Value.absent(),
                Value<DateTime?> checkOutApprovedAt = const Value.absent(),
                Value<String?> checkOutApprovalReason = const Value.absent(),
                Value<String?> recordedByUserId = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> correctedByUserId = const Value.absent(),
                Value<String?> correctionReason = const Value.absent(),
                Value<DateTime?> correctedAt = const Value.absent(),
                Value<bool> requiresReview = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttendanceRecordsCompanion(
                id: id,
                ownerUserId: ownerUserId,
                serverAttendanceId: serverAttendanceId,
                businessMembershipId: businessMembershipId,
                businessLocationId: businessLocationId,
                timezoneAtEvent: timezoneAtEvent,
                workDate: workDate,
                checkInReportedAt: checkInReportedAt,
                checkInReceivedAt: checkInReceivedAt,
                checkInAt: checkInAt,
                checkInSource: checkInSource,
                checkInTimeTrusted: checkInTimeTrusted,
                checkInApprovalStatus: checkInApprovalStatus,
                checkInApprovedByUserId: checkInApprovedByUserId,
                checkInApprovedAt: checkInApprovedAt,
                checkInApprovalReason: checkInApprovalReason,
                checkOutReportedAt: checkOutReportedAt,
                checkOutReceivedAt: checkOutReceivedAt,
                checkOutAt: checkOutAt,
                checkOutSource: checkOutSource,
                checkOutTimeTrusted: checkOutTimeTrusted,
                checkOutApprovalStatus: checkOutApprovalStatus,
                checkOutApprovedByUserId: checkOutApprovedByUserId,
                checkOutApprovedAt: checkOutApprovedAt,
                checkOutApprovalReason: checkOutApprovalReason,
                recordedByUserId: recordedByUserId,
                notes: notes,
                correctedByUserId: correctedByUserId,
                correctionReason: correctionReason,
                correctedAt: correctedAt,
                requiresReview: requiresReview,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String ownerUserId,
                Value<String?> serverAttendanceId = const Value.absent(),
                required String businessMembershipId,
                required String businessLocationId,
                required String timezoneAtEvent,
                required String workDate,
                Value<DateTime?> checkInReportedAt = const Value.absent(),
                Value<DateTime?> checkInReceivedAt = const Value.absent(),
                Value<DateTime?> checkInAt = const Value.absent(),
                required String checkInSource,
                Value<bool> checkInTimeTrusted = const Value.absent(),
                Value<String> checkInApprovalStatus = const Value.absent(),
                Value<String?> checkInApprovedByUserId = const Value.absent(),
                Value<DateTime?> checkInApprovedAt = const Value.absent(),
                Value<String?> checkInApprovalReason = const Value.absent(),
                Value<DateTime?> checkOutReportedAt = const Value.absent(),
                Value<DateTime?> checkOutReceivedAt = const Value.absent(),
                Value<DateTime?> checkOutAt = const Value.absent(),
                Value<String?> checkOutSource = const Value.absent(),
                Value<bool> checkOutTimeTrusted = const Value.absent(),
                Value<String> checkOutApprovalStatus = const Value.absent(),
                Value<String?> checkOutApprovedByUserId = const Value.absent(),
                Value<DateTime?> checkOutApprovedAt = const Value.absent(),
                Value<String?> checkOutApprovalReason = const Value.absent(),
                Value<String?> recordedByUserId = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> correctedByUserId = const Value.absent(),
                Value<String?> correctionReason = const Value.absent(),
                Value<DateTime?> correctedAt = const Value.absent(),
                Value<bool> requiresReview = const Value.absent(),
                Value<int> version = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AttendanceRecordsCompanion.insert(
                id: id,
                ownerUserId: ownerUserId,
                serverAttendanceId: serverAttendanceId,
                businessMembershipId: businessMembershipId,
                businessLocationId: businessLocationId,
                timezoneAtEvent: timezoneAtEvent,
                workDate: workDate,
                checkInReportedAt: checkInReportedAt,
                checkInReceivedAt: checkInReceivedAt,
                checkInAt: checkInAt,
                checkInSource: checkInSource,
                checkInTimeTrusted: checkInTimeTrusted,
                checkInApprovalStatus: checkInApprovalStatus,
                checkInApprovedByUserId: checkInApprovedByUserId,
                checkInApprovedAt: checkInApprovedAt,
                checkInApprovalReason: checkInApprovalReason,
                checkOutReportedAt: checkOutReportedAt,
                checkOutReceivedAt: checkOutReceivedAt,
                checkOutAt: checkOutAt,
                checkOutSource: checkOutSource,
                checkOutTimeTrusted: checkOutTimeTrusted,
                checkOutApprovalStatus: checkOutApprovalStatus,
                checkOutApprovedByUserId: checkOutApprovedByUserId,
                checkOutApprovedAt: checkOutApprovedAt,
                checkOutApprovalReason: checkOutApprovalReason,
                recordedByUserId: recordedByUserId,
                notes: notes,
                correctedByUserId: correctedByUserId,
                correctionReason: correctionReason,
                correctedAt: correctedAt,
                requiresReview: requiresReview,
                version: version,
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

typedef $$AttendanceRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AttendanceRecordsTable,
      AttendanceRecord,
      $$AttendanceRecordsTableFilterComposer,
      $$AttendanceRecordsTableOrderingComposer,
      $$AttendanceRecordsTableAnnotationComposer,
      $$AttendanceRecordsTableCreateCompanionBuilder,
      $$AttendanceRecordsTableUpdateCompanionBuilder,
      (
        AttendanceRecord,
        BaseReferences<
          _$AppDatabase,
          $AttendanceRecordsTable,
          AttendanceRecord
        >,
      ),
      AttendanceRecord,
      PrefetchHooks Function()
    >;
typedef $$EmployeeLeaveRecordsTableCreateCompanionBuilder =
    EmployeeLeaveRecordsCompanion Function({
      required String id,
      required String ownerUserId,
      required String businessMembershipId,
      required String type,
      required String startsOn,
      required String endsOn,
      Value<String?> reason,
      Value<String?> recordedByUserId,
      Value<int> version,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$EmployeeLeaveRecordsTableUpdateCompanionBuilder =
    EmployeeLeaveRecordsCompanion Function({
      Value<String> id,
      Value<String> ownerUserId,
      Value<String> businessMembershipId,
      Value<String> type,
      Value<String> startsOn,
      Value<String> endsOn,
      Value<String?> reason,
      Value<String?> recordedByUserId,
      Value<int> version,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$EmployeeLeaveRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $EmployeeLeaveRecordsTable> {
  $$EmployeeLeaveRecordsTableFilterComposer({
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

  ColumnFilters<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get businessMembershipId => $composableBuilder(
    column: $table.businessMembershipId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startsOn => $composableBuilder(
    column: $table.startsOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endsOn => $composableBuilder(
    column: $table.endsOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recordedByUserId => $composableBuilder(
    column: $table.recordedByUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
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

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EmployeeLeaveRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $EmployeeLeaveRecordsTable> {
  $$EmployeeLeaveRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get businessMembershipId => $composableBuilder(
    column: $table.businessMembershipId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startsOn => $composableBuilder(
    column: $table.startsOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endsOn => $composableBuilder(
    column: $table.endsOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recordedByUserId => $composableBuilder(
    column: $table.recordedByUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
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

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EmployeeLeaveRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EmployeeLeaveRecordsTable> {
  $$EmployeeLeaveRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get businessMembershipId => $composableBuilder(
    column: $table.businessMembershipId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get startsOn =>
      $composableBuilder(column: $table.startsOn, builder: (column) => column);

  GeneratedColumn<String> get endsOn =>
      $composableBuilder(column: $table.endsOn, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get recordedByUserId => $composableBuilder(
    column: $table.recordedByUserId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$EmployeeLeaveRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EmployeeLeaveRecordsTable,
          EmployeeLeaveRecord,
          $$EmployeeLeaveRecordsTableFilterComposer,
          $$EmployeeLeaveRecordsTableOrderingComposer,
          $$EmployeeLeaveRecordsTableAnnotationComposer,
          $$EmployeeLeaveRecordsTableCreateCompanionBuilder,
          $$EmployeeLeaveRecordsTableUpdateCompanionBuilder,
          (
            EmployeeLeaveRecord,
            BaseReferences<
              _$AppDatabase,
              $EmployeeLeaveRecordsTable,
              EmployeeLeaveRecord
            >,
          ),
          EmployeeLeaveRecord,
          PrefetchHooks Function()
        > {
  $$EmployeeLeaveRecordsTableTableManager(
    _$AppDatabase db,
    $EmployeeLeaveRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EmployeeLeaveRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EmployeeLeaveRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$EmployeeLeaveRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> ownerUserId = const Value.absent(),
                Value<String> businessMembershipId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> startsOn = const Value.absent(),
                Value<String> endsOn = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<String?> recordedByUserId = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EmployeeLeaveRecordsCompanion(
                id: id,
                ownerUserId: ownerUserId,
                businessMembershipId: businessMembershipId,
                type: type,
                startsOn: startsOn,
                endsOn: endsOn,
                reason: reason,
                recordedByUserId: recordedByUserId,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String ownerUserId,
                required String businessMembershipId,
                required String type,
                required String startsOn,
                required String endsOn,
                Value<String?> reason = const Value.absent(),
                Value<String?> recordedByUserId = const Value.absent(),
                Value<int> version = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EmployeeLeaveRecordsCompanion.insert(
                id: id,
                ownerUserId: ownerUserId,
                businessMembershipId: businessMembershipId,
                type: type,
                startsOn: startsOn,
                endsOn: endsOn,
                reason: reason,
                recordedByUserId: recordedByUserId,
                version: version,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EmployeeLeaveRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EmployeeLeaveRecordsTable,
      EmployeeLeaveRecord,
      $$EmployeeLeaveRecordsTableFilterComposer,
      $$EmployeeLeaveRecordsTableOrderingComposer,
      $$EmployeeLeaveRecordsTableAnnotationComposer,
      $$EmployeeLeaveRecordsTableCreateCompanionBuilder,
      $$EmployeeLeaveRecordsTableUpdateCompanionBuilder,
      (
        EmployeeLeaveRecord,
        BaseReferences<
          _$AppDatabase,
          $EmployeeLeaveRecordsTable,
          EmployeeLeaveRecord
        >,
      ),
      EmployeeLeaveRecord,
      PrefetchHooks Function()
    >;
typedef $$BusinessMembershipCacheRecordsTableCreateCompanionBuilder =
    BusinessMembershipCacheRecordsCompanion Function({
      required String ownerUserId,
      required String businessMembershipId,
      required String userId,
      required String businessId,
      required String status,
      required String roleCodesJson,
      Value<String?> displayName,
      Value<String?> username,
      Value<bool> pinEnrolled,
      Value<int> attendancePinVersion,
      required DateTime joinedAt,
      Value<int> version,
      required DateTime cacheExpiresAt,
      required DateTime lastSyncedAt,
      Value<int> rowid,
    });
typedef $$BusinessMembershipCacheRecordsTableUpdateCompanionBuilder =
    BusinessMembershipCacheRecordsCompanion Function({
      Value<String> ownerUserId,
      Value<String> businessMembershipId,
      Value<String> userId,
      Value<String> businessId,
      Value<String> status,
      Value<String> roleCodesJson,
      Value<String?> displayName,
      Value<String?> username,
      Value<bool> pinEnrolled,
      Value<int> attendancePinVersion,
      Value<DateTime> joinedAt,
      Value<int> version,
      Value<DateTime> cacheExpiresAt,
      Value<DateTime> lastSyncedAt,
      Value<int> rowid,
    });

class $$BusinessMembershipCacheRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $BusinessMembershipCacheRecordsTable> {
  $$BusinessMembershipCacheRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get businessMembershipId => $composableBuilder(
    column: $table.businessMembershipId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get businessId => $composableBuilder(
    column: $table.businessId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get roleCodesJson => $composableBuilder(
    column: $table.roleCodesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pinEnrolled => $composableBuilder(
    column: $table.pinEnrolled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attendancePinVersion => $composableBuilder(
    column: $table.attendancePinVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get joinedAt => $composableBuilder(
    column: $table.joinedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get cacheExpiresAt => $composableBuilder(
    column: $table.cacheExpiresAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BusinessMembershipCacheRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $BusinessMembershipCacheRecordsTable> {
  $$BusinessMembershipCacheRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get businessMembershipId => $composableBuilder(
    column: $table.businessMembershipId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get businessId => $composableBuilder(
    column: $table.businessId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get roleCodesJson => $composableBuilder(
    column: $table.roleCodesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pinEnrolled => $composableBuilder(
    column: $table.pinEnrolled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attendancePinVersion => $composableBuilder(
    column: $table.attendancePinVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get joinedAt => $composableBuilder(
    column: $table.joinedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get cacheExpiresAt => $composableBuilder(
    column: $table.cacheExpiresAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BusinessMembershipCacheRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BusinessMembershipCacheRecordsTable> {
  $$BusinessMembershipCacheRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get businessMembershipId => $composableBuilder(
    column: $table.businessMembershipId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get businessId => $composableBuilder(
    column: $table.businessId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get roleCodesJson => $composableBuilder(
    column: $table.roleCodesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get username =>
      $composableBuilder(column: $table.username, builder: (column) => column);

  GeneratedColumn<bool> get pinEnrolled => $composableBuilder(
    column: $table.pinEnrolled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get attendancePinVersion => $composableBuilder(
    column: $table.attendancePinVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get joinedAt =>
      $composableBuilder(column: $table.joinedAt, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<DateTime> get cacheExpiresAt => $composableBuilder(
    column: $table.cacheExpiresAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => column,
  );
}

class $$BusinessMembershipCacheRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BusinessMembershipCacheRecordsTable,
          BusinessMembershipCacheRecord,
          $$BusinessMembershipCacheRecordsTableFilterComposer,
          $$BusinessMembershipCacheRecordsTableOrderingComposer,
          $$BusinessMembershipCacheRecordsTableAnnotationComposer,
          $$BusinessMembershipCacheRecordsTableCreateCompanionBuilder,
          $$BusinessMembershipCacheRecordsTableUpdateCompanionBuilder,
          (
            BusinessMembershipCacheRecord,
            BaseReferences<
              _$AppDatabase,
              $BusinessMembershipCacheRecordsTable,
              BusinessMembershipCacheRecord
            >,
          ),
          BusinessMembershipCacheRecord,
          PrefetchHooks Function()
        > {
  $$BusinessMembershipCacheRecordsTableTableManager(
    _$AppDatabase db,
    $BusinessMembershipCacheRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BusinessMembershipCacheRecordsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$BusinessMembershipCacheRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$BusinessMembershipCacheRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> ownerUserId = const Value.absent(),
                Value<String> businessMembershipId = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> businessId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> roleCodesJson = const Value.absent(),
                Value<String?> displayName = const Value.absent(),
                Value<String?> username = const Value.absent(),
                Value<bool> pinEnrolled = const Value.absent(),
                Value<int> attendancePinVersion = const Value.absent(),
                Value<DateTime> joinedAt = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<DateTime> cacheExpiresAt = const Value.absent(),
                Value<DateTime> lastSyncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BusinessMembershipCacheRecordsCompanion(
                ownerUserId: ownerUserId,
                businessMembershipId: businessMembershipId,
                userId: userId,
                businessId: businessId,
                status: status,
                roleCodesJson: roleCodesJson,
                displayName: displayName,
                username: username,
                pinEnrolled: pinEnrolled,
                attendancePinVersion: attendancePinVersion,
                joinedAt: joinedAt,
                version: version,
                cacheExpiresAt: cacheExpiresAt,
                lastSyncedAt: lastSyncedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String ownerUserId,
                required String businessMembershipId,
                required String userId,
                required String businessId,
                required String status,
                required String roleCodesJson,
                Value<String?> displayName = const Value.absent(),
                Value<String?> username = const Value.absent(),
                Value<bool> pinEnrolled = const Value.absent(),
                Value<int> attendancePinVersion = const Value.absent(),
                required DateTime joinedAt,
                Value<int> version = const Value.absent(),
                required DateTime cacheExpiresAt,
                required DateTime lastSyncedAt,
                Value<int> rowid = const Value.absent(),
              }) => BusinessMembershipCacheRecordsCompanion.insert(
                ownerUserId: ownerUserId,
                businessMembershipId: businessMembershipId,
                userId: userId,
                businessId: businessId,
                status: status,
                roleCodesJson: roleCodesJson,
                displayName: displayName,
                username: username,
                pinEnrolled: pinEnrolled,
                attendancePinVersion: attendancePinVersion,
                joinedAt: joinedAt,
                version: version,
                cacheExpiresAt: cacheExpiresAt,
                lastSyncedAt: lastSyncedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BusinessMembershipCacheRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BusinessMembershipCacheRecordsTable,
      BusinessMembershipCacheRecord,
      $$BusinessMembershipCacheRecordsTableFilterComposer,
      $$BusinessMembershipCacheRecordsTableOrderingComposer,
      $$BusinessMembershipCacheRecordsTableAnnotationComposer,
      $$BusinessMembershipCacheRecordsTableCreateCompanionBuilder,
      $$BusinessMembershipCacheRecordsTableUpdateCompanionBuilder,
      (
        BusinessMembershipCacheRecord,
        BaseReferences<
          _$AppDatabase,
          $BusinessMembershipCacheRecordsTable,
          BusinessMembershipCacheRecord
        >,
      ),
      BusinessMembershipCacheRecord,
      PrefetchHooks Function()
    >;
typedef $$BusinessLocationCacheRecordsTableCreateCompanionBuilder =
    BusinessLocationCacheRecordsCompanion Function({
      required String ownerUserId,
      required String businessId,
      required String locationId,
      required String timezone,
      required String name,
      Value<int> version,
      required DateTime cacheExpiresAt,
      required DateTime lastSyncedAt,
      Value<int> rowid,
    });
typedef $$BusinessLocationCacheRecordsTableUpdateCompanionBuilder =
    BusinessLocationCacheRecordsCompanion Function({
      Value<String> ownerUserId,
      Value<String> businessId,
      Value<String> locationId,
      Value<String> timezone,
      Value<String> name,
      Value<int> version,
      Value<DateTime> cacheExpiresAt,
      Value<DateTime> lastSyncedAt,
      Value<int> rowid,
    });

class $$BusinessLocationCacheRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $BusinessLocationCacheRecordsTable> {
  $$BusinessLocationCacheRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get businessId => $composableBuilder(
    column: $table.businessId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get cacheExpiresAt => $composableBuilder(
    column: $table.cacheExpiresAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BusinessLocationCacheRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $BusinessLocationCacheRecordsTable> {
  $$BusinessLocationCacheRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get businessId => $composableBuilder(
    column: $table.businessId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get cacheExpiresAt => $composableBuilder(
    column: $table.cacheExpiresAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BusinessLocationCacheRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BusinessLocationCacheRecordsTable> {
  $$BusinessLocationCacheRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get businessId => $composableBuilder(
    column: $table.businessId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get timezone =>
      $composableBuilder(column: $table.timezone, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<DateTime> get cacheExpiresAt => $composableBuilder(
    column: $table.cacheExpiresAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => column,
  );
}

class $$BusinessLocationCacheRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BusinessLocationCacheRecordsTable,
          BusinessLocationCacheRecord,
          $$BusinessLocationCacheRecordsTableFilterComposer,
          $$BusinessLocationCacheRecordsTableOrderingComposer,
          $$BusinessLocationCacheRecordsTableAnnotationComposer,
          $$BusinessLocationCacheRecordsTableCreateCompanionBuilder,
          $$BusinessLocationCacheRecordsTableUpdateCompanionBuilder,
          (
            BusinessLocationCacheRecord,
            BaseReferences<
              _$AppDatabase,
              $BusinessLocationCacheRecordsTable,
              BusinessLocationCacheRecord
            >,
          ),
          BusinessLocationCacheRecord,
          PrefetchHooks Function()
        > {
  $$BusinessLocationCacheRecordsTableTableManager(
    _$AppDatabase db,
    $BusinessLocationCacheRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BusinessLocationCacheRecordsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$BusinessLocationCacheRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$BusinessLocationCacheRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> ownerUserId = const Value.absent(),
                Value<String> businessId = const Value.absent(),
                Value<String> locationId = const Value.absent(),
                Value<String> timezone = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<DateTime> cacheExpiresAt = const Value.absent(),
                Value<DateTime> lastSyncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BusinessLocationCacheRecordsCompanion(
                ownerUserId: ownerUserId,
                businessId: businessId,
                locationId: locationId,
                timezone: timezone,
                name: name,
                version: version,
                cacheExpiresAt: cacheExpiresAt,
                lastSyncedAt: lastSyncedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String ownerUserId,
                required String businessId,
                required String locationId,
                required String timezone,
                required String name,
                Value<int> version = const Value.absent(),
                required DateTime cacheExpiresAt,
                required DateTime lastSyncedAt,
                Value<int> rowid = const Value.absent(),
              }) => BusinessLocationCacheRecordsCompanion.insert(
                ownerUserId: ownerUserId,
                businessId: businessId,
                locationId: locationId,
                timezone: timezone,
                name: name,
                version: version,
                cacheExpiresAt: cacheExpiresAt,
                lastSyncedAt: lastSyncedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BusinessLocationCacheRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BusinessLocationCacheRecordsTable,
      BusinessLocationCacheRecord,
      $$BusinessLocationCacheRecordsTableFilterComposer,
      $$BusinessLocationCacheRecordsTableOrderingComposer,
      $$BusinessLocationCacheRecordsTableAnnotationComposer,
      $$BusinessLocationCacheRecordsTableCreateCompanionBuilder,
      $$BusinessLocationCacheRecordsTableUpdateCompanionBuilder,
      (
        BusinessLocationCacheRecord,
        BaseReferences<
          _$AppDatabase,
          $BusinessLocationCacheRecordsTable,
          BusinessLocationCacheRecord
        >,
      ),
      BusinessLocationCacheRecord,
      PrefetchHooks Function()
    >;
typedef $$OrderRecipientRecordsTableCreateCompanionBuilder =
    OrderRecipientRecordsCompanion Function({
      required String orderId,
      required String supplierId,
      required String supplierName,
      Value<int> rowid,
    });
typedef $$OrderRecipientRecordsTableUpdateCompanionBuilder =
    OrderRecipientRecordsCompanion Function({
      Value<String> orderId,
      Value<String> supplierId,
      Value<String> supplierName,
      Value<int> rowid,
    });

class $$OrderRecipientRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $OrderRecipientRecordsTable> {
  $$OrderRecipientRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get supplierId => $composableBuilder(
    column: $table.supplierId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get supplierName => $composableBuilder(
    column: $table.supplierName,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OrderRecipientRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $OrderRecipientRecordsTable> {
  $$OrderRecipientRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get supplierId => $composableBuilder(
    column: $table.supplierId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get supplierName => $composableBuilder(
    column: $table.supplierName,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OrderRecipientRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OrderRecipientRecordsTable> {
  $$OrderRecipientRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get orderId =>
      $composableBuilder(column: $table.orderId, builder: (column) => column);

  GeneratedColumn<String> get supplierId => $composableBuilder(
    column: $table.supplierId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get supplierName => $composableBuilder(
    column: $table.supplierName,
    builder: (column) => column,
  );
}

class $$OrderRecipientRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OrderRecipientRecordsTable,
          OrderRecipientRecord,
          $$OrderRecipientRecordsTableFilterComposer,
          $$OrderRecipientRecordsTableOrderingComposer,
          $$OrderRecipientRecordsTableAnnotationComposer,
          $$OrderRecipientRecordsTableCreateCompanionBuilder,
          $$OrderRecipientRecordsTableUpdateCompanionBuilder,
          (
            OrderRecipientRecord,
            BaseReferences<
              _$AppDatabase,
              $OrderRecipientRecordsTable,
              OrderRecipientRecord
            >,
          ),
          OrderRecipientRecord,
          PrefetchHooks Function()
        > {
  $$OrderRecipientRecordsTableTableManager(
    _$AppDatabase db,
    $OrderRecipientRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OrderRecipientRecordsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$OrderRecipientRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$OrderRecipientRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> orderId = const Value.absent(),
                Value<String> supplierId = const Value.absent(),
                Value<String> supplierName = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OrderRecipientRecordsCompanion(
                orderId: orderId,
                supplierId: supplierId,
                supplierName: supplierName,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String orderId,
                required String supplierId,
                required String supplierName,
                Value<int> rowid = const Value.absent(),
              }) => OrderRecipientRecordsCompanion.insert(
                orderId: orderId,
                supplierId: supplierId,
                supplierName: supplierName,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OrderRecipientRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OrderRecipientRecordsTable,
      OrderRecipientRecord,
      $$OrderRecipientRecordsTableFilterComposer,
      $$OrderRecipientRecordsTableOrderingComposer,
      $$OrderRecipientRecordsTableAnnotationComposer,
      $$OrderRecipientRecordsTableCreateCompanionBuilder,
      $$OrderRecipientRecordsTableUpdateCompanionBuilder,
      (
        OrderRecipientRecord,
        BaseReferences<
          _$AppDatabase,
          $OrderRecipientRecordsTable,
          OrderRecipientRecord
        >,
      ),
      OrderRecipientRecord,
      PrefetchHooks Function()
    >;
typedef $$AttendanceRestoreEventsTableCreateCompanionBuilder =
    AttendanceRestoreEventsCompanion Function({
      required String ownerUserId,
      required String businessId,
      required String serverEventId,
      required int sequence,
      required String idempotencyKey,
      required String clientAttendanceId,
      required String businessMembershipId,
      required String businessLocationId,
      required String timezoneAtEvent,
      required String workDate,
      required String operation,
      required DateTime reportedAt,
      required String source,
      required String payloadSha256,
      required int acceptedVersion,
      required DateTime acceptedAt,
      Value<String?> serverAttendanceIdAtAccept,
      Value<String?> attendanceRecordId,
      Value<int> rowid,
    });
typedef $$AttendanceRestoreEventsTableUpdateCompanionBuilder =
    AttendanceRestoreEventsCompanion Function({
      Value<String> ownerUserId,
      Value<String> businessId,
      Value<String> serverEventId,
      Value<int> sequence,
      Value<String> idempotencyKey,
      Value<String> clientAttendanceId,
      Value<String> businessMembershipId,
      Value<String> businessLocationId,
      Value<String> timezoneAtEvent,
      Value<String> workDate,
      Value<String> operation,
      Value<DateTime> reportedAt,
      Value<String> source,
      Value<String> payloadSha256,
      Value<int> acceptedVersion,
      Value<DateTime> acceptedAt,
      Value<String?> serverAttendanceIdAtAccept,
      Value<String?> attendanceRecordId,
      Value<int> rowid,
    });

class $$AttendanceRestoreEventsTableFilterComposer
    extends Composer<_$AppDatabase, $AttendanceRestoreEventsTable> {
  $$AttendanceRestoreEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get businessId => $composableBuilder(
    column: $table.businessId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverEventId => $composableBuilder(
    column: $table.serverEventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get clientAttendanceId => $composableBuilder(
    column: $table.clientAttendanceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get businessMembershipId => $composableBuilder(
    column: $table.businessMembershipId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get businessLocationId => $composableBuilder(
    column: $table.businessLocationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timezoneAtEvent => $composableBuilder(
    column: $table.timezoneAtEvent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get workDate => $composableBuilder(
    column: $table.workDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get reportedAt => $composableBuilder(
    column: $table.reportedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadSha256 => $composableBuilder(
    column: $table.payloadSha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get acceptedVersion => $composableBuilder(
    column: $table.acceptedVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get acceptedAt => $composableBuilder(
    column: $table.acceptedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverAttendanceIdAtAccept => $composableBuilder(
    column: $table.serverAttendanceIdAtAccept,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get attendanceRecordId => $composableBuilder(
    column: $table.attendanceRecordId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AttendanceRestoreEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $AttendanceRestoreEventsTable> {
  $$AttendanceRestoreEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get businessId => $composableBuilder(
    column: $table.businessId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverEventId => $composableBuilder(
    column: $table.serverEventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get clientAttendanceId => $composableBuilder(
    column: $table.clientAttendanceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get businessMembershipId => $composableBuilder(
    column: $table.businessMembershipId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get businessLocationId => $composableBuilder(
    column: $table.businessLocationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timezoneAtEvent => $composableBuilder(
    column: $table.timezoneAtEvent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get workDate => $composableBuilder(
    column: $table.workDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get reportedAt => $composableBuilder(
    column: $table.reportedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadSha256 => $composableBuilder(
    column: $table.payloadSha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get acceptedVersion => $composableBuilder(
    column: $table.acceptedVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get acceptedAt => $composableBuilder(
    column: $table.acceptedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverAttendanceIdAtAccept => $composableBuilder(
    column: $table.serverAttendanceIdAtAccept,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get attendanceRecordId => $composableBuilder(
    column: $table.attendanceRecordId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AttendanceRestoreEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AttendanceRestoreEventsTable> {
  $$AttendanceRestoreEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get businessId => $composableBuilder(
    column: $table.businessId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get serverEventId => $composableBuilder(
    column: $table.serverEventId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sequence =>
      $composableBuilder(column: $table.sequence, builder: (column) => column);

  GeneratedColumn<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get clientAttendanceId => $composableBuilder(
    column: $table.clientAttendanceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get businessMembershipId => $composableBuilder(
    column: $table.businessMembershipId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get businessLocationId => $composableBuilder(
    column: $table.businessLocationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get timezoneAtEvent => $composableBuilder(
    column: $table.timezoneAtEvent,
    builder: (column) => column,
  );

  GeneratedColumn<String> get workDate =>
      $composableBuilder(column: $table.workDate, builder: (column) => column);

  GeneratedColumn<String> get operation =>
      $composableBuilder(column: $table.operation, builder: (column) => column);

  GeneratedColumn<DateTime> get reportedAt => $composableBuilder(
    column: $table.reportedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get payloadSha256 => $composableBuilder(
    column: $table.payloadSha256,
    builder: (column) => column,
  );

  GeneratedColumn<int> get acceptedVersion => $composableBuilder(
    column: $table.acceptedVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get acceptedAt => $composableBuilder(
    column: $table.acceptedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get serverAttendanceIdAtAccept => $composableBuilder(
    column: $table.serverAttendanceIdAtAccept,
    builder: (column) => column,
  );

  GeneratedColumn<String> get attendanceRecordId => $composableBuilder(
    column: $table.attendanceRecordId,
    builder: (column) => column,
  );
}

class $$AttendanceRestoreEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AttendanceRestoreEventsTable,
          AttendanceRestoreEvent,
          $$AttendanceRestoreEventsTableFilterComposer,
          $$AttendanceRestoreEventsTableOrderingComposer,
          $$AttendanceRestoreEventsTableAnnotationComposer,
          $$AttendanceRestoreEventsTableCreateCompanionBuilder,
          $$AttendanceRestoreEventsTableUpdateCompanionBuilder,
          (
            AttendanceRestoreEvent,
            BaseReferences<
              _$AppDatabase,
              $AttendanceRestoreEventsTable,
              AttendanceRestoreEvent
            >,
          ),
          AttendanceRestoreEvent,
          PrefetchHooks Function()
        > {
  $$AttendanceRestoreEventsTableTableManager(
    _$AppDatabase db,
    $AttendanceRestoreEventsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttendanceRestoreEventsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$AttendanceRestoreEventsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$AttendanceRestoreEventsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> ownerUserId = const Value.absent(),
                Value<String> businessId = const Value.absent(),
                Value<String> serverEventId = const Value.absent(),
                Value<int> sequence = const Value.absent(),
                Value<String> idempotencyKey = const Value.absent(),
                Value<String> clientAttendanceId = const Value.absent(),
                Value<String> businessMembershipId = const Value.absent(),
                Value<String> businessLocationId = const Value.absent(),
                Value<String> timezoneAtEvent = const Value.absent(),
                Value<String> workDate = const Value.absent(),
                Value<String> operation = const Value.absent(),
                Value<DateTime> reportedAt = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> payloadSha256 = const Value.absent(),
                Value<int> acceptedVersion = const Value.absent(),
                Value<DateTime> acceptedAt = const Value.absent(),
                Value<String?> serverAttendanceIdAtAccept =
                    const Value.absent(),
                Value<String?> attendanceRecordId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttendanceRestoreEventsCompanion(
                ownerUserId: ownerUserId,
                businessId: businessId,
                serverEventId: serverEventId,
                sequence: sequence,
                idempotencyKey: idempotencyKey,
                clientAttendanceId: clientAttendanceId,
                businessMembershipId: businessMembershipId,
                businessLocationId: businessLocationId,
                timezoneAtEvent: timezoneAtEvent,
                workDate: workDate,
                operation: operation,
                reportedAt: reportedAt,
                source: source,
                payloadSha256: payloadSha256,
                acceptedVersion: acceptedVersion,
                acceptedAt: acceptedAt,
                serverAttendanceIdAtAccept: serverAttendanceIdAtAccept,
                attendanceRecordId: attendanceRecordId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String ownerUserId,
                required String businessId,
                required String serverEventId,
                required int sequence,
                required String idempotencyKey,
                required String clientAttendanceId,
                required String businessMembershipId,
                required String businessLocationId,
                required String timezoneAtEvent,
                required String workDate,
                required String operation,
                required DateTime reportedAt,
                required String source,
                required String payloadSha256,
                required int acceptedVersion,
                required DateTime acceptedAt,
                Value<String?> serverAttendanceIdAtAccept =
                    const Value.absent(),
                Value<String?> attendanceRecordId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttendanceRestoreEventsCompanion.insert(
                ownerUserId: ownerUserId,
                businessId: businessId,
                serverEventId: serverEventId,
                sequence: sequence,
                idempotencyKey: idempotencyKey,
                clientAttendanceId: clientAttendanceId,
                businessMembershipId: businessMembershipId,
                businessLocationId: businessLocationId,
                timezoneAtEvent: timezoneAtEvent,
                workDate: workDate,
                operation: operation,
                reportedAt: reportedAt,
                source: source,
                payloadSha256: payloadSha256,
                acceptedVersion: acceptedVersion,
                acceptedAt: acceptedAt,
                serverAttendanceIdAtAccept: serverAttendanceIdAtAccept,
                attendanceRecordId: attendanceRecordId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AttendanceRestoreEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AttendanceRestoreEventsTable,
      AttendanceRestoreEvent,
      $$AttendanceRestoreEventsTableFilterComposer,
      $$AttendanceRestoreEventsTableOrderingComposer,
      $$AttendanceRestoreEventsTableAnnotationComposer,
      $$AttendanceRestoreEventsTableCreateCompanionBuilder,
      $$AttendanceRestoreEventsTableUpdateCompanionBuilder,
      (
        AttendanceRestoreEvent,
        BaseReferences<
          _$AppDatabase,
          $AttendanceRestoreEventsTable,
          AttendanceRestoreEvent
        >,
      ),
      AttendanceRestoreEvent,
      PrefetchHooks Function()
    >;
typedef $$AttendanceRestoreProgressRecordsTableCreateCompanionBuilder =
    AttendanceRestoreProgressRecordsCompanion Function({
      required String ownerUserId,
      required String businessId,
      required String status,
      Value<String?> nextCursor,
      Value<int> pagesImported,
      Value<int> eventsImported,
      Value<int> pendingRecords,
      Value<int> collisions,
      Value<int> unsupportedLegacy,
      Value<int> unlinkedEvents,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$AttendanceRestoreProgressRecordsTableUpdateCompanionBuilder =
    AttendanceRestoreProgressRecordsCompanion Function({
      Value<String> ownerUserId,
      Value<String> businessId,
      Value<String> status,
      Value<String?> nextCursor,
      Value<int> pagesImported,
      Value<int> eventsImported,
      Value<int> pendingRecords,
      Value<int> collisions,
      Value<int> unsupportedLegacy,
      Value<int> unlinkedEvents,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$AttendanceRestoreProgressRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $AttendanceRestoreProgressRecordsTable> {
  $$AttendanceRestoreProgressRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get businessId => $composableBuilder(
    column: $table.businessId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nextCursor => $composableBuilder(
    column: $table.nextCursor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pagesImported => $composableBuilder(
    column: $table.pagesImported,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get eventsImported => $composableBuilder(
    column: $table.eventsImported,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pendingRecords => $composableBuilder(
    column: $table.pendingRecords,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get collisions => $composableBuilder(
    column: $table.collisions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unsupportedLegacy => $composableBuilder(
    column: $table.unsupportedLegacy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unlinkedEvents => $composableBuilder(
    column: $table.unlinkedEvents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AttendanceRestoreProgressRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $AttendanceRestoreProgressRecordsTable> {
  $$AttendanceRestoreProgressRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get businessId => $composableBuilder(
    column: $table.businessId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nextCursor => $composableBuilder(
    column: $table.nextCursor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pagesImported => $composableBuilder(
    column: $table.pagesImported,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get eventsImported => $composableBuilder(
    column: $table.eventsImported,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pendingRecords => $composableBuilder(
    column: $table.pendingRecords,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get collisions => $composableBuilder(
    column: $table.collisions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unsupportedLegacy => $composableBuilder(
    column: $table.unsupportedLegacy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unlinkedEvents => $composableBuilder(
    column: $table.unlinkedEvents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AttendanceRestoreProgressRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AttendanceRestoreProgressRecordsTable> {
  $$AttendanceRestoreProgressRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get ownerUserId => $composableBuilder(
    column: $table.ownerUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get businessId => $composableBuilder(
    column: $table.businessId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get nextCursor => $composableBuilder(
    column: $table.nextCursor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pagesImported => $composableBuilder(
    column: $table.pagesImported,
    builder: (column) => column,
  );

  GeneratedColumn<int> get eventsImported => $composableBuilder(
    column: $table.eventsImported,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pendingRecords => $composableBuilder(
    column: $table.pendingRecords,
    builder: (column) => column,
  );

  GeneratedColumn<int> get collisions => $composableBuilder(
    column: $table.collisions,
    builder: (column) => column,
  );

  GeneratedColumn<int> get unsupportedLegacy => $composableBuilder(
    column: $table.unsupportedLegacy,
    builder: (column) => column,
  );

  GeneratedColumn<int> get unlinkedEvents => $composableBuilder(
    column: $table.unlinkedEvents,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AttendanceRestoreProgressRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AttendanceRestoreProgressRecordsTable,
          AttendanceRestoreProgressRecord,
          $$AttendanceRestoreProgressRecordsTableFilterComposer,
          $$AttendanceRestoreProgressRecordsTableOrderingComposer,
          $$AttendanceRestoreProgressRecordsTableAnnotationComposer,
          $$AttendanceRestoreProgressRecordsTableCreateCompanionBuilder,
          $$AttendanceRestoreProgressRecordsTableUpdateCompanionBuilder,
          (
            AttendanceRestoreProgressRecord,
            BaseReferences<
              _$AppDatabase,
              $AttendanceRestoreProgressRecordsTable,
              AttendanceRestoreProgressRecord
            >,
          ),
          AttendanceRestoreProgressRecord,
          PrefetchHooks Function()
        > {
  $$AttendanceRestoreProgressRecordsTableTableManager(
    _$AppDatabase db,
    $AttendanceRestoreProgressRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttendanceRestoreProgressRecordsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$AttendanceRestoreProgressRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$AttendanceRestoreProgressRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> ownerUserId = const Value.absent(),
                Value<String> businessId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> nextCursor = const Value.absent(),
                Value<int> pagesImported = const Value.absent(),
                Value<int> eventsImported = const Value.absent(),
                Value<int> pendingRecords = const Value.absent(),
                Value<int> collisions = const Value.absent(),
                Value<int> unsupportedLegacy = const Value.absent(),
                Value<int> unlinkedEvents = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttendanceRestoreProgressRecordsCompanion(
                ownerUserId: ownerUserId,
                businessId: businessId,
                status: status,
                nextCursor: nextCursor,
                pagesImported: pagesImported,
                eventsImported: eventsImported,
                pendingRecords: pendingRecords,
                collisions: collisions,
                unsupportedLegacy: unsupportedLegacy,
                unlinkedEvents: unlinkedEvents,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String ownerUserId,
                required String businessId,
                required String status,
                Value<String?> nextCursor = const Value.absent(),
                Value<int> pagesImported = const Value.absent(),
                Value<int> eventsImported = const Value.absent(),
                Value<int> pendingRecords = const Value.absent(),
                Value<int> collisions = const Value.absent(),
                Value<int> unsupportedLegacy = const Value.absent(),
                Value<int> unlinkedEvents = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AttendanceRestoreProgressRecordsCompanion.insert(
                ownerUserId: ownerUserId,
                businessId: businessId,
                status: status,
                nextCursor: nextCursor,
                pagesImported: pagesImported,
                eventsImported: eventsImported,
                pendingRecords: pendingRecords,
                collisions: collisions,
                unsupportedLegacy: unsupportedLegacy,
                unlinkedEvents: unlinkedEvents,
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

typedef $$AttendanceRestoreProgressRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AttendanceRestoreProgressRecordsTable,
      AttendanceRestoreProgressRecord,
      $$AttendanceRestoreProgressRecordsTableFilterComposer,
      $$AttendanceRestoreProgressRecordsTableOrderingComposer,
      $$AttendanceRestoreProgressRecordsTableAnnotationComposer,
      $$AttendanceRestoreProgressRecordsTableCreateCompanionBuilder,
      $$AttendanceRestoreProgressRecordsTableUpdateCompanionBuilder,
      (
        AttendanceRestoreProgressRecord,
        BaseReferences<
          _$AppDatabase,
          $AttendanceRestoreProgressRecordsTable,
          AttendanceRestoreProgressRecord
        >,
      ),
      AttendanceRestoreProgressRecord,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ProductRecordsTableTableManager get productRecords =>
      $$ProductRecordsTableTableManager(_db, _db.productRecords);
  $$ProductPublishAttemptRecordsTableTableManager
  get productPublishAttemptRecords =>
      $$ProductPublishAttemptRecordsTableTableManager(
        _db,
        _db.productPublishAttemptRecords,
      );
  $$ProductDiscoveryRecordsTableTableManager get productDiscoveryRecords =>
      $$ProductDiscoveryRecordsTableTableManager(
        _db,
        _db.productDiscoveryRecords,
      );
  $$OrderRecordsTableTableManager get orderRecords =>
      $$OrderRecordsTableTableManager(_db, _db.orderRecords);
  $$OrderItemRecordsTableTableManager get orderItemRecords =>
      $$OrderItemRecordsTableTableManager(_db, _db.orderItemRecords);
  $$CartRecordsTableTableManager get cartRecords =>
      $$CartRecordsTableTableManager(_db, _db.cartRecords);
  $$CartActiveSelectionRecordsTableTableManager
  get cartActiveSelectionRecords =>
      $$CartActiveSelectionRecordsTableTableManager(
        _db,
        _db.cartActiveSelectionRecords,
      );
  $$CartItemRecordsTableTableManager get cartItemRecords =>
      $$CartItemRecordsTableTableManager(_db, _db.cartItemRecords);
  $$NotificationRecordsTableTableManager get notificationRecords =>
      $$NotificationRecordsTableTableManager(_db, _db.notificationRecords);
  $$SyncOperationsTableTableManager get syncOperations =>
      $$SyncOperationsTableTableManager(_db, _db.syncOperations);
  $$EmployeeWorkScheduleRecordsTableTableManager
  get employeeWorkScheduleRecords =>
      $$EmployeeWorkScheduleRecordsTableTableManager(
        _db,
        _db.employeeWorkScheduleRecords,
      );
  $$AttendanceRecordsTableTableManager get attendanceRecords =>
      $$AttendanceRecordsTableTableManager(_db, _db.attendanceRecords);
  $$EmployeeLeaveRecordsTableTableManager get employeeLeaveRecords =>
      $$EmployeeLeaveRecordsTableTableManager(_db, _db.employeeLeaveRecords);
  $$BusinessMembershipCacheRecordsTableTableManager
  get businessMembershipCacheRecords =>
      $$BusinessMembershipCacheRecordsTableTableManager(
        _db,
        _db.businessMembershipCacheRecords,
      );
  $$BusinessLocationCacheRecordsTableTableManager
  get businessLocationCacheRecords =>
      $$BusinessLocationCacheRecordsTableTableManager(
        _db,
        _db.businessLocationCacheRecords,
      );
  $$OrderRecipientRecordsTableTableManager get orderRecipientRecords =>
      $$OrderRecipientRecordsTableTableManager(_db, _db.orderRecipientRecords);
  $$AttendanceRestoreEventsTableTableManager get attendanceRestoreEvents =>
      $$AttendanceRestoreEventsTableTableManager(
        _db,
        _db.attendanceRestoreEvents,
      );
  $$AttendanceRestoreProgressRecordsTableTableManager
  get attendanceRestoreProgressRecords =>
      $$AttendanceRestoreProgressRecordsTableTableManager(
        _db,
        _db.attendanceRestoreProgressRecords,
      );
}
