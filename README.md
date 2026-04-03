# SMS2Chat

A robust Flutter application that acts as a bidirectional bridge between your Android device's SMS inbox and a Telegram chat. 
It forwards incoming SMS messages to a specified Telegram Chat and allows you to reply to those messages directly from Telegram, pushing your responses back as real SMS messages from your device.

## Features

* **Forward Incoming SMS:** Listens to the Android SMS broadcast receiver and instantly relays the message text and sender's number to your Telegram Bot.
* **Reply via Telegram:** A running continuous Foreground Service polls the Telegram Bot API for incoming updates. By using Telegram's "Reply" feature on a forwarded SMS, the app extracts the destination phone number and sends your Telegram reply back as a real SMS.
* **Background Operation:** Utilizes `flutter_background_service` and `another_telephony` to ensure that messages can be forwarded and polled even when the app is minimized or the screen is off.
* **On-Device Storage:** Safely stores your Telegram Bot Token and Chat ID locally using `shared_preferences`.

## How It Works

1. **Telegram to SMS Path:** The app's Foreground Service uses Long-Polling (`getUpdates`) on the Telegram API. When it detects a reply to a message formatted as `Новое SMS от +XXXXX`, it extracts the `+XXXXX`, reads the reply body, and dispatches it via the Android `SmsManager` under the hood.
2. **SMS to Telegram Path:** The Android broadcast receiver fires the `@pragma('vm:entry-point') backgroundMessageHandler` the moment a text arrives. It formats the sender's phone number alongside the message payload and sends it using the Telegram Bot API.

## Requirements

* Android Device (iOS does NOT support programmatic SMS listening/sending).
* Android SDK Configuration: `minSdkVersion 24` or higher is recommended for the background service components. The app requires `coreLibraryDesugaringEnabled` due to dependencies.

## Setup Instructions

1. **Create a Telegram Bot:**
   - Speak to [@BotFather](https://t.me/botfather) on Telegram and create a new bot.
   - Save the **Bot Token** provided.

2. **Retrieve Chat ID:**
   - Invite your bot into a group chat (or talk to it directly).
   - Send a message, then visit `https://api.telegram.org/bot<YOUR_TOKEN>/getUpdates` to find the `chat_id` corresponding to that conversation.
   - Ensure the bot has permissions to read and send messages.

3. **In the Application:**
   - Install the APK or build from source using `flutter build apk` (or `flutter run`).
   - Launch the application and grant all requested permissions (SMS, Notifications, Background execution).
   - Enter your Bot Token and Chat ID in the Settings page and tap **Save**.
   - Press **Start Background App** on the Home screen to launch the polling foreground service.

## Limitations

- The Telegram bot must be exclusively used with `getUpdates`. If you have a Webhook set for this bot, Telegram will disable Long-Polled `getUpdates` requests. Delete any webhook via `https://api.telegram.org/bot<TOKEN>/deleteWebhook` if needed.
- Being dependent on the Android operating system's battery optimizations, ensure your system isn't strictly terminating the app's Foreground Service (some vendors like Xiaomi or MIUI aggressively kill background processes).

## Tech Stack
- [Flutter](https://flutter.dev) (Dart)
- [another_telephony](https://pub.dev/packages/another_telephony) - For accessing native SMS capabilities.
- [flutter_background_service](https://pub.dev/packages/flutter_background_service) - For handling persistent background loops.

## License

MIT License.
