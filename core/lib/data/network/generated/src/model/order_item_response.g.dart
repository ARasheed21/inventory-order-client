// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_item_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$OrderItemResponse extends OrderItemResponse {
  @override
  final String productId;
  @override
  final String productName;
  @override
  final int quantity;
  @override
  final String sku;
  @override
  final num unitPrice;

  factory _$OrderItemResponse([
    void Function(OrderItemResponseBuilder)? updates,
  ]) => (OrderItemResponseBuilder()..update(updates))._build();

  _$OrderItemResponse._({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.sku,
    required this.unitPrice,
  }) : super._();
  @override
  OrderItemResponse rebuild(void Function(OrderItemResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  OrderItemResponseBuilder toBuilder() =>
      OrderItemResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is OrderItemResponse &&
        productId == other.productId &&
        productName == other.productName &&
        quantity == other.quantity &&
        sku == other.sku &&
        unitPrice == other.unitPrice;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, productId.hashCode);
    _$hash = $jc(_$hash, productName.hashCode);
    _$hash = $jc(_$hash, quantity.hashCode);
    _$hash = $jc(_$hash, sku.hashCode);
    _$hash = $jc(_$hash, unitPrice.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'OrderItemResponse')
          ..add('productId', productId)
          ..add('productName', productName)
          ..add('quantity', quantity)
          ..add('sku', sku)
          ..add('unitPrice', unitPrice))
        .toString();
  }
}

class OrderItemResponseBuilder
    implements Builder<OrderItemResponse, OrderItemResponseBuilder> {
  _$OrderItemResponse? _$v;

  String? _productId;
  String? get productId => _$this._productId;
  set productId(String? productId) => _$this._productId = productId;

  String? _productName;
  String? get productName => _$this._productName;
  set productName(String? productName) => _$this._productName = productName;

  int? _quantity;
  int? get quantity => _$this._quantity;
  set quantity(int? quantity) => _$this._quantity = quantity;

  String? _sku;
  String? get sku => _$this._sku;
  set sku(String? sku) => _$this._sku = sku;

  num? _unitPrice;
  num? get unitPrice => _$this._unitPrice;
  set unitPrice(num? unitPrice) => _$this._unitPrice = unitPrice;

  OrderItemResponseBuilder() {
    OrderItemResponse._defaults(this);
  }

  OrderItemResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _productId = $v.productId;
      _productName = $v.productName;
      _quantity = $v.quantity;
      _sku = $v.sku;
      _unitPrice = $v.unitPrice;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(OrderItemResponse other) {
    _$v = other as _$OrderItemResponse;
  }

  @override
  void update(void Function(OrderItemResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  OrderItemResponse build() => _build();

  _$OrderItemResponse _build() {
    final _$result =
        _$v ??
        _$OrderItemResponse._(
          productId: BuiltValueNullFieldError.checkNotNull(
            productId,
            r'OrderItemResponse',
            'productId',
          ),
          productName: BuiltValueNullFieldError.checkNotNull(
            productName,
            r'OrderItemResponse',
            'productName',
          ),
          quantity: BuiltValueNullFieldError.checkNotNull(
            quantity,
            r'OrderItemResponse',
            'quantity',
          ),
          sku: BuiltValueNullFieldError.checkNotNull(
            sku,
            r'OrderItemResponse',
            'sku',
          ),
          unitPrice: BuiltValueNullFieldError.checkNotNull(
            unitPrice,
            r'OrderItemResponse',
            'unitPrice',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
