import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rahhala_app/core/errors/exceptions.dart';
import 'package:rahhala_app/features/chatbot/domain/entities/chat_message.dart';
import 'package:rahhala_app/features/chatbot/domain/usecases/create_context_usecase.dart';
import 'package:rahhala_app/features/chatbot/domain/usecases/discard_context_usecase.dart';
import 'package:rahhala_app/features/chatbot/domain/usecases/send_message_usecase.dart';
import 'package:rahhala_app/features/chatbot/presentation/cubit/chat_bot_state.dart';

/// Holds the conversation with ANIS. It lives as long as the session, so the
/// conversation survives leaving the screen.
class ChatBotCubit extends Cubit<ChatBotState> {
  ChatBotCubit({
    required this.sendMessageUseCase,
    required this.createContextUseCase,
    required this.discardContextUseCase,
  }) : super(const ChatBotState());

  /// Older messages are not sent again with every question.
  static const _historyLimit = 20;

  final SendMessageUseCase sendMessageUseCase;
  final CreateContextUseCase createContextUseCase;
  final DiscardContextUseCase discardContextUseCase;

  String? _contextId;

  /// Grows when the conversation is cleared. An answer to an older question
  /// must not appear in the next conversation, or for the next person.
  int _conversation = 0;

  bool _isCurrent(int conversation) =>
      !isClosed && conversation == _conversation;

  /// Asks the server for a conversation. ANIS answers without one too, so a
  /// failure is not worth a message.
  Future<void> initializeContext() async {
    if (_contextId != null) return;
    final conversation = _conversation;
    final result = await createContextUseCase();
    if (!_isCurrent(conversation)) return;
    result.fold((_) {}, (context) => _contextId = context.contextId);
  }

  Future<void> sendMessage(String message) async {
    final text = message.trim();
    if (text.isEmpty || state.isWaiting) return;
    emit(
      ChatBotState(
        messages: [
          ...state.messages,
          ChatMessage(role: 'user', message: text, timestamp: DateTime.now()),
        ],
      ),
    );
    await _askForAnswer();
  }

  /// Sends the last question again after it got no answer.
  Future<void> retry() async {
    if (state.isWaiting || state.error == null) return;
    await _askForAnswer();
  }

  Future<void> _askForAnswer() async {
    final conversation = _conversation;
    final messages = state.messages;
    final earlier = messages.length - 1;
    emit(ChatBotState(messages: messages, isWaiting: true));

    String? answer;
    String? error;
    try {
      final result = await sendMessageUseCase(
        message: messages.last.message,
        contextId: _contextId,
        // The question itself is the prompt and does not belong here.
        conversationHistory: messages.sublist(
          earlier > _historyLimit ? earlier - _historyLimit : 0,
          earlier,
        ),
      );
      result.fold(
        (failure) => error = failure.message,
        (response) => answer = response,
      );
    } catch (e) {
      error = failureFromError(e).message;
    }
    if (!_isCurrent(conversation)) return;

    emit(
      ChatBotState(
        messages: [
          ...messages,
          if (answer case final answer?)
            ChatMessage(
              role: 'assistant',
              message: answer,
              timestamp: DateTime.now(),
            ),
        ],
        error: error,
      ),
    );
  }

  /// Clears the conversation on this phone.
  void clearConversation() {
    _conversation++;
    _contextId = null;
    emit(const ChatBotState());
  }

  /// Clears the conversation here and on the server.
  Future<void> discardContext() async {
    final contextId = _contextId;
    clearConversation();
    if (contextId != null) await discardContextUseCase(contextId: contextId);
  }
}
