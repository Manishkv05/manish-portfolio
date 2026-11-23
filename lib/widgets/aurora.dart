import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';

/// Slow drifting colour blobs + a faint dot grid, fixed behind the page.
class AuroraBackground extends StatefulWidget {
  const AuroraBackground({super.key});

  @override
  State<AuroraBackground> createState() => _AuroraBackgroundState();
}

class _AuroraBackgroundState extends State<AuroraBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 40),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          const ColoredBox(color: AppColors.bg),
          RepaintBoundary(
            child: CustomPaint(painter: _BlobPainter(_c), size: Size.infinite),
          ),
          const RepaintBoundary(
            child: CustomPaint(painter: _GridPainter(), size: Size.infinite),
          ),
        ],
      ),
    );
  }
}

class _BlobPainter extends CustomPainter {
  final Animation<double> t;
  _BlobPainter(this.t) : super(repaint: t);

  @override
  void paint(Canvas canvas, Size size) {
    final a = t.value * math.pi * 2;
    void blob(
      Color color,
      double fx,
      double fy,
      double ax,
      double ay,
      double r,
      double phase,
      double alpha,
    ) {
      final cx = size.width * (fx + ax * math.sin(a + phase));
      final cy = size.height * (fy + ay * math.cos(a * 1.0 + phase * 1.3));
      final radius = size.shortestSide * r + size.longestSide * 0.12;
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: alpha),
            color.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: radius));
      canvas.drawCircle(Offset(cx, cy), radius, paint);
    }

    blob(AppColors.teal, 0.82, 0.12, 0.06, 0.05, 0.55, 0, 0.16);
    blob(AppColors.violet, 0.10, 0.45, 0.07, 0.06, 0.55, 2.1, 0.13);
    blob(AppColors.blue, 0.65, 0.90, 0.08, 0.05, 0.6, 4.2, 0.12);
  }

  @override
  bool shouldRepaint(covariant _BlobPainter old) => false;
}

class _GridPainter extends CustomPainter {
  const _GridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const gap = 38.0;
    final p = Paint()..color = Colors.white.withValues(alpha: 0.045);
    for (double x = gap / 2; x < size.width; x += gap) {
      for (double y = gap / 2; y < size.height; y += gap) {
        canvas.drawCircle(Offset(x, y), 0.9, p);
      }
    }
    // Vignette so the grid melts away toward the edges.
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: Alignment.center,
          radius: 1.1,
          colors: [Colors.transparent, AppColors.bg.withValues(alpha: 0.85)],
          stops: const [0.35, 1.0],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant _GridPainter old) => false;
}
