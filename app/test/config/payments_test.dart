import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/config/payments.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const MethodChannel paymob = MethodChannel('paymob_sdk_flutter');

  late Object? Function() answer;
  late List<MethodCall> calls;

  setUp(() {
    calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(paymob, (MethodCall call) async {
          calls.add(call);
          return answer();
        });
  });
  tearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(paymob, null),
  );

  Future<PaymentSheetResult> open() => const PaymobSheet().open(
    const SheetPayment(publicKey: 'public', clientSecret: 'secret'),
  );

  test('opens Paymob with the two keys, and never offers to save a card', () {
    answer = () => <String, Object?>{'status': 'Successful'};
    return open().then((_) {
      final Map<Object?, Object?> arguments =
          calls.single.arguments as Map<Object?, Object?>;
      expect(calls.single.method, 'payWithPaymob');
      expect(arguments['publicKey'], 'public');
      expect(arguments['clientSecret'], 'secret');
      expect(arguments['showSaveCard'], isFalse);
      expect(arguments['saveCardDefault'], isFalse);
    });
  });

  test('understands what Paymob says', () async {
    for (final (String status, PaymentSheetResult result)
        in <(String, PaymentSheetResult)>[
          ('Successful', PaymentSheetResult.completed),
          ('Pending', PaymentSheetResult.pending),
          ('Failure', PaymentSheetResult.failed),
          ('Cancelled', PaymentSheetResult.closed),
          ('Something new', PaymentSheetResult.failed),
        ]) {
      answer = () => <String, Object?>{'status': status};
      expect(await open(), result, reason: status);
    }
  });

  test('a screen that does not open is a failure', () async {
    answer = () => throw PlatformException(code: 'NO_ACTIVITY');
    expect(await open(), PaymentSheetResult.failed);
  });
}
