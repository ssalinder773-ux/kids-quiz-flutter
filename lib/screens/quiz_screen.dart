import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:confetti/confetti.dart';
import '../models/question.dart';
import '../services/quiz_state.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen>
    with SingleTickerProviderStateMixin {
  late ConfettiController _confettiController;
  late AnimationController _shakeController;
  late Animation<double> _shakeAnim;

  static const _correctMessages = [
    'Amazing! ⭐', "You're so smart! 🌟", 'Great job! 🎉',
    'Wonderful! 🌈', 'Super! 💫', 'Excellent! 🏆', 'Perfect! 🎀', 'Brilliant! ✨',
  ];
  static const _wrongMessages = [
    'Almost! Keep trying! 💪', 'Good try! 🌟', "That's okay! 😊",
    'Nice try! 🌈', "Don't worry, next one! 💫",
  ];

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
    _shakeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _shakeAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn),
    );
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  void _handleAnswer(QuizState state, int index) {
    state.choose(index);
    if (state.lastAnswerCorrect) {
      _confettiController.play();
    } else {
      _shakeController.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<QuizState>();
    final q = state.currentQuestion;

    return Stack(
      children: [
        Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  TextButton.icon(
                    onPressed: state.goHome,
                    icon: const Icon(Icons.home, color: Colors.purple),
                    label: const Text('Home', style: TextStyle(color: Colors.purple)),
                  ),
                  const Spacer(),
                  const Text('🌟 Kids Quiz 🌟',
                    style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD73385))),
                  const Spacer(),
                  IconButton(
                    onPressed: state.toggleMute,
                    icon: Icon(state.muteMusic ? Icons.volume_off : Icons.volume_up, color: Colors.purple),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Progress bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: state.progressFraction,
                        minHeight: 14,
                        backgroundColor: Colors.pink.withValues(alpha: 0.2),
                        valueColor: const AlwaysStoppedAnimation<Color>(Colors.purple),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Question ${state.currentIndex + 1} of ${state.questions.length}',
                      style: const TextStyle(fontSize: 12, color: Colors.purple),
                    ),
                    const SizedBox(height: 8),

                    // Score row
                    Row(
                      children: [
                        Text('✅ ${state.correctCount}', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.purple.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text('Score: ${state.scorePercent}%',
                            style: const TextStyle(color: Colors.purple, fontWeight: FontWeight.bold)),
                        ),
                        const Spacer(),
                        Text('❌ ${state.wrongCount}', style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 12),

                    if (q != null) ...[
                      // Category tag + speak button
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                            decoration: BoxDecoration(
                              color: q.category.color.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(q.category.label,
                              style: TextStyle(color: q.category.color, fontWeight: FontWeight.bold, fontSize: 12)),
                          ),
                          const Spacer(),
                          TextButton.icon(
                            onPressed: state.speakCurrentQuestion,
                            icon: const Icon(Icons.volume_up, size: 16, color: Colors.blue),
                            label: const Text('Read', style: TextStyle(color: Colors.blue, fontSize: 12)),
                            style: TextButton.styleFrom(
                              backgroundColor: Colors.blue.withValues(alpha: 0.1),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Question box with shake
                      AnimatedBuilder(
                        animation: _shakeAnim,
                        builder: (_, child) {
                          final shake = _shakeAnim.value > 0
                              ? (8 * (0.5 - (_shakeAnim.value - (_shakeAnim.value).floorToDouble()).abs()) * 2)
                              : 0.0;
                          return Transform.translate(
                            offset: Offset(shake, 0),
                            child: child,
                          );
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFFF0F7), Color(0xFFF5ECFF)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: state.showFeedback
                                  ? (state.lastAnswerCorrect ? Colors.green : Colors.red)
                                  : Colors.pink.withValues(alpha: 0.5),
                              width: 3,
                            ),
                            boxShadow: state.showFeedback && state.lastAnswerCorrect
                                ? [BoxShadow(color: Colors.green.withValues(alpha: 0.3), blurRadius: 12)]
                                : [],
                          ),
                          child: Text(
                            q.text,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Answer buttons
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 2.2,
                        children: List.generate(q.options.length, (i) {
                          return _AnswerButton(
                            text: q.options[i],
                            state: _buttonState(state, i, q.correctAnswer),
                            disabled: state.selectedAnswer != null,
                            onTap: () => _handleAnswer(state, i),
                          );
                        }),
                      ),
                      const SizedBox(height: 12),

                      // Feedback banner
                      if (state.showFeedback)
                        AnimatedOpacity(
                          opacity: state.showFeedback ? 1.0 : 0.0,
                          duration: const Duration(milliseconds: 250),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: (state.lastAnswerCorrect ? Colors.green : Colors.red).withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(state.lastAnswerCorrect ? '✅' : '❌', style: const TextStyle(fontSize: 22)),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    state.lastAnswerCorrect
                                        ? (_correctMessages..shuffle()).first
                                        : (_wrongMessages..shuffle()).first,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: state.lastAnswerCorrect ? Colors.green : Colors.red,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),

        // Confetti overlay
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            numberOfParticles: 30,
            gravity: 0.3,
            colors: const [Colors.pink, Colors.yellow, Colors.green, Colors.blue, Colors.purple, Colors.orange],
          ),
        ),
      ],
    );
  }

  _BtnState _buttonState(QuizState state, int index, int correct) {
    if (state.selectedAnswer == null) return _BtnState.normal;
    if (index == correct) return _BtnState.correct;
    if (index == state.selectedAnswer) return _BtnState.wrong;
    return _BtnState.normal;
  }
}

enum _BtnState { normal, correct, wrong }

class _AnswerButton extends StatefulWidget {
  final String text;
  final _BtnState state;
  final bool disabled;
  final VoidCallback onTap;

  const _AnswerButton({
    required this.text,
    required this.state,
    required this.disabled,
    required this.onTap,
  });

  @override
  State<_AnswerButton> createState() => _AnswerButtonState();
}

class _AnswerButtonState extends State<_AnswerButton> {
  bool _pressed = false;

  Color get _bg {
    switch (widget.state) {
      case _BtnState.normal: return Colors.white;
      case _BtnState.correct: return Colors.green.withValues(alpha: 0.2);
      case _BtnState.wrong: return Colors.red.withValues(alpha: 0.2);
    }
  }

  Color get _border {
    switch (widget.state) {
      case _BtnState.normal: return Colors.pink.withValues(alpha: 0.6);
      case _BtnState.correct: return Colors.green;
      case _BtnState.wrong: return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: widget.disabled ? null : (_) => setState(() => _pressed = true),
      onTapUp: widget.disabled ? null : (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: widget.state == _BtnState.correct ? 1.06 : (_pressed ? 0.94 : 1.0),
        duration: const Duration(milliseconds: 150),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: _bg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _border,
              width: widget.state == _BtnState.normal ? 2 : 4,
            ),
            boxShadow: widget.state == _BtnState.correct
                ? [BoxShadow(color: Colors.green.withValues(alpha: 0.4), blurRadius: 8)]
                : [],
          ),
          child: Center(
            child: Text(
              widget.text,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ),
    );
  }
}
