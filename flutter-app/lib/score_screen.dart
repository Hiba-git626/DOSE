import 'dart:math' as math;
import 'dart:ui' show FontFeature;

import 'package:material_ui/material_ui.dart';

import 'api_client.dart';
import 'app_session.dart';
import 'app_theme.dart';
import 'atlas_widgets.dart';
import 'l10n/app_localizations.dart';

class _BandStyle {
  const _BandStyle(this.background, this.foreground);

  final Color background;
  final Color foreground;
}

_BandStyle _bandStyle(String band) => switch (band) {
      'VERY_LOW' => const _BandStyle(Color(0xFFD7ECEC), Color(0xFF0C5E66)),
      'LOW' => const _BandStyle(Color(0xFFD6F2EC), Color(0xFF0B6C60)),
      'MODERATE' => const _BandStyle(Color(0xFFFDF0C4), Color(0xFF7A5A00)),
      'HIGH' => const _BandStyle(Color(0xFFFFE3CF), Color(0xFF9A4A12)),
      _ => const _BandStyle(Color(0xFFFFDCD3), Color(0xFFA1301A)),
    };

String _bandLabel(AppLocalizations l10n, String band) => switch (band) {
      'VERY_LOW' => l10n.bandVeryLow,
      'LOW' => l10n.bandLow,
      'MODERATE' => l10n.bandModerate,
      'HIGH' => l10n.bandHigh,
      _ => l10n.bandVeryHigh,
    };

String _entryLabel(AppLocalizations l10n, String entry) => switch (entry) {
      'brushing_frequency' => l10n.entryBrushing,
      'sugar_intake_score' => l10n.entrySugar,
      'flossing_habit' => l10n.entryFlossing,
      'last_dental_visit' => l10n.entryVisit,
      'family_health_history' => l10n.entryFamily,
      'streak_count' => l10n.entryStreak,
      'days_since_last_habit' => l10n.entryLastHabit,
      'age' => l10n.entryAge,
      _ => entry,
    };

String _tipText(AppLocalizations l10n, Contribution advice) => switch (advice.entry) {
      'brushing_frequency' => l10n.tipBrushing(advice.points),
      'sugar_intake_score' => l10n.tipSugar(advice.points),
      'flossing_habit' => l10n.tipFlossing(advice.points),
      'last_dental_visit' => l10n.tipVisit(advice.points),
      'streak_count' => l10n.tipStreak(advice.points),
      'days_since_last_habit' => l10n.tipLastHabit(advice.points),
      _ => l10n.tipNone,
    };

/// Met en gras le premier nombre du texte (les points gagnables).
InlineSpan _withBoldNumber(String text, TextStyle? style, TextStyle? boldStyle) {
  final match = RegExp(r'\d+').firstMatch(text);
  if (match == null) {
    return TextSpan(text: text, style: style);
  }
  return TextSpan(
    style: style,
    children: [
      TextSpan(text: text.substring(0, match.start)),
      TextSpan(text: match.group(0), style: boldStyle),
      TextSpan(text: text.substring(match.end)),
    ],
  );
}

/// E04 : le score, sa bande, les trois plus gros contributeurs et le conseil.
class ScoreScreen extends StatelessWidget {
  const ScoreScreen({super.key, required this.result});

  final ScoreResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    final band = _bandStyle(result.band);
    final bandName = _bandLabel(l10n, result.band);
    final advice = result.advice;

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
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 16),
                          Text(
                            arabic ? l10n.scoreEyebrow : l10n.scoreEyebrow.toUpperCase(),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: AppColors.forest,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              letterSpacing: arabic ? 0 : 1.8,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Semantics(
                            label: l10n.gaugeSemantics(result.score, bandName),
                            child: ExcludeSemantics(child: _Gauge(score: result.score)),
                          ),
                          const SizedBox(height: 10),
                          Center(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                              decoration: BoxDecoration(
                                color: band.background,
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(
                                arabic ? bandName : bandName.toUpperCase(),
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: band.foreground,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                  letterSpacing: arabic ? 0 : 0.6,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            l10n.biggestPieces,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium
                                ?.copyWith(color: atlasMuted, fontSize: 16),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final item in result.topContributors)
                                _ContributionChip(
                                  label: _entryLabel(l10n, item.entry),
                                  points: item.points,
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          AtlasCard(
                            color: const Color(0xFFE2F3F0),
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                const AtlasIcon(
                                  AtlasIconKind.floss,
                                  size: 30,
                                  color: AppColors.forest,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text.rich(
                                    advice == null
                                        ? TextSpan(text: l10n.tipNone)
                                        : _withBoldNumber(
                                            _tipText(l10n, advice),
                                            null,
                                            const TextStyle(fontWeight: FontWeight.w800),
                                          ),
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontSize: 17,
                                      height: 1.3,
                                      color: AppColors.night,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            l10n.scoreDisclaimer,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall
                                ?.copyWith(fontSize: 14.5, color: atlasMuted),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(l10n.comingSoon))),
                    child: Text(l10n.seeTonightsDose),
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

class _ContributionChip extends StatelessWidget {
  const _ContributionChip({required this.label, required this.points});

  final String label;
  final int points;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 16);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: const Color(0xFFE3E8E6)),
      ),
      child: Text.rich(
        TextSpan(
          style: style,
          children: [
            TextSpan(text: '$label '),
            TextSpan(
              text: '+$points',
              style: const TextStyle(
                color: Color(0xFFC4471F),
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Jauge de l'atlas : arc de 5 bandes, aiguille, et le score en gros juste dessous.
class _Gauge extends StatelessWidget {
  const _Gauge({required this.score});

  final int score;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final gaugeHeight = width * 112 / 200;
        const numberSize = 72.0;
        final overlap = gaugeHeight * 0.245;
        return SizedBox(
          width: width,
          height: gaugeHeight - overlap + numberSize,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: gaugeHeight,
                child: CustomPaint(painter: _GaugePainter(score)),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: gaugeHeight - overlap,
                child: Center(
                  child: Text(
                    '$score',
                    style: textTheme.displayLarge?.copyWith(
                      fontSize: numberSize,
                      height: 1,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Segment {
  const _Segment(this.start, this.end, this.color);

  final double start;
  final double end;
  final Color color;
}

class _GaugePainter extends CustomPainter {
  _GaugePainter(this.score);

  final int score;

  static const _segments = [
    _Segment(0, 20, Color(0xFF0C5E66)),
    _Segment(20, 40, Color(0xFF2EAB9B)),
    _Segment(40, 60, Color(0xFFF6C752)),
    _Segment(60, 80, Color(0xFFFF9A52)),
    _Segment(80, 100, Color(0xFFFF6F4F)),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    // Grille de l'atlas : 200 x 112, centre de l'arc en (100, 100), rayon 78.
    canvas.scale(size.width / 200);
    final rect = Rect.fromCircle(center: const Offset(100, 100), radius: 78);

    for (final segment in _segments) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 16
        ..color = segment.color;
      // Chaque bande laisse 0,6 % de vide de chaque côté (les petits espaces de l'atlas).
      final start = math.pi + math.pi * (segment.start + 0.6) / 100;
      final sweep = math.pi * (segment.end - segment.start - 1.2) / 100;
      canvas.drawArc(rect, start, sweep, false, paint);
    }

    _label(canvas, '0', const Offset(16, 102));
    _label(canvas, '100', const Offset(174, 102));

    // Aiguille : 1,8° par point, de la gauche (0) à la droite (100).
    final clamped = math.min(100, math.max(0, score));
    canvas.save();
    canvas.translate(100, 100);
    canvas.rotate(clamped * 1.8 * math.pi / 180);
    canvas.drawLine(
      Offset.zero,
      const Offset(-60, 0),
      Paint()
        ..color = AppColors.night
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
    canvas.drawCircle(const Offset(100, 100), 7, Paint()..color = AppColors.night);
    canvas.drawCircle(const Offset(100, 100), 2.5, Paint()..color = AppColors.gold);
  }

  void _label(Canvas canvas, String text, Offset offset) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(fontSize: 9, color: atlasMuted),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _GaugePainter oldDelegate) => oldDelegate.score != score;
}

/// Charge le dernier score depuis le serveur (après une reconnexion), puis l'affiche.
class LatestScoreScreen extends StatefulWidget {
  const LatestScoreScreen({super.key});

  @override
  State<LatestScoreScreen> createState() => _LatestScoreScreenState();
}

class _LatestScoreScreenState extends State<LatestScoreScreen> {
  late Future<ScoreResult> _future = _load();

  Future<ScoreResult> _load() async {
    final token = AppSession.instance.token;
    if (token == null) {
      throw const ApiException(401, 'INVALID_CREDENTIALS', 'No token');
    }
    return AppSession.instance.api.latestScore(token);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FutureBuilder<ScoreResult>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return ScoreScreen(result: snapshot.data!);
        }
        if (snapshot.hasError) {
          final error = snapshot.error;
          final message = error is ApiException && error.code == 'INVALID_CREDENTIALS'
              ? l10n.sessionExpired
              : (error is ApiException && error.code == 'NETWORK_ERROR'
                  ? l10n.loginErrorNetwork
                  : l10n.loginErrorGeneric);
          return Scaffold(
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Row(children: [BackCircle(), Spacer()]),
                    const SizedBox(height: 24),
                    ErrorBanner(message),
                    const Spacer(),
                    FilledButton(
                      onPressed: () => setState(() => _future = _load()),
                      child: Text(l10n.checkAgain),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      },
    );
  }
}