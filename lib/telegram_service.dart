import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Handles network communication with the official Telegram Bot API.
/// Exposes methods to send messages and to long-poll for updates (incoming replies).
class TelegramService {
  final String botToken;
  final String chatId;

  TelegramService({required this.botToken, required this.chatId});

  Future<bool> sendMessage(String text) async {
    final url = Uri.parse('https://api.telegram.org/bot$botToken/sendMessage');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'chat_id': chatId,
          'text': text,
        }),
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        debugPrint('TelegramService error: ${response.statusCode} - ${response.body}');
        return false;
      }
    } catch (e) {
      debugPrint('TelegramService exception: $e');
      return false;
    }
  }

  Future<List<dynamic>> getUpdates(int offset) async {
    final url = Uri.parse('https://api.telegram.org/bot$botToken/getUpdates?offset=$offset&timeout=30');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['ok'] == true) {
          return data['result'] as List<dynamic>;
        }
      } else {
        debugPrint('TelegramService getUpdates error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      debugPrint('TelegramService getUpdates exception: $e');
    }
    return [];
  }
}
