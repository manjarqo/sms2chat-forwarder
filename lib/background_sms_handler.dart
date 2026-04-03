import 'package:another_telephony/telephony.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'settings_store.dart';
import 'telegram_service.dart';

/// Entry point for handling incoming SMS messages in the background.
/// This callback parses the incoming [message] parameters and pushes the text 
/// to Telegram using the configured API credentials.
/// Note: Must be annotated with `@pragma('vm:entry-point')` to allow invocation 
/// from isolated background engines.
@pragma('vm:entry-point')
Future<void> backgroundMessageHandler(SmsMessage message) async {
  // Handle background message
  try {
    final prefs = await SharedPreferences.getInstance();
    final store = SettingsStore(prefs);

    if (store.isConfigured) {
      final service = TelegramService(botToken: store.botToken, chatId: store.chatId);
      final text = 'New SMS from ${message.address}:\n${message.body}';
      await service.sendMessage(text);
    } else {
      debugPrint('Telegram credentials are not configured. Cannot forward SMS.');
    }
  } catch (e) {
    debugPrint('Error in backgroundMessageHandler: $e');
  }
}
