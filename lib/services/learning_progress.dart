import 'package:shared_preferences/shared_preferences.dart';

class LearningProgress {
  static const _completedKey = 'completed_lessons';
  static const _xpKey = 'total_xp';
  static const _lastDayKey = 'last_learning_day';
  static const _streakKey = 'learning_streak';

  static Future<Set<String>> completedLessons() async {
    final p = await SharedPreferences.getInstance();
    return (p.getStringList(_completedKey) ?? <String>[]).toSet();
  }

  static Future<int> totalXp() async {
    final p = await SharedPreferences.getInstance();
    return p.getInt(_xpKey) ?? 0;
  }

  static Future<int> streak() async {
    final p = await SharedPreferences.getInstance();
    return p.getInt(_streakKey) ?? 0;
  }

  static Future<int> awardLesson(String lessonId, int score, int total) async {
    final p = await SharedPreferences.getInstance();
    final done = p.getStringList(_completedKey) ?? <String>[];
    if (done.contains(lessonId)) return p.getInt(_xpKey) ?? 0;
    done.add(lessonId);
    await p.setStringList(_completedKey, done);
    final earned = 10 + (total == 0 ? 0 : (score * 20 ~/ total));
    final xp = (p.getInt(_xpKey) ?? 0) + earned;
    await p.setInt(_xpKey, xp);

    final now = DateTime.now();
    final today = '${now.year}-${now.month}-${now.day}';
    final yesterdayDate = now.subtract(const Duration(days: 1));
    final yesterday = '${yesterdayDate.year}-${yesterdayDate.month}-${yesterdayDate.day}';
    final last = p.getString(_lastDayKey);
    var days = p.getInt(_streakKey) ?? 0;
    if (last != today) {
      days = last == yesterday ? days + 1 : 1;
      await p.setInt(_streakKey, days);
      await p.setString(_lastDayKey, today);
    }
    return xp;
  }
}
