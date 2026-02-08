// models/ai_persona.dart
import 'package:flutter/material.dart';

class AIPersona {
  final String id;
  final String name;
  final String avatar;
  final String description;
  final String personality;
  final String systemPrompt;
  final Color color;
  final String specialty;
  final List<String> keywords;

  AIPersona({
    required this.id,
    required this.name,
    required this.avatar,
    required this.description,
    required this.personality,
    required this.systemPrompt,
    required this.color,
    required this.specialty,
    required this.keywords,
  });
}