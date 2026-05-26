import 'dart:convert';
import 'package:http/http.dart' as http;

class SmsService {
  static const String _login = 'stud.freelanc7@gmail.com';   // email которым регистрировалась
  static const String _password = 'fragrantflower'; // пароль от аккаунта
  static const String _sender = 'SMSPRO.KG';
  static const String _apiUrl = 'http://localhost:8080/send-sms';

  static Future<SmsResult> sendAlertSms({
    required String phoneNumber,
    required String dangerMessage,
    required int riskPercent,
  }) async {
    final short = dangerMessage.length > 60
        ? '${dangerMessage.substring(0, 60)}...'
        : dangerMessage;

    final smsText =
        '⚠ KamKor: Угроза $riskPercent%! '
        'Ваш близкий получил подозрительное сообщение: '
        '«$short» Срочно позвоните!';

    try {
      final response = await http.post(
        Uri.parse(_apiUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'login': _login,
          'password': _password,
          'sender': _sender,
          'phones': [phoneNumber],
          'message': smsText,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final status = data['status'] as int? ?? -1;

        switch (status) {
          case 0:
            return SmsResult(success: true, message: 'SMS отправлено ✓');
          case 2:
            return SmsResult(success: false, message: 'Неверный логин или пароль');
          case 4:
            return SmsResult(success: false, message: 'Недостаточно средств');
          default:
            return SmsResult(success: false, message: 'Ошибка: ${data['message']}');
        }
      }
      return SmsResult(success: false, message: 'Ошибка сервера');
    } catch (e) {
      return SmsResult(success: false, message: 'Нет соединения');
    }
  }
}

class SmsResult {
  final bool success;
  final String message;
  SmsResult({required this.success, required this.message});
}