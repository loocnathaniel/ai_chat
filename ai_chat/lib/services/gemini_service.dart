// services/gemini_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/chat_message.dart';
import '../models/ai_persona.dart';

class GeminiService {
  static const String apiKey = 'AIzaSyDu5GbDocuMPS69yOIPtoEoGD2XV_xsThE';
  static const String apiUrl = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent';

  // 🔥 SINGLE MESSAGE WITH PERSONA
  static Future<String> sendPersonaMessage(
      String userMessage,
      AIPersona persona,
      ) async {
    try {
      // Create the system prompt with persona details
      final systemPrompt = """
You are ${persona.name}, ${persona.description}.
Your personality: ${persona.personality}
Your specialty: ${persona.specialty}
${persona.systemPrompt}

Always respond in character as ${persona.name}. Use your avatar ${persona.avatar} appropriately in responses when natural.
Now respond to the user's message.
""";

      final response = await http.post(
        Uri.parse('$apiUrl?key=$apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'role': 'user',
              'parts': [{
                'text': '$systemPrompt\n\nUser: $userMessage'
              }]
            }
          ],
          'generationConfig': {
            'temperature': 0.7,
            'topK': 1,
            'topP': 1,
            'maxOutputTokens': 2048,
          }
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final text = data['candidates'][0]['content']['parts'][0]['text'];
        return text.trim();
      } else {
        return 'Error: ${response.statusCode} - ${response.body}';
      }
    } catch (e) {
      return 'Network Error: $e';
    }
  }

  // 🔥 MULTI-TURN API CALL (BACKUP - for future use)
  static Future<String> sendMultiTurnMessage(
      List<ChatMessage> conversationHistory,
      String newUserMessage,
      ) async {
    try {
      final List<Map<String, dynamic>> contents = [];

      // Add all messages from history
      for (var msg in conversationHistory) {
        contents.add({
          'role': msg.role,
          'parts': [{'text': msg.text}],
        });
      }

      // Add new user message
      contents.add({
        'role': 'user',
        'parts': [{'text': newUserMessage}],
      });

      final response = await http.post(
        Uri.parse('$apiUrl?key=$apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': contents,
          'generationConfig': {
            'temperature': 0.7,
            'topK': 1,
            'topP': 1,
            'maxOutputTokens': 2048,
          }
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['candidates'][0]['content']['parts'][0]['text'];
      } else {
        return 'Error: ${response.statusCode}';
      }
    } catch (e) {
      return 'Network Error: $e';
    }
  }
}