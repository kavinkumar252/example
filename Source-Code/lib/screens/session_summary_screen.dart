import 'package:flutter/material.dart';
import '../models/practice_models.dart';
import '../models/word_entry.dart';
import '../theme/app_theme.dart';
import '../widgets/progress_ring.dart';

class SessionSummaryScreen extends StatelessWidget {
  final String title;
  final List<AttemptRecord> attempts;
  final int streak;
  final VoidCallback onDone;
  final ValueChanged<List<WordEntry>> onRetryMissed;

  const SessionSummaryScreen({
    super.key,
    required this.title,
    required this.attempts,
    required this.streak,
    required this.onDone,
    required this.onRetryMissed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final success = isDark ? SpelloraColors.successDark : SpelloraColors.success;
    final danger = isDark ? SpelloraColors.dangerDark : SpelloraColors.danger;
    final amber = isDark ? SpelloraColors.accentAmberDark : SpelloraColors.accentAmber;

    final total = attempts.length;
    final correct = attempts.where((a) => a.isCorrect).length;
    final xpEarned = attempts.fold<int>(0, (sum, a) => sum + a.xpEarned);
    final accuracy = total == 0 ? 0.0 : correct / total;
    final missedEntries =
        attempts.where((a) => !a.isCorrect).map((a) => a.entry).toList();

    final headline = accuracy >= 0.9
        ? 'Outstanding spelling!'
        : accuracy >= 0.7
            ? 'Strong session!'
            : 'Nice warm-up — keep going!';

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Session Complete'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  children: [
                    ProgressRing(
                      progress: accuracy,
                      size: 118,
                      strokeWidth: 10,
                      activeColor: accuracy >= 0.7 ? success : amber,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${(accuracy * 100).round()}%',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                          Text(
                            '$correct / $total',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontSize: 12.5,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      headline,
                      style: theme.textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(title, style: theme.textTheme.bodyMedium),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _SummaryMetric(
                          label: 'XP earned',
                          value: '+$xpEarned',
                          color: scheme.primary,
                        ),
                        _SummaryMetric(
                          label: 'Streak',
                          value: '${streak}d',
                          color: amber,
                        ),
                        _SummaryMetric(
                          label: 'Missed',
                          value: '${missedEntries.length}',
                          color: missedEntries.isEmpty ? success : danger,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text('Word breakdown', style: theme.textTheme.titleLarge),
            const SizedBox(height: 10),
            ...attempts.map((a) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  child: ListTile(
                    leading: Icon(
                      a.isCorrect
                          ? Icons.check_circle_rounded
                          : Icons.cancel_rounded,
                      color: a.isCorrect ? success : danger,
                    ),
                    title: Text(
                      a.entry.word,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      a.isCorrect
                          ? (a.hintsUsed == 0
                              ? 'Perfect — no hints used'
                              : 'Spelled correctly (${a.hintsUsed} hint${a.hintsUsed == 1 ? '' : 's'})')
                          : (a.answer.isEmpty
                              ? 'Skipped'
                              : 'You wrote: "${a.answer}"'),
                    ),
                    trailing: Text(
                      '+${a.xpEarned}',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: a.isCorrect ? scheme.primary : scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 14),
            if (missedEntries.isNotEmpty) ...[
              FilledButton.icon(
                onPressed: () => onRetryMissed(missedEntries),
                icon: const Icon(Icons.replay_rounded),
                label: Text('Retry ${missedEntries.length} missed'),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: onDone,
                child: const Text('Back to Home'),
              ),
            ] else
              FilledButton(
                onPressed: onDone,
                child: const Text('Back to Home'),
              ),
          ],
        ),
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _SummaryMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 20,
            fontWeight: FontWeight.w800,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 2),
        Text(label, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12)),
      ],
    );
  }
}
