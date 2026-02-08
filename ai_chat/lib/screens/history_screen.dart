// screens/history_screen.dart
import 'package:flutter/material.dart';
import '../models/ai_persona.dart';
import '../models/chat_history.dart';
import '../services/history_service.dart';
import '../widgets/message_bubble.dart';

class HistoryScreen extends StatefulWidget {
  final List<AIPersona> aiPersonas;
  final Function(AIPersona, ChatHistory?) onSelectChat;

  const HistoryScreen({
    Key? key,
    required this.aiPersonas,
    required this.onSelectChat,
  }) : super(key: key);

  @override
  _HistoryScreenState createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  Map<String, List<ChatHistory>> _historiesByPersona = {};
  bool _isLoading = true;
  String _selectedFilter = 'All';

  @override
  void initState() {
    super.initState();
    _loadHistories();
  }

  Future<void> _loadHistories() async {
    setState(() => _isLoading = true);

    final Map<String, List<ChatHistory>> historiesMap = {};

    for (var persona in widget.aiPersonas) {
      final histories = await HistoryService.loadHistoriesForPersona(persona.id);
      if (histories.isNotEmpty) {
        historiesMap[persona.id] = histories;
      }
    }

    setState(() {
      _historiesByPersona = historiesMap;
      _isLoading = false;
    });
  }

  Future<void> _deleteHistory(String historyId, String personaId) async {
    await HistoryService.deleteHistory(historyId);

    setState(() {
      if (_historiesByPersona.containsKey(personaId)) {
        _historiesByPersona[personaId]!.removeWhere((h) => h.id == historyId);
        if (_historiesByPersona[personaId]!.isEmpty) {
          _historiesByPersona.remove(personaId);
        }
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Chat deleted'),
        backgroundColor: Colors.green,
      ),
    );
  }

  Future<void> _clearAllHistory() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Clear All History?"),
        content: Text("This will delete all your chat histories. This action cannot be undone."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await HistoryService.clearAllHistories();
              setState(() {
                _historiesByPersona.clear();
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('All chat history cleared'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: Text("Clear All", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  AIPersona _getPersonaById(String personaId) {
    return widget.aiPersonas.firstWhere(
          (persona) => persona.id == personaId,
      orElse: () => widget.aiPersonas.first,
    );
  }

  void _showHistoryDetails(AIPersona persona, ChatHistory history) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.3,
        maxChildSize: 0.95,
        builder: (context, scrollController) => Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Column(
            children: [
              SizedBox(height: 8),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: persona.color.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Center(child: Text(persona.avatar, style: TextStyle(fontSize: 20))),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            history.title,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '${history.messageCount} messages · ${history.formattedDate} ${history.formattedTime}',
                            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Divider(height: 1),
              Expanded(
                child: history.messages.isEmpty
                    ? Center(
                        child: Text(
                          'No messages in this chat',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      )
                    : ListView.builder(
                        controller: scrollController,
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        itemCount: history.messages.length,
                        itemBuilder: (context, i) {
                          final msg = history.messages[i];
                          return Padding(
                            padding: EdgeInsets.only(bottom: 8),
                            child: MessageBubble(message: msg),
                          );
                        },
                      ),
              ),
              Padding(
                padding: EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context); // Close bottom sheet
                      widget.onSelectChat(persona, history);
                    },
                    icon: Icon(Icons.open_in_new, size: 20),
                    label: Text('Open Chat'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: persona.color,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  int get _totalChatCount {
    return _historiesByPersona.values.fold(0, (sum, histories) => sum + histories.length);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Chat History'),
        centerTitle: true,
        backgroundColor: Colors.deepPurple[700],
        actions: [
          if (_totalChatCount > 0)
            IconButton(
              icon: Icon(Icons.delete_sweep),
              onPressed: _clearAllHistory,
              tooltip: 'Clear All History',
            ),
        ],
      ),
      body: _isLoading
          ? Center(
        child: CircularProgressIndicator(),
      )
          : _totalChatCount == 0
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.history,
              size: 80,
              color: Colors.grey[300],
            ),
            SizedBox(height: 20),
            Text(
              'No Chat History',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Your conversations will appear here',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      )
          : Column(
        children: [
          // Filter Chips
          Container(
            padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            child: Wrap(
              spacing: 8,
              children: [
                FilterChip(
                  label: Text('All (${_totalChatCount})'),
                  selected: _selectedFilter == 'All',
                  onSelected: (selected) {
                    setState(() => _selectedFilter = 'All');
                  },
                ),
                for (var persona in widget.aiPersonas)
                  if (_historiesByPersona.containsKey(persona.id))
                    FilterChip(
                      label: Text('${persona.name} (${_historiesByPersona[persona.id]!.length})'),
                      selected: _selectedFilter == persona.id,
                      onSelected: (selected) {
                        setState(() => _selectedFilter = persona.id);
                      },
                      avatar: Text(persona.avatar),
                    ),
              ],
            ),
          ),

          // History List
          Expanded(
            child: ListView(
              children: [
                for (var entry in _historiesByPersona.entries)
                  if (_selectedFilter == 'All' || _selectedFilter == entry.key)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Persona Header
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          child: Row(
                            children: [
                              Container(
                                width: 30,
                                height: 30,
                                decoration: BoxDecoration(
                                  color: _getPersonaById(entry.key).color.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child: Center(
                                  child: Text(
                                    _getPersonaById(entry.key).avatar,
                                    style: TextStyle(fontSize: 14),
                                  ),
                                ),
                              ),
                              SizedBox(width: 8),
                              Text(
                                _getPersonaById(entry.key).name,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: _getPersonaById(entry.key).color,
                                ),
                              ),
                              SizedBox(width: 8),
                              Text(
                                '(${entry.value.length} chats)',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Chats for this persona
                        for (var history in entry.value)
                          Card(
                            margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                            child: ListTile(
                              onTap: () => _showHistoryDetails(_getPersonaById(entry.key), history),
                              leading: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: _getPersonaById(entry.key).color.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Center(
                                  child: Icon(
                                    Icons.chat,
                                    color: _getPersonaById(entry.key).color,
                                    size: 20,
                                  ),
                                ),
                              ),
                              title: Text(
                                history.preview,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Text(
                                        history.formattedDate,
                                        style: TextStyle(fontSize: 11),
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        history.formattedTime,
                                        style: TextStyle(fontSize: 11),
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        '${history.messageCount} messages',
                                        style: TextStyle(fontSize: 11),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: Icon(Icons.open_in_new, size: 18),
                                    onPressed: () {
                                      widget.onSelectChat(_getPersonaById(entry.key), history);
                                    },
                                    color: Colors.blue,
                                    tooltip: 'Open Chat',
                                  ),
                                  IconButton(
                                    icon: Icon(Icons.delete_outline, size: 18),
                                    onPressed: () => _deleteHistory(history.id, entry.key),
                                    color: Colors.grey[500],
                                    tooltip: 'Delete',
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pop(context),
        child: Icon(Icons.close),
        backgroundColor: Colors.deepPurple,
      ),
    );
  }
}