import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';

/// Checks the form of [formKey]. When something is missing, the first field
/// that needs the reader comes into view.
bool validateForm(GlobalKey<FormState> formKey) {
  final invalid = formKey.currentState!.validateGranularly();
  if (invalid.isEmpty) return true;
  final fields = invalid
      .map((field) => (field.context, field.context.findRenderObject()))
      .where((field) => field.$2 is RenderBox && field.$1.mounted)
      .map((field) =>
          (field.$1, (field.$2! as RenderBox).localToGlobal(Offset.zero).dy))
      .toList()
    ..sort((a, b) => a.$2.compareTo(b.$2));
  if (fields.isNotEmpty) {
    unawaited(Scrollable.ensureVisible(
      fields.first.$1,
      alignment: 0.1,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    ));
  }
  return false;
}

/// A line of text in a form.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.icon,
    this.validator,
    this.keyboardType,
    this.inputFormatters,
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
    this.autofillHints,
    this.isLatin = false,
    this.isEnabled = true,
    this.obscureText = false,
    this.suffixIcon,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final IconData? icon;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction textInputAction;
  final VoidCallback? onSubmitted;
  final Iterable<String>? autofillHints;

  /// Text that reads from left to right in every language, such as an e-mail
  /// address or a phone number with its plus sign.
  final bool isLatin;
  final bool isEnabled;
  final bool obscureText;
  final Widget? suffixIcon;

  @override
  Widget build(BuildContext context) => TextFormField(
        controller: controller,
        enabled: isEnabled,
        obscureText: obscureText,
        validator: validator,
        // A message goes as soon as the answer is right.
        autovalidateMode: AutovalidateMode.onUserInteractionIfError,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        textInputAction: textInputAction,
        autofillHints: autofillHints,
        textDirection: isLatin ? TextDirection.ltr : null,
        textAlign: isLatin && Directionality.of(context) == TextDirection.rtl
            ? TextAlign.right
            : TextAlign.start,
        onFieldSubmitted: onSubmitted == null ? null : (_) => onSubmitted!(),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: icon == null ? null : Icon(icon),
          suffixIcon: suffixIcon,
        ),
      );
}

/// A password, hidden until the eye is tapped.
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.validator,
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
    this.isNew = false,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final FormFieldValidator<String>? validator;
  final TextInputAction textInputAction;
  final VoidCallback? onSubmitted;

  /// Whether a password manager should offer a new password.
  final bool isNew;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _isVisible = false;

  @override
  Widget build(BuildContext context) => AppTextField(
        controller: widget.controller,
        label: widget.label,
        hint: widget.hint,
        icon: Icons.lock_outline_rounded,
        validator: widget.validator,
        textInputAction: widget.textInputAction,
        onSubmitted: widget.onSubmitted,
        isLatin: true,
        obscureText: !_isVisible,
        autofillHints: [
          if (widget.isNew)
            AutofillHints.newPassword
          else
            AutofillHints.password,
        ],
        suffixIcon: IconButton(
          tooltip: _isVisible
              ? context.l10n.authHidePassword
              : context.l10n.authShowPassword,
          onPressed: () => setState(() => _isVisible = !_isVisible),
          icon: Icon(
            _isVisible
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
          ),
        ),
      );
}

/// An answer that is chosen from a list or a calendar.
class PickerField extends StatelessWidget {
  const PickerField({
    super.key,
    required this.controller,
    required this.label,
    required this.onTap,
    this.hint,
    this.icon,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final IconData? icon;
  final FormFieldValidator<String>? validator;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TextFormField(
        controller: controller,
        readOnly: true,
        showCursor: false,
        enableInteractiveSelection: false,
        validator: validator,
        autovalidateMode: AutovalidateMode.onUserInteractionIfError,
        onTap: onTap,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: icon == null ? null : Icon(icon),
          suffixIcon: const Icon(Icons.expand_more_rounded),
        ),
      );
}

/// What a new password needs, ticked off while it is typed.
class PasswordRules extends StatelessWidget {
  const PasswordRules({super.key, required this.controller});

  final TextEditingController controller;

  static final RegExp _upper = RegExp('[A-Z]');
  static final RegExp _lower = RegExp('[a-z]');
  static final RegExp _digit = RegExp(r'\d');
  static final RegExp _special = RegExp(r'[^A-Za-z0-9\s]');

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, value, _) {
        final password = value.text;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (text, isMet) in [
              (l10n.passwordRule8Chars, password.length >= 8),
              (l10n.passwordRuleUppercase, _upper.hasMatch(password)),
              (l10n.passwordRuleLowercase, _lower.hasMatch(password)),
              (l10n.passwordRuleNumber, _digit.hasMatch(password)),
              (l10n.passwordRuleSpecial, _special.hasMatch(password)),
            ])
              Semantics(
                checked: isMet,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Icon(
                        isMet
                            ? Icons.check_circle_rounded
                            : Icons.circle_outlined,
                        size: 18,
                        color: isMet ? colors.tertiary : colors.outline,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          text,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: isMet
                                ? colors.onSurface
                                : colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// The main button of a form. While the work is on its way it says so and
/// takes no second tap.
class SubmitButton extends StatelessWidget {
  const SubmitButton({
    super.key,
    required this.label,
    required this.busyLabel,
    required this.isBusy,
    required this.onPressed,
  });

  final String label;
  final String busyLabel;
  final bool isBusy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: isBusy ? null : onPressed,
          child: isBusy
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    ),
                    const SizedBox(width: 12),
                    Flexible(child: Text(busyLabel)),
                  ],
                )
              : Text(label, textAlign: TextAlign.center),
        ),
      );
}
