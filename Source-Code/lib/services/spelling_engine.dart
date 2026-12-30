import '../models/practice_models.dart';
import '../models/word_entry.dart';

class SpellingEngine {
  static String normalize(String value) {
    return value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  }

  static bool isExactMatch(String target, String attempt) {
    return normalize(target) == normalize(attempt);
  }

  /// Computes a clean character-by-character diff between [attempt] and [target]
  /// using Longest Common Subsequence (LCS) alignment so insertions and omissions
  /// highlight accurately.
  static List<DiffChar> computeDiff(String target, String attempt) {
    final t = normalize(target);
    final a = normalize(attempt);
    final m = t.length;
    final n = a.length;

    final dp = List.generate(m + 1, (_) => List<int>.filled(n + 1, 0));
    for (var i = m - 1; i >= 0; i--) {
      for (var j = n - 1; j >= 0; j--) {
        if (t[i] == a[j]) {
          dp[i][j] = dp[i + 1][j + 1] + 1;
        } else {
          final skipT = dp[i + 1][j];
          final skipA = dp[i][j + 1];
          dp[i][j] = skipT >= skipA ? skipT : skipA;
        }
      }
    }

    final result = <DiffChar>[];
    var i = 0;
    var j = 0;
    while (i < m && j < n) {
      if (t[i] == a[j]) {
        result.add(DiffChar(t[i], DiffStatus.match));
        i++;
        j++;
      } else if (dp[i + 1][j] >= dp[i][j + 1]) {
        result.add(DiffChar(t[i], DiffStatus.missing));
        i++;
      } else {
        result.add(DiffChar(a[j], DiffStatus.extra));
        j++;
      }
    }
    while (i < m) {
      result.add(DiffChar(t[i], DiffStatus.missing));
      i++;
    }
    while (j < n) {
      result.add(DiffChar(a[j], DiffStatus.extra));
      j++;
    }
    return result;
  }

  /// Returns a progressive masked hint for [word].
  /// Level 0: all underscores.
  /// Level 1: first letter.
  /// Level 2: first and last letters.
  /// Level 3+: reveals roughly half the letters evenly.
  static String buildHintMask(String word, int hintLevel) {
    final letters = word.split('');
    if (letters.isEmpty) return '';
    return List.generate(letters.length, (index) {
      final ch = letters[index];
      if (ch == ' ' || ch == '-') return ch;
      if (hintLevel <= 0) return '_';
      if (hintLevel == 1) return index == 0 ? ch : '_';
      if (hintLevel == 2) {
        return (index == 0 || index == letters.length - 1) ? ch : '_';
      }
      return (index == 0 || index == letters.length - 1 || index.isEven)
          ? ch
          : '_';
    }).join(' ');
  }

  /// Calculates XP for a single attempt, rewarding difficulty and minimizing hints.
  static int calculateXp({
    required Difficulty difficulty,
    required bool isCorrect,
    required int hintsUsed,
  }) {
    if (!isCorrect) return 2; // Small effort reward for practicing
    final base = difficulty.xpReward;
    final penalty = (hintsUsed * 3).clamp(0, base - 5);
    return base - penalty;
  }

  static String dayKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static UserProgress applySessionResult({
    required UserProgress current,
    required List<AttemptRecord> attempts,
    required String sessionTitle,
    DateTime? now,
  }) {
    final todayDate = now ?? DateTime.now();
    final todayKey = dayKey(todayDate);
    final yesterdayKey = dayKey(todayDate.subtract(const Duration(days: 1)));

    final mastered = Set<String>.from(current.masteredIds);
    final missed = Set<String>.from(current.missedIds);
    var correctCount = 0;
    var xpEarned = 0;

    for (final attempt in attempts) {
      xpEarned += attempt.xpEarned;
      if (attempt.isCorrect) {
        correctCount++;
        mastered.add(attempt.entry.id);
        missed.remove(attempt.entry.id);
      } else {
        missed.add(attempt.entry.id);
        mastered.remove(attempt.entry.id);
      }
    }

    int nextStreak;
    int nextWordsToday;
    if (attempts.isEmpty) {
      nextStreak = current.streak;
      nextWordsToday = current.lastPracticeDay == todayKey ? current.wordsToday : 0;
    } else if (current.lastPracticeDay == todayKey) {
      nextStreak = current.streak == 0 ? 1 : current.streak;
      nextWordsToday = current.wordsToday + attempts.length;
    } else if (current.lastPracticeDay == yesterdayKey) {
      nextStreak = current.streak + 1;
      nextWordsToday = attempts.length;
    } else {
      nextStreak = 1;
      nextWordsToday = attempts.length;
    }

    final summary = SessionSummary(
      id: '${todayDate.microsecondsSinceEpoch}',
      title: sessionTitle,
      completedAt: todayDate,
      totalWords: attempts.length,
      correctCount: correctCount,
      xpEarned: xpEarned,
    );

    final updatedSessions = [summary, ...current.recentSessions].take(15).toList();

    return current.copyWith(
      xp: current.xp + xpEarned,
      streak: nextStreak,
      bestStreak: nextStreak > current.bestStreak ? nextStreak : current.bestStreak,
      totalAttempts: current.totalAttempts + attempts.length,
      totalCorrect: current.totalCorrect + correctCount,
      wordsToday: nextWordsToday,
      lastPracticeDay: attempts.isEmpty ? current.lastPracticeDay : todayKey,
      masteredIds: mastered,
      missedIds: missed,
      recentSessions: updatedSessions,
    );
  }

  /// Normalizes daily progress if the user opens the app on a new day.
  static UserProgress syncDay(UserProgress progress, {DateTime? now}) {
    final todayDate = now ?? DateTime.now();
    final todayKey = dayKey(todayDate);
    final yesterdayKey = dayKey(todayDate.subtract(const Duration(days: 1)));

    if (progress.lastPracticeDay == todayKey) {
      return progress;
    }
    final keepStreak = progress.lastPracticeDay == yesterdayKey;
    return progress.copyWith(
      wordsToday: 0,
      streak: keepStreak ? progress.streak : 0,
    );
  }

  /// Selects a balanced practice queue, prioritizing missed & unmastered words first.
  static List<WordEntry> buildPracticeQueue({
    required List<WordEntry> pool,
    required UserProgress progress,
    Difficulty? difficulty,
    int limit = 8,
  }) {
    final filtered = difficulty == null
        ? List<WordEntry>.from(pool)
        : pool.where((w) => w.difficulty == difficulty).toList();
    final source = filtered.isEmpty ? List<WordEntry>.from(pool) : filtered;

    source.sort((a, b) {
      int priority(WordEntry w) {
        if (progress.missedIds.contains(w.id)) return 0;
        if (!progress.masteredIds.contains(w.id)) return 1;
        return 2;
      }

      return priority(a).compareTo(priority(b));
    });

    // Keep priority buckets while shuffling inside each bucket for freshness.
    final missed = source.where((w) => progress.missedIds.contains(w.id)).toList()
      ..shuffle();
    final fresh = source
        .where((w) =>
            !progress.missedIds.contains(w.id) &&
            !progress.masteredIds.contains(w.id))
        .toList()
      ..shuffle();
    final mastered =
        source.where((w) => progress.masteredIds.contains(w.id)).toList()
          ..shuffle();

    return [...missed, ...fresh, ...mastered].take(limit).toList();
  }
}
