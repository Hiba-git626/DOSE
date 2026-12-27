import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';

/// PLAQZOR endormi : dessin officiel de l'atlas (grille 105 x 88).
class PlaqzorSleeping extends StatelessWidget {
  const PlaqzorSleeping({super.key, this.width = 150});

  final double width;

  @override
  Widget build(BuildContext context) {
    final height = width * 88 / 105;
    return Semantics(
      label: 'PLAQZOR',
      image: true,
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(child: CustomPaint(painter: _PlaqzorPainter())),
            Positioned(
              right: -width * 0.14,
              top: -height * 0.05,
              child: Transform.rotate(
                angle: -0.21,
                child: Text(
                  'zzz',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.mint,
                        fontWeight: FontWeight.w800,
                        fontSize: width * 0.12,
                        letterSpacing: 1,
                      ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaqzorPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 105);

    void polygon(List<double> points, Color color) {
      final path = Path()..moveTo(points[0], points[1]);
      for (var i = 2; i < points.length; i += 2) {
        path.lineTo(points[i], points[i + 1]);
      }
      path.close();
      canvas.drawPath(path, Paint()..color = color);
    }

    polygon([52, 6, 76, 20, 86, 48, 70, 76, 34, 76, 20, 48, 30, 20], const Color(0xFFF6C752));
    polygon([30, 20, 20, 48, 10, 38, 17, 21], const Color(0xFFD6AE2E));
    polygon([76, 20, 96, 30, 88, 50, 86, 48], const Color(0xFFF9E27F));
    polygon([52, 6, 63, 1, 76, 20], const Color(0xFFF9E27F));

    final stroke = Paint()
      ..color = AppColors.night
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;

    // Yeux fermés, puis sourire.
    canvas.drawPath(
      Path()
        ..moveTo(36, 42)
        ..quadraticBezierTo(42, 47, 48, 42)
        ..moveTo(58, 40)
        ..quadraticBezierTo(65, 45, 72, 40),
      stroke,
    );
    canvas.drawPath(
      Path()
        ..moveTo(45, 59)
        ..quadraticBezierTo(52, 63, 59, 59),
      stroke,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}