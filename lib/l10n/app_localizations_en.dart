// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppL10nEn extends AppL10n {
  AppL10nEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'RiseQuest';

  @override
  String get language => 'Language';

  @override
  String get chooseLanguage => 'Choose language';

  @override
  String get languageSystem => 'System default';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get premiumTitle => 'RiseQuest Premium';

  @override
  String get premiumTagline => 'Wake up better. Level up every day.';

  @override
  String get restorePurchases => 'Restore purchases';

  @override
  String get retry => 'Retry';

  @override
  String get unlockWithPremium => 'Unlock with Premium';

  @override
  String get quickWorkout => 'Quick workout';

  @override
  String get unlockQuickWorkout => 'Unlock Quick Workout';

  @override
  String startExercise(String exercise) {
    return 'Start $exercise';
  }

  @override
  String workoutsCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count workouts completed',
      one: '1 workout completed',
      zero: 'No workouts completed',
    );
    return '$_temp0';
  }

  @override
  String get workoutXpNote => 'XP is given for your first 3 workouts each day.';

  @override
  String freeWorkoutsLeft(int left, int total) {
    return '$left of $total free workouts left';
  }

  @override
  String get freeWorkoutsUsedUp =>
      'Free workouts used up. Go Premium to continue.';

  @override
  String get greetingNight => 'Good night';

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String greetingWithName(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String dateLine(String weekday, int day, String month) {
    return '$weekday, $day $month';
  }

  @override
  String countdownDaysHours(int days, int hours) {
    return 'in ${days}d ${hours}h';
  }

  @override
  String countdownHoursMinutes(int hours, int minutes) {
    return 'in ${hours}h ${minutes}m';
  }

  @override
  String countdownMinutes(int minutes) {
    return 'in ${minutes}m';
  }

  @override
  String get countdownLessMinute => 'in less than a minute';

  @override
  String get nextAlarm => 'NEXT ALARM';

  @override
  String get noAlarmSet => 'No alarm set';

  @override
  String get noAlarmSub => 'Create a mission alarm and rise with purpose.';

  @override
  String get createAlarm => 'Create alarm';

  @override
  String get goPremium => 'Go Premium';

  @override
  String get premiumBannerSub => 'Tones, missions and insights';

  @override
  String get tryIt => 'Try';

  @override
  String get dayStreak => 'Day streak';

  @override
  String get totalXp => 'Total XP';

  @override
  String levelN(int level) {
    return 'Level $level';
  }

  @override
  String xpToNextLevel(String xp) {
    return '$xp XP to next level';
  }

  @override
  String get todaysQuests => 'Today\'s quests';

  @override
  String get questAlarmMission => 'Complete your alarm mission';

  @override
  String questPrayAll(int done) {
    return 'Pray all 5 prayers ($done/5)';
  }

  @override
  String get done => 'Done';

  @override
  String xpPlus(int xp) {
    return '+$xp XP';
  }

  @override
  String get addHabitsHint => 'Add habits in the Routine tab.';

  @override
  String get habitDrinkWater => 'Drink water';

  @override
  String get habitReadQuran => 'Read Quran';

  @override
  String get habitExercise => 'Exercise';

  @override
  String get habitSleepEarly => 'Sleep before 11 PM';

  @override
  String get authSignIn => 'Sign in';

  @override
  String get authRegister => 'Register';

  @override
  String get authCreateAccount => 'Create account';

  @override
  String get authSendResetLink => 'Send reset link';

  @override
  String get authWelcomeBack => 'Welcome back';

  @override
  String get authCreateYourAccount => 'Create your account';

  @override
  String get authResetPassword => 'Reset password';

  @override
  String get authCheckInbox => 'Check your inbox';

  @override
  String get authSubSignIn => 'Sign in to continue your streak.';

  @override
  String get authSubRegister => 'Save your streak, XP and alarms safely.';

  @override
  String authSubSent(String email) {
    return 'We sent a reset link to $email';
  }

  @override
  String get authSubForgot =>
      'Enter your email and we will send you a reset link.';

  @override
  String get authFullName => 'Full name';

  @override
  String get authEmail => 'Email';

  @override
  String get authPassword => 'Password';

  @override
  String get authConfirmPassword => 'Confirm password';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authEnterName => 'Enter your name';

  @override
  String get authNameShort => 'Name is too short';

  @override
  String get authEnterEmail => 'Enter your email';

  @override
  String get authInvalidEmail => 'Enter a valid email';

  @override
  String get authEnterPassword => 'Enter your password';

  @override
  String get authMin6 => 'At least 6 characters';

  @override
  String get authConfirmYourPassword => 'Confirm your password';

  @override
  String get authPasswordsMismatch => 'Passwords do not match';

  @override
  String get authForgotPassword => 'Forgot password?';

  @override
  String get authOr => 'or';

  @override
  String get authContinueGoogle => 'Continue with Google';

  @override
  String get authTerms =>
      'By continuing you agree to our Terms and Privacy Policy.';

  @override
  String get authBackToSignIn => 'Back to sign in';

  @override
  String get authSentInfo =>
      'Open the email and tap the link to set a new password. Check spam if you do not see it.';

  @override
  String authResendIn(int seconds) {
    return 'Resend link in ${seconds}s';
  }

  @override
  String get authResend => 'Resend link';

  @override
  String get authUseDifferentEmail => 'Use a different email';

  @override
  String get authResetSentAgain => 'Reset link sent again.';

  @override
  String get errorGeneric => 'Something went wrong. Try again.';

  @override
  String get strengthMin6 => 'Min 6 chars';

  @override
  String get strengthTooWeak => 'Too weak';

  @override
  String get strengthFair => 'Fair';

  @override
  String get strengthGood => 'Good';

  @override
  String get strengthStrong => 'Strong';

  @override
  String get errInvalidEmail => 'That email address is not valid.';

  @override
  String get errWrongCredentials => 'Email or password is incorrect.';

  @override
  String get errEmailInUse =>
      'This email is already registered. Try signing in.';

  @override
  String get errWeakPassword =>
      'Password is too weak. Use at least 6 characters.';

  @override
  String get errNoInternet => 'No internet connection.';

  @override
  String get errTooManyAttempts => 'Too many attempts. Please try again later.';

  @override
  String get errRecentLogin => 'For security, please sign in again and retry.';

  @override
  String get errUserDisabled => 'This account has been disabled.';

  @override
  String get errOpNotAllowed => 'This sign-in method is not enabled yet.';

  @override
  String get errDifferentCredential =>
      'An account already exists with this email. Try another sign-in method.';

  @override
  String get errGoogleFailed => 'Google sign-in failed. Please try again.';

  @override
  String get cancel => 'Cancel';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileSignInTitle => 'Sign in to RiseQuest';

  @override
  String get profileSignInSub =>
      'Back up your streak and XP, and keep your data safe.';

  @override
  String get profileDefaultName => 'RiseQuest user';

  @override
  String get profileBadgePremium => 'PREMIUM';

  @override
  String get profileBadgeFree => 'FREE PLAN';

  @override
  String get profilePremiumIsActive => 'Premium is active';

  @override
  String get profileUpgrade => 'Upgrade to Premium';

  @override
  String get profileThanks => 'Thank you for your support';

  @override
  String get profileAppearance => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get profilePreferences => 'Preferences';

  @override
  String get profileTypingSound => 'Typing mission sound';

  @override
  String get profileNotifications => 'Notifications and permissions';

  @override
  String get profileNotificationsSub => 'Make sure alarms can ring on time';

  @override
  String get profileSubscription => 'Subscription';

  @override
  String get profilePremiumActive => 'Premium active';

  @override
  String get profileRestore => 'Restore purchases';

  @override
  String get profileRestoring => 'Checking your purchases...';

  @override
  String get profileSupport => 'Support';

  @override
  String get profilePrivacy => 'Privacy policy';

  @override
  String get profileTerms => 'Terms of service';

  @override
  String get profileAbout => 'About RiseQuest';

  @override
  String get profileTagline => 'Wake up. Level up.';

  @override
  String get profileAccount => 'Account';

  @override
  String get profileSignOut => 'Sign out';

  @override
  String get profileSignOutTitle => 'Sign out?';

  @override
  String get profileSignOutBody => 'You can sign in again anytime.';

  @override
  String get profileDelete => 'Delete account';

  @override
  String get profileDeleteTitle => 'Delete account?';

  @override
  String get profileDeleteBody =>
      'Your account will be permanently deleted. This cannot be undone.';

  @override
  String get profileLinkError => 'Could not open the link.';

  @override
  String get ok => 'OK';

  @override
  String get am => 'AM';

  @override
  String get pm => 'PM';

  @override
  String get navHome => 'Home';

  @override
  String get navAlarms => 'Alarms';

  @override
  String get navRoutine => 'Routine';

  @override
  String get navRewards => 'Rewards';

  @override
  String get navProfile => 'Profile';

  @override
  String get alarms => 'Alarms';

  @override
  String get newAlarm => 'New alarm';

  @override
  String get editAlarm => 'Edit alarm';

  @override
  String get noAlarmsYet => 'No alarms yet';

  @override
  String get noAlarmsHint => 'Tap \"New alarm\" to create your first one.';

  @override
  String get takeRefPhotoFirst => 'Take a reference photo of your spot first';

  @override
  String get repeat => 'Repeat';

  @override
  String get referenceSpot => 'Reference spot';

  @override
  String get workout => 'Workout';

  @override
  String get typingLines => 'Typing lines';

  @override
  String linesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lines',
      one: '1 line',
    );
    return '$_temp0';
  }

  @override
  String get linesMatchTime => 'Lines match the time of your alarm.';

  @override
  String get sound => 'Sound';

  @override
  String get alarmTone => 'Alarm tone';

  @override
  String get vibration => 'Vibration';

  @override
  String get label => 'Label';

  @override
  String get labelHint => 'e.g. Fajr, Gym, College';

  @override
  String get saveAlarm => 'Save alarm';

  @override
  String get soundOffFinish =>
      'Sound off. Finish the mission to stop the alarm.';

  @override
  String get unmuteSound => 'Unmute sound';

  @override
  String get muteSound => 'Mute sound';

  @override
  String get muteSoundVibration => 'Mute sound (vibration stays on)';

  @override
  String get skyInstruction =>
      'Take a clear photo of the sky. Step outside or go to an open window.';

  @override
  String get roomInstruction => 'Walk to your spot and take a photo of it.';

  @override
  String get goodMorningRise => 'Good morning! Time to rise.';

  @override
  String get dismiss => 'Dismiss';

  @override
  String get chooseAlarmType => 'Choose alarm type';

  @override
  String get whatWakeYou => 'What should wake you up?';

  @override
  String get pickMission => 'Pick a mission to dismiss your alarm.';

  @override
  String get proHint => 'Missions with this tag need Premium.';

  @override
  String get catSimpleTitle => 'Simple';

  @override
  String get catSimpleSub => 'Just tap to dismiss';

  @override
  String get catMathTitle => 'Math';

  @override
  String get catMathSub => 'Solve a quick problem';

  @override
  String get catSkyTitle => 'Sky Photo';

  @override
  String get catSkySub => 'Photograph the sky';

  @override
  String get catRoomTitle => 'Room';

  @override
  String get catRoomSub => 'Photograph your spot';

  @override
  String get catFitnessTitle => 'Gym';

  @override
  String get catFitnessSub => 'Do a quick workout';

  @override
  String get catFaceTitle => 'Face';

  @override
  String get catFaceSub => 'Show your face to the camera';

  @override
  String get catHuntTitle => 'Item Hunt';

  @override
  String get catHuntSub => 'Find an item at home';

  @override
  String get catTypingTitle => 'Typing';

  @override
  String get catTypingSub => 'Type motivational lines';

  @override
  String get chooseExercise => 'Choose exercise';

  @override
  String get exSquats => 'Squats';

  @override
  String get exPushups => 'Push-ups';

  @override
  String get exSitups => 'Sit-ups';

  @override
  String get exJumpingJacks => 'Jumping jacks';

  @override
  String get exLunges => 'Lunges';

  @override
  String get exPlank => 'Plank';

  @override
  String get chooseFromPhone => 'Choose from phone';

  @override
  String fileNotInApp(String name) {
    return 'File not in app: $name';
  }

  @override
  String get couldNotPlay => 'Could not play this sound';

  @override
  String get couldNotAddFile => 'Could not add this file';

  @override
  String get premiumToneHint =>
      'Premium tone. You can preview it, but saving needs Premium.';

  @override
  String get unlock => 'Unlock';

  @override
  String get toneCatSounds => 'Sounds';

  @override
  String get toneCatMusic => 'Music';

  @override
  String get toneCatNature => 'Nature';

  @override
  String get toneCatBirds => 'Birds';

  @override
  String get toneCatRain => 'Rain & Water';

  @override
  String get toneCatCalm => 'Calm';

  @override
  String get toneCatEnergetic => 'Energetic';

  @override
  String get toneCatClassic => 'Classic';

  @override
  String get toneCatIslamic => 'Islamic';

  @override
  String get toneCatFunny => 'Funny';

  @override
  String get toneCatDevice => 'My device';

  @override
  String get toneClassicAlarm => 'Classic Alarm';

  @override
  String get toneDigitalBeep => 'Digital Beep';

  @override
  String get toneRooster => 'Rooster';

  @override
  String get toneMorningPiano => 'Morning Piano';

  @override
  String get toneSoftGuitar => 'Soft Guitar';

  @override
  String get toneAzan => 'Azan';

  @override
  String get toneFajrAzan => 'Fajr Azan';

  @override
  String get toneAzanSalah => 'Azan Salah';

  @override
  String get dashboardTitle => 'Dashboard';

  @override
  String get guide => 'Guide';

  @override
  String get cloudBackup => 'Cloud backup';

  @override
  String get backupDone => 'Backed up to your account.';

  @override
  String get backupSignIn => 'Sign in from Profile to back up your data.';

  @override
  String get backupFailed => 'Backup failed. Check your connection.';

  @override
  String get tabOverview => 'Overview';

  @override
  String get tabAlarms => 'Alarms';

  @override
  String get tabHabits => 'Habits';

  @override
  String get tabFitness => 'Fitness';

  @override
  String get tabPrayers => 'Prayers';

  @override
  String get gateInsightsTitle => 'Smart insights';

  @override
  String get gateInsightsSub =>
      'See what is improving and what needs attention.';

  @override
  String get gateActivityTitle => 'Activity map';

  @override
  String get gateActivitySub => 'Spot your strongest days at a glance.';

  @override
  String get gateHabitsTitle => 'Habit analytics';

  @override
  String get gateHabitsSub => 'See how consistent you are with every habit.';

  @override
  String get gateFitnessTitle => 'Fitness analytics';

  @override
  String get gateFitnessSub => 'Track reps, workouts and gym alarms over time.';

  @override
  String get gatePrayersTitle => 'Prayer analytics';

  @override
  String get gatePrayersSub => 'Follow your prayer consistency day by day.';

  @override
  String get periodDay => 'Day';

  @override
  String get periodWeek => 'Week';

  @override
  String get periodMonth => 'Month';

  @override
  String get periodWordDay => 'day';

  @override
  String get periodWordWeek => 'week';

  @override
  String get periodWordMonth => 'month';

  @override
  String get rangeToday => 'Today';

  @override
  String get rangeYesterday => 'Yesterday';

  @override
  String get rangeThisWeek => 'This week';

  @override
  String get rangeThisMonth => 'This month';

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
  String get heroAlarm => 'alarm';

  @override
  String get heroWakeups => 'wake-ups';

  @override
  String streakBest(int streak, int best) {
    return '$streak day streak · best $best';
  }

  @override
  String get kpiAlarmsDone => 'Alarms done';

  @override
  String get kpiHabitCheckIns => 'Habit check-ins';

  @override
  String get kpiWorkouts => 'Workouts';

  @override
  String get kpiCoins => 'Coins earned';

  @override
  String repsCount(String reps) {
    return '$reps reps';
  }

  @override
  String xpAmount(String xp) {
    return '$xp XP';
  }

  @override
  String get insightsTitle => 'Insights';

  @override
  String get xpPerDay => 'XP per day';

  @override
  String get activityTitle => 'Activity';

  @override
  String get timelineTitle => 'Timeline';

  @override
  String get nothingRecorded => 'Nothing recorded on this day yet.';

  @override
  String get alarmsWakeup => 'Alarms & wake-up';

  @override
  String get average => 'Average';

  @override
  String get earliest => 'Earliest';

  @override
  String get latest => 'Latest';

  @override
  String get missionsCompleted => 'Missions completed';

  @override
  String get noMissionsYet => 'No missions yet.';

  @override
  String get habitsTitle => 'Habits';

  @override
  String checkInsCount(int count) {
    return '$count check-ins';
  }

  @override
  String get noHabitsYet => 'No habits yet.';

  @override
  String get labelNew => 'New';

  @override
  String get fitnessTitle => 'Fitness';

  @override
  String get totalReps => 'Total reps';

  @override
  String get gymAlarms => 'Gym alarms';

  @override
  String get noWorkoutsYet => 'No workouts yet.';

  @override
  String repsSessions(int reps, int sessions) {
    return '$reps reps · ${sessions}x';
  }

  @override
  String get prayersTitle => 'Prayers';

  @override
  String get prayerFajr => 'Fajr';

  @override
  String get prayerDhuhr => 'Dhuhr';

  @override
  String get prayerAsr => 'Asr';

  @override
  String get prayerMaghrib => 'Maghrib';

  @override
  String get prayerIsha => 'Isha';

  @override
  String get deltaNew => 'New';

  @override
  String get deltaSame => 'Same';

  @override
  String get less => 'Less';

  @override
  String get more => 'More';

  @override
  String insightBestDay(String weekday, int day, String month, String xp) {
    return 'Best day: $weekday, $day $month with $xp XP.';
  }

  @override
  String insightWokeEarlier(int min, String period) {
    return 'You woke up $min min earlier than last $period.';
  }

  @override
  String insightWokeLater(int min, String period) {
    return 'You woke up $min min later than last $period.';
  }

  @override
  String insightMostConsistent(String name, int pct) {
    return '\"$name\" is your most consistent habit ($pct%).';
  }

  @override
  String insightNeedsAttention(String name, int pct) {
    return '\"$name\" needs attention: only $pct% done.';
  }

  @override
  String insightStreak(int streak) {
    return 'You are on a $streak day streak. Keep it going!';
  }

  @override
  String get insightStart =>
      'Complete an alarm mission or check in a habit to start building your report.';

  @override
  String get guideStep1Title => 'Pick a period';

  @override
  String get guideStep1Text =>
      'Switch between Day, Week and Month. Use the arrows to travel back in time.';

  @override
  String get guideStep2Title => 'Explore one section at a time';

  @override
  String get guideStep2Text =>
      'Tap a chip to open Alarms, Habits, Fitness or Prayers. No endless scrolling.';

  @override
  String get guideStep3Title => 'Tap to dig deeper';

  @override
  String get guideStep3Text =>
      'Tap a bar to see that day. Tap a day on the activity map to open its timeline.';

  @override
  String get guideStep4Title => 'Unlock the full picture';

  @override
  String get guideStep4Text =>
      'Premium adds smart insights, the activity map, every section, Month view and cloud backup.';

  @override
  String get guideSkip => 'Skip';

  @override
  String get guideNext => 'Next';

  @override
  String get seePremium => 'See Premium';

  @override
  String get maybeLater => 'Maybe later';

  @override
  String get yourProgress => 'Your progress';

  @override
  String last7Days(String xp) {
    return 'Last 7 days · $xp XP';
  }

  @override
  String get viewFullReport => 'View full report';

  @override
  String get skyVerified => 'Sky verified';

  @override
  String get skyNotDetected =>
      'Sky not detected. Point the camera at the open sky.';

  @override
  String get placeVerified => 'Place verified';

  @override
  String get noReferenceAvailable => 'No reference available';

  @override
  String notYourSpot(int shared, int needed) {
    return 'This does not look like your spot ($shared/$needed matched).';
  }

  @override
  String get alarmNotifBody => 'Complete your mission to stop the alarm.';

  @override
  String get methodUmmAlQura => 'Umm al-Qura (Saudi Arabia)';

  @override
  String get methodDubai => 'UAE';

  @override
  String get methodKuwait => 'Kuwait';

  @override
  String get methodQatar => 'Qatar';

  @override
  String get methodKarachi => 'Karachi (Pakistan, India)';

  @override
  String get methodMwl => 'Muslim World League (UK, Europe)';

  @override
  String get methodIsna => 'ISNA (USA, Canada)';

  @override
  String get methodEgyptian => 'Egyptian';

  @override
  String get achFirstTitle => 'First Rise';

  @override
  String get achFirstDesc => 'Complete your first alarm mission';

  @override
  String get achStreak3Title => '3 Day Streak';

  @override
  String get achStreak3Desc => 'Wake up 3 days in a row';

  @override
  String get achStreak7Title => 'Week Warrior';

  @override
  String get achStreak7Desc => 'Wake up 7 days in a row';

  @override
  String get achStreak30Title => 'Unstoppable';

  @override
  String get achStreak30Desc => 'Wake up 30 days in a row';

  @override
  String get achEarlyTitle => 'Early Bird';

  @override
  String get achEarlyDesc => 'Finish a mission before 6 AM';

  @override
  String get achVarietyTitle => 'Mission Master';

  @override
  String get achVarietyDesc => 'Finish 3 different alarm types';

  @override
  String get achHabit10Title => 'Habit Builder';

  @override
  String get achHabit10Desc => 'Check in 10 habits';

  @override
  String get achGym5Title => 'Gym Rat';

  @override
  String get achGym5Desc => 'Complete 5 workouts';

  @override
  String get achXp1000Title => 'XP Hunter';

  @override
  String get achXp1000Desc => 'Earn 1,000 XP';

  @override
  String get achLevel5Title => 'Level 5';

  @override
  String get achLevel5Desc => 'Reach level 5';

  @override
  String get tabNamaz => 'Namaz';

  @override
  String get delete => 'Delete';

  @override
  String get deleteHabitTitle => 'Delete habit?';

  @override
  String deleteHabitBody(String name) {
    return '\"$name\" and its history will be removed. XP you already earned stays.';
  }

  @override
  String get habitUnchecked => 'Habit unchecked';

  @override
  String get addHabit => 'Add habit';

  @override
  String get noHabitsHint =>
      'No habits yet. Tap \"Add habit\" to start building your routine.';

  @override
  String habitsToday(int done, int total) {
    return 'Today: $done of $total done';
  }

  @override
  String habitStreakXp(int streak, int xp) {
    return '$streak day streak  •  +$xp XP';
  }

  @override
  String get newHabit => 'New habit';

  @override
  String get habitHint => 'e.g. Read 10 pages';

  @override
  String get saveHabit => 'Save habit';

  @override
  String get workoutComplete => 'Workout complete!';

  @override
  String xpCoins(int xp, int coins) {
    return '+$xp XP   •   +$coins coins';
  }

  @override
  String get workoutLimitReached =>
      'Great job! You reached today\'s workout XP limit.';

  @override
  String prayerNotStarted(String prayer) {
    return '$prayer time has not started yet';
  }

  @override
  String get unchecked => 'Unchecked';

  @override
  String get prayerAlarmsTitle => 'Prayer times & alarms';

  @override
  String get setLocationHint =>
      'Set your location to see prayer times and set Fajr or any prayer alarm. Works offline.';

  @override
  String get setMyLocation => 'Set my location';

  @override
  String prayersToday(int done) {
    return '$done of 5 prayers today';
  }

  @override
  String get noPrayerTimes =>
      'Prayer times are not available for this location.';

  @override
  String dailyAlarmAt(String time) {
    return 'Daily alarm at $time';
  }

  @override
  String get dailyAlarmAtAzan => 'Daily alarm at azan';

  @override
  String dailyAlarmBefore(int min) {
    return 'Daily alarm $min min before';
  }

  @override
  String get next => 'NEXT';

  @override
  String sunriseNote(String time) {
    return 'Sunrise $time  •  Times are calculated on your phone. Fine tune them in settings to match your mosque.';
  }

  @override
  String get locationFailed =>
      'Could not get your location. Check GPS and permission, or choose a city.';

  @override
  String nearCity(String city) {
    return 'Near $city';
  }

  @override
  String get myLocation => 'My location';

  @override
  String get useCurrentLocation => 'Use my current location';

  @override
  String get gpsOffline => 'GPS, works without internet';

  @override
  String get searchCity => 'Search city';

  @override
  String get prayerSettings => 'Prayer settings';

  @override
  String get calcMethod => 'Calculation method';

  @override
  String get calcMethodSub => 'Decides Fajr, Maghrib and Isha.';

  @override
  String get madhabTitle => 'Madhab (Asr time)';

  @override
  String get madhabSub =>
      'Only Asr changes. Hanafi is later; Shafi\'i, Maliki and Hanbali are the same.';

  @override
  String get madhabHanafi => 'Hanafi';

  @override
  String get madhabShafii => 'Shafi\'i';

  @override
  String get madhabMaliki => 'Maliki';

  @override
  String get madhabHanbali => 'Hanbali';

  @override
  String get fineTune => 'Fine tune (minutes)';

  @override
  String get fineTuneSub => 'Match your local mosque timetable.';

  @override
  String prayerAlarmTitle(String prayer) {
    return '$prayer alarm';
  }

  @override
  String get alarmOn => 'Alarm on';

  @override
  String get alarmTime => 'Alarm time';

  @override
  String get masjidTime => 'My masjid time';

  @override
  String get autoTime => 'Auto (calculated)';

  @override
  String get time => 'Time';

  @override
  String get atAzan => 'At azan';

  @override
  String minBefore(int min) {
    return '$min min before';
  }

  @override
  String get wakeMission => 'Wake-up mission';

  @override
  String get missionNote =>
      'With a mission, the azan keeps playing until you finish it.';

  @override
  String get tone => 'Tone';

  @override
  String get setLocationFirst => 'Set your location first.';

  @override
  String nextAlarmToday(String time) {
    return 'Next alarm: Today $time';
  }

  @override
  String nextAlarmTomorrow(String time) {
    return 'Next alarm: Tomorrow $time';
  }

  @override
  String get prayerAlarmNote =>
      'Repeats every day. Azan plays once and the alarm ends by itself. You can also stop it anytime.';

  @override
  String get save => 'Save';

  @override
  String get setLocationForTimes => 'Set location for prayer times';

  @override
  String get nextPrayer => 'NEXT PRAYER';

  @override
  String get now => 'now';

  @override
  String get alarmDoneTitle => 'Mission complete!';

  @override
  String alarmDoneXp(int xp) {
    return '+$xp XP';
  }

  @override
  String alarmDoneCoins(int coins) {
    String _temp0 = intl.Intl.pluralLogic(
      coins,
      locale: localeName,
      other: '+$coins coins',
      one: '+1 coin',
    );
    return '$_temp0';
  }

  @override
  String get alarmDoneGoodMorning => 'Good morning!';

  @override
  String alarmDoneStreak(int days) {
    return '$days day streak';
  }

  @override
  String alarmDoneLevelUp(int level) {
    return 'Level up! You are now level $level';
  }

  @override
  String get alarmDoneContinue => 'Continue';

  @override
  String get rewardsTitle => 'Rewards';

  @override
  String get rewardsDashboard => 'Dashboard';

  @override
  String get rewardsAchievements => 'Achievements';

  @override
  String get rewardsRecentActivity => 'Recent activity';

  @override
  String get rewardsEmpty =>
      'Nothing yet. Complete an alarm mission or check in a habit to earn XP.';

  @override
  String rewardsLevel(int level) {
    return 'Level $level';
  }

  @override
  String rewardsTotalXp(String xp) {
    return '$xp XP';
  }

  @override
  String rewardsXpToNext(String xp, int level) {
    return '$xp XP to level $level';
  }

  @override
  String get rewardsStreak => 'Streak';

  @override
  String get rewardsBest => 'Best';

  @override
  String get rewardsCoins => 'Coins';

  @override
  String get rewardsAllPrayers => 'All 5 prayers';

  @override
  String get rewardsFajr => 'Fajr';

  @override
  String get rewardsDhuhr => 'Dhuhr';

  @override
  String get rewardsAsr => 'Asr';

  @override
  String get rewardsMaghrib => 'Maghrib';

  @override
  String get rewardsIsha => 'Isha';

  @override
  String rewardsXpGain(int xp) {
    return '+$xp XP';
  }

  @override
  String get premiumFeatDashboardTitle => 'Advanced dashboard';

  @override
  String get premiumFeatDashboardSub =>
      'Insights, activity map, every section and Month view';

  @override
  String get premiumFeatCloudTitle => 'Cloud backup';

  @override
  String get premiumFeatCloudSub =>
      'Your progress is saved safely to your account';

  @override
  String get premiumFeatMissionsTitle => 'Premium missions';

  @override
  String get premiumFeatMissionsSub =>
      'Gym, Item Hunt and Sky Photo alarm missions';

  @override
  String get premiumFeatWorkoutsTitle => 'Quick workouts';

  @override
  String get premiumFeatWorkoutsSub => 'Guided workouts with rep counting';

  @override
  String get premiumPlanMonthly => 'Monthly';

  @override
  String get premiumPlanYearly => 'Yearly';

  @override
  String get premiumPlanLifetime => 'Lifetime';

  @override
  String premiumMonthlySub(String price) {
    return '7 days free, then $price/month';
  }

  @override
  String premiumYearlySub(String perMonth) {
    return '$perMonth per month, billed yearly';
  }

  @override
  String get premiumLifetimeSub => 'Pay once. Yours forever.';

  @override
  String get premiumBadgeFreeDays => '7 DAYS FREE';

  @override
  String get premiumBadgeBestValue => 'BEST VALUE';

  @override
  String premiumBadgeSave(int percent) {
    return 'SAVE $percent%';
  }

  @override
  String get premiumBadgePayOnce => 'PAY ONCE';

  @override
  String get premiumSuffixMonth => '/month';

  @override
  String get premiumSuffixYear => '/year';

  @override
  String get premiumCtaTrial => 'Start 7-day free trial';

  @override
  String get premiumCtaLifetime => 'Get lifetime access';

  @override
  String get premiumCtaContinue => 'Continue';

  @override
  String premiumLegalMonthly(String price) {
    return 'Free for 7 days, then $price/month. Cancel anytime in your store account.';
  }

  @override
  String get premiumLegalLifetime =>
      'One-time payment. No subscription, no renewals.';

  @override
  String get premiumLegalRenew =>
      'Renews automatically. Cancel anytime in your store account.';

  @override
  String get premiumRestore => 'Restore purchases';

  @override
  String get premiumActiveTitle => 'Premium is active';

  @override
  String premiumActiveBody(String plan) {
    return '$plan. Thank you for supporting RiseQuest!';
  }

  @override
  String get premiumActiveMonthly => 'Monthly plan';

  @override
  String get premiumActiveYearly => 'Yearly plan';

  @override
  String get premiumActiveLifetime => 'Lifetime access';

  @override
  String get premiumActiveDefault => 'Premium';

  @override
  String get premiumUnavailable =>
      'Plans could not be loaded. Check your internet and that the app is installed from Google Play / TestFlight.';

  @override
  String get premiumRetry => 'Retry';

  @override
  String get premiumMsgFailed => 'Purchase failed.';

  @override
  String get premiumMsgUnlocked => 'Premium unlocked. Thank you!';

  @override
  String get premiumMsgStartFailed => 'Could not start the purchase.';

  @override
  String get premiumMsgRestorePending =>
      'If you have an active purchase it will unlock shortly.';

  @override
  String get premiumMsgRestoreFailed => 'Restore failed.';

  @override
  String get premiumUnlockButton => 'Unlock with Premium';

  @override
  String get catShakeTitle => 'Shake to Wake';

  @override
  String get catShakeSub => 'Shake your phone';

  @override
  String get shakeInstruction => 'Swing your phone left and right';

  @override
  String get shakeHold => 'Hold it firmly in your hand';

  @override
  String shakeSwings(int count) {
    return '$count swings';
  }

  @override
  String get shakeNoSensor => 'Motion sensor is not responding.';

  @override
  String get sectionFree => 'Free';

  @override
  String get sectionPremium => 'Premium';
}
