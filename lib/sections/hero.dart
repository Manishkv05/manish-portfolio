import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../core/data.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

class HeroSection extends StatefulWidget {
  final VoidCallback onWork;
  final VoidCallback onContact;
  const HeroSection({super.key, required this.onWork, required this.onContact});

  @override
  State<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<HeroSection>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final _frame = ValueNotifier<int>(0);
  Offset _ptrTarget = Offset.zero; // pixels, hero-local
  Offset _ptr = Offset.zero;
  Offset _norm = Offset.zero; // -1..1, smoothed
  Size _size = Size.zero;
  double _t = 0;
  ScrollPosition? _pos;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((d) {
      _t = d.inMicroseconds / 1e6;
      _ptr = Offset.lerp(_ptr, _ptrTarget, 0.08)!;
      if (_size.width > 0) {
        _norm = Offset(
          (_ptr.dx / _size.width) * 2 - 1,
          (_ptr.dy / _size.height) * 2 - 1,
        );
      }
      _frame.value++;
    })..start();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final p = Scrollable.maybeOf(context)?.position;
    if (p != _pos) {
      _pos?.removeListener(_onScroll);
      _pos = p;
      _pos?.addListener(_onScroll);
    }
  }

  // Don't burn frames animating a hero nobody can see.
  void _onScroll() {
    final off = _pos?.pixels ?? 0;
    final hide = off > _size.height * 1.05;
    if (hide && _ticker.isActive) {
      _ticker.stop();
    } else if (!hide && !_ticker.isActive) {
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _pos?.removeListener(_onScroll);
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.sizeOf(context);
    final desktop = Responsive.isDesktop(context);
    final g = Responsive.gutter(context);
    final minH = math.max(mq.height, desktop ? 760.0 : 0.0);

    return MouseRegion(
      onHover: (e) {
        _ptrTarget = e.localPosition;
      },
      child: LayoutBuilder(
        builder: (context, c) {
          return ConstrainedBox(
            constraints: BoxConstraints(minHeight: minH),
            child: Stack(
              children: [
                // Cursor spotlight
                Positioned.fill(
                  child: IgnorePointer(
                    child: RepaintBoundary(
                      child: AnimatedBuilder(
                        animation: _frame,
                        builder: (context, _) =>
                            CustomPaint(painter: _SpotlightPainter(_ptr)),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(g, desktop ? 130 : 112, g, 64),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: kMaxContent),
                      child: Builder(
                        builder: (context) {
                          _size = Size(c.maxWidth, minH);
                          return desktop
                              ? _desktop(context)
                              : _stacked(context);
                        },
                      ),
                    ),
                  ),
                ),
                const Positioned(
                  left: 0,
                  right: 0,
                  bottom: 22,
                  child: _ScrollCue(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _desktop(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(flex: 6, child: _copy(context)),
        const SizedBox(width: 40),
        Expanded(flex: 5, child: Center(child: _portrait(context))),
      ],
    );
  }

  Widget _stacked(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _copy(context),
        const SizedBox(height: 56),
        Center(child: _portrait(context)),
      ],
    );
  }

  Widget _portrait(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final width = Responsive.pick(
      context,
      mobile: math.min(w - 80, 340.0),
      tablet: 400.0,
      desktop: 470.0,
    );
    return HeroPortrait(
      width: width,
      frame: _frame,
      pointer: () => _norm,
      time: () => _t,
    );
  }

  Widget _copy(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final nameSize = Responsive.pick(
      context,
      mobile: math.min((w - 44) / 3.6, 88.0),
      tablet: 128.0,
      desktop: 156.0,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _StatusChip(),
        SizedBox(height: nameSize * 0.28),
        LetterReveal(
          text: Profile.firstName,
          style: AppText.display(
            nameSize,
            weight: 700,
            height: 0.92,
            spacing: -0.045,
          ),
          delay: const Duration(milliseconds: 250),
        ),
        LetterReveal(
          text: 'K V',
          style: AppText.serif(nameSize * 1.04, height: 0.95),
          gradient: AppColors.gradient,
          delay: const Duration(milliseconds: 650),
        ),
        SizedBox(height: nameSize * 0.2),
        const _RoleTicker(),
        const SizedBox(height: 24),
        _FadeIn(
          delay: const Duration(milliseconds: 1300),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Text(
              Profile.lede,
              style: AppText.body(
                Responsive.pick(context, mobile: 16.5, desktop: 19.0),
              ),
            ),
          ),
        ),
        const SizedBox(height: 36),
        _FadeIn(
          delay: const Duration(milliseconds: 1500),
          child: Wrap(
            spacing: 14,
            runSpacing: 14,
            children: [
              AppButton(
                label: 'See my work',
                icon: Icons.south_rounded,
                onTap: widget.onWork,
              ),
              AppButton(
                label: 'Résumé',
                icon: Icons.download_rounded,
                kind: BtnKind.ghost,
                onTap: () => openUrl(Profile.resumePath),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ───────────────────────── pieces ─────────────────────────

class _FadeIn extends StatelessWidget {
  final Widget child;
  final Duration delay;
  const _FadeIn({required this.child, required this.delay});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 900) + delay,
      curve: Interval(
        delay.inMilliseconds / (900 + delay.inMilliseconds),
        1,
        curve: Curves.easeOutCubic,
      ),
      builder: (context, v, child) => Opacity(
        opacity: v,
        child: Transform.translate(
          offset: Offset(0, (1 - v) * 24),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// Each glyph rises out of a mask, staggered.
class LetterReveal extends StatefulWidget {
  final String text;
  final TextStyle style;
  final Duration delay;
  final Gradient? gradient;
  const LetterReveal({
    super.key,
    required this.text,
    required this.style,
    this.delay = Duration.zero,
    this.gradient,
  });

  @override
  State<LetterReveal> createState() => _LetterRevealState();
}

class _LetterRevealState extends State<LetterReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void initState() {
    super.initState();
    Future.delayed(widget.delay, () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chars = widget.text.characters.toList();
    final fs = widget.style.fontSize ?? 100;
    Widget row = AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < chars.length; i++)
              ClipRect(
                child: Padding(
                  padding: EdgeInsets.only(bottom: fs * 0.12, top: fs * 0.04),
                  child: Transform.translate(
                    offset: Offset(
                      0,
                      (1 -
                              Curves.easeOutCubic.transform(
                                ((_c.value * 1.6 - i * 0.12) / 0.6).clamp(
                                  0.0,
                                  1.0,
                                ),
                              )) *
                          fs *
                          1.2,
                    ),
                    child: Text(
                      chars[i],
                      style: widget.style.copyWith(
                        color: widget.gradient != null ? Colors.white : null,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
    if (widget.gradient != null) {
      row = ShaderMask(
        blendMode: BlendMode.srcIn,
        shaderCallback: (r) => widget.gradient!.createShader(r),
        child: row,
      );
    }
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Transform.translate(offset: Offset(0, -fs * 0.08), child: row),
    );
  }
}

/// Pulsing dot · location · live IST clock.
class _StatusChip extends StatefulWidget {
  const _StatusChip();

  @override
  State<_StatusChip> createState() => _StatusChipState();
}

class _StatusChipState extends State<_StatusChip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat();
  Timer? _timer;
  String _time = '';

  void _tick() {
    final ist = DateTime.now().toUtc().add(
      const Duration(hours: 5, minutes: 30),
    );
    final hh = ist.hour.toString().padLeft(2, '0');
    final mm = ist.minute.toString().padLeft(2, '0');
    final next = '$hh:$mm';
    if (next != _time && mounted) setState(() => _time = next);
  }

  @override
  void initState() {
    super.initState();
    _tick();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _tick());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _FadeIn(
      delay: const Duration(milliseconds: 100),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 10, 18, 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(100),
          color: Colors.white.withValues(alpha: 0.04),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: AnimatedBuilder(
                animation: _pulse,
                builder: (context, _) =>
                    CustomPaint(painter: _PulsePainter(_pulse.value)),
              ),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                'MANGALORE, INDIA  ·  $_time IST',
                style: AppText.mono(11.5, color: AppColors.text, spacing: 0.1),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PulsePainter extends CustomPainter {
  final double t;
  _PulsePainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    canvas.drawCircle(
      c,
      size.width / 2 * (0.4 + t * 0.6),
      Paint()..color = AppColors.teal.withValues(alpha: (1 - t) * 0.55),
    );
    canvas.drawCircle(c, 4, Paint()..color = AppColors.teal);
  }

  @override
  bool shouldRepaint(covariant _PulsePainter old) => old.t != t;
}

/// "> Flutter Developer▍" typing loop.
class _RoleTicker extends StatefulWidget {
  const _RoleTicker();

  @override
  State<_RoleTicker> createState() => _RoleTickerState();
}

class _RoleTickerState extends State<_RoleTicker> {
  Timer? _timer;
  int _role = 0;
  int _chars = 0;
  bool _deleting = false;
  int _hold = 0;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1100), () {
      if (!mounted) return;
      _started = true;
      _timer = Timer.periodic(const Duration(milliseconds: 55), (_) => _step());
    });
  }

  void _step() {
    final full = Profile.roles[_role];
    setState(() {
      if (_hold > 0) {
        _hold--;
        return;
      }
      if (!_deleting) {
        if (_chars < full.length) {
          _chars++;
        } else {
          _hold = 38;
          _deleting = true;
        }
      } else {
        if (_chars > 0) {
          _chars--;
        } else {
          _deleting = false;
          _role = (_role + 1) % Profile.roles.length;
          _hold = 6;
        }
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = Responsive.pick(context, mobile: 15.5, desktop: 22.0);
    final text = _started ? Profile.roles[_role].substring(0, _chars) : '';
    final blink = (DateTime.now().millisecondsSinceEpoch ~/ 500).isEven;
    return SizedBox(
      height: size * 1.8,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '>',
            style: AppText.mono(size, color: AppColors.teal, weight: 700),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.clip,
              softWrap: false,
              style: AppText.mono(
                size,
                color: AppColors.text,
                weight: 500,
                spacing: 0.02,
              ),
            ),
          ),
          Container(
            width: size * 0.55,
            height: size * 1.1,
            margin: const EdgeInsets.only(left: 4),
            color: AppColors.teal.withValues(alpha: blink ? 1 : 0.15),
          ),
        ],
      ),
    );
  }
}

class _ScrollCue extends StatefulWidget {
  const _ScrollCue();

  @override
  State<_ScrollCue> createState() => _ScrollCueState();
}

class _ScrollCueState extends State<_ScrollCue>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'SCROLL',
            style: AppText.mono(10, color: AppColors.textFaint, spacing: 0.3),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: 1.5,
            height: 40,
            child: AnimatedBuilder(
              animation: _c,
              builder: (context, _) =>
                  CustomPaint(painter: _CuePainter(_c.value)),
            ),
          ),
        ],
      ),
    );
  }
}

class _CuePainter extends CustomPainter {
  final double t;
  _CuePainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.line);
    final h = size.height * 0.45;
    final y = (size.height + h) * t - h;
    final r = Rect.fromLTWH(
      0,
      y.clamp(0, size.height),
      size.width,
      (y + h).clamp(0, size.height) - y.clamp(0, size.height),
    );
    canvas.drawRect(r, Paint()..color = AppColors.teal);
  }

  @override
  bool shouldRepaint(covariant _CuePainter old) => old.t != t;
}

class _SpotlightPainter extends CustomPainter {
  final Offset p;
  _SpotlightPainter(this.p);

  @override
  void paint(Canvas canvas, Size size) {
    if (p == Offset.zero) return;
    canvas.drawCircle(
      p,
      360,
      Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.teal.withValues(alpha: 0.10),
            AppColors.teal.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: p, radius: 360)),
    );
  }

  @override
  bool shouldRepaint(covariant _SpotlightPainter old) => old.p != p;
}

// ───────────────────────── portrait ─────────────────────────

class HeroPortrait extends StatelessWidget {
  final double width;
  final Listenable frame;
  final Offset Function() pointer;
  final double Function() time;
  const HeroPortrait({
    super.key,
    required this.width,
    required this.frame,
    required this.pointer,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    final height = width * 1.2;
    final pad = width * 0.16;
    return _FadeIn(
      delay: const Duration(milliseconds: 500),
      child: SizedBox(
        width: width + pad * 2,
        height: height + pad * 2,
        child: AnimatedBuilder(
          animation: frame,
          builder: (context, _) {
            final p = pointer();
            final t = time();
            double bob(double phase, double amp) =>
                math.sin(t * 1.3 + phase) * amp;
            return Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                // glow
                Container(
                  width: width * 1.05,
                  height: width * 1.05,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.teal.withValues(alpha: 0.28),
                        AppColors.blue.withValues(alpha: 0.10),
                        Colors.transparent,
                      ],
                      stops: const [0, 0.5, 1],
                    ),
                  ),
                ),
                // orbit rings
                Positioned.fill(
                  child: CustomPaint(painter: _OrbitPainter(t, width)),
                ),
                // tilting arch
                Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.0012)
                    ..rotateX(-p.dy * 0.07)
                    ..rotateY(p.dx * 0.10),
                  child: _Arch(width: width, height: height, shift: p),
                ),
                // floating chips
                Positioned(
                  left: 0,
                  top: pad + height * 0.18 + bob(0, 7),
                  child: const _FloatChip(
                    'Flutter',
                    Icons.flutter_dash_rounded,
                    AppColors.blue,
                  ),
                ),
                Positioned(
                  right: 0,
                  top: pad + height * 0.42 + bob(2, 8),
                  child: const _FloatChip(
                    'Offline-first',
                    Icons.cloud_off_rounded,
                    AppColors.teal,
                  ),
                ),
                Positioned(
                  left: pad * 0.4,
                  bottom: pad + height * 0.1 + bob(4, 6),
                  child: const _FloatChip(
                    '3+ yrs',
                    Icons.bolt_rounded,
                    AppColors.amber,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Arch extends StatelessWidget {
  final double width;
  final double height;
  final Offset shift;
  const _Arch({required this.width, required this.height, required this.shift});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.only(
      topLeft: Radius.circular(width / 2),
      topRight: Radius.circular(width / 2),
      bottomLeft: const Radius.circular(40),
      bottomRight: const Radius.circular(40),
    );
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: AppColors.lineStrong),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF123A44), Color(0xFF0C1626), Color(0xFF0A1020)],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.teal.withValues(alpha: 0.18),
            blurRadius: 80,
            spreadRadius: -10,
            offset: const Offset(0, 40),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Soft rings inside the arch
            CustomPaint(painter: _ArchRingsPainter()),
            // Portrait, nudged opposite to the cursor for depth.
            Transform.translate(
              offset: Offset(-shift.dx * 10, -shift.dy * 6),
              child: Transform.scale(
                scale: 1.05,
                alignment: Alignment.bottomCenter,
                child: Image.asset(
                  'assets/images/portrait.png',
                  fit: BoxFit.cover,
                  alignment: Alignment.bottomCenter,
                  filterQuality: FilterQuality.high,
                ),
              ),
            ),
            // Bottom fade so the shirt melts into the card.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: height * 0.22,
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x000A1020), Color(0xCC0A1020)],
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

class _ArchRingsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height * 0.62);
    for (var i = 1; i <= 4; i++) {
      canvas.drawCircle(
        c,
        size.width * 0.22 * i,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = Colors.white.withValues(alpha: 0.05),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class _OrbitPainter extends CustomPainter {
  final double t;
  final double w;
  _OrbitPainter(this.t, this.w);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final rx = w * 0.66;
    final ry = w * 0.80;

    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(t * 0.12);
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = AppColors.teal.withValues(alpha: 0.35);
    final rect = Rect.fromCenter(
      center: Offset.zero,
      width: rx * 2,
      height: ry * 2,
    );
    const n = 48;
    for (var i = 0; i < n; i++) {
      canvas.drawArc(
        rect,
        i * (math.pi * 2 / n),
        math.pi * 2 / n * 0.45,
        false,
        ring,
      );
    }
    // orbiting dots
    for (var k = 0; k < 3; k++) {
      final a = t * 0.5 + k * (math.pi * 2 / 3);
      final pt = Offset(math.cos(a) * rx, math.sin(a) * ry);
      final col = [AppColors.teal, AppColors.blue, AppColors.amber][k];
      canvas.drawCircle(pt, 14, Paint()..color = col.withValues(alpha: 0.18));
      canvas.drawCircle(pt, 4.5, Paint()..color = col);
    }
    canvas.restore();

    // counter-rotating thin ring
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(-t * 0.08);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: rx * 2.18, height: ry * 2.1),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Colors.white.withValues(alpha: 0.06),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _OrbitPainter old) => old.t != t;
}

class _FloatChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  const _FloatChip(this.label, this.icon, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 9, 16, 9),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(100),
        color: AppColors.surface.withValues(alpha: 0.92),
        border: Border.all(color: color.withValues(alpha: 0.4)),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.2),
            blurRadius: 30,
            offset: const Offset(0, 10),
            spreadRadius: -8,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.18),
            ),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(width: 10),
          Text(
            label,
            style: AppText.body(
              13.5,
              color: AppColors.text,
              weight: 600,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}
