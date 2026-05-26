import 'package:flutter/material.dart';
import 'dart:js' as js;
import '../services/ai_service.dart';
import '../utils/app_strings.dart';
import '../main.dart';
import 'result_screen.dart';
import 'history_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _isLoading = false;

  void _speak(String text) {
    try {
      js.context.callMethod('eval', [
        "var u = new SpeechSynthesisUtterance('$text');"
        "u.lang='ru-RU';"
        "u.rate=0.85;"
        "u.volume=1.0;"
        "speechSynthesis.cancel();"
        "speechSynthesis.speak(u);"
      ]);
    } catch (_) {}
  }

  Future<void> _checkMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() => _isLoading = true);
    final result = await AiService.analyzeMessage(text);
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result.riskLevel == 'danger') {
      _speak(AppStrings.isKyrgyz
          ? 'Этият болуңуз! Бул алдамчылар! Акча которбоңуз!'
          : 'Осторожно! Это мошенники! Не переводите деньги!');
    } else if (result.riskLevel == 'warning') {
      _speak(AppStrings.isKyrgyz
          ? 'Этият болуңуз! Бул билдирүү шектүү.'
          : 'Будьте осторожны! Это сообщение подозрительно.');
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ResultScreen(result: result)),
    );
  }

  void _toggleLanguage() {
    languageNotifier.value = !languageNotifier.value;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF4A3FBA),
        title: const Text(
          'KamKor',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        actions: [
          GestureDetector(
            onTap: _toggleLanguage,
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Text(
                    AppStrings.isKyrgyz ? 'КЫР' : 'РУС',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.language, color: Colors.white, size: 16),
                ],
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.history, color: Colors.white),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const HistoryScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Text(
              AppStrings.checkMessage,
              style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1A1A2E)),
            ),
            const SizedBox(height: 8),
            Text(
              AppStrings.subtitle,
              style: const TextStyle(fontSize: 16, color: Color(0xFF6B6B8A)),
            ),
            const SizedBox(height: 28),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE0DEFF), width: 1.5),
              ),
              child: TextField(
                controller: _controller,
                maxLines: 7,
                style: const TextStyle(fontSize: 17, color: Color(0xFF1A1A2E)),
                decoration: InputDecoration(
                  hintText: AppStrings.hintText,
                  hintStyle:
                      const TextStyle(fontSize: 16, color: Color(0xFFAAAAAA)),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.all(20),
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 62,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _checkMessage,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4A3FBA),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 26,
                        height: 26,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2.5),
                      )
                    : Text(
                        AppStrings.checkButton,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w600),
                      ),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(12)),
              child: Row(
                children: [
                  const Icon(Icons.lock_outline,
                      color: Color(0xFF2E7D32), size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      AppStrings.noSave,
                      style: const TextStyle(
                          fontSize: 14, color: Color(0xFF2E7D32)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}