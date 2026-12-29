// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reserved_inventory_item.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ReservedInventoryItem extends ReservedInventoryItem {
  @override
  final String name;
  @override
  final String productId;
  @override
  final int quantityAvailable;
  @override
  final int quantityInStock;
  @override
  final int quantityReserved;

  factory _$ReservedInventoryItem([
    void Function(ReservedInventoryItemBuilder)? updates,
  ]) => (ReservedInventoryItemBuilder()..update(updates))._build();

  _$ReservedInventoryItem._({
    required this.name,
    required this.productId,
    required this.quantityAvailable,
    required this.quantityInStock,
    required this.quantityReserved,
  }) : super._();
  @override
  ReservedInventoryItem rebuild(
    void Function(ReservedInventoryItemBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  ReservedInventoryItemBuilder toBuilder() =>
      ReservedInventoryItemBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ReservedInventoryItem &&
        name == other.name &&
        productId == other.productId &&
        quantityAvailable == other.quantityAvailable &&
        quantityInStock == other.quantityInStock &&
        quantityReserved == other.quantityReserved;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, productId.hashCode);
    _$hash = $jc(_$hash, quantityAvailable.hashCode);
    _$hash = $jc(_$hash, quantityInStock.hashCode);
    _$hash = $jc(_$hash, quantityReserved.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ReservedInventoryItem')
          ..add('name', name)
          ..add('productId', productId)
          ..add('quantityAvailable', quantityAvailable)
          ..add('quantityInStock', quantityInStock)
          ..add('quantityReserved', quantityReserved))
        .toString();
  }
}

class ReservedInventoryItemBuilder
    implements Builder<ReservedInventoryItem, ReservedInventoryItemBuilder> {
  _$ReservedInventoryItem? _$v;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _productId;
  String? get productId => _$this._productId;
  set productId(String? productId) => _$this._productId = productId;

  int? _quantityAvailable;
  int? get quantityAvailable => _$this._quantityAvailable;
  set quantityAvailable(int? quantityAvailable) =>
      _$this._quantityAvailable = quantityAvailable;

  int? _quantityInStock;
  int? get quantityInStock => _$this._quantityInStock;
  set quantityInStock(int? quantityInStock) =>
      _$this._quantityInStock = quantityInStock;

  int? _quantityReserved;
  int? get quantityReserved => _$this._quantityReserved;
  set quantityReserved(int? quantityReserved) =>
      _$this._quantityReserved = quantityReserved;

  ReservedInventoryItemBuilder() {
    ReservedInventoryItem._defaults(this);
  }

  ReservedInventoryItemBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _name = $v.name;
      _productId = $v.productId;
      _quantityAvailable = $v.quantityAvailable;
      _quantityInStock = $v.quantityInStock;
      _quantityReserved = $v.quantityReserved;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ReservedInventoryItem other) {
    _$v = other as _$ReservedInventoryItem;
  }

  @override
  void update(void Function(ReservedInventoryItemBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ReservedInventoryItem build() => _build();

  _$ReservedInventoryItem _build() {
    final _$result =
        _$v ??
        _$ReservedInventoryItem._(
          name: BuiltValueNullFieldError.checkNotNull(
            name,
            r'ReservedInventoryItem',
            'name',
          ),
          productId: BuiltValueNullFieldError.checkNotNull(
            productId,
            r'ReservedInventoryItem',
            'productId',
          ),
          quantityAvailable: BuiltValueNullFieldError.checkNotNull(
            quantityAvailable,
            r'ReservedInventoryItem',
            'quantityAvailable',
          ),
          quantityInStock: BuiltValueNullFieldError.checkNotNull(
            quantityInStock,
            r'ReservedInventoryItem',
            'quantityInStock',
          ),
          quantityReserved: BuiltValueNullFieldError.checkNotNull(
            quantityReserved,
            r'ReservedInventoryItem',
            'quantityReserved',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
