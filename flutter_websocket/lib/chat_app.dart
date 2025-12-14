import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_websocket/services/local_notification.dart';
import 'package:web_socket_client/web_socket_client.dart';

class ChatApp extends StatefulWidget {
  const ChatApp({super.key});

  @override
  State<ChatApp> createState() => _ChatAppState();
}

class _ChatAppState extends State<ChatApp> {
  late WebSocket _webSocket;
  late TextEditingController _controller;
  List<_MessagesData> _messages = [];
  // final String _serverUrl = 'wss://echo.websocket.org';
  final String _serverUrl = 'ws://192.168.1.7:8080/ws';
  final myId = DateTime.now().millisecondsSinceEpoch.toString();
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _connectWebSocket();
  }

  void _connectWebSocket() async {
    try {
      _webSocket = WebSocket(Uri.parse(_serverUrl));

      // 📡 STATUS KONEKSI
      _webSocket.connection.listen((state) {
        print('Connection state: $state');
      });

      // 📥 PESAN MASUK
      _webSocket.messages.listen((message) {
        // if (_isSending) {
        //   _isSending = false;
        //   return; // skip notif untuk pesan sendiri
        // }

        final decoded = jsonDecode(message.toString());

        final senderId = decoded['senderId'];
        final text = decoded['message'];

        final isMe = senderId == myId;

        if (isMe) return; // skip pesan sendiri

        setState(() {
          _messages.add(_MessagesData(text, false));
        });

        // trigger local notification for incoming message
        localNotification.showNotification(
          id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
          title: 'New Message',
          body: text,
          channelId: 'chat_messages',
          channelName: 'Chat Messages',
          channelDescription: 'Notifications for new chat messages',
        );
      });
    } catch (e) {
      debugPrint('Failed to connect: $e');
    }
  }

  @override
  void dispose() {
    _webSocket.close();
    _controller.dispose();
    super.dispose();
  }

  // 📤 KIRIM PESAN
  void sendMessage() {
    if (_controller.text.isNotEmpty) {
      _isSending = true;
      final text = _controller.text;

      final data = {'senderId': myId, 'message': text};

      _webSocket.send(jsonEncode(data));

      setState(() {
        _messages.add(_MessagesData(text, true));
      });

      _controller.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("WebSocket Chat (websocket_client)")),
      body: Column(
        children: [
          // CHAT LIST
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                return Container(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  alignment: _messages[index].isSentByMe
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  decoration: BoxDecoration(
                    color: _messages[index].isSentByMe
                        ? Colors.blue[100]
                        : Colors.grey[300],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _messages[index].message,

                    textAlign: _messages[index].isSentByMe
                        ? TextAlign.end
                        : TextAlign.start,
                  ),
                );
              },
            ),
          ),

          // INPUT
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: "Tulis pesan...",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MessagesData {
  final String message;
  final bool isSentByMe;
  _MessagesData(this.message, this.isSentByMe);
}
