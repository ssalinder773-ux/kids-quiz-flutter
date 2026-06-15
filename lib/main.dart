import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/quiz_state.dart';
import 'services/audio_manager.dart';
import 'services/progress_manager.dart';
import 'screens/splash_screen.dart';
import 'screens/home_screen.dart';
import 'screens/level_selection_screen.dart';
import 'screens/quiz_screen.dart';
import 'screens/result_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ProgressManager.shared.load();
  await AudioManager.shared.init();
  runApp(
    ChangeNotifierProvider(
      create: (_) => QuizState(),
      child: const KidsQuizApp(),
    ),
  );
}

class KidsQuizApp extends StatelessWidget {
  const KidsQuizApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kids Knowledge Quiz',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.pink),
        useMaterial3: true,
      ),
      home: const _AppRoot(),
    );
  }
}

class _AppRoot extends StatefulWidget {
  const _AppRoot();

  @override
  State<_AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<_AppRoot> {
  bool _showSplash = true;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<QuizState>();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFFE3F0), Color(0xFFEAD8FF), Color(0xFFD6EEF7)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            child: _showSplash
                ? SplashScreen(
                    key: const ValueKey('splash'),
                    onFinish: () => setState(() => _showSplash = false),
                  )
                : _buildScreen(state),
          ),
        ),
      ),
    );
  }

  Widget _buildScreen(QuizState state) {
    switch (state.screen) {
      case GameScreen.home:
        return const HomeScreen(key: ValueKey('home'));
      case GameScreen.levelSelect:
        return const LevelSelectionScreen(key: ValueKey('levels'));
      case GameScreen.playing:
        return const QuizScreen(key: ValueKey('quiz'));
      case GameScreen.result:
        return const ResultScreen(key: ValueKey('result'));
    }
  }
}
