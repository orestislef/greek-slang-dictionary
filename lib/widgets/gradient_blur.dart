import 'dart:ui';
import 'package:flutter/material.dart';

class GradientBlur extends StatelessWidget {
  final Widget child;
  final double maxBlur;
  final List<double> stops;

  const GradientBlur({
    super.key,
    required this.child,
    this.maxBlur = 20,
    this.stops = const [0.0, 0.6, 0.8, 1.0],
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Base content
        child,
        
        // Layer 1: Full blur at top (0-60% height)
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: maxBlur * 3,
          child: ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: maxBlur, sigmaY: maxBlur),
              child: Container(),
            ),
          ),
        ),
        
        // Layer 2: Medium blur (60-80% height)
        Positioned(
          top: maxBlur * 3,
          left: 0,
          right: 0,
          height: maxBlur * 1.5,
          child: ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: maxBlur * 0.5, sigmaY: maxBlur * 0.5),
              child: Container(),
            ),
          ),
        ),
        
        // Layer 3: Light blur (80-90% height)
        Positioned(
          top: maxBlur * 4.5,
          left: 0,
          right: 0,
          height: maxBlur * 1,
          child: ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: maxBlur * 0.2, sigmaY: maxBlur * 0.2),
              child: Container(),
            ),
          ),
        ),
        
        // Gradient overlay for color
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.purple.withValues(alpha: 0.8),
                Colors.purple.withValues(alpha: 0.5),
                Colors.purple.withValues(alpha: 0.2),
                Colors.transparent,
              ],
              stops: stops,
            ),
          ),
        ),
      ],
    );
  }
}
