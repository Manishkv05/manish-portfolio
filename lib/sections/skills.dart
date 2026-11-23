import 'package:material_ui/material_ui.dart';

import '../core/data.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import '../widgets/scroll.dart';
import 'skill_tiles.dart';

const _icons = <IconData>[
  Icons.phone_iphone_rounded,
  Icons.storage_rounded,
  Icons.hub_rounded,
  Icons.code_rounded,
  Icons.rocket_launch_rounded,
];

const _colors = <Color>[
  AppColors.blue,
  AppColors.teal,
  AppColors.violet,
  AppColors.amber,
  AppColors.rose,
];

class SkillsSection extends StatelessWidget {
  const SkillsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final size = Responsive.pick(
      context,
      mobile: 40.0,
      tablet: 58.0,
      desktop: 76.0,
    );
    final desktop = Responsive.isDesktop(context);

    Widget card(int i, {int delay = 0}) => Reveal(
      delay: Duration(milliseconds: delay),
      child: _SkillCard(
        group: skillGroups[i],
        icon: _icons[i],
        color: _colors[i],
      ),
    );

    return Section(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            index: '02',
            label: 'Skills',
            title: [
              const TextSpan(text: 'The toolbox, '),
              accent('sharpened', size),
              const TextSpan(text: '\nby production.'),
            ],
            subtitle: 'Not a list of everything I\'ve touched — the things I reach for to build and keep apps healthy.',
          ),
          SizedBox(
            height: Responsive.pick(context, mobile: 36.0, desktop: 64.0),
          ),
          const SkillTileGrid(),
          SizedBox(
            height: Responsive.pick(context, mobile: 48.0, desktop: 72.0),
          ),
          Reveal(
            child: Text(
              'THE DEEPER STACK',
              style: AppText.mono(11, color: AppColors.textFaint, spacing: 0.2),
            ),
          ),
          const SizedBox(height: 20),
          if (desktop) ...[
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(flex: 7, child: card(0)),
                  const SizedBox(width: 18),
                  Expanded(flex: 5, child: card(1, delay: 100)),
                ],
              ),
            ),
            const SizedBox(height: 18),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(flex: 5, child: card(2)),
                  const SizedBox(width: 18),
                  Expanded(flex: 3, child: card(3, delay: 100)),
                  const SizedBox(width: 18),
                  Expanded(flex: 4, child: card(4, delay: 200)),
                ],
              ),
            ),
          ] else
            Column(
              children: [
                for (var i = 0; i < skillGroups.length; i++) ...[
                  card(i),
                  const SizedBox(height: 16),
                ],
              ],
            ),
        ],
      ),
    );
  }
}

class _SkillCard extends StatelessWidget {
  final SkillGroup group;
  final IconData icon;
  final Color color;
  const _SkillCard({
    required this.group,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GlowCard(
      glow: color,
      padding: EdgeInsets.all(
        Responsive.pick(context, mobile: 22.0, desktop: 32.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: color.withValues(alpha: 0.13),
                  border: Border.all(color: color.withValues(alpha: 0.35)),
                ),
                child: Icon(icon, color: color, size: 26),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  group.blurb.toUpperCase(),
                  textAlign: TextAlign.end,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.mono(
                    10.5,
                    color: AppColors.textFaint,
                    spacing: 0.14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 26),
          Text(
            group.title,
            style: AppText.display(
              26,
              weight: 600,
              height: 1.1,
              spacing: -0.02,
            ),
          ),
          const SizedBox(height: 22),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [for (final s in group.items) Tag(s, color: color)],
          ),
        ],
      ),
    );
  }
}
