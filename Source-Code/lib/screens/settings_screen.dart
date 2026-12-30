import 'package:flutter/material.dart';
import '../models/practice_models.dart';
import '../services/speech_service.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  final AppSettings settings;
  final SpeechService speechService;
  final ValueChanged<AppSettings> onUpdateSettings;
  final VoidCallback onResetProgress;

  const SettingsScreen({
    super.key,
    required this.settings,
    required this.speechService,
    required this.onUpdateSettings,
    required this.onResetProgress,
  });

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset progress?'),
        content: const Text(
          'This will clear your XP, streaks, mastered words, and session history. Custom words will stay saved.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: SpelloraColors.danger,
            ),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed == true) onResetProgress();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          if (settings.learnerEmail != null) ...[
            Text('Account', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: Icon(Icons.person_outline_rounded, color: scheme.primary),
                title: Text(
                  settings.learnerName?.isNotEmpty == true
                      ? settings.learnerName!
                      : settings.learnerEmail!,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  settings.learnerName?.isNotEmpty == true
                      ? settings.learnerEmail!
                      : 'Signed in locally on this device',
                ),
                trailing: TextButton(
                  onPressed: () {
                    onUpdateSettings(
                      settings.copyWith(
                        hasCompletedOnboarding: false,
                        clearLearner: true,
                      ),
                    );
                  },
                  child: const Text('Sign out'),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
          Text('Pronunciation', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'English accent',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      SegmentedButton<SpeechAccent>(
                        segments: const [
                          ButtonSegment(
                            value: SpeechAccent.us,
                            label: Text('US'),
                          ),
                          ButtonSegment(
                            value: SpeechAccent.uk,
                            label: Text('UK'),
                          ),
                        ],
                        selected: {settings.accent},
                        onSelectionChanged: (selection) {
                          onUpdateSettings(
                            settings.copyWith(accent: selection.first),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'Speaking speed',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const Spacer(),
                          TextButton.icon(
                            onPressed: () {
                              speechService.speakWord(
                                'Welcome to Spellora',
                                accent: settings.accent,
                                rate: settings.speechRate,
                              );
                            },
                            icon: const Icon(Icons.volume_up_rounded, size: 18),
                            label: const Text('Test'),
                          ),
                        ],
                      ),
                      Slider(
                        value: settings.speechRate,
                        min: 0.30,
                        max: 0.60,
                        divisions: 6,
                        label: '${(settings.speechRate / 0.46).toStringAsFixed(1)}x',
                        onChanged: (value) {
                          onUpdateSettings(settings.copyWith(speechRate: value));
                        },
                      ),
                    ],
                  ),
                ),
                const Divider(),
                SwitchListTile(
                  title: const Text('Auto-pronounce words'),
                  subtitle: const Text('Speak each new word automatically'),
                  value: settings.autoPronounce,
                  onChanged: (value) {
                    onUpdateSettings(settings.copyWith(autoPronounce: value));
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          Text('Daily study', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Daily word goal',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const Spacer(),
                      Text(
                        '${settings.dailyGoal} words',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: scheme.primary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: [5, 10, 15, 20, 30].map((goal) {
                      return ChoiceChip(
                        label: Text('$goal'),
                        selected: settings.dailyGoal == goal,
                        onSelected: (_) {
                          onUpdateSettings(settings.copyWith(dailyGoal: goal));
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          Text('Appearance', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: SwitchListTile(
              title: const Text('Dark mode'),
              subtitle: const Text('Low-glare slate ink theme'),
              secondary: const Icon(Icons.dark_mode_outlined),
              value: settings.darkMode,
              onChanged: (value) {
                onUpdateSettings(settings.copyWith(darkMode: value));
              },
            ),
          ),
          const SizedBox(height: 20),

          Text('Data', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: Icon(Icons.restart_alt_rounded, color: scheme.error),
              title: Text(
                'Reset learning progress',
                style: TextStyle(
                  color: scheme.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: const Text('Keep custom words, clear XP & history'),
              onTap: () => _confirmReset(context),
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: Text(
              'Spellora v1.0.0 • Offline English Spelling Trainer',
              style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
