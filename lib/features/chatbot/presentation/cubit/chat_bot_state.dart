import 'package:equatable/equatable.dart';
import 'package:rahhala_app/features/chatbot/domain/entities/chat_message.dart';

class ChatBotState extends Equatable {
  const ChatBotState({
    this.messages = const [],
    this.isWaiting = false,
    this.error,
  });

  final List<ChatMessage> messages;

  /// Whether the last question is on its way.
  final bool isWaiting;

  /// Why the last question got no answer. The question stays in [messages],
  /// so that it can be sent again.
  final String? error;

  @override
  List<Object?> get props => [messages, isWaiting, error];
}
