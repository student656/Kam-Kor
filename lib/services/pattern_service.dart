class PatternService {
  static const List<Map<String, dynamic>> _patterns = [
    {
      'keywords': ['пин', 'pin', 'пин-код', 'cvv', 'секретный код', 'код карты'],
      'weight': 90,
      'reason': 'Запрос PIN-кода или секретного кода — банки никогда так не делают',
    },
    {
      'keywords': ['заблокирован', 'заморожен', 'приостановлен', 'срочно разблокировать'],
      'weight': 75,
      'reason': 'Угроза блокировки счёта для создания паники',
    },
    {
      'keywords': ['авария', 'больница', 'скорая', 'попал в беду', 'срочно деньги', 'переведи'],
      'weight': 80,
      'reason': 'Схема «родственник в беде» — классическое мошенничество',
    },
    {
      'keywords': ['выиграл', 'победитель', 'приз', 'лотерея', 'получи деньги'],
      'weight': 85,
      'reason': 'Ложный выигрыш — требуют заплатить «налог» или «комиссию»',
    },
    {
      'keywords': ['гкнб', 'милиция', 'прокуратура', 'уголовное дело', 'арест'],
      'weight': 88,
      'reason': 'Мошенники представляются сотрудниками госорганов КР',
    },
    {
      'keywords': ['инвестиц', 'вложи', 'доход 100%', 'быстрый заработок', 'криптовалют'],
      'weight': 70,
      'reason': 'Признаки финансовой пирамиды или мошеннической инвестиции',
    },
    {
      'keywords': ['никому не говори', 'держи в тайне', 'не рассказывай детям'],
      'weight': 95,
      'reason': 'Мошенники специально изолируют жертву от близких',
    },
    {
      'keywords': ['перейди по ссылке', 'скачай приложение', 'установи программу'],
      'weight': 80,
      'reason': 'Попытка установить вредоносное ПО или украсть данные',
    },
  ];

  static Map<String, dynamic> quickCheck(String text) {
    final lower = text.toLowerCase();
    int maxWeight = 0;
    final triggeredReasons = <String>[];

    for (final pattern in _patterns) {
      final keywords = pattern['keywords'] as List<String>;
      final weight = pattern['weight'] as int;
      final reason = pattern['reason'] as String;

      for (final kw in keywords) {
        if (lower.contains(kw)) {
          if (weight > maxWeight) maxWeight = weight;
          if (!triggeredReasons.contains(reason)) {
            triggeredReasons.add(reason);
          }
          break;
        }
      }
    }

    return {
      'riskPercent': maxWeight,
      'reasons': triggeredReasons,
      'needsAI': maxWeight > 30, 
    };
  }
}