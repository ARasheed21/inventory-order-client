import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:core/core.dart';

import '../../../../config/router.dart';
import '../../../../widgets/app_form_field.dart';
import '../../../../widgets/form_banner.dart';
import '../../../../widgets/submit_button.dart';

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

  @override
  void initState() {
    super.initState();
    if (ref.read(authRepositoryProvider).sessionExpired) {
      _message = AppStrings.auth.sessionExpired;
    }
  }

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  void _onState(AuthState? previous, AuthState next) {
    if (next is! AuthFailure) return;
    final Failure failure = next.failure;
    if (failure is RateLimitedFailure) {
      ref
          .read(loginWaitProvider.notifier)
          .start(failure.retryAfter ?? const Duration(seconds: 60));
    } else {
      setState(() => _message = failure.userMessage);
    }
  }

  void _submit() {
    if (ref.read(loginWaitProvider) != null ||
        !_form.currentState!.validate()) {
      return;
    }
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
    final LoginWaitTime? wait = ref.watch(loginWaitProvider);
    final String? message = _message;
    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.auth.loginTitle)),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: <Widget>[
            if (wait != null)
              FormBanner(
                AppStrings.auth.rateLimited(wait.left),
                // Constant, so that a screen reader says it only once.
                spoken: AppStrings.auth.rateLimited(wait.total),
              )
            else if (message != null)
              FormBanner(message),
            AppFormField(
              key: const Key('usernameField'),
              controller: _username,
              label: AppStrings.auth.usernameLabel,
              validator: _required,
              autofillHints: const <String>[AutofillHints.username],
              textInputAction: TextInputAction.next,
            ),
            AppFormField(
              key: const Key('passwordField'),
              controller: _password,
              label: AppStrings.auth.passwordLabel,
              obscureText: true,
              validator: _required,
              autofillHints: const <String>[AutofillHints.password],
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
            ),
            SubmitButton(
              key: const Key('loginButton'),
              label: AppStrings.auth.signInAction,
              loading: loading,
              onPressed: wait != null ? null : _submit,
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
