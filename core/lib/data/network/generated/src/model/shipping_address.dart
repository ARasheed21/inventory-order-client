//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'shipping_address.g.dart';

/// Where an order is delivered
///
/// Properties:
/// * [city] - City
/// * [country] - Two-letter country code (ISO 3166-1 alpha-2)
/// * [phone] - Phone number of the recipient. Paying through Paymob needs it. Older orders have none
/// * [postalCode] - Postal code
/// * [recipientName] - Full name of the person who receives the order. Paying through Paymob needs it. Older orders have none
/// * [state] - State, province or governorate
/// * [street] - Street and house number
@BuiltValue()
abstract class ShippingAddress
    implements Built<ShippingAddress, ShippingAddressBuilder> {
  /// City
  @BuiltValueField(wireName: r'city')
  String get city;

  /// Two-letter country code (ISO 3166-1 alpha-2)
  @BuiltValueField(wireName: r'country')
  String get country;

  /// Phone number of the recipient. Paying through Paymob needs it. Older orders have none
  @BuiltValueField(wireName: r'phone')
  String? get phone;

  /// Postal code
  @BuiltValueField(wireName: r'postalCode')
  String? get postalCode;

  /// Full name of the person who receives the order. Paying through Paymob needs it. Older orders have none
  @BuiltValueField(wireName: r'recipientName')
  String? get recipientName;

  /// State, province or governorate
  @BuiltValueField(wireName: r'state')
  String? get state;

  /// Street and house number
  @BuiltValueField(wireName: r'street')
  String get street;

  ShippingAddress._();

  factory ShippingAddress([void updates(ShippingAddressBuilder b)]) =
      _$ShippingAddress;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ShippingAddressBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ShippingAddress> get serializer =>
      _$ShippingAddressSerializer();
}

class _$ShippingAddressSerializer
    implements PrimitiveSerializer<ShippingAddress> {
  @override
  final Iterable<Type> types = const [ShippingAddress, _$ShippingAddress];

  @override
  final String wireName = r'ShippingAddress';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ShippingAddress object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'city';
    yield serializers.serialize(
      object.city,
      specifiedType: const FullType(String),
    );
    yield r'country';
    yield serializers.serialize(
      object.country,
      specifiedType: const FullType(String),
    );
    if (object.phone != null) {
      yield r'phone';
      yield serializers.serialize(
        object.phone,
        specifiedType: const FullType(String),
      );
    }
    if (object.postalCode != null) {
      yield r'postalCode';
      yield serializers.serialize(
        object.postalCode,
        specifiedType: const FullType(String),
      );
    }
    if (object.recipientName != null) {
      yield r'recipientName';
      yield serializers.serialize(
        object.recipientName,
        specifiedType: const FullType(String),
      );
    }
    if (object.state != null) {
      yield r'state';
      yield serializers.serialize(
        object.state,
        specifiedType: const FullType(String),
      );
    }
    yield r'street';
    yield serializers.serialize(
      object.street,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ShippingAddress object, {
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
    required ShippingAddressBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'city':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.city = valueDes;
          break;
        case r'country':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.country = valueDes;
          break;
        case r'phone':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.phone = valueDes;
          break;
        case r'postalCode':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.postalCode = valueDes;
          break;
        case r'recipientName':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.recipientName = valueDes;
          break;
        case r'state':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType.nullable(String),
                  )
                  as String?;
          if (valueDes == null) continue;
          result.state = valueDes;
          break;
        case r'street':
          final valueDes =
              serializers.deserialize(
                    value,
                    specifiedType: const FullType(String),
                  )
                  as String;
          result.street = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ShippingAddress deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ShippingAddressBuilder();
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
