import 'package:shared_preferences/shared_preferences.dart';

/// A simple singleton-like wrapper for [SharedPreferences].
/// Handles storage and retrieval of Telegram integration credentials such as
/// the Bot Token and the Target Chat ID.
class SettingsStore {
  static const String _keyToken = 'telegram_bot_token';
  static const String _keyChatId = 'telegram_chat_id';

  final SharedPreferences _prefs;

  /// Private-like constructor taking initialized [SharedPreferences].
  SettingsStore(this._prefs);

  /// Asynchronously initializes the store by fetching the [SharedPreferences] instance.
  static Future<SettingsStore> init() async {
    final prefs = await SharedPreferences.getInstance();
    return SettingsStore(prefs);
  }

  String get botToken => _prefs.getString(_keyToken) ?? '';
  
  Future<void> setBotToken(String token) async {
    await _prefs.setString(_keyToken, token.trim());
  }

  String get chatId => _prefs.getString(_keyChatId) ?? '';

  Future<void> setChatId(String id) async {
    await _prefs.setString(_keyChatId, id.trim());
  }

  bool get isConfigured => botToken.isNotEmpty && chatId.isNotEmpty;
}
