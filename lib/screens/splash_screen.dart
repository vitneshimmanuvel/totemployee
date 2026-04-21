import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../config/theme.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback onFinish;
  const SplashScreen({super.key, required this.onFinish});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background image
          Image.network(
            'https://i.pinimg.com/736x/79/8b/5b/798b5b85d167cd4d18542a962a72c6dc.jpg',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(color: AppColors.darkBg),
          ),
          // Dark overlay
          Container(color: Colors.black.withValues(alpha: 0.7)),
          
          Center(
            child: Lottie.asset(
              'assets/animations/tot.json',
              repeat: false,
              onLoaded: (composition) {
                Future.delayed(composition.duration, () {
                  if (mounted) widget.onFinish();
                });
              },
            ),
          ),
        ],
      ),
    );
  }
}
