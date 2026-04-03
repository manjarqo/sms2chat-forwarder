import 'package:flutter/material.dart';

import 'background_service.dart';
import 'home_screen.dart';

/// Entry point of the application.
/// Initializes Flutter bindings, sets up the background service for Telegram polling,
/// and runs the main application widget.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeService();
  runApp(const Sms2ChatApp());
}

/// The root widget of the [Sms2ChatApp].
/// Configures the core theme and sets [HomeScreen] as the default route.

class Sms2ChatApp extends StatelessWidget {
  const Sms2ChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SMS to Telegram',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
