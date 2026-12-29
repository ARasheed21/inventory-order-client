// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shipping_address.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ShippingAddress extends ShippingAddress {
  @override
  final String city;
  @override
  final String country;
  @override
  final String? phone;
  @override
  final String? postalCode;
  @override
  final String? recipientName;
  @override
  final String? state;
  @override
  final String street;

  factory _$ShippingAddress([void Function(ShippingAddressBuilder)? updates]) =>
      (ShippingAddressBuilder()..update(updates))._build();

  _$ShippingAddress._({
    required this.city,
    required this.country,
    this.phone,
    this.postalCode,
    this.recipientName,
    this.state,
    required this.street,
  }) : super._();
  @override
  ShippingAddress rebuild(void Function(ShippingAddressBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ShippingAddressBuilder toBuilder() => ShippingAddressBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ShippingAddress &&
        city == other.city &&
        country == other.country &&
        phone == other.phone &&
        postalCode == other.postalCode &&
        recipientName == other.recipientName &&
        state == other.state &&
        street == other.street;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, city.hashCode);
    _$hash = $jc(_$hash, country.hashCode);
    _$hash = $jc(_$hash, phone.hashCode);
    _$hash = $jc(_$hash, postalCode.hashCode);
    _$hash = $jc(_$hash, recipientName.hashCode);
    _$hash = $jc(_$hash, state.hashCode);
    _$hash = $jc(_$hash, street.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ShippingAddress')
          ..add('city', city)
          ..add('country', country)
          ..add('phone', phone)
          ..add('postalCode', postalCode)
          ..add('recipientName', recipientName)
          ..add('state', state)
          ..add('street', street))
        .toString();
  }
}

class ShippingAddressBuilder
    implements Builder<ShippingAddress, ShippingAddressBuilder> {
  _$ShippingAddress? _$v;

  String? _city;
  String? get city => _$this._city;
  set city(String? city) => _$this._city = city;

  String? _country;
  String? get country => _$this._country;
  set country(String? country) => _$this._country = country;

  String? _phone;
  String? get phone => _$this._phone;
  set phone(String? phone) => _$this._phone = phone;

  String? _postalCode;
  String? get postalCode => _$this._postalCode;
  set postalCode(String? postalCode) => _$this._postalCode = postalCode;

  String? _recipientName;
  String? get recipientName => _$this._recipientName;
  set recipientName(String? recipientName) =>
      _$this._recipientName = recipientName;

  String? _state;
  String? get state => _$this._state;
  set state(String? state) => _$this._state = state;

  String? _street;
  String? get street => _$this._street;
  set street(String? street) => _$this._street = street;

  ShippingAddressBuilder() {
    ShippingAddress._defaults(this);
  }

  ShippingAddressBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _city = $v.city;
      _country = $v.country;
      _phone = $v.phone;
      _postalCode = $v.postalCode;
      _recipientName = $v.recipientName;
      _state = $v.state;
      _street = $v.street;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ShippingAddress other) {
    _$v = other as _$ShippingAddress;
  }

  @override
  void update(void Function(ShippingAddressBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ShippingAddress build() => _build();

  _$ShippingAddress _build() {
    final _$result =
        _$v ??
        _$ShippingAddress._(
          city: BuiltValueNullFieldError.checkNotNull(
            city,
            r'ShippingAddress',
            'city',
          ),
          country: BuiltValueNullFieldError.checkNotNull(
            country,
            r'ShippingAddress',
            'country',
          ),
          phone: phone,
          postalCode: postalCode,
          recipientName: recipientName,
          state: state,
          street: BuiltValueNullFieldError.checkNotNull(
            street,
            r'ShippingAddress',
            'street',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
