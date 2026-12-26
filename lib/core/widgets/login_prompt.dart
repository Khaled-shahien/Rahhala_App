import 'package:flutter/material.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/widgets/message_view.dart';
import 'package:rahhala_app/features/auth/presentation/pages/login_page.dart';

/// Opens the login page on top, so that Back returns to where the guest was.
void openLogin(BuildContext context) => Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const LoginPage()),
    );

/// Shown where something needs an account.
class LoginPrompt extends StatelessWidget {
  const LoginPrompt({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.lock_open_rounded,
  });

  final String title;
  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) => MessageView(
        icon: icon,
        title: title,
        message: message,
        actionLabel: context.l10n.commonLogin,
        onAction: () => openLogin(context),
      );
}
