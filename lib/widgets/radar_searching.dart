import 'package:flutter/material.dart';

class RadarSearching extends StatefulWidget {
  final double size;
  final Widget? centerChild;

  const RadarSearching({super.key, this.size = 200, this.centerChild});

  @override
  State<RadarSearching> createState() => _RadarSearchingState();
}

class _RadarSearchingState extends State<RadarSearching>
    with TickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Ripples
          _buildRipple(0.0),
          _buildRipple(0.25),
          _buildRipple(0.50),
          _buildRipple(0.75),

          // Center Avatar/Content
          if (widget.centerChild != null)
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF004E64).withValues(alpha: 0.5),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: widget.centerChild,
            ),

          // Text Label
          Positioned(bottom: 0, child: _buildFadingText()),
        ],
      ),
    );
  }

  Widget _buildRipple(double startDelay) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        // Calculate progress with offset
        double progress = (_controller.value + startDelay) % 1.0;
        double opacity = 1.0 - progress;
        double scale = 1.0 + (progress * 1.5); // Tune this for expansion size

        return Transform.scale(
          scale: scale,
          child: Container(
            width: 100, // Initial size same as center
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(
                  0xFF004E64,
                ).withValues(alpha: opacity * 0.5), // Deep Teal fading out
                width: 2,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFadingText() {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        // Simple fade in/out repeatedly

        return Opacity(
          opacity: _controller.value < 0.5
              ? _controller.value * 2
              : (1 - _controller.value) * 2, // Triangle wave 0->1->0
          child: const Padding(
            padding: EdgeInsets.only(top: 150), // Push below radar
            child: Text(
              "Finding a trusted connection...",
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16,
                fontWeight: FontWeight.w300,
                letterSpacing: 1.2,
              ),
            ),
          ),
        );
      },
    );
  }
}
