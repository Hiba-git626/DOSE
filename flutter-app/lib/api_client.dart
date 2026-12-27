import 'dart:async';
import 'dart:convert';
import 'today_models.dart';

import 'package:http/http.dart' as http;

/// Adresse du serveur. Dans Chrome, il tourne sur la même machine.
/// Sur un émulateur Android, il faudra remplacer localhost par 10.0.2.2.
const String apiBaseUrl =
    String.fromEnvironment('API_URL', defaultValue: 'http://localhost:8080/api/v1');

/// Erreur renvoyée par le serveur ({code, message}) ou panne réseau (code NETWORK_ERROR).
class ApiException implements Exception {
  const ApiException(this.statusCode, this.code, this.message);

  final int statusCode;
  final String code;
  final String message;

  @override
  String toString() => 'ApiException($statusCode, $code): $message';
}

class LoginResult {
  const LoginResult({
    required this.token,
    required this.expiresInSeconds,
    required this.status,
    required this.role,
  });

  factory LoginResult.fromJson(Map<String, dynamic> json) => LoginResult(
        token: json['token'] as String,
        expiresInSeconds: json['expiresInSeconds'] as int,
        status: json['status'] as String,
        role: json['role'] as String,
      );

  final String token;
  final int expiresInSeconds;
  final String status;
  final String role;
}

class RegisterResult {
  const RegisterResult({
    required this.userId,
    required this.status,
    required this.token,
    required this.guardianConfirmationRequired,
  });

  factory RegisterResult.fromJson(Map<String, dynamic> json) => RegisterResult(
        userId: json['userId'] as String,
        status: json['status'] as String,
        token: json['token'] as String,
        guardianConfirmationRequired: json['guardianConfirmationRequired'] as bool,
      );

  final String userId;

  /// ACTIVE, PENDING_CONSENT ou CONSENT_REFUSED selon la réponse du tuteur.
  final String status;
  final String token;
  final bool guardianConfirmationRequired;
}

class MeInfo {
  const MeInfo({
    required this.pseudonym,
    required this.status,
    required this.baselineCompleted,
  });

  factory MeInfo.fromJson(Map<String, dynamic> json) => MeInfo(
        pseudonym: json['pseudonym'] as String,
        status: json['status'] as String,
        baselineCompleted: json['baselineCompleted'] as bool,
      );

  final String pseudonym;
  final String status;
  final bool baselineCompleted;
}

/// Une entrée du score (ex. flossing_habit) et ses points.
class Contribution {
  const Contribution(this.entry, this.points);

  factory Contribution.fromJson(Map<String, dynamic> json) =>
      Contribution(json['entry'] as String, json['points'] as int);

  final String entry;
  final int points;
}

/// Score reçu du serveur, tel que l'écran E04 l'affiche.
class ScoreResult {
  const ScoreResult({
    required this.score,
    required this.band,
    required this.intensity,
    required this.remindersPerWeek,
    required this.scoreVersion,
    required this.topContributors,
    required this.advice,
  });

  factory ScoreResult.fromJson(Map<String, dynamic> json) => ScoreResult(
        score: json['score'] as int,
        band: json['band'] as String,
        intensity: json['intensity'] as String,
        remindersPerWeek: json['remindersPerWeek'] as int,
        scoreVersion: json['scoreVersion'] as String,
        topContributors: (json['topContributors'] as List<dynamic>)
            .map((item) => Contribution.fromJson(item as Map<String, dynamic>))
            .toList(),
        advice: json['advice'] == null
            ? null
            : Contribution.fromJson(json['advice'] as Map<String, dynamic>),
      );

  final int score;

  /// VERY_LOW, LOW, MODERATE, HIGH ou VERY_HIGH.
  final String band;
  final String intensity;
  final int remindersPerWeek;
  final String scoreVersion;
  final List<Contribution> topContributors;

  /// Null quand aucune entrée modifiable ne rapporte de points.
  final Contribution? advice;
}

class ApiClient {
  ApiClient({http.Client? client, String? baseUrl})
      : _client = client ?? http.Client(),
        _baseUrl = baseUrl ?? apiBaseUrl;

  final http.Client _client;
  final String _baseUrl;

  Future<LoginResult> login(String pseudonym, String password) async {
    final json = await _send(
      'POST',
      '/auth/login',
      body: {'pseudonym': pseudonym, 'password': password},
    );
    return LoginResult.fromJson(json);
  }

  /// [body] : voir RegistrationDraft.toRegisterJson().
  Future<RegisterResult> register(Map<String, dynamic> body) async {
    final json = await _send('POST', '/auth/register', body: body);
    return RegisterResult.fromJson(json);
  }

  Future<MeInfo> me(String token) async {
    final json = await _send('GET', '/me', token: token);
    return MeInfo.fromJson(json);
  }

  Future<void> resendGuardianLink(String token) async {
    await _send('POST', '/me/guardian/resend', token: token);
  }

  /// [body] : voir RegistrationDraft.toBaselineJson().
  Future<ScoreResult> submitBaseline(String token, Map<String, dynamic> body) async {
    final json = await _send('POST', '/me/baseline', body: body, token: token);
    return ScoreResult.fromJson(json);
  }

  Future<ScoreResult> latestScore(String token) async {
    final json = await _send('GET', '/me/score', token: token);
    return ScoreResult.fromJson(json);
  }

    Future<TodayData> today(String token) async {
    final json = await _send('GET', '/me/today', token: token);
    return TodayData.fromJson(json);
  }

  /// Enregistre une séance : E05 « Log as done » (MANUAL), plus tard le minuteur E06 (TIMER).
  Future<SessionResult> logSession(
    String token, {
    required String clientSessionId,
    required String type, // BRUSHING ou FLOSS
    required DateTime startedAt,
    int durationSeconds = 0,
    String source = 'MANUAL',
  }) async {
    final json = await _send('POST', '/me/sessions', token: token, body: {
      'clientSessionId': clientSessionId,
      'type': type,
      'startedAt': startedAt.toUtc().toIso8601String(),
      'durationSeconds': durationSeconds,
      'source': source,
    });
    return SessionResult.fromJson(json);
  }

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
    String? token,
  }) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      if (body != null) 'Content-Type': 'application/json; charset=utf-8',
      if (token != null) 'Authorization': 'Bearer $token',
    };
    final response = await _request(method, Uri.parse('$_baseUrl$path'), headers, body);

    final dynamic decoded =
        response.body.isEmpty ? null : _tryDecode(utf8.decode(response.bodyBytes));
    final map = decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};

    if (response.statusCode >= 400) {
      throw ApiException(
        response.statusCode,
        (map['code'] as String?) ?? 'UNKNOWN',
        (map['message'] as String?) ?? '',
      );
    }
    return map;
  }

  Future<http.Response> _request(
    String method,
    Uri uri,
    Map<String, String> headers,
    Map<String, dynamic>? body,
  ) async {
    try {
      final future = method == 'GET'
          ? _client.get(uri, headers: headers)
          : _client.post(uri, headers: headers, body: jsonEncode(body ?? <String, dynamic>{}));
      return await future.timeout(const Duration(seconds: 15));
    } on Exception catch (e) {
      // Serveur éteint, réseau coupé, CORS refusé ou délai dépassé.
      throw ApiException(0, 'NETWORK_ERROR', e.toString());
    }
  }

  static dynamic _tryDecode(String text) {
    try {
      return jsonDecode(text);
    } on FormatException {
      return null;
    }
  }
}
