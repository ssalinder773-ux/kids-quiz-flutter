import 'package:flutter/material.dart';

enum QuestionCategory { math, english, science, phonics, middleSounds }

extension QuestionCategoryX on QuestionCategory {
  String get label {
    switch (this) {
      case QuestionCategory.math: return '➕➖ Math';
      case QuestionCategory.english: return '📖 English';
      case QuestionCategory.science: return '🌿 Science';
      case QuestionCategory.phonics: return '🔤 Letter Sounds';
      case QuestionCategory.middleSounds: return '🔊 Middle Sounds';
    }
  }

  Color get color {
    switch (this) {
      case QuestionCategory.math: return Colors.orange;
      case QuestionCategory.english: return const Color(0xFF33C0E6);
      case QuestionCategory.science: return Colors.green;
      case QuestionCategory.phonics: return const Color(0xFFBF4DD9);
      case QuestionCategory.middleSounds: return const Color(0xFFF28033);
    }
  }
}

class Question {
  final String text;
  final List<String> options;
  final int correctAnswer;
  final QuestionCategory category;

  const Question({
    required this.text,
    required this.options,
    required this.correctAnswer,
    required this.category,
  });
}
