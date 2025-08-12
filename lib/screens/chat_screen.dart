
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:offline_chat/models/message_model.dart';


class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  late Box<MessageModel> _messageBox;

  final List<String> dummyReplies = [
    "Hello!",
    "How are you?",
    "Nice to meet you.",
    "That's interesting!",
    "Tell me more.",
  ];

  @override
  void initState() {
    super.initState();
    _messageBox = Hive.box<MessageModel>('messages');
  }

  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    _addMessage(text, true);
    _controller.clear();

    // Dummy reply after a short delay
    Future.delayed(const Duration(seconds: 1), () {
      final reply = dummyReplies[Random().nextInt(dummyReplies.length)];
      _addMessage(reply, false);
    });
  }

  void _addMessage(String text, bool isUser) {
    _messageBox.add(MessageModel(
      text: text,
      isUser: isUser,
      timestamp: DateTime.now(),
    ));
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _getDateLabel(DateTime date) {
    final now = DateTime.now();
    if (DateUtils.isSameDay(date, now)) return "Today";
    if (DateUtils.isSameDay(date, now.subtract(const Duration(days: 1)))) {
      return "Yesterday";
    }
    return DateFormat.yMMMd().format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Offline Chat")),
      body: Column(
        children: [
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: _messageBox.listenable(),
              builder: (context, Box<MessageModel> box, _) {
                final messages = box.values.toList();
                if (messages.isEmpty) {
                  return const Center(child: Text("Start a conversation"));
                }

                
                List<Widget> chatWidgets = [];
                DateTime? lastDate;

                for (var msg in messages) {
                  final msgDate = DateTime(msg.timestamp.year, msg.timestamp.month, msg.timestamp.day);
                  if (lastDate == null || msgDate != lastDate) {
                    chatWidgets.add(
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                            _getDateLabel(msg.timestamp),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    );
                    lastDate = msgDate;
                  }

                  chatWidgets.add(_buildMessageBubble(msg));
                }

                return ListView(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(8),
                  children: chatWidgets,
                );
              },
            ),
          ),
          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(MessageModel msg) {
    final time = DateFormat.Hm().format(msg.timestamp);
    return Align(
      alignment: msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: msg.isUser ? Colors.blue[300] : Colors.grey[300],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment:
              msg.isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(msg.text),
            const SizedBox(height: 4),
            Text(
              time,
              style: TextStyle(fontSize: 10, color: Colors.grey[700]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputArea() {
    return SafeArea(
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              decoration: const InputDecoration(
                hintText: "Type a message",
                border: OutlineInputBorder(),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.send),
            onPressed: _sendMessage,
          ),
        ],
      ),
    );
  }
}
