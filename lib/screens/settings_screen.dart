import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _phoneController = TextEditingController();
  final _nameController = TextEditingController();
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _phoneController.text = prefs.getString('trusted_phone') ?? '';
    _nameController.text = prefs.getString('trusted_name') ?? '';
    setState(() {});
  }

  Future<void> _saveSettings() async {
    final phone = _phoneController.text.trim();
    final name = _nameController.text.trim();

    if (phone.isEmpty || name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Заполните имя и номер телефона')),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('trusted_phone', phone);
    await prefs.setString('trusted_name', name);

    setState(() => _saved = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _saved = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF4A3FBA),
        title: const Text('Настройки',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            const Text('Доверенный человек',
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A1A2E))),
            const SizedBox(height: 6),
            const Text(
                'При обнаружении угрозы KAMKOR автоматически отправит SMS этому человеку',
                style: TextStyle(fontSize: 14, color: Color(0xFF6B6B8A))),
            const SizedBox(height: 24),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE0DEFF), width: 1.5),
              ),
              child: TextField(
                controller: _nameController,
                style: const TextStyle(fontSize: 16),
                decoration: const InputDecoration(
                  labelText: 'Имя (например: Дочь Айгуль)',
                  labelStyle: TextStyle(color: Color(0xFF9B9BB5)),
                  prefixIcon: Icon(Icons.person_outline, color: Color(0xFF4A3FBA)),
                  border: InputBorder.none,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE0DEFF), width: 1.5),
              ),
              child: TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                style: const TextStyle(fontSize: 16),
                decoration: const InputDecoration(
                  labelText: 'Номер телефона (996XXXXXXXXX)',
                  labelStyle: TextStyle(color: Color(0xFF9B9BB5)),
                  prefixIcon: Icon(Icons.phone_outlined, color: Color(0xFF4A3FBA)),
                  border: InputBorder.none,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _saveSettings,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _saved
                      ? const Color(0xFF2E7D32)
                      : const Color(0xFF4A3FBA),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                child: Text(
                  _saved ? '✓ Сохранено!' : 'Сохранить',
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFEEEDFE),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Как работает защита:',
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF3C3489),
                          fontSize: 14)),
                  SizedBox(height: 8),
                  Text(
                      '1. Вы проверяете подозрительное сообщение\n'
                      '2. ИИ определяет угрозу (красный результат)\n'
                      '3. SMS автоматически уходит доверенному лицу\n'
                      '4. Близкий перезванивает и помогает',
                      style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF534AB7),
                          height: 1.6)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}