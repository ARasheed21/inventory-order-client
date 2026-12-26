// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'saved_database.dart';

// ignore_for_file: type=lint
class $SavedProductsTable extends SavedProducts
    with TableInfo<$SavedProductsTable, SavedProduct> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedProductsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ownerMeta = const VerificationMeta('owner');
  @override
  late final GeneratedColumn<String> owner = GeneratedColumn<String>(
    'owner',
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
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  @override
  late final GeneratedColumn<String> price = GeneratedColumn<String>(
    'price',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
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
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _availableMeta = const VerificationMeta(
    'available',
  );
  @override
  late final GeneratedColumn<int> available = GeneratedColumn<int>(
    'available',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imagesMeta = const VerificationMeta('images');
  @override
  late final GeneratedColumn<String> images = GeneratedColumn<String>(
    'images',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>('[]'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    owner,
    id,
    name,
    description,
    price,
    currency,
    category,
    available,
    images,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_products';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedProduct> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('owner')) {
      context.handle(
        _ownerMeta,
        owner.isAcceptableOrUnknown(data['owner']!, _ownerMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerMeta);
    }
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
    if (data.containsKey('price')) {
      context.handle(
        _priceMeta,
        price.isAcceptableOrUnknown(data['price']!, _priceMeta),
      );
    } else if (isInserting) {
      context.missing(_priceMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('available')) {
      context.handle(
        _availableMeta,
        available.isAcceptableOrUnknown(data['available']!, _availableMeta),
      );
    } else if (isInserting) {
      context.missing(_availableMeta);
    }
    if (data.containsKey('images')) {
      context.handle(
        _imagesMeta,
        images.isAcceptableOrUnknown(data['images']!, _imagesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {owner, id};
  @override
  SavedProduct map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedProduct(
      owner: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      price: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}price'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      ),
      available: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}available'],
      )!,
      images: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}images'],
      )!,
    );
  }

  @override
  $SavedProductsTable createAlias(String alias) {
    return $SavedProductsTable(attachedDatabase, alias);
  }
}

class SavedProduct extends DataClass implements Insertable<SavedProduct> {
  final String owner;
  final String id;
  final String name;
  final String description;
  final String price;
  final String currency;
  final String? category;
  final int available;

  /// See `product_images_json.dart`. Since version 2.
  final String images;
  const SavedProduct({
    required this.owner,
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.currency,
    this.category,
    required this.available,
    required this.images,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['owner'] = Variable<String>(owner);
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['description'] = Variable<String>(description);
    map['price'] = Variable<String>(price);
    map['currency'] = Variable<String>(currency);
    if (!nullToAbsent || category != null) {
      map['category'] = Variable<String>(category);
    }
    map['available'] = Variable<int>(available);
    map['images'] = Variable<String>(images);
    return map;
  }

  SavedProductsCompanion toCompanion(bool nullToAbsent) {
    return SavedProductsCompanion(
      owner: Value(owner),
      id: Value(id),
      name: Value(name),
      description: Value(description),
      price: Value(price),
      currency: Value(currency),
      category: category == null && nullToAbsent
          ? const Value.absent()
          : Value(category),
      available: Value(available),
      images: Value(images),
    );
  }

  factory SavedProduct.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedProduct(
      owner: serializer.fromJson<String>(json['owner']),
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String>(json['description']),
      price: serializer.fromJson<String>(json['price']),
      currency: serializer.fromJson<String>(json['currency']),
      category: serializer.fromJson<String?>(json['category']),
      available: serializer.fromJson<int>(json['available']),
      images: serializer.fromJson<String>(json['images']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'owner': serializer.toJson<String>(owner),
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String>(description),
      'price': serializer.toJson<String>(price),
      'currency': serializer.toJson<String>(currency),
      'category': serializer.toJson<String?>(category),
      'available': serializer.toJson<int>(available),
      'images': serializer.toJson<String>(images),
    };
  }

  SavedProduct copyWith({
    String? owner,
    String? id,
    String? name,
    String? description,
    String? price,
    String? currency,
    Value<String?> category = const Value.absent(),
    int? available,
    String? images,
  }) => SavedProduct(
    owner: owner ?? this.owner,
    id: id ?? this.id,
    name: name ?? this.name,
    description: description ?? this.description,
    price: price ?? this.price,
    currency: currency ?? this.currency,
    category: category.present ? category.value : this.category,
    available: available ?? this.available,
    images: images ?? this.images,
  );
  SavedProduct copyWithCompanion(SavedProductsCompanion data) {
    return SavedProduct(
      owner: data.owner.present ? data.owner.value : this.owner,
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      price: data.price.present ? data.price.value : this.price,
      currency: data.currency.present ? data.currency.value : this.currency,
      category: data.category.present ? data.category.value : this.category,
      available: data.available.present ? data.available.value : this.available,
      images: data.images.present ? data.images.value : this.images,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedProduct(')
          ..write('owner: $owner, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('price: $price, ')
          ..write('currency: $currency, ')
          ..write('category: $category, ')
          ..write('available: $available, ')
          ..write('images: $images')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    owner,
    id,
    name,
    description,
    price,
    currency,
    category,
    available,
    images,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedProduct &&
          other.owner == this.owner &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.price == this.price &&
          other.currency == this.currency &&
          other.category == this.category &&
          other.available == this.available &&
          other.images == this.images);
}

class SavedProductsCompanion extends UpdateCompanion<SavedProduct> {
  final Value<String> owner;
  final Value<String> id;
  final Value<String> name;
  final Value<String> description;
  final Value<String> price;
  final Value<String> currency;
  final Value<String?> category;
  final Value<int> available;
  final Value<String> images;
  final Value<int> rowid;
  const SavedProductsCompanion({
    this.owner = const Value.absent(),
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.price = const Value.absent(),
    this.currency = const Value.absent(),
    this.category = const Value.absent(),
    this.available = const Value.absent(),
    this.images = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavedProductsCompanion.insert({
    required String owner,
    required String id,
    required String name,
    required String description,
    required String price,
    required String currency,
    this.category = const Value.absent(),
    required int available,
    this.images = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : owner = Value(owner),
       id = Value(id),
       name = Value(name),
       description = Value(description),
       price = Value(price),
       currency = Value(currency),
       available = Value(available);
  static Insertable<SavedProduct> custom({
    Expression<String>? owner,
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? price,
    Expression<String>? currency,
    Expression<String>? category,
    Expression<int>? available,
    Expression<String>? images,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (owner != null) 'owner': owner,
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (price != null) 'price': price,
      if (currency != null) 'currency': currency,
      if (category != null) 'category': category,
      if (available != null) 'available': available,
      if (images != null) 'images': images,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavedProductsCompanion copyWith({
    Value<String>? owner,
    Value<String>? id,
    Value<String>? name,
    Value<String>? description,
    Value<String>? price,
    Value<String>? currency,
    Value<String?>? category,
    Value<int>? available,
    Value<String>? images,
    Value<int>? rowid,
  }) {
    return SavedProductsCompanion(
      owner: owner ?? this.owner,
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      currency: currency ?? this.currency,
      category: category ?? this.category,
      available: available ?? this.available,
      images: images ?? this.images,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (owner.present) {
      map['owner'] = Variable<String>(owner.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (price.present) {
      map['price'] = Variable<String>(price.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (available.present) {
      map['available'] = Variable<int>(available.value);
    }
    if (images.present) {
      map['images'] = Variable<String>(images.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedProductsCompanion(')
          ..write('owner: $owner, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('price: $price, ')
          ..write('currency: $currency, ')
          ..write('category: $category, ')
          ..write('available: $available, ')
          ..write('images: $images, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SavedOrdersTable extends SavedOrders
    with TableInfo<$SavedOrdersTable, SavedOrder> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedOrdersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ownerMeta = const VerificationMeta('owner');
  @override
  late final GeneratedColumn<String> owner = GeneratedColumn<String>(
    'owner',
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
  static const VerificationMeta _placedAtMeta = const VerificationMeta(
    'placedAt',
  );
  @override
  late final GeneratedColumn<int> placedAt = GeneratedColumn<int>(
    'placed_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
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
  @override
  List<GeneratedColumn> get $columns => [owner, id, placedAt, body];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_orders';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedOrder> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('owner')) {
      context.handle(
        _ownerMeta,
        owner.isAcceptableOrUnknown(data['owner']!, _ownerMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('placed_at')) {
      context.handle(
        _placedAtMeta,
        placedAt.isAcceptableOrUnknown(data['placed_at']!, _placedAtMeta),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {owner, id};
  @override
  SavedOrder map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedOrder(
      owner: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      placedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}placed_at'],
      ),
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
    );
  }

  @override
  $SavedOrdersTable createAlias(String alias) {
    return $SavedOrdersTable(attachedDatabase, alias);
  }
}

class SavedOrder extends DataClass implements Insertable<SavedOrder> {
  final String owner;
  final String id;

  /// Microseconds since 1970, to sort by. `null` when the server did not say.
  final int? placedAt;

  /// The whole order, see `order_json.dart`. It is only ever read as one.
  final String body;
  const SavedOrder({
    required this.owner,
    required this.id,
    this.placedAt,
    required this.body,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['owner'] = Variable<String>(owner);
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || placedAt != null) {
      map['placed_at'] = Variable<int>(placedAt);
    }
    map['body'] = Variable<String>(body);
    return map;
  }

  SavedOrdersCompanion toCompanion(bool nullToAbsent) {
    return SavedOrdersCompanion(
      owner: Value(owner),
      id: Value(id),
      placedAt: placedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(placedAt),
      body: Value(body),
    );
  }

  factory SavedOrder.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedOrder(
      owner: serializer.fromJson<String>(json['owner']),
      id: serializer.fromJson<String>(json['id']),
      placedAt: serializer.fromJson<int?>(json['placedAt']),
      body: serializer.fromJson<String>(json['body']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'owner': serializer.toJson<String>(owner),
      'id': serializer.toJson<String>(id),
      'placedAt': serializer.toJson<int?>(placedAt),
      'body': serializer.toJson<String>(body),
    };
  }

  SavedOrder copyWith({
    String? owner,
    String? id,
    Value<int?> placedAt = const Value.absent(),
    String? body,
  }) => SavedOrder(
    owner: owner ?? this.owner,
    id: id ?? this.id,
    placedAt: placedAt.present ? placedAt.value : this.placedAt,
    body: body ?? this.body,
  );
  SavedOrder copyWithCompanion(SavedOrdersCompanion data) {
    return SavedOrder(
      owner: data.owner.present ? data.owner.value : this.owner,
      id: data.id.present ? data.id.value : this.id,
      placedAt: data.placedAt.present ? data.placedAt.value : this.placedAt,
      body: data.body.present ? data.body.value : this.body,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedOrder(')
          ..write('owner: $owner, ')
          ..write('id: $id, ')
          ..write('placedAt: $placedAt, ')
          ..write('body: $body')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(owner, id, placedAt, body);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedOrder &&
          other.owner == this.owner &&
          other.id == this.id &&
          other.placedAt == this.placedAt &&
          other.body == this.body);
}

class SavedOrdersCompanion extends UpdateCompanion<SavedOrder> {
  final Value<String> owner;
  final Value<String> id;
  final Value<int?> placedAt;
  final Value<String> body;
  final Value<int> rowid;
  const SavedOrdersCompanion({
    this.owner = const Value.absent(),
    this.id = const Value.absent(),
    this.placedAt = const Value.absent(),
    this.body = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavedOrdersCompanion.insert({
    required String owner,
    required String id,
    this.placedAt = const Value.absent(),
    required String body,
    this.rowid = const Value.absent(),
  }) : owner = Value(owner),
       id = Value(id),
       body = Value(body);
  static Insertable<SavedOrder> custom({
    Expression<String>? owner,
    Expression<String>? id,
    Expression<int>? placedAt,
    Expression<String>? body,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (owner != null) 'owner': owner,
      if (id != null) 'id': id,
      if (placedAt != null) 'placed_at': placedAt,
      if (body != null) 'body': body,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavedOrdersCompanion copyWith({
    Value<String>? owner,
    Value<String>? id,
    Value<int?>? placedAt,
    Value<String>? body,
    Value<int>? rowid,
  }) {
    return SavedOrdersCompanion(
      owner: owner ?? this.owner,
      id: id ?? this.id,
      placedAt: placedAt ?? this.placedAt,
      body: body ?? this.body,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (owner.present) {
      map['owner'] = Variable<String>(owner.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (placedAt.present) {
      map['placed_at'] = Variable<int>(placedAt.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedOrdersCompanion(')
          ..write('owner: $owner, ')
          ..write('id: $id, ')
          ..write('placedAt: $placedAt, ')
          ..write('body: $body, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$SavedDatabase extends GeneratedDatabase {
  _$SavedDatabase(QueryExecutor e) : super(e);
  $SavedDatabaseManager get managers => $SavedDatabaseManager(this);
  late final $SavedProductsTable savedProducts = $SavedProductsTable(this);
  late final $SavedOrdersTable savedOrders = $SavedOrdersTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    savedProducts,
    savedOrders,
  ];
}

typedef $$SavedProductsTableCreateCompanionBuilder =
    SavedProductsCompanion Function({
      required String owner,
      required String id,
      required String name,
      required String description,
      required String price,
      required String currency,
      Value<String?> category,
      required int available,
      Value<String> images,
      Value<int> rowid,
    });
typedef $$SavedProductsTableUpdateCompanionBuilder =
    SavedProductsCompanion Function({
      Value<String> owner,
      Value<String> id,
      Value<String> name,
      Value<String> description,
      Value<String> price,
      Value<String> currency,
      Value<String?> category,
      Value<int> available,
      Value<String> images,
      Value<int> rowid,
    });

class $$SavedProductsTableFilterComposer
    extends Composer<_$SavedDatabase, $SavedProductsTable> {
  $$SavedProductsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get available => $composableBuilder(
    column: $table.available,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get images => $composableBuilder(
    column: $table.images,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SavedProductsTableOrderingComposer
    extends Composer<_$SavedDatabase, $SavedProductsTable> {
  $$SavedProductsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get available => $composableBuilder(
    column: $table.available,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get images => $composableBuilder(
    column: $table.images,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SavedProductsTableAnnotationComposer
    extends Composer<_$SavedDatabase, $SavedProductsTable> {
  $$SavedProductsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get owner =>
      $composableBuilder(column: $table.owner, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<int> get available =>
      $composableBuilder(column: $table.available, builder: (column) => column);

  GeneratedColumn<String> get images =>
      $composableBuilder(column: $table.images, builder: (column) => column);
}

class $$SavedProductsTableTableManager
    extends
        RootTableManager<
          _$SavedDatabase,
          $SavedProductsTable,
          SavedProduct,
          $$SavedProductsTableFilterComposer,
          $$SavedProductsTableOrderingComposer,
          $$SavedProductsTableAnnotationComposer,
          $$SavedProductsTableCreateCompanionBuilder,
          $$SavedProductsTableUpdateCompanionBuilder,
          (
            SavedProduct,
            BaseReferences<_$SavedDatabase, $SavedProductsTable, SavedProduct>,
          ),
          SavedProduct,
          PrefetchHooks Function()
        > {
  $$SavedProductsTableTableManager(
    _$SavedDatabase db,
    $SavedProductsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedProductsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavedProductsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavedProductsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> owner = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> price = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<int> available = const Value.absent(),
                Value<String> images = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavedProductsCompanion(
                owner: owner,
                id: id,
                name: name,
                description: description,
                price: price,
                currency: currency,
                category: category,
                available: available,
                images: images,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String owner,
                required String id,
                required String name,
                required String description,
                required String price,
                required String currency,
                Value<String?> category = const Value.absent(),
                required int available,
                Value<String> images = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavedProductsCompanion.insert(
                owner: owner,
                id: id,
                name: name,
                description: description,
                price: price,
                currency: currency,
                category: category,
                available: available,
                images: images,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SavedProductsTableProcessedTableManager =
    ProcessedTableManager<
      _$SavedDatabase,
      $SavedProductsTable,
      SavedProduct,
      $$SavedProductsTableFilterComposer,
      $$SavedProductsTableOrderingComposer,
      $$SavedProductsTableAnnotationComposer,
      $$SavedProductsTableCreateCompanionBuilder,
      $$SavedProductsTableUpdateCompanionBuilder,
      (
        SavedProduct,
        BaseReferences<_$SavedDatabase, $SavedProductsTable, SavedProduct>,
      ),
      SavedProduct,
      PrefetchHooks Function()
    >;
typedef $$SavedOrdersTableCreateCompanionBuilder =
    SavedOrdersCompanion Function({
      required String owner,
      required String id,
      Value<int?> placedAt,
      required String body,
      Value<int> rowid,
    });
typedef $$SavedOrdersTableUpdateCompanionBuilder =
    SavedOrdersCompanion Function({
      Value<String> owner,
      Value<String> id,
      Value<int?> placedAt,
      Value<String> body,
      Value<int> rowid,
    });

class $$SavedOrdersTableFilterComposer
    extends Composer<_$SavedDatabase, $SavedOrdersTable> {
  $$SavedOrdersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get placedAt => $composableBuilder(
    column: $table.placedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SavedOrdersTableOrderingComposer
    extends Composer<_$SavedDatabase, $SavedOrdersTable> {
  $$SavedOrdersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get placedAt => $composableBuilder(
    column: $table.placedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SavedOrdersTableAnnotationComposer
    extends Composer<_$SavedDatabase, $SavedOrdersTable> {
  $$SavedOrdersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get owner =>
      $composableBuilder(column: $table.owner, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get placedAt =>
      $composableBuilder(column: $table.placedAt, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);
}

class $$SavedOrdersTableTableManager
    extends
        RootTableManager<
          _$SavedDatabase,
          $SavedOrdersTable,
          SavedOrder,
          $$SavedOrdersTableFilterComposer,
          $$SavedOrdersTableOrderingComposer,
          $$SavedOrdersTableAnnotationComposer,
          $$SavedOrdersTableCreateCompanionBuilder,
          $$SavedOrdersTableUpdateCompanionBuilder,
          (
            SavedOrder,
            BaseReferences<_$SavedDatabase, $SavedOrdersTable, SavedOrder>,
          ),
          SavedOrder,
          PrefetchHooks Function()
        > {
  $$SavedOrdersTableTableManager(_$SavedDatabase db, $SavedOrdersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedOrdersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavedOrdersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavedOrdersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> owner = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<int?> placedAt = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavedOrdersCompanion(
                owner: owner,
                id: id,
                placedAt: placedAt,
                body: body,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String owner,
                required String id,
                Value<int?> placedAt = const Value.absent(),
                required String body,
                Value<int> rowid = const Value.absent(),
              }) => SavedOrdersCompanion.insert(
                owner: owner,
                id: id,
                placedAt: placedAt,
                body: body,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SavedOrdersTableProcessedTableManager =
    ProcessedTableManager<
      _$SavedDatabase,
      $SavedOrdersTable,
      SavedOrder,
      $$SavedOrdersTableFilterComposer,
      $$SavedOrdersTableOrderingComposer,
      $$SavedOrdersTableAnnotationComposer,
      $$SavedOrdersTableCreateCompanionBuilder,
      $$SavedOrdersTableUpdateCompanionBuilder,
      (
        SavedOrder,
        BaseReferences<_$SavedDatabase, $SavedOrdersTable, SavedOrder>,
      ),
      SavedOrder,
      PrefetchHooks Function()
    >;

class $SavedDatabaseManager {
  final _$SavedDatabase _db;
  $SavedDatabaseManager(this._db);
  $$SavedProductsTableTableManager get savedProducts =>
      $$SavedProductsTableTableManager(_db, _db.savedProducts);
  $$SavedOrdersTableTableManager get savedOrders =>
      $$SavedOrdersTableTableManager(_db, _db.savedOrders);
}
