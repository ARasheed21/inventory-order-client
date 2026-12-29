//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:core/data/network/generated/src/model/audit_entry_response.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'audit_history_page.g.dart';

/// One page of the changes of a product
///
/// Properties:
/// * [content] - Changes on this page, newest first
/// * [page] - Current page number (0-based)
/// * [size] - Page size
/// * [total] - Total number of changes
@BuiltValue()
abstract class AuditHistoryPage
    implements Built<AuditHistoryPage, AuditHistoryPageBuilder> {
  /// Changes on this page, newest first
  @BuiltValueField(wireName: r'content')
  BuiltList<AuditEntryResponse> get content;

  /// Current page number (0-based)
  @BuiltValueField(wireName: r'page')
  int get page;

  /// Page size
  @BuiltValueField(wireName: r'size')
  int get size;

  /// Total number of changes
  @BuiltValueField(wireName: r'total')
  int get total;

  AuditHistoryPage._();

  factory AuditHistoryPage([void updates(AuditHistoryPageBuilder b)]) =
      _$AuditHistoryPage;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AuditHistoryPageBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AuditHistoryPage> get serializer =>
      _$AuditHistoryPageSerializer();
}

class _$AuditHistoryPageSerializer
    implements PrimitiveSerializer<AuditHistoryPage> {
  @override
  final Iterable<Type> types = const [AuditHistoryPage, _$AuditHistoryPage];

  @override
  final String wireName = r'AuditHistoryPage';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AuditHistoryPage object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'content';
    yield serializers.serialize(
      object.content,
      specifiedType: const FullType(BuiltList, [FullType(AuditEntryResponse)]),
    );
    yield r'page';
    yield serializers.serialize(
      object.page,
      specifiedType: const FullType(int),
    );
    yield r'size';
    yield serializers.serialize(
      object.size,
      specifiedType: const FullType(int),
    );
    yield r'total';
    yield serializers.serialize(
      object.total,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AuditHistoryPage object, {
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
    required AuditHistoryPageBuilder result,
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
                    specifiedType: const FullType(BuiltList, [
                      FullType(AuditEntryResponse),
                    ]),
                  )
                  as BuiltList<AuditEntryResponse>;
          result.content.replace(valueDes);
          break;
        case r'page':
          final valueDes =
              serializers.deserialize(value, specifiedType: const FullType(int))
                  as int;
          result.page = valueDes;
          break;
        case r'size':
          final valueDes =
              serializers.deserialize(value, specifiedType: const FullType(int))
                  as int;
          result.size = valueDes;
          break;
        case r'total':
          final valueDes =
              serializers.deserialize(value, specifiedType: const FullType(int))
                  as int;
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
  AuditHistoryPage deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AuditHistoryPageBuilder();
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
