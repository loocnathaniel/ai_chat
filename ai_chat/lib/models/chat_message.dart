// models/chat_message.dart
import './ai_persona.dart';

class ChatMessage {
  final String text;
  final String role; // "user" or "model" (Gemini format)
  final DateTime timestamp;
  final AIPersona? persona;
  final bool isSystemMessage;

  ChatMessage({
    required this.text,
    required this.role,
    required this.timestamp,
    this.persona,
    this.isSystemMessage = false,
  });

  // Helper: Is this a user message?
  bool get isUserMessage => role == "user";

  // Helper: Is this an AI message?
  bool get isAIMessage => role == "model";
}