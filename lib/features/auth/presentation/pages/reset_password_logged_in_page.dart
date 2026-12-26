import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rahhala_app/core/di/service_locator.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/utils/app_notifications.dart';
import 'package:rahhala_app/core/utils/app_validators.dart';
import 'package:rahhala_app/core/utils/keyboard.dart';
import 'package:rahhala_app/core/widgets/form_fields.dart';
import 'package:rahhala_app/features/auth/presentation/pages/reset_password_page.dart';
import 'package:rahhala_app/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:rahhala_app/features/profile/domain/profile/profile_cubit.dart';
import 'package:rahhala_app/features/profile/domain/profile/profile_state.dart';

/// Changes the password of the person who is signed in.
class ResetPasswordLoggedInPage extends StatefulWidget {
  const ResetPasswordLoggedInPage({super.key});

  @override
  State<ResetPasswordLoggedInPage> createState() =>
      _ResetPasswordLoggedInPageState();
}

class _ResetPasswordLoggedInPageState extends State<ResetPasswordLoggedInPage> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    if (!validateForm(_formKey)) return;
    closeKeyboard();
    context.read<ProfileCubit>().changePassword(
          oldPassword: _current.text,
          newPassword: _password.text,
          confirmPassword: _confirmPassword.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocProvider(
      create: (_) => sl<ProfileCubit>(),
      child: BlocConsumer<ProfileCubit, ProfileState>(
        listener: _onStateChanged,
        builder: (context, state) {
          final isBusy = state is ProfileActionLoading;
          return AuthScaffold(
            formKey: _formKey,
            title: l10n.profileChangePassword,
            subtitle: l10n.authNewPasswordMustDiffer,
            children: [
              PasswordField(
                controller: _current,
                label: l10n.authCurrentPassword,
                validator: AppValidators.validateLoginPassword,
              ),
              const SizedBox(height: 16),
              NewPasswordFields(
                password: _password,
                confirmPassword: _confirmPassword,
                onSubmitted: isBusy ? null : () => _submit(context),
              ),
              const SizedBox(height: 24),
              SubmitButton(
                label: l10n.profileChangePassword,
                busyLabel: l10n.authUpdating,
                isBusy: isBusy,
                onPressed: () => _submit(context),
              ),
            ],
          );
        },
      ),
    );
  }

  void _onStateChanged(BuildContext context, ProfileState state) {
    if (state is ProfileActionSuccess) {
      TextInput.finishAutofillContext();
      showAppNotification(
          context: context, title: context.l10n.authPasswordChanged);
      Navigator.pop(context);
    } else if (state is ProfileFailure) {
      HapticFeedback.mediumImpact();
      showAppNotification(
        context: context,
        title: state.message,
        kind: NoticeKind.error,
      );
    }
  }
}
