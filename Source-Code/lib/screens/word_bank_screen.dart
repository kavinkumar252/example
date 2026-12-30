import 'package:flutter/material.dart';
import '../models/practice_models.dart';
import '../models/word_entry.dart';
import '../services/speech_service.dart';
import '../theme/app_theme.dart';
import '../widgets/stat_chip.dart';

class WordBankScreen extends StatefulWidget {
  final List<WordEntry> words;
  final UserProgress progress;
  final AppSettings settings;
  final SpeechService speechService;
  final ValueChanged<WordEntry> onAddCustomWord;
  final ValueChanged<String> onDeleteCustomWord;

  const WordBankScreen({
    super.key,
    required this.words,
    required this.progress,
    required this.settings,
    required this.speechService,
    required this.onAddCustomWord,
    required this.onDeleteCustomWord,
  });

  @override
  State<WordBankScreen> createState() => _WordBankScreenState();
}

class _WordBankScreenState extends State<WordBankScreen> {
  String _query = '';
  WordCategory? _selectedCategory;
  String _statusFilter = 'all'; // all, mastered, review, custom

  List<WordEntry> get _filteredWords {
    final q = _query.trim().toLowerCase();
    return widget.words.where((w) {
      if (_selectedCategory != null && w.category != _selectedCategory) {
        return false;
      }
      if (_statusFilter == 'mastered' &&
          !widget.progress.masteredIds.contains(w.id)) {
        return false;
      }
      if (_statusFilter == 'review' && !widget.progress.missedIds.contains(w.id)) {
        return false;
      }
      if (_statusFilter == 'custom' && !w.isCustom) {
        return false;
      }
      if (q.isNotEmpty) {
        return w.word.toLowerCase().contains(q) ||
            w.definition.toLowerCase().contains(q);
      }
      return true;
    }).toList();
  }

  Future<void> _openAddWordDialog() async {
    final wordCtrl = TextEditingController();
    final defCtrl = TextEditingController();
    final exampleCtrl = TextEditingController();
    final tipCtrl = TextEditingController();
    var category = WordCategory.everyday;
    var difficulty = Difficulty.intermediate;

    final created = await showModalBottomSheet<WordEntry>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                4,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Add custom word',
                      style: Theme.of(ctx).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: wordCtrl,
                      textCapitalization: TextCapitalization.none,
                      decoration: const InputDecoration(
                        labelText: 'Word *',
                        hintText: 'e.g. resilience',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: defCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Definition *',
                        hintText: 'Capacity to recover quickly from difficulties',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: exampleCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Example sentence (optional)',
                        hintText: 'She showed remarkable resilience.',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: tipCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Memory tip (optional)',
                        hintText: 'Ends in -ence, not -ance.',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<WordCategory>(
                            initialValue: category,
                            decoration: const InputDecoration(labelText: 'Category'),
                            items: WordCategory.values
                                .map((c) => DropdownMenuItem(
                                      value: c,
                                      child: Text(c.label),
                                    ))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setSheetState(() => category = v);
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonFormField<Difficulty>(
                            initialValue: difficulty,
                            decoration: const InputDecoration(labelText: 'Level'),
                            items: Difficulty.values
                                .map((d) => DropdownMenuItem(
                                      value: d,
                                      child: Text(d.shortLabel),
                                    ))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setSheetState(() => difficulty = v);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () {
                        final rawWord = wordCtrl.text.trim().toLowerCase();
                        final rawDef = defCtrl.text.trim();
                        if (rawWord.isEmpty || rawDef.isEmpty) {
                          return;
                        }
                        Navigator.of(ctx).pop(
                          WordEntry(
                            id: 'cu_${DateTime.now().microsecondsSinceEpoch}',
                            word: rawWord,
                            phonetic: '',
                            partOfSpeech: 'word',
                            definition: rawDef,
                            example: exampleCtrl.text.trim().isEmpty
                                ? 'Practice using $rawWord in a clear sentence.'
                                : exampleCtrl.text.trim(),
                            tip: tipCtrl.text.trim(),
                            category: category,
                            difficulty: difficulty,
                            isCustom: true,
                          ),
                        );
                      },
                      child: const Text('Save word'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (created != null) {
      widget.onAddCustomWord(created);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final success = isDark ? SpelloraColors.successDark : SpelloraColors.success;
    final danger = isDark ? SpelloraColors.dangerDark : SpelloraColors.danger;
    final filtered = _filteredWords;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Word Bank'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton.filledTonal(
              tooltip: 'Add custom word',
              onPressed: _openAddWordDialog,
              icon: const Icon(Icons.add_rounded),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
            child: TextField(
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'Search ${widget.words.length} English words…',
                prefixIcon: const Icon(Icons.search_rounded),
              ),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                for (final item in [
                  ('all', 'All'),
                  ('mastered', 'Mastered'),
                  ('review', 'Review'),
                  ('custom', 'Custom'),
                ]) ...[
                  ChoiceChip(
                    label: Text(item.$2),
                    selected: _statusFilter == item.$1,
                    onSelected: (_) => setState(() => _statusFilter = item.$1),
                  ),
                  const SizedBox(width: 8),
                ],
                for (final c in WordCategory.values) ...[
                  ChoiceChip(
                    label: Text(c.label),
                    selected: _selectedCategory == c,
                    onSelected: (selected) {
                      setState(() => _selectedCategory = selected ? c : null);
                    },
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'No words match this filter yet.',
                        style: theme.textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final entry = filtered[index];
                      final isMastered = widget.progress.masteredIds.contains(entry.id);
                      final isMissed = widget.progress.missedIds.contains(entry.id);

                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Wrap(
                                      crossAxisAlignment: WrapCrossAlignment.center,
                                      spacing: 8,
                                      runSpacing: 4,
                                      children: [
                                        Text(
                                          entry.word,
                                          style: theme.textTheme.titleMedium?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        if (entry.phonetic.isNotEmpty)
                                          Text(
                                            entry.phonetic,
                                            style: theme.textTheme.bodyMedium?.copyWith(
                                              fontSize: 12.5,
                                              fontStyle: FontStyle.italic,
                                            ),
                                          ),
                                        if (isMastered)
                                          DifficultyBadge(
                                            label: 'Mastered',
                                            color: success,
                                          )
                                        else if (isMissed)
                                          DifficultyBadge(
                                            label: 'Review',
                                            color: danger,
                                          ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Pronounce',
                                    onPressed: () {
                                      widget.speechService.speakWord(
                                        entry.word,
                                        accent: widget.settings.accent,
                                        rate: widget.settings.speechRate,
                                      );
                                    },
                                    icon: Icon(
                                      Icons.volume_up_rounded,
                                      color: scheme.primary,
                                    ),
                                  ),
                                  if (entry.isCustom)
                                    IconButton(
                                      tooltip: 'Delete custom word',
                                      onPressed: () =>
                                          widget.onDeleteCustomWord(entry.id),
                                      icon: Icon(
                                        Icons.delete_outline_rounded,
                                        color: danger,
                                      ),
                                    ),
                                ],
                              ),
                              Text(
                                entry.definition,
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  fontSize: 13.5,
                                ),
                              ),
                              if (entry.tip.isNotEmpty) ...[
                                const SizedBox(height: 5),
                                Text(
                                  'Tip: ${entry.tip}',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontSize: 12,
                                    color: scheme.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
