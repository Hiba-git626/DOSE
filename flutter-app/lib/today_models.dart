import 'dart:math' as math;

/// Identifiant créé sur le téléphone pour chaque séance enregistrée.
/// Si la réponse du serveur se perd et que l'ado réessaie avec le même identifiant, la séance ne compte jamais deux fois.
String newClientSessionId() {
  final random = math.Random.secure();
  final bytes = List<int>.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40; // UUID version 4
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  String hex(int from, int to) =>
      bytes.sublist(from, to).map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  return '${hex(0, 4)}-${hex(4, 6)}-${hex(6, 8)}-${hex(8, 10)}-${hex(10, 16)}';
}

/// « 2026-12-18 » (ou [2026,12,18] selon la configuration du serveur) vers une date sans heure.
DateTime _parseDate(Object? value) {
  if (value is String) {
    final parsed = DateTime.parse(value);
    return DateTime(parsed.year, parsed.month, parsed.day);
  }
  if (value is List && value.length >= 3) {
    return DateTime(value[0] as int, value[1] as int, value[2] as int);
  }
  throw FormatException('Invalid date: $value');
}

/// « 22:00:00 » (ou [22,0]) vers « 22:00 ».
String? _parseTime(Object? value) {
  if (value is String) {
    return value.length >= 5 ? value.substring(0, 5) : value;
  }
  if (value is List && value.length >= 2) {
    String two(Object? n) => (n as int).toString().padLeft(2, '0');
    return '${two(value[0])}:${two(value[1])}';
  }
  return null;
}

/// Dose principale : le brossage du soir de 2 minutes avant l'heure de coucher.
class TodayMainDose {
  const TodayMainDose({
    required this.morningDone,
    required this.eveningDone,
    required this.brushesToday,
    required this.maxBrushesPerDay,
    required this.flossedToday,
  });

  factory TodayMainDose.fromJson(Map<String, dynamic> json) => TodayMainDose(
        morningDone: json['morningDone'] as bool,
        eveningDone: json['eveningDone'] as bool,
        brushesToday: json['brushesToday'] as int,
        maxBrushesPerDay: json['maxBrushesPerDay'] as int,
        flossedToday: json['flossedToday'] as bool,
      );

  final bool morningDone;
  final bool eveningDone;
  final int brushesToday;
  final int maxBrushesPerDay;
  final bool flossedToday;
}

/// Tâche bonus : l'entrée modifiable du score qui pèse le plus (ex. flossing_habit).
class TodayBonus {
  const TodayBonus({required this.entry, required this.points, required this.done});

  factory TodayBonus.fromJson(Map<String, dynamic> json) => TodayBonus(
        entry: json['entry'] as String,
        points: json['points'] as int,
        done: json['done'] as bool,
      );

  final String entry;
  final int points;
  final bool done;
}

class TodayPlaqzor {
  const TodayPlaqzor({required this.hp, required this.maxHp, required this.defeated});

  factory TodayPlaqzor.fromJson(Map<String, dynamic> json) => TodayPlaqzor(
        hp: json['hp'] as int,
        maxHp: json['maxHp'] as int,
        defeated: json['defeated'] as bool,
      );

  final int hp;
  final int maxHp;
  final bool defeated;
}

/// Un jour de la semaine : brossage du matin, du soir, fil dentaire.
class TodayWeekDay {
  const TodayWeekDay({
    required this.date,
    required this.morning,
    required this.evening,
    required this.floss,
    required this.today,
  });

  factory TodayWeekDay.fromJson(Map<String, dynamic> json) => TodayWeekDay(
        date: _parseDate(json['date']),
        morning: json['morning'] as bool,
        evening: json['evening'] as bool,
        floss: json['floss'] as bool,
        today: json['today'] as bool,
      );

  final DateTime date;
  final bool morning;
  final bool evening;
  final bool floss;
  final bool today;
}

/// Montants lus sur le serveur : l'application ne les écrit jamais en dur.
class TodayRules {
  const TodayRules({
    required this.timerSeconds,
    required this.quadrantSeconds,
    required this.minValidSeconds,
    required this.brushDamage,
    required this.flossDamage,
    required this.eveningHeal,
  });

  factory TodayRules.fromJson(Map<String, dynamic> json) => TodayRules(
        timerSeconds: json['timerSeconds'] as int,
        quadrantSeconds: json['quadrantSeconds'] as int,
        minValidSeconds: json['minValidSeconds'] as int,
        brushDamage: json['brushDamage'] as int,
        flossDamage: json['flossDamage'] as int,
        eveningHeal: json['eveningHeal'] as int,
      );

  final int timerSeconds;
  final int quadrantSeconds;
  final int minValidSeconds;
  final int brushDamage;
  final int flossDamage;
  final int eveningHeal;
}

/// Tout ce que l'écran E05 affiche (réponse de GET /me/today).
class TodayData {
  const TodayData({
    required this.date,
    required this.bedtime,
    required this.mainDose,
    required this.bonus,
    required this.plaqzor,
    required this.week,
    required this.rules,
  });

  factory TodayData.fromJson(Map<String, dynamic> json) => TodayData(
        date: _parseDate(json['date']),
        bedtime: _parseTime(json['bedtime']),
        mainDose: TodayMainDose.fromJson(json['mainDose'] as Map<String, dynamic>),
        bonus: json['bonus'] == null
            ? null
            : TodayBonus.fromJson(json['bonus'] as Map<String, dynamic>),
        plaqzor: TodayPlaqzor.fromJson(json['plaqzor'] as Map<String, dynamic>),
        week: (json['week'] as List<dynamic>)
            .map((day) => TodayWeekDay.fromJson(day as Map<String, dynamic>))
            .toList(),
        rules: TodayRules.fromJson(json['rules'] as Map<String, dynamic>),
      );

  /// Journée DOSE en cours (03:00 à 03:00, heure locale de l'ado).
  final DateTime date;

  /// Heure de coucher « HH:mm », ou null si elle n'est pas connue.
  final String? bedtime;
  final TodayMainDose mainDose;

  /// Null tant que l'ado n'a pas de score.
  final TodayBonus? bonus;
  final TodayPlaqzor plaqzor;
  final List<TodayWeekDay> week;
  final TodayRules rules;
}

/// Réponse de POST /me/sessions.
class SessionResult {
  const SessionResult({required this.counted, required this.reason});

  factory SessionResult.fromJson(Map<String, dynamic> json) => SessionResult(
        counted: json['counted'] as bool,
        reason: json['reason'] as String?,
      );

  /// Vrai si la séance compte pour la dose, PLAQZOR et la série.
  final bool counted;

  /// Si elle ne compte pas : TOO_SHORT, DAILY_LIMIT ou TOO_CLOSE.
  final String? reason;
}