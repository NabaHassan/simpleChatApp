import 'package:flutter/material.dart';
import 'package:socket_io_client/socket_io_client.dart' as socket_io;
import 'package:logger/logger.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<String> messages = [];
  socket_io.Socket? socket;

  @override
  void initState() {
    super.initState();
    socket = socket_io.io(
      "http://192.168.100.144:3000",
      socket_io.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .build(),
    );
    socket?.connect();
    setupListners();
  }

  void setupListners() {
    socket?.onConnect((_) {
      Logger().i('✅ Connected to server');
    });

    socket?.onDisconnect((_) {
      Logger().i('❌ Disconnected from server');
    });

    socket?.onError((data) {
      Logger().e('⚠️ Error: $data');
    });

    socket?.on('message', (data) {
      Logger().i('📩 New message: $data');
      setState(() {
        messages.add("Server: $data");
      });
    });
  }

  void _sendMessage() {
    if (_controller.text.isEmpty) return;
    socket?.emit('message', _controller.text);
    setState(() {
      messages.add("Me: ${_controller.text}");
      _controller.clear();
    });
  }

  @override
  void dispose() {
    socket?.disconnect();
    socket?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chat')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              reverse: true, // latest messages at the bottom
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final msg = messages[messages.length - 1 - index];
                return Container(
                  width: double.infinity * .5,
                  padding: const EdgeInsets.symmetric(
                    vertical: 6,
                    horizontal: 12,
                  ),
                  margin: const EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade100,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(msg),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Type a message',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: _sendMessage,
                  color: Colors.blue,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
