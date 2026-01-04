import 'package:crm_flutter_app/features/chat/model/chat_message_model.dart';

enum ChatEntityType { customer, lead, contact, opportunity, order }

abstract class ChatEvent {}

class ConnectChat extends ChatEvent {
  final int entityId;
  final ChatEntityType entityType;
  final int currentUserId;
  final String currentUserName;
  ConnectChat({
    required this.entityId,
    required this.entityType,
    required this.currentUserId,
    required this.currentUserName,
  });
}

class SendMessage extends ChatEvent {
  final String content;
  SendMessage(this.content);
}

class AddNewMessage extends ChatEvent {
  // Event nội bộ khi nhận socket
  final ChatMessage message;
  AddNewMessage(this.message);
}

class DisposeChat extends ChatEvent {}
