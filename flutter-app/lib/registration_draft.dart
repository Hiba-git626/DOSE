import 'dart:convert';

/// Règles de l'inscription (cahier des charges, F1). Elles reprennent celles du serveur :
/// le serveur reste l'autorité, l'application évite seulement des allers-retours inutiles.
const int minAge = 10;
const int maxAge = 19;
const int adultAge = 18;
const String consentTextVersion = 'v2';

/// Fuseau par défaut du MVP. La détection du fuseau de l'appareil viendra plus tard.
const String defaultTimeZone = 'Africa/Casablanca';

enum ContactType {
  email;

  /// Nom attendu par l'API.
  String get apiName => 'EMAIL';
}

/// Âge en années révolues, au mois près (même calcul que le serveur).
int ageAt(int birthYear, int birthMonth, DateTime now) {
  var age = now.year - birthYear;
  if (now.month < birthMonth) {
    age--;
  }
  return age;
}

bool isEligibleAge(int age) => age >= minAge && age <= maxAge;
final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
/// Seule l'adresse e-mail est acceptée pour le MVP.
String normalizeContact(ContactType type, String value) {
  return value.trim();
}

bool isValidContact(ContactType type, String value) {
  final normalized = normalizeContact(type, value);
  return _emailPattern.hasMatch(normalized);
}

bool isValidPseudonym(String value) {
  final length = value.trim().length;
  return length >= 3 && length <= 50;
}

/// 8 caractères au moins, 72 octets au plus (limite de bcrypt côté serveur), pas seulement des espaces.
bool isValidPassword(String value) {
  return value.trim().isNotEmpty &&
      value.length >= 8 &&
      utf8.encode(value).length <= 72;
}

/// Tout ce que l'ado saisit pendant E02. Rien n'est envoyé tant que l'inscription n'est pas validée.
class RegistrationDraft {
  RegistrationDraft({required this.languageCode});

  final String languageCode;
  String pseudonym = '';
  String password = '';
  int? birthMonth;
  int? birthYear;
  ContactType contactType = ContactType.email;
  String contact = '';
  ContactType guardianContactType = ContactType.email;
  String guardianContact = '';
  bool consentAppUse = false;
  bool consentResearch = false;
    // Réponses du questionnaire (E03), avec les valeurs attendues par l'API.
  String? brushing;
  int? sweetItemsPerDay;
  String? flossing;
  String? lastVisit;
  String? family;
  String? streak;
  String? lastBrush;
  String bedtime = '22:00';

  int? age([DateTime? now]) {
    final month = birthMonth;
    final year = birthYear;
    if (month == null || year == null) {
      return null;
    }
    return ageAt(year, month, now ?? DateTime.now());
  }

  bool isMinor([DateTime? now]) {
    final currentAge = age(now);
    return currentAge != null && currentAge < adultAge;
  }

     /// Corps de la requête POST /api/v1/me/baseline (voir le contrat d'API).
  Map<String, dynamic> toBaselineJson() {
    final answers = [brushing, sweetItemsPerDay, flossing, lastVisit, family, streak, lastBrush];
    if (answers.any((answer) => answer == null)) {
      throw StateError('The quiz is not complete'); //Pour rendre les champs obligatoires.
    }
    return {
      'brushing': brushing,
      'sweetItemsPerDay': sweetItemsPerDay,
      'flossing': flossing,
      'lastVisit': lastVisit,
      'family': family,
      'streak': streak,
      'lastBrush': lastBrush,
      'bedtime': bedtime,
    };
  }

  /// Corps de la requête POST /api/v1/auth/register (voir le contrat d'API).
  Map<String, dynamic> toRegisterJson([DateTime? now]) {
    final month = birthMonth;
    final year = birthYear;
    if (month == null || year == null) {
      throw StateError('The birth date is missing');
    }
    final minor = isMinor(now);
    return {
      'pseudonym': pseudonym.trim(),
      'password': password,
      'birthMonth': month,
      'birthYear': year,
      'preferredLanguage': languageCode,
      'timeZone': defaultTimeZone,
      'contact': {
        'type': contactType.apiName,
        'value': normalizeContact(contactType, contact),
      },
      if (minor)
        'guardianContact': {
          'type': guardianContactType.apiName,
          'value': normalizeContact(guardianContactType, guardianContact),
        },
      'consents': [
        {'type': 'APP_USE', 'granted': consentAppUse, 'textVersion': consentTextVersion},
        {'type': 'RESEARCH', 'granted': consentResearch, 'textVersion': consentTextVersion},
      ],
    };
  }
}
