import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class GlassContainer extends StatelessWidget {
  final Widget child;
  final double blur;
  final double opacity;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final BorderRadius? borderRadius;
  final Color? color;
  final double? width;
  final double? height;
  final AlignmentGeometry? alignment;

  const GlassContainer({
    super.key,
    required this.child,
    this.blur = 12.0, // Reduced blur from 20 to 12
    this.opacity = 0.8, // Increased opacity from 0.25 to 0.8
    this.padding = const EdgeInsets.all(20),
    this.margin,
    this.borderRadius,
    this.color,
    this.width,
    this.height,
    this.alignment,
  });

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? BorderRadius.circular(24);

    return Container(
      width: width,
      height: height,
      alignment: alignment,
      margin: margin,
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: 0.04,
            ), // Reduced shadow to be subtle
            offset: const Offset(0, 8),
            blurRadius: 20,
          ),
          BoxShadow(
            color: AppTheme.primaryAccent.withValues(alpha: 0.02),
            offset: const Offset(0, 16),
            blurRadius: 40,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              // Logic: If color is provided, use its alpha. If not, use white with default opacity.
              // If color is provided, wait... if user passes color with alpha, we shouldn't override it with opacity prop
              // UNLESS opacity prop is explicitly meant to override.
              // But 'opacity' has a default value (0.8).
              // So we should fallback: color ?? Colors.white.withValues(alpha: opacity)
              // This allows user to pass Color(0xFF...).withValues(alpha: 0.5) and it works.
              // While existing calls like GlassContainer(opacity: 0.2) imply White with 0.2.
              color: color ?? Colors.white.withValues(alpha: opacity),
              borderRadius: radius,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.5), // Softer border
                width: 1.5,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
