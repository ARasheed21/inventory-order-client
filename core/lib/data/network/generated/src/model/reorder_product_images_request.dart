//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'reorder_product_images_request.g.dart';

/// The new display order of a product's photos
///
/// Properties:
/// * [imageIds] - Every current photo of the product, once each, in the new order. The first one becomes the cover
@BuiltValue()
abstract class ReorderProductImagesRequest
    implements
        Built<ReorderProductImagesRequest, ReorderProductImagesRequestBuilder> {
  /// Every current photo of the product, once each, in the new order. The first one becomes the cover
  @BuiltValueField(wireName: r'imageIds')
  BuiltList<String> get imageIds;

  ReorderProductImagesRequest._();

  factory ReorderProductImagesRequest([
    void updates(ReorderProductImagesRequestBuilder b),
  ]) = _$ReorderProductImagesRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ReorderProductImagesRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ReorderProductImagesRequest> get serializer =>
      _$ReorderProductImagesRequestSerializer();
}

class _$ReorderProductImagesRequestSerializer
    implements PrimitiveSerializer<ReorderProductImagesRequest> {
  @override
  final Iterable<Type> types = const [
    ReorderProductImagesRequest,
    _$ReorderProductImagesRequest,
  ];

  @override
  final String wireName = r'ReorderProductImagesRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ReorderProductImagesRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'imageIds';
    yield serializers.serialize(
      object.imageIds,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ReorderProductImagesRequest object, {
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
    required ReorderProductImagesRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'imageIds':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(BuiltList, [
                      FullType(String),
                    ]),
                  )
                  as BuiltList<String>;
          result.imageIds.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ReorderProductImagesRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ReorderProductImagesRequestBuilder();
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
