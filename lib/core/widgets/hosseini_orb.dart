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
            HColors.orbLaunchCanvas,
            HColors.orbLaunchAccent,
          ],
          stops: [0, .62, 1],
        ),
        border: Border.all(
          color: HColors.orbBorder,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: HColors.orbGlow,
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
              border: Border.all(color: HColors.orbInnerBorder),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  HColors.orbSheenStrong,
                  HColors.orbSheenSoft,
                  HColors.orbInnerAccent,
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