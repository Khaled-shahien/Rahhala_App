import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:rahhala_app/core/utils/bidi.dart';
import 'package:rahhala_app/core/widgets/anis_avatar.dart';

/// One message of the conversation with ANIS.
class ChatBubble extends StatelessWidget {
  const ChatBubble({
    super.key,
    required this.message,
    required this.isUser,
    this.timestamp,
  });

  final String message;
  final bool isUser;
  final DateTime? timestamp;

  static const double _corner = 18;
  static const double _tail = 4;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final time = timestamp;

    return Row(
      mainAxisAlignment:
          isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isUser)
          const SizedBox(width: 48)
        else ...[
          const ExcludeSemantics(child: AnisAvatar(size: 36)),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Column(
            crossAxisAlignment:
                isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Container(
                constraints: const BoxConstraints(maxWidth: 560),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: isUser
                      ? colors.primaryContainer
                      : colors.surfaceContainerHigh,
                  borderRadius: BorderRadiusDirectional.only(
                    topStart: Radius.circular(isUser ? _corner : _tail),
                    topEnd: Radius.circular(isUser ? _tail : _corner),
                    bottomStart: const Radius.circular(_corner),
                    bottomEnd: const Radius.circular(_corner),
                  ),
                ),
                child: isUser
                    ? Text(
                        message,
                        textDirection: textDirectionOf(message),
                        style: theme.textTheme.bodyLarge
                            ?.copyWith(color: colors.onPrimaryContainer),
                      )
                    : _Answer(message),
              ),
              if (time != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(6, 2, 6, 0),
                  child: Text(
                    DateFormat.jm(
                      Localizations.localeOf(context).toLanguageTag(),
                    ).format(time),
                    style: theme.textTheme.labelSmall
                        ?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ),
            ],
          ),
        ),
        if (!isUser) const SizedBox(width: 28),
      ],
    );
  }
}

/// An answer of ANIS, which comes with simple Markdown.
class _Answer extends StatelessWidget {
  const _Answer(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final body = theme.textTheme.bodyLarge!;
    final heading = theme.textTheme.titleMedium!;
    final marker = body.copyWith(
      color: theme.colorScheme.primary,
      fontWeight: FontWeight.w700,
    );
    return Directionality(
      // The answer has its own language.
      textDirection: textDirectionOf(message) ?? Directionality.of(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (index, block) in MessageBlock.parse(message).indexed)
            Padding(
              padding: EdgeInsets.only(
                top: switch (block.type) {
                  _ when index == 0 => 0,
                  MessageBlockType.bullet || MessageBlockType.numbered => 6,
                  _ => 12,
                },
              ),
              child: switch (block.type) {
                MessageBlockType.heading => _text(block.text, heading),
                MessageBlockType.paragraph => _text(block.text, body),
                MessageBlockType.bullet || MessageBlockType.numbered => Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        block.marker == null ? '•' : '${block.marker}.',
                        style: marker,
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: _text(block.text, body)),
                    ],
                  ),
              },
            ),
        ],
      ),
    );
  }

  static Widget _text(String text, TextStyle style) => Text.rich(
        TextSpan(
          style: style,
          children: [
            for (final (index, part) in text.split('**').indexed)
              TextSpan(
                text: part.replaceAll('__', ''),
                // Every second part stood between two pairs of stars.
                style: index.isOdd
                    ? const TextStyle(fontWeight: FontWeight.w700)
                    : null,
              ),
          ],
        ),
      );
}

enum MessageBlockType { paragraph, bullet, numbered, heading }

/// A paragraph, a heading or a line of a list.
class MessageBlock {
  const MessageBlock({required this.type, required this.text, this.marker});

  final MessageBlockType type;
  final String text;

  /// The number of a [MessageBlockType.numbered] line.
  final String? marker;

  static final RegExp _bullet = RegExp(r'^[-*•]\s+(.+)$');
  static final RegExp _numbered = RegExp(r'^(\d+)[.)]\s+(.+)$');
  static final RegExp _heading = RegExp(r'^#{1,6}\s+(.+)$');

  static List<MessageBlock> parse(String message) {
    final blocks = <MessageBlock>[];
    final paragraph = <String>[];

    void endParagraph() {
      if (paragraph.isEmpty) return;
      blocks.add(MessageBlock(
        type: MessageBlockType.paragraph,
        text: paragraph.join(' '),
      ));
      paragraph.clear();
    }

    for (final line in message.split(RegExp(r'\r\n|\r|\n'))) {
      final text = line.trim();
      final MessageBlock block;
      if (_bullet.firstMatch(text) case final match?) {
        block = MessageBlock(
          type: MessageBlockType.bullet,
          text: match.group(1)!.trim(),
        );
      } else if (_numbered.firstMatch(text) case final match?) {
        block = MessageBlock(
          type: MessageBlockType.numbered,
          marker: match.group(1),
          text: match.group(2)!.trim(),
        );
      } else if (_heading.firstMatch(text) case final match?) {
        block = MessageBlock(
          type: MessageBlockType.heading,
          text: match.group(1)!.trim(),
        );
      } else {
        text.isEmpty ? endParagraph() : paragraph.add(text);
        continue;
      }
      endParagraph();
      blocks.add(block);
    }
    endParagraph();
    return blocks;
  }
}
