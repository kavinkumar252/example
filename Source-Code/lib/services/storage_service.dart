import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/practice_models.dart';
import '../models/word_entry.dart';

class StorageService {
  static const _progressKey = 'spellora_progress_v1';
  static const _settingsKey = 'spellora_settings_v1';
  static const _customWordsKey = 'spellora_custom_words_v1';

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
