import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';
import 'atlas_widgets.dart';
import 'contact_form_field.dart';
import 'l10n/app_localizations.dart';
import 'registration_draft.dart';
import 'quiz_screen.dart';
import 'api_client.dart';
import 'app_session.dart';
import 'waiting_screen.dart';

/// E02 : consentements, reproduit de l'atlas. Le consentement du tuteur arrive par le lien envoyé.
class ConsentScreen extends StatefulWidget {
  const ConsentScreen({super.key, required this.draft});

  final RegistrationDraft draft;

  @override
  State<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends State<ConsentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _guardianContact = TextEditingController();

  bool _appUse = false;
  bool _research = false;
  bool _loading = false;
  String? _error;

  late final bool _minor = widget.draft.isMinor();

  @override
  void dispose() {
    _guardianContact.dispose();
    super.dispose();
  }

    String _messageFor(ApiException error, AppLocalizations l10n) {
    switch (error.code) {
      case 'PSEUDONYM_TAKEN':
        return l10n.errNicknameTaken;
      case 'AGE_NOT_ELIGIBLE':
        return l10n.ageNotEligible;
      case 'NETWORK_ERROR':
        return l10n.loginErrorNetwork;
      default:
        return l10n.loginErrorGeneric;
    }
  }

  Future<void> _continue() async {
    if (_loading || !_formKey.currentState!.validate()) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final draft = widget.draft
      ..guardianContactType = ContactType.email
      ..guardianContact = _minor ? _guardianContact.text : ''
      ..consentAppUse = _appUse
      ..consentResearch = _research;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final session = AppSession.instance;
      final result = await session.api.register(draft.toRegisterJson());
      session.token = result.token;
      if (!mounted) {
        return;
      }
      setState(() => _loading = false);
      final Widget next = result.status == 'ACTIVE'
          ? QuizScreen(draft: draft)
          : WaitingGuardianScreen(
              guardianContactType: ContactType.email,
              languageCode: draft.languageCode,
            );
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => next));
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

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
                      const BackCircle(),
                      const Spacer(),
                      StepPill(l10n.stepOneOfTwo),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              l10n.consentHeading,
                              style: theme.textTheme.headlineMedium
                                  ?.copyWith(fontSize: 30, height: 1.12),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n.consentSubheading,
                              style: theme.textTheme.bodyLarge
                                  ?.copyWith(color: atlasMuted, fontSize: 17),
                            ),
                            const SizedBox(height: 16),
                            AtlasCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _CardLabel(l10n.whatDoseKeeps),
                                  const SizedBox(height: 8),
                                  _TickItem(
                                    kind: AtlasIconKind.check,
                                    color: AppColors.emerald,
                                    text: l10n.keepsItemLogs,
                                  ),
                                  const SizedBox(height: 7),
                                  _TickItem(
                                    kind: AtlasIconKind.check,
                                    color: AppColors.emerald,
                                    text: l10n.keepsItemNickname,
                                  ),
                                  const SizedBox(height: 14),
                                  _CardLabel(l10n.whatDoseNeverDoes),
                                  const SizedBox(height: 8),
                                  _TickItem(
                                    kind: AtlasIconKind.close,
                                    color: AppColors.coral,
                                    text: l10n.neverItemAds,
                                  ),
                                  const SizedBox(height: 7),
                                  _TickItem(kind: AtlasIconKind.close, color: AppColors.coral, text: l10n.neverItemNoChat),
                                  const SizedBox(height: 7),
                                  _TickItem(kind: AtlasIconKind.close, color: AppColors.coral, text: l10n.neverItemNoLocation),
                                  const SizedBox(height: 7),
                                  _TickItem(kind: AtlasIconKind.close, color: AppColors.coral, text: l10n.neverItemNoSale),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(l10n.consentNoDiagnosis, style: theme.textTheme.bodyMedium?.copyWith(color: atlasMuted)),
                            const SizedBox(height: 14),
                            _ToggleRow(
                              title: l10n.agreeToUse,
                              value: _appUse,
                              onChanged: (value) => setState(() => _appUse = value),
                            ),
                            if (_minor) ...[
                              const SizedBox(height: 12),
                              AtlasCard(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Row(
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
                                                l10n.guardianLinkHint,
                                                style: theme.textTheme.bodyMedium?.copyWith(
                                                  color: atlasMuted,
                                                  fontSize: 15,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 14),
                                    ContactFormField(controller: _guardianContact),
                                  ],
                                ),
                              ),
                            ],
                            const SizedBox(height: 12),
                            // Le consentement recherche est séparé et facultatif.
                            _ToggleRow(
                              title: l10n.helpResearch,
                              subtitle: l10n.helpResearchHint,
                              value: _research,
                              onChanged: null,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (_error != null) ...[
                    ErrorBanner(_error!),
                    const SizedBox(height: 12),
                  ],
                  FilledButton(
                    onPressed: _appUse && !_loading ? _continue : null,
                    child: _loading ? const ButtonSpinner() : Text(l10n.continueButton),
                  ),
                  if (!_appUse)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        l10n.consentAppUseHint,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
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

/// Titre de carte en petites capitales. Pas d'espacement des lettres en arabe : il casserait l'écriture liée.
class _CardLabel extends StatelessWidget {
  const _CardLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    return Text(
      arabic ? text : text.toUpperCase(),
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: atlasMuted,
            fontWeight: FontWeight.w700,
            fontSize: 14.5,
            letterSpacing: arabic ? 0 : 0.9,
          ),
    );
  }
}

class _TickItem extends StatelessWidget {
  const _TickItem({required this.kind, required this.color, required this.text});

  final AtlasIconKind kind;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 3),
          child: AtlasIcon(kind, size: 18, color: color),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 16.5),
          ),
        ),
      ],
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.bodyLarge
                      ?.copyWith(fontWeight: FontWeight.w600, fontSize: 17),
                ),
                if (subtitle != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      subtitle!,
                      style: textTheme.bodyMedium
                          ?.copyWith(color: atlasMuted, fontSize: 15),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
