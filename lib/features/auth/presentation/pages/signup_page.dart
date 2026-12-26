import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rahhala_app/core/di/service_locator.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/localization/country_names.dart';
import 'package:rahhala_app/core/utils/app_notifications.dart';
import 'package:rahhala_app/core/utils/app_validators.dart';
import 'package:rahhala_app/core/utils/keyboard.dart';
import 'package:rahhala_app/core/utils/western_digits.dart';
import 'package:rahhala_app/core/widgets/country_picker_sheet.dart';
import 'package:rahhala_app/core/widgets/form_fields.dart';
import 'package:rahhala_app/features/auth/domain/register/register_cubit.dart';
import 'package:rahhala_app/features/auth/domain/register/register_state.dart';
import 'package:rahhala_app/features/auth/presentation/pages/login_page.dart';
import 'package:rahhala_app/features/auth/presentation/pages/otp_verification_page.dart';
import 'package:rahhala_app/features/auth/presentation/widgets/auth_scaffold.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  final _countryLabel = TextEditingController();

  /// The English name, which is what the server stores.
  String _country = '';

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    _countryLabel.dispose();
    super.dispose();
  }

  void _chooseCountry() => showCountrySheet(
        context,
        onSelected: (country) => setState(() {
          _country = country.name;
          _countryLabel.text = countryName(context, country.name);
        }),
      );

  void _submit(BuildContext context) {
    if (!validateForm(_formKey)) return;
    closeKeyboard();
    final fullName = _name.text.trim();
    final email = _email.text.trim().toLowerCase();
    context.read<RegisterCubit>().registerUser(
          fullName: fullName,
          username: _deriveUsername(fullName: fullName, email: email),
          email: email,
          password: _password.text,
          confirmPassword: _confirmPassword.text,
          phoneNumber: _phone.text.trim(),
          country: _country,
        );
  }

  String _deriveUsername({required String fullName, required String email}) {
    String clean(String text) => text
        .trim()
        .toLowerCase()
        .replaceAll(RegExp('[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');

    final fromName = clean(fullName);
    if (fromName.length >= 3) return fromName;
    final fromEmail = clean(email.split('@').first);
    return fromEmail.isEmpty
        ? 'user_${DateTime.now().millisecondsSinceEpoch}'
        : fromEmail;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocProvider(
      create: (_) => sl<RegisterCubit>(),
      child: BlocConsumer<RegisterCubit, RegisterState>(
        listener: _onStateChanged,
        builder: (context, state) {
          final isBusy = state is RegisterLoading;
          return AuthScaffold(
            formKey: _formKey,
            title: l10n.authCreateAccountTitle,
            subtitle: l10n.authCreateAccountSubtitle,
            footer: AuthSwitch(
              question: l10n.authAlreadyHaveAccount,
              action: l10n.authLogIn,
              onPressed: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute<void>(builder: (_) => const LoginPage()),
              ),
            ),
            children: [
              AppTextField(
                controller: _name,
                label: l10n.authFullNameLabel,
                icon: Icons.person_outline_rounded,
                keyboardType: TextInputType.name,
                validator: AppValidators.validateName,
                autofillHints: const [AutofillHints.name],
              ),
              const SizedBox(height: 16),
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
              AppTextField(
                controller: _phone,
                label: l10n.authPhoneLabel,
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                inputFormatters: const [DigitsFormatter()],
                validator: AppValidators.validatePhone,
                autofillHints: const [AutofillHints.telephoneNumberNational],
                isLatin: true,
              ),
              const SizedBox(height: 16),
              PickerField(
                controller: _countryLabel,
                label: l10n.authCountryLabel,
                hint: l10n.authCountryHint,
                icon: Icons.public_rounded,
                validator: AppValidators.validateCountry,
                onTap: _chooseCountry,
              ),
              const SizedBox(height: 16),
              PasswordField(
                controller: _password,
                label: l10n.authPasswordLabel,
                validator: AppValidators.validatePassword,
                isNew: true,
              ),
              const SizedBox(height: 10),
              PasswordRules(controller: _password),
              const SizedBox(height: 16),
              PasswordField(
                controller: _confirmPassword,
                label: l10n.authConfirmPasswordLabel,
                validator: (value) => AppValidators.validateConfirmPassword(
                  value,
                  _password.text,
                ),
                textInputAction: TextInputAction.done,
                onSubmitted: isBusy ? null : () => _submit(context),
                isNew: true,
              ),
              const SizedBox(height: 24),
              SubmitButton(
                label: l10n.authCreateAccount,
                busyLabel: l10n.authCreatingAccount,
                isBusy: isBusy,
                onPressed: () => _submit(context),
              ),
            ],
          );
        },
      ),
    );
  }

  void _onStateChanged(BuildContext context, RegisterState state) {
    if (state is RegisterSuccess) {
      TextInput.finishAutofillContext();
      showAppNotification(
          context: context, title: context.l10n.authAccountCreated);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute<void>(
          builder: (_) => OtpVerificationPage(
            email: _email.text.trim().toLowerCase(),
            flow: VerifyFlow.signUp,
          ),
        ),
      );
    } else if (state is RegisterFailure) {
      HapticFeedback.mediumImpact();
      showAppNotification(
        context: context,
        title: state.errorMessage,
        kind: NoticeKind.error,
      );
    }
  }
}
