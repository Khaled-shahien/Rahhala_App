import 'package:dartz/dartz.dart';
import 'package:rahhala_app/core/errors/exceptions.dart';
import 'package:rahhala_app/core/errors/failures.dart';
import 'package:rahhala_app/core/localization/app_messages.dart';
import 'package:rahhala_app/core/utils/json_readers.dart';
import 'package:rahhala_app/features/chatbot/data/sources/chat_bot_api_service.dart';
import 'package:rahhala_app/features/chatbot/domain/entities/chat_context.dart';
import 'package:rahhala_app/features/chatbot/domain/entities/chat_message.dart';
import 'package:rahhala_app/features/chatbot/domain/repositories/chat_bot_repository.dart';

class ChatBotRepositoryImpl implements ChatBotRepository {
  ChatBotRepositoryImpl({required this.apiService});

  final ChatBotApiService apiService;

  @override
  Future<Either<Failure, String>> sendMessage({
    required String message,
    String? contextId,
    List<ChatMessage>? conversationHistory,
  }) =>
      _call(
        () => apiService.sendMessage(
          message: message,
          contextId: contextId,
          conversationHistory: conversationHistory,
        ),
        (response) {
          final text = readString(readMap(response['result'])['response']);
          return text.trim().isEmpty ? null : text;
        },
      );

  @override
  Future<Either<Failure, ChatContext>> createContext({
    Map<String, dynamic>? items,
  }) =>
      _call(
        () => apiService.createContext(items: items),
        (response) {
          final id = readString(readMap(response['result'])['contextId']);
          return id.isEmpty
              ? null
              : ChatContext(contextId: id, createdAt: DateTime.now());
        },
      );

  @override
  Future<Either<Failure, bool>> discardContext({required String contextId}) =>
      _call(
        () => apiService.discardContext(contextId: contextId),
        (_) => true,
      );

  /// Runs [request] and takes the answer out of it with [read], which returns
  /// null when the answer is not there.
  Future<Either<Failure, T>> _call<T extends Object>(
    Future<Map<String, dynamic>> Function() request,
    T? Function(Map<String, dynamic> response) read,
  ) async {
    try {
      final response = await request();
      if (!readBool(response['success'], fallback: true)) {
        final reason = readOptionalString(response['message']) ??
            readOptionalString(response['Message']) ??
            readOptionalString(response['error']);
        return Left(
          ServerFailure(message: reason ?? AppMessages.current.errorUnknown),
        );
      }
      final value = read(response);
      if (value != null) return Right(value);
      return Left(
        ServerFailure(
          message: AppMessages.current.errorParsing,
          type: FailureType.parsing,
        ),
      );
    } catch (e) {
      return Left(failureFromError(e));
    }
  }
}
