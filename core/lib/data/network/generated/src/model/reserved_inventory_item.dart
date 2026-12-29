//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'reserved_inventory_item.g.dart';

/// Stock of a product and how much of it unpaid orders hold
///
/// Properties:
/// * [name] - Product name
/// * [productId] - Product identifier
/// * [quantityAvailable] - Units a customer can still order
/// * [quantityInStock] - Units on the shelf, including reserved ones
/// * [quantityReserved] - Units reserved by unpaid orders
@BuiltValue()
abstract class ReservedInventoryItem
    implements Built<ReservedInventoryItem, ReservedInventoryItemBuilder> {
  /// Product name
  @BuiltValueField(wireName: r'name')
  String get name;

  /// Product identifier
  @BuiltValueField(wireName: r'productId')
  String get productId;

  /// Units a customer can still order
  @BuiltValueField(wireName: r'quantityAvailable')
  int get quantityAvailable;

  /// Units on the shelf, including reserved ones
  @BuiltValueField(wireName: r'quantityInStock')
  int get quantityInStock;

  /// Units reserved by unpaid orders
  @BuiltValueField(wireName: r'quantityReserved')
  int get quantityReserved;

  ReservedInventoryItem._();

  factory ReservedInventoryItem([
    void updates(ReservedInventoryItemBuilder b),
  ]) = _$ReservedInventoryItem;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ReservedInventoryItemBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ReservedInventoryItem> get serializer =>
      _$ReservedInventoryItemSerializer();
}

class _$ReservedInventoryItemSerializer
    implements PrimitiveSerializer<ReservedInventoryItem> {
  @override
  final Iterable<Type> types = const [
    ReservedInventoryItem,
    _$ReservedInventoryItem,
  ];

  @override
  final String wireName = r'ReservedInventoryItem';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ReservedInventoryItem object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'productId';
    yield serializers.serialize(
      object.productId,
      specifiedType: const FullType(String),
    );
    yield r'quantityAvailable';
    yield serializers.serialize(
      object.quantityAvailable,
      specifiedType: const FullType(int),
    );
    yield r'quantityInStock';
    yield serializers.serialize(
      object.quantityInStock,
      specifiedType: const FullType(int),
    );
    yield r'quantityReserved';
    yield serializers.serialize(
      object.quantityReserved,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ReservedInventoryItem object, {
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
    required ReservedInventoryItemBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'name':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.name = valueDes;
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
        case r'quantityAvailable':
          final valueDes =
              serializers.deserialize(value, specifiedType: const FullType(int))
                  as int;
          result.quantityAvailable = valueDes;
          break;
        case r'quantityInStock':
          final valueDes =
              serializers.deserialize(value, specifiedType: const FullType(int))
                  as int;
          result.quantityInStock = valueDes;
          break;
        case r'quantityReserved':
          final valueDes =
              serializers.deserialize(value, specifiedType: const FullType(int))
                  as int;
          result.quantityReserved = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ReservedInventoryItem deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ReservedInventoryItemBuilder();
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
