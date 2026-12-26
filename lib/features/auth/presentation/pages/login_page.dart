import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rahhala_app/core/di/service_locator.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/routing/app_router.dart';
import 'package:rahhala_app/core/utils/app_notifications.dart';
import 'package:rahhala_app/core/utils/app_validators.dart';
import 'package:rahhala_app/core/utils/keyboard.dart';
import 'package:rahhala_app/core/widgets/form_fields.dart';
import 'package:rahhala_app/features/auth/domain/login/login_cubit.dart';
import 'package:rahhala_app/features/auth/domain/login/login_state.dart';
import 'package:rahhala_app/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:rahhala_app/features/auth/presentation/pages/signup_page.dart';
import 'package:rahhala_app/features/auth/presentation/widgets/auth_scaffold.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, this.initialEmail});

  final String? initialEmail;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.initialEmail);
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    if (!validateForm(_formKey)) return;
    closeKeyboard();
    context.read<LoginCubit>().loginUser(
          email: _email.text.trim().toLowerCase(),
          password: _password.text,
        );
  }

  void _open(Widget page) => Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => page),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocProvider(
      create: (_) => sl<LoginCubit>(),
      child: BlocConsumer<LoginCubit, LoginState>(
        listener: _onStateChanged,
        builder: (context, state) {
          final isBusy = state is LoginLoading;
          return AuthScaffold(
            formKey: _formKey,
            showLogo: true,
            title: l10n.authWelcomeBackTitle,
            subtitle: l10n.authWelcomeBackSubtitle,
            footer: AuthSwitch(
              question: l10n.authDontHaveAccount,
              action: l10n.authCreateAccount,
              onPressed: () => _open(const SignUpPage()),
            ),
            children: [
              AppTextField(
                controller: _email,
                label: l10n.authEmailLabel,
                icon: Icons.mail_outline_rounded,
                keyboardType: TextInputType.emailAddress,
                validator: AppValidators.validateEmail,
                autofillHints: const [AutofillHints.email],
                isLatin: true,
              ),
              const SizedBox(height: 16),
              PasswordField(
                controller: _password,
                label: l10n.authPasswordLabel,
                validator: AppValidators.validateLoginPassword,
                textInputAction: TextInputAction.done,
                onSubmitted: isBusy ? null : () => _submit(context),
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: () => _open(const ForgotPasswordPage()),
                  child: Text(l10n.authForgotPassword),
                ),
              ),
              const SizedBox(height: 8),
              SubmitButton(
                label: l10n.authLogIn,
                busyLabel: l10n.authLoggingIn,
                isBusy: isBusy,
                onPressed: () => _submit(context),
              ),
            ],
          );
        },
      ),
    );
  }

  void _onStateChanged(BuildContext context, LoginState state) {
    final l10n = context.l10n;
    if (state is LoginSuccess) {
      TextInput.finishAutofillContext();
      showAppNotification(
        context: context,
        title: l10n.authWelcomeBackUser(
          state.session?.displayName ?? _email.text.trim().split('@').first,
        ),
      );
      context.go(AppRoutes.home);
    } else if (state is LoginFailure) {
      HapticFeedback.mediumImpact();
      showAppNotification(
        context: context,
        title: state.errorMessage,
        kind: NoticeKind.error,
      );
    }
  }
}
