// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'DOSE';

  @override
  String get errNicknameTaken =>
      'This nickname is already taken. Go back and choose another one.';

  @override
  String get sessionExpired => 'Your session has expired. Please log in again.';

  @override
  String get stepTwoOfTwo => 'Step 2 of 2';

  @override
  String get waitingTitle => 'Almost there';

  @override
  String get waitingBadge => 'Waiting';

  @override
  String get linkSentEmail => 'Link sent by email';

  @override
  String get checkAgain => 'Check again';

  @override
  String get resendGuardianLink => 'Resend link to guardian';

  @override
  String get resendGuardianSuccess =>
      'Your request for a new link was accepted. Ask your guardian to check their inbox and spam folder shortly.';

  @override
  String get resendGuardianWait =>
      'Wait two minutes before requesting another link.';

  @override
  String get resendGuardianUnavailable =>
      'This account is no longer waiting for guardian confirmation. Check its status.';

  @override
  String get stillWaiting => 'Still waiting for your guardian.';

  @override
  String get scoreEyebrow => 'Your cavity risk score';

  @override
  String get bandVeryLow => 'Very low';

  @override
  String get bandLow => 'Low';

  @override
  String get bandModerate => 'Moderate';

  @override
  String get bandHigh => 'High';

  @override
  String get bandVeryHigh => 'Very high';

  @override
  String get biggestPieces => 'The biggest pieces of your score';

  @override
  String get entryBrushing => 'Brushing';

  @override
  String get entrySugar => 'Sweets';

  @override
  String get entryFlossing => 'Flossing';

  @override
  String get entryVisit => 'Check-up';

  @override
  String get entryFamily => 'Family';

  @override
  String get entryStreak => 'Streak';

  @override
  String get entryLastHabit => 'Last brush';

  @override
  String get entryAge => 'Age';

  @override
  String tipBrushing(int points) {
    return 'Brush twice a day and your score can drop by up to $points points.';
  }

  @override
  String tipSugar(int points) {
    return 'Cut back on sweets and your score can drop by up to $points points.';
  }

  @override
  String tipFlossing(int points) {
    return 'Floss every day and your score can drop by up to $points points.';
  }

  @override
  String tipVisit(int points) {
    return 'Book a dentist visit and your score can drop by up to $points points.';
  }

  @override
  String tipStreak(int points) {
    return 'Keep your brushing streak going and your score can drop by up to $points points.';
  }

  @override
  String tipLastHabit(int points) {
    return 'Brush every night and your score can drop by up to $points points.';
  }

  @override
  String get tipNone => 'Great work! Keep your habits going.';

  @override
  String get scoreDisclaimer =>
      'A habit score, not a diagnosis. It updates every 30 days.';

  @override
  String get seeTonightsDose => 'See tonight\'s dose';

  @override
  String gaugeSemantics(int score, String band) {
    return 'Score $score out of 100, $band';
  }

  @override
  String get loginTitle => 'Welcome back';

  @override
  String get loginSubtitle => 'Log in with your nickname and password.';

  @override
  String get loginButton => 'Log in';

  @override
  String get loginErrorInvalid => 'Wrong nickname or password.';

  @override
  String get loginErrorLocked => 'Too many attempts. Try again in 15 minutes.';

  @override
  String get loginErrorNetwork =>
      'Can\'t reach the server. Check your connection and try again.';

  @override
  String get loginErrorGeneric => 'Something went wrong. Please try again.';

  @override
  String get waitingGuardian =>
      'We\'re waiting for your parent or guardian to confirm.';

  @override
  String get quizEyebrow => 'Building your shield';

  @override
  String quizProgress(int current, int total) {
    return '$current of $total';
  }

  @override
  String get quizNoJudgment =>
      'No judgment. Honest answers build the right shield.';

  @override
  String get quizNext => 'Next question';

  @override
  String get quizFinish => 'See my score';

  @override
  String get qBrushing => 'How often do you brush your teeth?';

  @override
  String get brushTwice => 'Twice a day';

  @override
  String get brushOnce => 'Once a day';

  @override
  String get brushFew => 'A few times a week';

  @override
  String get brushRemember => 'Honestly, when I remember';

  @override
  String get qSweets => 'How many sweet things do you have on a normal day?';

  @override
  String get sweetsNone => 'None';

  @override
  String get sweetsOne => '1';

  @override
  String get sweetsTwo => '2';

  @override
  String get sweetsThree => '3';

  @override
  String get sweetsFourPlus => '4 or more';

  @override
  String get qFlossing => 'How often do you floss?';

  @override
  String get flossDaily => 'Every day';

  @override
  String get flossSometimes => 'Sometimes';

  @override
  String get flossNever => 'Never';

  @override
  String get qCheckup => 'When did you last see a dentist?';

  @override
  String get visitUnder6 => 'Less than 6 months ago';

  @override
  String get visit6to12 => '6 to 12 months ago';

  @override
  String get visitOver12 => 'More than a year ago';

  @override
  String get visitNever => 'Never';

  @override
  String get qFamily => 'Do cavities run in your family?';

  @override
  String get familyNo => 'No';

  @override
  String get familyYes => 'Yes';

  @override
  String get familyUnknown => 'I don\'t know';

  @override
  String get qStreak =>
      'How many days in a row have you kept up your brushing?';

  @override
  String get streak7 => '7 days or more';

  @override
  String get streak1to6 => '1 to 6 days';

  @override
  String get streakNone => 'None right now';

  @override
  String get qLastBrush => 'When did you last brush your teeth?';

  @override
  String get lastToday => 'Today';

  @override
  String get lastYesterday => 'Yesterday';

  @override
  String get last2to6 => '2 to 6 days ago';

  @override
  String get last7plus => '7 days ago or more';

  @override
  String get qBedtime => 'When do you usually go to bed?';

  @override
  String get bedtimeHint => 'Your reminders are timed around it.';

  @override
  String get bedtimeChange => 'Change the time';

  @override
  String get stepOneOfTwo => 'Step 1 of 2';

  @override
  String get consentHeading => 'Before we start';

  @override
  String get consentSubheading =>
      'Under 18? A parent or guardian confirms too.';

  @override
  String get whatDoseKeeps => 'What DOSE keeps';

  @override
  String get keepsItemLogs =>
      'Quiz answers, brushing, self-reported mood and sweets.';

  @override
  String get keepsItemNickname => 'A nickname for squads, never your real name';

  @override
  String get whatDoseNeverDoes => 'What DOSE never does';

  @override
  String get neverItemAds => 'No ads. Your score stays private.';

  @override
  String get agreeToUse => 'I agree to use DOSE';

  @override
  String get guardianLabel => 'Guardian';

  @override
  String get guardianLinkHint =>
      'The confirmation link is sent to your guardian by email only.';

  @override
  String get helpResearch => 'Help the research';

  @override
  String get helpResearchHint => 'Optional · Disabled for now.';

  @override
  String get languageLabel => 'Language';

  @override
  String get startMyDose => 'Start my dose';

  @override
  String get welcomeTagline =>
      'Your teeth have a future. Two minutes a day keeps it bright.';

  @override
  String get plaqzorLine => 'PLAQZOR grows while you sleep. Not for long.';

  @override
  String get alreadyHaveAccount => 'I already have an account';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get ageNotice => 'For ages 10 to 19 · Made in Morocco';

  @override
  String get continueButton => 'Continue';

  @override
  String get fieldRequired => 'Required';

  @override
  String get accountTitle => 'Your profile';

  @override
  String get accountIntro =>
      'Tell us a little about you. We don\'t need your real name.';

  @override
  String get birthMonthLabel => 'Birth month';

  @override
  String get birthYearLabel => 'Birth year';

  @override
  String get ageNotEligible =>
      'DOSE is for ages 10 to 19, so we can\'t create an account for your age.';

  @override
  String get pseudonymLabel => 'Nickname';

  @override
  String get pseudonymHelper => 'Not your real name. 3 to 50 characters.';

  @override
  String get pseudonymError => 'Use between 3 and 50 characters.';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHelper => 'At least 8 characters.';

  @override
  String get passwordError => 'The password needs at least 8 characters.';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get contactSectionTitle => 'How can we reach you?';

  @override
  String get contactEmail => 'Email';

  @override
  String get contactPhone => 'Phone';

  @override
  String get emailLabel => 'Email address';

  @override
  String get phoneLabel => 'Phone number';

  @override
  String get emailError => 'Enter a valid email address.';

  @override
  String get phoneError =>
      'Enter a valid phone number, for example +212600000000.';

  @override
  String get consentTitle => 'Consent';

  @override
  String get consentIntro =>
      'Before we start, we need your agreement. You can withdraw it at any time in the settings.';

  @override
  String get guardianSectionTitle => 'Your parent or guardian';

  @override
  String get guardianExplanation =>
      'You are under 18, so we will send a confirmation link to a parent or guardian. You can start once they agree.';

  @override
  String get consentRequiredBadge => 'Required';

  @override
  String get consentOptionalBadge => 'Optional';

  @override
  String get consentAppUseTitle => 'Use of DOSE';

  @override
  String get consentAppUseBody =>
      'I agree to use DOSE and to the collection of my brushing habits and answers, as explained in the privacy notice.';

  @override
  String get consentDentistTitle => 'Share with a dentist';

  @override
  String get consentDentistBody =>
      'A dentist can see my score and my habits. I can stop sharing at any time.';

  @override
  String get consentResearchTitle => 'Research';

  @override
  String get consentResearchBody =>
      'My data may be used, without my name, in a research study. Saying no changes nothing about how I use DOSE.';

  @override
  String get consentAppUseHint => 'Accept the use of DOSE to continue.';

  @override
  String get registrationPlaceholder =>
      'The registration will be sent here in the next step.';

  @override
  String get consentNoDiagnosis =>
      'This score describes your habits, not the state of your teeth. Only a dentist can examine your teeth.';

  @override
  String get neverItemNoChat => 'No chat or public profiles.';

  @override
  String get neverItemNoLocation => 'No location tracking.';

  @override
  String get neverItemNoSale => 'Your data is never sold.';

  @override
  String get backToLogin => 'Back to login';

  @override
  String get guardianRefusedBody =>
      'Your account remains inactive. Talk to your parent or guardian if you want to request a new confirmation.';

  @override
  String get guardianRefusedTitle => 'Your guardian declined';
}
