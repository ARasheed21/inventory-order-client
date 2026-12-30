import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart' show Either;
import 'package:go_router/go_router.dart';

import 'package:core/core.dart';

import '../../../config/remote_settings.dart';
import '../../../config/router.dart';
import '../../../widgets/app_form_field.dart';
import '../../../widgets/form_banner.dart';
import '../../../widgets/load_error.dart';
import '../../../widgets/loading.dart';
import '../../../widgets/payments_paused.dart';
import '../../../widgets/shop_notice.dart';
import '../../../widgets/submit_button.dart';
import '../../orders/widgets/unpaid_order_link.dart';

/// Asks for the delivery address and orders the cart (PRD stories 21, 22).
/// The order page opens only after the server has made the order.
class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _recipientName = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _street = TextEditingController();
  final TextEditingController _city = TextEditingController();
  final TextEditingController _state = TextEditingController();
  final TextEditingController _postalCode = TextEditingController();
  final TextEditingController _country = TextEditingController();

  /// Loading from the tap until the order page opens, or the last failure.
  AsyncState<void> _placing = const AsyncState<void>.data(null);

  @override
  void initState() {
    super.initState();
    bool isCounted = false;
    ref.listenManual(cartNotifierProvider, (_, AsyncState<Cart> cart) {
      final Map<String, int>? units = cart.dataOrNull?.units;
      if (isCounted || units == null || units.isEmpty) return;
      isCounted = true;
      ref.read(analyticsProvider).track(CheckoutBegun(units));
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    _recipientName.dispose();
    _phone.dispose();
    _street.dispose();
    _city.dispose();
    _state.dispose();
    _postalCode.dispose();
    _country.dispose();
    super.dispose();
  }

  Either<ValidationFailure, Address> _address() => Address.validate(
    recipientName: _recipientName.text,
    phone: _phone.text,
    street: _street.text,
    city: _city.text,
    state: _state.text,
    postalCode: _postalCode.text,
    country: _country.text,
  );

  String? _error(String field) =>
      _address().fold((ValidationFailure f) => f.fields[field], (_) => null);

  Future<void> _submit() async {
    // The keyboard can submit the form too.
    if (_placing.isLoading || !ref.read(paymentsEnabledProvider)) return;
    final BuildContext? wrong = _form.currentState!
        .validateGranularly()
        .firstOrNull
        ?.context;
    final Address? address = _address().toNullable();
    if (address == null) {
      if (wrong != null) unawaited(Scrollable.ensureVisible(wrong));
      return;
    }
    // The customer has to learn about the order also after leaving the page.
    final GoRouter router = GoRouter.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    FocusScope.of(context).unfocus();
    setState(() => _placing = const AsyncState<void>.loading());
    final Either<Failure, Order> result = await ref
        .read(cartNotifierProvider.notifier)
        .checkOut(address);
    result.fold((Failure failure) {
      if (mounted) {
        setState(() => _placing = AsyncState<void>.error(failure));
      } else if (messenger.mounted && failure is! AuthenticationFailure) {
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(failure.details)));
      }
    }, (Order order) => router.go(AppRoutes.order(order.id)));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(AppStrings.checkout.title)),
    body: ref
        .watch(cartNotifierProvider)
        .when(
          loading: () => const Loading(),
          data: _content,
          error: (Failure failure) => LoadError(
            message: failure.userMessage,
            onRetry: () =>
                unawaited(ref.read(cartNotifierProvider.notifier).refresh()),
          ),
        ),
  );

  Widget _content(Cart cart) {
    final bool loading = _placing.isLoading;
    final bool canPay = ref.watch(paymentsEnabledProvider);
    final Failure? failure = _placing.when(
      loading: () => null,
      data: (_) => null,
      error: (Failure failure) => failure,
    );
    // The cart is empty just before the order page opens.
    final CheckoutObstacle? obstacle = loading ? null : cart.obstacle;
    return Form(
      key: _form,
      // Not a lazy list, which would not check the fields out of sight.
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const ShopNotice(margin: EdgeInsets.only(bottom: AppSpacing.md)),
            if (obstacle != null) ...<Widget>[
              if (failure == null)
                Text(AppStrings.checkout.reason(obstacle))
              else
                FormBanner(failure.details),
              const _BackToCart(),
              if (obstacle == CheckoutObstacle.empty) const UnpaidOrderLink(),
            ] else ...<Widget>[
              ..._fields(),
              for (final Money total in cart.totals)
                Text(
                  '${AppStrings.cart.total}: '
                  '${AppStrings.shop.price(total.amount, total.currency)}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              if (canPay)
                Text(AppStrings.checkout.timeToPay)
              else
                const PaymentsPaused(),
              const SizedBox(height: AppSpacing.md),
              // Beside the button, where the customer looks after the tap.
              if (failure != null) FormBanner(failure.details),
              if (failure is ConflictFailure) const _BackToCart(),
              SubmitButton(
                key: const Key('placeOrder'),
                label: AppStrings.checkout.placeOrder,
                loading: loading,
                onPressed: canPay ? () => unawaited(_submit()) : null,
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _fields() => <Widget>[
    Text(
      AppStrings.checkout.addressTitle,
      style: Theme.of(context).textTheme.titleMedium,
    ),
    const SizedBox(height: AppSpacing.md),
    _field(
      'recipientName',
      _recipientName,
      AppStrings.checkout.recipientName,
      AutofillHints.name,
    ),
    _field(
      'phone',
      _phone,
      AppStrings.checkout.phone,
      AutofillHints.telephoneNumber,
      hint: AppStrings.checkout.phoneHint,
      keyboardType: TextInputType.phone,
    ),
    _field(
      'street',
      _street,
      AppStrings.checkout.street,
      AutofillHints.fullStreetAddress,
    ),
    _field('city', _city, AppStrings.checkout.city, AutofillHints.addressCity),
    _field(
      'state',
      _state,
      AppStrings.checkout.state,
      AutofillHints.addressState,
    ),
    _field(
      'postalCode',
      _postalCode,
      AppStrings.checkout.postalCode,
      AutofillHints.postalCode,
    ),
    _field(
      'country',
      _country,
      AppStrings.checkout.country,
      AutofillHints.countryCode,
      hint: AppStrings.checkout.countryHint,
      isLast: true,
    ),
  ];

  Widget _field(
    String name,
    TextEditingController controller,
    String label,
    String autofillHint, {
    String? hint,
    TextInputType? keyboardType,
    bool isLast = false,
  }) => AppFormField(
    key: Key('${name}Field'),
    controller: controller,
    label: label,
    hint: hint,
    keyboardType: keyboardType,
    validator: (_) => _error(name),
    autofillHints: <String>[autofillHint],
    textInputAction: isLast ? TextInputAction.done : TextInputAction.next,
    onSubmitted: isLast ? (_) => unawaited(_submit()) : null,
  );
}

class _BackToCart extends StatelessWidget {
  const _BackToCart();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
    child: OutlinedButton(
      onPressed: () => context.go(AppRoutes.cart),
      child: Text(AppStrings.checkout.backToCart),
    ),
  );
}
