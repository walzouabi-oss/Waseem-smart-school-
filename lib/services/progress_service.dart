import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// حفظ تقدم الطالب محلياً على الجهاز:
/// الدروس المكتملة وأفضل نتيجة في اختبار كل درس.
class ProgressService extends ChangeNotifier {
  ProgressService._();
  static final ProgressService instance = ProgressService._();

  static const _completedKey = 'completed_lessons';
  static const _scoresKey = 'quiz_best_scores';

  final Set<String> _completed = <String>{};
  final Map<String, int> _bestScores = <String, int>{};
  bool _loaded = false;

  bool get isLoaded => _loaded;
  Set<String> get completedLessons => Set.unmodifiable(_completed);

  Future<void> load() async {
    if (_loaded) return;
    final prefs = await SharedPreferences.getInstance();
    _completed
      ..clear()
      ..addAll(prefs.getStringList(_completedKey) ?? const []);
    _bestScores.clear();
    for (final entry in prefs.getStringList(_scoresKey) ?? const <String>[]) {
      final parts = entry.split(':');
      if (parts.length == 2) {
        final score = int.tryParse(parts[1]);
        if (score != null) _bestScores[parts[0]] = score;
      }
    }
    _loaded = true;
    notifyListeners();
  }

  bool isCompleted(String lessonId) => _completed.contains(lessonId);

  /// أفضل نتيجة (عدد الإجابات الصحيحة) أو null إن لم يُحلّ الاختبار بعد.
  int? bestScore(String lessonId) => _bestScores[lessonId];

  Future<void> markCompleted(String lessonId) async {
    if (!_completed.add(lessonId)) return;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_completedKey, _completed.toList());
  }

  Future<void> saveQuizScore(String lessonId, int correctCount) async {
    final previous = _bestScores[lessonId] ?? -1;
    if (correctCount <= previous) return;
    _bestScores[lessonId] = correctCount;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _scoresKey,
      _bestScores.entries.map((e) => '${e.key}:${e.value}').toList(),
    );
  }

  Future<void> resetAll() async {
    _completed.clear();
    _bestScores.clear();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_completedKey);
    await prefs.remove(_scoresKey);
  }
}
