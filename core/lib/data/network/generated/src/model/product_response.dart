//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:core/data/network/generated/src/model/product_image_response.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'product_response.g.dart';

/// Product payload returned by the REST API
///
/// Properties:
/// * [category] - Product category
/// * [currency] - Currency code
/// * [description] - Product description
/// * [id] - Product identifier
/// * [images] - Photos in display order, at most 5. The first one is the cover. Empty for a product without photos
/// * [name] - Product name
/// * [price] - Unit price
/// * [quantityAvailable] - Units a customer can still order: on the shelf minus reserved
/// * [quantityInStock] - Units on the shelf, including those reserved by unpaid orders
/// * [version] - Changes with every update. Send it back when updating the product to detect a stale form
@BuiltValue()
abstract class ProductResponse
    implements Built<ProductResponse, ProductResponseBuilder> {
  /// Product category
  @BuiltValueField(wireName: r'category')
  String? get category;

  /// Currency code
  @BuiltValueField(wireName: r'currency')
  String? get currency;

  /// Product description
  @BuiltValueField(wireName: r'description')
  String? get description;

  /// Product identifier
  @BuiltValueField(wireName: r'id')
  String? get id;

  /// Photos in display order, at most 5. The first one is the cover. Empty for a product without photos
  @BuiltValueField(wireName: r'images')
  BuiltList<ProductImageResponse>? get images;

  /// Product name
  @BuiltValueField(wireName: r'name')
  String? get name;

  /// Unit price
  @BuiltValueField(wireName: r'price')
  String? get price;

  /// Units a customer can still order: on the shelf minus reserved
  @BuiltValueField(wireName: r'quantityAvailable')
  int? get quantityAvailable;

  /// Units on the shelf, including those reserved by unpaid orders
  @BuiltValueField(wireName: r'quantityInStock')
  int? get quantityInStock;

  /// Changes with every update. Send it back when updating the product to detect a stale form
  @BuiltValueField(wireName: r'version')
  int? get version;

  ProductResponse._();

  factory ProductResponse([void updates(ProductResponseBuilder b)]) =
      _$ProductResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ProductResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ProductResponse> get serializer =>
      _$ProductResponseSerializer();
}

class _$ProductResponseSerializer
    implements PrimitiveSerializer<ProductResponse> {
  @override
  final Iterable<Type> types = const [ProductResponse, _$ProductResponse];

  @override
  final String wireName = r'ProductResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ProductResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.category != null) {
      yield r'category';
      yield serializers.serialize(
        object.category,
        specifiedType: const FullType(String),
      );
    }
    if (object.currency != null) {
      yield r'currency';
      yield serializers.serialize(
        object.currency,
        specifiedType: const FullType(String),
      );
    }
    if (object.description != null) {
      yield r'description';
      yield serializers.serialize(
        object.description,
        specifiedType: const FullType(String),
      );
    }
    if (object.id != null) {
      yield r'id';
      yield serializers.serialize(
        object.id,
        specifiedType: const FullType(String),
      );
    }
    if (object.images != null) {
      yield r'images';
      yield serializers.serialize(
        object.images,
        specifiedType: const FullType(BuiltList, [
          FullType(ProductImageResponse),
        ]),
      );
    }
    if (object.name != null) {
      yield r'name';
      yield serializers.serialize(
        object.name,
        specifiedType: const FullType(String),
      );
    }
    if (object.price != null) {
      yield r'price';
      yield serializers.serialize(
        object.price,
        specifiedType: const FullType(String),
      );
    }
    if (object.quantityAvailable != null) {
      yield r'quantityAvailable';
      yield serializers.serialize(
        object.quantityAvailable,
        specifiedType: const FullType(int),
      );
    }
    if (object.quantityInStock != null) {
      yield r'quantityInStock';
      yield serializers.serialize(
        object.quantityInStock,
        specifiedType: const FullType(int),
      );
    }
    if (object.version != null) {
      yield r'version';
      yield serializers.serialize(
        object.version,
        specifiedType: const FullType(int),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ProductResponse object, {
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
    required ProductResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'category':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.category = valueDes;
          break;
        case r'currency':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.currency = valueDes;
          break;
        case r'description':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.description = valueDes;
          break;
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
        case r'images':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(BuiltList, [
                      FullType(ProductImageResponse),
                    ]),
                  )
                  as BuiltList<ProductImageResponse>?;
          if (valueDes == null) continue;
          result.images.replace(valueDes);
          break;
        case r'name':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.name = valueDes;
          break;
        case r'price':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.price = valueDes;
          break;
        case r'quantityAvailable':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(int),
                  )
                  as int?;
          if (valueDes == null) continue;
          result.quantityAvailable = valueDes;
          break;
        case r'quantityInStock':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(int),
                  )
                  as int?;
          if (valueDes == null) continue;
          result.quantityInStock = valueDes;
          break;
        case r'version':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(int),
                  )
                  as int?;
          if (valueDes == null) continue;
          result.version = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ProductResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ProductResponseBuilder();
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
