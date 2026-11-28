import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../core/data.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import '../widgets/scroll.dart';

class ContactSection extends StatelessWidget {
  const ContactSection({super.key});

  @override
  Widget build(BuildContext context) {
    final size = Responsive.pick(
      context,
      mobile: 36.0,
      tablet: 56.0,
      desktop: 80.0,
    );
    final desktop = Responsive.width(context) >= 900;

    final cards = [
      _ContactCard(
        icon: Icons.mail_rounded,
        label: 'Email',
        value: Profile.email,
        color: AppColors.teal,
        onOpen: () => openUrl('mailto:${Profile.email}'),
        onCopy: () => copyWithToast(context, Profile.email, 'Email'),
      ),
      _ContactCard(
        icon: Icons.call_rounded,
        label: 'Phone',
        value: Profile.phone,
        color: AppColors.amber,
        onOpen: () => openUrl('tel:${Profile.phone.replaceAll('-', '')}'),
        onCopy: () => copyWithToast(context, Profile.phone, 'Phone number'),
      ),
      _ContactCard(
        icon: Icons.link_rounded,
        label: 'LinkedIn',
        value: Profile.linkedinLabel,
        color: AppColors.blue,
        onOpen: () => openUrl(Profile.linkedin),
        onCopy: () => copyWithToast(context, Profile.linkedin, 'LinkedIn link'),
      ),
      _ContactCard(
        icon: Icons.code_rounded,
        svg: 'assets/icons/github.svg',
        label: 'GitHub',
        value: Profile.githubLabel,
        color: AppColors.violet,
        onOpen: () => openUrl(Profile.github),
        onCopy: () => copyWithToast(context, Profile.github, 'GitHub link'),
      ),
    ];

    return Section(
      bottom: 40,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Reveal(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '07',
                  style: AppText.mono(12, color: AppColors.teal, weight: 600),
                ),
                const SizedBox(width: 12),
                Container(width: 36, height: 1, color: AppColors.lineStrong),
                const SizedBox(width: 12),
                Text('CONTACT', style: AppText.mono(12)),
              ],
            ),
          ),
          const SizedBox(height: 26),
          Reveal(
            delay: const Duration(milliseconds: 80),
            child: _Pitch(
              question: 'Got an Idea?',
              answer: "Let's Turn It Into an App.",
              size: size,
            ),
          ),
          SizedBox(height: size * 0.45),
          Reveal(
            delay: const Duration(milliseconds: 160),
            child: _Pitch(
              question: 'Got a Problem?',
              answer: "Let's Engineer a Solution.",
              size: size,
              color: AppColors.blue,
            ),
          ),
          const SizedBox(height: 28),
          Reveal(
            delay: const Duration(milliseconds: 160),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Text(
                "Tell me what you have in mind and let's talk about how to build it. Say hello.",
                style: AppText.body(18),
              ),
            ),
          ),
          const SizedBox(height: 36),
          Reveal(
            delay: const Duration(milliseconds: 220),
            child: Wrap(
              spacing: 14,
              runSpacing: 14,
              children: [
                AppButton(
                  label: 'Email me',
                  icon: Icons.mail_outline_rounded,
                  onTap: () => openUrl('mailto:${Profile.email}'),
                ),
                AppButton(
                  label: 'Download résumé',
                  icon: Icons.download_rounded,
                  kind: BtnKind.ghost,
                  onTap: () => openUrl(Profile.resumePath),
                ),
              ],
            ),
          ),
          const SizedBox(height: 64),
          LayoutBuilder(
            builder: (context, box) {
              const gap = 18.0;
              final width = desktop ? (box.maxWidth - gap) / 2 : box.maxWidth;
              return Wrap(
                spacing: gap,
                runSpacing: desktop ? gap : 14,
                children: [
                  for (var i = 0; i < cards.length; i++)
                    SizedBox(
                      width: width,
                      child: Reveal(
                        delay: Duration(milliseconds: 100 * i),
                        child: cards[i],
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 90),
          const _Footer(),
        ],
      ),
    );
  }
}

/// A bold question with its answer underneath in gradient-accent italic.
class _Pitch extends StatelessWidget {
  final String question;
  final String answer;
  final double size;
  final Color color;
  const _Pitch({
    required this.question,
    required this.answer,
    required this.size,
    this.color = AppColors.teal,
  });

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: AppText.display(size, height: 1.08, spacing: -0.035),
        children: [
          TextSpan(text: '$question\n'),
          accent(answer, size, color: color),
        ],
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  final IconData icon;

  /// Brand logo shown instead of [icon].
  final String? svg;
  final String label;
  final String value;
  final Color color;
  final VoidCallback onOpen;
  final VoidCallback onCopy;
  const _ContactCard({
    required this.icon,
    this.svg,
    required this.label,
    required this.value,
    required this.color,
    required this.onOpen,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    return GlowCard(
      glow: color,
      onTap: onOpen,
      padding: const EdgeInsets.all(26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: color.withValues(alpha: 0.13),
                ),
                child: svg == null
                    ? Icon(icon, color: color, size: 22)
                    : Center(
                        child: SvgPicture.asset(
                          svg!,
                          width: 22,
                          height: 22,
                          colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
                        ),
                      ),
              ),
              const Spacer(),
              _CopyBtn(onTap: onCopy, color: color),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            label.toUpperCase(),
            style: AppText.mono(11, color: AppColors.textFaint, spacing: 0.16),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: AppText.body(
              17,
              color: AppColors.text,
              weight: 500,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _CopyBtn extends StatefulWidget {
  final VoidCallback onTap;
  final Color color;
  const _CopyBtn({required this.onTap, required this.color});

  @override
  State<_CopyBtn> createState() => _CopyBtnState();
}

class _CopyBtnState extends State<_CopyBtn> {
  bool _h = false;
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _h = true),
      onExit: (_) => setState(() => _h = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(100),
            color: _h
                ? widget.color.withValues(alpha: 0.16)
                : Colors.transparent,
            border: Border.all(
              color: _h ? widget.color.withValues(alpha: 0.5) : AppColors.line,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.copy_rounded,
                size: 14,
                color: _h ? widget.color : AppColors.textDim,
              ),
              const SizedBox(width: 6),
              Text(
                'COPY',
                style: AppText.mono(
                  10.5,
                  color: _h ? widget.color : AppColors.textDim,
                  spacing: 0.12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    final narrow = Responsive.isMobile(context);
    final left = Text(
      '© ${DateTime.now().year} ${Profile.name}',
      style: AppText.mono(11.5, color: AppColors.textFaint),
    );
    final right = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Designed & built with ',
          style: AppText.mono(11.5, color: AppColors.textFaint),
        ),
        const Icon(Icons.flutter_dash_rounded, size: 16, color: AppColors.blue),
        Text(' Flutter', style: AppText.mono(11.5, color: AppColors.textDim)),
      ],
    );
    final source = MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => openUrl(Profile.sourceCode),
        child: Text(
          'View source on GitHub ↗',
          style: AppText.mono(11.5, color: AppColors.teal),
        ),
      ),
    );
    return Container(
      padding: const EdgeInsets.only(top: 28),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: narrow
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                left,
                const SizedBox(height: 12),
                source,
                const SizedBox(height: 12),
                right,
              ],
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [left, source, right],
            ),
    );
  }
}
