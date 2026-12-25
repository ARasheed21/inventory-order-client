//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:core/data/network/generated/src/model/shipping_address.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'checkout_request.g.dart';

/// Payload used to order everything in the cart
///
/// Properties:
/// * [shippingAddress] - Where to deliver the order
@BuiltValue()
abstract class CheckoutRequest
    implements Built<CheckoutRequest, CheckoutRequestBuilder> {
  /// Where to deliver the order
  @BuiltValueField(wireName: r'shippingAddress')
  ShippingAddress get shippingAddress;

  CheckoutRequest._();

  factory CheckoutRequest([void updates(CheckoutRequestBuilder b)]) =
      _$CheckoutRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CheckoutRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CheckoutRequest> get serializer =>
      _$CheckoutRequestSerializer();
}

class _$CheckoutRequestSerializer
    implements PrimitiveSerializer<CheckoutRequest> {
  @override
  final Iterable<Type> types = const [CheckoutRequest, _$CheckoutRequest];

  @override
  final String wireName = r'CheckoutRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CheckoutRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'shippingAddress';
    yield serializers.serialize(
      object.shippingAddress,
      specifiedType: const FullType(ShippingAddress),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    CheckoutRequest object, {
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
    required CheckoutRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'shippingAddress':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(ShippingAddress),
                  )
                  as ShippingAddress;
          result.shippingAddress.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CheckoutRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CheckoutRequestBuilder();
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
