// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'checkout_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CheckoutRequest extends CheckoutRequest {
  @override
  final ShippingAddress shippingAddress;

  factory _$CheckoutRequest([void Function(CheckoutRequestBuilder)? updates]) =>
      (CheckoutRequestBuilder()..update(updates))._build();

  _$CheckoutRequest._({required this.shippingAddress}) : super._();
  @override
  CheckoutRequest rebuild(void Function(CheckoutRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CheckoutRequestBuilder toBuilder() => CheckoutRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CheckoutRequest && shippingAddress == other.shippingAddress;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, shippingAddress.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(
      r'CheckoutRequest',
    )..add('shippingAddress', shippingAddress)).toString();
  }
}

class CheckoutRequestBuilder
    implements Builder<CheckoutRequest, CheckoutRequestBuilder> {
  _$CheckoutRequest? _$v;

  ShippingAddressBuilder? _shippingAddress;
  ShippingAddressBuilder get shippingAddress =>
      _$this._shippingAddress ??= ShippingAddressBuilder();
  set shippingAddress(ShippingAddressBuilder? shippingAddress) =>
      _$this._shippingAddress = shippingAddress;

  CheckoutRequestBuilder() {
    CheckoutRequest._defaults(this);
  }

  CheckoutRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _shippingAddress = $v.shippingAddress.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CheckoutRequest other) {
    _$v = other as _$CheckoutRequest;
  }

  @override
  void update(void Function(CheckoutRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CheckoutRequest build() => _build();

  _$CheckoutRequest _build() {
    _$CheckoutRequest _$result;
    try {
      _$result =
          _$v ?? _$CheckoutRequest._(shippingAddress: shippingAddress.build());
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'shippingAddress';
        shippingAddress.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'CheckoutRequest',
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
