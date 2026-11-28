import 'package:material_ui/material_ui.dart';

/// The cut-out portrait, with its bottom and sides faded into the page so the
/// photo's own edges never show.
class Portrait extends StatelessWidget {
  final double size;
  const Portrait({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (r) => const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white, Colors.white, Colors.transparent],
          stops: [0, 0.76, 1],
        ).createShader(r),
        child: ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (r) => const LinearGradient(
            colors: [
              Colors.transparent,
              Colors.white,
              Colors.white,
              Colors.transparent,
            ],
            stops: [0, 0.14, 0.86, 1],
          ).createShader(r),
          child: Image.asset(
            'assets/images/hero.png',
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
          ),
        ),
      ),
    );
  }
}
