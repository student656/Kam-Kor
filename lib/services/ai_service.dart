import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/check_result.dart';
import 'pattern_service.dart';
import '../utils/app_strings.dart';

class AiService {
  static const String _apiKey = 'AIzaSyB4THrAmfrmMhALL7Ca9c4IybinCiVn8yo';
  static const String _apiUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent';

  static Future<CheckResult> analyzeMessage(String message) async {
    final quickResult = PatternService.quickCheck(message);
    final offlineRisk = quickResult['riskPercent'] as int;
    final offlineReasons = List<String>.from(quickResult['reasons']);

    // 
    try {
      final response = await http.post(
        Uri.parse('$_apiUrl?key=$_apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': AppStrings.aiPrompt(message)}
              ]
            }
          ],
          'generationConfig': {
            'temperature': 0.1,
            'maxOutputTokens': 1000,
          }
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final text = data['candidates'][0]['content']['parts'][0]['text'] as String;
        final clean = text
            .replaceAll('```json', '')
            .replaceAll('```', '')
            .trim();
        final parsed = jsonDecode(clean);

        return CheckResult(
          message: message,
          riskPercent: parsed['riskPercent'] as int,
          riskLevel: parsed['riskLevel'] as String,
          explanation: parsed['explanation'] as String,
          reasons: List<String>.from(parsed['reasons']),
          checkedAt: DateTime.now(),
        );
      } else {
        print('Gemini ошибка: ${response.statusCode} ${response.body}');
      }
    } catch (e) {
      print('Ошибка запроса: $e');
    }

    // 
    return CheckResult(
      message: message,
      riskPercent: offlineRisk,
      riskLevel: offlineRisk >= 70
          ? 'danger'
          : offlineRisk >= 30
              ? 'warning'
              : 'safe',
      explanation: AppStrings.isKyrgyz
          ? offlineReasons.isNotEmpty
              ? 'Шектүү белгилер табылды.'
              : 'Алдамчылыктын белгилери табылган жок.'
          : offlineReasons.isNotEmpty
              ? 'Обнаружены подозрительные признаки мошенничества.'
              : 'Явных признаков мошенничества не найдено.',
      reasons: offlineReasons,
      checkedAt: DateTime.now(),
    );
  }
}