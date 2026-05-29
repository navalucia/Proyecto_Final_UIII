import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AnimatedCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double elevation;
  final BorderRadius? borderRadius;

  const AnimatedCard({super.key, required this.child, this.onTap, this.elevation = 2, this.borderRadius});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: AppTheme.animDuration,
      curve: AppTheme.animCurve,
      decoration: AppTheme.cardDecoration(elevation: elevation),
      child: Material(
        color: Colors.transparent,
        borderRadius: borderRadius ?? AppTheme.cardRadius,
        child: InkWell(
          borderRadius: borderRadius ?? AppTheme.cardRadius,
          onTap: onTap,
          child: child,
        ),
      ),
    );
  }
}