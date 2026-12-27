import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';

/// Texte secondaire de l'atlas.
const Color atlasMuted = Color(0xFF4F5F63);

enum AtlasIconKind { chevron, check, close, lock, floss }

/// Icônes de l'atlas, tracées avec les mêmes chemins (grille 24 x 24).
class AtlasIcon extends StatelessWidget {
  const AtlasIcon(
    this.kind, {
    super.key,
    this.size = 20,
    this.color,
    this.mirrorInRtl = false,
  });

  final AtlasIconKind kind;
  final double size;
  final Color? color;

  /// Vrai pour les flèches : elles se retournent en arabe.
  final bool mirrorInRtl;

  @override
  Widget build(BuildContext context) {
    final resolved = color ?? Theme.of(context).colorScheme.onSurface;
    final flip = mirrorInRtl && Directionality.of(context) == TextDirection.rtl;
    Widget icon = CustomPaint(
      size: Size.square(size),
      painter: _AtlasIconPainter(kind, resolved),
    );
    if (flip) {
      icon = Transform.flip(flipX: true, child: icon);
    }
    return ExcludeSemantics(child: icon);
  }
}

class _AtlasIconPainter extends CustomPainter {
  _AtlasIconPainter(this.kind, this.color);

  final AtlasIconKind kind;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    switch (kind) {
      case AtlasIconKind.chevron:
        canvas.drawPath(
          Path()
            ..moveTo(15, 6)
            ..lineTo(9, 12)
            ..lineTo(15, 18),
          paint,
        );
      case AtlasIconKind.check:
        canvas.drawPath(
          Path()
            ..moveTo(5, 12.5)
            ..lineTo(9.5, 17)
            ..lineTo(19, 7.5),
          paint,
        );
      case AtlasIconKind.close:
        canvas.drawPath(
          Path()
            ..moveTo(6.5, 6.5)
            ..lineTo(17.5, 17.5)
            ..moveTo(17.5, 6.5)
            ..lineTo(6.5, 17.5),
          paint,
        );
      case AtlasIconKind.lock:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(5, 11, 14, 10),
            const Radius.circular(2.5),
          ),
          paint,
        );
              case AtlasIconKind.floss:
        canvas.drawPath(
          Path()
            ..moveTo(4, 20)
            ..cubicTo(8, 19, 9, 15, 12, 12)
            ..cubicTo(15, 9, 19, 9, 20, 4),
          paint,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(2.5, 17, 5, 5),
            const Radius.circular(1.5),
          ),
          paint,
        );
        canvas.drawPath(
          Path()
            ..moveTo(8, 11)
            ..lineTo(8, 8)
            ..arcTo(
              Rect.fromCircle(center: const Offset(12, 8), radius: 4),
              math.pi,
              math.pi,
              false,
            )
            ..lineTo(16, 11),
          paint,
        );
    }
  }

  @override
  bool shouldRepaint(covariant _AtlasIconPainter oldDelegate) =>
      oldDelegate.kind != kind || oldDelegate.color != color;
}

/// Bouton retour rond (en haut à gauche des écrans clairs).
class BackCircle extends StatelessWidget {
  const BackCircle({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: MaterialLocalizations.of(context).backButtonTooltip,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed ?? () => Navigator.of(context).maybePop(),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            border: Border.all(color: const Color(0xFFE3E8E6)),
          ),
          child: const Center(
            child: AtlasIcon(
              AtlasIconKind.chevron,
              size: 22,
              color: AppColors.night,
              mirrorInRtl: true,
            ),
          ),
        ),
      ),
    );
  }
}

/// Pastille « Step 1 of 2 » ou « 1 of 8 ».
class StepPill extends StatelessWidget {
  const StepPill(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFE2F3F0),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: AppColors.forest,
              fontWeight: FontWeight.w700,
              fontSize: 14.5,
            ),
      ),
    );
  }
}

/// Carte blanche arrondie des écrans clairs.
class AtlasCard extends StatelessWidget {
  const AtlasCard({
    super.key,
    required this.child,
    this.color = Colors.white,
    this.padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
  });

  final Widget child;
  final Color color;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE6ECEA)),
      ),
      child: child,
    );
  }
}

/// Encadré d'erreur, annoncé par les lecteurs d'écran.
class ErrorBanner extends StatelessWidget {
  const ErrorBanner(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFFFEDE8),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFF2C4B8)),
        ),
        child: Text(
          message,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.brick,
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
        ),
      ),
    );
  }
}

/// Petit rond de chargement à l'intérieur d'un bouton.
class ButtonSpinner extends StatelessWidget {
  const ButtonSpinner({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 22,
      height: 22,
      child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.paper),
    );
  }
}