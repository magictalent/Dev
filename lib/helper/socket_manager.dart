// ignore: library_prefixes
import 'package:socket_io_client/socket_io_client.dart' as io_socket;
import 'constant.dart';

class SocketManager {
  static final SocketManager _instance = SocketManager._internal();
  late io_socket.Socket socket;
  late String token;
  late bool isEnglish;
  bool hasSentLanguageStatus = false;
  factory SocketManager() {
    // _instance.store = store;
    return _instance;
  }

  SocketManager._internal();
  Function? onNewMessage;
  void sendMessage(String message, bool isEnglish) {
    socket.emit('user_message_advanced', {
      'text': message,
      'is_voice': false,
      'token': token,
      'isEnglish': isEnglish
    });
  }

  void endSession() {
    socket.emit('end_session', {
      'token': token,
    });
    // socket.emit('leave_chat');
    print("Disconnecting socket...");
    socket.disconnect();
    socket.dispose();
  }

  void emitUpgradeSubscription({required String userId}) {
    socket.emit('upgrade_subscription', {
      'user_id': userId,
      'token': token,
    });
  }

  void setOnSubscriptionUpgraded(Function(dynamic) callback) {
    socket.on('subscription_upgraded', callback);
  }

  void removeOnSubscriptionUpgraded(Function(dynamic) callback) {
    socket.off('subscription_upgraded', callback);
  }

  void initializeSocket(String token, isEnglish, onNewMessage) {
    try {
      this.token = token;
      this.isEnglish = isEnglish;
      this.onNewMessage = onNewMessage;
      hasSentLanguageStatus = false;
      socket = io_socket.io('${Constants.serverUrl}', <String, dynamic>{
        'transports': ['websocket'],
        'autoConnect': false,
        'auth': {'token': 'Bearer $token'},
        'reconnection': true,
        'reconnectionAttempts': 5,
        'reconnectionDelay': 1000,
        // 'path': '/app-socket.io'
      });

      socket.onConnect((_) {
        print('Connected to socket');
        // socket.emit('language_status', {'isEnglish': isEnglish, 'token': token});
      });

      socket.on('waiting_for_language', (_) {
        if (!hasSentLanguageStatus) {
          print('Sending language_status...');
          socket.emit(
              'language_status', {'isEnglish': isEnglish, 'token': token});
          hasSentLanguageStatus = true;
        }
      });

      // Listen for disconnection
      socket.on('disconnect', (_) {
        print('Disconnected from socket');
        closeSocket();
      });

      // Listen for errors
      socket.on('connect_error', (error) {
        print('Connection Error: $error');
        closeSocket();
      });

      socket.on('session_ended', (error) {
        print('Session ended: $error');
        closeSocket();
      });

      socket.on('session_error', (error) {
        print('Session Error: $error');
        closeSocket();
      });

      socket.on('ai_response', (data) {
        print('Ai response: $data');
        this.onNewMessage!(data);
      });

      // Listen for any other events
      socket.on('first_notification', (data) {
        print('Event received: $data');
        this.onNewMessage!({'response': data['notification']});
      });

      socket.connect();
    } catch (err) {
      print(err);
    }
  }

  void closeSocket() {
    socket.disconnect();
    socket.dispose();
  }
}
