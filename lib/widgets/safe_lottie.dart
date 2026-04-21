import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

/// A wrapper around Lottie.asset that falls back to a simple
/// CircularProgressIndicator on Flutter Web (where Lottie crashes CanvasKit).
class SafeLottie extends StatelessWidget {
  final String asset;
  final double? width;
  final double? height;
  final bool repeat;
  final bool? animate;
  final BoxFit? fit;
  final void Function(LottieComposition)? onLoaded;

  const SafeLottie({
    super.key,
    required this.asset,
    this.width,
    this.height,
    this.repeat = true,
    this.animate,
    this.fit,
    this.onLoaded,
  });

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return SizedBox(
        width: width ?? 100,
        height: height ?? 100,
        child: const Center(
          child: CircularProgressIndicator(strokeWidth: 2.5),
        ),
      );
    }

    return Lottie.asset(
      asset,
      width: width,
      height: height,
      repeat: repeat,
      animate: animate,
      fit: fit,
      onLoaded: onLoaded,
    );
  }
}
