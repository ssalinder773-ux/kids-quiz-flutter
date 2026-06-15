import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/quiz_state.dart';
import '../services/progress_manager.dart';

class LevelSelectionScreen extends StatefulWidget {
  const LevelSelectionScreen({super.key});

  @override
  State<LevelSelectionScreen> createState() => _LevelSelectionScreenState();
}

class _LevelSelectionScreenState extends State<LevelSelectionScreen> {
  @override
  void initState() {
    super.initState();
    final state = context.read<QuizState>();
    Future.delayed(const Duration(milliseconds: 300), () {
      state.audio.speak('Choose a level for ${state.currentSubject.displayName}!');
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<QuizState>();
    final subject = state.currentSubject;
    final levelColors = [Colors.green, Colors.orange, const Color(0xFFD93366)];
    final levelEmojis = ['⭐', '⭐⭐', '⭐⭐⭐'];
    final levelStars = ['Easy', 'Medium', 'Hard'];

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: state.goHome,
                icon: const Icon(Icons.chevron_left, color: Colors.purple),
                label: const Text('Back', style: TextStyle(color: Colors.purple)),
              ),
            ),
            const SizedBox(height: 8),
            Text(subject.emoji, style: const TextStyle(fontSize: 60)),
            const SizedBox(height: 8),
            Text(
              subject.displayName,
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: subject.color),
            ),
            const SizedBox(height: 4),
            const Text('Pick a level to start!', style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 24),
            ...List.generate(3, (i) {
              final level = i + 1;
              final unlocked = ProgressManager.shared.isUnlocked(subject.displayName, level);
              final hasTrophy = ProgressManager.shared.hasTrophy(subject.displayName, level);
              final color = levelColors[i];

              return Column(
                children: [
                  GestureDetector(
                    onTap: unlocked ? () => state.startQuiz(subject, level) : null,
                    child: Opacity(
                      opacity: unlocked ? 1.0 : 0.5,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: (unlocked ? color : Colors.grey).withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: unlocked ? color : Colors.grey.withValues(alpha: 0.3),
                            width: 3,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 56, height: 56,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: (unlocked ? color : Colors.grey).withValues(alpha: 0.15),
                              ),
                              child: Center(
                                child: unlocked
                                    ? Text('$level', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: color))
                                    : const Icon(Icons.lock, color: Colors.grey),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Level $level',
                                    style: TextStyle(fontWeight: FontWeight.bold, color: unlocked ? Colors.black87 : Colors.grey)),
                                  Text('${levelEmojis[i]}  ${levelStars[i]}', style: const TextStyle(fontSize: 13)),
                                ],
                              ),
                            ),
                            if (hasTrophy)
                              const Text('🏆', style: TextStyle(fontSize: 32))
                            else if (unlocked)
                              Icon(Icons.play_arrow, color: color, size: 28),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (level < 3)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Icon(Icons.keyboard_arrow_down, color: Colors.grey.withValues(alpha: 0.4), size: 28),
                    ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}
