import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import '../../../support/fake_auth_repository.dart';
import '../../../support/pump_app.dart';

const Profile _alice = Profile(
  id: 'id-alice',
  username: 'alice',
  email: 'alice@example.com',
  roles: <Role>{Role.customer},
);

void main() {
  late FakeAuthRepository repository;

  setUp(() => repository = FakeAuthRepository(stored: sessionOf('alice')));

  Future<void> open(WidgetTester tester) async {
    await pumpApp(tester, repository);
    await tester.tap(find.text(AppStrings.shell.account));
    await tester.pump();
  }

  testWidgets('shows who is logged in', (WidgetTester tester) async {
    repository.profile = () async => const Right(_alice);
    await open(tester);
    await tester.pumpAndSettle();

    for (final String value in <String>[
      'alice',
      'alice@example.com',
      'Customer',
      'id-alice',
    ]) {
      expect(find.text(value), findsOneWidget);
    }
  });

  testWidgets('spins while loading, and signing out is already possible', (
    WidgetTester tester,
  ) async {
    final Completer<Either<Failure, Profile>> answer =
        Completer<Either<Failure, Profile>>();
    repository.profile = () => answer.future;
    await open(tester);
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(signOutButton);
    await tester.pumpAndSettle();
    expect(loginButton, findsOneWidget);

    answer.complete(const Right(_alice));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('a failure can be tried again', (WidgetTester tester) async {
    await open(tester);
    await tester.pumpAndSettle();
    expect(find.text(StringsError.network), findsOneWidget);

    repository.profile = () async => const Right(_alice);
    await tester.tap(find.text(AppStrings.common.retry));
    await tester.pumpAndSettle();
    expect(find.text('alice@example.com'), findsOneWidget);
  });
}
