import 'package:flutter/material.dart';
import '../models/practice_models.dart';
import '../models/word_entry.dart';
import '../services/speech_service.dart';
import '../services/spelling_engine.dart';
import '../theme/app_theme.dart';
import '../widgets/spell_diff_view.dart';
import '../widgets/stat_chip.dart';

class PracticeScreen extends StatefulWidget {
  final String title;
  final List<WordEntry> words;
  final AppSettings settings;
  final SpeechService speechService;
  final ValueChanged<List<AttemptRecord>> onComplete;

  const PracticeScreen({
    super.key,
    required this.title,
    required this.words,
    required this.settings,
    required this.speechService,
    required this.onComplete,
  });

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final List<AttemptRecord> _attempts = [];

  int _index = 0;
  int _hintLevel = 0;
  bool _submitted = false;
  bool _isSpeaking = false;
  AttemptRecord? _currentAttempt;
  List<DiffChar> _currentDiff = const [];

  WordEntry get _word => widget.words[_index];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.settings.autoPronounce && mounted) {
        _speak(slow: false);
      }
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    widget.speechService.stop();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _speak({bool slow = false, bool sentence = false}) async {
    setState(() => _isSpeaking = true);
    final text = sentence ? _word.example : _word.word;
    final ok = await widget.speechService.speakWord(
      text,
      accent: widget.settings.accent,
      rate: widget.settings.speechRate,
      slow: slow,
    );
    if (!mounted) return;
    setState(() => _isSpeaking = false);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Audio unavailable on this device — use the hints below.'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _checkAnswer() {
    final answer = _controller.text.trim();
    if (answer.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Type the spelling before checking.'),
          duration: Duration(seconds: 1),
        ),
      );
      return;
    }

    final correct = SpellingEngine.isExactMatch(_word.word, answer);
    final xp = SpellingEngine.calculateXp(
      difficulty: _word.difficulty,
      isCorrect: correct,
      hintsUsed: _hintLevel,
    );
    final record = AttemptRecord(
      entry: _word,
      answer: answer,
      isCorrect: correct,
      hintsUsed: _hintLevel,
      xpEarned: xp,
    );

    setState(() {
      _submitted = true;
      _currentAttempt = record;
      _currentDiff = SpellingEngine.computeDiff(_word.word, answer);
      _attempts.add(record);
    });
  }

  void _revealHint() {
    if (_submitted || _hintLevel >= 3) return;
    setState(() => _hintLevel++);
  }

  void _skipWord() {
    if (_submitted) return;
    final record = AttemptRecord(
      entry: _word,
      answer: '',
      isCorrect: false,
      hintsUsed: _hintLevel,
      xpEarned: 0,
    );
    setState(() {
      _submitted = true;
      _currentAttempt = record;
      _currentDiff = SpellingEngine.computeDiff(_word.word, '');
      _attempts.add(record);
    });
  }

  void _nextWord() {
    if (_index + 1 >= widget.words.length) {
      widget.onComplete(_attempts);
      return;
    }
    setState(() {
      _index++;
      _hintLevel = 0;
      _submitted = false;
      _currentAttempt = null;
      _currentDiff = const [];
      _controller.clear();
    });
    if (widget.settings.autoPronounce) {
      _speak(slow: false);
    }
    _focusNode.requestFocus();
  }

  Color _difficultyColor(Difficulty d, bool isDark) {
    switch (d) {
      case Difficulty.beginner:
        return isDark ? SpelloraColors.successDark : SpelloraColors.success;
      case Difficulty.intermediate:
        return isDark ? SpelloraColors.accentAmberDark : SpelloraColors.accentAmber;
      case Difficulty.advanced:
        return isDark ? SpelloraColors.dangerDark : SpelloraColors.danger;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final progressValue = (_index + (_submitted ? 1 : 0)) / widget.words.length;
    final amber = isDark ? SpelloraColors.accentAmberDark : SpelloraColors.accentAmber;
    final successColor = isDark ? SpelloraColors.successDark : SpelloraColors.success;
    final dangerColor = isDark ? SpelloraColors.dangerDark : SpelloraColors.danger;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(6),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: progressValue,
                minHeight: 5,
                backgroundColor: scheme.outline.withValues(alpha: 0.5),
              ),
            ),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '${_index + 1} / ${widget.words.length}',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurfaceVariant,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Metadata row
              Row(
                children: [
                  DifficultyBadge(
                    label: _word.difficulty.shortLabel,
                    color: _difficultyColor(_word.difficulty, isDark),
                  ),
                  const SizedBox(width: 8),
                  DifficultyBadge(
                    label: _word.category.label,
                    color: scheme.primary,
                  ),
                  const Spacer(),
                  Text(
                    _word.partOfSpeech,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Audio prompt card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        'Listen and spell the word',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          FilledButton.icon(
                            onPressed: _isSpeaking ? null : () => _speak(slow: false),
                            icon: Icon(
                              _isSpeaking
                                  ? Icons.graphic_eq_rounded
                                  : Icons.volume_up_rounded,
                            ),
                            label: const Text('Listen'),
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 22,
                                vertical: 14,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          OutlinedButton.icon(
                            onPressed: _isSpeaking ? null : () => _speak(slow: true),
                            icon: const Icon(Icons.slow_motion_video_rounded, size: 19),
                            label: const Text('Slow'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextButton.icon(
                        onPressed: _isSpeaking
                            ? null
                            : () => _speak(slow: false, sentence: true),
                        icon: const Icon(Icons.format_quote_rounded, size: 18),
                        label: const Text('Hear in a sentence'),
                      ),
                      const Divider(height: 24),
                      // Always show masked example clue to make practice usable even without audio
                      Text(
                        _submitted ? _word.example : _word.maskedExample,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontSize: 14.5,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _word.definition,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Masked letter hint bar
              if (!_submitted)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: scheme.outline),
                  ),
                  child: Column(
                    children: [
                      Text(
                        SpellingEngine.buildHintMask(_word.word, _hintLevel),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.8,
                          color: scheme.onSurface,
                        ),
                      ),
                      if (_hintLevel >= 2 && _word.phonetic.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          _word.phonetic,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontSize: 13,
                            color: amber,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              const SizedBox(height: 14),

              // Spelling text input
              TextField(
                controller: _controller,
                focusNode: _focusNode,
                enabled: !_submitted,
                autocorrect: false,
                enableSuggestions: false,
                textCapitalization: TextCapitalization.none,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) {
                  if (!_submitted) _checkAnswer();
                },
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  hintText: 'Type the word (${_word.word.length} letters)',
                  suffixIcon: !_submitted && _controller.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _controller.clear();
                            setState(() {});
                          },
                        )
                      : null,
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 14),

              // Pre-submit controls
              if (!_submitted) ...[
                FilledButton(
                  onPressed: _checkAnswer,
                  child: const Text('Check spelling'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _hintLevel < 3 ? _revealHint : null,
                        icon: Icon(Icons.lightbulb_outline_rounded,
                            size: 18, color: _hintLevel < 3 ? amber : null),
                        label: Text(
                          _hintLevel < 3 ? 'Hint (${3 - _hintLevel} left)' : 'Max hints',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _skipWord,
                        icon: const Icon(Icons.skip_next_rounded, size: 19),
                        label: const Text('Skip'),
                      ),
                    ),
                  ],
                ),
              ],

              // Instant feedback card with letter-by-letter diff
              if (_submitted && _currentAttempt != null) ...[
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: (_currentAttempt!.isCorrect ? successColor : dangerColor)
                        .withValues(alpha: isDark ? 0.14 : 0.08),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: (_currentAttempt!.isCorrect ? successColor : dangerColor)
                          .withValues(alpha: 0.4),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _currentAttempt!.isCorrect
                                ? Icons.check_circle_rounded
                                : Icons.error_outline_rounded,
                            color: _currentAttempt!.isCorrect
                                ? successColor
                                : dangerColor,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _currentAttempt!.isCorrect
                                ? 'Correct! +${_currentAttempt!.xpEarned} XP'
                                : 'Keep practicing',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: _currentAttempt!.isCorrect
                                  ? successColor
                                  : dangerColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _word.word,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (_word.phonetic.isNotEmpty)
                        Text(
                          _word.phonetic,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      if (!_currentAttempt!.isCorrect) ...[
                        const SizedBox(height: 14),
                        SpellDiffView(diff: _currentDiff),
                        const SizedBox(height: 8),
                        const DiffLegend(),
                      ],
                      if (_word.tip.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: scheme.surface.withValues(alpha: 0.72),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'Memory tip: ${_word.tip}',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontSize: 12.5,
                              color: scheme.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: _nextWord,
                  icon: Icon(
                    _index + 1 >= widget.words.length
                        ? Icons.flag_rounded
                        : Icons.arrow_forward_rounded,
                  ),
                  label: Text(
                    _index + 1 >= widget.words.length
                        ? 'See summary'
                        : 'Next word',
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
