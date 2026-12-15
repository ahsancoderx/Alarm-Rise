// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppL10nAr extends AppL10n {
  AppL10nAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'رايز كويست';

  @override
  String get language => 'اللغة';

  @override
  String get chooseLanguage => 'اختر اللغة';

  @override
  String get languageSystem => 'لغة النظام';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get premiumTitle => 'رايز كويست بريميوم';

  @override
  String get premiumTagline => 'استيقظ بشكل أفضل. ارتقِ كل يوم.';

  @override
  String get restorePurchases => 'استعادة المشتريات';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get unlockWithPremium => 'افتح بالبريميوم';

  @override
  String get quickWorkout => 'تمرين سريع';

  @override
  String get unlockQuickWorkout => 'افتح التمرين السريع';

  @override
  String startExercise(String exercise) {
    return 'ابدأ $exercise';
  }

  @override
  String workoutsCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تمرين مكتمل',
      many: '$count تمرينًا مكتملًا',
      few: '$count تمارين مكتملة',
      two: 'تمرينان مكتملان',
      one: 'تمرين واحد مكتمل',
      zero: 'لا توجد تمارين مكتملة',
    );
    return '$_temp0';
  }

  @override
  String get workoutXpNote => 'تحصل على نقاط الخبرة لأول 3 تمارين كل يوم.';

  @override
  String freeWorkoutsLeft(int left, int total) {
    return 'تبقّى $left من $total تمارين مجانية';
  }

  @override
  String get freeWorkoutsUsedUp =>
      'انتهت التمارين المجانية. اشترك في بريميوم للمتابعة.';

  @override
  String get greetingNight => 'تصبح على خير';

  @override
  String get greetingMorning => 'صباح الخير';

  @override
  String get greetingAfternoon => 'مساء الخير';

  @override
  String get greetingEvening => 'مساء الخير';

  @override
  String greetingWithName(String greeting, String name) {
    return '$greeting، $name';
  }

  @override
  String dateLine(String weekday, int day, String month) {
    return '$weekday، $day $month';
  }

  @override
  String countdownDaysHours(int days, int hours) {
    return 'بعد $days يوم و$hours ساعة';
  }

  @override
  String countdownHoursMinutes(int hours, int minutes) {
    return 'بعد $hours ساعة و$minutes دقيقة';
  }

  @override
  String countdownMinutes(int minutes) {
    return 'بعد $minutes دقيقة';
  }

  @override
  String get countdownLessMinute => 'بعد أقل من دقيقة';

  @override
  String get nextAlarm => 'المنبه القادم';

  @override
  String get noAlarmSet => 'لا يوجد منبه';

  @override
  String get noAlarmSub => 'أنشئ منبه مهمة واستيقظ بهدف.';

  @override
  String get createAlarm => 'إنشاء منبه';

  @override
  String get goPremium => 'اشترك في بريميوم';

  @override
  String get premiumBannerSub => 'نغمات ومهام وإحصائيات';

  @override
  String get tryIt => 'جرّب';

  @override
  String get dayStreak => 'أيام متتالية';

  @override
  String get totalXp => 'إجمالي نقاط الخبرة';

  @override
  String levelN(int level) {
    return 'المستوى $level';
  }

  @override
  String xpToNextLevel(String xp) {
    return '$xp نقطة خبرة للمستوى التالي';
  }

  @override
  String get todaysQuests => 'مهام اليوم';

  @override
  String get questAlarmMission => 'أكمل مهمة المنبه';

  @override
  String questPrayAll(int done) {
    return 'صلِّ الصلوات الخمس ($done/5)';
  }

  @override
  String get done => 'تم';

  @override
  String xpPlus(int xp) {
    return '+$xp نقطة';
  }

  @override
  String get addHabitsHint => 'أضف عادات من تبويب الروتين.';

  @override
  String get habitDrinkWater => 'اشرب الماء';

  @override
  String get habitReadQuran => 'اقرأ القرآن';

  @override
  String get habitExercise => 'تمرّن';

  @override
  String get habitSleepEarly => 'نم قبل الساعة 11 مساءً';

  @override
  String get authSignIn => 'تسجيل الدخول';

  @override
  String get authRegister => 'حساب جديد';

  @override
  String get authCreateAccount => 'إنشاء حساب';

  @override
  String get authSendResetLink => 'إرسال رابط الاستعادة';

  @override
  String get authWelcomeBack => 'مرحبًا بعودتك';

  @override
  String get authCreateYourAccount => 'أنشئ حسابك';

  @override
  String get authResetPassword => 'إعادة تعيين كلمة المرور';

  @override
  String get authCheckInbox => 'تحقق من بريدك';

  @override
  String get authSubSignIn => 'سجّل الدخول لتواصل سلسلتك.';

  @override
  String get authSubRegister => 'احفظ سلسلتك ونقاطك ومنبهاتك بأمان.';

  @override
  String authSubSent(String email) {
    return 'أرسلنا رابط الاستعادة إلى $email';
  }

  @override
  String get authSubForgot =>
      'أدخل بريدك الإلكتروني وسنرسل لك رابط إعادة التعيين.';

  @override
  String get authFullName => 'الاسم الكامل';

  @override
  String get authEmail => 'البريد الإلكتروني';

  @override
  String get authPassword => 'كلمة المرور';

  @override
  String get authConfirmPassword => 'تأكيد كلمة المرور';

  @override
  String get authShowPassword => 'إظهار كلمة المرور';

  @override
  String get authHidePassword => 'إخفاء كلمة المرور';

  @override
  String get authEnterName => 'أدخل اسمك';

  @override
  String get authNameShort => 'الاسم قصير جدًا';

  @override
  String get authEnterEmail => 'أدخل بريدك الإلكتروني';

  @override
  String get authInvalidEmail => 'أدخل بريدًا إلكترونيًا صحيحًا';

  @override
  String get authEnterPassword => 'أدخل كلمة المرور';

  @override
  String get authMin6 => '6 أحرف على الأقل';

  @override
  String get authConfirmYourPassword => 'أكّد كلمة المرور';

  @override
  String get authPasswordsMismatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get authForgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get authOr => 'أو';

  @override
  String get authContinueGoogle => 'المتابعة باستخدام Google';

  @override
  String get authTerms => 'بالمتابعة فأنت توافق على الشروط وسياسة الخصوصية.';

  @override
  String get authBackToSignIn => 'العودة لتسجيل الدخول';

  @override
  String get authSentInfo =>
      'افتح البريد واضغط على الرابط لتعيين كلمة مرور جديدة. تحقق من البريد المزعج إن لم تجده.';

  @override
  String authResendIn(int seconds) {
    return 'إعادة الإرسال بعد $seconds ث';
  }

  @override
  String get authResend => 'إعادة إرسال الرابط';

  @override
  String get authUseDifferentEmail => 'استخدام بريد آخر';

  @override
  String get authResetSentAgain => 'تم إرسال رابط الاستعادة مرة أخرى.';

  @override
  String get errorGeneric => 'حدث خطأ ما. حاول مرة أخرى.';

  @override
  String get strengthMin6 => '6 أحرف كحد أدنى';

  @override
  String get strengthTooWeak => 'ضعيفة جدًا';

  @override
  String get strengthFair => 'مقبولة';

  @override
  String get strengthGood => 'جيدة';

  @override
  String get strengthStrong => 'قوية';

  @override
  String get errInvalidEmail => 'عنوان البريد الإلكتروني غير صالح.';

  @override
  String get errWrongCredentials =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get errEmailInUse => 'هذا البريد مسجّل بالفعل. جرّب تسجيل الدخول.';

  @override
  String get errWeakPassword => 'كلمة المرور ضعيفة. استخدم 6 أحرف على الأقل.';

  @override
  String get errNoInternet => 'لا يوجد اتصال بالإنترنت.';

  @override
  String get errTooManyAttempts => 'محاولات كثيرة. حاول لاحقًا.';

  @override
  String get errRecentLogin =>
      'لأسباب أمنية، سجّل الدخول مرة أخرى ثم أعد المحاولة.';

  @override
  String get errUserDisabled => 'تم تعطيل هذا الحساب.';

  @override
  String get errOpNotAllowed => 'طريقة تسجيل الدخول هذه غير مفعّلة بعد.';

  @override
  String get errDifferentCredential =>
      'يوجد حساب بهذا البريد بطريقة تسجيل دخول أخرى. جرّب طريقة مختلفة.';

  @override
  String get errGoogleFailed => 'فشل تسجيل الدخول عبر Google. حاول مرة أخرى.';

  @override
  String get cancel => 'إلغاء';

  @override
  String get profileTitle => 'الملف الشخصي';

  @override
  String get profileSignInTitle => 'سجّل الدخول إلى RiseQuest';

  @override
  String get profileSignInSub =>
      'احتفظ بنسخة احتياطية من سلسلتك ونقاط الخبرة، وحافظ على أمان بياناتك.';

  @override
  String get profileDefaultName => 'مستخدم RiseQuest';

  @override
  String get profileBadgePremium => 'بريميوم';

  @override
  String get profileBadgeFree => 'الخطة المجانية';

  @override
  String get profilePremiumIsActive => 'بريميوم مفعّل';

  @override
  String get profileUpgrade => 'الترقية إلى بريميوم';

  @override
  String get profileThanks => 'شكرًا على دعمك';

  @override
  String get profileAppearance => 'المظهر';

  @override
  String get themeSystem => 'النظام';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get profilePreferences => 'التفضيلات';

  @override
  String get profileTypingSound => 'صوت مهمة الكتابة';

  @override
  String get profileNotifications => 'الإشعارات والأذونات';

  @override
  String get profileNotificationsSub => 'تأكد من أن المنبهات تعمل في وقتها';

  @override
  String get profileSubscription => 'الاشتراك';

  @override
  String get profilePremiumActive => 'بريميوم مفعّل';

  @override
  String get profileRestore => 'استعادة المشتريات';

  @override
  String get profileRestoring => 'جارٍ التحقق من مشترياتك...';

  @override
  String get profileSupport => 'الدعم';

  @override
  String get profilePrivacy => 'سياسة الخصوصية';

  @override
  String get profileTerms => 'شروط الخدمة';

  @override
  String get profileAbout => 'حول RiseQuest';

  @override
  String get profileTagline => 'استيقظ. ارتقِ.';

  @override
  String get profileAccount => 'الحساب';

  @override
  String get profileSignOut => 'تسجيل الخروج';

  @override
  String get profileSignOutTitle => 'تسجيل الخروج؟';

  @override
  String get profileSignOutBody => 'يمكنك تسجيل الدخول مرة أخرى في أي وقت.';

  @override
  String get profileDelete => 'حذف الحساب';

  @override
  String get profileDeleteTitle => 'حذف الحساب؟';

  @override
  String get profileDeleteBody =>
      'سيتم حذف حسابك نهائيًا. لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get profileLinkError => 'تعذّر فتح الرابط.';
}
