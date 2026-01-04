import 'dart:convert';
import 'package:crm_flutter_app/features/chat/bloc/chat_event.dart';
import 'package:crm_flutter_app/features/chat/bloc/chat_state.dart';
import 'package:crm_flutter_app/features/chat/model/chat_message_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:socket_io_client/socket_io_client.dart' as IO;

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  late IO.Socket _socket;
  final String baseUrl; // Ví dụ: 'http://192.168.1.12:8000'
  int? _currentUserId;
  String? _currentUserName;
  ChatEntityType? _entityType;
  int? _entityId;
  final String token;

  ChatBloc({required this.baseUrl, required this.token})
    : super(ChatInitial()) {
    on<ConnectChat>(_onConnectChat);
    on<SendMessage>(_onSendMessage);
    on<AddNewMessage>((event, emit) {
      if (state is ChatLoaded) {
        final currentMessages = List<ChatMessage>.from(
          (state as ChatLoaded).messages,
        );
        currentMessages.add(event.message);
        emit(ChatLoaded(currentMessages, _currentUserId!));
      }
    });
    on<DisposeChat>((event, emit) {
      _socket.disconnect();
      _socket.dispose();
    });
  }

  Future<void> _onConnectChat(
    ConnectChat event,
    Emitter<ChatState> emit,
  ) async {
    emit(ChatLoading());
    _entityId = event.entityId;
    _entityType = event.entityType;
    _currentUserId = event.currentUserId;
    _currentUserName = event.currentUserName;

    try {
      String endpoint = '';
      String typeString = ''; // Dùng cho socket

      switch (_entityType!) {
        case ChatEntityType.customer:
          endpoint = 'customers';
          typeString = 'customer';
          break;
        case ChatEntityType.lead:
          endpoint = 'leads';
          typeString = 'lead';
          break;
        case ChatEntityType.contact:
          endpoint = 'contacts';
          typeString = 'contact';
          break;
        case ChatEntityType.opportunity:
          endpoint = 'opportunities';
          typeString = 'opportunity';
          break;
        case ChatEntityType.order:
          endpoint = 'orders';
          typeString = 'order';
          break;
      }

      // 1. Load lịch sử tin nhắn từ API
      final uri = Uri.parse('$baseUrl/api/$endpoint/$_entityId/notes');
      // Thêm header Authorization nếu cần
      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          // ✅ GỬI KÈM TOKEN ĐỂ QUA ĐƯỢC MIDDLEWARE PROTECT
          'Authorization': 'Bearer $token',
        },
      );

      List<ChatMessage> history = [];
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        history = data.map((e) => ChatMessage.fromJson(e)).toList();
      } else {
        print('❌ Lỗi tải lịch sử: ${response.statusCode} - ${response.body}');
        // Nếu lỗi 401/403/500 thì lịch sử sẽ rỗng, nhưng vẫn cho kết nối socket
      }

      // 2. Kết nối Socket
      _socket = IO.io(
        baseUrl,
        IO.OptionBuilder()
            .setTransports(['websocket'])
            .disableAutoConnect()
            .build(),
      );

      _socket.connect();

      _socket.onConnect((_) {
        print('✅ Socket connected');
        _socket.emit('join_room', '${typeString}_$_entityId');
      });

      // Lắng nghe tin nhắn mới
      _socket.on('receive_message', (data) {
        add(AddNewMessage(ChatMessage.fromJson(data)));
      });

      emit(ChatLoaded(history, _currentUserId!));
    } catch (e) {
      print('Lỗi chat: $e');
    }
  }

  void _onSendMessage(SendMessage event, Emitter<ChatState> emit) {
    if (_socket.connected) {
      String typeString = _entityType.toString().split('.').last;
      _socket.emit('send_message', {
        'entityType': typeString, // 'lead', 'order'...
        'entityId': _entityId,
        'userId': _currentUserId,
        'senderName': _currentUserName,
        'content': event.content,
      });
    }
  }
}
