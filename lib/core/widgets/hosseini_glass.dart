import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../theme/hosseini_theme.dart';

/// Reusable frosted-glass surface for HOSSEINI UI components.
///
/// Keeps the approved glass materials centralized while allowing callers to
/// choose geometry and inner spacing for different component sizes.
class HosseiniGlass extends StatelessWidget {
  const HosseiniGlass({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
    this.padding,
    this.blurSigma = 18,
  }) : assert(blurSigma >= 0);

  final Widget child;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry? padding;
  final double blurSigma;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: const [
          BoxShadow(
            color: HColors.glassRing,
            blurRadius: 14,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: HColors.glassFill,
              border: Border.all(color: HColors.glassBorder),
            ),
            child: Padding(
              padding: padding ?? EdgeInsets.zero,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
