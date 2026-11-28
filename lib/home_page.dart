import 'package:material_ui/material_ui.dart';

import 'core/theme.dart';
import 'sections/about.dart';
import 'sections/certificates.dart';
import 'sections/contact.dart';
import 'sections/experience.dart';
import 'sections/hero.dart';
import 'sections/marquee.dart';
import 'sections/nav_bar.dart';
import 'sections/offline_lab.dart';
import 'sections/skills.dart';
import 'sections/work.dart';
import 'widgets/aurora.dart';
import 'widgets/scroll.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _scroll = ScrollController();
  final _active = ValueNotifier<int>(-1);
  final _progress = ValueNotifier<double>(0);

  // About, Skills, Experience, Lab, Work, Contact — same order as [navItems].
  final _keys = List.generate(navItems.length, (_) => GlobalKey());

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.dispose();
    _active.dispose();
    _progress.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    final max = _scroll.position.maxScrollExtent;
    _progress.value = max <= 0 ? 0 : (_scroll.offset / max).clamp(0.0, 1.0);

    final vh = MediaQuery.sizeOf(context).height;
    var current = -1;
    for (var i = 0; i < _keys.length; i++) {
      final ro = _keys[i].currentContext?.findRenderObject();
      if (ro is RenderBox && ro.attached) {
        if (ro.localToGlobal(Offset.zero).dy < vh * 0.5) current = i;
      }
    }
    if (current != _active.value) _active.value = current;
  }

  void _goTo(int i) {
    final ctx = _keys[i].currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 1100),
      curve: Curves.easeInOutCubic,
    );
  }

  void _top() => _scroll.animateTo(
    0,
    duration: const Duration(milliseconds: 1000),
    curve: Curves.easeInOutCubic,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        children: [
          const Positioned.fill(child: AuroraBackground()),
          SmoothScroll(
            controller: _scroll,
            child: Column(
              children: [
                HeroSection(onWork: () => _goTo(4), onContact: () => _goTo(5)),
                const MarqueeBand(),
                AboutSection(key: _keys[0]),
                SkillsSection(key: _keys[1]),
                ExperienceSection(key: _keys[2]),
                OfflineLab(key: _keys[3]),
                WorkSection(key: _keys[4]),
                const CertificatesSection(),
                ContactSection(key: _keys[5]),
              ],
            ),
          ),
          // Full-screen so the mobile menu has room to open.
          Positioned.fill(
            child: NavBar(active: _active, onSelect: _goTo, onHome: _top),
          ),
          // Scroll progress hairline
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 3,
            child: IgnorePointer(
              child: ValueListenableBuilder<double>(
                valueListenable: _progress,
                builder: (context, p, _) => Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: p,
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: AppColors.gradient,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
