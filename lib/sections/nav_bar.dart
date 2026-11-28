import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

import '../core/data.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

class NavItem {
  final String label;
  const NavItem(this.label);
}

const navItems = <NavItem>[
  NavItem('About'),
  NavItem('Skills'),
  NavItem('Experience'),
  NavItem('Lab'),
  NavItem('Work'),
  NavItem('Contact'),
];

/// Floating glass nav. Highlights the active section, collapses to a
/// full-screen menu on small screens.
class NavBar extends StatefulWidget {
  final ValueListenable<int> active;
  final ValueChanged<int> onSelect;
  final VoidCallback onHome;
  const NavBar({
    super.key,
    required this.active,
    required this.onSelect,
    required this.onHome,
  });

  @override
  State<NavBar> createState() => _NavBarState();
}

class _NavBarState extends State<NavBar> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final desktop = Responsive.width(context) >= 1180;
    final g = Responsive.gutter(context);
    return Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Stack(
            children: [
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppColors.bg.withValues(alpha: 0.96),
                          AppColors.bg.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(g, 18, g, 22),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: kMaxContent),
                    child: Row(
                      children: [
                        _Brand(onTap: widget.onHome),
                        const Spacer(),
                        if (desktop) ...[
                          _Pill(
                            active: widget.active,
                            onSelect: widget.onSelect,
                          ),
                          const Spacer(),
                          AppButton(
                            label: "Let's talk",
                            onTap: () => widget.onSelect(navItems.length - 1),
                          ),
                        ] else
                          _MenuButton(
                            open: _open,
                            onTap: () => setState(() => _open = !_open),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (!desktop)
          _MobileMenu(
            open: _open,
            active: widget.active,
            onSelect: (i) {
              setState(() => _open = false);
              widget.onSelect(i);
            },
            onClose: () => setState(() => _open = false),
          ),
      ],
    );
  }
}

class _Brand extends StatefulWidget {
  final VoidCallback onTap;
  const _Brand({required this.onTap});

  @override
  State<_Brand> createState() => _BrandState();
}

class _BrandState extends State<_Brand> {
  bool _h = false;
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _h = true),
      onExit: (_) => setState(() => _h = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOutBack,
              transform: Matrix4.rotationZ(_h ? -0.12 : 0),
              transformAlignment: Alignment.center,
              width: 46,
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                gradient: AppColors.gradient,
              ),
              child: Text(
                'M',
                style: AppText.display(
                  24,
                  color: const Color(0xFF04120F),
                  weight: 800,
                  height: 1,
                ),
              ),
            ),
            const SizedBox(width: 14),
            if (Responsive.width(context) > 420)
              Text(
                Profile.name,
                style: AppText.body(
                  16,
                  color: AppColors.text,
                  weight: 600,
                  height: 1,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final ValueListenable<int> active;
  final ValueChanged<int> onSelect;
  const _Pill({required this.active, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(100),
        color: AppColors.bgSoft.withValues(alpha: 0.82),
        border: Border.all(color: AppColors.line),
      ),
      child: ValueListenableBuilder<int>(
        valueListenable: active,
        builder: (context, a, _) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < navItems.length - 1; i++)
              _PillItem(
                label: navItems[i].label,
                selected: a == i,
                onTap: () => onSelect(i),
              ),
          ],
        ),
      ),
    );
  }
}

class _PillItem extends StatefulWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _PillItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  State<_PillItem> createState() => _PillItemState();
}

class _PillItemState extends State<_PillItem> {
  bool _h = false;
  @override
  Widget build(BuildContext context) {
    final sel = widget.selected;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _h = true),
      onExit: (_) => setState(() => _h = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(100),
            color: sel
                ? AppColors.teal.withValues(alpha: 0.14)
                : Colors.white.withValues(alpha: _h ? 0.05 : 0),
          ),
          child: Text(
            widget.label,
            style: AppText.body(
              14.5,
              color: sel
                  ? AppColors.teal
                  : (_h ? AppColors.text : AppColors.textDim),
              weight: 500,
              height: 1,
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  final bool open;
  final VoidCallback onTap;
  const _MenuButton({required this.open, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.bgSoft.withValues(alpha: 0.9),
          border: Border.all(color: AppColors.lineStrong),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: Icon(
            open ? Icons.close_rounded : Icons.menu_rounded,
            key: ValueKey(open),
            color: AppColors.text,
            size: 22,
          ),
        ),
      ),
    );
  }
}

class _MobileMenu extends StatelessWidget {
  final bool open;
  final ValueListenable<int> active;
  final ValueChanged<int> onSelect;
  final VoidCallback onClose;
  const _MobileMenu({
    required this.open,
    required this.active,
    required this.onSelect,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final g = Responsive.gutter(context);
    return Positioned.fill(
      top: 80,
      child: IgnorePointer(
        ignoring: !open,
        child: AnimatedOpacity(
          opacity: open ? 1 : 0,
          duration: const Duration(milliseconds: 250),
          child: Stack(
            children: [
              // Tap anywhere outside the card to close.
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onClose,
                  child: ColoredBox(color: AppColors.bg.withValues(alpha: 0.6)),
                ),
              ),
              // Compact card that hugs its items.
              Align(
                alignment: Alignment.topRight,
                child: Container(
                  width: 230,
                  margin: EdgeInsets.fromLTRB(g, 6, g, 16),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    color: AppColors.bgSoft,
                    border: Border.all(color: AppColors.lineStrong),
                  ),
                  child: ValueListenableBuilder<int>(
                    valueListenable: active,
                    builder: (context, a, _) => SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (var i = 0; i < navItems.length; i++)
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => onSelect(i),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 12,
                                ),
                                child: Row(
                                  children: [
                                    Text(
                                      '0${i + 1}',
                                      style: AppText.mono(
                                        10.5,
                                        color: AppColors.teal,
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Text(
                                      navItems[i].label,
                                      style: AppText.body(
                                        16,
                                        color: a == i
                                            ? AppColors.teal
                                            : AppColors.text,
                                        weight: 500,
                                        height: 1.3,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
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
