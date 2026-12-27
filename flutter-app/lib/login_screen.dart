import 'package:material_ui/material_ui.dart';

import 'api_client.dart';
import 'app_theme.dart';
import 'atlas_widgets.dart';
import 'l10n/app_localizations.dart';
import 'quiz_screen.dart';
import 'registration_draft.dart';
import 'app_session.dart';
import 'score_screen.dart';
import 'waiting_screen.dart';

/// Connexion par pseudo et mot de passe (« I already have an account »).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.languageCode});

  final String languageCode;


  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _pseudonym = TextEditingController();
  final _password = TextEditingController();

  bool _hidePassword = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _pseudonym.dispose();
    _password.dispose();
    super.dispose();
  }

  String _messageFor(ApiException error, AppLocalizations l10n) {
    switch (error.code) {
      case 'INVALID_CREDENTIALS':
        return l10n.loginErrorInvalid;
      case 'ACCOUNT_LOCKED':
        return l10n.loginErrorLocked;
      case 'NETWORK_ERROR':
        return l10n.loginErrorNetwork;
      default:
        return l10n.loginErrorGeneric;
    }
  }

  Future<void> _submit() async {
    if (_loading || !_formKey.currentState!.validate()) {
      return;
    }
    FocusScope.of(context).unfocus();
    final l10n = AppLocalizations.of(context);
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final session = AppSession.instance;
      final login = await session.api.login(_pseudonym.text.trim(), _password.text);
      session.token = login.token;
      final me = await session.api.me(login.token);
      if (!mounted) {
        return;
      }
      setState(() => _loading = false);
      _openNext(me);
    } on ApiException catch (e) {
      if (!mounted) {
        return;
      }
      setState(() {
        _loading = false;
        _error = _messageFor(e, l10n);
      });
    }
  }

  /// Envoie l'ado là où il en est : attente du tuteur, questionnaire, ou score.
    /// Envoie l'ado là où il en est : attente du tuteur, quiz, ou score.
  void _openNext(MeInfo me) {
    final Widget next;
    if (me.status == 'PENDING_CONSENT') {
      next = WaitingGuardianScreen(
        guardianContactType: null,
        languageCode: widget.languageCode,
      );
    } else if (me.status == 'CONSENT_REFUSED') {
      next = const ConsentRefusedScreen();
    } else if (!me.baselineCompleted) {
      next = QuizScreen(draft: RegistrationDraft(languageCode: widget.languageCode));
    } else {
      next = const LatestScoreScreen();
    }
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => next));
  }
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final arabic = Localizations.localeOf(context).languageCode == 'ar';

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Row(children: [BackCircle(), Spacer()]),
                  const SizedBox(height: 16),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              l10n.loginTitle,
                              style: theme.textTheme.headlineMedium?.copyWith(
                                fontSize: 32,
                                height: 1.12,
                                letterSpacing: arabic ? 0 : -0.3,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n.loginSubtitle,
                              style: theme.textTheme.bodyLarge
                                  ?.copyWith(color: atlasMuted, fontSize: 17),
                            ),
                            const SizedBox(height: 28),
                            TextFormField(
                              controller: _pseudonym,
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(labelText: l10n.pseudonymLabel),
                              validator: (value) => (value == null || value.trim().isEmpty)
                                  ? l10n.fieldRequired
                                  : null,
                            ),
                            const SizedBox(height: 18),
                            TextFormField(
                              controller: _password,
                              obscureText: _hidePassword,
                              textDirection: TextDirection.ltr,
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) => _submit(),
                              decoration: InputDecoration(
                                labelText: l10n.passwordLabel,
                                suffixIcon: IconButton(
                                  tooltip: _hidePassword
                                      ? l10n.showPassword
                                      : l10n.hidePassword,
                                  icon: Icon(
                                    _hidePassword ? Icons.visibility : Icons.visibility_off,
                                  ),
                                  onPressed: () =>
                                      setState(() => _hidePassword = !_hidePassword),
                                ),
                              ),
                              validator: (value) => (value == null || value.isEmpty)
                                  ? l10n.fieldRequired
                                  : null,
                            ),
                            if (_error != null) ...[
                              const SizedBox(height: 18),
                              Semantics(
                                liveRegion: true,
                                child: Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFEDE8),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: const Color(0xFFF2C4B8)),
                                  ),
                                  child: Text(
                                    _error!,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: AppColors.brick,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _submit,
                    child: _loading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: AppColors.paper,
                            ),
                          )
                        : Text(l10n.loginButton),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ConsentRefusedScreen extends StatelessWidget {
  const ConsentRefusedScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.guardianRefusedTitle, style: Theme.of(context).textTheme.headlineSmall, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  Text(l10n.guardianRefusedBody, textAlign: TextAlign.center),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.backToLogin),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Écran provisoire pour les cas pas encore construits (attente du tuteur, score).
class _InfoScreen extends StatelessWidget {
  const _InfoScreen({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Row(children: [BackCircle(), Spacer()]),
              Expanded(
                child: Center(
                  child: Text(
                    text,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
