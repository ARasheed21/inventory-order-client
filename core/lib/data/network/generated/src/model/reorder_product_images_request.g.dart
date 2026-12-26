// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reorder_product_images_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ReorderProductImagesRequest extends ReorderProductImagesRequest {
  @override
  final BuiltList<String> imageIds;

  factory _$ReorderProductImagesRequest([
    void Function(ReorderProductImagesRequestBuilder)? updates,
  ]) => (ReorderProductImagesRequestBuilder()..update(updates))._build();

  _$ReorderProductImagesRequest._({required this.imageIds}) : super._();
  @override
  ReorderProductImagesRequest rebuild(
    void Function(ReorderProductImagesRequestBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  ReorderProductImagesRequestBuilder toBuilder() =>
      ReorderProductImagesRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ReorderProductImagesRequest && imageIds == other.imageIds;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, imageIds.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(
      r'ReorderProductImagesRequest',
    )..add('imageIds', imageIds)).toString();
  }
}

class ReorderProductImagesRequestBuilder
    implements
        Builder<
          ReorderProductImagesRequest,
          ReorderProductImagesRequestBuilder
        > {
  _$ReorderProductImagesRequest? _$v;

  ListBuilder<String>? _imageIds;
  ListBuilder<String> get imageIds =>
      _$this._imageIds ??= ListBuilder<String>();
  set imageIds(ListBuilder<String>? imageIds) => _$this._imageIds = imageIds;

  ReorderProductImagesRequestBuilder() {
    ReorderProductImagesRequest._defaults(this);
  }

  ReorderProductImagesRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _imageIds = $v.imageIds.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ReorderProductImagesRequest other) {
    _$v = other as _$ReorderProductImagesRequest;
  }

  @override
  void update(void Function(ReorderProductImagesRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ReorderProductImagesRequest build() => _build();

  _$ReorderProductImagesRequest _build() {
    _$ReorderProductImagesRequest _$result;
    try {
      _$result =
          _$v ?? _$ReorderProductImagesRequest._(imageIds: imageIds.build());
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'imageIds';
        imageIds.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'ReorderProductImagesRequest',
          _$failedField,
          e.toString(),
        );
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
