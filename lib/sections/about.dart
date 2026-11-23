import 'package:material_ui/material_ui.dart';

import '../core/data.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import '../widgets/scroll.dart';

class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    final desktop = Responsive.isDesktop(context);
    final size = Responsive.pick(
      context,
      mobile: 40.0,
      tablet: 58.0,
      desktop: 76.0,
    );
    final stmt = Responsive.pick(
      context,
      mobile: 26.0,
      tablet: 34.0,
      desktop: 40.0,
    );

    final statement = WordReveal(
      text: Profile.statement,
      style: AppText.display(stmt, weight: 600, height: 1.18, spacing: -0.02),
    );

    final video = const Reveal(dy: 50, child: VideoSlot());

    return Section(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            index: '01',
            label: 'About',
            title: [
              const TextSpan(text: 'A developer who '),
              accent('ships', size),
              const TextSpan(text: '\nand then stays on.'),
            ],
          ),
          SizedBox(
            height: Responsive.pick(context, mobile: 40.0, desktop: 72.0),
          ),
          if (desktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 7, child: statement),
                const SizedBox(width: 64),
                Expanded(flex: 4, child: video),
              ],
            )
          else ...[
            statement,
            const SizedBox(height: 40),
            video,
          ],
          const SizedBox(height: 56),
          Reveal(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Text(
                Profile.summary,
                style: AppText.body(
                  Responsive.pick(context, mobile: 16.0, desktop: 18.0),
                ),
              ),
            ),
          ),
          const SizedBox(height: 56),
          const _StatsGrid(),
        ],
      ),
    );
  }
}

/// TODO(pending): intro video. Replace the placeholder body with a real
/// player (e.g. `video_player` / YouTube embed) when the video is ready.
class VideoSlot extends StatefulWidget {
  const VideoSlot({super.key});

  @override
  State<VideoSlot> createState() => _VideoSlotState();
}

class _VideoSlotState extends State<VideoSlot> {
  bool _h = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _h = true),
      onExit: (_) => setState(() => _h = false),
      child: AspectRatio(
        aspectRatio: 4 / 5,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(0, _h ? -6 : 0, 0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: _h
                  ? AppColors.teal.withValues(alpha: 0.5)
                  : AppColors.lineStrong,
            ),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF14202F), Color(0xFF0B101C)],
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(32),
            child: Stack(
              fit: StackFit.expand,
              children: [
                CustomPaint(painter: _StripesPainter()),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: _h ? 92 : 80,
                        height: _h ? 92 : 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.teal.withValues(alpha: 0.7),
                            width: 1.5,
                          ),
                          color: AppColors.teal.withValues(alpha: 0.08),
                        ),
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          color: AppColors.teal,
                          size: 40,
                        ),
                      ),
                      const SizedBox(height: 22),
                      Text(
                        'INTRO VIDEO',
                        style: AppText.mono(
                          12,
                          color: AppColors.text,
                          spacing: 0.2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Coming soon',
                        style: AppText.serif(26, color: AppColors.textDim),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 22,
                  top: 22,
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.rose,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'REC',
                        style: AppText.mono(
                          10.5,
                          color: AppColors.textFaint,
                          spacing: 0.2,
                        ),
                      ),
                    ],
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

class _StripesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.white.withValues(alpha: 0.03)
      ..strokeWidth = 1;
    for (double x = -size.height; x < size.width; x += 22) {
      canvas.drawLine(Offset(x, size.height), Offset(x + size.height, 0), p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid();

  @override
  Widget build(BuildContext context) {
    final cols = Responsive.pick(context, mobile: 2, desktop: 4);
    return LayoutBuilder(
      builder: (context, c) {
        const gap = 16.0;
        final w = (c.maxWidth - gap * (cols - 1)) / cols;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (var i = 0; i < stats.length; i++)
              SizedBox(
                width: w,
                child: Reveal(
                  delay: Duration(milliseconds: 90 * i),
                  child: _StatCard(stat: stats[i]),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final Stat stat;
  const _StatCard({required this.stat});

  @override
  Widget build(BuildContext context) {
    final big = Responsive.pick(context, mobile: 52.0, desktop: 72.0);
    return GlowCard(
      padding: EdgeInsets.all(
        Responsive.pick(context, mobile: 20.0, desktop: 28.0),
      ),
      radius: 26,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          VisibleOnce(
            threshold: 1.0,
            builder: (context, v) => TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: v ? stat.value.toDouble() : 0),
              duration: const Duration(milliseconds: 1600),
              curve: Curves.easeOutCubic,
              builder: (context, val, _) => ShaderMask(
                blendMode: BlendMode.srcIn,
                shaderCallback: (r) => AppColors.gradient.createShader(r),
                child: Text(
                  '${val.round()}${stat.suffix}',
                  style: AppText.display(big, color: Colors.white, height: 1),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(stat.label, style: AppText.body(14, height: 1.4)),
        ],
      ),
    );
  }
}
