import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:core/core.dart';

import '../../../../config/router.dart';
import '../widgets/auth_banner.dart';
import '../widgets/auth_form_field.dart';
import '../widgets/auth_submit_button.dart';

/// Login page (FR-005, FR-006). After a success the route guard opens the
/// part of the app that fits the account.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _username = TextEditingController();
  final TextEditingController _password = TextEditingController();
  String? _message;
  Timer? _countdown;
  int _secondsLeft = 0;

  @override
  void initState() {
    super.initState();
    if (ref.read(authRepositoryProvider).sessionExpired) {
      _message = AppStrings.auth.sessionExpired;
    }
  }

  @override
  void dispose() {
    _countdown?.cancel();
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  void _onState(AuthState? previous, AuthState next) {
    if (next is! AuthFailure) return;
    final Failure failure = next.failure;
    if (failure is RateLimitedFailure) {
      _startCountdown(failure.retryAfter ?? const Duration(seconds: 60));
    } else {
      setState(() => _message = failure.userMessage);
    }
  }

  void _startCountdown(Duration wait) {
    _countdown?.cancel();
    setState(() {
      _message = null;
      _secondsLeft = wait.inSeconds;
    });
    // `tick` also counts the seconds that passed while the app was paused.
    _countdown = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      final int left = wait.inSeconds - timer.tick;
      if (left <= 0) timer.cancel();
      setState(() => _secondsLeft = left > 0 ? left : 0);
    });
  }

  void _submit() {
    if (_secondsLeft > 0 || !_form.currentState!.validate()) return;
    setState(() => _message = null);
    unawaited(
      ref
          .read(authNotifierProvider.notifier)
          .login(username: _username.text.trim(), password: _password.text),
    );
  }

  String? _required(String? value) => value == null || value.trim().isEmpty
      ? AppStrings.auth.requiredField
      : null;

  @override
  Widget build(BuildContext context) {
    ref.listen(authNotifierProvider, _onState);
    final bool loading = ref.watch(authNotifierProvider) is AuthAuthenticating;
    final String? message = _secondsLeft > 0
        ? AppStrings.auth.rateLimited(_secondsLeft)
        : _message;
    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.auth.loginTitle)),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: <Widget>[
            if (message != null) AuthBanner(message),
            AuthFormField(
              key: const Key('usernameField'),
              controller: _username,
              label: AppStrings.auth.usernameLabel,
              validator: _required,
              autofillHints: const <String>[AutofillHints.username],
              textInputAction: TextInputAction.next,
            ),
            AuthFormField(
              key: const Key('passwordField'),
              controller: _password,
              label: AppStrings.auth.passwordLabel,
              obscureText: true,
              validator: _required,
              autofillHints: const <String>[AutofillHints.password],
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
            ),
            AuthSubmitButton(
              key: const Key('loginButton'),
              label: AppStrings.auth.signInAction,
              loading: loading,
              onPressed: _secondsLeft > 0 ? null : _submit,
            ),
            TextButton(
              onPressed: loading ? null : () => context.go(AppRoutes.register),
              child: Text(AppStrings.auth.goToRegister),
            ),
          ],
        ),
      ),
    );
  }
}
