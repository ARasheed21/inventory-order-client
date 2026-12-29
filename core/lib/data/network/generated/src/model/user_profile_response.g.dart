// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_profile_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$UserProfileResponse extends UserProfileResponse {
  @override
  final String email;
  @override
  final BuiltList<String> roles;
  @override
  final String userId;
  @override
  final String username;

  factory _$UserProfileResponse([
    void Function(UserProfileResponseBuilder)? updates,
  ]) => (UserProfileResponseBuilder()..update(updates))._build();

  _$UserProfileResponse._({
    required this.email,
    required this.roles,
    required this.userId,
    required this.username,
  }) : super._();
  @override
  UserProfileResponse rebuild(
    void Function(UserProfileResponseBuilder) updates,
  ) => (toBuilder()..update(updates)).build();

  @override
  UserProfileResponseBuilder toBuilder() =>
      UserProfileResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is UserProfileResponse &&
        email == other.email &&
        roles == other.roles &&
        userId == other.userId &&
        username == other.username;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, email.hashCode);
    _$hash = $jc(_$hash, roles.hashCode);
    _$hash = $jc(_$hash, userId.hashCode);
    _$hash = $jc(_$hash, username.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'UserProfileResponse')
          ..add('email', email)
          ..add('roles', roles)
          ..add('userId', userId)
          ..add('username', username))
        .toString();
  }
}

class UserProfileResponseBuilder
    implements Builder<UserProfileResponse, UserProfileResponseBuilder> {
  _$UserProfileResponse? _$v;

  String? _email;
  String? get email => _$this._email;
  set email(String? email) => _$this._email = email;

  ListBuilder<String>? _roles;
  ListBuilder<String> get roles => _$this._roles ??= ListBuilder<String>();
  set roles(ListBuilder<String>? roles) => _$this._roles = roles;

  String? _userId;
  String? get userId => _$this._userId;
  set userId(String? userId) => _$this._userId = userId;

  String? _username;
  String? get username => _$this._username;
  set username(String? username) => _$this._username = username;

  UserProfileResponseBuilder() {
    UserProfileResponse._defaults(this);
  }

  UserProfileResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _email = $v.email;
      _roles = $v.roles.toBuilder();
      _userId = $v.userId;
      _username = $v.username;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(UserProfileResponse other) {
    _$v = other as _$UserProfileResponse;
  }

  @override
  void update(void Function(UserProfileResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  UserProfileResponse build() => _build();

  _$UserProfileResponse _build() {
    _$UserProfileResponse _$result;
    try {
      _$result =
          _$v ??
          _$UserProfileResponse._(
            email: BuiltValueNullFieldError.checkNotNull(
              email,
              r'UserProfileResponse',
              'email',
            ),
            roles: roles.build(),
            userId: BuiltValueNullFieldError.checkNotNull(
              userId,
              r'UserProfileResponse',
              'userId',
            ),
            username: BuiltValueNullFieldError.checkNotNull(
              username,
              r'UserProfileResponse',
              'username',
            ),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'roles';
        roles.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
          r'UserProfileResponse',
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
