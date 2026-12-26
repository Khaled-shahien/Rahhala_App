import 'package:flutter/material.dart';
import 'package:rahhala_app/core/constants/app_assets.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/features/chatbot/presentation/pages/chat_bot_screen.dart';

/// The picture of ANIS, the travel assistant.
class AnisAvatar extends StatelessWidget {
  const AnisAvatar({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
        AppAssets.anis,
        width: size,
        height: size,
        cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
        excludeFromSemantics: true,
      );
}

/// Opens the conversation with ANIS.
class AnisButton extends StatelessWidget {
  const AnisButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: context.l10n.a11yOpenAssistant,
        padding: const EdgeInsets.all(2),
        constraints: const BoxConstraints.tightFor(width: 56, height: 56),
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const ChatBotScreen()),
        ),
        icon: const AnisAvatar(size: 52),
      );
}
