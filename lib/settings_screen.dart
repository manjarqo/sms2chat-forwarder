import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'settings_store.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _tokenController = TextEditingController();
  final _chatIdController = TextEditingController();
  SettingsStore? _store;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initSettings();
  }

  Future<void> _initSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _store = SettingsStore(prefs);
    _tokenController.text = _store!.botToken;
    _chatIdController.text = _store!.chatId;
    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _saveSettings() async {
    if (_store != null) {
      await _store!.setBotToken(_tokenController.text);
      await _store!.setChatId(_chatIdController.text);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Настройки сохранены')),
        );
      }
    }
  }

  @override
  void dispose() {
    _tokenController.dispose();
    _chatIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Настройки Telegram'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Токен бота',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _tokenController,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: '123456789:ABCdefGHIjklmNoPQRstUVwxYZ',
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Chat ID (ID группы или юзера)',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _chatIdController,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: '-100xxxxxxxxxx или 12345678',
                    ),
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _saveSettings,
                    child: const Text('Сохранить'),
                  ),
                ],
              ),
            ),
    );
  }
}
