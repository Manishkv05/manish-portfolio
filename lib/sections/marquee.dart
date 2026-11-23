import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../core/data.dart';
import '../core/theme.dart';

/// Endless horizontally-drifting keyword band.
class MarqueeBand extends StatefulWidget {
  const MarqueeBand({super.key});

  @override
  State<MarqueeBand> createState() => _MarqueeBandState();
}

class _MarqueeBandState extends State<MarqueeBand>
    with SingleTickerProviderStateMixin {
  final _ctrl = ScrollController();
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  double _x = 0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((e) {
      final dt = _last == Duration.zero
          ? 0.016
          : (e - _last).inMicroseconds / 1e6;
      _last = e;
      _x += dt * 55;
      if (_ctrl.hasClients && _ctrl.position.hasContentDimensions) {
        _ctrl.jumpTo(_x);
      }
    })..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final words = Profile.marquee;
    final size = Responsive.pick(context, mobile: 30.0, desktop: 46.0);
    return Container(
      decoration: const BoxDecoration(
        border: Border.symmetric(horizontal: BorderSide(color: AppColors.line)),
        color: Color(0x6606080F),
      ),
      height: size * 2.3,
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (r) => const LinearGradient(
          colors: [
            Colors.transparent,
            Colors.white,
            Colors.white,
            Colors.transparent,
          ],
          stops: [0, 0.08, 0.92, 1],
        ).createShader(r),
        child: ListView.builder(
          controller: _ctrl,
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          itemBuilder: (context, i) {
            final w = words[i % words.length];
            final serif = i.isOdd;
            return Row(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Text(
                    w,
                    style: serif
                        ? AppText.serif(size * 1.1, color: AppColors.teal)
                        : AppText.display(
                            size,
                            color: AppColors.text,
                            weight: 600,
                            height: 1,
                            spacing: -0.02,
                          ),
                  ),
                ),
                Icon(
                  Icons.auto_awesome_rounded,
                  size: size * 0.4,
                  color: AppColors.textFaint,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
