// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$OrderResponse extends OrderResponse {
  @override
  final DateTime createdAt;
  @override
  final String currency;
  @override
  final String customerId;
  @override
  final String id;
  @override
  final BuiltList<OrderItemResponse> items;
  @override
  final int reservationSecondsRemaining;
  @override
  final DateTime reservedUntil;
  @override
  final ShippingAddress shippingAddress;
  @override
  final String status;
  @override
  final num totalAmount;

  factory _$OrderResponse([void Function(OrderResponseBuilder)? updates]) =>
      (OrderResponseBuilder()..update(updates))._build();

  _$OrderResponse._({
    required this.createdAt,
    required this.currency,
    required this.customerId,
    required this.id,
    required this.items,
    required this.reservationSecondsRemaining,
    required this.reservedUntil,
    required this.shippingAddress,
    required this.status,
    required this.totalAmount,
  }) : super._();
  @override
  OrderResponse rebuild(void Function(OrderResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  OrderResponseBuilder toBuilder() => OrderResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is OrderResponse &&
        createdAt == other.createdAt &&
        currency == other.currency &&
        customerId == other.customerId &&
        id == other.id &&
        items == other.items &&
        reservationSecondsRemaining == other.reservationSecondsRemaining &&
        reservedUntil == other.reservedUntil &&
        shippingAddress == other.shippingAddress &&
        status == other.status &&
        totalAmount == other.totalAmount;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, currency.hashCode);
    _$hash = $jc(_$hash, customerId.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, items.hashCode);
    _$hash = $jc(_$hash, reservationSecondsRemaining.hashCode);
    _$hash = $jc(_$hash, reservedUntil.hashCode);
    _$hash = $jc(_$hash, shippingAddress.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, totalAmount.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'OrderResponse')
          ..add('createdAt', createdAt)
          ..add('currency', currency)
          ..add('customerId', customerId)
          ..add('id', id)
          ..add('items', items)
          ..add('reservationSecondsRemaining', reservationSecondsRemaining)
          ..add('reservedUntil', reservedUntil)
          ..add('shippingAddress', shippingAddress)
          ..add('status', status)
          ..add('totalAmount', totalAmount))
        .toString();
  }
}

class OrderResponseBuilder
    implements Builder<OrderResponse, OrderResponseBuilder> {
  _$OrderResponse? _$v;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  String? _currency;
  String? get currency => _$this._currency;
  set currency(String? currency) => _$this._currency = currency;

  String? _customerId;
  String? get customerId => _$this._customerId;
  set customerId(String? customerId) => _$this._customerId = customerId;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  ListBuilder<OrderItemResponse>? _items;
  ListBuilder<OrderItemResponse> get items =>
      _$this._items ??= ListBuilder<OrderItemResponse>();
  set items(ListBuilder<OrderItemResponse>? items) => _$this._items = items;

  int? _reservationSecondsRemaining;
  int? get reservationSecondsRemaining => _$this._reservationSecondsRemaining;
  set reservationSecondsRemaining(int? reservationSecondsRemaining) =>
      _$this._reservationSecondsRemaining = reservationSecondsRemaining;

  DateTime? _reservedUntil;
  DateTime? get reservedUntil => _$this._reservedUntil;
  set reservedUntil(DateTime? reservedUntil) =>
      _$this._reservedUntil = reservedUntil;

  ShippingAddressBuilder? _shippingAddress;
  ShippingAddressBuilder get shippingAddress =>
      _$this._shippingAddress ??= ShippingAddressBuilder();
  set shippingAddress(ShippingAddressBuilder? shippingAddress) =>
      _$this._shippingAddress = shippingAddress;

  String? _status;
  String? get status => _$this._status;
  set status(String? status) => _$this._status = status;

  num? _totalAmount;
  num? get totalAmount => _$this._totalAmount;
  set totalAmount(num? totalAmount) => _$this._totalAmount = totalAmount;

  OrderResponseBuilder() {
    OrderResponse._defaults(this);
  }

  OrderResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _createdAt = $v.createdAt;
      _currency = $v.currency;
      _customerId = $v.customerId;
      _id = $v.id;
      _items = $v.items.toBuilder();
      _reservationSecondsRemaining = $v.reservationSecondsRemaining;
      _reservedUntil = $v.reservedUntil;
      _shippingAddress = $v.shippingAddress.toBuilder();
      _status = $v.status;
      _totalAmount = $v.totalAmount;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(OrderResponse other) {
    _$v = other as _$OrderResponse;
  }

  @override
  void update(void Function(OrderResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  OrderResponse build() => _build();

  _$OrderResponse _build() {
    _$OrderResponse _$result;
    try {
      _$result =
          _$v ??
          _$OrderResponse._(
            createdAt: BuiltValueNullFieldError.checkNotNull(
              createdAt,
              r'OrderResponse',
              'createdAt',
            ),
            currency: BuiltValueNullFieldError.checkNotNull(
              currency,
              r'OrderResponse',
              'currency',
            ),
            customerId: BuiltValueNullFieldError.checkNotNull(
              customerId,
              r'OrderResponse',
              'customerId',
            ),
            id: BuiltValueNullFieldError.checkNotNull(
              id,
              r'OrderResponse',
              'id',
            ),
            items: items.build(),
            reservationSecondsRemaining: BuiltValueNullFieldError.checkNotNull(
              reservationSecondsRemaining,
              r'OrderResponse',
              'reservationSecondsRemaining',
            ),
            reservedUntil: BuiltValueNullFieldError.checkNotNull(
              reservedUntil,
              r'OrderResponse',
              'reservedUntil',
            ),
            shippingAddress: shippingAddress.build(),
            status: BuiltValueNullFieldError.checkNotNull(
              status,
              r'OrderResponse',
              'status',
            ),
            totalAmount: BuiltValueNullFieldError.checkNotNull(
              totalAmount,
              r'OrderResponse',
              'totalAmount',
            ),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        items.build();

        _$failedField = 'shippingAddress';
        shippingAddress.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'OrderResponse',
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
