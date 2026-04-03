import 'dart:async';
import 'dart:ui';

import 'package:another_telephony/telephony.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'settings_store.dart';
import 'telegram_service.dart';

/// Configures and prepares the `flutter_background_service` instance.
/// It sets the service to run as a foreground service on Android, which provides
/// better lifetime guarantees compared to a standard background service.
Future<void> initializeService() async {
  final service = FlutterBackgroundService();

  await service.configure(
    androidConfiguration: AndroidConfiguration(
      onStart: onStart,
      autoStart: false,
      isForegroundMode: true,
    ),
    iosConfiguration: IosConfiguration(
      autoStart: false,
      onForeground: onStart,
    ),
  );
}

/// The isolated background entry point that keeps polling Telegram for updates.
/// 
/// Runs an infinite loop fetching Telegram updates via the [TelegramService].
/// - Tracks the `last_update_id` to ensure each message is only processed once.
/// - Parses Telegram replies mentioning "Новое SMS от +X" to extract the originating number.
/// - Forwards the text of the Telegram reply back as a real SMS using `Telephony.backgroundInstance`.
@pragma('vm:entry-point')
void onStart(ServiceInstance service) async {
  DartPluginRegistrant.ensureInitialized();

  // In Android, service is an AndroidServiceInstance, allowing some specific operations
  // but we omit cast to avoiding extra imports unless necessary.

  int lastUpdateId = 0;

  while (true) {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastSavedUpdateId = prefs.getInt('last_update_id') ?? 0;
      if (lastSavedUpdateId > lastUpdateId) {
        lastUpdateId = lastSavedUpdateId;
      }

      final store = SettingsStore(prefs);

      if (store.isConfigured) {
        final tgService = TelegramService(botToken: store.botToken, chatId: store.chatId);
        final updates = await tgService.getUpdates(lastUpdateId + 1);

        for (var update in updates) {
          final updateId = update['update_id'] as int;
          if (updateId > lastUpdateId) {
            lastUpdateId = updateId;
            await prefs.setInt('last_update_id', lastUpdateId);
          }

          if (update.containsKey('message')) {
            final message = update['message'];
            if (message.containsKey('reply_to_message')) {
              final replyTo = message['reply_to_message'];
              final replyText = replyTo['text'] as String?;

              if (replyText != null && replyText.startsWith('Новое SMS от ')) {
                // Extract phone number from format "Новое SMS от +123456789:\nText"
                final parts = replyText.split('\n');
                if (parts.isNotEmpty) {
                  final firstLine = parts.first;
                  final phoneMatch = RegExp(r'Новое SMS от (.*):').firstMatch(firstLine);

                  if (phoneMatch != null && phoneMatch.groupCount >= 1) {
                    final phoneNumber = phoneMatch.group(1)!.trim();
                    final textToSend = message['text'] as String?;

                    if (textToSend != null && textToSend.isNotEmpty) {
                      await Telephony.backgroundInstance.sendSms(
                        to: phoneNumber,
                        message: textToSend,
                      );
                      debugPrint('Reply SMS sent to $phoneNumber');
                    }
                  }
                }
              }
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Poller error: $e');
    }
    
    // Wait for 5 seconds before next poll
    await Future.delayed(const Duration(seconds: 5));
  }
}
