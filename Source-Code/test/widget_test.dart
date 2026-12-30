import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spellora/app.dart';
import 'package:spellora/models/practice_models.dart';
import 'package:spellora/models/word_entry.dart';
import 'package:spellora/services/speech_service.dart';
import 'package:spellora/services/storage_service.dart';

class _FakeStorageService extends StorageService {
  UserProgress progress = const UserProgress();
  AppSettings settings;
  List<WordEntry> customWords = [];
  List<LocalUser> users = [];

  _FakeStorageService({
    this.settings = const AppSettings(
      autoPronounce: false,
      hasCompletedOnboarding: true,
    ),
  });

  @override
  Future<List<LocalUser>> loadUsers() async => users;

  @override
  Future<void> saveUsers(List<LocalUser> users) async {
    this.users = users;
  }

  @override
  Future<LocalUser?> registerUser({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    if (users.any((u) => u.email == normalized)) return null;
    final user = LocalUser(
      name: name.trim(),
      email: normalized,
      passwordHash: StorageService.hashPassword(normalized, password),
    );
    users = [...users, user];
    return user;
  }

  @override
  Future<LocalUser?> authenticateUser({
    required String email,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    final hash = StorageService.hashPassword(normalized, password);
    for (final user in users) {
      if (user.email == normalized && user.passwordHash == hash) {
        return user;
      }
    }
    return null;
  }

  @override
  Future<UserProgress> loadProgress() async => progress;

  @override
  Future<void> saveProgress(UserProgress progress) async {
    this.progress = progress;
  }

  @override
  Future<AppSettings> loadSettings() async => settings;

  @override
  Future<void> saveSettings(AppSettings settings) async {
    this.settings = settings;
  }

  @override
  Future<List<WordEntry>> loadCustomWords() async => customWords;

  @override
  Future<void> saveCustomWords(List<WordEntry> words) async {
    customWords = words;
  }

  @override
  Future<void> clearProgress() async {
    progress = const UserProgress();
  }
}

class _FakeSpeechService extends SpeechService {
  @override
  Future<bool> speakWord(
    String text, {
    required SpeechAccent accent,
    required double rate,
    bool slow = false,
  }) async {
    return true;
  }

  @override
  Future<void> stop() async {}
}

void main() {
  testWidgets('Splash screen shows logo, title, tagline and transitions to welcome',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      SpelloraApp(
        storageService: _FakeStorageService(
          settings: const AppSettings(
            autoPronounce: false,
            hasCompletedOnboarding: false,
          ),
        ),
        speechService: _FakeSpeechService(),
        splashDuration: const Duration(milliseconds: 300),
      ),
    );
    await tester.pump(const Duration(milliseconds: 150));

    expect(find.text('Spellora'), findsOneWidget);
    expect(find.text('LEARN,PRACTICE,SPELL.'), findsOneWidget);
    expect(find.text('English Spelling Trainer'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.text('Sharper Memory & Recall'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });

  testWidgets('Welcome navigates to Register and Login screens cleanly',
      (WidgetTester tester) async {
    final fakeStorage = _FakeStorageService(
      settings: const AppSettings(
        autoPronounce: false,
        hasCompletedOnboarding: false,
      ),
    );
    await tester.pumpWidget(
      SpelloraApp(
        storageService: fakeStorage,
        speechService: _FakeSpeechService(),
        showSplash: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sharper Memory & Recall'), findsOneWidget);
    expect(find.text('Clearer Writing Every Day'), findsOneWidget);
    expect(find.text('Better Pronunciation & Listening'), findsOneWidget);

    // Open Register screen from Get Started
    final getStartedBtn = find.widgetWithText(FilledButton, 'Get Started');
    await tester.ensureVisible(getStartedBtn);
    await tester.tap(getStartedBtn);
    await tester.pumpAndSettle();

    expect(find.text('Join Spellora'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Full name'),
      'Asha Rao',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Email address'),
      'asha@spellora.app',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Password'),
      'pass123',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Confirm password'),
      'pass123',
    );
    final createBtn = find.widgetWithText(FilledButton, 'Create account');
    await tester.ensureVisible(createBtn);
    await tester.tap(createBtn);
    await tester.pumpAndSettle();

    expect(find.text('Daily spelling goal'), findsOneWidget);
    expect(fakeStorage.settings.learnerName, 'Asha Rao');
    expect(fakeStorage.settings.learnerEmail, 'asha@spellora.app');
    expect(fakeStorage.settings.hasCompletedOnboarding, isTrue);

    // Sign out from Settings and log back in via LoginScreen
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();

    final loginBtn = find.widgetWithText(OutlinedButton, 'Login');
    await tester.ensureVisible(loginBtn);
    await tester.tap(loginBtn);
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextField, 'Email address'),
      'asha@spellora.app',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Password'),
      'pass123',
    );
    final submitLoginBtn = find.widgetWithText(FilledButton, 'Login');
    await tester.ensureVisible(submitLoginBtn);
    await tester.tap(submitLoginBtn);
    await tester.pumpAndSettle();

    expect(find.text('Daily spelling goal'), findsOneWidget);
    expect(fakeStorage.settings.learnerEmail, 'asha@spellora.app');
  });

  testWidgets('Spellora renders home screen and switches tabs cleanly',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      SpelloraApp(
        storageService: _FakeStorageService(),
        speechService: _FakeSpeechService(),
        showSplash: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Spellora'), findsOneWidget);
    expect(find.text('Daily spelling goal'), findsOneWidget);
    expect(find.text('Start practice'), findsOneWidget);
    expect(find.text('Practice decks'), findsOneWidget);

    await tester.tap(find.text('Words'));
    await tester.pumpAndSettle();
    expect(find.text('Word Bank'), findsOneWidget);

    await tester.tap(find.text('Stats'));
    await tester.pumpAndSettle();
    expect(find.text('Progress'), findsOneWidget);
    expect(find.text('Category mastery'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Pronunciation'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Dark mode'), 200);
    expect(find.text('Dark mode'), findsOneWidget);
  });

  testWidgets('Start practice opens focused spelling screen with hint flow',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      SpelloraApp(
        storageService: _FakeStorageService(),
        speechService: _FakeSpeechService(),
        showSplash: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Start practice'));
    await tester.pumpAndSettle();

    expect(find.text('Listen and spell the word'), findsOneWidget);
    expect(find.text('Check spelling'), findsOneWidget);

    final hintFinder = find.textContaining('Hint (3 left)');
    await tester.ensureVisible(hintFinder);
    await tester.pumpAndSettle();
    await tester.tap(hintFinder);
    await tester.pump();
    expect(find.textContaining('Hint (2 left)'), findsOneWidget);

    final inputFinder = find.byType(TextField);
    await tester.ensureVisible(inputFinder);
    await tester.enterText(inputFinder, 'incorrectattempt');
    final checkFinder = find.text('Check spelling');
    await tester.ensureVisible(checkFinder);
    await tester.tap(checkFinder);
    await tester.pump();

    expect(find.text('Keep practicing'), findsOneWidget);
    expect(find.text('Next word'), findsOneWidget);
  });
}
