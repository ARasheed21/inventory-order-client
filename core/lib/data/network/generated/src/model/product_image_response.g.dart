// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_image_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ProductImageResponse extends ProductImageResponse {
  @override
  final String id;
  @override
  final String largeUrl;
  @override
  final String smallUrl;

  factory _$ProductImageResponse([
    void Function(ProductImageResponseBuilder)? updates,
  ]) => (ProductImageResponseBuilder()..update(updates))._build();

  _$ProductImageResponse._({
    required this.id,
    required this.largeUrl,
    required this.smallUrl,
  }) : super._();
  @override
  ProductImageResponse rebuild(
    void Function(ProductImageResponseBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  ProductImageResponseBuilder toBuilder() =>
      ProductImageResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ProductImageResponse &&
        id == other.id &&
        largeUrl == other.largeUrl &&
        smallUrl == other.smallUrl;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, largeUrl.hashCode);
    _$hash = $jc(_$hash, smallUrl.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ProductImageResponse')
          ..add('id', id)
          ..add('largeUrl', largeUrl)
          ..add('smallUrl', smallUrl))
        .toString();
  }
}

class ProductImageResponseBuilder
    implements Builder<ProductImageResponse, ProductImageResponseBuilder> {
  _$ProductImageResponse? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _largeUrl;
  String? get largeUrl => _$this._largeUrl;
  set largeUrl(String? largeUrl) => _$this._largeUrl = largeUrl;

  String? _smallUrl;
  String? get smallUrl => _$this._smallUrl;
  set smallUrl(String? smallUrl) => _$this._smallUrl = smallUrl;

  ProductImageResponseBuilder() {
    ProductImageResponse._defaults(this);
  }

  ProductImageResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _largeUrl = $v.largeUrl;
      _smallUrl = $v.smallUrl;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ProductImageResponse other) {
    _$v = other as _$ProductImageResponse;
  }

  @override
  void update(void Function(ProductImageResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ProductImageResponse build() => _build();

  _$ProductImageResponse _build() {
    final _$result =
        _$v ??
        _$ProductImageResponse._(
          id: BuiltValueNullFieldError.checkNotNull(
            id,
            r'ProductImageResponse',
            'id',
          ),
          largeUrl: BuiltValueNullFieldError.checkNotNull(
            largeUrl,
            r'ProductImageResponse',
            'largeUrl',
          ),
          smallUrl: BuiltValueNullFieldError.checkNotNull(
            smallUrl,
            r'ProductImageResponse',
            'smallUrl',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
