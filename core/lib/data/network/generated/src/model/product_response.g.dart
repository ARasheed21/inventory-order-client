// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ProductResponse extends ProductResponse {
  @override
  final String? category;
  @override
  final String currency;
  @override
  final String? description;
  @override
  final String id;
  @override
  final BuiltList<ProductImageResponse> images;
  @override
  final String name;
  @override
  final String price;
  @override
  final int quantityAvailable;
  @override
  final int quantityInStock;
  @override
  final int version;

  factory _$ProductResponse([void Function(ProductResponseBuilder)? updates]) =>
      (ProductResponseBuilder()..update(updates))._build();

  _$ProductResponse._({
    this.category,
    required this.currency,
    this.description,
    required this.id,
    required this.images,
    required this.name,
    required this.price,
    required this.quantityAvailable,
    required this.quantityInStock,
    required this.version,
  }) : super._();
  @override
  ProductResponse rebuild(void Function(ProductResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ProductResponseBuilder toBuilder() => ProductResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ProductResponse &&
        category == other.category &&
        currency == other.currency &&
        description == other.description &&
        id == other.id &&
        images == other.images &&
        name == other.name &&
        price == other.price &&
        quantityAvailable == other.quantityAvailable &&
        quantityInStock == other.quantityInStock &&
        version == other.version;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, category.hashCode);
    _$hash = $jc(_$hash, currency.hashCode);
    _$hash = $jc(_$hash, description.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, images.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, price.hashCode);
    _$hash = $jc(_$hash, quantityAvailable.hashCode);
    _$hash = $jc(_$hash, quantityInStock.hashCode);
    _$hash = $jc(_$hash, version.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ProductResponse')
          ..add('category', category)
          ..add('currency', currency)
          ..add('description', description)
          ..add('id', id)
          ..add('images', images)
          ..add('name', name)
          ..add('price', price)
          ..add('quantityAvailable', quantityAvailable)
          ..add('quantityInStock', quantityInStock)
          ..add('version', version))
        .toString();
  }
}

class ProductResponseBuilder
    implements Builder<ProductResponse, ProductResponseBuilder> {
  _$ProductResponse? _$v;

  String? _category;
  String? get category => _$this._category;
  set category(String? category) => _$this._category = category;

  String? _currency;
  String? get currency => _$this._currency;
  set currency(String? currency) => _$this._currency = currency;

  String? _description;
  String? get description => _$this._description;
  set description(String? description) => _$this._description = description;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  ListBuilder<ProductImageResponse>? _images;
  ListBuilder<ProductImageResponse> get images =>
      _$this._images ??= ListBuilder<ProductImageResponse>();
  set images(ListBuilder<ProductImageResponse>? images) =>
      _$this._images = images;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _price;
  String? get price => _$this._price;
  set price(String? price) => _$this._price = price;

  int? _quantityAvailable;
  int? get quantityAvailable => _$this._quantityAvailable;
  set quantityAvailable(int? quantityAvailable) =>
      _$this._quantityAvailable = quantityAvailable;

  int? _quantityInStock;
  int? get quantityInStock => _$this._quantityInStock;
  set quantityInStock(int? quantityInStock) =>
      _$this._quantityInStock = quantityInStock;

  int? _version;
  int? get version => _$this._version;
  set version(int? version) => _$this._version = version;

  ProductResponseBuilder() {
    ProductResponse._defaults(this);
  }

  ProductResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _category = $v.category;
      _currency = $v.currency;
      _description = $v.description;
      _id = $v.id;
      _images = $v.images.toBuilder();
      _name = $v.name;
      _price = $v.price;
      _quantityAvailable = $v.quantityAvailable;
      _quantityInStock = $v.quantityInStock;
      _version = $v.version;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ProductResponse other) {
    _$v = other as _$ProductResponse;
  }

  @override
  void update(void Function(ProductResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ProductResponse build() => _build();

  _$ProductResponse _build() {
    _$ProductResponse _$result;
    try {
      _$result =
          _$v ??
          _$ProductResponse._(
            category: category,
            currency: BuiltValueNullFieldError.checkNotNull(
              currency,
              r'ProductResponse',
              'currency',
            ),
            description: description,
            id: BuiltValueNullFieldError.checkNotNull(
              id,
              r'ProductResponse',
              'id',
            ),
            images: images.build(),
            name: BuiltValueNullFieldError.checkNotNull(
              name,
              r'ProductResponse',
              'name',
            ),
            price: BuiltValueNullFieldError.checkNotNull(
              price,
              r'ProductResponse',
              'price',
            ),
            quantityAvailable: BuiltValueNullFieldError.checkNotNull(
              quantityAvailable,
              r'ProductResponse',
              'quantityAvailable',
            ),
            quantityInStock: BuiltValueNullFieldError.checkNotNull(
              quantityInStock,
              r'ProductResponse',
              'quantityInStock',
            ),
            version: BuiltValueNullFieldError.checkNotNull(
              version,
              r'ProductResponse',
              'version',
            ),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'images';
        images.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'ProductResponse',
          _$failedField,
          e.toString(),
        );
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
