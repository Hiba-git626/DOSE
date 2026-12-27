// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'DOSE';

  @override
  String get errNicknameTaken =>
      'Ce pseudo est déjà pris. Reviens en arrière et choisis-en un autre.';

  @override
  String get sessionExpired => 'Ta session a expiré. Connecte-toi de nouveau.';

  @override
  String get stepTwoOfTwo => 'Étape 2 sur 2';

  @override
  String get waitingTitle => 'Presque fini';

  @override
  String get waitingBadge => 'En attente';

  @override
  String get linkSentEmail => 'Lien envoyé par e-mail';

  @override
  String get checkAgain => 'Vérifier à nouveau';

  @override
  String get resendGuardianLink => 'Renvoyer le lien au tuteur';

  @override
  String get resendGuardianSuccess =>
      'La demande d’un nouveau lien est prise en compte. Vérifie bientôt la boîte du tuteur et ses courriers indésirables.';

  @override
  String get resendGuardianWait =>
      'Attends deux minutes avant de demander un autre lien.';

  @override
  String get resendGuardianUnavailable =>
      'Le compte n’attend plus la confirmation du tuteur. Vérifie son statut.';

  @override
  String get stillWaiting => 'Nous attendons toujours ton tuteur.';

  @override
  String get scoreEyebrow => 'Ton score de risque de caries';

  @override
  String get bandVeryLow => 'Très faible';

  @override
  String get bandLow => 'Faible';

  @override
  String get bandModerate => 'Modéré';

  @override
  String get bandHigh => 'Élevé';

  @override
  String get bandVeryHigh => 'Très élevé';

  @override
  String get biggestPieces => 'Les plus gros morceaux de ton score';

  @override
  String get entryBrushing => 'Brossage';

  @override
  String get entrySugar => 'Sucreries';

  @override
  String get entryFlossing => 'Fil dentaire';

  @override
  String get entryVisit => 'Visite dentiste';

  @override
  String get entryFamily => 'Famille';

  @override
  String get entryStreak => 'Série';

  @override
  String get entryLastHabit => 'Dernier brossage';

  @override
  String get entryAge => 'Âge';

  @override
  String tipBrushing(int points) {
    return 'Brosse-toi les dents deux fois par jour et ton score peut baisser jusqu\'à $points points.';
  }

  @override
  String tipSugar(int points) {
    return 'Réduis les sucreries et ton score peut baisser jusqu\'à $points points.';
  }

  @override
  String tipFlossing(int points) {
    return 'Passe le fil dentaire tous les jours et ton score peut baisser jusqu\'à $points points.';
  }

  @override
  String tipVisit(int points) {
    return 'Prends rendez-vous chez le dentiste et ton score peut baisser jusqu\'à $points points.';
  }

  @override
  String tipStreak(int points) {
    return 'Garde ta série de brossages et ton score peut baisser jusqu\'à $points points.';
  }

  @override
  String tipLastHabit(int points) {
    return 'Brosse-toi les dents chaque soir et ton score peut baisser jusqu\'à $points points.';
  }

  @override
  String get tipNone => 'Bravo ! Continue comme ça.';

  @override
  String get scoreDisclaimer =>
      'Un score d\'habitudes, pas un diagnostic. Il se met à jour tous les 30 jours.';

  @override
  String get seeTonightsDose => 'Voir la dose de ce soir';

  @override
  String gaugeSemantics(int score, String band) {
    return 'Score $score sur 100, $band';
  }

  @override
  String get loginTitle => 'Content de te revoir';

  @override
  String get loginSubtitle =>
      'Connecte-toi avec ton pseudo et ton mot de passe.';

  @override
  String get loginButton => 'Se connecter';

  @override
  String get loginErrorInvalid => 'Pseudo ou mot de passe incorrect.';

  @override
  String get loginErrorLocked =>
      'Trop de tentatives. Réessaie dans 15 minutes.';

  @override
  String get loginErrorNetwork =>
      'Impossible de joindre le serveur. Vérifie ta connexion et réessaie.';

  @override
  String get loginErrorGeneric => 'Une erreur est survenue. Réessaie.';

  @override
  String get waitingGuardian =>
      'Nous attendons la confirmation de ton parent ou tuteur.';

  @override
  String get quizEyebrow => 'Construis ton bouclier';

  @override
  String quizProgress(int current, int total) {
    return '$current sur $total';
  }

  @override
  String get quizNoJudgment =>
      'Aucun jugement. Des réponses honnêtes construisent le bon bouclier.';

  @override
  String get quizNext => 'Question suivante';

  @override
  String get quizFinish => 'Voir mon score';

  @override
  String get qBrushing => 'À quelle fréquence te brosses-tu les dents ?';

  @override
  String get brushTwice => 'Deux fois par jour';

  @override
  String get brushOnce => 'Une fois par jour';

  @override
  String get brushFew => 'Quelques fois par semaine';

  @override
  String get brushRemember => 'Honnêtement, quand j\'y pense';

  @override
  String get qSweets => 'Combien de sucreries manges-tu un jour normal ?';

  @override
  String get sweetsNone => 'Aucune';

  @override
  String get sweetsOne => '1';

  @override
  String get sweetsTwo => '2';

  @override
  String get sweetsThree => '3';

  @override
  String get sweetsFourPlus => '4 ou plus';

  @override
  String get qFlossing => 'À quelle fréquence utilises-tu du fil dentaire ?';

  @override
  String get flossDaily => 'Tous les jours';

  @override
  String get flossSometimes => 'Parfois';

  @override
  String get flossNever => 'Jamais';

  @override
  String get qCheckup => 'Quand as-tu vu un dentiste pour la dernière fois ?';

  @override
  String get visitUnder6 => 'Il y a moins de 6 mois';

  @override
  String get visit6to12 => 'Il y a 6 à 12 mois';

  @override
  String get visitOver12 => 'Il y a plus d\'un an';

  @override
  String get visitNever => 'Jamais';

  @override
  String get qFamily => 'Les caries sont-elles fréquentes dans ta famille ?';

  @override
  String get familyNo => 'Non';

  @override
  String get familyYes => 'Oui';

  @override
  String get familyUnknown => 'Je ne sais pas';

  @override
  String get qStreak =>
      'Depuis combien de jours de suite tiens-tu ta routine de brossage ?';

  @override
  String get streak7 => '7 jours ou plus';

  @override
  String get streak1to6 => '1 à 6 jours';

  @override
  String get streakNone => 'Aucun pour l\'instant';

  @override
  String get qLastBrush => 'À quand remonte ton dernier brossage ?';

  @override
  String get lastToday => 'Aujourd\'hui';

  @override
  String get lastYesterday => 'Hier';

  @override
  String get last2to6 => 'Il y a 2 à 6 jours';

  @override
  String get last7plus => 'Il y a 7 jours ou plus';

  @override
  String get qBedtime => 'À quelle heure te couches-tu en général ?';

  @override
  String get bedtimeHint =>
      'Tes rappels sont programmés autour de cette heure.';

  @override
  String get bedtimeChange => 'Changer l\'heure';

  @override
  String get stepOneOfTwo => 'Étape 1 sur 2';

  @override
  String get consentHeading => 'Avant de commencer';

  @override
  String get consentSubheading =>
      'Moins de 18 ans ? Un parent ou un tuteur confirme aussi.';

  @override
  String get whatDoseKeeps => 'Ce que DOSE garde';

  @override
  String get keepsItemLogs =>
      'Réponses au quiz, brossages, humeur et sucreries déclarés.';

  @override
  String get keepsItemNickname =>
      'Un pseudo pour les équipes, jamais ton vrai nom';

  @override
  String get whatDoseNeverDoes => 'Ce que DOSE ne fait jamais';

  @override
  String get neverItemAds => 'Aucune pub. Ton score reste privé.';

  @override
  String get agreeToUse => 'J\'accepte d\'utiliser DOSE';

  @override
  String get guardianLabel => 'Tuteur';

  @override
  String get guardianLinkHint =>
      'Lien de confirmation envoyé au tuteur par e-mail uniquement.';

  @override
  String get helpResearch => 'Aider la recherche';

  @override
  String get helpResearchHint => 'Facultatif · Désactivé pour le moment.';

  @override
  String get languageLabel => 'Langue';

  @override
  String get startMyDose => 'Commencer ma dose';

  @override
  String get welcomeTagline =>
      'Tes dents ont un avenir. Deux minutes par jour le gardent brillant.';

  @override
  String get plaqzorLine =>
      'PLAQZOR grandit pendant que tu dors. Pas pour longtemps.';

  @override
  String get alreadyHaveAccount => 'J\'ai déjà un compte';

  @override
  String get comingSoon => 'Bientôt disponible';

  @override
  String get ageNotice => 'Pour les 10 à 19 ans · Fabriqué au Maroc';

  @override
  String get continueButton => 'Continuer';

  @override
  String get fieldRequired => 'Obligatoire';

  @override
  String get accountTitle => 'Ton profil';

  @override
  String get accountIntro =>
      'Dis-nous quelques mots sur toi. Nous n\'avons pas besoin de ton vrai nom.';

  @override
  String get birthMonthLabel => 'Mois de naissance';

  @override
  String get birthYearLabel => 'Année de naissance';

  @override
  String get ageNotEligible =>
      'DOSE est réservé aux 10 à 19 ans, nous ne pouvons donc pas créer de compte pour ton âge.';

  @override
  String get pseudonymLabel => 'Pseudo';

  @override
  String get pseudonymHelper => 'Pas ton vrai nom. Entre 3 et 50 caractères.';

  @override
  String get pseudonymError => 'Utilise entre 3 et 50 caractères.';

  @override
  String get passwordLabel => 'Mot de passe';

  @override
  String get passwordHelper => 'Au moins 8 caractères.';

  @override
  String get passwordError =>
      'Le mot de passe doit avoir au moins 8 caractères.';

  @override
  String get showPassword => 'Afficher le mot de passe';

  @override
  String get hidePassword => 'Masquer le mot de passe';

  @override
  String get contactSectionTitle => 'Comment pouvons-nous te joindre ?';

  @override
  String get contactEmail => 'E-mail';

  @override
  String get contactPhone => 'Téléphone';

  @override
  String get emailLabel => 'Adresse e-mail';

  @override
  String get phoneLabel => 'Numéro de téléphone';

  @override
  String get emailError => 'Saisis une adresse e-mail valide.';

  @override
  String get phoneError =>
      'Saisis un numéro de téléphone valide, par exemple +212600000000.';

  @override
  String get consentTitle => 'Consentements';

  @override
  String get consentIntro =>
      'Avant de commencer, nous avons besoin de ton accord. Tu peux le retirer à tout moment dans les paramètres.';

  @override
  String get guardianSectionTitle => 'Ton parent ou tuteur';

  @override
  String get guardianExplanation =>
      'Tu as moins de 18 ans : nous enverrons un lien de confirmation à un parent ou à un tuteur. Tu pourras commencer dès qu\'il aura accepté.';

  @override
  String get consentRequiredBadge => 'Obligatoire';

  @override
  String get consentOptionalBadge => 'Facultatif';

  @override
  String get consentAppUseTitle => 'Utilisation de DOSE';

  @override
  String get consentAppUseBody =>
      'J\'accepte d\'utiliser DOSE et que mes habitudes de brossage et mes réponses soient collectées, comme expliqué dans la notice de confidentialité.';

  @override
  String get consentDentistTitle => 'Partage avec un dentiste';

  @override
  String get consentDentistBody =>
      'Un dentiste peut voir mon score et mes habitudes. Je peux arrêter le partage à tout moment.';

  @override
  String get consentResearchTitle => 'Recherche';

  @override
  String get consentResearchBody =>
      'Mes données peuvent être utilisées, sans mon nom, dans une étude de recherche. Refuser ne change rien à mon utilisation de DOSE.';

  @override
  String get consentAppUseHint =>
      'Accepte l\'utilisation de DOSE pour continuer.';

  @override
  String get registrationPlaceholder =>
      'L\'inscription sera envoyée ici à l\'étape suivante.';

  @override
  String get consentNoDiagnosis =>
      'Ce score décrit tes habitudes, pas l’état de tes dents. Seul un dentiste peut examiner tes dents.';

  @override
  String get neverItemNoChat => 'Pas de chat ni de profil public.';

  @override
  String get neverItemNoLocation => 'Pas de suivi de localisation.';

  @override
  String get neverItemNoSale => 'Tes données ne sont jamais vendues.';

  @override
  String get backToLogin => 'Retour à la connexion';

  @override
  String get guardianRefusedBody =>
      'Le compte reste inactif. Parle avec ton parent ou tuteur si tu souhaites demander une nouvelle confirmation.';

  @override
  String get guardianRefusedTitle => 'Ton tuteur a refusé la demande';
}
