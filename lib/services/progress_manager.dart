import 'package:shared_preferences/shared_preferences.dart';

class ProgressManager {
  static final ProgressManager shared = ProgressManager._();
  ProgressManager._();

  final Map<String, int> _unlockedLevels = {};
  final Map<String, List<int>> _trophies = {};

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys();
    for (final key in keys) {
      if (key.startsWith('unlocked_')) {
        final subject = key.substring('unlocked_'.length);
        _unlockedLevels[subject] = prefs.getInt(key) ?? 1;
      }
      if (key.startsWith('trophies_')) {
        final subject = key.substring('trophies_'.length);
        _trophies[subject] = (prefs.getStringList(key) ?? [])
            .map(int.parse)
            .toList();
      }
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    for (final e in _unlockedLevels.entries) {
      await prefs.setInt('unlocked_${e.key}', e.value);
    }
    for (final e in _trophies.entries) {
      await prefs.setStringList(
          'trophies_${e.key}', e.value.map((v) => v.toString()).toList());
    }
  }

  int highestUnlocked(String subject) => _unlockedLevels[subject] ?? 1;

  bool isUnlocked(String subject, int level) =>
      level <= highestUnlocked(subject);

  bool hasTrophy(String subject, int level) =>
      _trophies[subject]?.contains(level) ?? false;

  int trophyCount(String subject) => _trophies[subject]?.length ?? 0;

  Future<void> completeLevel(String subject, int level, int percent) async {
    if (percent >= 60) {
      _trophies[subject] ??= [];
      if (!(_trophies[subject]!.contains(level))) {
        _trophies[subject]!.add(level);
      }
      if (level < 3) {
        final current = _unlockedLevels[subject] ?? 1;
        _unlockedLevels[subject] = current > level + 1 ? current : level + 1;
      }
    }
    await _save();
  }
}
