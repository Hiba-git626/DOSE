import 'package:flutter/widgets.dart';

/// Garde en mémoire la langue choisie et prévient l'application quand elle change.
class LocaleController extends ChangeNotifier {
  Locale _locale = const Locale('en');

  Locale get locale => _locale;

  void setLocale(Locale locale) {
    if (locale == _locale) return;
    _locale = locale;
    notifyListeners();
  }
}