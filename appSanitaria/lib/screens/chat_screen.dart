import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ChatScreen extends StatefulWidget {
  final String conversationId; // e.g., booking or contract ID
  final String youLabel;
  final String otherLabel;

  const ChatScreen({
    Key? key,
    required this.conversationId,
    this.youLabel = 'You',
    this.otherLabel = 'Caregiver',
  }) : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  static const String _storagePrefix = 'chat_';

  final TextEditingController _messageController = TextEditingController();
  final List<_Message> _messages = [];
  bool _loading = true;

  final List<String> _quickMessages = const [
    'I will be late',
    'Please bring medication',
    'Can we reschedule?',
    'I have arrived',
  ];

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  Future<void> _loadMessages() async {
    setState(() => _loading = true);
    final prefs = await SharedPreferences.getInstance();
    final key = '$_storagePrefix${widget.conversationId}';
    final raw = prefs.getString(key);
    if (raw != null) {
      final list = (jsonDecode(raw) as List<dynamic>).cast<Map<String, dynamic>>();
      _messages
        ..clear()
        ..addAll(list.map((e) => _Message.fromJson(e)));
    }
    setState(() => _loading = false);
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_storagePrefix${widget.conversationId}';
    await prefs.setString(key, jsonEncode(_messages.map((e) => e.toJson()).toList()));
  }

  Future<void> _send({required bool fromYou, required String text}) async {
    if (text.trim().isEmpty) return;
    final msg = _Message(
      fromYou: fromYou,
      text: text.trim(),
      timestampMs: DateTime.now().millisecondsSinceEpoch,
    );
    setState(() {
      _messages.add(msg);
    });
    await _persist();
    _messageController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chat'),
      ),
      body: Column(
        children: [
          // Quick messages row
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              scrollDirection: Axis.horizontal,
              itemBuilder: (context, index) {
                final q = _quickMessages[index];
                return ActionChip(
                  label: Text(q),
                  onPressed: () => _send(fromYou: true, text: q),
                );
              },
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemCount: _quickMessages.length,
            ),
          ),

          const Divider(height: 1),

          // Messages list
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final m = _messages[index];
                      final isYou = m.fromYou;
                      final align = isYou ? CrossAxisAlignment.end : CrossAxisAlignment.start;
                      final color = isYou ? Theme.of(context).colorScheme.primary.withOpacity(0.12) : Colors.grey.shade200;
                      final label = isYou ? widget.youLabel : widget.otherLabel;
                      final time = DateTime.fromMillisecondsSinceEpoch(m.timestampMs);
                      final timeText = _formatTime(time);
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Column(
                          crossAxisAlignment: align,
                          children: [
                            Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                            const SizedBox(height: 2),
                            Container(
                              decoration: BoxDecoration(
                                color: color,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              child: Text(m.text),
                            ),
                            const SizedBox(height: 2),
                            Text(timeText, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                          ],
                        ),
                      );
                    },
                  ),
          ),

          // Composer
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      decoration: const InputDecoration(
                        hintText: 'Type a message',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      onSubmitted: (v) => _send(fromYou: true, text: v),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.send),
                    onPressed: () => _send(fromYou: true, text: _messageController.text),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime t) {
    final hh = t.hour.toString().padLeft(2, '0');
    final mm = t.minute.toString().padLeft(2, '0');
    return '${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')} $hh:$mm';
  }
}

class _Message {
  final bool fromYou;
  final String text;
  final int timestampMs;

  _Message({required this.fromYou, required this.text, required this.timestampMs});

  Map<String, dynamic> toJson() => {
        'fromYou': fromYou,
        'text': text,
        'timestampMs': timestampMs,
      };

  factory _Message.fromJson(Map<String, dynamic> json) => _Message(
        fromYou: json['fromYou'] as bool? ?? true,
        text: json['text'] as String? ?? '',
        timestampMs: json['timestampMs'] as int? ?? DateTime.now().millisecondsSinceEpoch,
      );
}


