import 'package:flutter_dose/registration_draft.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 11, 12);

  test('l\'âge se calcule au mois près', () {
    expect(ageAt(2012, 5, now), 14);
    expect(ageAt(2012, 12, now), 13); // anniversaire pas encore passé
    expect(ageAt(2007, 10, now), 19);
  });

  test('âges acceptés : 10 à 19 ans', () {
    expect(isEligibleAge(9), isFalse);
    expect(isEligibleAge(10), isTrue);
    expect(isEligibleAge(19), isTrue);
    expect(isEligibleAge(20), isFalse);
  });

  test('e-mails et téléphones', () {
    expect(isValidContact(ContactType.email, 'nour@example.com'), isTrue);
    expect(isValidContact(ContactType.email, 'pas-un-mail'), isFalse);
    expect(isValidContact(ContactType.phone, '+212 600 000 000'), isTrue);
    expect(isValidContact(ContactType.phone, '12ab'), isFalse);
  });

  test('pseudo et mot de passe', () {
    expect(isValidPseudonym('ab'), isFalse);
    expect(isValidPseudonym('nour_12'), isTrue);
    expect(isValidPassword('court'), isFalse);
    expect(isValidPassword('        '), isFalse);
    expect(isValidPassword('é' * 36), isTrue); // 72 octets
    expect(isValidPassword('é' * 37), isFalse); // 74 octets
  });

  test('JSON d\'inscription d\'une ado de 14 ans', () {
    final draft = RegistrationDraft(languageCode: 'ar')
      ..pseudonym = ' nour_12 '
      ..password = 'motdepasse1'
      ..birthMonth = 5
      ..birthYear = 2012
      ..contact = 'nour@example.com'
      ..guardianContactType = ContactType.phone
      ..guardianContact = '+212 600 000 000'
      ..consentAppUse = true;
    final json = draft.toRegisterJson(now);

    expect(json['pseudonym'], 'nour_12');
    expect(json['guardianContact'], {'type': 'PHONE', 'value': '+212600000000'});
    final consents = json['consents'] as List;
    expect(consents.length, 2);
    expect(consents.first, {'type': 'APP_USE', 'granted': true, 'textVersion': 'v1'});
  });

  test('pas de tuteur pour une adulte de 19 ans', () {
    final draft = RegistrationDraft(languageCode: 'fr')
      ..pseudonym = 'adulte_19'
      ..password = 'motdepasse1'
      ..birthMonth = 5
      ..birthYear = 2007
      ..contact = 'a@example.com';
    expect(draft.toRegisterJson(now).containsKey('guardianContact'), isFalse);
  });

  test('JSON du questionnaire (cas T3 du cahier)', () {
    final draft = RegistrationDraft(languageCode: 'fr')
      ..brushing = 'ONCE_A_DAY'
      ..sweetItemsPerDay = 2
      ..flossing = 'NEVER'
      ..lastVisit = 'OVER_12_MONTHS'
      ..family = 'NO'
      ..streak = 'ONE_TO_SIX'
      ..lastBrush = 'TODAY'
      ..bedtime = '21:30';
    expect(draft.toBaselineJson(), {
      'brushing': 'ONCE_A_DAY',
      'sweetItemsPerDay': 2,
      'flossing': 'NEVER',
      'lastVisit': 'OVER_12_MONTHS',
      'family': 'NO',
      'streak': 'ONE_TO_SIX',
      'lastBrush': 'TODAY',
      'bedtime': '21:30',
    });
  });

  test('un questionnaire incomplet est refusé', () {
    expect(() => RegistrationDraft(languageCode: 'fr').toBaselineJson(), throwsStateError);
  });
}