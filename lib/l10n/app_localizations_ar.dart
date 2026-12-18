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
  String get premiumTitle => 'RiseQuest Premium';

  @override
  String get premiumTagline => 'استيقظ بشكل أفضل. ارتقِ بمستواك كل يوم.';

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

  @override
  String get ok => 'حسنًا';

  @override
  String get am => 'ص';

  @override
  String get pm => 'م';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navAlarms => 'المنبهات';

  @override
  String get navRoutine => 'الروتين';

  @override
  String get navRewards => 'المكافآت';

  @override
  String get navProfile => 'الملف الشخصي';

  @override
  String get alarms => 'المنبهات';

  @override
  String get newAlarm => 'منبه جديد';

  @override
  String get editAlarm => 'تعديل المنبه';

  @override
  String get noAlarmsYet => 'لا توجد منبهات بعد';

  @override
  String get noAlarmsHint => 'اضغط على \"منبه جديد\" لإنشاء أول منبه.';

  @override
  String get takeRefPhotoFirst => 'التقط صورة مرجعية لمكانك أولًا';

  @override
  String get repeat => 'التكرار';

  @override
  String get referenceSpot => 'المكان المرجعي';

  @override
  String get workout => 'التمرين';

  @override
  String get typingLines => 'أسطر الكتابة';

  @override
  String linesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سطر',
      many: '$count سطرًا',
      few: '$count أسطر',
      two: 'سطران',
      one: 'سطر واحد',
    );
    return '$_temp0';
  }

  @override
  String get linesMatchTime => 'تتوافق الأسطر مع وقت المنبه.';

  @override
  String get sound => 'الصوت';

  @override
  String get alarmTone => 'نغمة المنبه';

  @override
  String get vibration => 'الاهتزاز';

  @override
  String get label => 'التسمية';

  @override
  String get labelHint => 'مثال: الفجر، النادي، الجامعة';

  @override
  String get saveAlarm => 'حفظ المنبه';

  @override
  String get soundOffFinish => 'تم كتم الصوت. أكمل المهمة لإيقاف المنبه.';

  @override
  String get unmuteSound => 'تشغيل الصوت';

  @override
  String get muteSound => 'كتم الصوت';

  @override
  String get muteSoundVibration => 'كتم الصوت (يبقى الاهتزاز)';

  @override
  String get skyInstruction =>
      'التقط صورة واضحة للسماء. اخرج أو اذهب إلى نافذة مفتوحة.';

  @override
  String get roomInstruction => 'اذهب إلى مكانك والتقط له صورة.';

  @override
  String get goodMorningRise => 'صباح الخير! حان وقت الاستيقاظ.';

  @override
  String get dismiss => 'إيقاف';

  @override
  String get chooseAlarmType => 'اختر نوع المنبه';

  @override
  String get whatWakeYou => 'ما الذي يوقظك؟';

  @override
  String get pickMission => 'اختر مهمة لإيقاف المنبه.';

  @override
  String get proHint => 'المهام التي تحمل هذه العلامة تحتاج إلى بريميوم.';

  @override
  String get catSimpleTitle => 'بسيط';

  @override
  String get catSimpleSub => 'اضغط فقط للإيقاف';

  @override
  String get catMathTitle => 'حساب';

  @override
  String get catMathSub => 'حل مسألة سريعة';

  @override
  String get catSkyTitle => 'صورة السماء';

  @override
  String get catSkySub => 'صوّر السماء';

  @override
  String get catRoomTitle => 'الغرفة';

  @override
  String get catRoomSub => 'صوّر مكانك';

  @override
  String get catFitnessTitle => 'النادي';

  @override
  String get catFitnessSub => 'قم بتمرين سريع';

  @override
  String get catFaceTitle => 'الوجه';

  @override
  String get catFaceSub => 'أظهر وجهك للكاميرا';

  @override
  String get catHuntTitle => 'البحث عن غرض';

  @override
  String get catHuntSub => 'جد غرضًا في المنزل';

  @override
  String get catTypingTitle => 'الكتابة';

  @override
  String get catTypingSub => 'اكتب أسطرًا تحفيزية';

  @override
  String get chooseExercise => 'اختر التمرين';

  @override
  String get exSquats => 'القرفصاء';

  @override
  String get exPushups => 'الضغط';

  @override
  String get exSitups => 'تمرين البطن';

  @override
  String get exJumpingJacks => 'القفز المفتوح';

  @override
  String get exLunges => 'الاندفاع';

  @override
  String get exPlank => 'البلانك';

  @override
  String get chooseFromPhone => 'اختر من الهاتف';

  @override
  String fileNotInApp(String name) {
    return 'الملف غير موجود في التطبيق: $name';
  }

  @override
  String get couldNotPlay => 'تعذّر تشغيل هذا الصوت';

  @override
  String get couldNotAddFile => 'تعذّرت إضافة هذا الملف';

  @override
  String get premiumToneHint =>
      'نغمة بريميوم. يمكنك الاستماع إليها، لكن الحفظ يتطلب بريميوم.';

  @override
  String get unlock => 'فتح';

  @override
  String get toneCatSounds => 'أصوات';

  @override
  String get toneCatMusic => 'موسيقى';

  @override
  String get toneCatNature => 'الطبيعة';

  @override
  String get toneCatBirds => 'طيور';

  @override
  String get toneCatRain => 'مطر وماء';

  @override
  String get toneCatCalm => 'هادئة';

  @override
  String get toneCatEnergetic => 'حماسية';

  @override
  String get toneCatClassic => 'كلاسيكية';

  @override
  String get toneCatIslamic => 'إسلامية';

  @override
  String get toneCatFunny => 'طريفة';

  @override
  String get toneCatDevice => 'جهازي';

  @override
  String get toneClassicAlarm => 'منبه كلاسيكي';

  @override
  String get toneDigitalBeep => 'صفير رقمي';

  @override
  String get toneRooster => 'الديك';

  @override
  String get toneMorningPiano => 'بيانو الصباح';

  @override
  String get toneSoftGuitar => 'غيتار هادئ';

  @override
  String get toneAzan => 'الأذان';

  @override
  String get toneFajrAzan => 'أذان الفجر';

  @override
  String get toneAzanSalah => 'أذان الصلاة';

  @override
  String get dashboardTitle => 'لوحة المتابعة';

  @override
  String get guide => 'الدليل';

  @override
  String get cloudBackup => 'نسخ احتياطي سحابي';

  @override
  String get backupDone => 'تم حفظ نسخة احتياطية في حسابك.';

  @override
  String get backupSignIn => 'سجّل الدخول من الملف الشخصي لحفظ بياناتك.';

  @override
  String get backupFailed => 'فشل النسخ الاحتياطي. تحقق من اتصالك.';

  @override
  String get tabOverview => 'نظرة عامة';

  @override
  String get tabAlarms => 'المنبهات';

  @override
  String get tabHabits => 'العادات';

  @override
  String get tabFitness => 'اللياقة';

  @override
  String get tabPrayers => 'الصلوات';

  @override
  String get gateInsightsTitle => 'رؤى ذكية';

  @override
  String get gateInsightsSub => 'اعرف ما يتحسن وما يحتاج إلى اهتمام.';

  @override
  String get gateActivityTitle => 'خريطة النشاط';

  @override
  String get gateActivitySub => 'اكتشف أقوى أيامك بنظرة واحدة.';

  @override
  String get gateHabitsTitle => 'تحليلات العادات';

  @override
  String get gateHabitsSub => 'اعرف مدى التزامك بكل عادة.';

  @override
  String get gateFitnessTitle => 'تحليلات اللياقة';

  @override
  String get gateFitnessSub =>
      'تابع التكرارات والتمارين ومنبهات النادي بمرور الوقت.';

  @override
  String get gatePrayersTitle => 'تحليلات الصلاة';

  @override
  String get gatePrayersSub => 'تابع التزامك بالصلاة يومًا بيوم.';

  @override
  String get periodDay => 'يوم';

  @override
  String get periodWeek => 'أسبوع';

  @override
  String get periodMonth => 'شهر';

  @override
  String get periodWordDay => 'اليوم';

  @override
  String get periodWordWeek => 'الأسبوع';

  @override
  String get periodWordMonth => 'الشهر';

  @override
  String get rangeToday => 'اليوم';

  @override
  String get rangeYesterday => 'أمس';

  @override
  String get rangeThisWeek => 'هذا الأسبوع';

  @override
  String get rangeThisMonth => 'هذا الشهر';

  @override
  String rangeWeekSameMonth(int start, int end, String month) {
    return '$start – $end $month';
  }

  @override
  String rangeWeekCross(
    int startDay,
    String startMonth,
    int endDay,
    String endMonth,
  ) {
    return '$startDay $startMonth – $endDay $endMonth';
  }

  @override
  String rangeMonthYear(String month, int year) {
    return '$month $year';
  }

  @override
  String get heroAlarm => 'منبه';

  @override
  String get heroWakeups => 'استيقاظ';

  @override
  String streakBest(int streak, int best) {
    return '$streak أيام متتالية · الأفضل $best';
  }

  @override
  String get kpiAlarmsDone => 'منبهات مكتملة';

  @override
  String get kpiHabitCheckIns => 'تسجيلات العادات';

  @override
  String get kpiWorkouts => 'التمارين';

  @override
  String get kpiCoins => 'العملات المكتسبة';

  @override
  String repsCount(String reps) {
    return '$reps تكرار';
  }

  @override
  String xpAmount(String xp) {
    return '$xp نقطة';
  }

  @override
  String get insightsTitle => 'رؤى';

  @override
  String get xpPerDay => 'النقاط يوميًا';

  @override
  String get activityTitle => 'النشاط';

  @override
  String get timelineTitle => 'الجدول الزمني';

  @override
  String get nothingRecorded => 'لم يُسجَّل شيء في هذا اليوم بعد.';

  @override
  String get alarmsWakeup => 'المنبهات والاستيقاظ';

  @override
  String get average => 'المتوسط';

  @override
  String get earliest => 'الأبكر';

  @override
  String get latest => 'الأحدث';

  @override
  String get missionsCompleted => 'المهام المكتملة';

  @override
  String get noMissionsYet => 'لا توجد مهام بعد.';

  @override
  String get habitsTitle => 'العادات';

  @override
  String checkInsCount(int count) {
    return '$count تسجيل';
  }

  @override
  String get noHabitsYet => 'لا توجد عادات بعد.';

  @override
  String get labelNew => 'جديد';

  @override
  String get fitnessTitle => 'اللياقة';

  @override
  String get totalReps => 'إجمالي التكرارات';

  @override
  String get gymAlarms => 'منبهات النادي';

  @override
  String get noWorkoutsYet => 'لا توجد تمارين بعد.';

  @override
  String repsSessions(int reps, int sessions) {
    return '$reps تكرار · $sessions×';
  }

  @override
  String get prayersTitle => 'الصلوات';

  @override
  String get prayerFajr => 'الفجر';

  @override
  String get prayerDhuhr => 'الظهر';

  @override
  String get prayerAsr => 'العصر';

  @override
  String get prayerMaghrib => 'المغرب';

  @override
  String get prayerIsha => 'العشاء';

  @override
  String get deltaNew => 'جديد';

  @override
  String get deltaSame => 'نفسه';

  @override
  String get less => 'أقل';

  @override
  String get more => 'أكثر';

  @override
  String insightBestDay(String weekday, int day, String month, String xp) {
    return 'أفضل يوم: $weekday، $day $month بـ $xp نقطة.';
  }

  @override
  String insightWokeEarlier(int min, String period) {
    return 'استيقظت أبكر بـ $min دقيقة مقارنةً مع $period السابق.';
  }

  @override
  String insightWokeLater(int min, String period) {
    return 'استيقظت متأخرًا بـ $min دقيقة مقارنةً مع $period السابق.';
  }

  @override
  String insightMostConsistent(String name, int pct) {
    return '«$name» هي أكثر عاداتك التزامًا ($pct%).';
  }

  @override
  String insightNeedsAttention(String name, int pct) {
    return '«$name» تحتاج إلى اهتمام: أُنجزت $pct% فقط.';
  }

  @override
  String insightStreak(int streak) {
    return 'أنت على سلسلة $streak أيام. واصل!';
  }

  @override
  String get insightStart => 'أكمل مهمة منبه أو سجّل عادة لتبدأ ببناء تقريرك.';

  @override
  String get guideStep1Title => 'اختر الفترة';

  @override
  String get guideStep1Text =>
      'بدّل بين اليوم والأسبوع والشهر. استخدم الأسهم للرجوع إلى الماضي.';

  @override
  String get guideStep2Title => 'استكشف قسمًا واحدًا في كل مرة';

  @override
  String get guideStep2Text =>
      'اضغط على أحد الأقسام لفتح المنبهات أو العادات أو اللياقة أو الصلوات دون تمرير طويل.';

  @override
  String get guideStep3Title => 'اضغط لتعرف أكثر';

  @override
  String get guideStep3Text =>
      'اضغط على عمود لترى ذلك اليوم. اضغط على يوم في خريطة النشاط لفتح جدوله الزمني.';

  @override
  String get guideStep4Title => 'اكتشف الصورة الكاملة';

  @override
  String get guideStep4Text =>
      'يضيف بريميوم الرؤى الذكية وخريطة النشاط وجميع الأقسام وعرض الشهر والنسخ الاحتياطي السحابي.';

  @override
  String get guideSkip => 'تخطي';

  @override
  String get guideNext => 'التالي';

  @override
  String get seePremium => 'عرض بريميوم';

  @override
  String get maybeLater => 'ربما لاحقًا';

  @override
  String get yourProgress => 'تقدمك';

  @override
  String last7Days(String xp) {
    return 'آخر 7 أيام · $xp نقطة';
  }

  @override
  String get viewFullReport => 'عرض التقرير الكامل';

  @override
  String get skyVerified => 'تم التحقق من السماء';

  @override
  String get skyNotDetected =>
      'لم يتم رصد السماء. وجّه الكاميرا نحو السماء المفتوحة.';

  @override
  String get placeVerified => 'تم التحقق من المكان';

  @override
  String get noReferenceAvailable => 'لا توجد صورة مرجعية';

  @override
  String notYourSpot(int shared, int needed) {
    return 'لا يبدو هذا مكانك ($shared/$needed تطابق).';
  }

  @override
  String get alarmNotifBody => 'أكمل مهمتك لإيقاف المنبه.';

  @override
  String get methodUmmAlQura => 'أم القرى (السعودية)';

  @override
  String get methodDubai => 'الإمارات';

  @override
  String get methodKuwait => 'الكويت';

  @override
  String get methodQatar => 'قطر';

  @override
  String get methodKarachi => 'كراتشي (باكستان، الهند)';

  @override
  String get methodMwl => 'رابطة العالم الإسلامي (بريطانيا، أوروبا)';

  @override
  String get methodIsna => 'ISNA (أمريكا، كندا)';

  @override
  String get methodEgyptian => 'المصرية';

  @override
  String get achFirstTitle => 'أول استيقاظ';

  @override
  String get achFirstDesc => 'أكمل أول مهمة منبه';

  @override
  String get achStreak3Title => 'سلسلة 3 أيام';

  @override
  String get achStreak3Desc => 'استيقظ 3 أيام متتالية';

  @override
  String get achStreak7Title => 'محارب الأسبوع';

  @override
  String get achStreak7Desc => 'استيقظ 7 أيام متتالية';

  @override
  String get achStreak30Title => 'لا يُقهر';

  @override
  String get achStreak30Desc => 'استيقظ 30 يومًا متتاليًا';

  @override
  String get achEarlyTitle => 'الطائر المبكر';

  @override
  String get achEarlyDesc => 'أنهِ مهمة قبل الساعة 6 صباحًا';

  @override
  String get achVarietyTitle => 'خبير المهام';

  @override
  String get achVarietyDesc => 'أنهِ 3 أنواع مختلفة من المنبهات';

  @override
  String get achHabit10Title => 'بنّاء العادات';

  @override
  String get achHabit10Desc => 'سجّل 10 عادات';

  @override
  String get achGym5Title => 'عاشق النادي';

  @override
  String get achGym5Desc => 'أكمل 5 تمارين';

  @override
  String get achXp1000Title => 'صائد النقاط';

  @override
  String get achXp1000Desc => 'اكسب 1,000 نقطة';

  @override
  String get achLevel5Title => 'المستوى 5';

  @override
  String get achLevel5Desc => 'ابلغ المستوى 5';

  @override
  String get tabNamaz => 'الصلاة';

  @override
  String get delete => 'حذف';

  @override
  String get deleteHabitTitle => 'حذف العادة؟';

  @override
  String deleteHabitBody(String name) {
    return 'سيتم حذف «$name» وسجلها. ستبقى النقاط التي كسبتها.';
  }

  @override
  String get habitUnchecked => 'تم إلغاء تحديد العادة';

  @override
  String get addHabit => 'إضافة عادة';

  @override
  String get noHabitsHint =>
      'لا توجد عادات بعد. اضغط على «إضافة عادة» لبدء بناء روتينك.';

  @override
  String habitsToday(int done, int total) {
    return 'اليوم: $done من $total مكتملة';
  }

  @override
  String habitStreakXp(int streak, int xp) {
    return 'سلسلة الأيام: $streak  •  +$xp نقطة';
  }

  @override
  String get newHabit => 'عادة جديدة';

  @override
  String get habitHint => 'مثال: اقرأ 10 صفحات';

  @override
  String get saveHabit => 'حفظ العادة';

  @override
  String get workoutComplete => 'اكتمل التمرين!';

  @override
  String xpCoins(int xp, int coins) {
    return '+$xp نقطة   •   +$coins عملة';
  }

  @override
  String get workoutLimitReached =>
      'أحسنت! وصلت إلى الحد اليومي لنقاط التمارين.';

  @override
  String prayerNotStarted(String prayer) {
    return 'لم يحن وقت $prayer بعد';
  }

  @override
  String get unchecked => 'غير محدد';

  @override
  String get prayerAlarmsTitle => 'مواقيت الصلاة والمنبهات';

  @override
  String get setLocationHint =>
      'حدّد موقعك لعرض مواقيت الصلاة وضبط منبه للفجر أو لأي صلاة. يعمل دون إنترنت.';

  @override
  String get setMyLocation => 'تحديد موقعي';

  @override
  String prayersToday(int done) {
    return '$done من 5 صلوات اليوم';
  }

  @override
  String get noPrayerTimes => 'مواقيت الصلاة غير متاحة لهذا الموقع.';

  @override
  String dailyAlarmAt(String time) {
    return 'منبه يومي الساعة $time';
  }

  @override
  String get dailyAlarmAtAzan => 'منبه يومي عند الأذان';

  @override
  String dailyAlarmBefore(int min) {
    return 'منبه يومي قبل الأذان بـ $min د';
  }

  @override
  String get next => 'التالية';

  @override
  String sunriseNote(String time) {
    return 'الشروق $time  •  تُحسب المواقيت على هاتفك. يمكنك ضبطها من الإعدادات لتطابق مسجدك.';
  }

  @override
  String get locationFailed =>
      'تعذّر تحديد موقعك. تحقق من نظام GPS والإذن، أو اختر مدينة.';

  @override
  String nearCity(String city) {
    return 'بالقرب من $city';
  }

  @override
  String get myLocation => 'موقعي';

  @override
  String get useCurrentLocation => 'استخدام موقعي الحالي';

  @override
  String get gpsOffline => 'عبر GPS، يعمل دون إنترنت';

  @override
  String get searchCity => 'ابحث عن مدينة';

  @override
  String get prayerSettings => 'إعدادات الصلاة';

  @override
  String get calcMethod => 'طريقة الحساب';

  @override
  String get calcMethodSub => 'تحدد أوقات الفجر والمغرب والعشاء.';

  @override
  String get madhabTitle => 'المذهب (وقت العصر)';

  @override
  String get madhabSub =>
      'يتغير وقت العصر فقط. وهو عند الحنفية متأخر، أما عند الشافعية والمالكية والحنابلة فهو واحد.';

  @override
  String get madhabHanafi => 'الحنفي';

  @override
  String get madhabShafii => 'الشافعي';

  @override
  String get madhabMaliki => 'المالكي';

  @override
  String get madhabHanbali => 'الحنبلي';

  @override
  String get fineTune => 'ضبط دقيق (بالدقائق)';

  @override
  String get fineTuneSub => 'طابق المواقيت مع جدول مسجدك المحلي.';

  @override
  String prayerAlarmTitle(String prayer) {
    return 'منبه $prayer';
  }

  @override
  String get alarmOn => 'المنبه مفعّل';

  @override
  String get alarmTime => 'وقت المنبه';

  @override
  String get masjidTime => 'توقيت مسجدي';

  @override
  String get autoTime => 'تلقائي (محسوب)';

  @override
  String get time => 'الوقت';

  @override
  String get atAzan => 'عند الأذان';

  @override
  String minBefore(int min) {
    return 'قبل $min د';
  }

  @override
  String get wakeMission => 'مهمة الاستيقاظ';

  @override
  String get missionNote => 'عند اختيار مهمة، يستمر الأذان حتى تنجزها.';

  @override
  String get tone => 'النغمة';

  @override
  String get setLocationFirst => 'حدّد موقعك أولاً.';

  @override
  String nextAlarmToday(String time) {
    return 'المنبه التالي: اليوم $time';
  }

  @override
  String nextAlarmTomorrow(String time) {
    return 'المنبه التالي: غدًا $time';
  }

  @override
  String get prayerAlarmNote =>
      'يتكرر كل يوم. يُرفع الأذان مرة واحدة ثم ينتهي المنبه تلقائيًا. ويمكنك إيقافه في أي وقت.';

  @override
  String get save => 'حفظ';

  @override
  String get setLocationForTimes => 'حدّد الموقع لعرض مواقيت الصلاة';

  @override
  String get nextPrayer => 'الصلاة القادمة';

  @override
  String get now => 'الآن';

  @override
  String get alarmDoneTitle => 'أُنجزت المهمة!';

  @override
  String alarmDoneXp(int xp) {
    return '+$xp XP';
  }

  @override
  String alarmDoneCoins(int coins) {
    String _temp0 = intl.Intl.pluralLogic(
      coins,
      locale: localeName,
      other: '+$coins عملة',
      few: '+$coins عملات',
      two: '+عملتان',
      one: '+عملة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get alarmDoneGoodMorning => 'صباح الخير!';

  @override
  String alarmDoneStreak(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'سلسلة $days يومًا',
      few: 'سلسلة $days أيام',
      two: 'سلسلة يومين',
      one: 'سلسلة يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String alarmDoneLevelUp(int level) {
    return 'ارتقيت! أنت الآن في المستوى $level';
  }

  @override
  String get alarmDoneContinue => 'متابعة';

  @override
  String get rewardsTitle => 'المكافآت';

  @override
  String get rewardsDashboard => 'لوحة المتابعة';

  @override
  String get rewardsAchievements => 'الإنجازات';

  @override
  String get rewardsRecentActivity => 'النشاط الأخير';

  @override
  String get rewardsEmpty =>
      'لا شيء بعد. أكمل مهمة منبه أو سجّل عادة لتكسب XP.';

  @override
  String rewardsLevel(int level) {
    return 'المستوى $level';
  }

  @override
  String rewardsTotalXp(String xp) {
    return '$xp XP';
  }

  @override
  String rewardsXpToNext(String xp, int level) {
    return '$xp XP للوصول إلى المستوى $level';
  }

  @override
  String get rewardsStreak => 'السلسلة';

  @override
  String get rewardsBest => 'الأفضل';

  @override
  String get rewardsCoins => 'العملات';

  @override
  String get rewardsAllPrayers => 'الصلوات الخمس';

  @override
  String get rewardsFajr => 'الفجر';

  @override
  String get rewardsDhuhr => 'الظهر';

  @override
  String get rewardsAsr => 'العصر';

  @override
  String get rewardsMaghrib => 'المغرب';

  @override
  String get rewardsIsha => 'العشاء';

  @override
  String rewardsXpGain(int xp) {
    return '+$xp XP';
  }

  @override
  String get premiumFeatDashboardTitle => 'لوحة تحكم متقدمة';

  @override
  String get premiumFeatDashboardSub =>
      'رؤى وخريطة نشاط وكل الأقسام وعرض الشهر';

  @override
  String get premiumFeatCloudTitle => 'نسخ احتياطي سحابي';

  @override
  String get premiumFeatCloudSub => 'يُحفظ تقدمك بأمان في حسابك';

  @override
  String get premiumFeatMissionsTitle => 'مهام بريميوم';

  @override
  String get premiumFeatMissionsSub =>
      'مهام المنبه: النادي الرياضي، صيد الأغراض، وصورة السماء';

  @override
  String get premiumFeatWorkoutsTitle => 'تمارين سريعة';

  @override
  String get premiumFeatWorkoutsSub => 'تمارين موجّهة مع عدّ التكرارات';

  @override
  String get premiumPlanMonthly => 'شهري';

  @override
  String get premiumPlanYearly => 'سنوي';

  @override
  String get premiumPlanLifetime => 'مدى الحياة';

  @override
  String premiumMonthlySub(String price) {
    return '7 أيام مجانًا، ثم $price/شهريًا';
  }

  @override
  String premiumYearlySub(String perMonth) {
    return '$perMonth شهريًا، تُدفع سنويًا';
  }

  @override
  String get premiumLifetimeSub => 'ادفع مرة واحدة. لك إلى الأبد.';

  @override
  String get premiumBadgeFreeDays => '7 أيام مجانًا';

  @override
  String get premiumBadgeBestValue => 'أفضل قيمة';

  @override
  String premiumBadgeSave(int percent) {
    return 'وفّر $percent%';
  }

  @override
  String get premiumBadgePayOnce => 'دفعة واحدة';

  @override
  String get premiumSuffixMonth => '/شهر';

  @override
  String get premiumSuffixYear => '/سنة';

  @override
  String get premiumCtaTrial => 'ابدأ التجربة المجانية لمدة 7 أيام';

  @override
  String get premiumCtaLifetime => 'احصل على الوصول مدى الحياة';

  @override
  String get premiumCtaContinue => 'متابعة';

  @override
  String premiumLegalMonthly(String price) {
    return 'مجانًا لمدة 7 أيام، ثم $price/شهريًا. يمكنك الإلغاء في أي وقت من حساب المتجر.';
  }

  @override
  String get premiumLegalLifetime => 'دفعة واحدة. بلا اشتراك ولا تجديد.';

  @override
  String get premiumLegalRenew =>
      'يتجدد تلقائيًا. يمكنك الإلغاء في أي وقت من حساب المتجر.';

  @override
  String get premiumRestore => 'استعادة المشتريات';

  @override
  String get premiumActiveTitle => 'بريميوم مفعّل';

  @override
  String premiumActiveBody(String plan) {
    return '$plan. شكرًا لدعمك RiseQuest!';
  }

  @override
  String get premiumActiveMonthly => 'الخطة الشهرية';

  @override
  String get premiumActiveYearly => 'الخطة السنوية';

  @override
  String get premiumActiveLifetime => 'وصول مدى الحياة';

  @override
  String get premiumActiveDefault => 'بريميوم';

  @override
  String get premiumUnavailable =>
      'تعذّر تحميل الخطط. تحقق من اتصالك بالإنترنت ومن أن التطبيق مثبّت من Google Play / TestFlight.';

  @override
  String get premiumRetry => 'إعادة المحاولة';

  @override
  String get premiumMsgFailed => 'فشلت عملية الشراء.';

  @override
  String get premiumMsgUnlocked => 'تم فتح بريميوم. شكرًا لك!';

  @override
  String get premiumMsgStartFailed => 'تعذّر بدء عملية الشراء.';

  @override
  String get premiumMsgRestorePending =>
      'إذا كانت لديك عملية شراء نشطة فسيتم فتحها قريبًا.';

  @override
  String get premiumMsgRestoreFailed => 'فشلت الاستعادة.';

  @override
  String get premiumUnlockButton => 'افتح بريميوم';

  @override
  String get catShakeTitle => 'الهز للاستيقاظ';

  @override
  String get catShakeSub => 'هزّ هاتفك';

  @override
  String get shakeInstruction => 'حرّك هاتفك يمينًا ويسارًا';

  @override
  String get shakeHold => 'أمسكه بإحكام في يدك';

  @override
  String shakeSwings(int count) {
    return 'عدد الحركات: $count';
  }

  @override
  String get shakeNoSensor => 'مستشعر الحركة لا يستجيب.';

  @override
  String get sectionFree => 'مجاني';

  @override
  String get sectionPremium => 'بريميوم';
}
