import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';

/// Where a question is typed. The next one can be written while ANIS answers.
class ChatInputField extends StatelessWidget {
  const ChatInputField({
    super.key,
    required this.controller,
    required this.onSend,
    this.isWaiting = false,
  });

  final TextEditingController controller;
  final ValueChanged<String> onSend;

  /// While the last question is on its way, no other can be sent.
  final bool isWaiting;

  void _send() {
    final text = controller.text.trim();
    if (text.isEmpty || isWaiting) return;
    controller.clear();
    HapticFeedback.lightImpact();
    onSend(text);
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 10, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: context.l10n.chatbotTypeMessage,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: ValueListenableBuilder(
                valueListenable: controller,
                builder: (context, value, _) => IconButton.filled(
                  onPressed:
                      isWaiting || value.text.trim().isEmpty ? null : _send,
                  tooltip: context.l10n.chatbotSend,
                  icon: const Icon(Icons.send_rounded, size: 22),
                ),
              ),
            ),
          ],
        ),
      );
}
