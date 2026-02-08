import 'package:flutter/material.dart';
import '../models/chat_message.dart';
import '../models/ai_persona.dart';
import '../models/chat_history.dart';
import '../widgets/message_bubble.dart';
import '../services/gemini_service.dart';
import '../services/history_service.dart';

class MultiPersonaChatScreen extends StatefulWidget {
  final List<AIPersona> aiPersonas;
  final AIPersona? initialPersona;
  final ChatHistory? initialHistory;

  const MultiPersonaChatScreen({
    super.key,
    required this.aiPersonas,
    this.initialPersona,
    this.initialHistory,
  });

  @override
  State<MultiPersonaChatScreen> createState() =>
      _MultiPersonaChatScreenState();
}

class _MultiPersonaChatScreenState extends State<MultiPersonaChatScreen> {
  final List<ChatMessage> messages = [];
  final ScrollController scrollController = ScrollController();
  final TextEditingController _textController = TextEditingController();

  bool _isLoading = false;
  bool _showAIList = true;

  AIPersona? _selectedAI;
  String _currentTopic = '';
  /// Current chat history id; null when starting a new chat.
  String? _currentHistoryId;
  /// Title for current chat (when resuming from history we keep it).
  String? _currentHistoryTitle;
  DateTime? _currentHistoryCreatedAt;

  List<AIPersona> get aiPersonas => widget.aiPersonas;

  @override
  void initState() {
    super.initState();
    if (widget.initialPersona != null) {
      _selectedAI = widget.initialPersona;
      _currentTopic = widget.initialPersona!.specialty;
      _showAIList = false;
      if (widget.initialHistory != null) {
        _currentHistoryId = widget.initialHistory!.id;
        _currentHistoryTitle = widget.initialHistory!.title;
        _currentHistoryCreatedAt = widget.initialHistory!.createdAt;
        messages.addAll(widget.initialHistory!.messages);
      }
    }
  }

  void _saveCurrentHistory() {
    if (_selectedAI == null || messages.isEmpty) return;
    final title = _currentHistoryTitle ?? _previewTitle();
    final now = DateTime.now();
    final id = _currentHistoryId ?? HistoryService.generateId();
    if (_currentHistoryId == null) _currentHistoryId = id;
    if (_currentHistoryTitle == null) _currentHistoryTitle = title;
    final createdAt = _currentHistoryCreatedAt ?? now;
    final historyMessages = messages.where((m) => !m.isSystemMessage).toList();
    final history = ChatHistory(
      id: id,
      personaId: _selectedAI!.id,
      title: title,
      createdAt: createdAt,
      lastUpdated: now,
      messages: historyMessages,
    );
    HistoryService.saveHistory(history);
  }

  String _previewTitle() {
    for (var msg in messages) {
      if (msg.isUserMessage) {
        if (msg.text.length > 30) return msg.text.substring(0, 30) + '...';
        return msg.text;
      }
    }
    return 'New chat';
  }

  // ================= LOGIC =================

  void _selectAI(AIPersona persona) {
    setState(() {
      _selectedAI = persona;
      _currentTopic = persona.specialty;
      _showAIList = false;
      messages.clear();
      _currentHistoryId = null;
      _currentHistoryTitle = null;
      _currentHistoryCreatedAt = null;
    });
  }

  void _changeAI() {
    setState(() {
      _showAIList = true;
      _selectedAI = null;
      messages.clear();
      _currentHistoryId = null;
      _currentHistoryTitle = null;
      _currentHistoryCreatedAt = null;
    });
  }

  void _sendMessage() {
    final text = _textController.text.trim();
    if (text.isEmpty || _selectedAI == null || _isLoading) return;

    setState(() {
      messages.add(ChatMessage(
        text: text,
        role: 'user',
        timestamp: DateTime.now(),
      ));
    });

    _textController.clear();
    _scrollToBottom();
    _generateAIResponse(text, _selectedAI!);
  }

  void _generateAIResponse(String userText, AIPersona persona) {
    setState(() => _isLoading = true);

    messages.add(ChatMessage(
      text: "${persona.avatar} ${persona.name} is typing...",
      role: 'model',
      timestamp: DateTime.now(),
      isSystemMessage: true,
    ));

    _scrollToBottom();

    GeminiService.sendPersonaMessage(userText, persona).then((response) {
      setState(() {
        messages.removeWhere((m) => m.isSystemMessage);
        messages.add(ChatMessage(
          text: response,
          role: 'model',
          persona: persona,
          timestamp: DateTime.now(),
        ));
        _isLoading = false;
      });
      _saveCurrentHistory();
      _scrollToBottom();
    }).catchError((_) {
      setState(() {
        messages.removeWhere((m) => m.isSystemMessage);
        messages.add(ChatMessage(
          text: "⚠️ Unable to get response. Please try again.",
          role: 'model',
          persona: persona,
          timestamp: DateTime.now(),
        ));
        _isLoading = false;
      });
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Multi-Persona AI Chat'),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
      ),
      body: Column(
        children: [

          // ===== CURRENT AI HEADER =====
          if (_selectedAI != null)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    _selectedAI!.color.withOpacity(0.9),
                    _selectedAI!.color.withOpacity(0.7),
                  ],
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.white24,
                    child: Text(_selectedAI!.avatar,
                        style: const TextStyle(fontSize: 22)),
                  ),
                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _selectedAI!.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          'Topic: $_currentTopic',
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),

                  TextButton.icon(
                    onPressed: _changeAI,
                    icon: const Icon(Icons.swap_horiz, color: Colors.white),
                    label: const Text(
                      'Change AI',
                      style: TextStyle(color: Colors.white),
                    ),
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // ===== AI SELECTOR =====
          if (_showAIList)
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.all(12),
                itemCount: aiPersonas.length,
                itemBuilder: (_, i) {
                  final ai = aiPersonas[i];
                  return GestureDetector(
                    onTap: () => _selectAI(ai),
                    child: Container(
                      margin: const EdgeInsets.only(right: 10),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: const [
                          BoxShadow(color: Colors.black12, blurRadius: 4),
                        ],
                      ),
                      child: Row(
                        children: [
                          Text(ai.avatar,
                              style: const TextStyle(fontSize: 22)),
                          const SizedBox(width: 8),
                          Text(
                            ai.name,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: ai.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

          // ===== CHAT =====
          Expanded(
            child: ListView.builder(
              controller: scrollController,
              padding: const EdgeInsets.only(bottom: 12),
              itemCount: messages.length,
              itemBuilder: (_, i) =>
                  MessageBubble(message: messages[i]),
            ),
          ),

          // ===== INPUT =====
          if (_selectedAI != null && !_showAIList)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(color: Colors.black12, blurRadius: 4),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding:
                      const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _textController,
                              decoration: InputDecoration(
                                hintText:
                                'Ask ${_selectedAI!.name}...',
                                border: InputBorder.none,
                              ),
                              onSubmitted: (_) => _sendMessage(),
                            ),
                          ),
                          CircleAvatar(
                            radius: 16,
                            backgroundColor:
                            _selectedAI!.color.withOpacity(0.2),
                            child: Text(_selectedAI!.avatar),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: _selectedAI!.color,
                    child: IconButton(
                      icon: const Icon(Icons.send,
                          color: Colors.white),
                      onPressed: _sendMessage,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
