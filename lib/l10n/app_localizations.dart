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

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @am.
  ///
  /// In en, this message translates to:
  /// **'AM'**
  String get am;

  /// No description provided for @pm.
  ///
  /// In en, this message translates to:
  /// **'PM'**
  String get pm;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navAlarms.
  ///
  /// In en, this message translates to:
  /// **'Alarms'**
  String get navAlarms;

  /// No description provided for @navRoutine.
  ///
  /// In en, this message translates to:
  /// **'Routine'**
  String get navRoutine;

  /// No description provided for @navRewards.
  ///
  /// In en, this message translates to:
  /// **'Rewards'**
  String get navRewards;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @alarms.
  ///
  /// In en, this message translates to:
  /// **'Alarms'**
  String get alarms;

  /// No description provided for @newAlarm.
  ///
  /// In en, this message translates to:
  /// **'New alarm'**
  String get newAlarm;

  /// No description provided for @editAlarm.
  ///
  /// In en, this message translates to:
  /// **'Edit alarm'**
  String get editAlarm;

  /// No description provided for @noAlarmsYet.
  ///
  /// In en, this message translates to:
  /// **'No alarms yet'**
  String get noAlarmsYet;

  /// No description provided for @noAlarmsHint.
  ///
  /// In en, this message translates to:
  /// **'Tap \"New alarm\" to create your first one.'**
  String get noAlarmsHint;

  /// No description provided for @takeRefPhotoFirst.
  ///
  /// In en, this message translates to:
  /// **'Take a reference photo of your spot first'**
  String get takeRefPhotoFirst;

  /// No description provided for @repeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get repeat;

  /// No description provided for @referenceSpot.
  ///
  /// In en, this message translates to:
  /// **'Reference spot'**
  String get referenceSpot;

  /// No description provided for @workout.
  ///
  /// In en, this message translates to:
  /// **'Workout'**
  String get workout;

  /// No description provided for @typingLines.
  ///
  /// In en, this message translates to:
  /// **'Typing lines'**
  String get typingLines;

  /// No description provided for @linesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 line} other{{count} lines}}'**
  String linesCount(int count);

  /// No description provided for @linesMatchTime.
  ///
  /// In en, this message translates to:
  /// **'Lines match the time of your alarm.'**
  String get linesMatchTime;

  /// No description provided for @sound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get sound;

  /// No description provided for @alarmTone.
  ///
  /// In en, this message translates to:
  /// **'Alarm tone'**
  String get alarmTone;

  /// No description provided for @vibration.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get vibration;

  /// No description provided for @label.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get label;

  /// No description provided for @labelHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Fajr, Gym, College'**
  String get labelHint;

  /// No description provided for @saveAlarm.
  ///
  /// In en, this message translates to:
  /// **'Save alarm'**
  String get saveAlarm;

  /// No description provided for @soundOffFinish.
  ///
  /// In en, this message translates to:
  /// **'Sound off. Finish the mission to stop the alarm.'**
  String get soundOffFinish;

  /// No description provided for @unmuteSound.
  ///
  /// In en, this message translates to:
  /// **'Unmute sound'**
  String get unmuteSound;

  /// No description provided for @muteSound.
  ///
  /// In en, this message translates to:
  /// **'Mute sound'**
  String get muteSound;

  /// No description provided for @muteSoundVibration.
  ///
  /// In en, this message translates to:
  /// **'Mute sound (vibration stays on)'**
  String get muteSoundVibration;

  /// No description provided for @skyInstruction.
  ///
  /// In en, this message translates to:
  /// **'Take a clear photo of the sky. Step outside or go to an open window.'**
  String get skyInstruction;

  /// No description provided for @roomInstruction.
  ///
  /// In en, this message translates to:
  /// **'Walk to your spot and take a photo of it.'**
  String get roomInstruction;

  /// No description provided for @goodMorningRise.
  ///
  /// In en, this message translates to:
  /// **'Good morning! Time to rise.'**
  String get goodMorningRise;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @chooseAlarmType.
  ///
  /// In en, this message translates to:
  /// **'Choose alarm type'**
  String get chooseAlarmType;

  /// No description provided for @whatWakeYou.
  ///
  /// In en, this message translates to:
  /// **'What should wake you up?'**
  String get whatWakeYou;

  /// No description provided for @pickMission.
  ///
  /// In en, this message translates to:
  /// **'Pick a mission to dismiss your alarm.'**
  String get pickMission;

  /// No description provided for @proHint.
  ///
  /// In en, this message translates to:
  /// **'Missions with this tag need Premium.'**
  String get proHint;

  /// No description provided for @catSimpleTitle.
  ///
  /// In en, this message translates to:
  /// **'Simple'**
  String get catSimpleTitle;

  /// No description provided for @catSimpleSub.
  ///
  /// In en, this message translates to:
  /// **'Just tap to dismiss'**
  String get catSimpleSub;

  /// No description provided for @catMathTitle.
  ///
  /// In en, this message translates to:
  /// **'Math'**
  String get catMathTitle;

  /// No description provided for @catMathSub.
  ///
  /// In en, this message translates to:
  /// **'Solve a quick problem'**
  String get catMathSub;

  /// No description provided for @catSkyTitle.
  ///
  /// In en, this message translates to:
  /// **'Sky Photo'**
  String get catSkyTitle;

  /// No description provided for @catSkySub.
  ///
  /// In en, this message translates to:
  /// **'Photograph the sky'**
  String get catSkySub;

  /// No description provided for @catRoomTitle.
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get catRoomTitle;

  /// No description provided for @catRoomSub.
  ///
  /// In en, this message translates to:
  /// **'Photograph your spot'**
  String get catRoomSub;

  /// No description provided for @catFitnessTitle.
  ///
  /// In en, this message translates to:
  /// **'Gym'**
  String get catFitnessTitle;

  /// No description provided for @catFitnessSub.
  ///
  /// In en, this message translates to:
  /// **'Do a quick workout'**
  String get catFitnessSub;

  /// No description provided for @catFaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Face'**
  String get catFaceTitle;

  /// No description provided for @catFaceSub.
  ///
  /// In en, this message translates to:
  /// **'Show your face to the camera'**
  String get catFaceSub;

  /// No description provided for @catHuntTitle.
  ///
  /// In en, this message translates to:
  /// **'Item Hunt'**
  String get catHuntTitle;

  /// No description provided for @catHuntSub.
  ///
  /// In en, this message translates to:
  /// **'Find an item at home'**
  String get catHuntSub;

  /// No description provided for @catTypingTitle.
  ///
  /// In en, this message translates to:
  /// **'Typing'**
  String get catTypingTitle;

  /// No description provided for @catTypingSub.
  ///
  /// In en, this message translates to:
  /// **'Type motivational lines'**
  String get catTypingSub;

  /// No description provided for @chooseExercise.
  ///
  /// In en, this message translates to:
  /// **'Choose exercise'**
  String get chooseExercise;

  /// No description provided for @exSquats.
  ///
  /// In en, this message translates to:
  /// **'Squats'**
  String get exSquats;

  /// No description provided for @exPushups.
  ///
  /// In en, this message translates to:
  /// **'Push-ups'**
  String get exPushups;

  /// No description provided for @exSitups.
  ///
  /// In en, this message translates to:
  /// **'Sit-ups'**
  String get exSitups;

  /// No description provided for @exJumpingJacks.
  ///
  /// In en, this message translates to:
  /// **'Jumping jacks'**
  String get exJumpingJacks;

  /// No description provided for @exLunges.
  ///
  /// In en, this message translates to:
  /// **'Lunges'**
  String get exLunges;

  /// No description provided for @exPlank.
  ///
  /// In en, this message translates to:
  /// **'Plank'**
  String get exPlank;

  /// No description provided for @chooseFromPhone.
  ///
  /// In en, this message translates to:
  /// **'Choose from phone'**
  String get chooseFromPhone;

  /// No description provided for @fileNotInApp.
  ///
  /// In en, this message translates to:
  /// **'File not in app: {name}'**
  String fileNotInApp(String name);

  /// No description provided for @couldNotPlay.
  ///
  /// In en, this message translates to:
  /// **'Could not play this sound'**
  String get couldNotPlay;

  /// No description provided for @couldNotAddFile.
  ///
  /// In en, this message translates to:
  /// **'Could not add this file'**
  String get couldNotAddFile;

  /// No description provided for @premiumToneHint.
  ///
  /// In en, this message translates to:
  /// **'Premium tone. You can preview it, but saving needs Premium.'**
  String get premiumToneHint;

  /// No description provided for @unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlock;

  /// No description provided for @toneCatSounds.
  ///
  /// In en, this message translates to:
  /// **'Sounds'**
  String get toneCatSounds;

  /// No description provided for @toneCatMusic.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get toneCatMusic;

  /// No description provided for @toneCatNature.
  ///
  /// In en, this message translates to:
  /// **'Nature'**
  String get toneCatNature;

  /// No description provided for @toneCatBirds.
  ///
  /// In en, this message translates to:
  /// **'Birds'**
  String get toneCatBirds;

  /// No description provided for @toneCatRain.
  ///
  /// In en, this message translates to:
  /// **'Rain & Water'**
  String get toneCatRain;

  /// No description provided for @toneCatCalm.
  ///
  /// In en, this message translates to:
  /// **'Calm'**
  String get toneCatCalm;

  /// No description provided for @toneCatEnergetic.
  ///
  /// In en, this message translates to:
  /// **'Energetic'**
  String get toneCatEnergetic;

  /// No description provided for @toneCatClassic.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get toneCatClassic;

  /// No description provided for @toneCatIslamic.
  ///
  /// In en, this message translates to:
  /// **'Islamic'**
  String get toneCatIslamic;

  /// No description provided for @toneCatFunny.
  ///
  /// In en, this message translates to:
  /// **'Funny'**
  String get toneCatFunny;

  /// No description provided for @toneCatDevice.
  ///
  /// In en, this message translates to:
  /// **'My device'**
  String get toneCatDevice;

  /// No description provided for @toneClassicAlarm.
  ///
  /// In en, this message translates to:
  /// **'Classic Alarm'**
  String get toneClassicAlarm;

  /// No description provided for @toneDigitalBeep.
  ///
  /// In en, this message translates to:
  /// **'Digital Beep'**
  String get toneDigitalBeep;

  /// No description provided for @toneRooster.
  ///
  /// In en, this message translates to:
  /// **'Rooster'**
  String get toneRooster;

  /// No description provided for @toneMorningPiano.
  ///
  /// In en, this message translates to:
  /// **'Morning Piano'**
  String get toneMorningPiano;

  /// No description provided for @toneSoftGuitar.
  ///
  /// In en, this message translates to:
  /// **'Soft Guitar'**
  String get toneSoftGuitar;

  /// No description provided for @toneAzan.
  ///
  /// In en, this message translates to:
  /// **'Azan'**
  String get toneAzan;

  /// No description provided for @toneFajrAzan.
  ///
  /// In en, this message translates to:
  /// **'Fajr Azan'**
  String get toneFajrAzan;

  /// No description provided for @toneAzanSalah.
  ///
  /// In en, this message translates to:
  /// **'Azan Salah'**
  String get toneAzanSalah;

  /// No description provided for @dashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboardTitle;

  /// No description provided for @guide.
  ///
  /// In en, this message translates to:
  /// **'Guide'**
  String get guide;

  /// No description provided for @cloudBackup.
  ///
  /// In en, this message translates to:
  /// **'Cloud backup'**
  String get cloudBackup;

  /// No description provided for @backupDone.
  ///
  /// In en, this message translates to:
  /// **'Backed up to your account.'**
  String get backupDone;

  /// No description provided for @backupSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in from Profile to back up your data.'**
  String get backupSignIn;

  /// No description provided for @backupFailed.
  ///
  /// In en, this message translates to:
  /// **'Backup failed. Check your connection.'**
  String get backupFailed;

  /// No description provided for @tabOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get tabOverview;

  /// No description provided for @tabAlarms.
  ///
  /// In en, this message translates to:
  /// **'Alarms'**
  String get tabAlarms;

  /// No description provided for @tabHabits.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get tabHabits;

  /// No description provided for @tabFitness.
  ///
  /// In en, this message translates to:
  /// **'Fitness'**
  String get tabFitness;

  /// No description provided for @tabPrayers.
  ///
  /// In en, this message translates to:
  /// **'Prayers'**
  String get tabPrayers;

  /// No description provided for @gateInsightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Smart insights'**
  String get gateInsightsTitle;

  /// No description provided for @gateInsightsSub.
  ///
  /// In en, this message translates to:
  /// **'See what is improving and what needs attention.'**
  String get gateInsightsSub;

  /// No description provided for @gateActivityTitle.
  ///
  /// In en, this message translates to:
  /// **'Activity map'**
  String get gateActivityTitle;

  /// No description provided for @gateActivitySub.
  ///
  /// In en, this message translates to:
  /// **'Spot your strongest days at a glance.'**
  String get gateActivitySub;

  /// No description provided for @gateHabitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Habit analytics'**
  String get gateHabitsTitle;

  /// No description provided for @gateHabitsSub.
  ///
  /// In en, this message translates to:
  /// **'See how consistent you are with every habit.'**
  String get gateHabitsSub;

  /// No description provided for @gateFitnessTitle.
  ///
  /// In en, this message translates to:
  /// **'Fitness analytics'**
  String get gateFitnessTitle;

  /// No description provided for @gateFitnessSub.
  ///
  /// In en, this message translates to:
  /// **'Track reps, workouts and gym alarms over time.'**
  String get gateFitnessSub;

  /// No description provided for @gatePrayersTitle.
  ///
  /// In en, this message translates to:
  /// **'Prayer analytics'**
  String get gatePrayersTitle;

  /// No description provided for @gatePrayersSub.
  ///
  /// In en, this message translates to:
  /// **'Follow your prayer consistency day by day.'**
  String get gatePrayersSub;

  /// No description provided for @periodDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get periodDay;

  /// No description provided for @periodWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get periodWeek;

  /// No description provided for @periodMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get periodMonth;

  /// No description provided for @periodWordDay.
  ///
  /// In en, this message translates to:
  /// **'day'**
  String get periodWordDay;

  /// No description provided for @periodWordWeek.
  ///
  /// In en, this message translates to:
  /// **'week'**
  String get periodWordWeek;

  /// No description provided for @periodWordMonth.
  ///
  /// In en, this message translates to:
  /// **'month'**
  String get periodWordMonth;

  /// No description provided for @rangeToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get rangeToday;

  /// No description provided for @rangeYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get rangeYesterday;

  /// No description provided for @rangeThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get rangeThisWeek;

  /// No description provided for @rangeThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get rangeThisMonth;

  /// No description provided for @rangeWeekSameMonth.
  ///
  /// In en, this message translates to:
  /// **'{start} – {end} {month}'**
  String rangeWeekSameMonth(int start, int end, String month);

  /// No description provided for @rangeWeekCross.
  ///
  /// In en, this message translates to:
  /// **'{startDay} {startMonth} – {endDay} {endMonth}'**
  String rangeWeekCross(
    int startDay,
    String startMonth,
    int endDay,
    String endMonth,
  );

  /// No description provided for @rangeMonthYear.
  ///
  /// In en, this message translates to:
  /// **'{month} {year}'**
  String rangeMonthYear(String month, int year);

  /// No description provided for @heroAlarm.
  ///
  /// In en, this message translates to:
  /// **'alarm'**
  String get heroAlarm;

  /// No description provided for @heroWakeups.
  ///
  /// In en, this message translates to:
  /// **'wake-ups'**
  String get heroWakeups;

  /// No description provided for @streakBest.
  ///
  /// In en, this message translates to:
  /// **'{streak} day streak · best {best}'**
  String streakBest(int streak, int best);

  /// No description provided for @kpiAlarmsDone.
  ///
  /// In en, this message translates to:
  /// **'Alarms done'**
  String get kpiAlarmsDone;

  /// No description provided for @kpiHabitCheckIns.
  ///
  /// In en, this message translates to:
  /// **'Habit check-ins'**
  String get kpiHabitCheckIns;

  /// No description provided for @kpiWorkouts.
  ///
  /// In en, this message translates to:
  /// **'Workouts'**
  String get kpiWorkouts;

  /// No description provided for @kpiCoins.
  ///
  /// In en, this message translates to:
  /// **'Coins earned'**
  String get kpiCoins;

  /// No description provided for @repsCount.
  ///
  /// In en, this message translates to:
  /// **'{reps} reps'**
  String repsCount(String reps);

  /// No description provided for @xpAmount.
  ///
  /// In en, this message translates to:
  /// **'{xp} XP'**
  String xpAmount(String xp);

  /// No description provided for @insightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get insightsTitle;

  /// No description provided for @xpPerDay.
  ///
  /// In en, this message translates to:
  /// **'XP per day'**
  String get xpPerDay;

  /// No description provided for @activityTitle.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get activityTitle;

  /// No description provided for @timelineTitle.
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get timelineTitle;

  /// No description provided for @nothingRecorded.
  ///
  /// In en, this message translates to:
  /// **'Nothing recorded on this day yet.'**
  String get nothingRecorded;

  /// No description provided for @alarmsWakeup.
  ///
  /// In en, this message translates to:
  /// **'Alarms & wake-up'**
  String get alarmsWakeup;

  /// No description provided for @average.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get average;

  /// No description provided for @earliest.
  ///
  /// In en, this message translates to:
  /// **'Earliest'**
  String get earliest;

  /// No description provided for @latest.
  ///
  /// In en, this message translates to:
  /// **'Latest'**
  String get latest;

  /// No description provided for @missionsCompleted.
  ///
  /// In en, this message translates to:
  /// **'Missions completed'**
  String get missionsCompleted;

  /// No description provided for @noMissionsYet.
  ///
  /// In en, this message translates to:
  /// **'No missions yet.'**
  String get noMissionsYet;

  /// No description provided for @habitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get habitsTitle;

  /// No description provided for @checkInsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} check-ins'**
  String checkInsCount(int count);

  /// No description provided for @noHabitsYet.
  ///
  /// In en, this message translates to:
  /// **'No habits yet.'**
  String get noHabitsYet;

  /// No description provided for @labelNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get labelNew;

  /// No description provided for @fitnessTitle.
  ///
  /// In en, this message translates to:
  /// **'Fitness'**
  String get fitnessTitle;

  /// No description provided for @totalReps.
  ///
  /// In en, this message translates to:
  /// **'Total reps'**
  String get totalReps;

  /// No description provided for @gymAlarms.
  ///
  /// In en, this message translates to:
  /// **'Gym alarms'**
  String get gymAlarms;

  /// No description provided for @noWorkoutsYet.
  ///
  /// In en, this message translates to:
  /// **'No workouts yet.'**
  String get noWorkoutsYet;

  /// No description provided for @repsSessions.
  ///
  /// In en, this message translates to:
  /// **'{reps} reps · {sessions}x'**
  String repsSessions(int reps, int sessions);

  /// No description provided for @prayersTitle.
  ///
  /// In en, this message translates to:
  /// **'Prayers'**
  String get prayersTitle;

  /// No description provided for @prayerFajr.
  ///
  /// In en, this message translates to:
  /// **'Fajr'**
  String get prayerFajr;

  /// No description provided for @prayerDhuhr.
  ///
  /// In en, this message translates to:
  /// **'Dhuhr'**
  String get prayerDhuhr;

  /// No description provided for @prayerAsr.
  ///
  /// In en, this message translates to:
  /// **'Asr'**
  String get prayerAsr;

  /// No description provided for @prayerMaghrib.
  ///
  /// In en, this message translates to:
  /// **'Maghrib'**
  String get prayerMaghrib;

  /// No description provided for @prayerIsha.
  ///
  /// In en, this message translates to:
  /// **'Isha'**
  String get prayerIsha;

  /// No description provided for @deltaNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get deltaNew;

  /// No description provided for @deltaSame.
  ///
  /// In en, this message translates to:
  /// **'Same'**
  String get deltaSame;

  /// No description provided for @less.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get less;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @insightBestDay.
  ///
  /// In en, this message translates to:
  /// **'Best day: {weekday}, {day} {month} with {xp} XP.'**
  String insightBestDay(String weekday, int day, String month, String xp);

  /// No description provided for @insightWokeEarlier.
  ///
  /// In en, this message translates to:
  /// **'You woke up {min} min earlier than last {period}.'**
  String insightWokeEarlier(int min, String period);

  /// No description provided for @insightWokeLater.
  ///
  /// In en, this message translates to:
  /// **'You woke up {min} min later than last {period}.'**
  String insightWokeLater(int min, String period);

  /// No description provided for @insightMostConsistent.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" is your most consistent habit ({pct}%).'**
  String insightMostConsistent(String name, int pct);

  /// No description provided for @insightNeedsAttention.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" needs attention: only {pct}% done.'**
  String insightNeedsAttention(String name, int pct);

  /// No description provided for @insightStreak.
  ///
  /// In en, this message translates to:
  /// **'You are on a {streak} day streak. Keep it going!'**
  String insightStreak(int streak);

  /// No description provided for @insightStart.
  ///
  /// In en, this message translates to:
  /// **'Complete an alarm mission or check in a habit to start building your report.'**
  String get insightStart;

  /// No description provided for @guideStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Pick a period'**
  String get guideStep1Title;

  /// No description provided for @guideStep1Text.
  ///
  /// In en, this message translates to:
  /// **'Switch between Day, Week and Month. Use the arrows to travel back in time.'**
  String get guideStep1Text;

  /// No description provided for @guideStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Explore one section at a time'**
  String get guideStep2Title;

  /// No description provided for @guideStep2Text.
  ///
  /// In en, this message translates to:
  /// **'Tap a chip to open Alarms, Habits, Fitness or Prayers. No endless scrolling.'**
  String get guideStep2Text;

  /// No description provided for @guideStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Tap to dig deeper'**
  String get guideStep3Title;

  /// No description provided for @guideStep3Text.
  ///
  /// In en, this message translates to:
  /// **'Tap a bar to see that day. Tap a day on the activity map to open its timeline.'**
  String get guideStep3Text;

  /// No description provided for @guideStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Unlock the full picture'**
  String get guideStep4Title;

  /// No description provided for @guideStep4Text.
  ///
  /// In en, this message translates to:
  /// **'Premium adds smart insights, the activity map, every section, Month view and cloud backup.'**
  String get guideStep4Text;

  /// No description provided for @guideSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get guideSkip;

  /// No description provided for @guideNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get guideNext;

  /// No description provided for @seePremium.
  ///
  /// In en, this message translates to:
  /// **'See Premium'**
  String get seePremium;

  /// No description provided for @maybeLater.
  ///
  /// In en, this message translates to:
  /// **'Maybe later'**
  String get maybeLater;

  /// No description provided for @yourProgress.
  ///
  /// In en, this message translates to:
  /// **'Your progress'**
  String get yourProgress;

  /// No description provided for @last7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days · {xp} XP'**
  String last7Days(String xp);

  /// No description provided for @viewFullReport.
  ///
  /// In en, this message translates to:
  /// **'View full report'**
  String get viewFullReport;

  /// No description provided for @skyVerified.
  ///
  /// In en, this message translates to:
  /// **'Sky verified'**
  String get skyVerified;

  /// No description provided for @skyNotDetected.
  ///
  /// In en, this message translates to:
  /// **'Sky not detected. Point the camera at the open sky.'**
  String get skyNotDetected;

  /// No description provided for @placeVerified.
  ///
  /// In en, this message translates to:
  /// **'Place verified'**
  String get placeVerified;

  /// No description provided for @noReferenceAvailable.
  ///
  /// In en, this message translates to:
  /// **'No reference available'**
  String get noReferenceAvailable;

  /// No description provided for @notYourSpot.
  ///
  /// In en, this message translates to:
  /// **'This does not look like your spot ({shared}/{needed} matched).'**
  String notYourSpot(int shared, int needed);

  /// No description provided for @alarmNotifBody.
  ///
  /// In en, this message translates to:
  /// **'Complete your mission to stop the alarm.'**
  String get alarmNotifBody;

  /// No description provided for @methodUmmAlQura.
  ///
  /// In en, this message translates to:
  /// **'Umm al-Qura (Saudi Arabia)'**
  String get methodUmmAlQura;

  /// No description provided for @methodDubai.
  ///
  /// In en, this message translates to:
  /// **'UAE'**
  String get methodDubai;

  /// No description provided for @methodKuwait.
  ///
  /// In en, this message translates to:
  /// **'Kuwait'**
  String get methodKuwait;

  /// No description provided for @methodQatar.
  ///
  /// In en, this message translates to:
  /// **'Qatar'**
  String get methodQatar;

  /// No description provided for @methodKarachi.
  ///
  /// In en, this message translates to:
  /// **'Karachi (Pakistan, India)'**
  String get methodKarachi;

  /// No description provided for @methodMwl.
  ///
  /// In en, this message translates to:
  /// **'Muslim World League (UK, Europe)'**
  String get methodMwl;

  /// No description provided for @methodIsna.
  ///
  /// In en, this message translates to:
  /// **'ISNA (USA, Canada)'**
  String get methodIsna;

  /// No description provided for @methodEgyptian.
  ///
  /// In en, this message translates to:
  /// **'Egyptian'**
  String get methodEgyptian;

  /// No description provided for @achFirstTitle.
  ///
  /// In en, this message translates to:
  /// **'First Rise'**
  String get achFirstTitle;

  /// No description provided for @achFirstDesc.
  ///
  /// In en, this message translates to:
  /// **'Complete your first alarm mission'**
  String get achFirstDesc;

  /// No description provided for @achStreak3Title.
  ///
  /// In en, this message translates to:
  /// **'3 Day Streak'**
  String get achStreak3Title;

  /// No description provided for @achStreak3Desc.
  ///
  /// In en, this message translates to:
  /// **'Wake up 3 days in a row'**
  String get achStreak3Desc;

  /// No description provided for @achStreak7Title.
  ///
  /// In en, this message translates to:
  /// **'Week Warrior'**
  String get achStreak7Title;

  /// No description provided for @achStreak7Desc.
  ///
  /// In en, this message translates to:
  /// **'Wake up 7 days in a row'**
  String get achStreak7Desc;

  /// No description provided for @achStreak30Title.
  ///
  /// In en, this message translates to:
  /// **'Unstoppable'**
  String get achStreak30Title;

  /// No description provided for @achStreak30Desc.
  ///
  /// In en, this message translates to:
  /// **'Wake up 30 days in a row'**
  String get achStreak30Desc;

  /// No description provided for @achEarlyTitle.
  ///
  /// In en, this message translates to:
  /// **'Early Bird'**
  String get achEarlyTitle;

  /// No description provided for @achEarlyDesc.
  ///
  /// In en, this message translates to:
  /// **'Finish a mission before 6 AM'**
  String get achEarlyDesc;

  /// No description provided for @achVarietyTitle.
  ///
  /// In en, this message translates to:
  /// **'Mission Master'**
  String get achVarietyTitle;

  /// No description provided for @achVarietyDesc.
  ///
  /// In en, this message translates to:
  /// **'Finish 3 different alarm types'**
  String get achVarietyDesc;

  /// No description provided for @achHabit10Title.
  ///
  /// In en, this message translates to:
  /// **'Habit Builder'**
  String get achHabit10Title;

  /// No description provided for @achHabit10Desc.
  ///
  /// In en, this message translates to:
  /// **'Check in 10 habits'**
  String get achHabit10Desc;

  /// No description provided for @achGym5Title.
  ///
  /// In en, this message translates to:
  /// **'Gym Rat'**
  String get achGym5Title;

  /// No description provided for @achGym5Desc.
  ///
  /// In en, this message translates to:
  /// **'Complete 5 workouts'**
  String get achGym5Desc;

  /// No description provided for @achXp1000Title.
  ///
  /// In en, this message translates to:
  /// **'XP Hunter'**
  String get achXp1000Title;

  /// No description provided for @achXp1000Desc.
  ///
  /// In en, this message translates to:
  /// **'Earn 1,000 XP'**
  String get achXp1000Desc;

  /// No description provided for @achLevel5Title.
  ///
  /// In en, this message translates to:
  /// **'Level 5'**
  String get achLevel5Title;

  /// No description provided for @achLevel5Desc.
  ///
  /// In en, this message translates to:
  /// **'Reach level 5'**
  String get achLevel5Desc;

  /// No description provided for @tabNamaz.
  ///
  /// In en, this message translates to:
  /// **'Namaz'**
  String get tabNamaz;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteHabitTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete habit?'**
  String get deleteHabitTitle;

  /// No description provided for @deleteHabitBody.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" and its history will be removed. XP you already earned stays.'**
  String deleteHabitBody(String name);

  /// No description provided for @habitUnchecked.
  ///
  /// In en, this message translates to:
  /// **'Habit unchecked'**
  String get habitUnchecked;

  /// No description provided for @addHabit.
  ///
  /// In en, this message translates to:
  /// **'Add habit'**
  String get addHabit;

  /// No description provided for @noHabitsHint.
  ///
  /// In en, this message translates to:
  /// **'No habits yet. Tap \"Add habit\" to start building your routine.'**
  String get noHabitsHint;

  /// No description provided for @habitsToday.
  ///
  /// In en, this message translates to:
  /// **'Today: {done} of {total} done'**
  String habitsToday(int done, int total);

  /// No description provided for @habitStreakXp.
  ///
  /// In en, this message translates to:
  /// **'{streak} day streak  •  +{xp} XP'**
  String habitStreakXp(int streak, int xp);

  /// No description provided for @newHabit.
  ///
  /// In en, this message translates to:
  /// **'New habit'**
  String get newHabit;

  /// No description provided for @habitHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Read 10 pages'**
  String get habitHint;

  /// No description provided for @saveHabit.
  ///
  /// In en, this message translates to:
  /// **'Save habit'**
  String get saveHabit;

  /// No description provided for @workoutComplete.
  ///
  /// In en, this message translates to:
  /// **'Workout complete!'**
  String get workoutComplete;

  /// No description provided for @xpCoins.
  ///
  /// In en, this message translates to:
  /// **'+{xp} XP   •   +{coins} coins'**
  String xpCoins(int xp, int coins);

  /// No description provided for @workoutLimitReached.
  ///
  /// In en, this message translates to:
  /// **'Great job! You reached today\'s workout XP limit.'**
  String get workoutLimitReached;

  /// No description provided for @prayerNotStarted.
  ///
  /// In en, this message translates to:
  /// **'{prayer} time has not started yet'**
  String prayerNotStarted(String prayer);

  /// No description provided for @unchecked.
  ///
  /// In en, this message translates to:
  /// **'Unchecked'**
  String get unchecked;

  /// No description provided for @prayerAlarmsTitle.
  ///
  /// In en, this message translates to:
  /// **'Prayer times & alarms'**
  String get prayerAlarmsTitle;

  /// No description provided for @setLocationHint.
  ///
  /// In en, this message translates to:
  /// **'Set your location to see prayer times and set Fajr or any prayer alarm. Works offline.'**
  String get setLocationHint;

  /// No description provided for @setMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Set my location'**
  String get setMyLocation;

  /// No description provided for @prayersToday.
  ///
  /// In en, this message translates to:
  /// **'{done} of 5 prayers today'**
  String prayersToday(int done);

  /// No description provided for @noPrayerTimes.
  ///
  /// In en, this message translates to:
  /// **'Prayer times are not available for this location.'**
  String get noPrayerTimes;

  /// No description provided for @dailyAlarmAt.
  ///
  /// In en, this message translates to:
  /// **'Daily alarm at {time}'**
  String dailyAlarmAt(String time);

  /// No description provided for @dailyAlarmAtAzan.
  ///
  /// In en, this message translates to:
  /// **'Daily alarm at azan'**
  String get dailyAlarmAtAzan;

  /// No description provided for @dailyAlarmBefore.
  ///
  /// In en, this message translates to:
  /// **'Daily alarm {min} min before'**
  String dailyAlarmBefore(int min);

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'NEXT'**
  String get next;

  /// No description provided for @sunriseNote.
  ///
  /// In en, this message translates to:
  /// **'Sunrise {time}  •  Times are calculated on your phone. Fine tune them in settings to match your mosque.'**
  String sunriseNote(String time);

  /// No description provided for @locationFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not get your location. Check GPS and permission, or choose a city.'**
  String get locationFailed;

  /// No description provided for @nearCity.
  ///
  /// In en, this message translates to:
  /// **'Near {city}'**
  String nearCity(String city);

  /// No description provided for @myLocation.
  ///
  /// In en, this message translates to:
  /// **'My location'**
  String get myLocation;

  /// No description provided for @useCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my current location'**
  String get useCurrentLocation;

  /// No description provided for @gpsOffline.
  ///
  /// In en, this message translates to:
  /// **'GPS, works without internet'**
  String get gpsOffline;

  /// No description provided for @searchCity.
  ///
  /// In en, this message translates to:
  /// **'Search city'**
  String get searchCity;

  /// No description provided for @prayerSettings.
  ///
  /// In en, this message translates to:
  /// **'Prayer settings'**
  String get prayerSettings;

  /// No description provided for @calcMethod.
  ///
  /// In en, this message translates to:
  /// **'Calculation method'**
  String get calcMethod;

  /// No description provided for @calcMethodSub.
  ///
  /// In en, this message translates to:
  /// **'Decides Fajr, Maghrib and Isha.'**
  String get calcMethodSub;

  /// No description provided for @madhabTitle.
  ///
  /// In en, this message translates to:
  /// **'Madhab (Asr time)'**
  String get madhabTitle;

  /// No description provided for @madhabSub.
  ///
  /// In en, this message translates to:
  /// **'Only Asr changes. Hanafi is later; Shafi\'i, Maliki and Hanbali are the same.'**
  String get madhabSub;

  /// No description provided for @madhabHanafi.
  ///
  /// In en, this message translates to:
  /// **'Hanafi'**
  String get madhabHanafi;

  /// No description provided for @madhabShafii.
  ///
  /// In en, this message translates to:
  /// **'Shafi\'i'**
  String get madhabShafii;

  /// No description provided for @madhabMaliki.
  ///
  /// In en, this message translates to:
  /// **'Maliki'**
  String get madhabMaliki;

  /// No description provided for @madhabHanbali.
  ///
  /// In en, this message translates to:
  /// **'Hanbali'**
  String get madhabHanbali;

  /// No description provided for @fineTune.
  ///
  /// In en, this message translates to:
  /// **'Fine tune (minutes)'**
  String get fineTune;

  /// No description provided for @fineTuneSub.
  ///
  /// In en, this message translates to:
  /// **'Match your local mosque timetable.'**
  String get fineTuneSub;

  /// No description provided for @prayerAlarmTitle.
  ///
  /// In en, this message translates to:
  /// **'{prayer} alarm'**
  String prayerAlarmTitle(String prayer);

  /// No description provided for @alarmOn.
  ///
  /// In en, this message translates to:
  /// **'Alarm on'**
  String get alarmOn;

  /// No description provided for @alarmTime.
  ///
  /// In en, this message translates to:
  /// **'Alarm time'**
  String get alarmTime;

  /// No description provided for @masjidTime.
  ///
  /// In en, this message translates to:
  /// **'My masjid time'**
  String get masjidTime;

  /// No description provided for @autoTime.
  ///
  /// In en, this message translates to:
  /// **'Auto (calculated)'**
  String get autoTime;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @atAzan.
  ///
  /// In en, this message translates to:
  /// **'At azan'**
  String get atAzan;

  /// No description provided for @minBefore.
  ///
  /// In en, this message translates to:
  /// **'{min} min before'**
  String minBefore(int min);

  /// No description provided for @wakeMission.
  ///
  /// In en, this message translates to:
  /// **'Wake-up mission'**
  String get wakeMission;

  /// No description provided for @missionNote.
  ///
  /// In en, this message translates to:
  /// **'With a mission, the azan keeps playing until you finish it.'**
  String get missionNote;

  /// No description provided for @tone.
  ///
  /// In en, this message translates to:
  /// **'Tone'**
  String get tone;

  /// No description provided for @setLocationFirst.
  ///
  /// In en, this message translates to:
  /// **'Set your location first.'**
  String get setLocationFirst;

  /// No description provided for @nextAlarmToday.
  ///
  /// In en, this message translates to:
  /// **'Next alarm: Today {time}'**
  String nextAlarmToday(String time);

  /// No description provided for @nextAlarmTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Next alarm: Tomorrow {time}'**
  String nextAlarmTomorrow(String time);

  /// No description provided for @prayerAlarmNote.
  ///
  /// In en, this message translates to:
  /// **'Repeats every day. Azan plays once and the alarm ends by itself. You can also stop it anytime.'**
  String get prayerAlarmNote;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @setLocationForTimes.
  ///
  /// In en, this message translates to:
  /// **'Set location for prayer times'**
  String get setLocationForTimes;

  /// No description provided for @nextPrayer.
  ///
  /// In en, this message translates to:
  /// **'NEXT PRAYER'**
  String get nextPrayer;

  /// No description provided for @now.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get now;

  /// No description provided for @alarmDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Mission complete!'**
  String get alarmDoneTitle;

  /// No description provided for @alarmDoneXp.
  ///
  /// In en, this message translates to:
  /// **'+{xp} XP'**
  String alarmDoneXp(int xp);

  /// No description provided for @alarmDoneCoins.
  ///
  /// In en, this message translates to:
  /// **'{coins, plural, =1{+1 coin} other{+{coins} coins}}'**
  String alarmDoneCoins(int coins);

  /// No description provided for @alarmDoneGoodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning!'**
  String get alarmDoneGoodMorning;

  /// No description provided for @alarmDoneStreak.
  ///
  /// In en, this message translates to:
  /// **'{days} day streak'**
  String alarmDoneStreak(int days);

  /// No description provided for @alarmDoneLevelUp.
  ///
  /// In en, this message translates to:
  /// **'Level up! You are now level {level}'**
  String alarmDoneLevelUp(int level);

  /// No description provided for @alarmDoneContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get alarmDoneContinue;

  /// No description provided for @rewardsTitle.
  ///
  /// In en, this message translates to:
  /// **'Rewards'**
  String get rewardsTitle;

  /// No description provided for @rewardsDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get rewardsDashboard;

  /// No description provided for @rewardsAchievements.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get rewardsAchievements;

  /// No description provided for @rewardsRecentActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent activity'**
  String get rewardsRecentActivity;

  /// No description provided for @rewardsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet. Complete an alarm mission or check in a habit to earn XP.'**
  String get rewardsEmpty;

  /// No description provided for @rewardsLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String rewardsLevel(int level);

  /// No description provided for @rewardsTotalXp.
  ///
  /// In en, this message translates to:
  /// **'{xp} XP'**
  String rewardsTotalXp(String xp);

  /// No description provided for @rewardsXpToNext.
  ///
  /// In en, this message translates to:
  /// **'{xp} XP to level {level}'**
  String rewardsXpToNext(String xp, int level);

  /// No description provided for @rewardsStreak.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get rewardsStreak;

  /// No description provided for @rewardsBest.
  ///
  /// In en, this message translates to:
  /// **'Best'**
  String get rewardsBest;

  /// No description provided for @rewardsCoins.
  ///
  /// In en, this message translates to:
  /// **'Coins'**
  String get rewardsCoins;

  /// No description provided for @rewardsAllPrayers.
  ///
  /// In en, this message translates to:
  /// **'All 5 prayers'**
  String get rewardsAllPrayers;

  /// No description provided for @rewardsFajr.
  ///
  /// In en, this message translates to:
  /// **'Fajr'**
  String get rewardsFajr;

  /// No description provided for @rewardsDhuhr.
  ///
  /// In en, this message translates to:
  /// **'Dhuhr'**
  String get rewardsDhuhr;

  /// No description provided for @rewardsAsr.
  ///
  /// In en, this message translates to:
  /// **'Asr'**
  String get rewardsAsr;

  /// No description provided for @rewardsMaghrib.
  ///
  /// In en, this message translates to:
  /// **'Maghrib'**
  String get rewardsMaghrib;

  /// No description provided for @rewardsIsha.
  ///
  /// In en, this message translates to:
  /// **'Isha'**
  String get rewardsIsha;

  /// No description provided for @rewardsXpGain.
  ///
  /// In en, this message translates to:
  /// **'+{xp} XP'**
  String rewardsXpGain(int xp);

  /// No description provided for @premiumFeatDashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Advanced dashboard'**
  String get premiumFeatDashboardTitle;

  /// No description provided for @premiumFeatDashboardSub.
  ///
  /// In en, this message translates to:
  /// **'Insights, activity map, every section and Month view'**
  String get premiumFeatDashboardSub;

  /// No description provided for @premiumFeatCloudTitle.
  ///
  /// In en, this message translates to:
  /// **'Cloud backup'**
  String get premiumFeatCloudTitle;

  /// No description provided for @premiumFeatCloudSub.
  ///
  /// In en, this message translates to:
  /// **'Your progress is saved safely to your account'**
  String get premiumFeatCloudSub;

  /// No description provided for @premiumFeatMissionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Premium missions'**
  String get premiumFeatMissionsTitle;

  /// No description provided for @premiumFeatMissionsSub.
  ///
  /// In en, this message translates to:
  /// **'Gym, Item Hunt and Sky Photo alarm missions'**
  String get premiumFeatMissionsSub;

  /// No description provided for @premiumFeatWorkoutsTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick workouts'**
  String get premiumFeatWorkoutsTitle;

  /// No description provided for @premiumFeatWorkoutsSub.
  ///
  /// In en, this message translates to:
  /// **'Guided workouts with rep counting'**
  String get premiumFeatWorkoutsSub;

  /// No description provided for @premiumPlanMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get premiumPlanMonthly;

  /// No description provided for @premiumPlanYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get premiumPlanYearly;

  /// No description provided for @premiumPlanLifetime.
  ///
  /// In en, this message translates to:
  /// **'Lifetime'**
  String get premiumPlanLifetime;

  /// No description provided for @premiumMonthlySub.
  ///
  /// In en, this message translates to:
  /// **'7 days free, then {price}/month'**
  String premiumMonthlySub(String price);

  /// No description provided for @premiumYearlySub.
  ///
  /// In en, this message translates to:
  /// **'{perMonth} per month, billed yearly'**
  String premiumYearlySub(String perMonth);

  /// No description provided for @premiumLifetimeSub.
  ///
  /// In en, this message translates to:
  /// **'Pay once. Yours forever.'**
  String get premiumLifetimeSub;

  /// No description provided for @premiumBadgeFreeDays.
  ///
  /// In en, this message translates to:
  /// **'7 DAYS FREE'**
  String get premiumBadgeFreeDays;

  /// No description provided for @premiumBadgeBestValue.
  ///
  /// In en, this message translates to:
  /// **'BEST VALUE'**
  String get premiumBadgeBestValue;

  /// No description provided for @premiumBadgeSave.
  ///
  /// In en, this message translates to:
  /// **'SAVE {percent}%'**
  String premiumBadgeSave(int percent);

  /// No description provided for @premiumBadgePayOnce.
  ///
  /// In en, this message translates to:
  /// **'PAY ONCE'**
  String get premiumBadgePayOnce;

  /// No description provided for @premiumSuffixMonth.
  ///
  /// In en, this message translates to:
  /// **'/month'**
  String get premiumSuffixMonth;

  /// No description provided for @premiumSuffixYear.
  ///
  /// In en, this message translates to:
  /// **'/year'**
  String get premiumSuffixYear;

  /// No description provided for @premiumCtaTrial.
  ///
  /// In en, this message translates to:
  /// **'Start 7-day free trial'**
  String get premiumCtaTrial;

  /// No description provided for @premiumCtaLifetime.
  ///
  /// In en, this message translates to:
  /// **'Get lifetime access'**
  String get premiumCtaLifetime;

  /// No description provided for @premiumCtaContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get premiumCtaContinue;

  /// No description provided for @premiumLegalMonthly.
  ///
  /// In en, this message translates to:
  /// **'Free for 7 days, then {price}/month. Cancel anytime in your store account.'**
  String premiumLegalMonthly(String price);

  /// No description provided for @premiumLegalLifetime.
  ///
  /// In en, this message translates to:
  /// **'One-time payment. No subscription, no renewals.'**
  String get premiumLegalLifetime;

  /// No description provided for @premiumLegalRenew.
  ///
  /// In en, this message translates to:
  /// **'Renews automatically. Cancel anytime in your store account.'**
  String get premiumLegalRenew;

  /// No description provided for @premiumRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get premiumRestore;

  /// No description provided for @premiumActiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Premium is active'**
  String get premiumActiveTitle;

  /// No description provided for @premiumActiveBody.
  ///
  /// In en, this message translates to:
  /// **'{plan}. Thank you for supporting RiseQuest!'**
  String premiumActiveBody(String plan);

  /// No description provided for @premiumActiveMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly plan'**
  String get premiumActiveMonthly;

  /// No description provided for @premiumActiveYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly plan'**
  String get premiumActiveYearly;

  /// No description provided for @premiumActiveLifetime.
  ///
  /// In en, this message translates to:
  /// **'Lifetime access'**
  String get premiumActiveLifetime;

  /// No description provided for @premiumActiveDefault.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get premiumActiveDefault;

  /// No description provided for @premiumUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Plans could not be loaded. Check your internet and that the app is installed from Google Play / TestFlight.'**
  String get premiumUnavailable;

  /// No description provided for @premiumRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get premiumRetry;

  /// No description provided for @premiumMsgFailed.
  ///
  /// In en, this message translates to:
  /// **'Purchase failed.'**
  String get premiumMsgFailed;

  /// No description provided for @premiumMsgUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Premium unlocked. Thank you!'**
  String get premiumMsgUnlocked;

  /// No description provided for @premiumMsgStartFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not start the purchase.'**
  String get premiumMsgStartFailed;

  /// No description provided for @premiumMsgRestorePending.
  ///
  /// In en, this message translates to:
  /// **'If you have an active purchase it will unlock shortly.'**
  String get premiumMsgRestorePending;

  /// No description provided for @premiumMsgRestoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Restore failed.'**
  String get premiumMsgRestoreFailed;

  /// No description provided for @premiumUnlockButton.
  ///
  /// In en, this message translates to:
  /// **'Unlock with Premium'**
  String get premiumUnlockButton;

  /// No description provided for @catShakeTitle.
  ///
  /// In en, this message translates to:
  /// **'Shake to Wake'**
  String get catShakeTitle;

  /// No description provided for @catShakeSub.
  ///
  /// In en, this message translates to:
  /// **'Shake your phone'**
  String get catShakeSub;

  /// No description provided for @shakeInstruction.
  ///
  /// In en, this message translates to:
  /// **'Swing your phone left and right'**
  String get shakeInstruction;

  /// No description provided for @shakeHold.
  ///
  /// In en, this message translates to:
  /// **'Hold it firmly in your hand'**
  String get shakeHold;

  /// No description provided for @shakeSwings.
  ///
  /// In en, this message translates to:
  /// **'{count} swings'**
  String shakeSwings(int count);

  /// No description provided for @shakeNoSensor.
  ///
  /// In en, this message translates to:
  /// **'Motion sensor is not responding.'**
  String get shakeNoSensor;

  /// No description provided for @sectionFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get sectionFree;

  /// No description provided for @sectionPremium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get sectionPremium;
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
