//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:core/data/network/generated/src/model/order_response.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'order_list_response.g.dart';

/// One page of orders
///
/// Properties:
/// * [content] - Orders on this page
/// * [page] - Current page number (0-based)
/// * [size] - Page size
/// * [total] - Total number of matching orders
@BuiltValue()
abstract class OrderListResponse
    implements Built<OrderListResponse, OrderListResponseBuilder> {
  /// Orders on this page
  @BuiltValueField(wireName: r'content')
  BuiltList<OrderResponse>? get content;

  /// Current page number (0-based)
  @BuiltValueField(wireName: r'page')
  int? get page;

  /// Page size
  @BuiltValueField(wireName: r'size')
  int? get size;

  /// Total number of matching orders
  @BuiltValueField(wireName: r'total')
  int? get total;

  OrderListResponse._();

  factory OrderListResponse([void updates(OrderListResponseBuilder b)]) =
      _$OrderListResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(OrderListResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<OrderListResponse> get serializer =>
      _$OrderListResponseSerializer();
}

class _$OrderListResponseSerializer
    implements PrimitiveSerializer<OrderListResponse> {
  @override
  final Iterable<Type> types = const [OrderListResponse, _$OrderListResponse];

  @override
  final String wireName = r'OrderListResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    OrderListResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.content != null) {
      yield r'content';
      yield serializers.serialize(
        object.content,
        specifiedType: const FullType(BuiltList, [FullType(OrderResponse)]),
      );
    }
    if (object.page != null) {
      yield r'page';
      yield serializers.serialize(
        object.page,
        specifiedType: const FullType(int),
      );
    }
    if (object.size != null) {
      yield r'size';
      yield serializers.serialize(
        object.size,
        specifiedType: const FullType(int),
      );
    }
    if (object.total != null) {
      yield r'total';
      yield serializers.serialize(
        object.total,
        specifiedType: const FullType(int),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    OrderListResponse object, {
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
    required OrderListResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'content':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(BuiltList, [
                      FullType(OrderResponse),
                    ]),
                  )
                  as BuiltList<OrderResponse>?;
          if (valueDes == null) continue;
          result.content.replace(valueDes);
          break;
        case r'page':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(int),
                  )
                  as int?;
          if (valueDes == null) continue;
          result.page = valueDes;
          break;
        case r'size':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(int),
                  )
                  as int?;
          if (valueDes == null) continue;
          result.size = valueDes;
          break;
        case r'total':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(int),
                  )
                  as int?;
          if (valueDes == null) continue;
          result.total = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  OrderListResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = OrderListResponseBuilder();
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
