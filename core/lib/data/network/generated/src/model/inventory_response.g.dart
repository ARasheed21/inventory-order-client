// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inventory_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$InventoryResponse extends InventoryResponse {
  @override
  final String name;
  @override
  final String productId;
  @override
  final int quantityInStock;

  factory _$InventoryResponse([
    void Function(InventoryResponseBuilder)? updates,
  ]) => (InventoryResponseBuilder()..update(updates))._build();

  _$InventoryResponse._({
    required this.name,
    required this.productId,
    required this.quantityInStock,
  }) : super._();
  @override
  InventoryResponse rebuild(void Function(InventoryResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  InventoryResponseBuilder toBuilder() =>
      InventoryResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is InventoryResponse &&
        name == other.name &&
        productId == other.productId &&
        quantityInStock == other.quantityInStock;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, productId.hashCode);
    _$hash = $jc(_$hash, quantityInStock.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'InventoryResponse')
          ..add('name', name)
          ..add('productId', productId)
          ..add('quantityInStock', quantityInStock))
        .toString();
  }
}

class InventoryResponseBuilder
    implements Builder<InventoryResponse, InventoryResponseBuilder> {
  _$InventoryResponse? _$v;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _productId;
  String? get productId => _$this._productId;
  set productId(String? productId) => _$this._productId = productId;

  int? _quantityInStock;
  int? get quantityInStock => _$this._quantityInStock;
  set quantityInStock(int? quantityInStock) =>
      _$this._quantityInStock = quantityInStock;

  InventoryResponseBuilder() {
    InventoryResponse._defaults(this);
  }

  InventoryResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _name = $v.name;
      _productId = $v.productId;
      _quantityInStock = $v.quantityInStock;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(InventoryResponse other) {
    _$v = other as _$InventoryResponse;
  }

  @override
  void update(void Function(InventoryResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  InventoryResponse build() => _build();

  _$InventoryResponse _build() {
    final _$result =
        _$v ??
        _$InventoryResponse._(
          name: BuiltValueNullFieldError.checkNotNull(
            name,
            r'InventoryResponse',
            'name',
          ),
          productId: BuiltValueNullFieldError.checkNotNull(
            productId,
            r'InventoryResponse',
            'productId',
          ),
          quantityInStock: BuiltValueNullFieldError.checkNotNull(
            quantityInStock,
            r'InventoryResponse',
            'quantityInStock',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
