import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/config/router.dart';
import 'package:inventory_app/config/session_gate.dart';

import '../support/fake_auth_repository.dart';

void main() {
  late FakeAuthRepository login;
  late SessionAuthGate gate;

  setUp(() {
    login = FakeAuthRepository(stored: sessionOf('alice'));
    gate = SessionAuthGate(login);
  });

  /// Where [page] leads after its login expired and a customer logged in.
  Future<String?> returnTo(Uri page, {String as = 'alice'}) async {
    gate.redirect(page);
    login.expire();
    final String toLogin = gate.redirect(page)!;
    expect(Uri.parse(toLogin).path, AppRoutes.login);
    expect(gate.redirect(Uri.parse(toLogin)), isNull);
    await login.login(as, 'pw');
    return gate.redirect(Uri.parse(toLogin));
  }

  test('returns to a page whose address needs encoding', () async {
    final Uri page = Uri(path: '/products/a b&c=d?e');
    expect(await returnTo(page), '$page');
  });

  test(
    'returns after a login ran out that began with a registration',
    () async {
      login = FakeAuthRepository(
        stored: sessionOf('alice').copyWith(userId: 'alice'),
      );
      gate = SessionAuthGate(login);
      expect(await returnTo(Uri.parse('/orders/o-1')), '/orders/o-1');
    },
  );

  test('someone else starts in the shop', () async {
    expect(await returnTo(Uri.parse('/orders/o-1'), as: 'bob'), AppRoutes.shop);
  });

  test('a customer who logs in on the staff notice gets to the shop', () async {
    final String? next = await returnTo(Uri.parse(AppRoutes.staff));
    expect(gate.redirect(Uri.parse(next!)), AppRoutes.shop);
  });
}
