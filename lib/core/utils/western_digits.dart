import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show DateFormat;

/// [text] with the digits of an Arabic or Persian keyboard as 0 to 9.
String westernDigits(String text) => text.replaceAllMapped(
      RegExp('[٠-٩۰-۹]'),
      (match) {
        final unit = match[0]!.codeUnitAt(0);
        return '${unit - (unit >= 0x6F0 ? 0x6F0 : 0x660)}';
      },
    );

/// The app writes every number with 0 to 9, so dates in Arabic do the same.
void useWesternDigitsInDates() =>
    DateFormat.useNativeDigitsByDefaultFor('ar', false);

/// Lets digits of every keyboard in, and turns them into 0 to 9.
class DigitsFormatter extends TextInputFormatter {
  const DigitsFormatter({this.allowPlus = false, this.maxLength});

  /// Whether a plus sign is allowed at the start, as in a phone number.
  final bool allowPlus;
  final int? maxLength;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String clean(String text) {
      final digits = westernDigits(text).replaceAll(RegExp(r'[^0-9]'), '');
      final result =
          allowPlus && text.trimLeft().startsWith('+') ? '+$digits' : digits;
      final limit = maxLength;
      return limit != null && result.length > limit
          ? result.substring(0, limit)
          : result;
    }

    final text = clean(newValue.text);
    final cursor = newValue.selection.end;
    final before = cursor < 0
        ? text.length
        : clean(newValue.text.substring(0, cursor)).length;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: before),
    );
  }
}
