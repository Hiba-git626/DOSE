import 'api_client.dart';

/// État partagé par les écrans : le client de l'API et le jeton de connexion.
class AppSession {
  AppSession._();

  static final AppSession instance = AppSession._();

  ApiClient api = ApiClient();

  /// Jeton reçu à l'inscription ou à la connexion (valable 60 minutes).
  String? token;
}