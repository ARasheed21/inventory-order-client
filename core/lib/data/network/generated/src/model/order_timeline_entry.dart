//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'order_timeline_entry.g.dart';

/// One step in the life of an order
///
/// Properties:
/// * [at] - When it got that status
/// * [status] - Status the order got
@BuiltValue()
abstract class OrderTimelineEntry
    implements Built<OrderTimelineEntry, OrderTimelineEntryBuilder> {
  /// When it got that status
  @BuiltValueField(wireName: r'at')
  DateTime? get at;

  /// Status the order got
  @BuiltValueField(wireName: r'status')
  String? get status;

  OrderTimelineEntry._();

  factory OrderTimelineEntry([void updates(OrderTimelineEntryBuilder b)]) =
      _$OrderTimelineEntry;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(OrderTimelineEntryBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<OrderTimelineEntry> get serializer =>
      _$OrderTimelineEntrySerializer();
}

class _$OrderTimelineEntrySerializer
    implements PrimitiveSerializer<OrderTimelineEntry> {
  @override
  final Iterable<Type> types = const [OrderTimelineEntry, _$OrderTimelineEntry];

  @override
  final String wireName = r'OrderTimelineEntry';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    OrderTimelineEntry object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.at != null) {
      yield r'at';
      yield serializers.serialize(
        object.at,
        specifiedType: const FullType(DateTime),
      );
    }
    if (object.status != null) {
      yield r'status';
      yield serializers.serialize(
        object.status,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    OrderTimelineEntry object, {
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
    required OrderTimelineEntryBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'at':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(DateTime),
                  )
                  as DateTime?;
          if (valueDes == null) continue;
          result.at = valueDes;
          break;
        case r'status':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.status = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  OrderTimelineEntry deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = OrderTimelineEntryBuilder();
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
