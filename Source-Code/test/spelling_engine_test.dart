import 'package:flutter_test/flutter_test.dart';
import 'package:spellora/data/word_bank.dart';
import 'package:spellora/models/practice_models.dart';
import 'package:spellora/models/word_entry.dart';
import 'package:spellora/services/spelling_engine.dart';

void main() {
  group('SpellingEngine.isExactMatch', () {
    test('ignores case and surrounding whitespace', () {
      expect(SpellingEngine.isExactMatch('receive', '  Receive  '), isTrue);
      expect(SpellingEngine.isExactMatch('necessary', 'necesary'), isFalse);
    });
  });

  group('SpellingEngine.computeDiff', () {
    test('marks all characters as match for exact spelling', () {
      final diff = SpellingEngine.computeDiff('friend', 'friend');
      expect(diff.length, 6);
      expect(diff.every((c) => c.status == DiffStatus.match), isTrue);
    });

    test('highlights missing and extra characters for transposition', () {
      final diff = SpellingEngine.computeDiff('receive', 'recieve');
      expect(diff.any((c) => c.status == DiffStatus.missing), isTrue);
      expect(diff.any((c) => c.status == DiffStatus.extra), isTrue);
    });

    test('marks entire word missing when skipped', () {
      final diff = SpellingEngine.computeDiff('calm', '');
      expect(diff.length, 4);
      expect(diff.every((c) => c.status == DiffStatus.missing), isTrue);
    });
  });

  group('SpellingEngine.buildHintMask', () {
    test('reveals progressively more letters', () {
      expect(SpellingEngine.buildHintMask('friend', 0), '_ _ _ _ _ _');
      expect(SpellingEngine.buildHintMask('friend', 1), 'f _ _ _ _ _');
      expect(SpellingEngine.buildHintMask('friend', 2), 'f _ _ _ _ d');
      expect(SpellingEngine.buildHintMask('friend', 3), 'f _ i _ n d');
    });
  });

  group('SpellingEngine.calculateXp', () {
    test('rewards difficulty and penalizes hints without going below floor', () {
      expect(
        SpellingEngine.calculateXp(
          difficulty: Difficulty.advanced,
          isCorrect: true,
          hintsUsed: 0,
        ),
        25,
      );
      expect(
        SpellingEngine.calculateXp(
          difficulty: Difficulty.beginner,
          isCorrect: true,
          hintsUsed: 3,
        ),
        5,
      );
      expect(
        SpellingEngine.calculateXp(
          difficulty: Difficulty.intermediate,
          isCorrect: false,
          hintsUsed: 0,
        ),
        2,
      );
    });
  });

  group('SpellingEngine.applySessionResult & syncDay', () {
    test('updates streak, mastered, missed, and XP across consecutive days', () {
      final day1 = DateTime(2026, 12, 29, 10);
      final day2 = DateTime(2026, 12, 30, 10);
      final w1 = builtInWordBank[0];
      final w2 = builtInWordBank[1];

      final afterDay1 = SpellingEngine.applySessionResult(
        current: const UserProgress(),
        attempts: [
          AttemptRecord(
            entry: w1,
            answer: w1.word,
            isCorrect: true,
            hintsUsed: 0,
            xpEarned: 10,
          ),
          AttemptRecord(
            entry: w2,
            answer: 'wrong',
            isCorrect: false,
            hintsUsed: 1,
            xpEarned: 2,
          ),
        ],
        sessionTitle: 'Day 1',
        now: day1,
      );

      expect(afterDay1.streak, 1);
      expect(afterDay1.xp, 12);
      expect(afterDay1.masteredIds, contains(w1.id));
      expect(afterDay1.missedIds, contains(w2.id));

      final afterDay2 = SpellingEngine.applySessionResult(
        current: afterDay1,
        attempts: [
          AttemptRecord(
            entry: w2,
            answer: w2.word,
            isCorrect: true,
            hintsUsed: 0,
            xpEarned: 10,
          ),
        ],
        sessionTitle: 'Day 2',
        now: day2,
      );

      expect(afterDay2.streak, 2);
      expect(afterDay2.bestStreak, 2);
      expect(afterDay2.masteredIds, contains(w2.id));
      expect(afterDay2.missedIds, isNot(contains(w2.id)));
      expect(afterDay2.wordsToday, 1);
    });

    test('resets streak when a day is skipped', () {
      final twoDaysAgo = DateTime(2026, 12, 28, 10);
      final today = DateTime(2026, 12, 30, 10);
      final stale = UserProgress(
        streak: 5,
        wordsToday: 10,
        lastPracticeDay: SpellingEngine.dayKey(twoDaysAgo),
      );
      final synced = SpellingEngine.syncDay(stale, now: today);
      expect(synced.streak, 0);
      expect(synced.wordsToday, 0);
    });
  });

  group('WordBank integrity', () {
    test('has unique IDs and non-empty fields for all built-in words', () {
      final ids = <String>{};
      for (final word in builtInWordBank) {
        expect(ids.add(word.id), isTrue, reason: 'Duplicate id: ${word.id}');
        expect(word.word.trim(), isNotEmpty);
        expect(word.definition.trim(), isNotEmpty);
        expect(word.example.trim(), isNotEmpty);
      }
      expect(builtInWordBank.length, greaterThanOrEqualTo(60));
    });

    test('maskedExample hides the target word', () {
      const sample = WordEntry(
        id: 't1',
        word: 'calendar',
        phonetic: '',
        partOfSpeech: 'noun',
        definition: 'Chart of days',
        example: 'I checked my desk calendar twice.',
        tip: 'Ends in -ar',
        category: WordCategory.everyday,
        difficulty: Difficulty.beginner,
      );
      expect(sample.maskedExample.toLowerCase(), isNot(contains('calendar')));
      expect(sample.maskedExample, contains('_____'));
    });
  });
}
