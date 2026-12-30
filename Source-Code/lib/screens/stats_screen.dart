import 'package:flutter/material.dart';
import '../models/practice_models.dart';
import '../models/word_entry.dart';
import '../theme/app_theme.dart';
import '../widgets/category_card.dart';

class StatsScreen extends StatelessWidget {
  final UserProgress progress;
  final List<WordEntry> allWords;

  const StatsScreen({
    super.key,
    required this.progress,
    required this.allWords,
  });

  String _formatDate(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final hh = date.hour.toString().padLeft(2, '0');
    final mm = date.minute.toString().padLeft(2, '0');
    return '${months[date.month - 1]} ${date.day}, $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final amber = isDark ? SpelloraColors.accentAmberDark : SpelloraColors.accentAmber;
    final success = isDark ? SpelloraColors.successDark : SpelloraColors.success;
    final masteredCount =
        allWords.where((w) => progress.masteredIds.contains(w.id)).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Progress')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          // Level progress banner
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Level ${progress.level}',
                        style: theme.textTheme.headlineSmall,
                      ),
                      const Spacer(),
                      Text(
                        '${progress.xpIntoLevel} / 150 XP',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: scheme.primary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: progress.levelProgress,
                      minHeight: 8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Total earned: ${progress.xp} XP',
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Metric grid
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  icon: Icons.check_circle_outline_rounded,
                  label: 'Accuracy',
                  value: '${(progress.accuracy * 100).round()}%',
                  color: success,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  icon: Icons.local_fire_department_rounded,
                  label: 'Best streak',
                  value: '${progress.bestStreak}d',
                  color: amber,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  icon: Icons.auto_stories_outlined,
                  label: 'Mastered',
                  value: '$masteredCount/${allWords.length}',
                  color: scheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  icon: Icons.edit_note_rounded,
                  label: 'Attempts',
                  value: '${progress.totalAttempts}',
                  color: isDark ? const Color(0xFF8396DE) : SpelloraColors.indigo,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),

          Text('Category mastery', style: theme.textTheme.titleLarge),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: WordCategory.values.map((category) {
                  final catWords =
                      allWords.where((w) => w.category == category).toList();
                  final catMastered = catWords
                      .where((w) => progress.masteredIds.contains(w.id))
                      .length;
                  final ratio =
                      catWords.isEmpty ? 0.0 : catMastered / catWords.length;
                  final color = categoryAccent(category, isDark);

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Icon(categoryIcon(category), size: 18, color: color),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                category.label,
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                            Text(
                              '$catMastered/${catWords.length}',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: scheme.onSurfaceVariant,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(
                            value: ratio,
                            minHeight: 6,
                            backgroundColor: color.withValues(alpha: 0.16),
                            valueColor: AlwaysStoppedAnimation<Color>(color),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 22),

          Text('Recent sessions', style: theme.textTheme.titleLarge),
          const SizedBox(height: 10),
          if (progress.recentSessions.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Complete your first practice session to see history here.',
                  style: theme.textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ),
            )
          else
            ...progress.recentSessions.take(8).map((s) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  child: ListTile(
                    title: Text(
                      s.title,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(_formatDate(s.completedAt)),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${s.correctCount}/${s.totalWords}',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: s.accuracy >= 0.7 ? success : amber,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        Text(
                          '+${s.xpEarned} XP',
                          style: theme.textTheme.bodyMedium?.copyWith(fontSize: 11.5),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: color.withValues(alpha: isDark ? 0.2 : 0.12),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                  ),
                  Text(
                    label,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 12,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
