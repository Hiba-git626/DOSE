import 'package:material_ui/material_ui.dart';

import 'api_client.dart';
import 'app_session.dart';
import 'atlas_widgets.dart';
import 'l10n/app_localizations.dart';
import 'quiz_screen.dart';
import 'registration_draft.dart';

/// Étape 2 sur 2 de E02 : on attend que le parent ou tuteur confirme le lien reçu.
class WaitingGuardianScreen extends StatefulWidget {
  const WaitingGuardianScreen({
    super.key,
    required this.guardianContactType,
    required this.languageCode,
  });

  /// Canal du lien envoyé ; null quand on ne le connaît pas (reconnexion).
  final ContactType? guardianContactType;
  final String languageCode;

  @override
  State<WaitingGuardianScreen> createState() => _WaitingGuardianScreenState();
}

class _WaitingGuardianScreenState extends State<WaitingGuardianScreen> {
  bool _checking = false;
  bool _resending = false;
  bool _resendAvailable = true;
  String? _message;
  bool _isError = false;

  Future<void> _check() async {
    if (_checking) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final session = AppSession.instance;
    final token = session.token;
    if (token == null) {
      setState(() {
        _message = l10n.sessionExpired;
        _isError = true;
      });
      return;
    }
    setState(() {
      _checking = true;
      _message = null;
    });
    try {
      final me = await session.api.me(token);
      if (!mounted) {
        return;
      }
      if (me.status == 'ACTIVE') {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => QuizScreen(
              draft: RegistrationDraft(languageCode: widget.languageCode),
            ),
          ),
        );
        return;
      }
      if (me.status == 'CONSENT_REFUSED') {
        setState(() {
          _checking = false;
          _resendAvailable = false;
          _message = l10n.guardianRefusedBody;
          _isError = true;
        });
        return;
      }
      setState(() {
        _checking = false;
        _message = l10n.stillWaiting;
        _isError = false;
      });
    } on ApiException catch (e) {
      if (!mounted) {
        return;
      }
      setState(() {
        _checking = false;
        _isError = true;
        _message = switch (e.code) {
          'NETWORK_ERROR' => l10n.loginErrorNetwork,
          'INVALID_CREDENTIALS' => l10n.sessionExpired,
          _ => l10n.loginErrorGeneric,
        };
      });
    }
  }

  Future<void> _resend() async {
    if (_resending || !_resendAvailable) return;
    final l10n = AppLocalizations.of(context);
    final session = AppSession.instance;
    final token = session.token;
    if (token == null) {
      setState(() {
        _message = l10n.sessionExpired;
        _isError = true;
      });
      return;
    }
    setState(() {
      _resending = true;
      _message = null;
    });
    try {
      await session.api.resendGuardianLink(token);
      if (!mounted) return;
      setState(() {
        _resending = false;
        _message = l10n.resendGuardianSuccess;
        _isError = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.code == 'GUARDIAN_RESEND_NOT_AVAILABLE') {
        setState(() {
          _resending = false;
          _resendAvailable = false;
          _message = l10n.resendGuardianUnavailable;
          _isError = true;
        });
        await _check();
        return;
      }
      setState(() {
        _resending = false;
        _isError = true;
        _message = switch (e.code) {
          'GUARDIAN_RESEND_TOO_SOON' => l10n.resendGuardianWait,
          'NETWORK_ERROR' => l10n.loginErrorNetwork,
          'INVALID_CREDENTIALS' => l10n.sessionExpired,
          _ => l10n.loginErrorGeneric,
        };
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    final linkHint = switch (widget.guardianContactType) {
      ContactType.email => l10n.linkSentEmail,
      null => l10n.guardianLinkHint,
    };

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
                  Row(
                    children: [
                      const Spacer(),
                      StepPill(l10n.stepTwoOfTwo),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            l10n.waitingTitle,
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontSize: 32,
                              height: 1.12,
                              letterSpacing: arabic ? 0 : -0.3,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l10n.waitingGuardian,
                            style: theme.textTheme.bodyLarge
                                ?.copyWith(color: atlasMuted, fontSize: 17),
                          ),
                          const SizedBox(height: 22),
                          AtlasCard(
                            child: Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFF6DC),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: const Center(
                                    child: AtlasIcon(
                                      AtlasIconKind.lock,
                                      size: 22,
                                      color: Color(0xFF9A7300),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l10n.guardianLabel,
                                        style: theme.textTheme.bodyLarge?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 17,
                                        ),
                                      ),
                                      Text(
                                        linkHint,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(color: atlasMuted, fontSize: 15),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFF6DC),
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                  child: Text(
                                    l10n.waitingBadge,
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      color: const Color(0xFF7A5A00),
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (_message != null) ...[
                            const SizedBox(height: 16),
                            if (_isError)
                              ErrorBanner(_message!)
                            else
                              Text(
                                _message!,
                                style: theme.textTheme.bodyMedium
                                    ?.copyWith(color: atlasMuted, fontSize: 16),
                              ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: (_checking || _resending) ? null : _check,
                    child: _checking ? const ButtonSpinner() : Text(l10n.checkAgain),
                  ),
                  if (_resendAvailable) ...[
                    const SizedBox(height: 10),
                    OutlinedButton(
                      onPressed: (_resending || _checking) ? null : _resend,
                      child: _resending
                          ? const ButtonSpinner()
                          : Text(l10n.resendGuardianLink),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
