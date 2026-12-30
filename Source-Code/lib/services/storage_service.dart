import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/practice_models.dart';
import '../models/word_entry.dart';

class StorageService {
  static const _progressKey = 'spellora_progress_v1';
  static const _settingsKey = 'spellora_settings_v1';
  static const _customWordsKey = 'spellora_custom_words_v1';
  static const _usersKey = 'spellora_users_v1';

  /// Simple deterministic hash for local offline credential matching.
  static String hashPassword(String email, String password) {
    final bytes = utf8.encode('spellora:${email.trim().toLowerCase()}:$password');
    var h1 = 0x811c9dc5;
    var h2 = 0x9e3779b9;
    for (final b in bytes) {
      h1 ^= b;
      h1 = (h1 * 0x01000193) & 0xffffffff;
      h2 = ((h2 << 5) + h2 + b) & 0xffffffff;
    }
    return '${h1.toRadixString(16).padLeft(8, '0')}${h2.toRadixString(16).padLeft(8, '0')}';
  }

  Future<List<LocalUser>> loadUsers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_usersKey);
      if (raw == null || raw.isEmpty) return [];
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((item) => LocalUser.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveUsers(List<LocalUser> users) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _usersKey,
      jsonEncode(users.map((u) => u.toJson()).toList()),
    );
  }

  Future<LocalUser?> registerUser({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final users = await loadUsers();
    if (users.any((u) => u.email.toLowerCase() == normalizedEmail)) {
      return null;
    }
    final user = LocalUser(
      name: name.trim(),
      email: normalizedEmail,
      passwordHash: hashPassword(normalizedEmail, password),
    );
    await saveUsers([...users, user]);
    return user;
  }

  Future<LocalUser?> authenticateUser({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final users = await loadUsers();
    final expected = hashPassword(normalizedEmail, password);
    for (final user in users) {
      if (user.email.toLowerCase() == normalizedEmail &&
          user.passwordHash == expected) {
        return user;
      }
    }
    return null;
  }

  Future<UserProgress> loadProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_progressKey);
      if (raw == null || raw.isEmpty) return const UserProgress();
      return UserProgress.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const UserProgress();
    }
  }

  Future<void> saveProgress(UserProgress progress) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_progressKey, jsonEncode(progress.toJson()));
  }

  Future<AppSettings> loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_settingsKey);
      if (raw == null || raw.isEmpty) return const AppSettings();
      return AppSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const AppSettings();
    }
  }

  Future<void> saveSettings(AppSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_settingsKey, jsonEncode(settings.toJson()));
  }

  Future<List<WordEntry>> loadCustomWords() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_customWordsKey);
      if (raw == null || raw.isEmpty) return [];
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((item) => WordEntry.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveCustomWords(List<WordEntry> words) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _customWordsKey,
      jsonEncode(words.map((w) => w.toJson()).toList()),
    );
  }

  Future<void> clearProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_progressKey);
  }
}
