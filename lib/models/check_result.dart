class CheckResult {
  final String message;
  final int riskPercent;
  final String riskLevel;
  final String explanation;
  final List<String> reasons;
  final DateTime checkedAt;

  CheckResult({
    required this.message,
    required this.riskPercent,
    required this.riskLevel,
    required this.explanation,
    required this.reasons,
    required this.checkedAt,
  });

  Map<String, dynamic> toJson() => {
    'message': message,
    'riskPercent': riskPercent,
    'riskLevel': riskLevel,
    'explanation': explanation,
    'reasons': reasons,
    'checkedAt': checkedAt.toIso8601String(),
  };

  factory CheckResult.fromJson(Map<String, dynamic> json) => CheckResult(
    message: json['message'],
    riskPercent: json['riskPercent'],
    riskLevel: json['riskLevel'],
    explanation: json['explanation'],
    reasons: List<String>.from(json['reasons']),
    checkedAt: DateTime.parse(json['checkedAt']),
  );
}