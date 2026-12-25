// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audit_entry_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AuditEntryResponse extends AuditEntryResponse {
  @override
  final String? author;
  @override
  final int? revision;
  @override
  final String? revisionType;
  @override
  final BuiltMap<String, JsonObject?>? snapshot;
  @override
  final int? timestamp;

  factory _$AuditEntryResponse([
    void Function(AuditEntryResponseBuilder)? updates,
  ]) => (AuditEntryResponseBuilder()..update(updates))._build();

  _$AuditEntryResponse._({
    this.author,
    this.revision,
    this.revisionType,
    this.snapshot,
    this.timestamp,
  }) : super._();
  @override
  AuditEntryResponse rebuild(
    void Function(AuditEntryResponseBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  AuditEntryResponseBuilder toBuilder() =>
      AuditEntryResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AuditEntryResponse &&
        author == other.author &&
        revision == other.revision &&
        revisionType == other.revisionType &&
        snapshot == other.snapshot &&
        timestamp == other.timestamp;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, author.hashCode);
    _$hash = $jc(_$hash, revision.hashCode);
    _$hash = $jc(_$hash, revisionType.hashCode);
    _$hash = $jc(_$hash, snapshot.hashCode);
    _$hash = $jc(_$hash, timestamp.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AuditEntryResponse')
          ..add('author', author)
          ..add('revision', revision)
          ..add('revisionType', revisionType)
          ..add('snapshot', snapshot)
          ..add('timestamp', timestamp))
        .toString();
  }
}

class AuditEntryResponseBuilder
    implements Builder<AuditEntryResponse, AuditEntryResponseBuilder> {
  _$AuditEntryResponse? _$v;

  String? _author;
  String? get author => _$this._author;
  set author(String? author) => _$this._author = author;

  int? _revision;
  int? get revision => _$this._revision;
  set revision(int? revision) => _$this._revision = revision;

  String? _revisionType;
  String? get revisionType => _$this._revisionType;
  set revisionType(String? revisionType) => _$this._revisionType = revisionType;

  MapBuilder<String, JsonObject?>? _snapshot;
  MapBuilder<String, JsonObject?> get snapshot =>
      _$this._snapshot ??= MapBuilder<String, JsonObject?>();
  set snapshot(MapBuilder<String, JsonObject?>? snapshot) =>
      _$this._snapshot = snapshot;

  int? _timestamp;
  int? get timestamp => _$this._timestamp;
  set timestamp(int? timestamp) => _$this._timestamp = timestamp;

  AuditEntryResponseBuilder() {
    AuditEntryResponse._defaults(this);
  }

  AuditEntryResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _author = $v.author;
      _revision = $v.revision;
      _revisionType = $v.revisionType;
      _snapshot = $v.snapshot?.toBuilder();
      _timestamp = $v.timestamp;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AuditEntryResponse other) {
    _$v = other as _$AuditEntryResponse;
  }

  @override
  void update(void Function(AuditEntryResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AuditEntryResponse build() => _build();

  _$AuditEntryResponse _build() {
    _$AuditEntryResponse _$result;
    try {
      _$result =
          _$v ??
          _$AuditEntryResponse._(
            author: author,
            revision: revision,
            revisionType: revisionType,
            snapshot: _snapshot?.build(),
            timestamp: timestamp,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'snapshot';
        _snapshot?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'AuditEntryResponse',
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
