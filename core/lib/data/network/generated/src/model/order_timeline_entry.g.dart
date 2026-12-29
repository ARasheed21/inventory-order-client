// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_timeline_entry.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$OrderTimelineEntry extends OrderTimelineEntry {
  @override
  final DateTime at;
  @override
  final String status;

  factory _$OrderTimelineEntry([
    void Function(OrderTimelineEntryBuilder)? updates,
  ]) => (OrderTimelineEntryBuilder()..update(updates))._build();

  _$OrderTimelineEntry._({required this.at, required this.status}) : super._();
  @override
  OrderTimelineEntry rebuild(
    void Function(OrderTimelineEntryBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  OrderTimelineEntryBuilder toBuilder() =>
      OrderTimelineEntryBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is OrderTimelineEntry &&
        at == other.at &&
        status == other.status;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, at.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'OrderTimelineEntry')
          ..add('at', at)
          ..add('status', status))
        .toString();
  }
}

class OrderTimelineEntryBuilder
    implements Builder<OrderTimelineEntry, OrderTimelineEntryBuilder> {
  _$OrderTimelineEntry? _$v;

  DateTime? _at;
  DateTime? get at => _$this._at;
  set at(DateTime? at) => _$this._at = at;

  String? _status;
  String? get status => _$this._status;
  set status(String? status) => _$this._status = status;

  OrderTimelineEntryBuilder() {
    OrderTimelineEntry._defaults(this);
  }

  OrderTimelineEntryBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _at = $v.at;
      _status = $v.status;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(OrderTimelineEntry other) {
    _$v = other as _$OrderTimelineEntry;
  }

  @override
  void update(void Function(OrderTimelineEntryBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  OrderTimelineEntry build() => _build();

  _$OrderTimelineEntry _build() {
    final _$result =
        _$v ??
        _$OrderTimelineEntry._(
          at: BuiltValueNullFieldError.checkNotNull(
            at,
            r'OrderTimelineEntry',
            'at',
          ),
          status: BuiltValueNullFieldError.checkNotNull(
            status,
            r'OrderTimelineEntry',
            'status',
          ),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
