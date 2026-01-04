import 'package:crm_flutter_app/features/chat/model/chat_message_model.dart';

abstract class ChatState {}

class ChatInitial extends ChatState {}

class ChatLoading extends ChatState {}

class ChatLoaded extends ChatState {
  final List<ChatMessage> messages;
  final int currentUserId;
  ChatLoaded(this.messages, this.currentUserId);
}
