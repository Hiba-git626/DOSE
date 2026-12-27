import 'package:material_ui/material_ui.dart';

import 'account_screen.dart';
import 'app_theme.dart';
import 'l10n/app_localizations.dart';
import 'locale_controller.dart';
import 'plaqzor_sleeping.dart';
import 'login_screen.dart';

/// E01 : écran d'accueil, reproduit de l'atlas.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, required this.localeController});

  final LocaleController localeController;

  /// Construit une seule fois : seul E01 utilise le thème sombre.
  static final ThemeData _darkTheme = buildDarkTheme();

  /// Chaque langue est écrite dans sa propre langue.
  static const Map<String, String> _languages = {
    'ar': 'العربية',
    'fr': 'Français',
    'en': 'English',
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final currentCode = localeController.locale.languageCode;

    return Theme(
      data: _darkTheme,
      child: Builder(
        builder: (context) {
          final textTheme = Theme.of(context).textTheme;

          return Scaffold(
            backgroundColor: AppColors.night,
            body: Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -1),
                  radius: 1.35,
                  colors: [Color(0xFF0C5E66), Color(0xFF033D47), AppColors.night],
                  stops: [0.0, 0.45, 1.0],
                ),
              ),
              child: SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: constraints.maxHeight - 32,
                            ),
                            child: IntrinsicHeight(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Align(
                                    alignment: AlignmentDirectional.centerEnd,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        for (final entry in _languages.entries)
                                          Padding(
                                            padding: const EdgeInsetsDirectional.only(start: 4),
                                            child: _LangChip(
                                              label: entry.value,
                                              selected: entry.key == currentCode,
                                              onTap: () => localeController
                                                  .setLocale(Locale(entry.key)),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Center(
                                    child: Container(
                                      width: 110,
                                      height: 110,
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: Color(0x1F8FDCCF),
                                            spreadRadius: 8,
                                          ),
                                          BoxShadow(
                                            color: Color(0x59000000),
                                            blurRadius: 40,
                                            offset: Offset(0, 14),
                                          ),
                                        ],
                                      ),
                                      child: ClipOval(
                                        child: ExcludeSemantics(
                                          child: Image.asset(
                                            'assets/images/dose_logo.png',
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, error, stackTrace) =>
                                                const ColoredBox(color: AppColors.paper),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  // « DOSE » s'écrit toujours de gauche à droite : le décalage compense l'espacement final.
                                  Padding(
                                    padding: const EdgeInsets.only(left: 8.4),
                                    child: Text(
                                      'DOSE',
                                      textAlign: TextAlign.center,
                                      style: textTheme.displayLarge?.copyWith(
                                        fontSize: 60,
                                        height: 1,
                                        letterSpacing: 8.4,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    l10n.welcomeTagline,
                                    textAlign: TextAlign.center,
                                    style: textTheme.bodyLarge?.copyWith(
                                      fontSize: 21,
                                      fontWeight: FontWeight.w500,
                                      height: 1.35,
                                      color: const Color(0xFFCFE9E4),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  const Center(child: PlaqzorSleeping()),
                                  const SizedBox(height: 10),
                                  Text(
                                    l10n.plaqzorLine,
                                    textAlign: TextAlign.center,
                                    style: textTheme.bodyMedium?.copyWith(
                                      fontSize: 16,
                                      color: const Color(0xFF9CC4BF),
                                    ),
                                  ),
                                  const Spacer(),
                                  const SizedBox(height: 24),
                                  FilledButton(
                                    onPressed: () => Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            AccountScreen(languageCode: currentCode),
                                      ),
                                    ),
                                    child: Text(l10n.startMyDose),
                                  ),
                                  const SizedBox(height: 12),
                                  OutlinedButton(
                                    onPressed: () => Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            LoginScreen(languageCode: currentCode),
                                      ),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: const Color(0xFFEAF6F3),
                                      minimumSize: const Size.fromHeight(56),
                                      shape: const StadiumBorder(),
                                      side: const BorderSide(
                                        color: Color(0xFF2C5961),
                                        width: 1.5,
                                      ),
                                      textStyle: textTheme.titleMedium
                                          ?.copyWith(fontWeight: FontWeight.w700),
                                    ),
                                    child: Text(l10n.alreadyHaveAccount),
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    l10n.ageNotice,
                                    textAlign: TextAlign.center,
                                    style: textTheme.bodySmall?.copyWith(
                                      fontSize: 14,
                                      color: const Color(0xFF86A6A9),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Pastille de langue. La zone cliquable fait au moins 44 px de haut.
class _LangChip extends StatelessWidget {
  const _LangChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
          child: Center(
            widthFactor: 1,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: selected ? AppColors.gold : const Color(0x1AFFFFFF),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: selected ? AppColors.night : const Color(0xFFCFE9E4),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}