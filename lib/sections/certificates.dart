import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../core/data.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import '../widgets/scroll.dart';

/// Floating, tilting 3D certificates + education.
class CertificatesSection extends StatelessWidget {
  const CertificatesSection({super.key});

  @override
  Widget build(BuildContext context) {
    final size = Responsive.pick(
      context,
      mobile: 40.0,
      tablet: 58.0,
      desktop: 76.0,
    );
    final wide = Responsive.width(context) >= 1000;

    // Staggered stage: outer cards turned toward the centre, middle one raised.
    const yaws = [0.24, 0.0, -0.24];
    const drops = [44.0, 0.0, 44.0];

    final cards = [
      for (var i = 0; i < certs.length; i++)
        _CertCard(
          cert: certs[i],
          baseYaw: wide ? yaws[i] : 0.0,
          phase: i * 1.7,
        ),
    ];

    return Section(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            index: '06',
            label: 'Certifications',
            title: [
              const TextSpan(text: 'Always '),
              accent('learning', size),
              const TextSpan(text: ',\nalways verified.'),
            ],
            subtitle: 'Hover to tilt them in 3D, click any certificate to open the verified credential on Coursera.',
          ),
          SizedBox(
            height: Responsive.pick(context, mobile: 36.0, desktop: 72.0),
          ),
          if (wide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < cards.length; i++) ...[
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(top: drops[i]),
                      child: Reveal(
                        delay: Duration(milliseconds: 140 * i),
                        dy: 80,
                        child: cards[i],
                      ),
                    ),
                  ),
                  if (i != cards.length - 1) const SizedBox(width: 28),
                ],
              ],
            )
          else
            Column(
              children: [
                for (var i = 0; i < cards.length; i++) ...[
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: Reveal(dy: 60, child: cards[i]),
                    ),
                  ),
                  if (i != cards.length - 1) const SizedBox(height: 44),
                ],
              ],
            ),
          const SizedBox(height: 72),
          const Reveal(child: _EducationCard()),
        ],
      ),
    );
  }
}

class _CertCard extends StatefulWidget {
  final Cert cert;
  final double baseYaw;
  final double phase;
  const _CertCard({
    required this.cert,
    required this.baseYaw,
    required this.phase,
  });

  @override
  State<_CertCard> createState() => _CertCardState();
}

class _CertCardState extends State<_CertCard>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final _frame = ValueNotifier<int>(0);
  double _t = 0;
  Offset _tilt = Offset.zero;
  Offset _tiltTarget = Offset.zero;
  double _lift = 0;
  double _liftTarget = 0;
  ScrollPosition? _pos;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((d) {
      _t = d.inMicroseconds / 1e6;
      _tilt = Offset.lerp(_tilt, _tiltTarget, 0.14)!;
      _lift += (_liftTarget - _lift) * 0.12;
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

  // Only animate while on (or near) screen.
  void _onScroll() {
    final ro = context.findRenderObject();
    if (ro is! RenderBox || !ro.attached || !ro.hasSize) return;
    final top = ro.localToGlobal(Offset.zero).dy;
    final vh = MediaQuery.sizeOf(context).height;
    final near = top < vh * 1.2 && top + ro.size.height > -vh * 0.2;
    if (near && !_ticker.isActive) {
      _ticker.start();
    } else if (!near && _ticker.isActive) {
      _ticker.stop();
    }
  }

  @override
  void dispose() {
    _pos?.removeListener(_onScroll);
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  void _hover(PointerEvent e, Size size) {
    if (size.isEmpty) return;
    _tiltTarget = Offset(
      (e.localPosition.dx / size.width * 2 - 1).clamp(-1.0, 1.0),
      (e.localPosition.dy / size.height * 2 - 1).clamp(-1.0, 1.0),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.cert;
    final color = Color(c.colorValue);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => _liftTarget = 1,
      onExit: (_) {
        _liftTarget = 0;
        _tiltTarget = Offset.zero;
      },
      child: GestureDetector(
        onTap: () => openUrl(c.url),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── the floating certificate ───
            LayoutBuilder(
              builder: (context, box) {
                final size = Size(box.maxWidth, box.maxWidth * 850 / 1100);
                return MouseRegion(
                  onHover: (e) => _hover(e, size),
                  child: AnimatedBuilder(
                    animation: _frame,
                    builder: (context, _) => _face(color, c, size),
                  ),
                );
              },
            ),
            const SizedBox(height: 30),
            // ─── caption ───
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: 0.3),
                        blurRadius: 24,
                        spreadRadius: -6,
                      ),
                    ],
                  ),
                  child: Image.asset(
                    c.logo,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.title,
                        style: AppText.display(
                          20,
                          weight: 600,
                          height: 1.2,
                          spacing: -0.015,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              '${c.issuer.toUpperCase()}  ·  ${c.date.toUpperCase()}',
                              overflow: TextOverflow.ellipsis,
                              style: AppText.mono(
                                11,
                                color: color,
                                spacing: 0.1,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Icon(
                            Icons.arrow_outward_rounded,
                            size: 15,
                            color: color,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _face(Color color, Cert c, Size size) {
    final lift = _lift;
    final bob = math.sin(_t * 1.15 + widget.phase) * 9 * (1 - lift * 0.7);
    final sway = math.sin(_t * 0.8 + widget.phase) * 0.035 * (1 - lift);
    final yaw = widget.baseYaw * (1 - lift) + _tilt.dx * 0.30 * lift + sway;
    final pitch =
        -_tilt.dy * 0.22 * lift +
        math.cos(_t * 0.9 + widget.phase) * 0.03 * (1 - lift);

    final m = Matrix4.identity()..setEntry(3, 2, 0.0011);
    m.multiply(Matrix4.translationValues(0, bob - lift * 8, lift * 70));
    m.multiply(Matrix4.rotationY(yaw));
    m.multiply(Matrix4.rotationX(pitch));

    // Specular sheen that slides with the pointer.
    final shineX =
        (_tilt.dx * 0.5 + 0.5) * lift +
        (1 - lift) * (0.5 + math.sin(_t * 0.7 + widget.phase) * 0.4);

    final radius = BorderRadius.circular(16);
    Widget layer(double dx, double dy, double alpha) => Transform.translate(
      offset: Offset(dx, dy),
      child: Container(
        width: size.width,
        height: size.height,
        decoration: BoxDecoration(
          borderRadius: radius,
          color: Color.lerp(
            AppColors.surfaceHi,
            color,
            0.25,
          )!.withValues(alpha: alpha),
        ),
      ),
    );

    return SizedBox(
      width: size.width,
      height: size.height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Ambient glow under the card
          Positioned(
            left: -size.width * 0.12,
            right: -size.width * 0.12,
            top: -size.height * 0.12,
            bottom: -size.height * 0.12,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [
                      color.withValues(alpha: 0.20 + lift * 0.14),
                      color.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Transform(
            alignment: Alignment.center,
            transform: m,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // pseudo thickness — stacked slabs behind the sheet
                layer(9, 9, 0.5),
                layer(5, 5, 0.7),
                layer(2, 2, 0.9),
                Container(
                  width: size.width,
                  height: size.height,
                  decoration: BoxDecoration(
                    borderRadius: radius,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.55),
                        blurRadius: 50,
                        spreadRadius: -10,
                        offset: Offset(-yaw * 70, 44 + lift * 18),
                      ),
                      BoxShadow(
                        color: color.withValues(alpha: 0.18 + lift * 0.2),
                        blurRadius: 60,
                        spreadRadius: -18,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: radius,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          c.image,
                          fit: BoxFit.cover,
                          filterQuality: FilterQuality.medium,
                        ),
                        IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment(-1 + shineX * 2 - 0.9, -1),
                                end: Alignment(-1 + shineX * 2 + 0.9, 1),
                                colors: [
                                  Colors.white.withValues(alpha: 0),
                                  Colors.white.withValues(
                                    alpha: 0.10 + lift * 0.22,
                                  ),
                                  Colors.white.withValues(alpha: 0),
                                ],
                              ),
                            ),
                          ),
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: radius,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.25),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EducationCard extends StatelessWidget {
  const _EducationCard();

  @override
  Widget build(BuildContext context) {
    final narrow = Responsive.width(context) < 720;
    final icon = Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: AppColors.amber.withValues(alpha: 0.13),
        border: Border.all(color: AppColors.amber.withValues(alpha: 0.35)),
      ),
      child: const Icon(Icons.school_rounded, color: AppColors.amber, size: 27),
    );
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'EDUCATION',
          style: AppText.mono(11, color: AppColors.amber, spacing: 0.16),
        ),
        const SizedBox(height: 10),
        Text(
          'Bachelor of Engineering — Computer Science & Engineering',
          style: AppText.display(
            Responsive.pick(context, mobile: 20.0, desktop: 26.0),
            weight: 600,
            height: 1.2,
            spacing: -0.02,
          ),
        ),
        const SizedBox(height: 8),
        Text('Visvesvaraya Technological University', style: AppText.body(16)),
      ],
    );
    final years = Text(
      '2018 — 2022',
      style: AppText.mono(13, color: AppColors.textDim, spacing: 0.12),
    );

    return GlowCard(
      glow: AppColors.amber,
      lift: false,
      padding: EdgeInsets.all(
        Responsive.pick(context, mobile: 22.0, desktop: 32.0),
      ),
      child: narrow
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                icon,
                const SizedBox(height: 20),
                text,
                const SizedBox(height: 16),
                years,
              ],
            )
          : Row(
              children: [
                icon,
                const SizedBox(width: 24),
                Expanded(child: text),
                const SizedBox(width: 24),
                years,
              ],
            ),
    );
  }
}
