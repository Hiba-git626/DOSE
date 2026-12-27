import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';
import 'atlas_widgets.dart';
import 'l10n/app_localizations.dart';
import 'registration_draft.dart';
import 'api_client.dart';
import 'app_session.dart';
import 'score_screen.dart';
import 'waiting_screen.dart';

class _Option {  //préfixe _, donc visibles uniquement dans ce fichier) modélisent le quiz
  const _Option(this.value, this.label);

  /// Valeur envoyée à l'API (voir le contrat d'API).
  final String value;
  final String label;
}

class _Question {
  const _Question({required this.prompt, required this.options});

  final String prompt;
  final List<_Option> options;
}

String _formatTime(TimeOfDay time) =>
    '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}'; //padLeft(2, '0') ajoute un zéro devant (7 devient 07)

/// E03 : le quiz en 8 écrans (7 questions du score, puis l'heure du coucher).
/// Les réponses restent sur le téléphone : rien n'est envoyé ici.
class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key, required this.draft});

  final RegistrationDraft draft;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  static const int _questionCount = 7;
  static const int _total = _questionCount + 1;
  

  int _index = 0;
  final List<String?> _answers = List<String?>.filled(_questionCount, null);
  TimeOfDay _bedtime = const TimeOfDay(hour: 22, minute: 0);
  bool _submitting = false;
  String? _error;
  bool get _onBedtime => _index == _questionCount;

  List<_Question> _questions(AppLocalizations l10n) => [
        _Question(prompt: l10n.qBrushing, options: [
          _Option('TWICE_A_DAY', l10n.brushTwice),
          _Option('ONCE_A_DAY', l10n.brushOnce),
          _Option('A_FEW_TIMES_A_WEEK', l10n.brushFew),
          _Option('WHEN_I_REMEMBER', l10n.brushRemember),
        ]),
        _Question(prompt: l10n.qSweets, options: [
          _Option('0', l10n.sweetsNone),
          _Option('1', l10n.sweetsOne),
          _Option('2', l10n.sweetsTwo),
          _Option('3', l10n.sweetsThree),
          _Option('4', l10n.sweetsFourPlus),
        ]),
        _Question(prompt: l10n.qFlossing, options: [
          _Option('EVERY_DAY', l10n.flossDaily),
          _Option('SOMETIMES', l10n.flossSometimes),
          _Option('NEVER', l10n.flossNever),
        ]),
        _Question(prompt: l10n.qCheckup, options: [
          _Option('UNDER_6_MONTHS', l10n.visitUnder6),
          _Option('SIX_TO_12_MONTHS', l10n.visit6to12),
          _Option('OVER_12_MONTHS', l10n.visitOver12),
          _Option('NEVER', l10n.visitNever),
        ]),
        _Question(prompt: l10n.qFamily, options: [
          _Option('NO', l10n.familyNo),
          _Option('YES', l10n.familyYes),
          _Option('UNKNOWN', l10n.familyUnknown),
        ]),
        _Question(prompt: l10n.qStreak, options: [
          _Option('SEVEN_OR_MORE', l10n.streak7),
          _Option('ONE_TO_SIX', l10n.streak1to6),
          _Option('NONE', l10n.streakNone),
        ]),
        _Question(prompt: l10n.qLastBrush, options: [
          _Option('TODAY', l10n.lastToday),
          _Option('YESTERDAY', l10n.lastYesterday),
          _Option('TWO_TO_SIX_DAYS_AGO', l10n.last2to6),
          _Option('SEVEN_DAYS_OR_MORE', l10n.last7plus),
        ]),
      ];

  void _back() {
    if (_index == 0) {
      Navigator.of(context).maybePop();
    } else {
      setState(() => _index--);
    }
  }

  void _next() {
    if (_index < _total - 1) {
      setState(() {
        _index++;
        _error = null;
      });
      return;
    }
    _submit();
  }

  String _messageFor(ApiException error, AppLocalizations l10n) {
    switch (error.code) {
      case 'INVALID_CREDENTIALS':
        return l10n.sessionExpired;
      case 'NETWORK_ERROR':
        return l10n.loginErrorNetwork;
      default:
        return l10n.loginErrorGeneric;
    }
  }

  /// Si le questionnaire a déjà été envoyé, on affiche le score existant.
  Future<ScoreResult> _sendBaseline(AppSession session, String token) async {
    try {
      return await session.api.submitBaseline(token, widget.draft.toBaselineJson());
    } on ApiException catch (e) {
      if (e.code == 'BASELINE_ALREADY_SUBMITTED') {
        return session.api.latestScore(token);
      }
      rethrow;
    }
  }

  Future<void> _submit() async {
    if (_submitting) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final session = AppSession.instance;
    final token = session.token;
    if (token == null) {
      setState(() => _error = l10n.sessionExpired);
      return;
    }
    widget.draft
      ..brushing = _answers[0]
      ..sweetItemsPerDay = int.parse(_answers[1]!)
      ..flossing = _answers[2]
      ..lastVisit = _answers[3]
      ..family = _answers[4]
      ..streak = _answers[5]
      ..lastBrush = _answers[6]
      ..bedtime = _formatTime(_bedtime);
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final score = await _sendBaseline(session, token);
      if (!mounted) {
        return;
      }
      setState(() => _submitting = false);
      // L'écran du score remplace tout le parcours : on ne revient pas au quiz.
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => ScoreScreen(result: score)),
        (route) => route.isFirst,
      );
    } on ApiException catch (e) {
      if (!mounted) {
        return;
      }
      if (e.code == 'CONSENT_PENDING') {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => WaitingGuardianScreen(
              guardianContactType: null,
              languageCode: widget.draft.languageCode,
            ),
          ),
        );
        return;
      }
      setState(() {
        _submitting = false;
        _error = _messageFor(e, l10n);
      });
    }
  }
  Future<void> _pickBedtime() async {
    final picked = await showTimePicker(context: context, initialTime: _bedtime);
    if (picked != null && mounted) {
      setState(() => _bedtime = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    final questions = _questions(l10n);
    final onBedtime = _onBedtime;
    final prompt = onBedtime ? l10n.qBedtime : questions[_index].prompt;
    final canContinue = onBedtime || _answers[_index] != null;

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
                      BackCircle(onPressed: _back),
                      const Spacer(),
                      StepPill(l10n.quizProgress(_index + 1, _total)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _ProgressBar(fraction: (_index + 1) / _total),
                  const SizedBox(height: 16),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            arabic ? l10n.quizEyebrow : l10n.quizEyebrow.toUpperCase(),
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: AppColors.forest,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              letterSpacing: arabic ? 0 : 1.8,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            prompt,
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontSize: 32,
                              height: 1.12,
                              letterSpacing: arabic ? 0 : -0.3,
                            ),
                          ),
                          const SizedBox(height: 20),
                          if (onBedtime)
                            _BedtimeCard(time: _bedtime, onChange: _pickBedtime)
                          else
                            ...[
                              for (final option in questions[_index].options)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: _OptionCard(
                                    label: option.label,
                                    selected: _answers[_index] == option.value,
                                    onTap: () =>
                                        setState(() => _answers[_index] = option.value),
                                  ),
                                ),
                            ],
                          const SizedBox(height: 6),
                          Text(
                            l10n.quizNoJudgment,
                            style: theme.textTheme.bodySmall
                                ?.copyWith(fontSize: 14.5, color: atlasMuted),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                  if (_error != null) ...[
                    ErrorBanner(_error!),
                    const SizedBox(height: 12),
                  ],
                  FilledButton(
                    onPressed: canContinue && !_submitting ? _next : null,
                    child: _submitting
                        ? const ButtonSpinner()
                        : Text(_index == _total - 1 ? l10n.quizFinish : l10n.quizNext),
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

/// Barre de progression fine de l'atlas.
class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.fraction});

  final double fraction;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: SizedBox(
        height: 8,
        child: Stack(
          children: [
            Container(color: const Color(0xFFE3E8E6)),
            FractionallySizedBox(
              widthFactor: fraction,
              alignment: AlignmentDirectional.centerStart,
              child: Container(color: AppColors.emerald),
            ),
          ],
        ),
      ),
    );
  }
}

/// Carte-réponse : blanche, ou sombre avec un rond jaune quand elle est choisie.
class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            color: selected ? AppColors.night : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppColors.night : const Color(0xFFE0E6E4),
              width: 1.5,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 18,
                        color: selected ? Colors.white : AppColors.night,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected ? AppColors.night : Colors.transparent,
                      border: Border.all(
                        color: selected ? AppColors.gold : const Color(0xFFC3CDCB),
                        width: selected ? 7 : 1.5,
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

/// Dernier écran : l'heure du coucher, qui règle les rappels.
class _BedtimeCard extends StatelessWidget {
  const _BedtimeCard({required this.time, required this.onChange});

  final TimeOfDay time;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return AtlasCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Column(
        children: [
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              _formatTime(time),
              style: theme.textTheme.displayLarge?.copyWith(fontSize: 64, height: 1),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.bedtimeHint,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(color: atlasMuted, fontSize: 16),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: onChange,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 48),
              shape: const StadiumBorder(),
              foregroundColor: AppColors.night,
              side: const BorderSide(color: Color(0xFFC9D3D1), width: 1.5),
            ),
            child: Text(l10n.bedtimeChange),
          ),
        ],
      ),
    );
  }
}


