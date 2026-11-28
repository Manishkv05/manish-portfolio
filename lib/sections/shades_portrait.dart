import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';

/// The cut-out portrait with sunglasses that drop onto the face.
/// Tap to take them off / put them back on.
///
/// All glasses coordinates are in the source photo's 1254×1254 space, so they
/// stay glued to the eyes at any size. If the photo changes, retune
/// [SunglassesPainter].
class ShadesPortrait extends StatefulWidget {
  final double size;

  /// Pointer position, -1..1 on both axes; moves the lens reflection.
  final Offset pointer;
  final Duration delay;
  const ShadesPortrait({
    super.key,
    required this.size,
    this.pointer = Offset.zero,
    this.delay = const Duration(milliseconds: 1500),
  });

  @override
  State<ShadesPortrait> createState() => _ShadesPortraitState();
}

class _ShadesPortraitState extends State<ShadesPortrait>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
    reverseDuration: const Duration(milliseconds: 500),
  );
  bool _on = true;

  @override
  void initState() {
    super.initState();
    Future.delayed(widget.delay, () {
      if (mounted && _on) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _toggle() {
    _on = !_on;
    _on ? _c.forward() : _c.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: _toggle,
        child: SizedBox.square(
          dimension: widget.size,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Fade the bottom and sides of the shirt into the page, so the
              // photo's own edges never show.
              ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (r) => const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.white, Colors.white, Colors.transparent],
                  stops: [0, 0.76, 1],
                ).createShader(r),
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (r) => const LinearGradient(
                    colors: [
                      Colors.transparent,
                      Colors.white,
                      Colors.white,
                      Colors.transparent,
                    ],
                    stops: [0, 0.14, 0.86, 1],
                  ).createShader(r),
                  child: Image.asset(
                    'assets/images/hero.png',
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                  ),
                ),
              ),
              AnimatedBuilder(
                animation: _c,
                builder: (context, _) => CustomPaint(
                  painter: SunglassesPainter(
                    progress: _c.value,
                    look: widget.pointer,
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

class SunglassesPainter extends CustomPainter {
  final double progress; // 0 = gone, 1 = on the face
  final Offset look;
  SunglassesPainter({required this.progress, this.look = Offset.zero});

  // Photo-space anchors.
  static const _leftEye = Offset(529, 449);
  static const _rightEye = Offset(709, 443);
  static const _leftEar = Offset(417, 456);
  static const _rightEar = Offset(813, 446);
  static const _w = 154.0;
  static const _h = 100.0;

  Path _lens(Offset c, {required bool mirror}) {
    final m = mirror ? -1.0 : 1.0;
    Offset p(double x, double y) => c + Offset(x * _w * m, y * _h);
    final path = Path()..moveTo(p(-0.47, -0.40).dx, p(-0.47, -0.40).dy);
    void quad(Offset a, Offset b) =>
        path.quadraticBezierTo(a.dx, a.dy, b.dx, b.dy);
    void cubic(Offset a, Offset b, Offset d) =>
        path.cubicTo(a.dx, a.dy, b.dx, b.dy, d.dx, d.dy);
    quad(p(0.0, -0.56), p(0.43, -0.40));
    cubic(p(0.52, -0.32), p(0.46, 0.30), p(0.20, 0.47));
    quad(p(-0.04, 0.58), p(-0.27, 0.46));
    cubic(p(-0.49, 0.30), p(-0.52, -0.22), p(-0.47, -0.40));
    return path..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final s = size.width / 1254;
    final t = Curves.easeOutBack.transform(progress.clamp(0.0, 1.0));
    final opacity = (progress * 3).clamp(0.0, 1.0);

    canvas.save();
    canvas.scale(s);
    // Drop from above with a little swing.
    const pivot = Offset(619, 446);
    canvas.translate(pivot.dx, pivot.dy - (1 - t) * 330);
    canvas.rotate((1 - t) * -0.35);
    canvas.translate(-pivot.dx, -pivot.dy);
    canvas.saveLayer(
      null,
      Paint()..color = Colors.white.withValues(alpha: opacity),
    );

    final left = _lens(_leftEye, mirror: false);
    final right = _lens(_rightEye, mirror: true);

    // Soft shadow on the face.
    final shadow = Paint()
      ..color = Colors.black.withValues(alpha: 0.30 * progress)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawPath(left.shift(const Offset(2, 12)), shadow);
    canvas.drawPath(right.shift(const Offset(2, 12)), shadow);

    final frame = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF0B0C10);

    // Temples to the ears.
    canvas.drawLine(
      _leftEye + const Offset(-_w * 0.45, -_h * 0.30),
      _leftEar,
      frame..strokeWidth = 10,
    );
    canvas.drawLine(
      _rightEye + const Offset(_w * 0.45, -_h * 0.30),
      _rightEar,
      frame..strokeWidth = 10,
    );

    // Bridge.
    final a = _leftEye + const Offset(_w * 0.42, -_h * 0.24);
    final b = _rightEye + const Offset(-_w * 0.42, -_h * 0.24);
    canvas.drawPath(
      Path()
        ..moveTo(a.dx, a.dy)
        ..quadraticBezierTo((a.dx + b.dx) / 2, a.dy - 22, b.dx, b.dy),
      frame..strokeWidth = 8,
    );

    for (final lens in [left, right]) {
      final r = lens.getBounds();
      // Tinted glass.
      canvas.drawPath(
        lens,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFC05070B), Color(0xF50C1A22), Color(0xE6174A52)],
            stops: [0, 0.55, 1],
          ).createShader(r),
      );
      // Reflections that slide with the cursor.
      canvas.save();
      canvas.clipPath(lens);
      final x = r.left + r.width * (0.34 + look.dx * 0.22);
      final streak = Paint()
        ..color = Colors.white.withValues(alpha: 0.20)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
      Path band(double dx, double width) => Path()
        ..moveTo(x + dx, r.top - 10)
        ..lineTo(x + dx + width, r.top - 10)
        ..lineTo(x + dx + width - 46, r.bottom + 10)
        ..lineTo(x + dx - 46, r.bottom + 10)
        ..close();
      canvas.drawPath(band(0, 22), streak);
      canvas.drawPath(band(34, 7), streak);
      final glow = Offset(
        r.left + r.width * (0.68 + look.dx * 0.1),
        r.top + r.height * (0.72 + look.dy * 0.08),
      );
      canvas.drawCircle(
        glow,
        34,
        Paint()
          ..color = AppColors.teal.withValues(alpha: 0.30)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
      );
      canvas.restore();

      // Frame with a thin top highlight.
      canvas.drawPath(lens, frame..strokeWidth = 8);
      canvas.save();
      canvas.clipRect(
        Rect.fromLTWH(r.left - 6, r.top - 6, r.width + 12, r.height * 0.32),
      );
      canvas.drawPath(
        lens,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = Colors.white.withValues(alpha: 0.45),
      );
      canvas.restore();
    }

    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant SunglassesPainter old) =>
      old.progress != progress || old.look != look;
}
