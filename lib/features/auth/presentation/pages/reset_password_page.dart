import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rahhala_app/core/di/service_locator.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/utils/app_notifications.dart';
import 'package:rahhala_app/core/utils/app_validators.dart';
import 'package:rahhala_app/core/utils/keyboard.dart';
import 'package:rahhala_app/core/widgets/form_fields.dart';
import 'package:rahhala_app/features/auth/domain/reset_password/reset_password_cubit.dart';
import 'package:rahhala_app/features/auth/domain/reset_password/reset_password_state.dart';
import 'package:rahhala_app/features/auth/presentation/pages/login_page.dart';
import 'package:rahhala_app/features/auth/presentation/widgets/auth_scaffold.dart';

/// Sets a new password with the code from the e-mail.
class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({super.key, required this.email, required this.otp});

  final String email;
  final String otp;

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    if (!validateForm(_formKey)) return;
    closeKeyboard();
    context.read<ResetPasswordCubit>().resetPassword(
          email: widget.email,
          otp: widget.otp,
          password: _password.text,
          confirmPassword: _confirmPassword.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocProvider(
      create: (_) => sl<ResetPasswordCubit>(),
      child: BlocConsumer<ResetPasswordCubit, ResetPasswordState>(
        listener: _onStateChanged,
        builder: (context, state) {
          final isBusy = state is ResetPasswordLoading;
          return AuthScaffold(
            formKey: _formKey,
            title: l10n.authResetPasswordTitle,
            subtitle: l10n.authNewPasswordMustDiffer,
            children: [
              NewPasswordFields(
                password: _password,
                confirmPassword: _confirmPassword,
                onSubmitted: isBusy ? null : () => _submit(context),
              ),
              const SizedBox(height: 24),
              SubmitButton(
                label: l10n.authResetPassword,
                busyLabel: l10n.authResetting,
                isBusy: isBusy,
                onPressed: () => _submit(context),
              ),
            ],
          );
        },
      ),
    );
  }

  void _onStateChanged(BuildContext context, ResetPasswordState state) {
    if (state is ResetPasswordSuccess) {
      TextInput.finishAutofillContext();
      showAppNotification(
          context: context, title: context.l10n.authPasswordChanged);
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute<void>(
          builder: (_) => LoginPage(initialEmail: widget.email),
        ),
        (_) => false,
      );
    } else if (state is ResetPasswordFailure) {
      HapticFeedback.mediumImpact();
      showAppNotification(
        context: context,
        title: state.errorMessage,
        kind: NoticeKind.error,
      );
    }
  }
}

/// A new password, what it needs, and the same again.
class NewPasswordFields extends StatelessWidget {
  const NewPasswordFields({
    super.key,
    required this.password,
    required this.confirmPassword,
    this.onSubmitted,
  });

  final TextEditingController password;
  final TextEditingController confirmPassword;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PasswordField(
          controller: password,
          label: l10n.authNewPassword,
          validator: AppValidators.validatePassword,
          isNew: true,
        ),
        const SizedBox(height: 10),
        PasswordRules(controller: password),
        const SizedBox(height: 16),
        PasswordField(
          controller: confirmPassword,
          label: l10n.authConfirmNewPassword,
          validator: (value) =>
              AppValidators.validateConfirmPassword(value, password.text),
          textInputAction: TextInputAction.done,
          onSubmitted: onSubmitted,
          isNew: true,
        ),
      ],
    );
  }
}
