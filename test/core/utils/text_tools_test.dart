import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rahhala_app/core/utils/external_links.dart';
import 'package:rahhala_app/core/utils/text_search.dart';
import 'package:rahhala_app/core/utils/western_digits.dart';

void main() {
  group('search', () {
    test('finds a word in every usual way to write it', () {
      expect(matchesSearch('اسوان', ['أسوان']), isTrue);
      expect(matchesSearch('الاسكندريه', ['الإسكندرية']), isTrue);
      expect(matchesSearch('مُصر', ['مصر']), isTrue);
      expect(matchesSearch('LUXOR', ['Luxor']), isTrue);
      expect(matchesSearch('malaga', ['Málaga']), isTrue);
    });

    test('needs every word, in any of the texts', () {
      expect(matchesSearch('egypt luxor', ['Luxor', 'Egypt']), isTrue);
      expect(matchesSearch('luxor spain', ['Luxor', 'Egypt']), isFalse);
      expect(matchesSearch('   ', ['Luxor']), isTrue);
    });
  });

  group('phone numbers', () {
    test('are found in what the planner writes', () {
      expect(phoneNumberIn('Police: 122'), '122');
      expect(phoneNumberIn('Police: 122 / Ambulance: 123'), '122');
      expect(phoneNumberIn('122 - 123'), '122');
      expect(phoneNumberIn('الشرطة ١٢٢'), '122');
      expect(phoneNumberIn('+20 2 2391-1234 (day)'), '+20223911234');
      expect(phoneNumberIn('Open 7 days'), isNull);
      expect(phoneNumberIn('No number'), isNull);
    });

    test('open in the phone app without spaces', () {
      expect(phoneUri('+20 (2) 23-91').toString(), 'tel:+2022391');
    });
  });

  test('a way in Maps keeps its coordinates', () {
    expect(
      mapsDirectionsUri(25.7188, 32.6573).queryParameters['destination'],
      '25.7188,32.6573',
    );
    expect(
      mapsSearchUri('Khan el-Khalili & more').queryParameters['query'],
      'Khan el-Khalili & more',
    );
  });

  group('digits', () {
    TextEditingValue type(String text, TextInputFormatter formatter) =>
        formatter.formatEditUpdate(
          TextEditingValue.empty,
          TextEditingValue(
            text: text,
            selection: TextSelection.collapsed(offset: text.length),
          ),
        );

    test('of every keyboard are accepted', () {
      expect(westernDigits('٠١٢٣٤٥٦٧٨٩ ۰۱۲۹'), '0123456789 0129');
      final typed = type('١٢ab٣', const DigitsFormatter());
      expect(typed.text, '123');
      expect(typed.selection.end, 3);
    });

    test('stop at the limit and keep only a plus at the start', () {
      expect(
          type('1234567', const DigitsFormatter(maxLength: 6)).text, '123456');
      const number = DigitsFormatter(allowPlus: true);
      expect(type('+20+10', number).text, '+2010');
      expect(type('20+10', number).text, '2010');
    });
  });
}
