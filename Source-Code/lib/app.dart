import 'package:flutter/material.dart';
import 'data/word_bank.dart';
import 'models/practice_models.dart';
import 'models/word_entry.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/practice_screen.dart';
import 'screens/register_screen.dart';
import 'screens/session_summary_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/stats_screen.dart';
import 'screens/welcome_screen.dart';
import 'screens/word_bank_screen.dart';
import 'services/speech_service.dart';
import 'services/spelling_engine.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

class SpelloraApp extends StatefulWidget {
  final StorageService? storageService;
  final SpeechService? speechService;
  final bool showSplash;
  final Duration splashDuration;

  const SpelloraApp({
    super.key,
    this.storageService,
    this.speechService,
    this.showSplash = true,
    this.splashDuration = const Duration(milliseconds: 2400),
  });

  @override
  State<SpelloraApp> createState() => _SpelloraAppState();
}

class _SpelloraAppState extends State<SpelloraApp> {
  late final StorageService _storage = widget.storageService ?? StorageService();
  late final SpeechService _speech = widget.speechService ?? SpeechService();

  bool _loading = true;
  late bool _splashDone = !widget.showSplash;
  int _tabIndex = 0;
  UserProgress _progress = const UserProgress();
  AppSettings _settings = const AppSettings();
  List<WordEntry> _customWords = [];

  List<WordEntry> get _allWords => [..._customWords, ...builtInWordBank];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    if (widget.speechService == null) {
      _speech.dispose();
    }
    super.dispose();
  }

  Future<void> _loadData() async {
    final loadedProgress = await _storage.loadProgress();
    final loadedSettings = await _storage.loadSettings();
    final loadedCustom = await _storage.loadCustomWords();
    final synced = SpellingEngine.syncDay(loadedProgress);

    if (!mounted) return;
    setState(() {
      _progress = synced;
      _settings = loadedSettings;
      _customWords = loadedCustom;
      _loading = false;
    });
  }

  Future<void> _updateSettings(AppSettings next) async {
    setState(() => _settings = next);
    await _storage.saveSettings(next);
  }

  Future<void> _addCustomWord(WordEntry entry) async {
    final updated = [entry, ..._customWords];
    setState(() => _customWords = updated);
    await _storage.saveCustomWords(updated);
  }

  Future<void> _deleteCustomWord(String id) async {
    final updated = _customWords.where((w) => w.id != id).toList();
    setState(() => _customWords = updated);
    await _storage.saveCustomWords(updated);
  }

  Future<void> _resetProgress() async {
    setState(() => _progress = const UserProgress());
    await _storage.clearProgress();
  }

  Future<void> _completeAuth(BuildContext routeCtx, LocalUser user) async {
    setState(() => _tabIndex = 0);
    await _updateSettings(
      _settings.copyWith(
        hasCompletedOnboarding: true,
        learnerEmail: user.email,
        learnerName: user.name,
      ),
    );
    if (!routeCtx.mounted) return;
    Navigator.of(routeCtx).popUntil((route) => route.isFirst);
  }

  void _openLogin(BuildContext navContext, {bool replace = false}) {
    final route = MaterialPageRoute(
      builder: (routeCtx) => LoginScreen(
        storageService: _storage,
        onAuthenticated: (user) => _completeAuth(routeCtx, user),
        onSwitchToRegister: () => _openRegister(routeCtx, replace: true),
      ),
    );
    if (replace) {
      Navigator.of(navContext).pushReplacement(route);
    } else {
      Navigator.of(navContext).push(route);
    }
  }

  void _openRegister(BuildContext navContext, {bool replace = false}) {
    final route = MaterialPageRoute(
      builder: (routeCtx) => RegisterScreen(
        storageService: _storage,
        onRegistered: (user) => _completeAuth(routeCtx, user),
        onSwitchToLogin: () => _openLogin(routeCtx, replace: true),
      ),
    );
    if (replace) {
      Navigator.of(navContext).pushReplacement(route);
    } else {
      Navigator.of(navContext).push(route);
    }
  }

  Future<void> _launchSession(
    BuildContext navContext, {
    required String title,
    required List<WordEntry> words,
  }) async {
    if (words.isEmpty) {
      ScaffoldMessenger.of(navContext).showSnackBar(
        const SnackBar(content: Text('No words available for this session yet.')),
      );
      return;
    }

    await Navigator.of(navContext).push(
      MaterialPageRoute(
        builder: (routeCtx) => PracticeScreen(
          title: title,
          words: words,
          settings: _settings,
          speechService: _speech,
          onComplete: (attempts) async {
            final nextProgress = SpellingEngine.applySessionResult(
              current: _progress,
              attempts: attempts,
              sessionTitle: title,
            );
            setState(() => _progress = nextProgress);
            await _storage.saveProgress(nextProgress);

            if (!routeCtx.mounted) return;
            Navigator.of(routeCtx).pushReplacement(
              MaterialPageRoute(
                builder: (summaryCtx) => SessionSummaryScreen(
                  title: title,
                  attempts: attempts,
                  streak: nextProgress.streak,
                  onDone: () => Navigator.of(summaryCtx).pop(),
                  onRetryMissed: (missedWords) {
                    Navigator.of(summaryCtx).pop();
                    _launchSession(
                      navContext,
                      title: 'Retry Missed',
                      words: missedWords,
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Spellora',
      debugShowCheckedModeBanner: false,
      theme: SpelloraTheme.light(),
      darkTheme: SpelloraTheme.dark(),
      themeMode: _settings.darkMode ? ThemeMode.dark : ThemeMode.light,
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 420),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        child: widget.showSplash && (_loading || !_splashDone)
            ? SplashScreen(
                key: const ValueKey('splash'),
                duration: widget.splashDuration,
                onFinished: () {
                  if (mounted) setState(() => _splashDone = true);
                },
              )
            : _loading
                ? const Scaffold(
                    key: ValueKey('loading'),
                    body: Center(child: CircularProgressIndicator()),
                  )
                : !_settings.hasCompletedOnboarding
                    ? Builder(
                        key: const ValueKey('welcome'),
                        builder: (navContext) => WelcomeScreen(
                          onGetStarted: () => _openRegister(navContext),
                          onLogin: () => _openLogin(navContext),
                          onContinueAsGuest: () => _updateSettings(
                            _settings.copyWith(hasCompletedOnboarding: true),
                          ),
                        ),
                      )
                    : Builder(
                        key: const ValueKey('main-shell'),
                        builder: (navContext) {
                final screens = [
                  HomeScreen(
                    progress: _progress,
                    settings: _settings,
                    allWords: _allWords,
                    speechService: _speech,
                    onStartListenPractice: () => _launchSession(
                      navContext,
                      title: 'Listen & Spell',
                      words: selectPracticeWords(
                        allWords: _allWords,
                        progress: _progress,
                        difficulty: _settings.preferredDifficulty,
                        limit: 8,
                      ),
                    ),
                    onStartQuickQuiz: () => _launchSession(
                      navContext,
                      title: 'Quick Quiz',
                      words: selectPracticeWords(
                        allWords: _allWords,
                        progress: _progress,
                        difficulty: _settings.preferredDifficulty,
                        limit: 8,
                      ),
                    ),
                    onStartReviewMissed: () => _launchSession(
                      navContext,
                      title: 'Review Missed',
                      words: selectPracticeWords(
                        allWords: _allWords,
                        progress: _progress,
                        onlyMissed: true,
                        limit: 12,
                      ),
                    ),
                    onSelectCategory: (category) => _launchSession(
                      navContext,
                      title: category.label,
                      words: selectPracticeWords(
                        allWords: _allWords,
                        progress: _progress,
                        category: category,
                        difficulty: _settings.preferredDifficulty,
                        limit: 10,
                      ),
                    ),
                    onSelectDifficulty: (diff) => _updateSettings(
                      _settings.copyWith(
                        preferredDifficulty: diff,
                        clearDifficulty: diff == null,
                      ),
                    ),
                  ),
                  WordBankScreen(
                    words: _allWords,
                    progress: _progress,
                    settings: _settings,
                    speechService: _speech,
                    onAddCustomWord: _addCustomWord,
                    onDeleteCustomWord: _deleteCustomWord,
                  ),
                  StatsScreen(
                    progress: _progress,
                    allWords: _allWords,
                  ),
                  SettingsScreen(
                    settings: _settings,
                    speechService: _speech,
                    onUpdateSettings: _updateSettings,
                    onResetProgress: _resetProgress,
                  ),
                ];

                return Scaffold(
                  body: IndexedStack(
                    index: _tabIndex,
                    children: screens,
                  ),
                  bottomNavigationBar: NavigationBar(
                    selectedIndex: _tabIndex,
                    onDestinationSelected: (index) =>
                        setState(() => _tabIndex = index),
                    destinations: const [
                      NavigationDestination(
                        icon: Icon(Icons.home_outlined),
                        selectedIcon: Icon(Icons.home_rounded),
                        label: 'Home',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.menu_book_outlined),
                        selectedIcon: Icon(Icons.menu_book_rounded),
                        label: 'Words',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.insights_outlined),
                        selectedIcon: Icon(Icons.insights_rounded),
                        label: 'Stats',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.settings_outlined),
                        selectedIcon: Icon(Icons.settings_rounded),
                        label: 'Settings',
                      ),
                    ],
                  ),
                );
              },
            ),
      ),
    );
  }
}
