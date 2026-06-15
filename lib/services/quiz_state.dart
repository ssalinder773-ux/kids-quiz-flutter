import 'package:flutter/material.dart';
import '../models/question.dart';
import '../models/question_bank.dart';
import 'audio_manager.dart';
import 'progress_manager.dart';

enum GameScreen { home, levelSelect, playing, result }

enum SubjectFilter {
  math,
  english,
  science,
  phonics,
  middleSounds,
  all,
}

extension SubjectFilterX on SubjectFilter {
  String get displayName {
    switch (this) {
      case SubjectFilter.math: return 'Math';
      case SubjectFilter.english: return 'English';
      case SubjectFilter.science: return 'Science';
      case SubjectFilter.phonics: return 'Letter Sounds';
      case SubjectFilter.middleSounds: return 'Middle Sounds';
      case SubjectFilter.all: return 'All Subjects';
    }
  }

  String get emoji {
    switch (this) {
      case SubjectFilter.math: return '➕➖';
      case SubjectFilter.english: return '📖';
      case SubjectFilter.science: return '🌿';
      case SubjectFilter.phonics: return '🔤';
      case SubjectFilter.middleSounds: return '🔊';
      case SubjectFilter.all: return '🌟';
    }
  }

  String get subtitle {
    switch (this) {
      case SubjectFilter.math: return '3 Levels · Addition & Subtraction';
      case SubjectFilter.english: return '3 Levels · Letters & Words';
      case SubjectFilter.science: return '3 Levels · Animals & Seasons';
      case SubjectFilter.phonics: return '3 Levels · Beginning & Ending Sounds';
      case SubjectFilter.middleSounds: return '3 Levels · Vowel Sounds';
      case SubjectFilter.all: return '3 Levels · All Subjects!';
    }
  }

  Color get color {
    switch (this) {
      case SubjectFilter.math: return Colors.orange;
      case SubjectFilter.english: return const Color(0xFF33C0E6);
      case SubjectFilter.science: return const Color(0xFF2EB85A);
      case SubjectFilter.phonics: return const Color(0xFFBF4DD9);
      case SubjectFilter.middleSounds: return const Color(0xFFF28033);
      case SubjectFilter.all: return const Color(0xFFD93380);
    }
  }
}

class QuizState extends ChangeNotifier {
  GameScreen screen = GameScreen.home;
  List<Question> questions = [];
  int currentIndex = 0;
  int? selectedAnswer;
  int correctCount = 0;
  int wrongCount = 0;
  bool showFeedback = false;
  bool lastAnswerCorrect = false;
  bool muteMusic = false;
  SubjectFilter currentSubject = SubjectFilter.math;
  int currentLevel = 1;
  bool levelPassed = false;

  final audio = AudioManager.shared;
  final progress = ProgressManager.shared;

  Question? get currentQuestion =>
      (currentIndex < questions.length) ? questions[currentIndex] : null;

  double get progressFraction =>
      questions.isEmpty ? 0 : currentIndex / questions.length;

  int get scorePercent =>
      currentIndex > 0 ? (correctCount / currentIndex * 100).toInt() : 0;

  void showLevels(SubjectFilter subject) {
    currentSubject = subject;
    screen = GameScreen.levelSelect;
    notifyListeners();
  }

  void startQuiz(SubjectFilter filter, int level) {
    currentSubject = filter;
    currentLevel = level;
    List<Question> pool;
    switch (filter) {
      case SubjectFilter.math: pool = List.from(mathQuestions); break;
      case SubjectFilter.english: pool = List.from(englishQuestions); break;
      case SubjectFilter.science: pool = List.from(scienceQuestions); break;
      case SubjectFilter.phonics: pool = List.from(phonicsQuestions); break;
      case SubjectFilter.middleSounds: pool = List.from(middleSoundsQuestions); break;
      case SubjectFilter.all:
        pool = [
          ...mathQuestions, ...englishQuestions, ...scienceQuestions,
          ...phonicsQuestions, ...middleSoundsQuestions,
        ];
    }
    final third = pool.length ~/ 3;
    switch (level) {
      case 1: pool = pool.sublist(0, third); break;
      case 2: pool = pool.sublist(third, third * 2); break;
      case 3: pool = pool.sublist(third * 2); break;
    }
    pool.shuffle();
    questions = pool;
    currentIndex = 0;
    correctCount = 0;
    wrongCount = 0;
    selectedAnswer = null;
    showFeedback = false;
    levelPassed = false;
    screen = GameScreen.playing;
    notifyListeners();
    if (!muteMusic) audio.playBackground();
    _speakCurrentQuestion();
  }

  void _speakCurrentQuestion() {
    final q = currentQuestion;
    if (q == null) return;
    const letters = ['A', 'B', 'C', 'D'];
    final opts = q.options.asMap().entries
        .map((e) => '${letters[e.key]}: ${e.value}')
        .join('. ');
    Future.delayed(const Duration(milliseconds: 300), () {
      audio.speak('${q.text}. Your choices are: $opts');
    });
  }

  void speakCurrentQuestion() => _speakCurrentQuestion();

  void choose(int index) {
    if (selectedAnswer != null || currentQuestion == null) return;
    final q = currentQuestion!;
    selectedAnswer = index;
    lastAnswerCorrect = index == q.correctAnswer;

    if (lastAnswerCorrect) {
      correctCount++;
      audio.speak('${q.options[index]}! Correct! Well done!');
    } else {
      wrongCount++;
      audio.speak(
        '${q.options[index]} is wrong. The correct answer is ${q.options[q.correctAnswer]}. Remember, ${q.options[q.correctAnswer]}!',
      );
    }
    showFeedback = true;
    notifyListeners();

    final delay = lastAnswerCorrect ? 3500 : 6000;
    Future.delayed(Duration(milliseconds: delay), next);
  }

  void next() {
    audio.stopSpeaking();
    if (currentIndex + 1 >= questions.length) {
      final pct = questions.isEmpty
          ? 0
          : (correctCount / questions.length * 100).toInt();
      levelPassed = pct >= 60;
      if (levelPassed) {
        progress.completeLevel(currentSubject.displayName, currentLevel, pct);
      }
      screen = GameScreen.result;
      notifyListeners();
      if (!muteMusic) audio.playBackground();
      _speakResult();
    } else {
      currentIndex++;
      selectedAnswer = null;
      showFeedback = false;
      notifyListeners();
      _speakCurrentQuestion();
    }
  }

  void _speakResult() {
    final pct = questions.isEmpty
        ? 0
        : (correctCount / questions.length * 100).toInt();
    String msg;
    if (pct >= 90) {
      msg = 'Wow! You got $correctCount out of ${questions.length} right! You are amazing! Five stars!';
    } else if (pct >= 70) {
      msg = 'Great job! You got $correctCount out of ${questions.length}. Keep it up!';
    } else if (pct >= 50) {
      msg = 'Good try! You got $correctCount right. Practice makes perfect!';
    } else {
      msg = 'You got $correctCount right. Keep practising, you are getting smarter every day!';
    }
    Future.delayed(const Duration(milliseconds: 500), () => audio.speak(msg));
  }

  void goHome() {
    audio.stopSpeaking();
    screen = GameScreen.home;
    notifyListeners();
    if (!muteMusic) audio.playBackground();
  }

  void goToLevels() {
    audio.stopSpeaking();
    screen = GameScreen.levelSelect;
    notifyListeners();
    if (!muteMusic) audio.playBackground();
  }

  void toggleMute() {
    muteMusic = !muteMusic;
    if (muteMusic) {
      audio.stopBackground();
    } else {
      audio.playBackground();
    }
    notifyListeners();
  }
}
