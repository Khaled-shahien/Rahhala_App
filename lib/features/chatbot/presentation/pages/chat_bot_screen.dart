import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rahhala_app/core/di/service_locator.dart';
import 'package:rahhala_app/core/localization/app_localization_extensions.dart';
import 'package:rahhala_app/core/widgets/anis_avatar.dart';
import 'package:rahhala_app/core/widgets/confirm_dialog.dart';
import 'package:rahhala_app/core/widgets/page_width.dart';
import 'package:rahhala_app/features/chatbot/presentation/cubit/chat_bot_cubit.dart';
import 'package:rahhala_app/features/chatbot/presentation/cubit/chat_bot_state.dart';
import 'package:rahhala_app/features/chatbot/presentation/widgets/chat_bubble.dart';
import 'package:rahhala_app/features/chatbot/presentation/widgets/chat_input_field.dart';
import 'package:rahhala_app/features/chatbot/presentation/widgets/typing_indicator.dart';

/// The conversation with ANIS, the travel assistant.
class ChatBotScreen extends StatelessWidget {
  const ChatBotScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider.value(
        value: sl<ChatBotCubit>(),
        child: const _ChatView(),
      );
}

class _ChatView extends StatefulWidget {
  const _ChatView();

  @override
  State<_ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<_ChatView> {
  static const int _suggestionsShown = 3;

  final ScrollController _scroll = ScrollController();
  final TextEditingController _message = TextEditingController();

  /// Other suggestions every time, but the same ones while the page is open.
  final int _seed = Random().nextInt(1 << 16);

  @override
  void initState() {
    super.initState();
    unawaited(context.read<ChatBotCubit>().initializeContext());
    // A conversation that goes on starts at its end.
    WidgetsBinding.instance.addPostFrameCallback((_) => _toEnd(jump: true));
  }

  @override
  void dispose() {
    _scroll.dispose();
    _message.dispose();
    super.dispose();
  }

  void _toEnd({bool jump = false}) {
    if (!mounted || !_scroll.hasClients) return;
    final end = _scroll.position.maxScrollExtent;
    if (jump || MediaQuery.disableAnimationsOf(context)) {
      _scroll.jumpTo(end);
    } else {
      unawaited(_scroll.animateTo(
        end,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      ));
    }
  }

  Future<void> _clear() async {
    final cubit = context.read<ChatBotCubit>();
    final isSure = await confirm(
      context,
      title: context.l10n.chatbotClearTitle,
      message: context.l10n.chatbotClearMessage,
      actionLabel: context.l10n.commonDelete,
      isDestructive: true,
    );
    if (isSure) await cubit.discardContext();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<ChatBotCubit, ChatBotState>(
      // The list has its new height after the next frame.
      listener: (_, __) =>
          WidgetsBinding.instance.addPostFrameCallback((_) => _toEnd()),
      builder: (context, state) => Scaffold(
        appBar: AppBar(
          title: Text(l10n.chatbotName),
          actions: [
            if (state.messages.isNotEmpty)
              IconButton(
                onPressed: () => unawaited(_clear()),
                tooltip: l10n.chatbotClearTitle,
                icon: const Icon(Icons.delete_sweep_outlined),
              ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: state.messages.isEmpty
                  ? _buildWelcome(context)
                  : _buildMessages(state),
            ),
            if (state.error case final error?)
              _UnansweredNote(
                error: error,
                onRetry: context.read<ChatBotCubit>().retry,
              ),
            Material(
              color: Theme.of(context).colorScheme.surfaceContainerLow,
              child: SafeArea(
                top: false,
                child: Center(
                  heightFactor: 1,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: ChatInputField(
                      controller: _message,
                      isWaiting: state.isWaiting,
                      onSend: context.read<ChatBotCubit>().sendMessage,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessages(ChatBotState state) {
    final messages = state.messages;
    // An answer can be selected and copied.
    return SelectionArea(
      child: PageWidth(
        maxWidth: 760,
        child: ListView.separated(
          controller: _scroll,
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
          itemCount: messages.length + (state.isWaiting ? 1 : 0),
          separatorBuilder: (_, __) => const SizedBox(height: 14),
          itemBuilder: (context, index) {
            if (index == messages.length) return const TypingIndicator();
            final message = messages[index];
            return ChatBubble(
              message: message.message,
              isUser: message.role == 'user',
              timestamp: message.timestamp,
            );
          },
        ),
      ),
    );
  }

  Widget _buildWelcome(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final suggestions = [
      (Icons.map_outlined, l10n.chatbotSuggestion1),
      (Icons.museum_outlined, l10n.chatbotSuggestion2),
      (Icons.beach_access_outlined, l10n.chatbotSuggestion3),
      (Icons.restaurant_rounded, l10n.chatbotSuggestion4),
      (Icons.savings_outlined, l10n.chatbotSuggestion5),
      (Icons.wb_sunny_outlined, l10n.chatbotSuggestion6),
      (Icons.child_care_rounded, l10n.chatbotSuggestion7),
      (Icons.backpack_outlined, l10n.chatbotSuggestion8),
      (Icons.explore_outlined, l10n.chatbotSuggestion9),
    ]..shuffle(Random(_seed));

    return SingleChildScrollView(
      child: PageWidth(
        maxWidth: 480,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            children: [
              const ExcludeSemantics(child: AnisAvatar(size: 132)),
              const SizedBox(height: 16),
              Text(
                l10n.chatbotWelcome,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 4),
              Text(
                l10n.chatbotHelp,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 20),
              for (final (icon, text) in suggestions.take(_suggestionsShown))
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: ListTile(
                      leading: Icon(icon, color: theme.colorScheme.primary),
                      title: Text(text, style: theme.textTheme.bodyLarge),
                      onTap: () =>
                          context.read<ChatBotCubit>().sendMessage(text),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Stands under a question that got no answer.
class _UnansweredNote extends StatelessWidget {
  const _UnansweredNote({required this.error, required this.onRetry});

  final String error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.error;
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 12, 4),
        child: Row(
          children: [
            Icon(Icons.error_outline, color: color, size: 20),
            const SizedBox(width: 8),
            Expanded(child: Text(error, style: TextStyle(color: color))),
            TextButton(
              onPressed: onRetry,
              child: Text(context.l10n.commonTryAgain),
            ),
          ],
        ),
      ),
    );
  }
}
