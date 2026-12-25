// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_product_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$UpdateProductRequest extends UpdateProductRequest {
  @override
  final String? category;
  @override
  final String currency;
  @override
  final String? description;
  @override
  final String name;
  @override
  final String price;
  @override
  final int quantityInStock;
  @override
  final int? version;

  factory _$UpdateProductRequest([
    void Function(UpdateProductRequestBuilder)? updates,
  ]) => (UpdateProductRequestBuilder()..update(updates))._build();

  _$UpdateProductRequest._({
    this.category,
    required this.currency,
    this.description,
    required this.name,
    required this.price,
    required this.quantityInStock,
    this.version,
  }) : super._();
  @override
  UpdateProductRequest rebuild(
    void Function(UpdateProductRequestBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  UpdateProductRequestBuilder toBuilder() =>
      UpdateProductRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is UpdateProductRequest &&
        category == other.category &&
        currency == other.currency &&
        description == other.description &&
        name == other.name &&
        price == other.price &&
        quantityInStock == other.quantityInStock &&
        version == other.version;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, category.hashCode);
    _$hash = $jc(_$hash, currency.hashCode);
    _$hash = $jc(_$hash, description.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, price.hashCode);
    _$hash = $jc(_$hash, quantityInStock.hashCode);
    _$hash = $jc(_$hash, version.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'UpdateProductRequest')
          ..add('category', category)
          ..add('currency', currency)
          ..add('description', description)
          ..add('name', name)
          ..add('price', price)
          ..add('quantityInStock', quantityInStock)
          ..add('version', version))
        .toString();
  }
}

class UpdateProductRequestBuilder
    implements Builder<UpdateProductRequest, UpdateProductRequestBuilder> {
  _$UpdateProductRequest? _$v;

  String? _category;
  String? get category => _$this._category;
  set category(String? category) => _$this._category = category;

  String? _currency;
  String? get currency => _$this._currency;
  set currency(String? currency) => _$this._currency = currency;

  String? _description;
  String? get description => _$this._description;
  set description(String? description) => _$this._description = description;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _price;
  String? get price => _$this._price;
  set price(String? price) => _$this._price = price;

  int? _quantityInStock;
  int? get quantityInStock => _$this._quantityInStock;
  set quantityInStock(int? quantityInStock) =>
      _$this._quantityInStock = quantityInStock;

  int? _version;
  int? get version => _$this._version;
  set version(int? version) => _$this._version = version;

  UpdateProductRequestBuilder() {
    UpdateProductRequest._defaults(this);
  }

  UpdateProductRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _category = $v.category;
      _currency = $v.currency;
      _description = $v.description;
      _name = $v.name;
      _price = $v.price;
      _quantityInStock = $v.quantityInStock;
      _version = $v.version;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(UpdateProductRequest other) {
    _$v = other as _$UpdateProductRequest;
  }

  @override
  void update(void Function(UpdateProductRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  UpdateProductRequest build() => _build();

  _$UpdateProductRequest _build() {
    final _$result =
        _$v ??
        _$UpdateProductRequest._(
          category: category,
          currency: BuiltValueNullFieldError.checkNotNull(
            currency,
            r'UpdateProductRequest',
            'currency',
          ),
          description: description,
          name: BuiltValueNullFieldError.checkNotNull(
            name,
            r'UpdateProductRequest',
            'name',
          ),
          price: BuiltValueNullFieldError.checkNotNull(
            price,
            r'UpdateProductRequest',
            'price',
          ),
          quantityInStock: BuiltValueNullFieldError.checkNotNull(
            quantityInStock,
            r'UpdateProductRequest',
            'quantityInStock',
          ),
          version: version,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
