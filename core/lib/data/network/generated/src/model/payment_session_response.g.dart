// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_session_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const PaymentSessionResponseProviderEnum
_$paymentSessionResponseProviderEnum_PAYMOB =
    const PaymentSessionResponseProviderEnum._('PAYMOB');
const PaymentSessionResponseProviderEnum
_$paymentSessionResponseProviderEnum_SIMULATED =
    const PaymentSessionResponseProviderEnum._('SIMULATED');

PaymentSessionResponseProviderEnum _$paymentSessionResponseProviderEnumValueOf(
  String name,
) {
  switch (name) {
    case 'PAYMOB':
      return _$paymentSessionResponseProviderEnum_PAYMOB;
    case 'SIMULATED':
      return _$paymentSessionResponseProviderEnum_SIMULATED;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<PaymentSessionResponseProviderEnum>
_$paymentSessionResponseProviderEnumValues =
    BuiltSet<PaymentSessionResponseProviderEnum>(
      const <PaymentSessionResponseProviderEnum>[
        _$paymentSessionResponseProviderEnum_PAYMOB,
        _$paymentSessionResponseProviderEnum_SIMULATED,
      ],
    );

Serializer<PaymentSessionResponseProviderEnum>
_$paymentSessionResponseProviderEnumSerializer =
    _$PaymentSessionResponseProviderEnumSerializer();

class _$PaymentSessionResponseProviderEnumSerializer
    implements PrimitiveSerializer<PaymentSessionResponseProviderEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'PAYMOB': 'PAYMOB',
    'SIMULATED': 'SIMULATED',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'PAYMOB': 'PAYMOB',
    'SIMULATED': 'SIMULATED',
  };

  @override
  final Iterable<Type> types = const <Type>[PaymentSessionResponseProviderEnum];
  @override
  final String wireName = 'PaymentSessionResponseProviderEnum';

  @override
  Object serialize(
    Serializers serializers,
    PaymentSessionResponseProviderEnum object, {
    FullType specifiedType = FullType.unspecified,
  }) => _toWire[object.name] ?? object.name;

  @override
  PaymentSessionResponseProviderEnum deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) => PaymentSessionResponseProviderEnum.valueOf(
    _fromWire[serialized] ?? (serialized is String ? serialized : ''),
  );
}

class _$PaymentSessionResponse extends PaymentSessionResponse {
  @override
  final String clientSecret;
  @override
  final PaymentSessionResponseProviderEnum provider;
  @override
  final String publicKey;

  factory _$PaymentSessionResponse([
    void Function(PaymentSessionResponseBuilder)? updates,
  ]) => (PaymentSessionResponseBuilder()..update(updates))._build();

  _$PaymentSessionResponse._({
    required this.clientSecret,
    required this.provider,
    required this.publicKey,
  }) : super._();
  @override
  PaymentSessionResponse rebuild(
    void Function(PaymentSessionResponseBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  PaymentSessionResponseBuilder toBuilder() =>
      PaymentSessionResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PaymentSessionResponse &&
        clientSecret == other.clientSecret &&
        provider == other.provider &&
        publicKey == other.publicKey;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, clientSecret.hashCode);
    _$hash = $jc(_$hash, provider.hashCode);
    _$hash = $jc(_$hash, publicKey.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PaymentSessionResponse')
          ..add('clientSecret', clientSecret)
          ..add('provider', provider)
          ..add('publicKey', publicKey))
        .toString();
  }
}

class PaymentSessionResponseBuilder
    implements Builder<PaymentSessionResponse, PaymentSessionResponseBuilder> {
  _$PaymentSessionResponse? _$v;

  String? _clientSecret;
  String? get clientSecret => _$this._clientSecret;
  set clientSecret(String? clientSecret) => _$this._clientSecret = clientSecret;

  PaymentSessionResponseProviderEnum? _provider;
  PaymentSessionResponseProviderEnum? get provider => _$this._provider;
  set provider(PaymentSessionResponseProviderEnum? provider) =>
      _$this._provider = provider;

  String? _publicKey;
  String? get publicKey => _$this._publicKey;
  set publicKey(String? publicKey) => _$this._publicKey = publicKey;

  PaymentSessionResponseBuilder() {
    PaymentSessionResponse._defaults(this);
  }

  PaymentSessionResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _clientSecret = $v.clientSecret;
      _provider = $v.provider;
      _publicKey = $v.publicKey;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PaymentSessionResponse other) {
    _$v = other as _$PaymentSessionResponse;
  }

  @override
  void update(void Function(PaymentSessionResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PaymentSessionResponse build() => _build();

  _$PaymentSessionResponse _build() {
    final _$result =
        _$v ??
        _$PaymentSessionResponse._(
          clientSecret: BuiltValueNullFieldError.checkNotNull(
            clientSecret,
            r'PaymentSessionResponse',
            'clientSecret',
          ),
          provider: BuiltValueNullFieldError.checkNotNull(
            provider,
            r'PaymentSessionResponse',
            'provider',
          ),
          publicKey: BuiltValueNullFieldError.checkNotNull(
            publicKey,
            r'PaymentSessionResponse',
            'publicKey',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
