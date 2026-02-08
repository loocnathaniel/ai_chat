// models/chat_history.dart
import 'package:flutter/material.dart';
import 'chat_message.dart';
import 'ai_persona.dart';

class ChatHistory {
  final String id;
  final String personaId;
  final String title;
  final DateTime createdAt;
  final DateTime? lastUpdated;
  final List<ChatMessage> messages;
  final int messageCount;

  ChatHistory({
    required this.id,
    required this.personaId,
    required this.title,
    required this.createdAt,
    this.lastUpdated,
    required this.messages,
  }) : messageCount = messages.length;

  // Helper to get first user message as preview
  String get preview {
    for (var msg in messages) {
      if (msg.isUserMessage) {
        if (msg.text.length > 30) {
          return msg.text.substring(0, 30) + "...";
        }
        return msg.text;
      }
    }
    return "New chat";
  }

  // Format date for display
  String get formattedDate {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(Duration(days: 1));
    final chatDate = DateTime(createdAt.year, createdAt.month, createdAt.day);

    if (chatDate == today) {
      return "Today";
    } else if (chatDate == yesterday) {
      return "Yesterday";
    } else {
      return "${createdAt.month}/${createdAt.day}/${createdAt.year.toString().substring(2)}";
    }
  }

  String get formattedTime {
    return "${createdAt.hour.toString().padLeft(2, '0')}:${createdAt.minute.toString().padLeft(2, '0')}";
  }
}