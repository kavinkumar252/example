import 'word_entry.dart';

enum PracticeMode {
  listenAndSpell,
  quickQuiz,
  reviewMissed,
  category;

  String get title {
    switch (this) {
      case PracticeMode.listenAndSpell:
        return 'Listen & Spell';
      case PracticeMode.quickQuiz:
        return 'Quick Quiz';
      case PracticeMode.reviewMissed:
        return 'Review Missed';
      case PracticeMode.category:
        return 'Category Practice';
    }
  }
}

enum SpeechAccent {
  us('en-US', 'US English'),
  uk('en-GB', 'UK English');

  final String locale;
  final String label;

  const SpeechAccent(this.locale, this.label);
}

enum DiffStatus { match, wrong, missing, extra }

class DiffChar {
  final String char;
  final DiffStatus status;

  const DiffChar(this.char, this.status);
}

class AttemptRecord {
  final WordEntry entry;
  final String answer;
  final bool isCorrect;
  final int hintsUsed;
  final int xpEarned;

  const AttemptRecord({
    required this.entry,
    required this.answer,
    required this.isCorrect,
    required this.hintsUsed,
    required this.xpEarned,
  });
}

class SessionSummary {
  final String id;
  final String title;
  final DateTime completedAt;
  final int totalWords;
  final int correctCount;
  final int xpEarned;

  const SessionSummary({
    required this.id,
    required this.title,
    required this.completedAt,
    required this.totalWords,
    required this.correctCount,
    required this.xpEarned,
  });

  double get accuracy => totalWords == 0 ? 0 : correctCount / totalWords;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'completedAt': completedAt.toIso8601String(),
        'totalWords': totalWords,
        'correctCount': correctCount,
        'xpEarned': xpEarned,
      };

  factory SessionSummary.fromJson(Map<String, dynamic> json) => SessionSummary(
        id: json['id'] as String,
        title: (json['title'] as String?) ?? 'Practice',
        completedAt: DateTime.tryParse((json['completedAt'] as String?) ?? '') ??
            DateTime.now(),
        totalWords: (json['totalWords'] as int?) ?? 0,
        correctCount: (json['correctCount'] as int?) ?? 0,
        xpEarned: (json['xpEarned'] as int?) ?? 0,
      );
}

class LocalUser {
  final String name;
  final String email;
  final String passwordHash;

  const LocalUser({
    required this.name,
    required this.email,
    required this.passwordHash,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'passwordHash': passwordHash,
      };

  factory LocalUser.fromJson(Map<String, dynamic> json) => LocalUser(
        name: (json['name'] as String?) ?? '',
        email: (json['email'] as String?) ?? '',
        passwordHash: (json['passwordHash'] as String?) ?? '',
      );
}

class AppSettings {
  final SpeechAccent accent;
  final double speechRate;
  final int dailyGoal;
  final bool autoPronounce;
  final bool darkMode;
  final Difficulty? preferredDifficulty;
  final bool hasCompletedOnboarding;
  final String? learnerEmail;
  final String? learnerName;

  const AppSettings({
    this.accent = SpeechAccent.us,
    this.speechRate = 0.46,
    this.dailyGoal = 10,
    this.autoPronounce = true,
    this.darkMode = false,
    this.preferredDifficulty,
    this.hasCompletedOnboarding = false,
    this.learnerEmail,
    this.learnerName,
  });

  AppSettings copyWith({
    SpeechAccent? accent,
    double? speechRate,
    int? dailyGoal,
    bool? autoPronounce,
    bool? darkMode,
    Difficulty? preferredDifficulty,
    bool clearDifficulty = false,
    bool? hasCompletedOnboarding,
    String? learnerEmail,
    String? learnerName,
    bool clearLearner = false,
  }) {
    return AppSettings(
      accent: accent ?? this.accent,
      speechRate: speechRate ?? this.speechRate,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      autoPronounce: autoPronounce ?? this.autoPronounce,
      darkMode: darkMode ?? this.darkMode,
      preferredDifficulty: clearDifficulty
          ? null
          : (preferredDifficulty ?? this.preferredDifficulty),
      hasCompletedOnboarding:
          hasCompletedOnboarding ?? this.hasCompletedOnboarding,
      learnerEmail:
          clearLearner ? null : (learnerEmail ?? this.learnerEmail),
      learnerName: clearLearner ? null : (learnerName ?? this.learnerName),
    );
  }

  Map<String, dynamic> toJson() => {
        'accent': accent.name,
        'speechRate': speechRate,
        'dailyGoal': dailyGoal,
        'autoPronounce': autoPronounce,
        'darkMode': darkMode,
        'preferredDifficulty': preferredDifficulty?.name,
        'hasCompletedOnboarding': hasCompletedOnboarding,
        'learnerEmail': learnerEmail,
        'learnerName': learnerName,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final diffName = json['preferredDifficulty'] as String?;
    return AppSettings(
      accent: SpeechAccent.values.firstWhere(
        (a) => a.name == json['accent'],
        orElse: () => SpeechAccent.us,
      ),
      speechRate: (json['speechRate'] as num?)?.toDouble() ?? 0.46,
      dailyGoal: (json['dailyGoal'] as int?) ?? 10,
      autoPronounce: (json['autoPronounce'] as bool?) ?? true,
      darkMode: (json['darkMode'] as bool?) ?? false,
      preferredDifficulty: diffName == null
          ? null
          : Difficulty.values.firstWhere(
              (d) => d.name == diffName,
              orElse: () => Difficulty.beginner,
            ),
      hasCompletedOnboarding: (json['hasCompletedOnboarding'] as bool?) ?? false,
      learnerEmail: json['learnerEmail'] as String?,
      learnerName: json['learnerName'] as String?,
    );
  }
}

class UserProgress {
  final int xp;
  final int streak;
  final int bestStreak;
  final int totalAttempts;
  final int totalCorrect;
  final int wordsToday;
  final String lastPracticeDay; // yyyy-MM-dd
  final Set<String> masteredIds;
  final Set<String> missedIds;
  final List<SessionSummary> recentSessions;

  const UserProgress({
    this.xp = 0,
    this.streak = 0,
    this.bestStreak = 0,
    this.totalAttempts = 0,
    this.totalCorrect = 0,
    this.wordsToday = 0,
    this.lastPracticeDay = '',
    this.masteredIds = const {},
    this.missedIds = const {},
    this.recentSessions = const [],
  });

  double get accuracy => totalAttempts == 0 ? 0 : totalCorrect / totalAttempts;

  int get level => (xp ~/ 150) + 1;

  int get xpIntoLevel => xp % 150;

  double get levelProgress => xpIntoLevel / 150.0;

  UserProgress copyWith({
    int? xp,
    int? streak,
    int? bestStreak,
    int? totalAttempts,
    int? totalCorrect,
    int? wordsToday,
    String? lastPracticeDay,
    Set<String>? masteredIds,
    Set<String>? missedIds,
    List<SessionSummary>? recentSessions,
  }) {
    return UserProgress(
      xp: xp ?? this.xp,
      streak: streak ?? this.streak,
      bestStreak: bestStreak ?? this.bestStreak,
      totalAttempts: totalAttempts ?? this.totalAttempts,
      totalCorrect: totalCorrect ?? this.totalCorrect,
      wordsToday: wordsToday ?? this.wordsToday,
      lastPracticeDay: lastPracticeDay ?? this.lastPracticeDay,
      masteredIds: masteredIds ?? this.masteredIds,
      missedIds: missedIds ?? this.missedIds,
      recentSessions: recentSessions ?? this.recentSessions,
    );
  }

  Map<String, dynamic> toJson() => {
        'xp': xp,
        'streak': streak,
        'bestStreak': bestStreak,
        'totalAttempts': totalAttempts,
        'totalCorrect': totalCorrect,
        'wordsToday': wordsToday,
        'lastPracticeDay': lastPracticeDay,
        'masteredIds': masteredIds.toList(),
        'missedIds': missedIds.toList(),
        'recentSessions': recentSessions.map((s) => s.toJson()).toList(),
      };

  factory UserProgress.fromJson(Map<String, dynamic> json) {
    final sessionsRaw = (json['recentSessions'] as List<dynamic>?) ?? const [];
    return UserProgress(
      xp: (json['xp'] as int?) ?? 0,
      streak: (json['streak'] as int?) ?? 0,
      bestStreak: (json['bestStreak'] as int?) ?? 0,
      totalAttempts: (json['totalAttempts'] as int?) ?? 0,
      totalCorrect: (json['totalCorrect'] as int?) ?? 0,
      wordsToday: (json['wordsToday'] as int?) ?? 0,
      lastPracticeDay: (json['lastPracticeDay'] as String?) ?? '',
      masteredIds: ((json['masteredIds'] as List<dynamic>?) ?? const [])
          .map((e) => e.toString())
          .toSet(),
      missedIds: ((json['missedIds'] as List<dynamic>?) ?? const [])
          .map((e) => e.toString())
          .toSet(),
      recentSessions: sessionsRaw
          .map((e) => SessionSummary.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
