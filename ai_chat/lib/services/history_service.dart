// services/history_service.dart
import 'dart:math';
import '../models/chat_history.dart';

class HistoryService {
  // Instead of SharedPreferences, use in-memory storage
  static List<ChatHistory> _histories = [];

  // Save chat history (in-memory)
  static Future<void> saveHistory(ChatHistory history) async {
    // Check if history already exists
    final existingIndex = _histories.indexWhere((h) => h.id == history.id);

    if (existingIndex != -1) {
      _histories[existingIndex] = history;
    } else {
      _histories.add(history);
    }
  }

  // Load all chat histories
  static Future<List<ChatHistory>> loadAllHistories() async {
    // Return a copy to prevent external modification
    return List.from(_histories);
  }

  // Load histories for specific persona
  static Future<List<ChatHistory>> loadHistoriesForPersona(String personaId) async {
    final filtered = _histories.where((history) => history.personaId == personaId).toList();
    return filtered.reversed.toList(); // Most recent first
  }

  // Delete a chat history
  static Future<void> deleteHistory(String historyId) async {
    _histories.removeWhere((h) => h.id == historyId);
  }

  // Clear all histories
  static Future<void> clearAllHistories() async {
    _histories.clear();
  }

  // Generate a unique ID for new history
  static String generateId() {
    final random = Random();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final randomNum = random.nextInt(1000000);
    return 'chat_${timestamp}_${randomNum}';
  }

  // Get history by ID
  static Future<ChatHistory?> getHistoryById(String historyId) async {
    try {
      return _histories.firstWhere((history) => history.id == historyId);
    } catch (e) {
      return null;
    }
  }

  // Get total number of histories
  static Future<int> getTotalHistoriesCount() async {
    return _histories.length;
  }

  // Initialize with sample data (optional)
  static void initializeWithSampleData() {
    // You can add sample chat histories here if needed
  }
}