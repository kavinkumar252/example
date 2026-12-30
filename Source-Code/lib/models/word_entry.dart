enum Difficulty {
  beginner,
  intermediate,
  advanced;

  String get label {
    switch (this) {
      case Difficulty.beginner:
        return 'Beginner';
      case Difficulty.intermediate:
        return 'Intermediate';
      case Difficulty.advanced:
        return 'Advanced';
    }
  }

  String get shortLabel {
    switch (this) {
      case Difficulty.beginner:
        return 'Easy';
      case Difficulty.intermediate:
        return 'Medium';
      case Difficulty.advanced:
        return 'Hard';
    }
  }

  int get xpReward {
    switch (this) {
      case Difficulty.beginner:
        return 10;
      case Difficulty.intermediate:
        return 15;
      case Difficulty.advanced:
        return 25;
    }
  }
}

enum WordCategory {
  everyday,
  tricky,
  academic,
  business,
  science,
  literature;

  String get label {
    switch (this) {
      case WordCategory.everyday:
        return 'Everyday';
      case WordCategory.tricky:
        return 'Tricky Pairs';
      case WordCategory.academic:
        return 'Academic';
      case WordCategory.business:
        return 'Workplace';
      case WordCategory.science:
        return 'Science';
      case WordCategory.literature:
        return 'Literature';
    }
  }

  String get subtitle {
    switch (this) {
      case WordCategory.everyday:
        return 'Frequently misspelled daily words';
      case WordCategory.tricky:
        return 'Double letters & silent vowels';
      case WordCategory.academic:
        return 'Essays, exams & formal writing';
      case WordCategory.business:
        return 'Clear emails & professional terms';
      case WordCategory.science:
        return 'Nature, physics & discovery';
      case WordCategory.literature:
        return 'Rich storytelling vocabulary';
    }
  }
}

class WordEntry {
  final String id;
  final String word;
  final String phonetic;
  final String partOfSpeech;
  final String definition;
  final String example;
  final String tip;
  final WordCategory category;
  final Difficulty difficulty;
  final bool isCustom;

  const WordEntry({
    required this.id,
    required this.word,
    required this.phonetic,
    required this.partOfSpeech,
    required this.definition,
    required this.example,
    required this.tip,
    required this.category,
    required this.difficulty,
    this.isCustom = false,
  });

  /// Returns the example sentence with the target word masked so it doesn't give away the spelling.
  String get maskedExample {
    final pattern = RegExp(
      r'\b' + RegExp.escape(word) + r'[a-z]*\b',
      caseSensitive: false,
    );
    return example.replaceAllMapped(
      pattern,
      (match) => '_' * match.group(0)!.length.clamp(5, 12),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'word': word,
        'phonetic': phonetic,
        'partOfSpeech': partOfSpeech,
        'definition': definition,
        'example': example,
        'tip': tip,
        'category': category.name,
        'difficulty': difficulty.name,
        'isCustom': isCustom,
      };

  factory WordEntry.fromJson(Map<String, dynamic> json) {
    return WordEntry(
      id: json['id'] as String,
      word: json['word'] as String,
      phonetic: (json['phonetic'] as String?) ?? '',
      partOfSpeech: (json['partOfSpeech'] as String?) ?? 'word',
      definition: (json['definition'] as String?) ?? '',
      example: (json['example'] as String?) ?? '',
      tip: (json['tip'] as String?) ?? '',
      category: WordCategory.values.firstWhere(
        (c) => c.name == json['category'],
        orElse: () => WordCategory.everyday,
      ),
      difficulty: Difficulty.values.firstWhere(
        (d) => d.name == json['difficulty'],
        orElse: () => Difficulty.beginner,
      ),
      isCustom: (json['isCustom'] as bool?) ?? false,
    );
  }
}
