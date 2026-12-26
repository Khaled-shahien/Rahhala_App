import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rahhala_app/core/di/service_locator.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/utils/app_notifications.dart';
import 'package:rahhala_app/core/utils/bidi.dart';
import 'package:rahhala_app/core/utils/keyboard.dart';
import 'package:rahhala_app/core/utils/western_digits.dart';
import 'package:rahhala_app/core/widgets/form_fields.dart';
import 'package:rahhala_app/features/auth/domain/verify_otp/verify_otp_cubit.dart';
import 'package:rahhala_app/features/auth/domain/verify_otp/verify_otp_state.dart';
import 'package:rahhala_app/features/auth/presentation/pages/login_page.dart';
import 'package:rahhala_app/features/auth/presentation/pages/reset_password_page.dart';
import 'package:rahhala_app/features/auth/presentation/widgets/auth_scaffold.dart';

enum VerifyFlow { signUp, resetPassword }

/// Takes the code of six digits that was sent by e-mail.
class OtpVerificationPage extends StatefulWidget {
  const OtpVerificationPage({
    super.key,
    required this.email,
    this.flow = VerifyFlow.resetPassword,
  });

  final String email;
  final VerifyFlow flow;

  @override
  State<OtpVerificationPage> createState() => _OtpVerificationPageState();
}

class _OtpVerificationPageState extends State<OtpVerificationPage> {
  static const int _length = 6;

  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();

  String get _email => widget.email.trim().toLowerCase();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    if (!validateForm(_formKey)) return;
    closeKeyboard();
    if (widget.flow == VerifyFlow.resetPassword) {
      // The server checks the code together with the new password, so Back
      // has to lead here again to correct it.
      Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => ResetPasswordPage(email: _email, otp: _code.text),
        ),
      );
    } else {
      context
          .read<VerifyOtpCubit>()
          .verifyOtp(email: widget.email, otp: _code.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return BlocProvider(
      create: (_) => sl<VerifyOtpCubit>(),
      child: BlocConsumer<VerifyOtpCubit, VerifyOtpState>(
        listener: _onStateChanged,
        builder: (context, state) {
          final isBusy = state is VerifyOtpLoading;
          return AuthScaffold(
            formKey: _formKey,
            title: l10n.authVerifyCodeTitle,
            subtitle: _email.isEmpty
                ? l10n.authEnterOtp
                : l10n.authCodeSentTo(isolate(_email)),
            children: [
              TextFormField(
                controller: _code,
                autofocus: true,
                enabled: !isBusy,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                textAlign: TextAlign.center,
                textDirection: TextDirection.ltr,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: const [DigitsFormatter(maxLength: _length)],
                style: theme.textTheme.headlineMedium?.copyWith(
                  letterSpacing: 10,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
                decoration: InputDecoration(
                  labelText: l10n.authCodeLabel,
                  floatingLabelAlignment: FloatingLabelAlignment.center,
                ),
                autovalidateMode: AutovalidateMode.onUserInteractionIfError,
                validator: (value) =>
                    value?.length == _length ? null : l10n.authEnterOtp,
                onChanged: (value) {
                  if (value.length == _length) _submit(context);
                },
                onFieldSubmitted: (_) => _submit(context),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.authCodeHint,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 24),
              SubmitButton(
                label: l10n.authContinue,
                busyLabel: l10n.authCheckingCode,
                isBusy: isBusy,
                onPressed: () => _submit(context),
              ),
            ],
          );
        },
      ),
    );
  }

  void _onStateChanged(BuildContext context, VerifyOtpState state) {
    if (state is VerifyOtpSuccess) {
      showAppNotification(context: context, title: context.l10n.authVerified);
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute<void>(
          builder: (_) => LoginPage(initialEmail: _email),
        ),
        (_) => false,
      );
    } else if (state is VerifyOtpFailure) {
      HapticFeedback.mediumImpact();
      showAppNotification(
        context: context,
        title: state.errorMessage,
        kind: NoticeKind.error,
      );
    }
  }
}
