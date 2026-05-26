class AppStrings {
  static bool isKyrgyz = false;

  static String get appTitle => 'KamKor';
  static String get checkMessage =>
      isKyrgyz ? 'Билдирүүнү текшерүү' : 'Проверить сообщение';
  static String get checkButton =>
      isKyrgyz ? 'Текшерүү' : 'Проверить сообщение';
  static String get hintText => isKyrgyz
      ? 'Мисалы: «Силердин эсебиңиз бөгөттөлдү...»'
      : 'Например: «Ваш счёт заблокирован. Срочно позвоните...»';
  static String get subtitle => isKyrgyz
      ? 'Шектүү билдирүүнү киргизиңиз — ЖИ секундада текшерет'
      : 'Вставьте подозрительное сообщение — ИИ проверит за секунды';
  static String get noSave => isKyrgyz
      ? 'Билдирүүлөр серверде сакталбайт'
      : 'Ваши сообщения не сохраняются на сервере';
  static String get history => isKyrgyz ? 'Тарых' : 'История';
  static String get settings => isKyrgyz ? 'Жөндөөлөр' : 'Настройки';
  static String get resultTitle =>
      isKyrgyz ? 'Текшерүү жыйынтыгы' : 'Результат проверки';
  static String get danger =>
      isKyrgyz ? 'КОРКУНУЧТУУ — БУЛ АЛДАМЧЫЛАР' : 'ОПАСНО — ЭТО МОШЕННИКИ';
  static String get warning => isKyrgyz ? 'ШЕКТҮҮ' : 'ПОДОЗРИТЕЛЬНО';
  static String get safe => isKyrgyz ? 'КООПСУЗ' : 'БЕЗОПАСНО';
  static String get riskLevel =>
      isKyrgyz ? 'Коркунуч деңгээли' : 'Уровень опасности';
  static String get whyDanger =>
      isKyrgyz ? 'Эмне үчүн коркунучтуу:' : 'Почему это опасно:';
  static String get whatsappBtn =>
      isKyrgyz ? 'WhatsApp жибер' : 'WhatsApp';
  static String get callBtn => isKyrgyz ? 'Чалуу' : 'Позвонить';
  static String get smsBtn => isKyrgyz ? 'SMS жибер' : 'SMS';
  static String get backBtn => isKyrgyz
      ? 'Башка билдирүүнү текшерүү'
      : 'Проверить другое сообщение';
  static String get trustedPerson =>
      isKyrgyz ? 'Ишенимдүү адам' : 'Доверенный человек';
  static String get trustedDesc => isKyrgyz
      ? 'Коркунуч табылганда KamKor SMS жөнөтөт'
      : 'При обнаружении угрозы KamKor отправит SMS этому человеку';
  static String get namePlaceholder => isKyrgyz
      ? 'Аты (мисалы: Кызым Айгүл)'
      : 'Имя (например: Дочь Айгуль)';
  static String get phonePlaceholder => isKyrgyz
      ? 'Телефон номери (996XXXXXXXXX)'
      : 'Номер телефона (996XXXXXXXXX)';
  static String get saveBtn => isKyrgyz ? 'Сактоо' : 'Сохранить';
  static String get saved => isKyrgyz ? '✓ Сакталды!' : '✓ Сохранено!';
  static String get howItWorks =>
      isKyrgyz ? 'Коргоо кантип иштейт:' : 'Как работает защита:';
  static String get howItWorksDesc => isKyrgyz
      ? '1. Шектүү билдирүүнү текшересиз\n'
          '2. ЖИ коркунучту аныктайт\n'
          '3. Ишенимдүү адамга SMS кетет\n'
          '4. Жакындарыңыз чалып жардам берет'
      : '1. Вы проверяете подозрительное сообщение\n'
          '2. ИИ определяет угрозу\n'
          '3. SMS уходит доверенному лицу\n'
          '4. Близкий перезванивает и помогает';
  static String get noTrustedPhone => isKyrgyz
      ? 'Жөндөөлөрдөн номерди киргизиңиз'
      : 'Сначала укажите номер близкого в настройках';
  static String get whatsappNotFound =>
      isKyrgyz ? 'WhatsApp табылган жок' : 'WhatsApp не найден';
  static String get callNotAvailable => isKyrgyz
      ? 'Браузерде чалуу мүмкүн эмес'
      : 'Звонок недоступен в браузере';

  static String aiPrompt(String message) => isKyrgyz
      ? '''Сен Кыргызстандагы алдамчылардан карыяларды коргоо системасысың.

Бул билдирүүнү талда: "$message"

ТЕКШИ JSON форматта гана жооп бер, markdown жок, башка эч нерсе жок:
{
  "riskPercent": 0дон 100гө чейин бүтүн сан,
  "riskLevel": "safe" же "warning" же "danger",
  "explanation": "кыргыз тилинде жөнөкөй түшүндүрмө 1-2 сүйлөм, карыяга түшүнүктүү болсун",
  "reasons": ["себеп 1", "себеп 2"]
}

Эрежелер:
- danger (70-100): алдамчылыктын так белгилери бар
- warning (30-69): шектүү, текшерүү керек
- safe (0-29): коопсуз
- Кыргызстандын контекстин эске ал — банктар, ГКНБ, мобилдик операторлор
- Карыяга сүйлөгөндөй жөнөкөй түшүндүр'''
      : '''Ты — система защиты пожилых людей от мошенников в Кыргызстане.

Проанализируй сообщение: "$message"

Ответь ТОЛЬКО в формате JSON без markdown, без пояснений, без лишнего текста:
{
  "riskPercent": целое число от 0 до 100,
  "riskLevel": "safe" или "warning" или "danger",
  "explanation": "объяснение простыми словами для пожилого человека 1-2 предложения",
  "reasons": ["причина 1", "причина 2"]
}

Правила:
- danger (70-100): явные признаки мошенничества
- warning (30-69): подозрительно, стоит перепроверить
- safe (0-29): безопасно
- Учитывай контекст Кыргызстана — банки, ГКНБ, Оптима, Бакай, МТС, Beeline
- Объясняй просто — как будто говоришь с бабушкой
- Будь точным — не пугай понапрасну, но и не пропускай реальные угрозы''';
}