import 'package:flutter/material.dart';
import '../models/chat.dart';

class ChatProvider extends ChangeNotifier {
  final List<ChatThread> _threads = [];

  List<ChatThread> get threads => List.unmodifiable(_threads);

  List<ChatThread> get teamChats =>
      _threads.where((t) => t.isGroup).toList();

  List<ChatThread> get directChats =>
      _threads.where((t) => !t.isGroup).toList();

  ChatProvider() {
    _loadMockData();
  }

  void _loadMockData() {
    _threads.addAll([
      ChatThread(
        id: 't1',
        name: 'Team Phoenix 🔥',
        isGroup: true,
        unreadCount: 3,
        messages: [
          ChatMessage(
            id: 'm1',
            text: 'Let\'s sync up before the deadline!',
            isFromMe: false,
            timestamp: DateTime.now().subtract(const Duration(minutes: 2)),
          ),
        ],
      ),
      ChatThread(
        id: 't2',
        name: 'Team CodeWave 🌊',
        isGroup: true,
        unreadCount: 0,
        messages: [
          ChatMessage(
            id: 'm2',
            text: 'I\'ll handle the API integration',
            isFromMe: true,
            timestamp: DateTime.now().subtract(const Duration(hours: 1)),
          ),
        ],
      ),
      ChatThread(
        id: 't3',
        name: 'Team Orbit',
        isGroup: true,
        unreadCount: 0,
        messages: [
          ChatMessage(
            id: 'm3',
            text: 'Can someone review the pitch deck?',
            isFromMe: false,
            timestamp: DateTime.now().subtract(const Duration(days: 1)),
          ),
        ],
      ),
      ChatThread(
        id: 'd1',
        name: 'Aarav Singh',
        isGroup: false,
        unreadCount: 1,
        messages: [
          ChatMessage(
            id: 'm4',
            text: 'Hey, want to join our team?',
            isFromMe: false,
            timestamp: DateTime.now().subtract(const Duration(seconds: 30)),
          ),
        ],
      ),
      ChatThread(
        id: 'd2',
        name: 'Priya Mehta',
        isGroup: false,
        unreadCount: 0,
        messages: [
          ChatMessage(
            id: 'm5',
            text: 'Finished the UI mockups!',
            isFromMe: false,
            timestamp: DateTime.now().subtract(const Duration(hours: 3)),
          ),
        ],
      ),
    ]);
    notifyListeners();
  }

  void sendMessage(String threadId, String text) {
    if (text.trim().isEmpty) return;

    final threadIndex = _threads.indexWhere((t) => t.id == threadId);
    if (threadIndex != -1) {
      final thread = _threads[threadIndex];
      thread.messages.add(
        ChatMessage(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          text: text,
          isFromMe: true,
          timestamp: DateTime.now(),
        ),
      );
      // Move thread to top
      _threads.removeAt(threadIndex);
      _threads.insert(0, thread);
      notifyListeners();
    }
  }

  void markAsRead(String threadId) {
    final threadIndex = _threads.indexWhere((t) => t.id == threadId);
    if (threadIndex != -1 && _threads[threadIndex].unreadCount > 0) {
      final old = _threads[threadIndex];
      _threads[threadIndex] = ChatThread(
        id: old.id,
        name: old.name,
        isGroup: old.isGroup,
        messages: old.messages,
        unreadCount: 0,
      );
      notifyListeners();
    }
  }
}
