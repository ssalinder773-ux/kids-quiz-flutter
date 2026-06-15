import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/quiz_state.dart';
import '../services/progress_manager.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    final state = context.read<QuizState>();
    if (!state.muteMusic) state.audio.playBackground();
    Future.delayed(const Duration(milliseconds: 400), () {
      state.audio.speak('Choose a subject to start your quiz!');
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<QuizState>();
    final subjects = SubjectFilter.values;

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 16),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                onPressed: state.toggleMute,
                icon: Icon(state.muteMusic ? Icons.volume_off : Icons.volume_up, color: Colors.purple),
                style: IconButton.styleFrom(backgroundColor: Colors.purple.withValues(alpha: 0.1), shape: const CircleBorder()),
              ),
            ),
            const Text(
              '🌟 Kids Knowledge Quiz! 🌟',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Color(0xFFD73385)),
            ),
            const SizedBox(height: 4),
            const Text('Grade 1 · Canadian Curriculum', style: TextStyle(color: Colors.purple)),
            const SizedBox(height: 12),
            const Text('🎀📚🍎', style: TextStyle(fontSize: 50)),
            const SizedBox(height: 12),
            const Text(
              'Pick a subject and start your quiz!\nChoose the right answer for each question. You can do it! 💪',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: Color(0xFF6B3385)),
            ),
            const SizedBox(height: 20),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.1,
              ),
              itemCount: subjects.length,
              itemBuilder: (context, i) {
                final subject = subjects[i];
                if (subject == SubjectFilter.all) {
                  return GridTile(
                    child: _SubjectCard(subject: subject),
                  );
                }
                return _SubjectCard(subject: subject);
              },
            ),
            const SizedBox(height: 20),
            // All Subjects full-width card
          ],
        ),
      ),
    );
  }
}

class _SubjectCard extends StatefulWidget {
  final SubjectFilter subject;
  const _SubjectCard({required this.subject});

  @override
  State<_SubjectCard> createState() => _SubjectCardState();
}

class _SubjectCardState extends State<_SubjectCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final state = context.read<QuizState>();
    final trophies = ProgressManager.shared.trophyCount(widget.subject.displayName);
    final color = widget.subject.color;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        state.showLevels(widget.subject);
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color, width: 3),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(widget.subject.emoji, style: const TextStyle(fontSize: 34)),
              const SizedBox(height: 6),
              Text(
                widget.subject.displayName,
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 14),
              ),
              const SizedBox(height: 2),
              Text(
                widget.subject.subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 10, color: color.withValues(alpha: 0.8)),
              ),
              if (trophies > 0) ...[
                const SizedBox(height: 4),
                Text('🏆' * trophies, style: const TextStyle(fontSize: 12)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
