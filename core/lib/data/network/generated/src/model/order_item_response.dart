//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'order_item_response.g.dart';

/// One line of an order, as it was when the order was placed
///
/// Properties:
/// * [productId] - Product identifier
/// * [productName] - Product name when the order was placed
/// * [quantity] - Ordered quantity
/// * [sku] - Stock keeping unit
/// * [unitPrice] - Price of one unit when the order was placed
@BuiltValue()
abstract class OrderItemResponse
    implements Built<OrderItemResponse, OrderItemResponseBuilder> {
  /// Product identifier
  @BuiltValueField(wireName: r'productId')
  String? get productId;

  /// Product name when the order was placed
  @BuiltValueField(wireName: r'productName')
  String? get productName;

  /// Ordered quantity
  @BuiltValueField(wireName: r'quantity')
  int? get quantity;

  /// Stock keeping unit
  @BuiltValueField(wireName: r'sku')
  String? get sku;

  /// Price of one unit when the order was placed
  @BuiltValueField(wireName: r'unitPrice')
  num? get unitPrice;

  OrderItemResponse._();

  factory OrderItemResponse([void updates(OrderItemResponseBuilder b)]) =
      _$OrderItemResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(OrderItemResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<OrderItemResponse> get serializer =>
      _$OrderItemResponseSerializer();
}

class _$OrderItemResponseSerializer
    implements PrimitiveSerializer<OrderItemResponse> {
  @override
  final Iterable<Type> types = const [OrderItemResponse, _$OrderItemResponse];

  @override
  final String wireName = r'OrderItemResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    OrderItemResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.productId != null) {
      yield r'productId';
      yield serializers.serialize(
        object.productId,
        specifiedType: const FullType(String),
      );
    }
    if (object.productName != null) {
      yield r'productName';
      yield serializers.serialize(
        object.productName,
        specifiedType: const FullType(String),
      );
    }
    if (object.quantity != null) {
      yield r'quantity';
      yield serializers.serialize(
        object.quantity,
        specifiedType: const FullType(int),
      );
    }
    if (object.sku != null) {
      yield r'sku';
      yield serializers.serialize(
        object.sku,
        specifiedType: const FullType(String),
      );
    }
    if (object.unitPrice != null) {
      yield r'unitPrice';
      yield serializers.serialize(
        object.unitPrice,
        specifiedType: const FullType(num),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    OrderItemResponse object, {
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
    required OrderItemResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'productId':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.productId = valueDes;
          break;
        case r'productName':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.productName = valueDes;
          break;
        case r'quantity':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(int),
                  )
                  as int?;
          if (valueDes == null) continue;
          result.quantity = valueDes;
          break;
        case r'sku':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.sku = valueDes;
          break;
        case r'unitPrice':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(num),
                  )
                  as num?;
          if (valueDes == null) continue;
          result.unitPrice = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  OrderItemResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = OrderItemResponseBuilder();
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
