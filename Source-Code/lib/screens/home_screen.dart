import 'package:flutter/material.dart';
import '../models/practice_models.dart';
import '../models/word_entry.dart';
import '../services/speech_service.dart';
import '../services/spelling_engine.dart';
import '../theme/app_theme.dart';
import '../widgets/category_card.dart';
import '../widgets/progress_ring.dart';
import '../widgets/spellora_logo.dart';
import '../widgets/stat_chip.dart';

class HomeScreen extends StatelessWidget {
  final UserProgress progress;
  final AppSettings settings;
  final List<WordEntry> allWords;
  final SpeechService speechService;
  final VoidCallback onStartListenPractice;
  final VoidCallback onStartQuickQuiz;
  final VoidCallback onStartReviewMissed;
  final ValueChanged<WordCategory> onSelectCategory;
  final ValueChanged<Difficulty?> onSelectDifficulty;

  const HomeScreen({
    super.key,
    required this.progress,
    required this.settings,
    required this.allWords,
    required this.speechService,
    required this.onStartListenPractice,
    required this.onStartQuickQuiz,
    required this.onStartReviewMissed,
    required this.onSelectCategory,
    required this.onSelectDifficulty,
  });

  WordEntry _wordOfTheDay() {
    final dayOfYear = DateTime.now()
        .difference(DateTime(DateTime.now().year, 1, 1))
        .inDays;
    return allWords[dayOfYear % allWords.length];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final amber = isDark ? SpelloraColors.accentAmberDark : SpelloraColors.accentAmber;
    final goal = settings.dailyGoal.clamp(1, 100);
    final dailyRatio = (progress.wordsToday / goal).clamp(0.0, 1.0);
    final missedCount = allWords.where((w) => progress.missedIds.contains(w.id)).length;
    final wotd = _wordOfTheDay();

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Top brand header + streak / XP pills
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          const SpelloraLogo(size: 42),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Spellora',
                                  style: theme.textTheme.headlineMedium?.copyWith(
                                    color: scheme.primary,
                                    letterSpacing: -0.8,
                                  ),
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  'Train your ear, sharpen every letter.',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontSize: 12.5,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        StatChip(
                          icon: Icons.local_fire_department_rounded,
                          label: '${progress.streak}d',
                          color: amber,
                        ),
                        const SizedBox(height: 6),
                        StatChip(
                          icon: Icons.auto_awesome_rounded,
                          label: '${progress.xp} XP',
                          color: scheme.primary,
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Daily goal hero card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        ProgressRing(
                          progress: dailyRatio,
                          size: 82,
                          strokeWidth: 8,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${progress.wordsToday}/$goal',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  fontFeatures: const [FontFeature.tabularFigures()],
                                ),
                              ),
                              Text(
                                'today',
                                style: theme.textTheme.bodyMedium?.copyWith(fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                progress.wordsToday >= goal
                                    ? 'Daily goal reached!'
                                    : 'Daily spelling goal',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                progress.wordsToday >= goal
                                    ? 'Great momentum. Keep practicing to stay sharp.'
                                    : '${goal - progress.wordsToday} more words to complete today’s target.',
                                style: theme.textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 12),
                              FilledButton.icon(
                                onPressed: onStartListenPractice,
                                icon: const Icon(Icons.headphones_rounded, size: 19),
                                label: const Text('Start practice'),
                                style: FilledButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 11,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Secondary quick actions
                Row(
                  children: [
                    Expanded(
                      child: _ActionTile(
                        icon: Icons.bolt_rounded,
                        title: 'Quick Quiz',
                        subtitle: '8 mixed words',
                        accent: amber,
                        onTap: onStartQuickQuiz,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ActionTile(
                        icon: Icons.replay_rounded,
                        title: 'Review Missed',
                        subtitle: missedCount == 0
                            ? 'All caught up'
                            : '$missedCount to retry',
                        accent: missedCount > 0
                            ? (isDark ? SpelloraColors.dangerDark : SpelloraColors.danger)
                            : scheme.primary,
                        enabled: missedCount > 0,
                        onTap: onStartReviewMissed,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Word of the Day spotlight
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: isDark ? 0.14 : 0.08),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: scheme.primary.withValues(alpha: 0.28),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'WORD OF THE DAY',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.0,
                              color: scheme.primary,
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            tooltip: 'Pronounce word',
                            visualDensity: VisualDensity.compact,
                            onPressed: () {
                              speechService.speakWord(
                                wotd.word,
                                accent: settings.accent,
                                rate: settings.speechRate,
                              );
                            },
                            icon: Icon(
                              Icons.volume_up_rounded,
                              color: scheme.primary,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Flexible(
                            child: Text(
                              wotd.word,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            wotd.phonetic,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${wotd.partOfSpeech} — ${wotd.definition}',
                        style: theme.textTheme.bodyLarge?.copyWith(fontSize: 14),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Tip: ${wotd.tip}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 12.5,
                          color: scheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // Difficulty filter chips
                Row(
                  children: [
                    Text('Practice decks', style: theme.textTheme.titleLarge),
                    const Spacer(),
                    Text(
                      'Level ${progress.level}',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: const Text('All levels'),
                        selected: settings.preferredDifficulty == null,
                        onSelected: (_) => onSelectDifficulty(null),
                      ),
                      for (final diff in Difficulty.values) ...[
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: Text(diff.label),
                          selected: settings.preferredDifficulty == diff,
                          onSelected: (_) => onSelectDifficulty(diff),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Category grid
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.05,
                  children: WordCategory.values.map((category) {
                    final words = allWords
                        .where((w) => w.category == category)
                        .toList();
                    final mastered = words
                        .where((w) => progress.masteredIds.contains(w.id))
                        .length;
                    return CategoryCard(
                      category: category,
                      totalWords: words.length,
                      masteredWords: mastered,
                      onTap: () => onSelectCategory(category),
                    );
                  }).toList(),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color accent;
  final bool enabled;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accent,
    this.enabled = true,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Opacity(
      opacity: enabled ? 1.0 : 0.58,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: isDark ? 0.2 : 0.12),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(icon, color: accent, size: 21),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              fontSize: 13.5,
                            ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 1),
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontSize: 11.5,
                            ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Helper re-exported for keeping day/queue logic easy to call from app shell.
List<WordEntry> selectPracticeWords({
  required List<WordEntry> allWords,
  required UserProgress progress,
  Difficulty? difficulty,
  WordCategory? category,
  bool onlyMissed = false,
  int limit = 8,
}) {
  if (onlyMissed) {
    final missed = allWords.where((w) => progress.missedIds.contains(w.id)).toList();
    missed.shuffle();
    return missed.take(limit).toList();
  }
  final pool = category == null
      ? allWords
      : allWords.where((w) => w.category == category).toList();
  return SpellingEngine.buildPracticeQueue(
    pool: pool,
    progress: progress,
    difficulty: difficulty,
    limit: limit,
  );
}
