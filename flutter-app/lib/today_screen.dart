import 'package:material_ui/material_ui.dart';

import 'api_client.dart';
import 'app_session.dart';
import 'app_theme.dart';
import 'atlas_widgets.dart';
import 'l10n/app_localizations.dart';
import 'today_models.dart';

const List<String> _weekdayKeys = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];
const List<String> _monthKeys = [
  'jan', 'feb', 'mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sep', 'oct', 'nov', 'dec', //
];

String _weekdayKey(DateTime date) => _weekdayKeys[date.weekday - 1];

/// E05 · Aujourd'hui : une dose principale, un bonus sur l'habitude la plus faible,
/// les PV de PLAQZOR et la semaine (matin et soir).
class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  TodayData? _data;
  ApiException? _error;
  bool _loading = true;
  bool _logging = false;

  /// Identifiant de séance gardé tant que le serveur n'a pas répondu : un nouvel appui après une coupure
  /// réseau renvoie la même séance et ne la compte pas deux fois.
  final Map<String, String> _pendingIds = {};

  @override
  void initState() {
    super.initState();
    _load(silent: true);
  }

  /// [silent] : on garde l'écran affiché pendant le rechargement (après une séance, ou en tirant vers le bas).
  Future<void> _load({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final token = AppSession.instance.token;
      if (token == null) {
        throw const ApiException(401, 'INVALID_CREDENTIALS', 'No token');
      }
      final data = await AppSession.instance.api.today(token);
      if (!mounted) {
        return;
      }
      setState(() {
        _data = data;
        _error = null;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) {
        return;
      }
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  /// « Log as done » : enregistre une séance manuelle (source MANUAL). Le minuteur (E06) enverra source TIMER.
  Future<void> _log(String type) async {
    final data = _data;
    final token = AppSession.instance.token;
    if (_logging || data == null || token == null) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _logging = true);
    final id = _pendingIds.putIfAbsent(type, newClientSessionId);

    String message;
    try {
      final result = await AppSession.instance.api.logSession(
        token,
        clientSessionId: id,
        type: type,
        startedAt: DateTime.now().toUtc(),
      );
      _pendingIds.remove(type);
      message = result.counted ? _loggedText(l10n, type, data.rules) : _reasonText(l10n, result.reason);
      await _load(silent: true);
    } on ApiException catch (e) {
      if (e.code == 'NETWORK_ERROR') {
        // On garde l'identifiant : un nouvel appui ne comptera pas la séance deux fois.
        message = l10n.loginErrorNetwork;
      } else if (e.code == 'DUPLICATE_SESSION') {
        _pendingIds.remove(type);
        message = _loggedText(l10n, type, data.rules);
        await _load(silent: true);
      } else if (e.statusCode == 401) {
        _pendingIds.remove(type);
        message = l10n.sessionExpired;
      } else {
        _pendingIds.remove(type);
        message = l10n.loginErrorGeneric;
      }
    } catch (_) {
      _pendingIds.remove(type);
      message = l10n.loginErrorGeneric;
    }

    if (!mounted) {
      return;
    }
    setState(() => _logging = false);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String _loggedText(AppLocalizations l10n, String type, TodayRules rules) =>
      type == 'FLOSS' ? l10n.loggedFloss(rules.flossDamage) : l10n.loggedBrushing(rules.brushDamage);

  String _reasonText(AppLocalizations l10n, String? reason) => switch (reason) {
        'TOO_CLOSE' => l10n.logTooClose,
        'DAILY_LIMIT' => l10n.logDailyLimit,
        _ => l10n.loginErrorGeneric,
      };

  void _comingSoon() {
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.comingSoon)));
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;
    if (data == null) {
      if (_loading) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      return _TodayError(error: _error, onRetry: () => _load());
    }

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              children: [
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () => _load(silent: true),
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                      children: [
                        _Header(date: data.date),
                        const SizedBox(height: 16),
                        _DoseCard(
                          data: data,
                          busy: _logging,
                          onTimer: _comingSoon, // E06 : le minuteur arrive à l'écran suivant
                          onLog: () => _log('BRUSHING'),
                        ),
                        if (data.bonus != null) ...[
                          const SizedBox(height: 12),
                          _BonusCard(
                            bonus: data.bonus!,
                            busy: _logging,
                            onLogFloss: () => _log('FLOSS'),
                          ),
                        ],
                        const SizedBox(height: 12),
                        _PlaqzorCard(plaqzor: data.plaqzor, rules: data.rules),
                        const SizedBox(height: 12),
                        _WeekCard(week: data.week),
                      ],
                    ),
                  ),
                ),
                _TabBar(onOther: _comingSoon),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Écran d'erreur avec bouton pour réessayer (même présentation que le score).
class _TodayError extends StatelessWidget {
  const _TodayError({required this.error, required this.onRetry});

  final ApiException? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final e = error;
    final message = e != null && e.statusCode == 401
        ? l10n.sessionExpired
        : (e != null && e.code == 'NETWORK_ERROR' ? l10n.loginErrorNetwork : l10n.loginErrorGeneric);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 24),
              ErrorBanner(message),
              const Spacer(),
              FilledButton(onPressed: onRetry, child: Text(l10n.tryAgain)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final dateText = l10n.dateLine(
      l10n.weekdayFull(_weekdayKey(date)),
      date.day,
      l10n.monthFull(_monthKeys[date.month - 1]),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(dateText, style: theme.textTheme.bodyMedium?.copyWith(color: atlasMuted, fontSize: 16)),
        const SizedBox(height: 2),
        Semantics(header: true, child: Text(l10n.todayTitle, style: theme.textTheme.headlineMedium)),
      ],
    );
  }
}

/// Petit titre de carte : majuscules espacées en français et en anglais, texte normal en arabe.
Text _eyebrow(BuildContext context, String text, {Color color = AppColors.forest}) {
  final arabic = Localizations.localeOf(context).languageCode == 'ar';
  return Text(
    arabic ? text : text.toUpperCase(),
    style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 14,
          letterSpacing: arabic ? 0 : 1.6,
        ),
  );
}

class _DoseCard extends StatelessWidget {
  const _DoseCard({
    required this.data,
    required this.busy,
    required this.onTimer,
    required this.onLog,
  });

  final TodayData data;
  final bool busy;
  final VoidCallback onTimer;
  final VoidCallback onLog;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final dose = data.mainDose;
    final canLog = dose.brushesToday < dose.maxBrushesPerDay;
    final time = data.bedtime;

    final Widget body;
    if (dose.eveningDone) {
      body = Row(
        children: [
          const AtlasIcon(AtlasIconKind.check, size: 28, color: AppColors.forest),
          const SizedBox(width: 12),
          Expanded(child: Text(l10n.doseDone, style: theme.textTheme.titleLarge)),
        ],
      );
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            time == null ? l10n.doseTitleNoTime : l10n.doseTitle(time),
            style: theme.textTheme.titleLarge?.copyWith(height: 1.2),
          ),
          const SizedBox(height: 6),
          Text(l10n.doseHint, style: theme.textTheme.bodyMedium?.copyWith(color: atlasMuted, fontSize: 16)),
          const SizedBox(height: 16),
          if (canLog) ...[
            FilledButton(onPressed: busy ? null : onTimer, child: Text(l10n.startTimer)),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: busy ? null : onLog,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
                shape: const StadiumBorder(),
                foregroundColor: AppColors.night,
                side: const BorderSide(color: AppColors.night, width: 2),
                textStyle: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              child: busy
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.night),
                    )
                  : Text(l10n.logAsDone),
            ),
          ] else
            Text(l10n.doseLimit, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
        ],
      );
    }

    return AtlasCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _eyebrow(context, l10n.tonightsDose),
          const SizedBox(height: 10),
          body,
        ],
      ),
    );
  }
}

class _BonusCard extends StatelessWidget {
  const _BonusCard({required this.bonus, required this.busy, required this.onLogFloss});

  final TodayBonus bonus;
  final bool busy;
  final VoidCallback onLogFloss;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isFloss = bonus.entry == 'flossing_habit';
    final label = switch (bonus.entry) {
      'flossing_habit' => l10n.bonusFloss,
      'brushing_frequency' => l10n.bonusBrush,
      _ => l10n.bonusOther,
    };

    final Widget trailing;
    if (bonus.done) {
      trailing = Semantics(
        label: l10n.doneLabel,
        child: const AtlasIcon(AtlasIconKind.check, size: 28, color: AppColors.forest),
      );
    } else if (isFloss) {
      trailing = TextButton(onPressed: busy ? null : onLogFloss, child: Text(l10n.logAsDone));
    } else {
      trailing = const SizedBox.shrink();
    }

    return AtlasCard(
      color: const Color(0xFFE2F3F0),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          const AtlasIcon(AtlasIconKind.floss, size: 30, color: AppColors.forest),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700, height: 1.25)),
                const SizedBox(height: 2),
                Text(l10n.bonusSub, style: theme.textTheme.bodySmall?.copyWith(color: atlasMuted, fontSize: 14.5)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          trailing,
        ],
      ),
    );
  }
}

class _PlaqzorCard extends StatelessWidget {
  const _PlaqzorCard({required this.plaqzor, required this.rules});

  final TodayPlaqzor plaqzor;
  final TodayRules rules;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final fraction = plaqzor.maxHp <= 0 ? 0.0 : (plaqzor.hp / plaqzor.maxHp).clamp(0.0, 1.0);

    return Semantics(
      label: l10n.plaqzorSemantics(plaqzor.hp, plaqzor.maxHp),
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.night,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.plaqzorName,
                      style: theme.textTheme.titleLarge?.copyWith(color: AppColors.paper),
                    ),
                  ),
                  Text(
                    l10n.plaqzorHp(plaqzor.hp),
                    style: theme.textTheme.titleMedium?.copyWith(color: AppColors.gold, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 14,
                child: LayoutBuilder(
                  builder: (context, constraints) => Stack(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Container(
                          width: constraints.maxWidth * fraction,
                          decoration: BoxDecoration(
                            color: AppColors.coral,
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                plaqzor.defeated ? l10n.plaqzorDefeated : l10n.plaqzorHint(rules.brushDamage, rules.flossDamage),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: plaqzor.defeated ? AppColors.gold : AppColors.mint,
                  fontWeight: plaqzor.defeated ? FontWeight.w800 : FontWeight.w500,
                  fontSize: 15.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({required this.week});

  final List<TodayWeekDay> week;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return AtlasCard(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 6),
            child: _eyebrow(context, l10n.weekTitle),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final day in week) Expanded(child: _DayColumn(day: day)),
            ],
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 6),
            child: Text(l10n.weekLegend, style: theme.textTheme.bodySmall?.copyWith(color: atlasMuted, fontSize: 13.5)),
          ),
        ],
      ),
    );
  }
}

class _DayColumn extends StatelessWidget {
  const _DayColumn({required this.day});

  final TodayWeekDay day;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final key = _weekdayKey(day.date);
    return Semantics(
      excludeSemantics: true,
      label: l10n.dayStatus(l10n.weekdayFull(key), day.morning ? 'yes' : 'no', day.evening ? 'yes' : 'no'),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: day.today ? const Color(0xFFFFF4D6) : null,
          borderRadius: BorderRadius.circular(14),
          border: day.today ? Border.all(color: AppColors.gold, width: 1.5) : null,
        ),
        child: Column(
          children: [
            Text(
              l10n.weekdayShort(key),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: day.today ? FontWeight.w800 : FontWeight.w600,
                    color: day.today ? AppColors.night : atlasMuted,
                    fontSize: 16,
                  ),
            ),
            const SizedBox(height: 8),
            _Dot(filled: day.morning),
            const SizedBox(height: 6),
            _Dot(filled: day.evening),
          ],
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.filled});

  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: filled ? AppColors.emerald : Colors.transparent,
        border: Border.all(color: filled ? AppColors.emerald : const Color(0xFFB8C7C4), width: 2),
      ),
    );
  }
}

/// Barre du bas : seul « Aujourd'hui » existe pour l'instant (Combat, Suivi et Moi viennent avec E09 et E11).
class _TabBar extends StatelessWidget {
  const _TabBar({required this.onOther});

  final VoidCallback onOther;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE6ECEA))),
      ),
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          _Tab(label: l10n.tabToday, active: true, onTap: null),
          _Tab(label: l10n.tabBattle, active: false, onTap: onOther),
          _Tab(label: l10n.tabTrack, active: false, onTap: onOther),
          _Tab(label: l10n.tabMe, active: false, onTap: onOther),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({required this.label, required this.active, required this.onTap});

  final String label;
  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        button: true,
        selected: active,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: active ? AppColors.gold : Colors.transparent,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                        color: active ? AppColors.night : atlasMuted,
                        fontSize: 15,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}