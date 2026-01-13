import 'package:flutter/material.dart';
import 'dart:ui';
import '../theme/app_theme.dart';

class AnimatedBackground extends StatefulWidget {
  final Widget child;
  const AnimatedBackground({super.key, required this.child});

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with TickerProviderStateMixin {
  late final AnimationController _controller1;
  late final AnimationController _controller2;
  late final Animation<Offset> _offsetAnimation1;
  late final Animation<Offset> _offsetAnimation2;

  @override
  void initState() {
    super.initState();

    // Orb 1 Animation (Float 1)
    _controller1 = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat(reverse: true);

    _offsetAnimation1 = Tween<Offset>(
      begin: const Offset(0, 0),
      end: const Offset(0.2, 0.1), // Translating slightly relative to size
    ).animate(CurvedAnimation(parent: _controller1, curve: Curves.easeInOut));

    // Orb 2 Animation (Float 2)
    _controller2 = AnimationController(
      duration: const Duration(seconds: 25),
      vsync: this,
    )..repeat(reverse: true);

    _offsetAnimation2 = Tween<Offset>(
      begin: const Offset(0, 0),
      end: const Offset(-0.15, -0.1),
    ).animate(CurvedAnimation(parent: _controller2, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller1.dispose();
    _controller2.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // 1. Base Gradient Layer - Cream variations
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFFFF8E1), // Cream
                Color(0xFFFFE4C4), // Bisque (slightly peach)
                Color(0xFFFFF8E1), // Cream
              ],
            ),
          ),
        ),

        // 2. Floating Orbs (Using Positioned + SlideTransition)
        // Orb 1 (Top Left) - Coral
        Positioned(
          top: -100,
          left: -100,
          child: SlideTransition(
            position: _offsetAnimation1,
            child: Container(
              width: 500,
              height: 500,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppTheme.primaryAccent.withValues(
                      alpha: 0.15,
                    ), // Coral with transparency
                    Colors.transparent,
                  ],
                ),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
                child: Container(color: Colors.transparent),
              ),
            ),
          ),
        ),

        // Orb 2 (Bottom Right) - Sunny Yellow
        Positioned(
          bottom: -150,
          right: -150,
          child: SlideTransition(
            position: _offsetAnimation2,
            child: Container(
              width: 600,
              height: 600,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppTheme.sunnyYellow.withValues(
                      alpha: 0.2,
                    ), // Sunny Yellow with transparency
                    Colors.transparent,
                  ],
                ),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
                child: Container(color: Colors.transparent),
              ),
            ),
          ),
        ),

        // 3. Child Content
        widget.child,
      ],
    );
  }
}
