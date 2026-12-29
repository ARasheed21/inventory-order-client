//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'cart_response.g.dart';

/// Cart item returned to the client
///
/// Properties:
/// * [customerId] - Username of the owner
/// * [id] - Cart item identifier
/// * [productId] - Product identifier
/// * [quantity] - Quantity in the cart
@BuiltValue()
abstract class CartResponse
    implements Built<CartResponse, CartResponseBuilder> {
  /// Username of the owner
  @BuiltValueField(wireName: r'customerId')
  String get customerId;

  /// Cart item identifier
  @BuiltValueField(wireName: r'id')
  String get id;

  /// Product identifier
  @BuiltValueField(wireName: r'productId')
  String get productId;

  /// Quantity in the cart
  @BuiltValueField(wireName: r'quantity')
  int get quantity;

  CartResponse._();

  factory CartResponse([void updates(CartResponseBuilder b)]) = _$CartResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CartResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CartResponse> get serializer => _$CartResponseSerializer();
}

class _$CartResponseSerializer implements PrimitiveSerializer<CartResponse> {
  @override
  final Iterable<Type> types = const [CartResponse, _$CartResponse];

  @override
  final String wireName = r'CartResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CartResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'customerId';
    yield serializers.serialize(
      object.customerId,
      specifiedType: const FullType(String),
    );
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'productId';
    yield serializers.serialize(
      object.productId,
      specifiedType: const FullType(String),
    );
    yield r'quantity';
    yield serializers.serialize(
      object.quantity,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    CartResponse object, {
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
    required CartResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'customerId':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.customerId = valueDes;
          break;
        case r'id':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.id = valueDes;
          break;
        case r'productId':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.productId = valueDes;
          break;
        case r'quantity':
          final valueDes =
              serializers.deserialize(value, specifiedType: const FullType(int))
                  as int;
          result.quantity = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CartResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CartResponseBuilder();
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
