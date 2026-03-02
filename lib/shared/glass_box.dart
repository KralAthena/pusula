import 'dart:ui';
import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

class GlassBox extends StatelessWidget {
  final Widget child;
  final double radius;
  final EdgeInsets padding;
  final double blur;
  final Color baseColor;

  const GlassBox({
    super.key,
    required this.child,
    this.radius = 24.0,
    this.padding = const EdgeInsets.all(20),
    this.blur = 15.0,
    this.baseColor = AppTheme.glassWhite,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          decoration: BoxDecoration(
            color: baseColor,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.1),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 20,
                spreadRadius: -5,
              ),
            ],
          ),
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}
