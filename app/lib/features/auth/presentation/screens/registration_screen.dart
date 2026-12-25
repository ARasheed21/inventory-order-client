import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart' show Either;
import 'package:go_router/go_router.dart';

import 'package:core/core.dart';

import '../../../../config/router.dart';
import '../widgets/auth_banner.dart';
import '../widgets/auth_form_field.dart';
import '../widgets/auth_submit_button.dart';

/// Registration page (FR-001..FR-004, SC-001).
///
/// Checks the fields with the domain rules before any request. A success
/// logs the customer in, and the route guard opens the shop.
class RegistrationScreen extends ConsumerStatefulWidget {
  const RegistrationScreen({super.key});

  @override
  ConsumerState<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends ConsumerState<RegistrationScreen> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _username = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  String? _message;

  @override
  void dispose() {
    _username.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _onState(AuthState? previous, AuthState next) {
    if (next is AuthAuthenticated) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(AppStrings.auth.registerSuccess)));
    } else if (next is AuthFailure) {
      final Failure failure = next.failure;
      setState(
        () => _message = failure is ValidationFailure
            ? failure.fields.values.firstOrNull ??
                  failure.serverMessage ??
                  failure.userMessage
            : failure.userMessage,
      );
    }
  }

  void _submit() {
    setState(() => _message = null);
    if (!_form.currentState!.validate()) return;
    unawaited(
      ref
          .read(authNotifierProvider.notifier)
          .register(
            username: _username.text.trim(),
            email: _email.text.trim(),
            password: _password.text,
          ),
    );
  }

  static String? _error(
    Either<ValidationFailure, Object> result,
    String field,
  ) => result.fold((ValidationFailure f) => f.fields[field], (_) => null);

  @override
  Widget build(BuildContext context) {
    ref.listen(authNotifierProvider, _onState);
    final bool loading = ref.watch(authNotifierProvider) is AuthAuthenticating;
    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.auth.registerTitle)),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: <Widget>[
            if (_message case final String message) AuthBanner(message),
            AuthFormField(
              key: const Key('usernameField'),
              controller: _username,
              label: AppStrings.auth.usernameLabel,
              hint: AppStrings.auth.usernameHint,
              validator: (String? v) =>
                  _error(Username.validate(v ?? ''), 'username'),
              autofillHints: const <String>[AutofillHints.newUsername],
              textInputAction: TextInputAction.next,
            ),
            AuthFormField(
              key: const Key('emailField'),
              controller: _email,
              label: AppStrings.auth.emailLabel,
              hint: AppStrings.auth.emailHint,
              validator: (String? v) =>
                  _error(Email.validate(v ?? ''), 'email'),
              keyboardType: TextInputType.emailAddress,
              autofillHints: const <String>[AutofillHints.email],
              textInputAction: TextInputAction.next,
            ),
            AuthFormField(
              key: const Key('passwordField'),
              controller: _password,
              label: AppStrings.auth.passwordLabel,
              hint: AppStrings.auth.passwordHint,
              obscureText: true,
              validator: (String? v) =>
                  _error(Password.validate(v ?? ''), 'password'),
              autofillHints: const <String>[AutofillHints.newPassword],
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
            ),
            AuthSubmitButton(
              key: const Key('registerButton'),
              label: AppStrings.auth.registerAction,
              loading: loading,
              onPressed: _submit,
            ),
            TextButton(
              onPressed: loading ? null : () => context.go(AppRoutes.login),
              child: Text(AppStrings.auth.goToLogin),
            ),
          ],
        ),
      ),
    );
  }
}
