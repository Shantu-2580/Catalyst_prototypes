
class ChatMessage {
  final String id;
  final String text;
  final bool isFromMe;
  final DateTime timestamp;

  ChatMessage({
    required this.id,
    required this.text,
    required this.isFromMe,
    required this.timestamp,
  });
}

class ChatThread {
  final String id;
  final String name;
  final bool isGroup;
  final int unreadCount;
  final List<ChatMessage> messages;

  ChatThread({
    required this.id,
    required this.name,
    required this.isGroup,
    this.unreadCount = 0,
    required this.messages,
  });

  String get preview => messages.isNotEmpty ? messages.last.text : 'No messages yet';
  String get time => messages.isNotEmpty ? _formatTime(messages.last.timestamp) : '';

  static String _formatTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    return '${diff.inDays}d ago';
  }
}
