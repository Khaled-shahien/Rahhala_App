import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rahhala_app/core/di/service_locator.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/utils/app_notifications.dart';
import 'package:rahhala_app/core/utils/app_validators.dart';
import 'package:rahhala_app/core/widgets/form_fields.dart';
import 'package:rahhala_app/features/auth/domain/forgot_password/forgot_password_cubit.dart';
import 'package:rahhala_app/features/auth/domain/forgot_password/forgot_password_state.dart';
import 'package:rahhala_app/features/auth/presentation/pages/otp_verification_page.dart';
import 'package:rahhala_app/features/auth/presentation/widgets/auth_scaffold.dart';

/// Asks where to send the code for a new password.
class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<ForgotPasswordCubit>().forgotPassword(email: _email.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocProvider(
      create: (_) => sl<ForgotPasswordCubit>(),
      child: BlocConsumer<ForgotPasswordCubit, ForgotPasswordState>(
        listener: _onStateChanged,
        builder: (context, state) {
          final isBusy = state is ForgotPasswordLoading;
          return AuthScaffold(
            formKey: _formKey,
            title: l10n.authForgotPasswordTitle,
            subtitle: l10n.authForgotPasswordDesc,
            children: [
              AppTextField(
                controller: _email,
                label: l10n.authEmailLabel,
                icon: Icons.mail_outline_rounded,
                keyboardType: TextInputType.emailAddress,
                validator: AppValidators.validateEmail,
                textInputAction: TextInputAction.done,
                onSubmitted: isBusy ? null : () => _submit(context),
                autofillHints: const [AutofillHints.email],
                isLatin: true,
              ),
              const SizedBox(height: 24),
              SubmitButton(
                label: l10n.authSendCode,
                busyLabel: l10n.authSendingCode,
                isBusy: isBusy,
                onPressed: () => _submit(context),
              ),
            ],
          );
        },
      ),
    );
  }

  void _onStateChanged(BuildContext context, ForgotPasswordState state) {
    if (state is ForgotPasswordSuccess) {
      showAppNotification(context: context, title: context.l10n.authCodeSent);
      Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => OtpVerificationPage(
            email: _email.text.trim().toLowerCase(),
          ),
        ),
      );
    } else if (state is ForgotPasswordFailure) {
      HapticFeedback.mediumImpact();
      showAppNotification(
        context: context,
        title: state.errorMessage,
        kind: NoticeKind.error,
      );
    }
  }
}
