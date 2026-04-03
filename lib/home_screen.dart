import 'package:flutter/material.dart';
import 'package:another_telephony/telephony.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'settings_screen.dart';
import 'background_sms_handler.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Telephony telephony = Telephony.instance;
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    _checkPermissionsAndStart();
  }

  Future<void> _checkPermissionsAndStart() async {
    // Request SMS and Notifications permissions
    final smsStatus = await Permission.sms.request();
    final notifStatus = await Permission.notification.request();

    if (smsStatus.isGranted) {
      if (notifStatus.isDenied) {
        debugPrint('Notification permissions denied but SMS granted.');
      }
      _startListening();
    } else {
      debugPrint('SMS permissions denied.');
    }
  }

  void _startListening() async {
    telephony.listenIncomingSms(
      onNewMessage: (SmsMessage message) {
        backgroundMessageHandler(message);
      },
      onBackgroundMessage: backgroundMessageHandler,
    );

    // Start background service for Telegram polling
    final service = FlutterBackgroundService();
    final isRunning = await service.isRunning();
    if (!isRunning) {
      service.startService();
    }

    setState(() {
      _isListening = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Пересылка SMS'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _isListening ? Icons.hearing : Icons.hearing_disabled,
              size: 64,
              color: _isListening ? Colors.green : Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              _isListening
                  ? 'Прослушивание SMS активно'
                  : 'Прослушивание SMS не активно. Проверьте разрешения.',
              style: const TextStyle(fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            if (!_isListening)
              ElevatedButton(
                onPressed: _checkPermissionsAndStart,
                child: const Text('Запросить разрешения и запустить'),
              ),
          ],
        ),
      ),
    );
  }
}
