import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

/// Buttery mouse-wheel scrolling for Flutter web.
///
/// Wheel/trackpad deltas move a *target*; every frame the real scroll
/// position eases toward it. Touch scrolling is untouched.
class SmoothScroll extends StatefulWidget {
  final ScrollController controller;
  final Widget child;
  const SmoothScroll({
    super.key,
    required this.controller,
    required this.child,
  });

  @override
  State<SmoothScroll> createState() => _SmoothScrollState();
}

class _SmoothScrollState extends State<SmoothScroll>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  double _target = 0;
  bool _selfJump = false;
  Duration _last = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick);
    widget.controller.addListener(_sync);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_sync);
    _ticker.dispose();
    super.dispose();
  }

  // Keep the target honest when something else moves the scroll
  // (nav buttons, scrollbar drag, touch).
  void _sync() {
    if (_selfJump || !widget.controller.hasClients) return;
    _target = widget.controller.offset;
  }

  void _onSignal(PointerSignalEvent e) {
    if (e is! PointerScrollEvent) return;
    GestureBinding.instance.pointerSignalResolver.register(e, (event) {
      final se = event as PointerScrollEvent;
      final c = widget.controller;
      if (!c.hasClients) return;
      if (!_ticker.isActive) _target = c.offset;
      _target = (_target + se.scrollDelta.dy).clamp(
        c.position.minScrollExtent,
        c.position.maxScrollExtent,
      );
      if (!_ticker.isActive) {
        _last = Duration.zero;
        _ticker.start();
      }
    });
  }

  void _tick(Duration elapsed) {
    final c = widget.controller;
    if (!c.hasClients) {
      _ticker.stop();
      return;
    }
    final dt = _last == Duration.zero
        ? 1 / 60
        : ((elapsed - _last).inMicroseconds / 1e6).clamp(0.001, 0.05);
    _last = elapsed;

    final pos = c.offset;
    final diff = _target - pos;
    if (diff.abs() < 0.5) {
      _selfJump = true;
      c.jumpTo(_target);
      _selfJump = false;
      _ticker.stop();
      return;
    }
    final step = diff * (1 - math.exp(-dt * 10));
    _selfJump = true;
    c.jumpTo(pos + step);
    _selfJump = false;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: widget.controller,
      physics: const ClampingScrollPhysics(),
      // The Listener must sit *inside* the scrollable so it registers with
      // the pointer-signal resolver first and wins over the default handler.
      child: Listener(onPointerSignal: _onSignal, child: widget.child),
    );
  }
}

/// Reports `true` (once) after the widget first scrolls into view.
class VisibleOnce extends StatefulWidget {
  final Widget Function(BuildContext context, bool visible) builder;
  final Duration delay;

  /// Fraction of viewport height; visible once the top crosses it.
  final double threshold;
  const VisibleOnce({
    super.key,
    required this.builder,
    this.delay = Duration.zero,
    this.threshold = 0.92,
  });

  @override
  State<VisibleOnce> createState() => _VisibleOnceState();
}

class _VisibleOnceState extends State<VisibleOnce> {
  bool _visible = false;
  bool _queued = false;
  ScrollPosition? _pos;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final p = Scrollable.maybeOf(context)?.position;
    if (p != _pos) {
      _pos?.removeListener(_check);
      _pos = p;
      _pos?.addListener(_check);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void dispose() {
    _pos?.removeListener(_check);
    super.dispose();
  }

  void _check() {
    if (_visible || _queued || !mounted) return;
    final ro = context.findRenderObject();
    if (ro is! RenderBox || !ro.attached || !ro.hasSize) return;
    final top = ro.localToGlobal(Offset.zero).dy;
    final vh = MediaQuery.sizeOf(context).height;
    if (top < vh * widget.threshold) {
      _queued = true;
      if (widget.delay == Duration.zero) {
        setState(() => _visible = true);
      } else {
        Future.delayed(widget.delay, () {
          if (mounted) setState(() => _visible = true);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_visible) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _check());
    }
    return widget.builder(context, _visible);
  }
}

/// Fade + rise when scrolled into view.
class Reveal extends StatelessWidget {
  final Widget child;
  final Duration delay;
  final double dy;
  final double dx;
  final Duration duration;
  final Curve curve;
  const Reveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.dy = 36,
    this.dx = 0,
    this.duration = const Duration(milliseconds: 900),
    this.curve = Curves.easeOutCubic,
  });

  @override
  Widget build(BuildContext context) {
    return VisibleOnce(
      delay: delay,
      builder: (context, v) => AnimatedOpacity(
        opacity: v ? 1 : 0,
        duration: duration,
        curve: curve,
        child: AnimatedContainer(
          duration: duration,
          curve: curve,
          transform: Matrix4.translationValues(v ? 0 : dx, v ? 0 : dy, 0),
          child: child,
        ),
      ),
    );
  }
}

/// Rebuilds [builder] with a 0..1 progress value as the widget travels
/// through the viewport.
///
/// `p = 0` when the widget's top is at [startAt] × viewport height,
/// `p = 1` when it reaches [endAt] × viewport height.
class ScrollProgress extends StatefulWidget {
  final Widget Function(BuildContext context, double p) builder;
  final double startAt;
  final double endAt;
  const ScrollProgress({
    super.key,
    required this.builder,
    this.startAt = 0.9,
    this.endAt = 0.3,
  });

  @override
  State<ScrollProgress> createState() => _ScrollProgressState();
}

class _ScrollProgressState extends State<ScrollProgress> {
  final _p = ValueNotifier<double>(0);
  ScrollPosition? _pos;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final p = Scrollable.maybeOf(context)?.position;
    if (p != _pos) {
      _pos?.removeListener(_update);
      _pos = p;
      _pos?.addListener(_update);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _update());
  }

  @override
  void dispose() {
    _pos?.removeListener(_update);
    _p.dispose();
    super.dispose();
  }

  void _update() {
    if (!mounted) return;
    final ro = context.findRenderObject();
    if (ro is! RenderBox || !ro.attached || !ro.hasSize) return;
    final top = ro.localToGlobal(Offset.zero).dy;
    final vh = MediaQuery.sizeOf(context).height;
    final a = vh * widget.startAt;
    final b = vh * widget.endAt;
    _p.value = ((a - top) / (a - b)).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _update());
    return ValueListenableBuilder<double>(
      valueListenable: _p,
      builder: (context, p, _) => widget.builder(context, p),
    );
  }
}

/// Text whose words light up one by one as it scrolls into view.
class WordReveal extends StatelessWidget {
  final String text;
  final TextStyle style;
  final Color dim;
  final Color lit;
  const WordReveal({
    super.key,
    required this.text,
    required this.style,
    this.dim = const Color(0xFF2A3348),
    this.lit = const Color(0xFFF2F5FA),
  });

  @override
  Widget build(BuildContext context) {
    final words = text.split(' ');
    return ScrollProgress(
      startAt: 0.85,
      endAt: 0.35,
      builder: (context, p) {
        final spans = <InlineSpan>[];
        for (var i = 0; i < words.length; i++) {
          final start = i / words.length;
          final t = ((p - start * 0.85) / 0.15).clamp(0.0, 1.0);
          spans.add(
            TextSpan(
              text: i == words.length - 1 ? words[i] : '${words[i]} ',
              style: style.copyWith(color: Color.lerp(dim, lit, t)),
            ),
          );
        }
        return RichText(text: TextSpan(children: spans));
      },
    );
  }
}
