import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'app_theme.dart';
import 'l10n/app_localizations.dart';
import 'locale_controller.dart';
import 'welcome_screen.dart';

void main() {
  runApp(const DoseApp());
}

class DoseApp extends StatefulWidget {
  const DoseApp({super.key});

  @override
  State<DoseApp> createState() => _DoseAppState();
}

class _DoseAppState extends State<DoseApp> {
  final LocaleController _localeController = LocaleController();
  final ThemeData _theme = buildLightTheme();

  @override
  void dispose() {
    _localeController.dispose();
    super.dispose();
  }

  @override
Widget build(BuildContext context) {
  // Quand la langue change, tout l'écran est reconstruit dans la nouvelle langue.
  return ListenableBuilder(
    listenable: _localeController,
    builder: (context, _) {
      return MaterialApp(
        title: 'DOSE',
        debugShowCheckedModeBanner: false,
        theme: _theme,
        locale: _localeController.locale,
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: WelcomeScreen(localeController: _localeController),
        // Cadre de téléphone, uniquement sur le web
        builder: (context, child) {
          if (!kIsWeb) return child!;
          return Container(
            color: const Color(0xFF0B1F24), // fond autour du téléphone
            alignment: Alignment.center,
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 390, maxHeight: 844),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(44),
                  border: Border.all(color: Colors.black, width: 8),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(36),
                  child: child,
                ),
              ),
            ),
          );
        },
      );
    },
  );
}
}