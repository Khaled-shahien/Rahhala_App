import 'package:equatable/equatable.dart';

class ChatContext extends Equatable {
  final String contextId;
  final String? title;
  final DateTime createdAt;

  const ChatContext({
    required this.contextId,
    this.title,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [contextId, title, createdAt];
}
