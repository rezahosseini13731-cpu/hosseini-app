import 'package:flutter/material.dart';

/// Shared HOSSEINI identity for the launch screen and assistant entry point.
class HosseiniOrb extends StatelessWidget {
  const HosseiniOrb({super.key, this.size = 64});
  final double size;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * .055),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: const Alignment(-.35, -.42),
          radius: .95,
          colors: dark
              ? const [Color(0xFF52656B), Color(0xFF26383F), Color(0xFF17232D)]
              : const [Color(0xFFFFFFFF), Color(0xFFE9F0EF), Color(0xFFD4E0DE)],
          stops: const [0, .62, 1],
        ),
        border: Border.all(
          color: dark ? Colors.white.withValues(alpha: .28) : Colors.white.withValues(alpha: .9),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: (dark ? const Color(0xFF8BAEAA) : const Color(0xFF6D9691)).withValues(alpha: .20),
            blurRadius: size * .22,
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
              border: Border.all(color: Colors.white.withValues(alpha: .24)),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: .34),
                  Colors.white.withValues(alpha: .015),
                  const Color(0xFF7FA6A1).withValues(alpha: .10),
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
