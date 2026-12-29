import 'package:core/core.dart';
import 'package:flutter_paymob_sdk/flutter_paymob_sdk.dart';
import 'package:flutter/material.dart';
import 'package:inventory_app/config/payments.dart';

void main() => runApp(const _Check());

class _Check extends StatefulWidget {
  const _Check();
  @override
  State<_Check> createState() => _CheckState();
}

class _CheckState extends State<_Check> {
  String text = 'waiting';
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(seconds: 5), () async {
      final PaymentSheetResult r = await const PaymobSheet().open(
        const SheetPayment(
          publicKey: 'egy_pk_test_none',
          clientSecret: 'egy_csk_test_none',
        ),
      );
      debugPrint('PAYMOB-CHECK result ${r.name}');
      final PaymobPaymentResult raw = await PaymobService().payWithPaymob(
        publicKey: 'egy_pk_test_none',
        clientSecret: 'egy_csk_test_none',
      );
      debugPrint('PAYMOB-CHECK raw $raw');
      setState(() => text = 'result: ${r.name}');
    });
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    home: Scaffold(body: Center(child: Text(text, style: const TextStyle(fontSize: 32)))),
  );
}
