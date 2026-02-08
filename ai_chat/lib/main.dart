// main.dart
import 'package:flutter/material.dart';
import 'screens/multi_persona_chat_screen.dart';
import 'screens/history_screen.dart';
import 'models/ai_persona.dart';
import 'models/chat_history.dart';

void main() {
  runApp(ChatApp());
}

// Shared AI personas used across the app
final List<AIPersona> appPersonas = [
  AIPersona(
    id: '1',
    name: 'Coach Baller',
    avatar: '🏀',
    color: Colors.orange,
    specialty: 'Basketball',
    keywords: ['basketball', 'shoot', 'nba', 'dribble'],
    systemPrompt: 'Basketball expert only',
    description: '',
    personality: '',
  ),
  AIPersona(
    id: '2',
    name: 'Tycoon Tom',
    avatar: '💼',
    color: Colors.blue,
    specialty: 'Business',
    keywords: ['business', 'money', 'invest', 'profit'],
    systemPrompt: 'Business expert only',
    description: '',
    personality: '',
  ),
  AIPersona(
    id: '3',
    name: 'Stormy Sam',
    avatar: '⛈️',
    color: Colors.lightBlue,
    specialty: 'Weather',
    keywords: ['weather', 'rain', 'storm'],
    systemPrompt: 'Weather expert only',
    description: '',
    personality: '',
  ),
  AIPersona(
    id: '4',
    name: 'Professor Quantum',
    avatar: '🔬',
    color: Colors.purple,
    specialty: 'Academics',
    keywords: ['study', 'exam', 'school'],
    systemPrompt: 'Academic expert only',
    description: '',
    personality: '',
  ),
  AIPersona(
    id: '5',
    name: 'Spike Sara',
    avatar: '🏐',
    color: Colors.red,
    specialty: 'Volleyball',
    keywords: ['volleyball', 'spike', 'serve'],
    systemPrompt: 'Volleyball expert only',
    description: '',
    personality: '',
  ),
];

class ChatApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Multi-AI Chat',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: MainScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MainScreen extends StatefulWidget {
  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  // Navigation Screens
  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      MultiPersonaChatScreen(aiPersonas: appPersonas),
      Placeholder(), // History screen will be pushed
    ];
  }

  void _openHistoryScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => HistoryScreen(
          aiPersonas: appPersonas,
          onSelectChat: (AIPersona persona, ChatHistory? history) {
            Navigator.pop(context); // Close history
            // Open chat with selected persona and history
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => MultiPersonaChatScreen(
                  aiPersonas: appPersonas,
                  initialPersona: persona,
                  initialHistory: history,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          if (index == 1) {
            _openHistoryScreen();
          } else {
            setState(() => _currentIndex = index);
          }
        },
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.chat),
            label: 'Chat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'History',
          ),
        ],
      ),
    );
  }
}