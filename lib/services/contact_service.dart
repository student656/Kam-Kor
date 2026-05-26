import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ContactService {

  static Future<String> getTrustedPhone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('trusted_phone') ?? '';
  }

  static Future<String> getTrustedName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('trusted_name') ?? 'близкому';
  }

  static Future<bool> callTrusted(String phone) async {
    final uri = Uri.parse('tel:$phone');
    try {
      return await launchUrl(uri);
    } catch (e) {
      return false;
    }
  }

  static Future<bool> sendSmsToTrusted({
    required String phone,
    required String dangerMessage,
    required int riskPercent,
  }) async {
    final short = dangerMessage.length > 60
        ? '${dangerMessage.substring(0, 60)}...'
        : dangerMessage;

    final body = Uri.encodeComponent(
      '⚠ ElderGuard: Угроза $riskPercent%! '
      'Ваш близкий получил подозрительное сообщение: «$short» '
      'Срочно позвоните ему!',
    );

    final smsUri = Uri.parse('sms:$phone?body=$body');

    try {
      if (await canLaunchUrl(smsUri)) {
        return await launchUrl(smsUri);
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> sendWhatsApp({
    required String phone, 
    required String dangerMessage,
    required int riskPercent,
  }) async {
    final short = dangerMessage.length > 60
        ? '${dangerMessage.substring(0, 60)}...'
        : dangerMessage;

    final text = Uri.encodeComponent(
      '⚠️ ElderGuard: Обнаружена угроза ($riskPercent%)!\n'
      'Ваш близкий получил подозрительное сообщение.\n'
      'Сообщение: «$short»\n'
      'Срочно позвоните ему!',
    );

    final uri = Uri.parse('https://wa.me/$phone?text=$text');
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      return false;
    }
  }
}