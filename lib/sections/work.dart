import 'package:material_ui/material_ui.dart';

import '../core/data.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import '../widgets/scroll.dart';

class WorkSection extends StatelessWidget {
  const WorkSection({super.key});

  @override
  Widget build(BuildContext context) {
    final size = Responsive.pick(
      context,
      mobile: 40.0,
      tablet: 58.0,
      desktop: 76.0,
    );
    return Section(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            index: '05',
            label: 'Selected work',
            title: [
              const TextSpan(text: 'Apps that '),
              accent('carry weight', size),
              const TextSpan(text: '.'),
            ],
            subtitle:
                'Two live Google Play apps I built and supported end to end.',
          ),
          SizedBox(
            height: Responsive.pick(context, mobile: 36.0, desktop: 64.0),
          ),
          for (var i = 0; i < projects.length; i++) ...[
            _ProjectCard(
              project: projects[i],
              flip: i.isOdd,
              color: i == 0 ? AppColors.teal : AppColors.violet,
            ),
            if (i != projects.length - 1) const SizedBox(height: 28),
          ],
        ],
      ),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  final Project project;
  final bool flip;
  final Color color;
  const _ProjectCard({
    required this.project,
    required this.flip,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final desktop = Responsive.width(context) >= 960;
    final isLms = project.index == '02';

    final media = _Media(shots: project.shots, color: color);

    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.35),
                    blurRadius: 30,
                    spreadRadius: -8,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Image.asset(
                  project.icon,
                  width: 62,
                  height: 62,
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.high,
                ),
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    project.index,
                    style: AppText.mono(13, color: color, weight: 600),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    project.tagline.toUpperCase(),
                    style: AppText.mono(
                      11,
                      color: AppColors.textFaint,
                      spacing: 0.12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 26),
        Text(
          project.title,
          style: AppText.display(
            Responsive.pick(context, mobile: 32.0, desktop: 46.0),
            weight: 600,
            height: 1.05,
            spacing: -0.03,
          ),
        ),
        const SizedBox(height: 18),
        Text(project.description, style: AppText.body(16.5)),
        const SizedBox(height: 24),
        for (final h in project.highlights)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Icon(Icons.arrow_right_alt_rounded, color: color, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    h,
                    style: AppText.body(
                      15,
                      color: AppColors.text,
                      weight: 500,
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [for (final t in project.tags) Tag(t, color: color)],
        ),
        if (isLms) ...[
          const SizedBox(height: 22),
          Text(
            '11 LEARNING MODULES',
            style: AppText.mono(
              10.5,
              color: AppColors.textFaint,
              spacing: 0.16,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final m in lmsModules)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: color.withValues(alpha: 0.1),
                  ),
                  child: Text(
                    m,
                    style: AppText.mono(
                      11,
                      color: color,
                      weight: 500,
                      spacing: 0.02,
                    ),
                  ),
                ),
            ],
          ),
        ],
        if (project.playUrl != null) ...[
          const SizedBox(height: 28),
          AppButton(
            label: 'Google Play',
            icon: Icons.arrow_outward_rounded,
            kind: BtnKind.ghost,
            onTap: () => openUrl(project.playUrl!),
          ),
        ],
      ],
    );

    final pad = Responsive.pick(context, mobile: 20.0, desktop: 36.0);
    return Reveal(
      dy: 60,
      child: GlowCard(
        glow: color,
        radius: 36,
        lift: false,
        padding: EdgeInsets.all(pad),
        child: desktop
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (!flip) ...[
                    Expanded(flex: 5, child: media),
                    const SizedBox(width: 48),
                  ],
                  Expanded(flex: 5, child: info),
                  if (flip) ...[
                    const SizedBox(width: 48),
                    Expanded(flex: 5, child: media),
                  ],
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [media, const SizedBox(height: 28), info],
              ),
      ),
    );
  }
}

/// Three real Play Store screens, fanned out, lifting on hover.
class _Media extends StatefulWidget {
  final List<String> shots;
  final Color color;
  const _Media({required this.shots, required this.color});

  @override
  State<_Media> createState() => _MediaState();
}

class _MediaState extends State<_Media> {
  bool _h = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _h = true),
      onExit: (_) => setState(() => _h = false),
      child: AspectRatio(
        aspectRatio: 1.08,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  widget.color.withValues(alpha: 0.24),
                  const Color(0xFF0A0F1B),
                ],
              ),
            ),
            child: LayoutBuilder(
              builder: (context, c) {
                final h = c.maxHeight;
                Widget shot(
                  String path,
                  double height,
                  double angle,
                  Alignment al,
                  double lift,
                ) {
                  return Align(
                    alignment: al,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 450),
                      curve: Curves.easeOutCubic,
                      transform: Matrix4.translationValues(
                        0,
                        _h ? -lift : 0,
                        0,
                      ),
                      transformAlignment: Alignment.center,
                      child: Transform.rotate(
                        angle: angle,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.18),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.5),
                                blurRadius: 36,
                                offset: const Offset(0, 18),
                                spreadRadius: -6,
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(17),
                            child: Image.asset(
                              path,
                              height: height,
                              fit: BoxFit.contain,
                              filterQuality: FilterQuality.medium,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }

                return Stack(
                  children: [
                    shot(
                      widget.shots[1],
                      h * 0.70,
                      -0.10,
                      const Alignment(-0.88, 0.32),
                      10,
                    ),
                    shot(
                      widget.shots[2],
                      h * 0.70,
                      0.10,
                      const Alignment(0.88, 0.32),
                      14,
                    ),
                    shot(
                      widget.shots[0],
                      h * 0.88,
                      0,
                      const Alignment(0, 0.0),
                      18,
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
