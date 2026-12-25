import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:core/core.dart';

import 'sign_out_button.dart';

/// Shows who is logged in and lets them sign out (FR-010, FR-011).
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: Text(AppStrings.shell.account)),
    body: ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: <Widget>[
        ref
            .watch(profileNotifierProvider)
            .when(
              loading: () => Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Center(
                  child: CircularProgressIndicator(
                    semanticsLabel: AppStrings.common.loading,
                  ),
                ),
              ),
              data: (Profile profile) => _Details(profile: profile),
              error: (Failure failure) => _LoadError(
                message: failure.userMessage,
                onRetry: () =>
                    ref.read(profileNotifierProvider.notifier).reload(),
              ),
            ),
        const SizedBox(height: AppSpacing.lg),
        // Also there while loading and after an error, so that signing out
        // never depends on the connection.
        const SignOutButton(),
      ],
    ),
  );
}

class _Details extends StatelessWidget {
  const _Details({required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context) => Column(
    children: <Widget>[
      _row(
        Icons.person_outline,
        AppStrings.auth.usernameLabel,
        profile.username,
      ),
      _row(Icons.mail_outline, AppStrings.auth.emailLabel, profile.email),
      _row(
        Icons.badge_outlined,
        AppStrings.account.role,
        profile.roles.map(AppStrings.account.roleName).join(', '),
      ),
      _row(Icons.tag, AppStrings.account.accountId, profile.id),
    ],
  );

  Widget _row(IconData icon, String label, String value) =>
      ListTile(leading: Icon(icon), title: Text(label), subtitle: Text(value));
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Column(
    children: <Widget>[
      Text(message, textAlign: TextAlign.center),
      const SizedBox(height: AppSpacing.sm),
      TextButton(onPressed: onRetry, child: Text(AppStrings.common.retry)),
    ],
  );
}
