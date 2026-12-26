import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rahhala_app/core/errors/failures.dart';
import 'package:rahhala_app/features/chatbot/domain/entities/chat_context.dart';
import 'package:rahhala_app/features/chatbot/domain/entities/chat_message.dart';
import 'package:rahhala_app/features/chatbot/domain/repositories/chat_bot_repository.dart';
import 'package:rahhala_app/features/chatbot/domain/usecases/create_context_usecase.dart';
import 'package:rahhala_app/features/chatbot/domain/usecases/discard_context_usecase.dart';
import 'package:rahhala_app/features/chatbot/domain/usecases/send_message_usecase.dart';
import 'package:rahhala_app/features/chatbot/presentation/cubit/chat_bot_cubit.dart';
import 'package:rahhala_app/features/chatbot/presentation/cubit/chat_bot_state.dart';

class _MockRepository extends Mock implements ChatBotRepository {}

void main() {
  late _MockRepository repository;
  late ChatBotCubit cubit;

  setUp(() {
    repository = _MockRepository();
    cubit = ChatBotCubit(
      sendMessageUseCase: SendMessageUseCase(repository),
      createContextUseCase: CreateContextUseCase(repository),
      discardContextUseCase: DiscardContextUseCase(repository),
    );
  });

  tearDown(() => cubit.close());

  void answerWith(Future<Either<Failure, String>> Function() answer) {
    when(
      () => repository.sendMessage(
        message: any(named: 'message'),
        contextId: any(named: 'contextId'),
        conversationHistory: any(named: 'conversationHistory'),
      ),
    ).thenAnswer((_) => answer());
  }

  List<ChatMessage> lastHistory() => verify(
        () => repository.sendMessage(
          message: any(named: 'message'),
          contextId: any(named: 'contextId'),
          conversationHistory: captureAny(named: 'conversationHistory'),
        ),
      ).captured.last as List<ChatMessage>;

  List<String> texts() =>
      cubit.state.messages.map((message) => message.message).toList();

  test('a question is not sent twice in the same request', () async {
    answerWith(() async => const Right('Go in winter.'));
    await cubit.sendMessage('When is Luxor nice?');
    expect(lastHistory(), isEmpty);

    await cubit.sendMessage('And Siwa?');
    expect(
      lastHistory().map((message) => message.message),
      ['When is Luxor nice?', 'Go in winter.'],
    );
  });

  test('a long conversation sends only its last part', () async {
    answerWith(() async => const Right('ok'));
    for (var i = 0; i < 15; i++) {
      await cubit.sendMessage('question $i');
    }
    final history = lastHistory();
    expect(history, hasLength(20));
    expect(history.last.message, 'ok');
    expect(history.first.message, 'question 4');
  });

  test('a question without an answer stays and can be sent again', () async {
    answerWith(() async => const Left(ServerFailure(message: 'offline')));
    await cubit.sendMessage('Hello');
    expect(texts(), ['Hello']);
    expect(cubit.state.error, 'offline');

    answerWith(() async => const Right('Hi'));
    await cubit.retry();
    expect(texts(), ['Hello', 'Hi']);
    expect(cubit.state.error, isNull);
    await cubit.retry();
    expect(texts(), ['Hello', 'Hi']);
  });

  test('an answer after the conversation was cleared is dropped', () async {
    final answer = Completer<Either<Failure, String>>();
    answerWith(() => answer.future);
    final sending = cubit.sendMessage('Private question');
    cubit.clearConversation();
    answer.complete(const Right('Private answer'));
    await sending;
    expect(cubit.state, const ChatBotState());
  });

  test('a failure after the conversation was cleared does not throw', () async {
    final answer = Completer<Either<Failure, String>>();
    answerWith(() => answer.future);
    final sending = cubit.sendMessage('Question');
    cubit.clearConversation();
    answer.complete(const Left(ServerFailure(message: 'late')));
    await sending;
    expect(cubit.state, const ChatBotState());
  });

  test('a second press while waiting does nothing', () async {
    final answer = Completer<Either<Failure, String>>();
    answerWith(() => answer.future);
    final sending = cubit.sendMessage('One');
    await cubit.sendMessage('Two');
    answer.complete(const Right('Answer'));
    await sending;
    expect(texts(), ['One', 'Answer']);
  });

  test('works without a conversation on the server', () async {
    when(() => repository.createContext(items: any(named: 'items')))
        .thenAnswer((_) async => const Left(ServerFailure(message: 'down')));
    await cubit.initializeContext();
    expect(cubit.state, const ChatBotState());
  });

  test('a conversation created for the previous person is not used', () async {
    final context = Completer<Either<Failure, ChatContext>>();
    when(() => repository.createContext(items: any(named: 'items')))
        .thenAnswer((_) => context.future);
    answerWith(() async => const Right('Hi'));
    final creating = cubit.initializeContext();
    cubit.clearConversation();
    context.complete(
      Right(ChatContext(contextId: 'old', createdAt: DateTime(2026))),
    );
    await creating;
    await cubit.sendMessage('Hello');
    verify(
      () => repository.sendMessage(
        message: 'Hello',
        contextId: null,
        conversationHistory: any(named: 'conversationHistory'),
      ),
    ).called(1);
  });
}
