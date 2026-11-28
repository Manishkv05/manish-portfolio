import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../core/data.dart';
import '../core/hero_ready.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import 'shades_portrait.dart';

/// Poster-style hero: a giant name behind the cut-out portrait, copy on one
/// side, highlights on the other. Layers drift with the cursor.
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
      if (_size.width > 0 && _ptr != Offset.zero) {
        _norm = Offset(
          ((_ptr.dx / _size.width) * 2 - 1).clamp(-1.0, 1.0),
          ((_ptr.dy / _size.height) * 2 - 1).clamp(-1.0, 1.0),
        );
      }
      _frame.value++;
    })..start();
  }

  bool _warmingUp = false;

  /// Waits for the portrait to load and the entrance animations to play (the
  /// small logos load meanwhile), then lets the loading screen fade out.
  Future<void> _warmUp() async {
    final entrance = Future<void>.delayed(const Duration(milliseconds: 2700));
    await Future.wait([
      precacheImage(const AssetImage('assets/images/hero.png'), context),
      entrance,
    ]);
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => notifyHeroReady());
    WidgetsBinding.instance.scheduleFrame();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_warmingUp) {
      _warmingUp = true;
      _warmUp();
    }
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

  /// Moves [child] with the cursor; positive [depth] follows it.
  Widget _parallax(double depth, Widget child) => AnimatedBuilder(
    animation: _frame,
    builder: (context, c) => Transform.translate(
      offset: Offset(_norm.dx * depth, _norm.dy * depth * 0.5),
      child: c,
    ),
    child: child,
  );

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onHover: (e) => _ptrTarget = e.localPosition,
      child: LayoutBuilder(
        builder: (context, c) {
          final vh = MediaQuery.sizeOf(context).height;
          return Stack(
            children: [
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
              if (c.maxWidth >= 1100)
                _poster(context, c.maxWidth, math.max(vh, 760))
              else
                _stacked(context, c.maxWidth),
            ],
          );
        },
      ),
    );
  }

  // ───────────────────────── desktop poster ─────────────────────────

  Widget _poster(BuildContext context, double w, double h) {
    _size = Size(w, h);
    final g = Responsive.gutter(context);
    final inner = math.min(w, kMaxContent + g * 2);
    final edge = (w - inner) / 2 + g;
    // Keep ~270px free on both sides for the copy columns.
    final ph = math.min(h * 0.84, inner - 2 * (g + 250));
    final side = (w - ph) / 2 - edge + ph * 0.04;
    final colW = side.clamp(240.0, 350.0);

    return SizedBox(
      width: w,
      height: h,
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          // giant name, behind the head
          Positioned(
            left: edge,
            right: edge,
            top: 142,
            child: _parallax(-22, _giantName(math.min(w * 0.215, h * 0.30))),
          ),
          // halo
          Positioned(
            left: (w - ph) / 2,
            bottom: ph * 0.04,
            width: ph,
            height: ph,
            child: IgnorePointer(
              child: _parallax(-8, _Halo(frame: _frame, time: () => _t)),
            ),
          ),
          // portrait
          Positioned(
            left: (w - ph) / 2,
            bottom: 0,
            width: ph,
            height: ph,
            child: _FadeIn(
              delay: const Duration(milliseconds: 350),
              child: _parallax(10, _portrait(ph)),
            ),
          ),
          // floating platform logos
          Positioned(
            right: w / 2 + ph * 0.27,
            bottom: ph * 0.61,
            child: _parallax(
              34,
              _bob(
                1.2,
                const _LogoBubble(
                  'assets/icons/apple.svg',
                  'iOS',
                  AppColors.text,
                ),
              ),
            ),
          ),
          Positioned(
            left: w / 2 + ph * 0.26,
            bottom: ph * 0.70,
            child: _parallax(
              38,
              _bob(
                3.6,
                const _LogoBubble(
                  'assets/icons/android.svg',
                  'Android',
                  Color(0xFF3DDC84),
                ),
              ),
            ),
          ),
          // floating chips
          Positioned(
            left: w / 2 + ph * 0.24,
            bottom: ph * 0.54,
            child: _parallax(
              26,
              _bob(
                0,
                const _FloatChip(
                  'Flutter',
                  Icons.flutter_dash_rounded,
                  AppColors.blue,
                  leading: FlutterLogo(size: 18),
                ),
              ),
            ),
          ),
          Positioned(
            right: w / 2 + ph * 0.25,
            bottom: ph * 0.42,
            child: _parallax(
              30,
              _bob(
                2.4,
                const _FloatChip(
                  'Offline-first',
                  Icons.cloud_off_rounded,
                  AppColors.teal,
                ),
              ),
            ),
          ),
          // top strip
          Positioned(left: edge, top: 112, child: const _StatusChip()),
          Positioned(
            right: edge,
            top: 122,
            child: _FadeIn(
              delay: const Duration(milliseconds: 300),
              child: Text(
                Profile.title.toUpperCase(),
                style: AppText.mono(
                  11.5,
                  color: AppColors.textDim,
                  spacing: 0.2,
                ),
              ),
            ),
          ),
          // left column: intro + actions
          Positioned(
            left: edge,
            bottom: 48,
            width: colW,
            child: _intro(context),
          ),
          // right column: signature + highlights
          Positioned(
            right: edge,
            bottom: 48,
            width: colW,
            child: _highlights(context),
          ),
        ],
      ),
    );
  }

  Widget _intro(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const _RoleTicker(),
        const SizedBox(height: 14),
        _FadeIn(
          delay: const Duration(milliseconds: 1200),
          child: Text(
            Profile.lede,
            style: AppText.display(
              Responsive.pick(context, mobile: 24.0, desktop: 28.0),
              weight: 600,
              height: 1.18,
              spacing: -0.02,
            ),
          ),
        ),
        const SizedBox(height: 24),
        _buttons(),
      ],
    );
  }

  Widget _buttons() => _FadeIn(
    delay: const Duration(milliseconds: 1400),
    child: Wrap(
      spacing: 12,
      runSpacing: 12,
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
        const _GithubButton(),
      ],
    ),
  );

  Widget _highlights(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        LetterReveal(
          text: 'K V',
          style: AppText.serif(104),
          gradient: AppColors.gradient,
          delay: const Duration(milliseconds: 900),
          alignment: Alignment.centerRight,
        ),
        const SizedBox(height: 18),
        _FadeIn(
          delay: const Duration(milliseconds: 1500),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: const [
              _Highlight('3+', 'years with Flutter'),
              _Highlight('2', 'apps live on Google Play'),
              _Highlight('3', 'verified certificates'),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _FadeIn(
          delay: const Duration(milliseconds: 2200),
          child: Text(
            'TAP THE SHADES',
            style: AppText.mono(10.5, color: AppColors.textFaint, spacing: 0.2),
          ),
        ),
      ],
    );
  }

  // ───────────────────────── tablet & phone ─────────────────────────

  Widget _stacked(BuildContext context, double w) {
    final g = Responsive.gutter(context);
    final ph = math.min(w, 620.0);
    _size = Size(w, ph + 560);
    return Padding(
      padding: const EdgeInsets.only(top: 108, bottom: 56),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: g),
            child: const Align(
              alignment: Alignment.centerLeft,
              child: _StatusChip(),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: w,
            height: ph * 1.02,
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                Positioned(
                  left: g,
                  right: g,
                  top: ph * 0.02,
                  child: _giantName(ph * 0.34),
                ),
                SizedBox.square(
                  dimension: ph * 0.94,
                  child: _FadeIn(
                    delay: const Duration(milliseconds: 350),
                    child: _portrait(ph * 0.94),
                  ),
                ),
                Positioned(
                  right: g,
                  top: ph * 0.62,
                  child: _bob(
                    0,
                    const _FloatChip(
                      'Flutter',
                      Icons.flutter_dash_rounded,
                      AppColors.blue,
                      leading: FlutterLogo(size: 18),
                    ),
                  ),
                ),
                Positioned(
                  left: g,
                  top: ph * 0.46,
                  child: _bob(
                    1.2,
                    const _LogoBubble(
                      'assets/icons/apple.svg',
                      'iOS',
                      AppColors.text,
                    ),
                  ),
                ),
                Positioned(
                  right: g,
                  top: ph * 0.36,
                  child: _bob(
                    3.6,
                    const _LogoBubble(
                      'assets/icons/android.svg',
                      'Android',
                      Color(0xFF3DDC84),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: g),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LetterReveal(
                    text: 'K V',
                    style: AppText.serif(72),
                    gradient: AppColors.gradient,
                    delay: const Duration(milliseconds: 900),
                  ),
                  const SizedBox(height: 14),
                  _intro(context),
                  const SizedBox(height: 18),
                  Text(
                    'TAP THE SHADES',
                    style: AppText.mono(
                      10.5,
                      color: AppColors.textFaint,
                      spacing: 0.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ───────────────────────── shared pieces ─────────────────────────

  Widget _giantName(double fontSize) => SizedBox(
    width: double.infinity,
    child: LetterReveal(
      text: Profile.firstName.toUpperCase(),
      style: AppText.display(
        fontSize,
        weight: 700,
        height: 0.9,
        spacing: -0.045,
      ),
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFF2F5FA), Color(0xFF8FE9DA), Color(0x332EE6C5)],
        stops: [0.15, 0.6, 1],
      ),
      delay: const Duration(milliseconds: 150),
      alignment: Alignment.center,
    ),
  );

  Widget _portrait(double size) => AnimatedBuilder(
    animation: _frame,
    builder: (context, _) => ShadesPortrait(size: size, pointer: _norm),
  );

  Widget _bob(double phase, Widget child) => AnimatedBuilder(
    animation: _frame,
    builder: (context, c) => Transform.translate(
      offset: Offset(0, math.sin(_t * 1.3 + phase) * 7),
      child: c,
    ),
    child: child,
  );
}

class _Highlight extends StatelessWidget {
  final String value;
  final String label;
  const _Highlight(this.value, this.label);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.end,
              style: AppText.body(14.5),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            value,
            style: AppText.display(26, color: AppColors.teal, height: 1.1),
          ),
        ],
      ),
    );
  }
}

/// Soft glow + two slowly turning rings behind the head.
class _Halo extends StatelessWidget {
  final Listenable frame;
  final double Function() time;
  const _Halo({required this.frame, required this.time});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: frame,
      builder: (context, _) => CustomPaint(painter: _HaloPainter(time())),
    );
  }
}

class _HaloPainter extends CustomPainter {
  final double t;
  _HaloPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height * 0.42);
    final r = size.width * 0.44;
    canvas.drawCircle(
      c,
      r * 1.35,
      Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.teal.withValues(alpha: 0.30),
            AppColors.blue.withValues(alpha: 0.08),
            Colors.transparent,
          ],
          stops: const [0, 0.55, 1],
        ).createShader(Rect.fromCircle(center: c, radius: r * 1.35)),
    );
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    for (var ring = 0; ring < 2; ring++) {
      final radius = r * (1 + ring * 0.18);
      final rect = Rect.fromCircle(center: c, radius: radius);
      final dir = ring == 0 ? 1.0 : -1.0;
      for (var i = 0; i < 3; i++) {
        final start = t * 0.25 * dir + i * (math.pi * 2 / 3);
        canvas.drawArc(
          rect,
          start,
          1.25,
          false,
          arc..color = AppColors.teal.withValues(alpha: 0.45 - ring * 0.25),
        );
      }
      final a = t * 0.5 * dir + ring * 2;
      canvas.drawCircle(
        c + Offset(math.cos(a), math.sin(a)) * radius,
        4,
        Paint()..color = ring == 0 ? AppColors.teal : AppColors.amber,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _HaloPainter old) => old.t != t;
}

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

/// Each glyph rises out of a mask, staggered. Scales down to fit its width.
class LetterReveal extends StatefulWidget {
  final String text;
  final TextStyle style;
  final Duration delay;
  final Gradient? gradient;
  final Alignment alignment;
  const LetterReveal({
    super.key,
    required this.text,
    required this.style,
    this.delay = Duration.zero,
    this.gradient,
    this.alignment = Alignment.centerLeft,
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
                  padding: EdgeInsets.only(
                    bottom: fs * 0.12,
                    top: fs * 0.04,
                    // italic glyphs overhang to the right
                    right: widget.style.fontStyle == FontStyle.italic
                        ? fs * 0.07
                        : 0,
                  ),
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
      alignment: widget.alignment,
      child: row,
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
    final next =
        '${ist.hour.toString().padLeft(2, '0')}:${ist.minute.toString().padLeft(2, '0')}';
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
    final size = Responsive.pick(context, mobile: 15.5, desktop: 17.0);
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
          const SizedBox(width: 10),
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

class _FloatChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;

  /// Replaces [icon] when given, e.g. a brand logo.
  final Widget? leading;
  const _FloatChip(this.label, this.icon, this.color, {this.leading});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 9, 16, 9),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(100),
        color: AppColors.surface.withValues(alpha: 0.88),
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
            child: Center(child: leading ?? Icon(icon, size: 16, color: color)),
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

/// Round glass badge with a platform logo.
class _LogoBubble extends StatelessWidget {
  final String asset;
  final String label;
  final Color color;
  const _LogoBubble(this.asset, this.label, this.color);

  @override
  Widget build(BuildContext context) {
    final d = Responsive.pick(context, mobile: 52.0, desktop: 70.0);
    return Semantics(
      label: label,
      child: IgnorePointer(
        child: _FadeIn(
          delay: const Duration(milliseconds: 900),
          child: Container(
            width: d,
            height: d,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.surface.withValues(alpha: 0.85),
              border: Border.all(
                color: color.withValues(alpha: 0.45),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.35),
                  blurRadius: 32,
                  spreadRadius: -8,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: SvgPicture.asset(
              asset,
              width: d * 0.48,
              height: d * 0.48,
              colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
            ),
          ),
        ),
      ),
    );
  }
}

/// Round GitHub logo button, sized to match the pill buttons.
class _GithubButton extends StatefulWidget {
  const _GithubButton();

  @override
  State<_GithubButton> createState() => _GithubButtonState();
}

class _GithubButtonState extends State<_GithubButton> {
  bool _h = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'GitHub profile',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _h = true),
        onExit: (_) => setState(() => _h = false),
        child: GestureDetector(
          onTap: () => openUrl(Profile.github),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            transform: Matrix4.translationValues(0, _h ? -3 : 0, 0),
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: _h ? 0.08 : 0.03),
              border: Border.all(
                color: _h ? AppColors.lineStrong : AppColors.line,
              ),
            ),
            child: SvgPicture.asset(
              'assets/icons/github.svg',
              width: 22,
              height: 22,
              colorFilter: const ColorFilter.mode(
                AppColors.text,
                BlendMode.srcIn,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
