import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../widgets/scroll.dart';

/// One tile in the icon grid. Uses a real brand logo ([svg]) when we have one,
/// otherwise a Material [icon]. Edit [skillTiles] to add or remove tiles.
class SkillTile {
  final String label;
  final Color color;
  final String? svg;
  final IconData? icon;
  const SkillTile(this.label, this.color, {this.svg, this.icon});
}

const skillTiles = <SkillTile>[
  SkillTile('iOS', AppColors.text, svg: 'assets/icons/apple.svg'),
  SkillTile('Android', AppColors.teal, svg: 'assets/icons/android.svg'),
  SkillTile('Flutter', AppColors.blue, svg: 'assets/icons/flutter.svg'),
  SkillTile('Dart', AppColors.blue, svg: 'assets/icons/dart.svg'),
  SkillTile('Firebase', AppColors.amber, svg: 'assets/icons/firebase.svg'),
  SkillTile('App Store', AppColors.blue, svg: 'assets/icons/appstore.svg'),
  SkillTile('Play Store', AppColors.teal, svg: 'assets/icons/googleplay.svg'),
  SkillTile('Git', AppColors.rose, svg: 'assets/icons/git.svg'),
  SkillTile('REST APIs', AppColors.violet, icon: Icons.api_rounded),
  SkillTile('Local DB', AppColors.teal, icon: Icons.storage_rounded),
  SkillTile('Data sync', AppColors.rose, icon: Icons.sync_alt_rounded),
  SkillTile('Push', AppColors.amber, icon: Icons.notifications_active_rounded),
  SkillTile('SSO', AppColors.violet, icon: Icons.key_rounded),
  SkillTile('WebView', AppColors.blue, icon: Icons.web_rounded),
];

/// Grid of outlined icon tiles, staggered in on scroll.
class SkillTileGrid extends StatelessWidget {
  const SkillTileGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final cols = Responsive.pick(context, mobile: 3, tablet: 4, desktop: 7);
    return LayoutBuilder(
      builder: (context, c) {
        const gap = 14.0;
        final w = (c.maxWidth - gap * (cols - 1)) / cols;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (var i = 0; i < skillTiles.length; i++)
              SizedBox(
                width: w,
                child: Reveal(
                  delay: Duration(milliseconds: 60 * (i % cols) + 40 * (i ~/ cols)),
                  dy: 28,
                  child: _Tile(tile: skillTiles[i]),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Tile extends StatefulWidget {
  final SkillTile tile;
  const _Tile({required this.tile});

  @override
  State<_Tile> createState() => _TileState();
}

class _TileState extends State<_Tile> {
  bool _h = false;

  @override
  Widget build(BuildContext context) {
    final t = widget.tile;
    final iconColor = _h ? t.color : AppColors.textDim;
    return MouseRegion(
      onEnter: (_) => setState(() => _h = true),
      onExit: (_) => setState(() => _h = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, _h ? -8 : 0, 0),
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          color: _h ? t.color.withValues(alpha: 0.08) : Colors.white.withValues(alpha: 0.025),
          border: Border.all(color: _h ? t.color.withValues(alpha: 0.55) : AppColors.line),
          boxShadow: [
            BoxShadow(
              color: t.color.withValues(alpha: _h ? 0.22 : 0),
              blurRadius: 36,
              spreadRadius: -10,
              offset: const Offset(0, 16),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 420),
              curve: Curves.easeOutBack,
              transform: Matrix4.rotationZ(_h ? -0.12 : 0),
              transformAlignment: Alignment.center,
              child: t.svg != null
                  ? SvgPicture.asset(
                      t.svg!,
                      width: 34,
                      height: 34,
                      colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
                    )
                  : Icon(t.icon, size: 34, color: iconColor),
            ),
            const SizedBox(height: 14),
            Text(
              t.label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.body(13.5, color: _h ? AppColors.text : AppColors.textDim, weight: 500, height: 1.2),
            ),
          ],
        ),
      ),
    );
  }
}
