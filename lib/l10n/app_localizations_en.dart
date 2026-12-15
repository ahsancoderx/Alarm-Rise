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
}
