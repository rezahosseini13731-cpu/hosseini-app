import 'package:flutter/material.dart';

import '../theme/hosseini_theme.dart';

/// Shared HOSSEINI identity for the launch screen and assistant entry point.
class HosseiniOrb extends StatelessWidget {
  const HosseiniOrb({super.key, this.size = 64, this.flat = false});
  final double size;
  final bool flat;

  @override
  Widget build(BuildContext context) {
    if (flat) {
      return SizedBox(
        width: size,
        height: size,
        child: Image.asset('logo.png', fit: BoxFit.contain),
      );
    }
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * .055),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          center: Alignment(-.35, -.42),
          radius: .95,
          colors: [
            Colors.white,
            HColors.canvas,
            HColors.accent,
          ],
          stops: [0, .62, 1],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: .94),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: HColors.primary.withValues(alpha: .24),
            blurRadius: size * .24,
            spreadRadius: size * .015,
            offset: Offset(0, size * .07),
          ),
        ],
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: .38)),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: .56),
                  Colors.white.withValues(alpha: .025),
                  HColors.primary.withValues(alpha: .12),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(size * .035),
            child: Image.asset('logo.png', fit: BoxFit.contain),
          ),
        ],
      ),
    );
  }
}