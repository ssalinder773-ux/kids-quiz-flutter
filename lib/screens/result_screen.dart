import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:confetti/confetti.dart';
import '../services/quiz_state.dart';

class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  late ConfettiController _confetti;
  bool _appear = false;
  bool _trophyBounce = false;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 3));
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) setState(() => _appear = true);
    });
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) setState(() => _trophyBounce = true);
    });
    final state = context.read<QuizState>();
    final pct = state.questions.isEmpty
        ? 0
        : (state.correctCount / state.questions.length * 100).toInt();
    if (pct >= 60) {
      Future.delayed(const Duration(milliseconds: 400), () => _confetti.play());
      Future.delayed(const Duration(milliseconds: 1500), () => _confetti.play());
    }
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  ({String trophy, String title, String stars, String message}) _resultInfo(int correct, int total) {
    final pct = total == 0 ? 0 : (correct / total * 100).toInt();
    if (pct >= 90) return (trophy: '🏆', title: 'AMAZING! You are a STAR!', stars: '⭐⭐⭐⭐⭐', message: 'Wow! You got $correct out of $total right! You are so smart and brilliant! 🎉🌟');
    if (pct >= 70) return (trophy: '🥇', title: 'Great Job!', stars: '⭐⭐⭐⭐', message: 'You got $correct out of $total right! Keep practising and you will get even better! 💪🌈');
    if (pct >= 50) return (trophy: '🥈', title: 'Good Try!', stars: '⭐⭐⭐', message: 'You got $correct out of $total right! Learning takes practice. Try again! 😊💫');
    return (trophy: '🌸', title: 'Keep Practising!', stars: '⭐⭐', message: 'You got $correct out of $total. Every time you practise you get smarter! Try again — you can do it! 💖');
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<QuizState>();
    final info = _resultInfo(state.correctCount, state.questions.length);

    return Stack(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.all(30),
          child: Column(
            children: [
              // Trophy
              AnimatedScale(
                scale: _appear ? 1.0 : 0.3,
                duration: const Duration(milliseconds: 500),
                curve: Curves.elasticOut,
                child: Text(info.trophy, style: const TextStyle(fontSize: 80)),
              ),
              const SizedBox(height: 8),
              AnimatedOpacity(
                opacity: _appear ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 400),
                child: Text(
                  info.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Color(0xFFD73385)),
                ),
              ),
              const SizedBox(height: 8),
              AnimatedScale(
                scale: _appear ? 1.0 : 0.5,
                duration: const Duration(milliseconds: 600),
                curve: Curves.elasticOut,
                child: Text(
                  '${state.correctCount} / ${state.questions.length}',
                  style: const TextStyle(fontSize: 52, fontWeight: FontWeight.w900, color: Colors.purple),
                ),
              ),
              const SizedBox(height: 8),
              Text(info.stars, style: const TextStyle(fontSize: 32)),
              const SizedBox(height: 12),
              Text(
                info.message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey, fontSize: 15),
              ),
              const SizedBox(height: 20),

              // Trophy earned section
              if (state.levelPassed) ...[
                AnimatedScale(
                  scale: _trophyBounce ? 1.0 : 0.3,
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.elasticOut,
                  child: const Text('🏆', style: TextStyle(fontSize: 60)),
                ),
                const Text('Trophy Earned!',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.orange)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: (state.currentLevel < 3 ? Colors.green : Colors.purple).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    state.currentLevel < 3
                        ? 'Level ${state.currentLevel + 1} Unlocked! 🔓'
                        : 'All Levels Complete! 🌟',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: state.currentLevel < 3 ? Colors.green : Colors.purple,
                    ),
                  ),
                ),
              ] else
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Score 60% or more to earn a trophy and unlock the next level!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.orange),
                  ),
                ),

              const SizedBox(height: 24),

              // Buttons
              _gradientButton(
                label: 'Retry Level',
                icon: Icons.replay,
                colors: [Colors.pink, Colors.purple],
                onTap: () => state.startQuiz(state.currentSubject, state.currentLevel),
              ),
              if (state.levelPassed && state.currentLevel < 3) ...[
                const SizedBox(height: 12),
                _gradientButton(
                  label: 'Next Level ➡️',
                  icon: Icons.arrow_forward,
                  colors: [Colors.orange, const Color(0xFFF28033)],
                  onTap: () => state.startQuiz(state.currentSubject, state.currentLevel + 1),
                ),
              ],
              const SizedBox(height: 12),
              _gradientButton(
                label: 'Back to Levels',
                icon: Icons.list,
                colors: [const Color(0xFF33C0E6), Colors.blue],
                onTap: state.goToLevels,
              ),
              const SizedBox(height: 12),
              _gradientButton(
                label: 'Choose Subject',
                icon: Icons.home,
                colors: [Colors.green, const Color(0xFF2EB87D)],
                onTap: state.goHome,
              ),
            ],
          ),
        ),

        // Confetti
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: _confetti,
            blastDirectionality: BlastDirectionality.explosive,
            numberOfParticles: 40,
            gravity: 0.3,
            colors: const [Colors.pink, Colors.yellow, Colors.green, Colors.blue, Colors.purple, Colors.orange],
          ),
        ),
      ],
    );
  }

  Widget _gradientButton({
    required String label,
    required IconData icon,
    required List<Color> colors,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: colors),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
      ),
    );
  }
}
