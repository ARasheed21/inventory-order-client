//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'payment_session_response.g.dart';

/// What the app needs to open the checkout screen of the payment service
///
/// Properties:
/// * [clientSecret] - Opens the checkout for this payment, once. Start another session to try again
/// * [provider] - PAYMOB: open its checkout with the two keys. SIMULATED (development only): there is no checkout, pay with POST /orders/{id}/payment
/// * [publicKey] - Public key of the shop at the payment service
@BuiltValue()
abstract class PaymentSessionResponse
    implements Built<PaymentSessionResponse, PaymentSessionResponseBuilder> {
  /// Opens the checkout for this payment, once. Start another session to try again
  @BuiltValueField(wireName: r'clientSecret')
  String get clientSecret;

  /// PAYMOB: open its checkout with the two keys. SIMULATED (development only): there is no checkout, pay with POST /orders/{id}/payment
  @BuiltValueField(wireName: r'provider')
  PaymentSessionResponseProviderEnum get provider;
  // enum providerEnum {  PAYMOB,  SIMULATED,  };

  /// Public key of the shop at the payment service
  @BuiltValueField(wireName: r'publicKey')
  String get publicKey;

  PaymentSessionResponse._();

  factory PaymentSessionResponse([
    void updates(PaymentSessionResponseBuilder b),
  ]) = _$PaymentSessionResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PaymentSessionResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PaymentSessionResponse> get serializer =>
      _$PaymentSessionResponseSerializer();
}

class _$PaymentSessionResponseSerializer
    implements PrimitiveSerializer<PaymentSessionResponse> {
  @override
  final Iterable<Type> types = const [
    PaymentSessionResponse,
    _$PaymentSessionResponse,
  ];

  @override
  final String wireName = r'PaymentSessionResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PaymentSessionResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'clientSecret';
    yield serializers.serialize(
      object.clientSecret,
      specifiedType: const FullType(String),
    );
    yield r'provider';
    yield serializers.serialize(
      object.provider,
      specifiedType: const FullType(PaymentSessionResponseProviderEnum),
    );
    yield r'publicKey';
    yield serializers.serialize(
      object.publicKey,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    PaymentSessionResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(
      serializers,
      object,
      specifiedType: specifiedType,
    ).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PaymentSessionResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'clientSecret':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.clientSecret = valueDes;
          break;
        case r'provider':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(
                      PaymentSessionResponseProviderEnum,
                    ),
                  )
                  as PaymentSessionResponseProviderEnum;
          result.provider = valueDes;
          break;
        case r'publicKey':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.publicKey = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PaymentSessionResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PaymentSessionResponseBuilder();
    final serializedList = (serialized as Iterable<Object?>).toList();
    final unhandled = <Object?>[];
    _deserializeProperties(
      serializers,
      serialized,
      specifiedType: specifiedType,
      serializedList: serializedList,
      unhandled: unhandled,
      result: result,
    );
    return result.build();
  }
}

/// PAYMOB: open its checkout with the two keys. SIMULATED (development only): there is no checkout, pay with POST /orders/{id}/payment
class PaymentSessionResponseProviderEnum extends EnumClass {
  @BuiltValueEnumConst(wireName: r'PAYMOB')
  static const PaymentSessionResponseProviderEnum PAYMOB =
      _$paymentSessionResponseProviderEnum_PAYMOB;
  @BuiltValueEnumConst(wireName: r'SIMULATED')
  static const PaymentSessionResponseProviderEnum SIMULATED =
      _$paymentSessionResponseProviderEnum_SIMULATED;

  static Serializer<PaymentSessionResponseProviderEnum> get serializer =>
      _$paymentSessionResponseProviderEnumSerializer;

  const PaymentSessionResponseProviderEnum._(String name) : super(name);

  static BuiltSet<PaymentSessionResponseProviderEnum> get values =>
      _$paymentSessionResponseProviderEnumValues;
  static PaymentSessionResponseProviderEnum valueOf(String name) =>
      _$paymentSessionResponseProviderEnumValueOf(name);
}
