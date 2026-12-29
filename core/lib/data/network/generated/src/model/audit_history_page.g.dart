// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audit_history_page.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AuditHistoryPage extends AuditHistoryPage {
  @override
  final BuiltList<AuditEntryResponse> content;
  @override
  final int page;
  @override
  final int size;
  @override
  final int total;

  factory _$AuditHistoryPage([
    void Function(AuditHistoryPageBuilder)? updates,
  ]) => (AuditHistoryPageBuilder()..update(updates))._build();

  _$AuditHistoryPage._({
    required this.content,
    required this.page,
    required this.size,
    required this.total,
  }) : super._();
  @override
  AuditHistoryPage rebuild(void Function(AuditHistoryPageBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AuditHistoryPageBuilder toBuilder() =>
      AuditHistoryPageBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AuditHistoryPage &&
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
    return (newBuiltValueToStringHelper(r'AuditHistoryPage')
          ..add('content', content)
          ..add('page', page)
          ..add('size', size)
          ..add('total', total))
        .toString();
  }
}

class AuditHistoryPageBuilder
    implements Builder<AuditHistoryPage, AuditHistoryPageBuilder> {
  _$AuditHistoryPage? _$v;

  ListBuilder<AuditEntryResponse>? _content;
  ListBuilder<AuditEntryResponse> get content =>
      _$this._content ??= ListBuilder<AuditEntryResponse>();
  set content(ListBuilder<AuditEntryResponse>? content) =>
      _$this._content = content;

  int? _page;
  int? get page => _$this._page;
  set page(int? page) => _$this._page = page;

  int? _size;
  int? get size => _$this._size;
  set size(int? size) => _$this._size = size;

  int? _total;
  int? get total => _$this._total;
  set total(int? total) => _$this._total = total;

  AuditHistoryPageBuilder() {
    AuditHistoryPage._defaults(this);
  }

  AuditHistoryPageBuilder get _$this {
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
  void replace(AuditHistoryPage other) {
    _$v = other as _$AuditHistoryPage;
  }

  @override
  void update(void Function(AuditHistoryPageBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AuditHistoryPage build() => _build();

  _$AuditHistoryPage _build() {
    _$AuditHistoryPage _$result;
    try {
      _$result =
          _$v ??
          _$AuditHistoryPage._(
            content: content.build(),
            page: BuiltValueNullFieldError.checkNotNull(
              page,
              r'AuditHistoryPage',
              'page',
            ),
            size: BuiltValueNullFieldError.checkNotNull(
              size,
              r'AuditHistoryPage',
              'size',
            ),
            total: BuiltValueNullFieldError.checkNotNull(
              total,
              r'AuditHistoryPage',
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
          r'AuditHistoryPage',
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
