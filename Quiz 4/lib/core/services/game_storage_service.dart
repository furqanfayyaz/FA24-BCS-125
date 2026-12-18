import 'package:shared_preferences/shared_preferences.dart';

class GameStorageService {
  static final GameStorageService _instance = GameStorageService._internal();
  factory GameStorageService() => _instance;
  GameStorageService._internal();

  static const String _keyHighScore = 'game_high_score';
  static const String _keyUnlockedLevel = 'game_unlocked_level';
  static const String _keySfxEnabled = 'game_sfx_enabled';
  static const String _keyBgmEnabled = 'game_bgm_enabled';

  Future<int> getHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyHighScore) ?? 0;
  }

  Future<void> saveHighScore(int score) async {
    final prefs = await SharedPreferences.getInstance();
    final currentHigh = prefs.getInt(_keyHighScore) ?? 0;
    if (score > currentHigh) {
      await prefs.setInt(_keyHighScore, score);
    }
  }

  Future<int> getUnlockedLevel() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyUnlockedLevel) ?? 1;
  }

  Future<void> unlockNextLevel(int completedLevel) async {
    final prefs = await SharedPreferences.getInstance();
    final currentUnlocked = prefs.getInt(_keyUnlockedLevel) ?? 1;
    if (completedLevel >= currentUnlocked) {
      await prefs.setInt(_keyUnlockedLevel, completedLevel + 1);
    }
  }

  Future<bool> isSfxEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keySfxEnabled) ?? true;
  }

  Future<void> setSfxEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keySfxEnabled, enabled);
  }

  Future<bool> isBgmEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyBgmEnabled) ?? true;
  }

  Future<void> setBgmEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyBgmEnabled, enabled);
  }
}
