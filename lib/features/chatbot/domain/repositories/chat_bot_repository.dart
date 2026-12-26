import 'package:dartz/dartz.dart';
import 'package:rahhala_app/core/errors/failures.dart';
import 'package:rahhala_app/features/chatbot/domain/entities/chat_context.dart';
import 'package:rahhala_app/features/chatbot/domain/entities/chat_message.dart';

abstract class ChatBotRepository {
  Future<Either<Failure, String>> sendMessage({
    required String message,
    String? contextId,
    List<ChatMessage>? conversationHistory,
  });

  Future<Either<Failure, ChatContext>> createContext({
    Map<String, dynamic>? items,
  });

  Future<Either<Failure, bool>> discardContext({required String contextId});
}
