import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/check_result.dart';
import '../services/contact_service.dart';
import '../services/sms_service.dart';
import '../utils/app_strings.dart';

class ResultScreen extends StatefulWidget {
  final CheckResult result;
  const ResultScreen({super.key, required this.result});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  String _trustedName = 'близкому';
  bool _smsSending = false;
  bool _smsSent = false;
  String _smsStatusText = '';

  @override
  void initState() {
    super.initState();
    _loadTrustedName();
    // автоматически отправляем SMS если danger
    if (widget.result.riskLevel == 'danger') {
      _autoSendSms();
    }
  }

  Future<void> _loadTrustedName() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _trustedName = prefs.getString('trusted_name') ?? 'близкому';
    });
  }

  Future<void> _autoSendSms() async {
    final prefs = await SharedPreferences.getInstance();
    final phone = prefs.getString('trusted_phone') ?? '';
    if (phone.isEmpty) {
      setState(() => _smsStatusText = AppStrings.isKyrgyz
          ? 'Жөндөөлөрдөн номерди киргизиңиз'
          : 'Укажите номер близкого в настройках');
      return;
    }

    setState(() {
      _smsSending = true;
      _smsStatusText = AppStrings.isKyrgyz
          ? 'SMS жөнөтүлүүдө...'
          : 'Отправляем SMS $_trustedName...';
    });

    final result = await SmsService.sendAlertSms(
      phoneNumber: phone,
      dangerMessage: widget.result.message,
      riskPercent: widget.result.riskPercent,
    );

    setState(() {
      _smsSending = false;
      _smsSent = result.success;
      _smsStatusText = result.success
          ? (AppStrings.isKyrgyz
              ? 'SMS $_trustedName жөнөтүлдү ✓'
              : 'SMS отправлено $_trustedName ✓')
          : result.message;
    });
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Future<void> _onWhatsApp() async {
    final phone = await ContactService.getTrustedPhone();
    if (phone.isEmpty) {
      _showSnack(AppStrings.noTrustedPhone);
      return;
    }
    final ok = await ContactService.sendWhatsApp(
      phone: phone,
      dangerMessage: widget.result.message,
      riskPercent: widget.result.riskPercent,
    );
    if (!ok && mounted) _showSnack(AppStrings.whatsappNotFound);
  }

  Future<void> _onCall() async {
    final phone = await ContactService.getTrustedPhone();
    if (phone.isEmpty) {
      _showSnack(AppStrings.noTrustedPhone);
      return;
    }
    final ok = await ContactService.callTrusted(phone);
    if (!ok && mounted) _showSnack(AppStrings.callNotAvailable);
  }

  Future<void> _onSmsManual() async {
    final phone = await ContactService.getTrustedPhone();
    if (phone.isEmpty) {
      _showSnack(AppStrings.noTrustedPhone);
      return;
    }
    await ContactService.sendSmsToTrusted(
      phone: phone,
      dangerMessage: widget.result.message,
      riskPercent: widget.result.riskPercent,
    );
  }

  Color get _bgColor {
    switch (widget.result.riskLevel) {
      case 'danger': return const Color(0xFFFFEBEE);
      case 'warning': return const Color(0xFFFFF8E1);
      default: return const Color(0xFFE8F5E9);
    }
  }

  Color get _accentColor {
    switch (widget.result.riskLevel) {
      case 'danger': return const Color(0xFFD32F2F);
      case 'warning': return const Color(0xFFE65100);
      default: return const Color(0xFF2E7D32);
    }
  }

  IconData get _icon {
    switch (widget.result.riskLevel) {
      case 'danger': return Icons.dangerous_rounded;
      case 'warning': return Icons.warning_rounded;
      default: return Icons.verified_rounded;
    }
  }

  String get _title {
    switch (widget.result.riskLevel) {
      case 'danger': return AppStrings.danger;
      case 'warning': return AppStrings.warning;
      default: return AppStrings.safe;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: _bgColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: _accentColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          AppStrings.resultTitle,
          style: TextStyle(
              color: _accentColor, fontWeight: FontWeight.w600),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [

            Icon(_icon, size: 80, color: _accentColor),
            const SizedBox(height: 16),

            Text(
              _title,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: _accentColor,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: _accentColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(50),
              ),
              child: Text(
                '${AppStrings.riskLevel}: ${widget.result.riskPercent}%',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: _accentColor,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // SMS статус — только при danger
            if (widget.result.riskLevel == 'danger') ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _smsSent
                      ? const Color(0xFFE8F5E9)
                      : _smsSending
                          ? const Color(0xFFEEEDFE)
                          : const Color(0xFFFFF3E0),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _smsSent
                        ? const Color(0xFF2E7D32)
                        : _smsSending
                            ? const Color(0xFF534AB7)
                            : const Color(0xFFE65100),
                    width: 0.5,
                  ),
                ),
                child: Row(
                  children: [
                    _smsSending
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Color(0xFF534AB7)),
                          )
                        : Icon(
                            _smsSent
                                ? Icons.check_circle_outline
                                : Icons.sms_outlined,
                            color: _smsSent
                                ? const Color(0xFF2E7D32)
                                : const Color(0xFFE65100),
                            size: 22,
                          ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _smsStatusText,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: _smsSent
                              ? const Color(0xFF2E7D32)
                              : _smsSending
                                  ? const Color(0xFF534AB7)
                                  : const Color(0xFFE65100),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                widget.result.explanation,
                style: const TextStyle(
                    fontSize: 18,
                    color: Color(0xFF1A1A2E),
                    height: 1.5),
              ),
            ),

            if (widget.result.reasons.isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.whyDanger,
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 12),
                    ...widget.result.reasons.map((r) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.circle,
                                  size: 8, color: _accentColor),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(r,
                                    style: const TextStyle(
                                        fontSize: 16,
                                        height: 1.4)),
                              ),
                            ],
                          ),
                        )),
                  ],
                ),
              ),
            ],

            if (widget.result.riskLevel == 'danger') ...[
              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.message, size: 20),
                  label: Text(
                    '${AppStrings.whatsappBtn} $_trustedName',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  onPressed: _onWhatsApp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF25D366),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                ),
              ),
              const SizedBox(height: 10),

              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.phone, size: 20),
                  label: Text(
                    '${AppStrings.callBtn} $_trustedName',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  onPressed: _onCall,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD32F2F),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                ),
              ),
              const SizedBox(height: 10),

              SizedBox(
                width: double.infinity,
                height: 56,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.sms_outlined, size: 20),
                  label: Text(
                    '${AppStrings.smsBtn} $_trustedName',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  onPressed: _onSmsManual,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFF4A3FBA)),
                    foregroundColor: const Color(0xFF4A3FBA),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ],

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: _accentColor),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: Text(
                  AppStrings.backBtn,
                  style: TextStyle(fontSize: 16, color: _accentColor),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}