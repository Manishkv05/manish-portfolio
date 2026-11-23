import 'package:material_ui/material_ui.dart';

import '../core/data.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import '../widgets/scroll.dart';

class ExperienceSection extends StatelessWidget {
  const ExperienceSection({super.key});

  @override
  Widget build(BuildContext context) {
    final size = Responsive.pick(
      context,
      mobile: 40.0,
      tablet: 58.0,
      desktop: 76.0,
    );
    final desktop = Responsive.width(context) >= 900;
    return Section(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            index: '03',
            label: 'Experience',
            title: [
              const TextSpan(text: 'Where the '),
              accent('code', size),
              const TextSpan(text: '\nmet the real world.'),
            ],
          ),
          SizedBox(
            height: Responsive.pick(context, mobile: 36.0, desktop: 72.0),
          ),
          // The glowing spine fills as you scroll through the timeline.
          ScrollProgress(
            startAt: 0.8,
            endAt: -0.1,
            builder: (context, p) {
              return Stack(
                children: [
                  Positioned(
                    left: desktop ? 247 : 11,
                    top: 8,
                    bottom: 8,
                    child: LayoutBuilder(
                      builder: (context, c) {
                        return Stack(
                          children: [
                            Container(
                              width: 2,
                              height: c.maxHeight,
                              color: AppColors.line,
                            ),
                            Container(
                              width: 2,
                              height: c.maxHeight * p,
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [AppColors.teal, AppColors.blue],
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  Column(
                    children: [
                      for (var i = 0; i < roles.length; i++) ...[
                        _RoleRow(role: roles[i], desktop: desktop),
                        if (i != roles.length - 1)
                          SizedBox(height: desktop ? 56 : 36),
                      ],
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _RoleRow extends StatelessWidget {
  final Role role;
  final bool desktop;
  const _RoleRow({required this.role, required this.desktop});

  @override
  Widget build(BuildContext context) {
    final dot = Container(
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.bg,
        border: Border.all(
          color: role.current ? AppColors.teal : AppColors.lineStrong,
          width: 2,
        ),
        boxShadow: role.current
            ? [
                BoxShadow(
                  color: AppColors.teal.withValues(alpha: 0.6),
                  blurRadius: 18,
                  spreadRadius: -2,
                ),
              ]
            : null,
      ),
      child: role.current
          ? Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.teal,
              ),
            )
          : null,
    );

    final date = Column(
      crossAxisAlignment: desktop
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(
          role.period.toUpperCase(),
          style: AppText.mono(
            12,
            color: role.current ? AppColors.teal : AppColors.textDim,
            spacing: 0.12,
          ),
        ),
        if (role.current) ...[
          const SizedBox(height: 10),
          const Tag('Current', filled: true),
        ],
      ],
    );

    final card = Reveal(
      dx: 30,
      dy: 20,
      child: GlowCard(
        padding: EdgeInsets.all(
          Responsive.pick(context, mobile: 22.0, desktop: 34.0),
        ),
        glow: role.current ? AppColors.teal : AppColors.blue,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              role.position,
              style: AppText.display(
                Responsive.pick(context, mobile: 24.0, desktop: 32.0),
                weight: 600,
                height: 1.1,
                spacing: -0.02,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Text(
                  role.company,
                  style: AppText.body(17, color: AppColors.teal, weight: 600),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    role.unit,
                    style: AppText.body(14.5, color: AppColors.textFaint),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            for (final p in role.points)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 9, right: 14),
                      child: Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(2),
                          color: AppColors.teal,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(p, style: AppText.body(15.5, height: 1.6)),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );

    if (desktop) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 236,
            child: Padding(padding: const EdgeInsets.only(top: 4), child: date),
          ),
          SizedBox(width: 24, child: dot),
          const SizedBox(width: 36),
          Expanded(child: card),
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        dot,
        const SizedBox(width: 18),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [date, const SizedBox(height: 16), card],
          ),
        ),
      ],
    );
  }
}
