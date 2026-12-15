import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppL10n
/// returned by `AppL10n.of(context)`.
///
/// Applications need to include `AppL10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppL10n.localizationsDelegates,
///   supportedLocales: AppL10n.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppL10n.supportedLocales
/// property.
abstract class AppL10n {
  AppL10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppL10n of(BuildContext context) {
    return Localizations.of<AppL10n>(context, AppL10n)!;
  }

  static const LocalizationsDelegate<AppL10n> delegate = _AppL10nDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'RiseQuest'**
  String get appName;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose language'**
  String get chooseLanguage;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get languageSystem;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @premiumTitle.
  ///
  /// In en, this message translates to:
  /// **'RiseQuest Premium'**
  String get premiumTitle;

  /// No description provided for @premiumTagline.
  ///
  /// In en, this message translates to:
  /// **'Wake up better. Level up every day.'**
  String get premiumTagline;

  /// No description provided for @restorePurchases.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get restorePurchases;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @unlockWithPremium.
  ///
  /// In en, this message translates to:
  /// **'Unlock with Premium'**
  String get unlockWithPremium;

  /// No description provided for @quickWorkout.
  ///
  /// In en, this message translates to:
  /// **'Quick workout'**
  String get quickWorkout;

  /// No description provided for @unlockQuickWorkout.
  ///
  /// In en, this message translates to:
  /// **'Unlock Quick Workout'**
  String get unlockQuickWorkout;

  /// No description provided for @startExercise.
  ///
  /// In en, this message translates to:
  /// **'Start {exercise}'**
  String startExercise(String exercise);

  /// No description provided for @workoutsCompleted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No workouts completed} =1{1 workout completed} other{{count} workouts completed}}'**
  String workoutsCompleted(int count);

  /// No description provided for @workoutXpNote.
  ///
  /// In en, this message translates to:
  /// **'XP is given for your first 3 workouts each day.'**
  String get workoutXpNote;

  /// No description provided for @freeWorkoutsLeft.
  ///
  /// In en, this message translates to:
  /// **'{left} of {total} free workouts left'**
  String freeWorkoutsLeft(int left, int total);

  /// No description provided for @freeWorkoutsUsedUp.
  ///
  /// In en, this message translates to:
  /// **'Free workouts used up. Go Premium to continue.'**
  String get freeWorkoutsUsedUp;

  /// No description provided for @greetingNight.
  ///
  /// In en, this message translates to:
  /// **'Good night'**
  String get greetingNight;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingEvening;

  /// No description provided for @greetingWithName.
  ///
  /// In en, this message translates to:
  /// **'{greeting}, {name}'**
  String greetingWithName(String greeting, String name);

  /// No description provided for @dateLine.
  ///
  /// In en, this message translates to:
  /// **'{weekday}, {day} {month}'**
  String dateLine(String weekday, int day, String month);

  /// No description provided for @countdownDaysHours.
  ///
  /// In en, this message translates to:
  /// **'in {days}d {hours}h'**
  String countdownDaysHours(int days, int hours);

  /// No description provided for @countdownHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'in {hours}h {minutes}m'**
  String countdownHoursMinutes(int hours, int minutes);

  /// No description provided for @countdownMinutes.
  ///
  /// In en, this message translates to:
  /// **'in {minutes}m'**
  String countdownMinutes(int minutes);

  /// No description provided for @countdownLessMinute.
  ///
  /// In en, this message translates to:
  /// **'in less than a minute'**
  String get countdownLessMinute;

  /// No description provided for @nextAlarm.
  ///
  /// In en, this message translates to:
  /// **'NEXT ALARM'**
  String get nextAlarm;

  /// No description provided for @noAlarmSet.
  ///
  /// In en, this message translates to:
  /// **'No alarm set'**
  String get noAlarmSet;

  /// No description provided for @noAlarmSub.
  ///
  /// In en, this message translates to:
  /// **'Create a mission alarm and rise with purpose.'**
  String get noAlarmSub;

  /// No description provided for @createAlarm.
  ///
  /// In en, this message translates to:
  /// **'Create alarm'**
  String get createAlarm;

  /// No description provided for @goPremium.
  ///
  /// In en, this message translates to:
  /// **'Go Premium'**
  String get goPremium;

  /// No description provided for @premiumBannerSub.
  ///
  /// In en, this message translates to:
  /// **'Tones, missions and insights'**
  String get premiumBannerSub;

  /// No description provided for @tryIt.
  ///
  /// In en, this message translates to:
  /// **'Try'**
  String get tryIt;

  /// No description provided for @dayStreak.
  ///
  /// In en, this message translates to:
  /// **'Day streak'**
  String get dayStreak;

  /// No description provided for @totalXp.
  ///
  /// In en, this message translates to:
  /// **'Total XP'**
  String get totalXp;

  /// No description provided for @levelN.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String levelN(int level);

  /// No description provided for @xpToNextLevel.
  ///
  /// In en, this message translates to:
  /// **'{xp} XP to next level'**
  String xpToNextLevel(String xp);

  /// No description provided for @todaysQuests.
  ///
  /// In en, this message translates to:
  /// **'Today\'s quests'**
  String get todaysQuests;

  /// No description provided for @questAlarmMission.
  ///
  /// In en, this message translates to:
  /// **'Complete your alarm mission'**
  String get questAlarmMission;

  /// No description provided for @questPrayAll.
  ///
  /// In en, this message translates to:
  /// **'Pray all 5 prayers ({done}/5)'**
  String questPrayAll(int done);

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @xpPlus.
  ///
  /// In en, this message translates to:
  /// **'+{xp} XP'**
  String xpPlus(int xp);

  /// No description provided for @addHabitsHint.
  ///
  /// In en, this message translates to:
  /// **'Add habits in the Routine tab.'**
  String get addHabitsHint;

  /// No description provided for @habitDrinkWater.
  ///
  /// In en, this message translates to:
  /// **'Drink water'**
  String get habitDrinkWater;

  /// No description provided for @habitReadQuran.
  ///
  /// In en, this message translates to:
  /// **'Read Quran'**
  String get habitReadQuran;

  /// No description provided for @habitExercise.
  ///
  /// In en, this message translates to:
  /// **'Exercise'**
  String get habitExercise;

  /// No description provided for @habitSleepEarly.
  ///
  /// In en, this message translates to:
  /// **'Sleep before 11 PM'**
  String get habitSleepEarly;

  /// No description provided for @authSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignIn;

  /// No description provided for @authRegister.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get authRegister;

  /// No description provided for @authCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authCreateAccount;

  /// No description provided for @authSendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get authSendResetLink;

  /// No description provided for @authWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get authWelcomeBack;

  /// No description provided for @authCreateYourAccount.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get authCreateYourAccount;

  /// No description provided for @authResetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get authResetPassword;

  /// No description provided for @authCheckInbox.
  ///
  /// In en, this message translates to:
  /// **'Check your inbox'**
  String get authCheckInbox;

  /// No description provided for @authSubSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue your streak.'**
  String get authSubSignIn;

  /// No description provided for @authSubRegister.
  ///
  /// In en, this message translates to:
  /// **'Save your streak, XP and alarms safely.'**
  String get authSubRegister;

  /// No description provided for @authSubSent.
  ///
  /// In en, this message translates to:
  /// **'We sent a reset link to {email}'**
  String authSubSent(String email);

  /// No description provided for @authSubForgot.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and we will send you a reset link.'**
  String get authSubForgot;

  /// No description provided for @authFullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get authFullName;

  /// No description provided for @authEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmail;

  /// No description provided for @authPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// No description provided for @authConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get authConfirmPassword;

  /// No description provided for @authShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get authShowPassword;

  /// No description provided for @authHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get authHidePassword;

  /// No description provided for @authEnterName.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get authEnterName;

  /// No description provided for @authNameShort.
  ///
  /// In en, this message translates to:
  /// **'Name is too short'**
  String get authNameShort;

  /// No description provided for @authEnterEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get authEnterEmail;

  /// No description provided for @authInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get authInvalidEmail;

  /// No description provided for @authEnterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get authEnterPassword;

  /// No description provided for @authMin6.
  ///
  /// In en, this message translates to:
  /// **'At least 6 characters'**
  String get authMin6;

  /// No description provided for @authConfirmYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm your password'**
  String get authConfirmYourPassword;

  /// No description provided for @authPasswordsMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get authPasswordsMismatch;

  /// No description provided for @authForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get authForgotPassword;

  /// No description provided for @authOr.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get authOr;

  /// No description provided for @authContinueGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get authContinueGoogle;

  /// No description provided for @authTerms.
  ///
  /// In en, this message translates to:
  /// **'By continuing you agree to our Terms and Privacy Policy.'**
  String get authTerms;

  /// No description provided for @authBackToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get authBackToSignIn;

  /// No description provided for @authSentInfo.
  ///
  /// In en, this message translates to:
  /// **'Open the email and tap the link to set a new password. Check spam if you do not see it.'**
  String get authSentInfo;

  /// No description provided for @authResendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend link in {seconds}s'**
  String authResendIn(int seconds);

  /// No description provided for @authResend.
  ///
  /// In en, this message translates to:
  /// **'Resend link'**
  String get authResend;

  /// No description provided for @authUseDifferentEmail.
  ///
  /// In en, this message translates to:
  /// **'Use a different email'**
  String get authUseDifferentEmail;

  /// No description provided for @authResetSentAgain.
  ///
  /// In en, this message translates to:
  /// **'Reset link sent again.'**
  String get authResetSentAgain;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get errorGeneric;

  /// No description provided for @strengthMin6.
  ///
  /// In en, this message translates to:
  /// **'Min 6 chars'**
  String get strengthMin6;

  /// No description provided for @strengthTooWeak.
  ///
  /// In en, this message translates to:
  /// **'Too weak'**
  String get strengthTooWeak;

  /// No description provided for @strengthFair.
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get strengthFair;

  /// No description provided for @strengthGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get strengthGood;

  /// No description provided for @strengthStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get strengthStrong;

  /// No description provided for @errInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'That email address is not valid.'**
  String get errInvalidEmail;

  /// No description provided for @errWrongCredentials.
  ///
  /// In en, this message translates to:
  /// **'Email or password is incorrect.'**
  String get errWrongCredentials;

  /// No description provided for @errEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'This email is already registered. Try signing in.'**
  String get errEmailInUse;

  /// No description provided for @errWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Password is too weak. Use at least 6 characters.'**
  String get errWeakPassword;

  /// No description provided for @errNoInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection.'**
  String get errNoInternet;

  /// No description provided for @errTooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please try again later.'**
  String get errTooManyAttempts;

  /// No description provided for @errRecentLogin.
  ///
  /// In en, this message translates to:
  /// **'For security, please sign in again and retry.'**
  String get errRecentLogin;

  /// No description provided for @errUserDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled.'**
  String get errUserDisabled;

  /// No description provided for @errOpNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'This sign-in method is not enabled yet.'**
  String get errOpNotAllowed;

  /// No description provided for @errDifferentCredential.
  ///
  /// In en, this message translates to:
  /// **'An account already exists with this email. Try another sign-in method.'**
  String get errDifferentCredential;

  /// No description provided for @errGoogleFailed.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in failed. Please try again.'**
  String get errGoogleFailed;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @profileSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to RiseQuest'**
  String get profileSignInTitle;

  /// No description provided for @profileSignInSub.
  ///
  /// In en, this message translates to:
  /// **'Back up your streak and XP, and keep your data safe.'**
  String get profileSignInSub;

  /// No description provided for @profileDefaultName.
  ///
  /// In en, this message translates to:
  /// **'RiseQuest user'**
  String get profileDefaultName;

  /// No description provided for @profileBadgePremium.
  ///
  /// In en, this message translates to:
  /// **'PREMIUM'**
  String get profileBadgePremium;

  /// No description provided for @profileBadgeFree.
  ///
  /// In en, this message translates to:
  /// **'FREE PLAN'**
  String get profileBadgeFree;

  /// No description provided for @profilePremiumIsActive.
  ///
  /// In en, this message translates to:
  /// **'Premium is active'**
  String get profilePremiumIsActive;

  /// No description provided for @profileUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Premium'**
  String get profileUpgrade;

  /// No description provided for @profileThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your support'**
  String get profileThanks;

  /// No description provided for @profileAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get profileAppearance;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @profilePreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get profilePreferences;

  /// No description provided for @profileTypingSound.
  ///
  /// In en, this message translates to:
  /// **'Typing mission sound'**
  String get profileTypingSound;

  /// No description provided for @profileNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications and permissions'**
  String get profileNotifications;

  /// No description provided for @profileNotificationsSub.
  ///
  /// In en, this message translates to:
  /// **'Make sure alarms can ring on time'**
  String get profileNotificationsSub;

  /// No description provided for @profileSubscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get profileSubscription;

  /// No description provided for @profilePremiumActive.
  ///
  /// In en, this message translates to:
  /// **'Premium active'**
  String get profilePremiumActive;

  /// No description provided for @profileRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get profileRestore;

  /// No description provided for @profileRestoring.
  ///
  /// In en, this message translates to:
  /// **'Checking your purchases...'**
  String get profileRestoring;

  /// No description provided for @profileSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get profileSupport;

  /// No description provided for @profilePrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get profilePrivacy;

  /// No description provided for @profileTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of service'**
  String get profileTerms;

  /// No description provided for @profileAbout.
  ///
  /// In en, this message translates to:
  /// **'About RiseQuest'**
  String get profileAbout;

  /// No description provided for @profileTagline.
  ///
  /// In en, this message translates to:
  /// **'Wake up. Level up.'**
  String get profileTagline;

  /// No description provided for @profileAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get profileAccount;

  /// No description provided for @profileSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get profileSignOut;

  /// No description provided for @profileSignOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get profileSignOutTitle;

  /// No description provided for @profileSignOutBody.
  ///
  /// In en, this message translates to:
  /// **'You can sign in again anytime.'**
  String get profileSignOutBody;

  /// No description provided for @profileDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get profileDelete;

  /// No description provided for @profileDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account?'**
  String get profileDeleteTitle;

  /// No description provided for @profileDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Your account will be permanently deleted. This cannot be undone.'**
  String get profileDeleteBody;

  /// No description provided for @profileLinkError.
  ///
  /// In en, this message translates to:
  /// **'Could not open the link.'**
  String get profileLinkError;
}

class _AppL10nDelegate extends LocalizationsDelegate<AppL10n> {
  const _AppL10nDelegate();

  @override
  Future<AppL10n> load(Locale locale) {
    return SynchronousFuture<AppL10n>(lookupAppL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppL10nDelegate old) => false;
}

AppL10n lookupAppL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppL10nAr();
    case 'en':
      return AppL10nEn();
  }

  throw FlutterError(
    'AppL10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
