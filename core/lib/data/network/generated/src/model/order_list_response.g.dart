// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_list_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$OrderListResponse extends OrderListResponse {
  @override
  final BuiltList<OrderResponse> content;
  @override
  final int page;
  @override
  final int size;
  @override
  final int total;

  factory _$OrderListResponse([
    void Function(OrderListResponseBuilder)? updates,
  ]) => (OrderListResponseBuilder()..update(updates))._build();

  _$OrderListResponse._({
    required this.content,
    required this.page,
    required this.size,
    required this.total,
  }) : super._();
  @override
  OrderListResponse rebuild(void Function(OrderListResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  OrderListResponseBuilder toBuilder() =>
      OrderListResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is OrderListResponse &&
        content == other.content &&
        page == other.page &&
        size == other.size &&
        total == other.total;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, content.hashCode);
    _$hash = $jc(_$hash, page.hashCode);
    _$hash = $jc(_$hash, size.hashCode);
    _$hash = $jc(_$hash, total.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'OrderListResponse')
          ..add('content', content)
          ..add('page', page)
          ..add('size', size)
          ..add('total', total))
        .toString();
  }
}

class OrderListResponseBuilder
    implements Builder<OrderListResponse, OrderListResponseBuilder> {
  _$OrderListResponse? _$v;

  ListBuilder<OrderResponse>? _content;
  ListBuilder<OrderResponse> get content =>
      _$this._content ??= ListBuilder<OrderResponse>();
  set content(ListBuilder<OrderResponse>? content) => _$this._content = content;

  int? _page;
  int? get page => _$this._page;
  set page(int? page) => _$this._page = page;

  int? _size;
  int? get size => _$this._size;
  set size(int? size) => _$this._size = size;

  int? _total;
  int? get total => _$this._total;
  set total(int? total) => _$this._total = total;

  OrderListResponseBuilder() {
    OrderListResponse._defaults(this);
  }

  OrderListResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _content = $v.content.toBuilder();
      _page = $v.page;
      _size = $v.size;
      _total = $v.total;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(OrderListResponse other) {
    _$v = other as _$OrderListResponse;
  }

  @override
  void update(void Function(OrderListResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  OrderListResponse build() => _build();

  _$OrderListResponse _build() {
    _$OrderListResponse _$result;
    try {
      _$result =
          _$v ??
          _$OrderListResponse._(
            content: content.build(),
            page: BuiltValueNullFieldError.checkNotNull(
              page,
              r'OrderListResponse',
              'page',
            ),
            size: BuiltValueNullFieldError.checkNotNull(
              size,
              r'OrderListResponse',
              'size',
            ),
            total: BuiltValueNullFieldError.checkNotNull(
              total,
              r'OrderListResponse',
              'total',
            ),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'content';
        content.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'OrderListResponse',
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
