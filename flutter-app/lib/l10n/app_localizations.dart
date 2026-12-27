import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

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
    Locale('fr'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'DOSE'**
  String get appName;

  /// No description provided for @errNicknameTaken.
  ///
  /// In en, this message translates to:
  /// **'This nickname is already taken. Go back and choose another one.'**
  String get errNicknameTaken;

  /// No description provided for @sessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please log in again.'**
  String get sessionExpired;

  /// No description provided for @stepTwoOfTwo.
  ///
  /// In en, this message translates to:
  /// **'Step 2 of 2'**
  String get stepTwoOfTwo;

  /// No description provided for @waitingTitle.
  ///
  /// In en, this message translates to:
  /// **'Almost there'**
  String get waitingTitle;

  /// No description provided for @waitingBadge.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get waitingBadge;

  /// No description provided for @linkSentEmail.
  ///
  /// In en, this message translates to:
  /// **'Link sent by email'**
  String get linkSentEmail;

  /// No description provided for @checkAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get checkAgain;

  /// No description provided for @resendGuardianLink.
  ///
  /// In en, this message translates to:
  /// **'Resend link to guardian'**
  String get resendGuardianLink;

  /// No description provided for @resendGuardianSuccess.
  ///
  /// In en, this message translates to:
  /// **'Your request for a new link was accepted. Ask your guardian to check their inbox and spam folder shortly.'**
  String get resendGuardianSuccess;

  /// No description provided for @resendGuardianWait.
  ///
  /// In en, this message translates to:
  /// **'Wait two minutes before requesting another link.'**
  String get resendGuardianWait;

  /// No description provided for @resendGuardianUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This account is no longer waiting for guardian confirmation. Check its status.'**
  String get resendGuardianUnavailable;

  /// No description provided for @stillWaiting.
  ///
  /// In en, this message translates to:
  /// **'Still waiting for your guardian.'**
  String get stillWaiting;

  /// No description provided for @scoreEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Your cavity risk score'**
  String get scoreEyebrow;

  /// No description provided for @bandVeryLow.
  ///
  /// In en, this message translates to:
  /// **'Very low'**
  String get bandVeryLow;

  /// No description provided for @bandLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get bandLow;

  /// No description provided for @bandModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get bandModerate;

  /// No description provided for @bandHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get bandHigh;

  /// No description provided for @bandVeryHigh.
  ///
  /// In en, this message translates to:
  /// **'Very high'**
  String get bandVeryHigh;

  /// No description provided for @biggestPieces.
  ///
  /// In en, this message translates to:
  /// **'The biggest pieces of your score'**
  String get biggestPieces;

  /// No description provided for @entryBrushing.
  ///
  /// In en, this message translates to:
  /// **'Brushing'**
  String get entryBrushing;

  /// No description provided for @entrySugar.
  ///
  /// In en, this message translates to:
  /// **'Sweets'**
  String get entrySugar;

  /// No description provided for @entryFlossing.
  ///
  /// In en, this message translates to:
  /// **'Flossing'**
  String get entryFlossing;

  /// No description provided for @entryVisit.
  ///
  /// In en, this message translates to:
  /// **'Check-up'**
  String get entryVisit;

  /// No description provided for @entryFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get entryFamily;

  /// No description provided for @entryStreak.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get entryStreak;

  /// No description provided for @entryLastHabit.
  ///
  /// In en, this message translates to:
  /// **'Last brush'**
  String get entryLastHabit;

  /// No description provided for @entryAge.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get entryAge;

  /// No description provided for @tipBrushing.
  ///
  /// In en, this message translates to:
  /// **'Brush twice a day and your score can drop by up to {points} points.'**
  String tipBrushing(int points);

  /// No description provided for @tipSugar.
  ///
  /// In en, this message translates to:
  /// **'Cut back on sweets and your score can drop by up to {points} points.'**
  String tipSugar(int points);

  /// No description provided for @tipFlossing.
  ///
  /// In en, this message translates to:
  /// **'Floss every day and your score can drop by up to {points} points.'**
  String tipFlossing(int points);

  /// No description provided for @tipVisit.
  ///
  /// In en, this message translates to:
  /// **'Book a dentist visit and your score can drop by up to {points} points.'**
  String tipVisit(int points);

  /// No description provided for @tipStreak.
  ///
  /// In en, this message translates to:
  /// **'Keep your brushing streak going and your score can drop by up to {points} points.'**
  String tipStreak(int points);

  /// No description provided for @tipLastHabit.
  ///
  /// In en, this message translates to:
  /// **'Brush every night and your score can drop by up to {points} points.'**
  String tipLastHabit(int points);

  /// No description provided for @tipNone.
  ///
  /// In en, this message translates to:
  /// **'Great work! Keep your habits going.'**
  String get tipNone;

  /// No description provided for @scoreDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'A habit score, not a diagnosis. It updates every 30 days.'**
  String get scoreDisclaimer;

  /// No description provided for @seeTonightsDose.
  ///
  /// In en, this message translates to:
  /// **'See tonight\'s dose'**
  String get seeTonightsDose;

  /// No description provided for @gaugeSemantics.
  ///
  /// In en, this message translates to:
  /// **'Score {score} out of 100, {band}'**
  String gaugeSemantics(int score, String band);

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Log in with your nickname and password.'**
  String get loginSubtitle;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get loginButton;

  /// No description provided for @loginErrorInvalid.
  ///
  /// In en, this message translates to:
  /// **'Wrong nickname or password.'**
  String get loginErrorInvalid;

  /// No description provided for @loginErrorLocked.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in 15 minutes.'**
  String get loginErrorLocked;

  /// No description provided for @loginErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the server. Check your connection and try again.'**
  String get loginErrorNetwork;

  /// No description provided for @loginErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get loginErrorGeneric;

  /// No description provided for @waitingGuardian.
  ///
  /// In en, this message translates to:
  /// **'We\'re waiting for your parent or guardian to confirm.'**
  String get waitingGuardian;

  /// No description provided for @quizEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Building your shield'**
  String get quizEyebrow;

  /// No description provided for @quizProgress.
  ///
  /// In en, this message translates to:
  /// **'{current} of {total}'**
  String quizProgress(int current, int total);

  /// No description provided for @quizNoJudgment.
  ///
  /// In en, this message translates to:
  /// **'No judgment. Honest answers build the right shield.'**
  String get quizNoJudgment;

  /// No description provided for @quizNext.
  ///
  /// In en, this message translates to:
  /// **'Next question'**
  String get quizNext;

  /// No description provided for @quizFinish.
  ///
  /// In en, this message translates to:
  /// **'See my score'**
  String get quizFinish;

  /// No description provided for @qBrushing.
  ///
  /// In en, this message translates to:
  /// **'How often do you brush your teeth?'**
  String get qBrushing;

  /// No description provided for @brushTwice.
  ///
  /// In en, this message translates to:
  /// **'Twice a day'**
  String get brushTwice;

  /// No description provided for @brushOnce.
  ///
  /// In en, this message translates to:
  /// **'Once a day'**
  String get brushOnce;

  /// No description provided for @brushFew.
  ///
  /// In en, this message translates to:
  /// **'A few times a week'**
  String get brushFew;

  /// No description provided for @brushRemember.
  ///
  /// In en, this message translates to:
  /// **'Honestly, when I remember'**
  String get brushRemember;

  /// No description provided for @qSweets.
  ///
  /// In en, this message translates to:
  /// **'How many sweet things do you have on a normal day?'**
  String get qSweets;

  /// No description provided for @sweetsNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get sweetsNone;

  /// No description provided for @sweetsOne.
  ///
  /// In en, this message translates to:
  /// **'1'**
  String get sweetsOne;

  /// No description provided for @sweetsTwo.
  ///
  /// In en, this message translates to:
  /// **'2'**
  String get sweetsTwo;

  /// No description provided for @sweetsThree.
  ///
  /// In en, this message translates to:
  /// **'3'**
  String get sweetsThree;

  /// No description provided for @sweetsFourPlus.
  ///
  /// In en, this message translates to:
  /// **'4 or more'**
  String get sweetsFourPlus;

  /// No description provided for @qFlossing.
  ///
  /// In en, this message translates to:
  /// **'How often do you floss?'**
  String get qFlossing;

  /// No description provided for @flossDaily.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get flossDaily;

  /// No description provided for @flossSometimes.
  ///
  /// In en, this message translates to:
  /// **'Sometimes'**
  String get flossSometimes;

  /// No description provided for @flossNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get flossNever;

  /// No description provided for @qCheckup.
  ///
  /// In en, this message translates to:
  /// **'When did you last see a dentist?'**
  String get qCheckup;

  /// No description provided for @visitUnder6.
  ///
  /// In en, this message translates to:
  /// **'Less than 6 months ago'**
  String get visitUnder6;

  /// No description provided for @visit6to12.
  ///
  /// In en, this message translates to:
  /// **'6 to 12 months ago'**
  String get visit6to12;

  /// No description provided for @visitOver12.
  ///
  /// In en, this message translates to:
  /// **'More than a year ago'**
  String get visitOver12;

  /// No description provided for @visitNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get visitNever;

  /// No description provided for @qFamily.
  ///
  /// In en, this message translates to:
  /// **'Do cavities run in your family?'**
  String get qFamily;

  /// No description provided for @familyNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get familyNo;

  /// No description provided for @familyYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get familyYes;

  /// No description provided for @familyUnknown.
  ///
  /// In en, this message translates to:
  /// **'I don\'t know'**
  String get familyUnknown;

  /// No description provided for @qStreak.
  ///
  /// In en, this message translates to:
  /// **'How many days in a row have you kept up your brushing?'**
  String get qStreak;

  /// No description provided for @streak7.
  ///
  /// In en, this message translates to:
  /// **'7 days or more'**
  String get streak7;

  /// No description provided for @streak1to6.
  ///
  /// In en, this message translates to:
  /// **'1 to 6 days'**
  String get streak1to6;

  /// No description provided for @streakNone.
  ///
  /// In en, this message translates to:
  /// **'None right now'**
  String get streakNone;

  /// No description provided for @qLastBrush.
  ///
  /// In en, this message translates to:
  /// **'When did you last brush your teeth?'**
  String get qLastBrush;

  /// No description provided for @lastToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get lastToday;

  /// No description provided for @lastYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get lastYesterday;

  /// No description provided for @last2to6.
  ///
  /// In en, this message translates to:
  /// **'2 to 6 days ago'**
  String get last2to6;

  /// No description provided for @last7plus.
  ///
  /// In en, this message translates to:
  /// **'7 days ago or more'**
  String get last7plus;

  /// No description provided for @qBedtime.
  ///
  /// In en, this message translates to:
  /// **'When do you usually go to bed?'**
  String get qBedtime;

  /// No description provided for @bedtimeHint.
  ///
  /// In en, this message translates to:
  /// **'Your reminders are timed around it.'**
  String get bedtimeHint;

  /// No description provided for @bedtimeChange.
  ///
  /// In en, this message translates to:
  /// **'Change the time'**
  String get bedtimeChange;

  /// No description provided for @stepOneOfTwo.
  ///
  /// In en, this message translates to:
  /// **'Step 1 of 2'**
  String get stepOneOfTwo;

  /// No description provided for @consentHeading.
  ///
  /// In en, this message translates to:
  /// **'Before we start'**
  String get consentHeading;

  /// No description provided for @consentSubheading.
  ///
  /// In en, this message translates to:
  /// **'Under 18? A parent or guardian confirms too.'**
  String get consentSubheading;

  /// No description provided for @whatDoseKeeps.
  ///
  /// In en, this message translates to:
  /// **'What DOSE keeps'**
  String get whatDoseKeeps;

  /// No description provided for @keepsItemLogs.
  ///
  /// In en, this message translates to:
  /// **'Quiz answers, brushing, self-reported mood and sweets.'**
  String get keepsItemLogs;

  /// No description provided for @keepsItemNickname.
  ///
  /// In en, this message translates to:
  /// **'A nickname for squads, never your real name'**
  String get keepsItemNickname;

  /// No description provided for @whatDoseNeverDoes.
  ///
  /// In en, this message translates to:
  /// **'What DOSE never does'**
  String get whatDoseNeverDoes;

  /// No description provided for @neverItemAds.
  ///
  /// In en, this message translates to:
  /// **'No ads. Your score stays private.'**
  String get neverItemAds;

  /// No description provided for @agreeToUse.
  ///
  /// In en, this message translates to:
  /// **'I agree to use DOSE'**
  String get agreeToUse;

  /// No description provided for @guardianLabel.
  ///
  /// In en, this message translates to:
  /// **'Guardian'**
  String get guardianLabel;

  /// No description provided for @guardianLinkHint.
  ///
  /// In en, this message translates to:
  /// **'The confirmation link is sent to your guardian by email only.'**
  String get guardianLinkHint;

  /// No description provided for @helpResearch.
  ///
  /// In en, this message translates to:
  /// **'Help the research'**
  String get helpResearch;

  /// No description provided for @helpResearchHint.
  ///
  /// In en, this message translates to:
  /// **'Optional · Disabled for now.'**
  String get helpResearchHint;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @startMyDose.
  ///
  /// In en, this message translates to:
  /// **'Start my dose'**
  String get startMyDose;

  /// No description provided for @welcomeTagline.
  ///
  /// In en, this message translates to:
  /// **'Your teeth have a future. Two minutes a day keeps it bright.'**
  String get welcomeTagline;

  /// No description provided for @plaqzorLine.
  ///
  /// In en, this message translates to:
  /// **'PLAQZOR grows while you sleep. Not for long.'**
  String get plaqzorLine;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get alreadyHaveAccount;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @ageNotice.
  ///
  /// In en, this message translates to:
  /// **'For ages 10 to 19 · Made in Morocco'**
  String get ageNotice;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get fieldRequired;

  /// No description provided for @accountTitle.
  ///
  /// In en, this message translates to:
  /// **'Your profile'**
  String get accountTitle;

  /// No description provided for @accountIntro.
  ///
  /// In en, this message translates to:
  /// **'Tell us a little about you. We don\'t need your real name.'**
  String get accountIntro;

  /// No description provided for @birthMonthLabel.
  ///
  /// In en, this message translates to:
  /// **'Birth month'**
  String get birthMonthLabel;

  /// No description provided for @birthYearLabel.
  ///
  /// In en, this message translates to:
  /// **'Birth year'**
  String get birthYearLabel;

  /// No description provided for @ageNotEligible.
  ///
  /// In en, this message translates to:
  /// **'DOSE is for ages 10 to 19, so we can\'t create an account for your age.'**
  String get ageNotEligible;

  /// No description provided for @pseudonymLabel.
  ///
  /// In en, this message translates to:
  /// **'Nickname'**
  String get pseudonymLabel;

  /// No description provided for @pseudonymHelper.
  ///
  /// In en, this message translates to:
  /// **'Not your real name. 3 to 50 characters.'**
  String get pseudonymHelper;

  /// No description provided for @pseudonymError.
  ///
  /// In en, this message translates to:
  /// **'Use between 3 and 50 characters.'**
  String get pseudonymError;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @passwordHelper.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters.'**
  String get passwordHelper;

  /// No description provided for @passwordError.
  ///
  /// In en, this message translates to:
  /// **'The password needs at least 8 characters.'**
  String get passwordError;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @contactSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'How can we reach you?'**
  String get contactSectionTitle;

  /// No description provided for @contactEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get contactEmail;

  /// No description provided for @contactPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get contactPhone;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailLabel;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneLabel;

  /// No description provided for @emailError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get emailError;

  /// No description provided for @phoneError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number, for example +212600000000.'**
  String get phoneError;

  /// No description provided for @consentTitle.
  ///
  /// In en, this message translates to:
  /// **'Consent'**
  String get consentTitle;

  /// No description provided for @consentIntro.
  ///
  /// In en, this message translates to:
  /// **'Before we start, we need your agreement. You can withdraw it at any time in the settings.'**
  String get consentIntro;

  /// No description provided for @guardianSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Your parent or guardian'**
  String get guardianSectionTitle;

  /// No description provided for @guardianExplanation.
  ///
  /// In en, this message translates to:
  /// **'You are under 18, so we will send a confirmation link to a parent or guardian. You can start once they agree.'**
  String get guardianExplanation;

  /// No description provided for @consentRequiredBadge.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get consentRequiredBadge;

  /// No description provided for @consentOptionalBadge.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get consentOptionalBadge;

  /// No description provided for @consentAppUseTitle.
  ///
  /// In en, this message translates to:
  /// **'Use of DOSE'**
  String get consentAppUseTitle;

  /// No description provided for @consentAppUseBody.
  ///
  /// In en, this message translates to:
  /// **'I agree to use DOSE and to the collection of my brushing habits and answers, as explained in the privacy notice.'**
  String get consentAppUseBody;

  /// No description provided for @consentDentistTitle.
  ///
  /// In en, this message translates to:
  /// **'Share with a dentist'**
  String get consentDentistTitle;

  /// No description provided for @consentDentistBody.
  ///
  /// In en, this message translates to:
  /// **'A dentist can see my score and my habits. I can stop sharing at any time.'**
  String get consentDentistBody;

  /// No description provided for @consentResearchTitle.
  ///
  /// In en, this message translates to:
  /// **'Research'**
  String get consentResearchTitle;

  /// No description provided for @consentResearchBody.
  ///
  /// In en, this message translates to:
  /// **'My data may be used, without my name, in a research study. Saying no changes nothing about how I use DOSE.'**
  String get consentResearchBody;

  /// No description provided for @consentAppUseHint.
  ///
  /// In en, this message translates to:
  /// **'Accept the use of DOSE to continue.'**
  String get consentAppUseHint;

  /// No description provided for @registrationPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'The registration will be sent here in the next step.'**
  String get registrationPlaceholder;

  /// No description provided for @consentNoDiagnosis.
  ///
  /// In en, this message translates to:
  /// **'This score describes your habits, not the state of your teeth. Only a dentist can examine your teeth.'**
  String get consentNoDiagnosis;

  /// No description provided for @neverItemNoChat.
  ///
  /// In en, this message translates to:
  /// **'No chat or public profiles.'**
  String get neverItemNoChat;

  /// No description provided for @neverItemNoLocation.
  ///
  /// In en, this message translates to:
  /// **'No location tracking.'**
  String get neverItemNoLocation;

  /// No description provided for @neverItemNoSale.
  ///
  /// In en, this message translates to:
  /// **'Your data is never sold.'**
  String get neverItemNoSale;

  /// No description provided for @backToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to login'**
  String get backToLogin;

  /// No description provided for @guardianRefusedBody.
  ///
  /// In en, this message translates to:
  /// **'Your account remains inactive. Talk to your parent or guardian if you want to request a new confirmation.'**
  String get guardianRefusedBody;

  /// No description provided for @guardianRefusedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your guardian declined'**
  String get guardianRefusedTitle;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
