import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rahhala_app/features/chatbot/presentation/widgets/chat_bubble.dart';

import '../../helpers/test_app.dart';

void main() {
  List<(MessageBlockType, String, String?)> parse(String message) => [
        for (final block in MessageBlock.parse(message))
          (block.type, block.text, block.marker),
      ];

  test('headings, lists and paragraphs of an answer are told apart', () {
    expect(
      parse('# Siwa\r\nGo in winter.\nTake a coat.\n\n- Salt lakes\n'
          '* Hot springs\n2) Camp\n\nEnjoy!'),
      [
        (MessageBlockType.heading, 'Siwa', null),
        (MessageBlockType.paragraph, 'Go in winter. Take a coat.', null),
        (MessageBlockType.bullet, 'Salt lakes', null),
        (MessageBlockType.bullet, 'Hot springs', null),
        (MessageBlockType.numbered, 'Camp', '2'),
        (MessageBlockType.paragraph, 'Enjoy!', null),
      ],
    );
  });

  test('a minus before a number and bold text are no list', () {
    expect(parse('-5 degrees'), [
      (MessageBlockType.paragraph, '-5 degrees', null),
    ]);
    expect(parse('**Bold** start'), [
      (MessageBlockType.paragraph, '**Bold** start', null),
    ]);
    expect(parse('  \n '), isEmpty);
  });

  testWidgets('stars become bold letters and are not shown', (tester) async {
    await pumpPart(
      tester,
      const ChatBubble(message: 'Go in **winter** only.', isUser: false),
    );
    expect(find.text('Go in winter only.', findRichText: true), findsOneWidget);
  });

  testWidgets('an answer reads in the direction of its own language',
      (tester) async {
    await pumpPart(
      tester,
      const ChatBubble(message: 'أفضل وقت هو الشتاء.', isUser: false),
    );
    expect(
      Directionality.of(tester.element(find.text(
        'أفضل وقت هو الشتاء.',
        findRichText: true,
      ))),
      TextDirection.rtl,
    );
  });
}
