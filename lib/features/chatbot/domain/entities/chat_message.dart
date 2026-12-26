import 'package:equatable/equatable.dart';

class ChatMessage extends Equatable {
  final String role; // 'user' or 'assistant'
  final String message;
  final DateTime? timestamp;

  const ChatMessage({
    required this.role,
    required this.message,
    this.timestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      'role': role,
      'message': message,
    };
  }

  @override
  List<Object?> get props => [role, message, timestamp];
}
