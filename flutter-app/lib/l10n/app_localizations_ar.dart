// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'DOSE';

  @override
  String get errNicknameTaken =>
      'هذا الاسم المستعار مستخدم بالفعل. ارجع واختر اسمًا آخر.';

  @override
  String get sessionExpired => 'انتهت جلستك. سجّل الدخول من جديد.';

  @override
  String get stepTwoOfTwo => 'الخطوة 2 من 2';

  @override
  String get waitingTitle => 'اقتربنا';

  @override
  String get waitingBadge => 'في الانتظار';

  @override
  String get linkSentEmail => 'تم إرسال الرابط بالبريد الإلكتروني';

  @override
  String get checkAgain => 'تحقق مرة أخرى';

  @override
  String get resendGuardianLink => 'إعادة إرسال الرابط إلى وليّ الأمر';

  @override
  String get resendGuardianSuccess =>
      'تم قبول طلب رابط جديد. اطلب من وليّ أمرك التحقق من صندوق الوارد والبريد غير المرغوب فيه قريبًا.';

  @override
  String get resendGuardianWait => 'انتظر دقيقتين قبل طلب رابط آخر.';

  @override
  String get resendGuardianUnavailable =>
      'لم يعد الحساب بانتظار تأكيد وليّ الأمر. تحقّق من حالة الحساب.';

  @override
  String get stillWaiting => 'ما زلنا ننتظر وليّ أمرك.';

  @override
  String get scoreEyebrow => 'نتيجة خطر التسوّس لديك';

  @override
  String get bandVeryLow => 'منخفض جدًا';

  @override
  String get bandLow => 'منخفض';

  @override
  String get bandModerate => 'متوسط';

  @override
  String get bandHigh => 'مرتفع';

  @override
  String get bandVeryHigh => 'مرتفع جدًا';

  @override
  String get biggestPieces => 'أكبر أجزاء نتيجتك';

  @override
  String get entryBrushing => 'التنظيف';

  @override
  String get entrySugar => 'الحلويات';

  @override
  String get entryFlossing => 'خيط الأسنان';

  @override
  String get entryVisit => 'زيارة الطبيب';

  @override
  String get entryFamily => 'العائلة';

  @override
  String get entryStreak => 'السلسلة';

  @override
  String get entryLastHabit => 'آخر تنظيف';

  @override
  String get entryAge => 'العمر';

  @override
  String tipBrushing(int points) {
    return 'نظّف أسنانك مرتين يوميًا وقد تنخفض نتيجتك بما يصل إلى $points نقطة.';
  }

  @override
  String tipSugar(int points) {
    return 'قلّل من الحلويات وقد تنخفض نتيجتك بما يصل إلى $points نقطة.';
  }

  @override
  String tipFlossing(int points) {
    return 'استعمل خيط الأسنان كل يوم وقد تنخفض نتيجتك بما يصل إلى $points نقطة.';
  }

  @override
  String tipVisit(int points) {
    return 'احجز موعدًا عند طبيب الأسنان وقد تنخفض نتيجتك بما يصل إلى $points نقطة.';
  }

  @override
  String tipStreak(int points) {
    return 'حافظ على سلسلة تنظيف أسنانك وقد تنخفض نتيجتك بما يصل إلى $points نقطة.';
  }

  @override
  String tipLastHabit(int points) {
    return 'نظّف أسنانك كل مساء وقد تنخفض نتيجتك بما يصل إلى $points نقطة.';
  }

  @override
  String get tipNone => 'أحسنت! واصل عاداتك.';

  @override
  String get scoreDisclaimer => 'نتيجة عادات وليست تشخيصًا. تتجدد كل 30 يومًا.';

  @override
  String get seeTonightsDose => 'اعرض جرعة الليلة';

  @override
  String gaugeSemantics(int score, String band) {
    return 'النتيجة $score من 100، $band';
  }

  @override
  String get loginTitle => 'مرحبًا بعودتك';

  @override
  String get loginSubtitle => 'سجّل الدخول باسمك المستعار وكلمة المرور.';

  @override
  String get loginButton => 'تسجيل الدخول';

  @override
  String get loginErrorInvalid => 'الاسم المستعار أو كلمة المرور غير صحيحة.';

  @override
  String get loginErrorLocked => 'محاولات كثيرة. أعد المحاولة بعد 15 دقيقة.';

  @override
  String get loginErrorNetwork =>
      'تعذّر الوصول إلى الخادم. تحقق من اتصالك وأعد المحاولة.';

  @override
  String get loginErrorGeneric => 'حدث خطأ. أعد المحاولة.';

  @override
  String get waitingGuardian => 'ننتظر تأكيد أحد والديك أو وليّ أمرك.';

  @override
  String get quizEyebrow => 'ابنِ درعك';

  @override
  String quizProgress(int current, int total) {
    return '$current من $total';
  }

  @override
  String get quizNoJudgment =>
      'بدون أحكام. الإجابات الصادقة تبني الدرع المناسب.';

  @override
  String get quizNext => 'السؤال التالي';

  @override
  String get quizFinish => 'اعرض نتيجتي';

  @override
  String get qBrushing => 'كم مرة تنظّف أسنانك؟';

  @override
  String get brushTwice => 'مرتين في اليوم';

  @override
  String get brushOnce => 'مرة واحدة في اليوم';

  @override
  String get brushFew => 'عدة مرات في الأسبوع';

  @override
  String get brushRemember => 'بصراحة، عندما أتذكر';

  @override
  String get qSweets => 'كم من الحلويات تتناول في يوم عادي؟';

  @override
  String get sweetsNone => 'لا شيء';

  @override
  String get sweetsOne => '1';

  @override
  String get sweetsTwo => '2';

  @override
  String get sweetsThree => '3';

  @override
  String get sweetsFourPlus => '4 أو أكثر';

  @override
  String get qFlossing => 'كم مرة تستعمل خيط الأسنان؟';

  @override
  String get flossDaily => 'كل يوم';

  @override
  String get flossSometimes => 'أحيانًا';

  @override
  String get flossNever => 'أبدًا';

  @override
  String get qCheckup => 'متى زرت طبيب الأسنان آخر مرة؟';

  @override
  String get visitUnder6 => 'منذ أقل من 6 أشهر';

  @override
  String get visit6to12 => 'منذ 6 إلى 12 شهرًا';

  @override
  String get visitOver12 => 'منذ أكثر من سنة';

  @override
  String get visitNever => 'لم أزره أبدًا';

  @override
  String get qFamily => 'هل التسوّس شائع في عائلتك؟';

  @override
  String get familyNo => 'لا';

  @override
  String get familyYes => 'نعم';

  @override
  String get familyUnknown => 'لا أعرف';

  @override
  String get qStreak => 'منذ كم يوم متتالٍ تحافظ على روتين تنظيف أسنانك؟';

  @override
  String get streak7 => '7 أيام أو أكثر';

  @override
  String get streak1to6 => 'من 1 إلى 6 أيام';

  @override
  String get streakNone => 'لا شيء حاليًا';

  @override
  String get qLastBrush => 'متى نظّفت أسنانك آخر مرة؟';

  @override
  String get lastToday => 'اليوم';

  @override
  String get lastYesterday => 'أمس';

  @override
  String get last2to6 => 'منذ 2 إلى 6 أيام';

  @override
  String get last7plus => 'منذ 7 أيام أو أكثر';

  @override
  String get qBedtime => 'في أي ساعة تنام عادةً؟';

  @override
  String get bedtimeHint => 'تُضبط تذكيراتك حول هذه الساعة.';

  @override
  String get bedtimeChange => 'غيّر الوقت';

  @override
  String get stepOneOfTwo => 'الخطوة 1 من 2';

  @override
  String get consentHeading => 'قبل أن نبدأ';

  @override
  String get consentSubheading =>
      'أقل من 18 سنة؟ يؤكد أحد الوالدين أو وليّ الأمر أيضًا.';

  @override
  String get whatDoseKeeps => 'ما يحتفظ به DOSE';

  @override
  String get keepsItemLogs =>
      'إجابات الاستبيان وتنظيف الأسنان والمزاج والحلويات التي يصرّح بها المستخدم.';

  @override
  String get keepsItemNickname => 'اسم مستعار للفرق، وليس اسمك الحقيقي أبدًا';

  @override
  String get whatDoseNeverDoes => 'ما لا يفعله DOSE أبدًا';

  @override
  String get neverItemAds => 'لا إعلانات. نتيجتك تبقى خاصة.';

  @override
  String get agreeToUse => 'أوافق على استخدام DOSE';

  @override
  String get guardianLabel => 'وليّ الأمر';

  @override
  String get guardianLinkHint =>
      'يُرسل رابط التأكيد إلى وليّ أمرك عبر البريد الإلكتروني فقط.';

  @override
  String get helpResearch => 'ساعد في البحث';

  @override
  String get helpResearchHint => 'اختياري · غير متاح حاليًا.';

  @override
  String get languageLabel => 'اللغة';

  @override
  String get startMyDose => 'ابدأ جرعتي';

  @override
  String get welcomeTagline =>
      'أسنانك لها مستقبل. دقيقتان في اليوم تبقيها لامعة.';

  @override
  String get plaqzorLine => 'يكبر PLAQZOR وأنت نائم. لكن ليس لوقت طويل.';

  @override
  String get alreadyHaveAccount => 'لدي حساب بالفعل';

  @override
  String get comingSoon => 'قريبًا';

  @override
  String get ageNotice => 'للأعمار من 10 إلى 19 سنة · صُنع في المغرب';

  @override
  String get continueButton => 'متابعة';

  @override
  String get fieldRequired => 'مطلوب';

  @override
  String get accountTitle => 'ملفك الشخصي';

  @override
  String get accountIntro => 'أخبرنا قليلًا عنك. لا نحتاج إلى اسمك الحقيقي.';

  @override
  String get birthMonthLabel => 'شهر الميلاد';

  @override
  String get birthYearLabel => 'سنة الميلاد';

  @override
  String get ageNotEligible =>
      'DOSE مخصص للأعمار من 10 إلى 19 سنة، لذلك لا يمكننا إنشاء حساب لعمرك.';

  @override
  String get pseudonymLabel => 'اسم مستعار';

  @override
  String get pseudonymHelper => 'ليس اسمك الحقيقي. من 3 إلى 50 حرفًا.';

  @override
  String get pseudonymError => 'استخدم من 3 إلى 50 حرفًا.';

  @override
  String get passwordLabel => 'كلمة المرور';

  @override
  String get passwordHelper => '8 أحرف على الأقل.';

  @override
  String get passwordError => 'يجب أن تحتوي كلمة المرور على 8 أحرف على الأقل.';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get contactSectionTitle => 'كيف يمكننا التواصل معك؟';

  @override
  String get contactEmail => 'البريد الإلكتروني';

  @override
  String get contactPhone => 'الهاتف';

  @override
  String get emailLabel => 'عنوان البريد الإلكتروني';

  @override
  String get phoneLabel => 'رقم الهاتف';

  @override
  String get emailError => 'أدخل عنوان بريد إلكتروني صالحًا.';

  @override
  String get phoneError => 'أدخل رقم هاتف صالحًا، مثل +212600000000.';

  @override
  String get consentTitle => 'الموافقات';

  @override
  String get consentIntro =>
      'قبل أن نبدأ، نحتاج إلى موافقتك. يمكنك سحبها في أي وقت من الإعدادات.';

  @override
  String get guardianSectionTitle => 'والدك أو وليّ أمرك';

  @override
  String get guardianExplanation =>
      'عمرك أقل من 18 سنة، لذلك سنرسل رابط تأكيد إلى أحد والديك أو وليّ أمرك. يمكنك البدء بعد موافقته.';

  @override
  String get consentRequiredBadge => 'إلزامي';

  @override
  String get consentOptionalBadge => 'اختياري';

  @override
  String get consentAppUseTitle => 'استخدام DOSE';

  @override
  String get consentAppUseBody =>
      'أوافق على استخدام DOSE وعلى جمع عاداتي في تنظيف الأسنان وإجاباتي، كما هو موضح في إشعار الخصوصية.';

  @override
  String get consentDentistTitle => 'المشاركة مع طبيب أسنان';

  @override
  String get consentDentistBody =>
      'يمكن لطبيب الأسنان الاطلاع على نتيجتي وعاداتي. يمكنني إيقاف المشاركة في أي وقت.';

  @override
  String get consentResearchTitle => 'البحث العلمي';

  @override
  String get consentResearchBody =>
      'قد تُستخدم بياناتي، دون اسمي، في دراسة بحثية. رفضي لا يغيّر شيئًا في طريقة استخدامي لـ DOSE.';

  @override
  String get consentAppUseHint => 'اقبل استخدام DOSE للمتابعة.';

  @override
  String get registrationPlaceholder =>
      'سيتم إرسال التسجيل هنا في الخطوة التالية.';

  @override
  String get consentNoDiagnosis =>
      'تعكس هذه النتيجة عاداتك، لا حالة أسنانك. طبيب الأسنان وحده يستطيع فحص أسنانك.';

  @override
  String get neverItemNoChat => 'لا دردشة ولا ملفات شخصية عامة.';

  @override
  String get neverItemNoLocation => 'لا تتبّع للموقع الجغرافي.';

  @override
  String get neverItemNoSale => 'لا تُباع بياناتك أبدًا.';

  @override
  String get backToLogin => 'العودة إلى تسجيل الدخول';

  @override
  String get guardianRefusedBody =>
      'سيبقى حسابك غير مفعّل. تحدث مع ولي أمرك إذا أردت طلب تأكيد جديد.';

  @override
  String get guardianRefusedTitle => 'رفض وليّ أمرك الطلب';
}
