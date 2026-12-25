import 'package:core/domain/entities/profile.dart';
import 'package:core/domain/entities/session.dart';
import 'package:test/test.dart';

Profile _profile(Map<String, dynamic> roles) => Profile.fromJson(
  <String, dynamic>{'userId': 'u-1', 'username': 'alice', ...roles},
);

void main() {
  test('reads the role names of the server, with or without the prefix', () {
    const Map<String, Role> names = <String, Role>{
      'ROLE_CUSTOMER': Role.customer,
      'ROLE_WAREHOUSE': Role.warehouse,
      'ROLE_ADMIN': Role.admin,
      'admin': Role.admin,
      ' Warehouse ': Role.warehouse,
    };
    names.forEach((String wire, Role role) {
      expect(
        _profile(<String, dynamic>{
          'roles': <String>[wire],
        }).role,
        role,
        reason: wire,
      );
    });
  });

  test('the highest role wins', () {
    Role highest(List<String> roles) =>
        _profile(<String, dynamic>{'roles': roles}).role;

    expect(highest(<String>['CUSTOMER', 'WAREHOUSE']), Role.warehouse);
    expect(highest(<String>['WAREHOUSE', 'ADMIN', 'CUSTOMER']), Role.admin);
  });

  test('a missing or unknown role gives the lowest one', () {
    expect(_profile(<String, dynamic>{}).role, Role.customer);
    expect(
      _profile(<String, dynamic>{
        'roles': <String>['ROLE_AUDITOR'],
      }).role,
      Role.customer,
    );
  });

  test('a single role string is read too', () {
    expect(_profile(<String, dynamic>{'role': 'ROLE_ADMIN'}).role, Role.admin);
  });
}
