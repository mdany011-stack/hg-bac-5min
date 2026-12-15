class S {
  S(this.ar);
  final bool ar;

  static const _ar = <String, String>{
    'appName': 'HG 5 دقائق',
    'tagline': '5 دقائق. بلا حساب. تاريخ وجغرافيا الباك في جيبك.',
    'welcomeBody':
        '5 دقائق في اليوم لباكالوريا التاريخ والجغرافيا.\nتقدّمك يبقى على هذا الهاتف. لا حساب ولا إنترنت للمراجعة.',
    'ok': 'حسنًا، ابدأ',
    'histoire': 'التاريخ',
    'geo': 'الجغرافيا',
    'chooseSubject': 'اختر المادة',
    'sessionToday': 'حصة اليوم — 5 دقائق',
    'startSession': 'ابدأ الحصة',
    'resumeSession': 'أكمل الحصة',
    'streak': 'أيام متتالية',
    'progress': 'تقدّم الوحدة',
    'settings': 'إعدادات',
    'language': 'لغة الواجهة',
    'arabic': 'العربية',
    'french': 'Français',
    'privacyTitle': 'خصوصيتك',
    'privacyBody':
        'تقدّمك يُحفظ على هذا الهاتف داخل التطبيق. يختفي إذا حذفت التطبيق أو مسحت بياناته أو غيّرت الهاتف. هذا ليس حسابًا.',
    'adsNote':
        'إعلان بانر يظهر بعد نهاية الحصة فقط. لا إعلان أثناء المراجعة. إن لم يحمَّل (بدون شبكة) لا يوقف الحصة.',
    'notOfficial':
        'تطبيق مساعدة على المراجعة. البرنامج الرسمي هو برنامج وزارة التربية. ليست وثيقة رسمية للوزارة أو للديوان الوطني للامتحانات.',
    'knew': 'كنت أعرف',
    'almost': 'تقريبًا',
    'forgot': 'نسيت',
    'showAnswer': 'أظهر الجواب',
    'next': 'التالي',
    'endTitle': 'انتهت الحصة',
    'score': 'اليوم',
    'reviewTomorrow': 'مراجعة غدًا',
    'reviewInDays': 'مراجعة بعد {n} أيام',
    'close': 'إغلاق',
    'oftenExam': 'كثيرًا في الامتحان',
    'due': 'للمراجعة',
    'newCard': 'جديدة',
    'gentleReturn': 'نعود بهدوء.',
    'cards': 'بطاقات',
    'minutes': 'دقيقة',
    'offline': 'يعمل بلا شبكة',
    'publisher': 'الناشر: محمد شريف محي داني',
    'iosSoon': 'iOS قريبًا',
    'lesson': 'الوضعية',
    'unitDone': 'أحسنت، الوحدة تتقدّم.',
    'timer': 'الوقت',
  };

  static const _fr = <String, String>{
    'appName': 'HG 5 min',
    'tagline': '5 minutes. Pas de compte. Le HG du BAC dans ta poche.',
    'welcomeBody':
        '5 minutes par jour pour le HG du BAC.\nTa progression reste sur ce téléphone. Pas de compte. Révision hors-ligne.',
    'ok': 'OK, commencer',
    'histoire': 'Histoire',
    'geo': 'Géographie',
    'chooseSubject': 'Choisis la matière',
    'sessionToday': 'Session du jour — 5 min',
    'startSession': 'Démarrer la session',
    'resumeSession': 'Reprendre la session',
    'streak': 'Jours d’affilée',
    'progress': 'Avancement de l’unité',
    'settings': 'Réglages',
    'language': 'Langue de l’interface',
    'arabic': 'العربية',
    'french': 'Français',
    'privacyTitle': 'Ta vie privée',
    'privacyBody':
        'Ta progression est enregistrée sur cet appareil, dans l’app. Elle disparaît si tu désinstalles, vides les données, ou changes de téléphone. Ce n’est pas un compte.',
    'adsNote':
        'Une bannière s’affiche après la session seulement. Pas de pub pendant la révision. Hors-ligne : pas de pub, la session n’est pas bloquée.',
    'notOfficial':
        'Appui à la révision BAC. Le programme officiel est celui du MEN. Ceci n’est pas un document officiel MEN / ONPS / ONEC.',
    'knew': 'Je savais',
    'almost': 'Presque',
    'forgot': 'Oublié',
    'showAnswer': 'Afficher la réponse',
    'next': 'Suivant',
    'endTitle': 'Session terminée',
    'score': 'Aujourd’hui',
    'reviewTomorrow': 'Révision demain',
    'reviewInDays': 'Révision dans {n} jours',
    'close': 'Fermer',
    'oftenExam': 'Souvent à l’épreuve',
    'due': 'À revoir',
    'newCard': 'Nouvelle',
    'gentleReturn': 'On reprend doucement.',
    'cards': 'cartes',
    'minutes': 'min',
    'offline': 'Fonctionne hors-ligne',
    'publisher': 'Éditeur : Mohamed Cherif Mehi DANI',
    'iosSoon': 'iOS bientôt',
    'lesson': 'Situation',
    'unitDone': 'Bien. L’unité avance.',
    'timer': 'Temps',
  };

  String t(String key) => (ar ? _ar : _fr)[key] ?? key;

  String reviewIn(int days) {
    if (days <= 1) return t('reviewTomorrow');
    return t('reviewInDays').replaceAll('{n}', '$days');
  }
}
