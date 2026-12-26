//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'product_image_response.g.dart';

/// A product photo in two sizes, both JPEG. An address that starts with a slash continues the API address (http://localhost:8080/api). Others are complete https addresses
///
/// Properties:
/// * [id] - Photo identifier
/// * [largeUrl] - At most 1,200 pixels on the longer side, for the product page. Needs no login. The file behind an address never changes
/// * [smallUrl] - At most 480 pixels on the longer side, for lists. Needs no login. The file behind an address never changes
@BuiltValue()
abstract class ProductImageResponse
    implements Built<ProductImageResponse, ProductImageResponseBuilder> {
  /// Photo identifier
  @BuiltValueField(wireName: r'id')
  String? get id;

  /// At most 1,200 pixels on the longer side, for the product page. Needs no login. The file behind an address never changes
  @BuiltValueField(wireName: r'largeUrl')
  String? get largeUrl;

  /// At most 480 pixels on the longer side, for lists. Needs no login. The file behind an address never changes
  @BuiltValueField(wireName: r'smallUrl')
  String? get smallUrl;

  ProductImageResponse._();

  factory ProductImageResponse([void updates(ProductImageResponseBuilder b)]) =
      _$ProductImageResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ProductImageResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ProductImageResponse> get serializer =>
      _$ProductImageResponseSerializer();
}

class _$ProductImageResponseSerializer
    implements PrimitiveSerializer<ProductImageResponse> {
  @override
  final Iterable<Type> types = const [
    ProductImageResponse,
    _$ProductImageResponse,
  ];

  @override
  final String wireName = r'ProductImageResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ProductImageResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.id != null) {
      yield r'id';
      yield serializers.serialize(
        object.id,
        specifiedType: const FullType(String),
      );
    }
    if (object.largeUrl != null) {
      yield r'largeUrl';
      yield serializers.serialize(
        object.largeUrl,
        specifiedType: const FullType(String),
      );
    }
    if (object.smallUrl != null) {
      yield r'smallUrl';
      yield serializers.serialize(
        object.smallUrl,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ProductImageResponse object, {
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
    required ProductImageResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'id':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.id = valueDes;
          break;
        case r'largeUrl':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.largeUrl = valueDes;
          break;
        case r'smallUrl':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.smallUrl = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ProductImageResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ProductImageResponseBuilder();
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
