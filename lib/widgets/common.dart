import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/theme.dart';
import 'scroll.dart';

Future<void> openUrl(String url) async {
  final uri = Uri.parse(url);
  await launchUrl(uri, webOnlyWindowName: '_blank');
}

/// Centered, max-width section wrapper with vertical rhythm.
class Section extends StatelessWidget {
  final Widget child;
  final double? top;
  final double? bottom;
  const Section({super.key, required this.child, this.top, this.bottom});

  @override
  Widget build(BuildContext context) {
    final g = Responsive.gutter(context);
    final vpad = Responsive.pick(
      context,
      mobile: 72.0,
      tablet: 96.0,
      desktop: 128.0,
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(g, top ?? vpad, g, bottom ?? vpad),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: kMaxContent),
          child: child,
        ),
      ),
    );
  }
}

/// "01 — About" eyebrow + big title.
class SectionHeader extends StatelessWidget {
  final String index;
  final String label;
  final List<InlineSpan> title;
  final String? subtitle;
  const SectionHeader({
    super.key,
    required this.index,
    required this.label,
    required this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final size = Responsive.pick(
      context,
      mobile: 40.0,
      tablet: 58.0,
      desktop: 76.0,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Reveal(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                index,
                style: AppText.mono(12, color: AppColors.teal, weight: 600),
              ),
              const SizedBox(width: 12),
              Container(width: 36, height: 1, color: AppColors.lineStrong),
              const SizedBox(width: 12),
              Text(
                label.toUpperCase(),
                style: AppText.mono(12, color: AppColors.textDim),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Reveal(
          delay: const Duration(milliseconds: 80),
          child: RichText(
            text: TextSpan(style: AppText.display(size), children: title),
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 22),
          Reveal(
            delay: const Duration(milliseconds: 160),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: Text(subtitle!, style: AppText.body(17)),
            ),
          ),
        ],
      ],
    );
  }
}

/// Gradient serif-italic accent used inside titles.
TextSpan accent(String text, double size, {Color? color}) => TextSpan(
  text: text,
  style: AppText.serif(
    size * 1.08,
    color: color ?? AppColors.teal,
  ).copyWith(letterSpacing: -size * 0.02),
);

/// Glass card with a cursor-following spotlight.
class GlowCard extends StatefulWidget {
  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final Color glow;
  final VoidCallback? onTap;
  final bool lift;
  const GlowCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(28),
    this.radius = 28,
    this.glow = AppColors.teal,
    this.onTap,
    this.lift = true,
  });

  @override
  State<GlowCard> createState() => _GlowCardState();
}

class _GlowCardState extends State<GlowCard> {
  bool _hover = false;
  Alignment _align = Alignment.center;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: widget.onTap != null
          ? SystemMouseCursors.click
          : MouseCursor.defer,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      onHover: (e) {
        final box = context.findRenderObject();
        if (box is! RenderBox || !box.hasSize || box.size.isEmpty) return;
        setState(
          () => _align = Alignment(
            (e.localPosition.dx / box.size.width) * 2 - 1,
            (e.localPosition.dy / box.size.height) * 2 - 1,
          ),
        );
      },
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(
            0,
            _hover && widget.lift ? -6 : 0,
            0,
          ),
          padding: widget.padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            border: Border.all(
              color: _hover
                  ? widget.glow.withValues(alpha: 0.45)
                  : AppColors.line,
            ),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.surfaceHi.withValues(alpha: 0.85),
                AppColors.surface.withValues(alpha: 0.85),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: widget.glow.withValues(alpha: _hover ? 0.14 : 0.0),
                blurRadius: 50,
                spreadRadius: -8,
                offset: const Offset(0, 24),
              ),
            ],
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            gradient: RadialGradient(
              center: _align,
              radius: 0.9,
              colors: [
                widget.glow.withValues(alpha: _hover ? 0.10 : 0.0),
                Colors.transparent,
              ],
            ),
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

/// Small rounded tag.
class Tag extends StatefulWidget {
  final String text;
  final Color color;
  final bool filled;
  const Tag(
    this.text, {
    super.key,
    this.color = AppColors.teal,
    this.filled = false,
  });

  @override
  State<Tag> createState() => _TagState();
}

class _TagState extends State<Tag> {
  bool _h = false;
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _h = true),
      onExit: (_) => setState(() => _h = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(100),
          color: (_h || widget.filled)
              ? widget.color.withValues(alpha: 0.16)
              : Colors.white.withValues(alpha: 0.03),
          border: Border.all(
            color: (_h || widget.filled)
                ? widget.color.withValues(alpha: 0.5)
                : AppColors.line,
          ),
        ),
        child: Text(
          widget.text,
          style: AppText.body(
            13.5,
            color: (_h || widget.filled) ? widget.color : AppColors.text,
            weight: 500,
            height: 1.2,
          ),
        ),
      ),
    );
  }
}

enum BtnKind { primary, ghost }

class AppButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final BtnKind kind;
  final VoidCallback onTap;
  const AppButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon = Icons.arrow_outward_rounded,
    this.kind = BtnKind.primary,
  });

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _h = false;

  @override
  Widget build(BuildContext context) {
    final primary = widget.kind == BtnKind.primary;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _h = true),
      onExit: (_) => setState(() => _h = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(0, _h ? -3 : 0, 0),
          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 17),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(100),
            gradient: primary ? AppColors.gradient : null,
            color: primary
                ? null
                : Colors.white.withValues(alpha: _h ? 0.08 : 0.03),
            border: primary
                ? null
                : Border.all(color: _h ? AppColors.lineStrong : AppColors.line),
            boxShadow: primary
                ? [
                    BoxShadow(
                      color: AppColors.teal.withValues(alpha: _h ? 0.45 : 0.22),
                      blurRadius: _h ? 40 : 24,
                      offset: const Offset(0, 12),
                      spreadRadius: -6,
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.label,
                style: AppText.body(
                  15.5,
                  color: primary ? const Color(0xFF04120F) : AppColors.text,
                  weight: 600,
                  height: 1,
                ),
              ),
              if (widget.icon != null) ...[
                const SizedBox(width: 10),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  transform: Matrix4.translationValues(
                    _h ? 3 : 0,
                    _h ? -3 : 0,
                    0,
                  ),
                  child: Icon(
                    widget.icon,
                    size: 18,
                    color: primary ? const Color(0xFF04120F) : AppColors.text,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Copy text to clipboard and show a toast.
Future<void> copyWithToast(
  BuildContext context,
  String text,
  String what,
) async {
  await Clipboard.setData(ClipboardData(text: text));
  if (!context.mounted) return;
  final overlay = Overlay.of(context);
  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => Positioned(
      bottom: 36,
      left: 0,
      right: 0,
      child: IgnorePointer(
        child: Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutBack,
            builder: (context, v, child) => Opacity(
              opacity: v.clamp(0.0, 1.0),
              child: Transform.translate(
                offset: Offset(0, (1 - v) * 20),
                child: child,
              ),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.surfaceHi,
                borderRadius: BorderRadius.circular(100),
                border: Border.all(
                  color: AppColors.teal.withValues(alpha: 0.5),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.teal,
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '$what copied',
                    style: AppText.body(
                      14,
                      color: AppColors.text,
                      weight: 500,
                      height: 1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
  overlay.insert(entry);
  Future.delayed(const Duration(milliseconds: 1800), entry.remove);
}
