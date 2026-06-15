import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/quiz_state.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback onFinish;
  const SplashScreen({super.key, required this.onFinish});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _bgController;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnim;
  bool _subtitleVisible = false;
  bool _hintVisible = false;

  final List<String> _emojis = ['⭐','🎀','🌈','🎉','💖','🦋','🌸','🎊'];
  final List<String> _letters = ['K','I','D','S'];
  final List<Color> _letterColors = [Colors.pink, Colors.orange, const Color(0xFF33C0E6), Colors.purple];

  List<double> _emojiScales = [];
  List<double> _letterOffsets = [];

  @override
  void initState() {
    super.initState();
    _emojiScales = List.filled(_emojis.length, 0.0);
    _letterOffsets = List.filled(_letters.length, -80.0);

    _bgController = AnimationController(vsync: this, duration: const Duration(seconds: 4))
      ..repeat();
    _pulseController = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.9, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    Future.delayed(const Duration(milliseconds: 100), () {
      if (!mounted) return;
      setState(() {
        _emojiScales = List.filled(_emojis.length, 1.0);
        _letterOffsets = List.filled(_letters.length, 0.0);
      });
    });
    Future.delayed(const Duration(milliseconds: 850), () {
      if (!mounted) return;
      setState(() => _subtitleVisible = true);
    });
    Future.delayed(const Duration(milliseconds: 1600), () {
      if (!mounted) return;
      setState(() => _hintVisible = true);
    });

    final state = context.read<QuizState>();
    if (!state.muteMusic) state.audio.playBackground();
    Future.delayed(const Duration(milliseconds: 800), () {
      state.audio.speak('Welcome to Kids Knowledge Quiz! Tap anywhere to start!');
    });
    Future.delayed(const Duration(seconds: 4), widget.onFinish);
  }

  @override
  void dispose() {
    _bgController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onFinish,
      child: AnimatedBuilder(
        animation: _bgController,
        builder: (context, _) {
          final hue = _bgController.value * 360;
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  HSVColor.fromAHSV(1, hue % 360, 0.55, 1.0).toColor(),
                  HSVColor.fromAHSV(1, (hue + 60) % 360, 0.55, 1.0).toColor(),
                ],
              ),
            ),
            child: Stack(
              children: [
                ..._buildEmojiDecorations(),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(_letters.length, (i) {
                          return AnimatedSlide(
                            offset: Offset(0, _letterOffsets[i] / 100),
                            duration: Duration(milliseconds: 450 + i * 50),
                            curve: Curves.elasticOut,
                            child: Text(
                              _letters[i],
                              style: TextStyle(
                                fontSize: 56,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                shadows: [
                                  Shadow(color: _letterColors[i].withValues(alpha: 0.8), blurRadius: 8, offset: const Offset(0, 4)),
                                ],
                              ),
                            ),
                          );
                        }),
                      ),
                      AnimatedOpacity(
                        opacity: _subtitleVisible ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 500),
                        child: const Text(
                          'Knowledge Quiz! 🎉',
                          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ),
                      const SizedBox(height: 20),
                      AnimatedBuilder(
                        animation: _pulseAnim,
                        builder: (context, child) => Transform.scale(
                          scale: _pulseAnim.value,
                          child: const Text('⭐', style: TextStyle(fontSize: 56)),
                        ),
                      ),
                      const SizedBox(height: 16),
                      AnimatedOpacity(
                        opacity: _hintVisible ? 0.9 : 0.0,
                        duration: const Duration(milliseconds: 500),
                        child: const Text(
                          'Tap anywhere to start! 👆',
                          style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Consumer<QuizState>(
                        builder: (context, state, child) => IconButton(
                          onPressed: state.toggleMute,
                          icon: Icon(
                            state.muteMusic ? Icons.volume_off : Icons.volume_up,
                            color: Colors.white,
                            size: 28,
                          ),
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.white24,
                            shape: const CircleBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  List<Widget> _buildEmojiDecorations() {
    final positions = [
      const Offset(-130, -220), const Offset(130, -200),
      const Offset(-150, -80), const Offset(150, -60),
      const Offset(-120, 80), const Offset(140, 100),
      const Offset(-100, 200), const Offset(110, 220),
    ];
    return List.generate(_emojis.length, (i) {
      return Center(
        child: Transform.translate(
          offset: positions[i],
          child: AnimatedScale(
            scale: _emojiScales[i],
            duration: Duration(milliseconds: 500 + i * 120),
            curve: Curves.elasticOut,
            child: Text(_emojis[i], style: const TextStyle(fontSize: 38)),
          ),
        ),
      );
    });
  }
}
