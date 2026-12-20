import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/hosseini_theme.dart';
import '../shell/app_shell.dart';

abstract final class LaunchTiming {
  static const fadeIn = Duration(milliseconds: 450);
  static const total = Duration(milliseconds: 2200);
  static const fadeOut = Duration(milliseconds: 280);
}

typedef LaunchImagePrecache = Future<void> Function(
  ImageProvider<Object> provider,
  BuildContext context,
);

class LaunchScreen extends StatefulWidget {
  const LaunchScreen({
    super.key,
    this.duration = LaunchTiming.total,
    this.precache,
  });

  final Duration duration;
  final LaunchImagePrecache? precache;

  @override
  State<LaunchScreen> createState() => _LaunchScreenState();
}

class _LaunchScreenState extends State<LaunchScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fadeInController = AnimationController(
    vsync: this,
    duration: LaunchTiming.fadeIn,
  );

  Timer? _displayTimer;
  bool _precacheStarted = false;
  bool _ready = false;
  bool _showHome = false;
  bool _reducedMotion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_precacheStarted) return;

    _precacheStarted = true;
    final media = MediaQuery.of(context);
    _reducedMotion = media.disableAnimations || media.accessibleNavigation;

    // Preload before starting the logo animation so the mascot never pops in.
    final logoProvider = const AssetImage('logo.png');
    final preload = widget.precache ??
        (provider, imageContext) => precacheImage(provider, imageContext);
    preload(logoProvider, context).then((_) {
      if (!mounted) return;
      setState(() => _ready = true);
      if (_reducedMotion) {
        _fadeInController.value = 1;
      } else {
        _fadeInController.forward();
      }
      // The duration is the complete pre-transition display time, including
      // the fade-in. This app currently has no separate startup task to await.
      _displayTimer = Timer(widget.duration, () {
        if (mounted) setState(() => _showHome = true);
      });
    });
  }

  @override
  void dispose() {
    _displayTimer?.cancel();
    _fadeInController.dispose();
    super.dispose();
  }

  Widget _buildSplash() => PopScope(
        key: const ValueKey<String>('launch-splash'),
        canPop: false,
        child: Scaffold(
          backgroundColor: HColors.canvas,
          body: Center(
            child: _ready
                ? AnimatedBuilder(
                    animation: _fadeInController,
                    builder: (context, _) {
                      final progress = _reducedMotion
                          ? 1.0
                          : Curves.easeOutCubic.transform(
                              _fadeInController.value,
                            );
                      return Opacity(
                        opacity: progress,
                        child: Transform.scale(
                          scale: _reducedMotion ? 1 : .96 + (.04 * progress),
                          child: Image.asset(
                            'logo.png',
                            width: 140,
                            height: 140,
                            fit: BoxFit.contain,
                            filterQuality: FilterQuality.high,
                          ),
                        ),
                      );
                    },
                  )
                : const SizedBox.shrink(),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
        duration: _reducedMotion ? Duration.zero : LaunchTiming.fadeOut,
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeOut,
        transitionBuilder: (child, animation) =>
            FadeTransition(opacity: animation, child: child),
        child: _showHome
            ? const AppShell(key: ValueKey<String>('launch-home'))
            : _buildSplash(),
      );
}
