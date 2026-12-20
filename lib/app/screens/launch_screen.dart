import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/hosseini_theme.dart';
import '../shell/app_shell.dart';

abstract final class LaunchTiming {
  static const fadeIn = Duration(milliseconds: 320);
  static const breathingDelay = Duration(seconds: 2);
  static const breathingCycle = Duration(milliseconds: 2800);
  static const lightSweepCycle = Duration(seconds: 6);
  static const fadeOut = Duration(milliseconds: 180);
}

typedef LaunchImagePrecache = Future<void> Function(
  ImageProvider<Object> provider,
  BuildContext context,
);

typedef LaunchInitializer = Future<void> Function();

class LaunchScreen extends StatefulWidget {
  const LaunchScreen({
    super.key,
    this.initialize,
    this.precache,
  });

  /// Optional asynchronous app-startup work. The splash exits as soon as this
  /// work and logo precaching are complete; it never imposes a minimum delay.
  final LaunchInitializer? initialize;
  final LaunchImagePrecache? precache;

  @override
  State<LaunchScreen> createState() => _LaunchScreenState();
}

class _LaunchScreenState extends State<LaunchScreen>
    with TickerProviderStateMixin {
  late final AnimationController _fadeInController = AnimationController(
    vsync: this,
    duration: LaunchTiming.fadeIn,
  );

  late final AnimationController _breathingController = AnimationController(
    vsync: this,
    duration: LaunchTiming.breathingCycle,
  );

  late final AnimationController _lightSweepController = AnimationController(
    vsync: this,
    duration: LaunchTiming.lightSweepCycle,
  );

  Timer? _breathingTimer;
  bool _precacheStarted = false;
  bool _logoReady = false;
  bool _startupReady = false;
  bool _breathingThresholdPassed = false;
  bool _showHome = false;
  bool _reducedMotion = false;

  @override
  void initState() {
    super.initState();
    _breathingTimer = Timer(LaunchTiming.breathingDelay, () {
      _breathingThresholdPassed = true;
      _maybeStartBreathing();
    });
    _runStartup();
  }

  Future<void> _runStartup() async {
    try {
      await (widget.initialize?.call() ?? Future<void>.value());
    } catch (error, stackTrace) {
      // Do not strand the owner on the splash screen. Report the startup
      // failure and let AppShell's own error/recovery UI handle it.
      FlutterError.reportError(FlutterErrorDetails(
        exception: error,
        stack: stackTrace,
        library: 'HOSSEINI launch startup',
      ));
    }

    if (!mounted) return;
    _startupReady = true;
    _maybeFinish();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_precacheStarted) return;

    _precacheStarted = true;
    final media = MediaQuery.of(context);
    _reducedMotion = media.disableAnimations || media.accessibleNavigation;

    final logoProvider = const AssetImage('logo.png');
    final preload = widget.precache ??
        (provider, imageContext) => precacheImage(provider, imageContext);
    preload(logoProvider, context).then((_) {
      if (!mounted) return;
      setState(() => _logoReady = true);
      if (_reducedMotion) {
        _fadeInController.value = 1;
      } else {
        _fadeInController.forward();
      }
      _maybeStartBreathing();
      _maybeFinish();
    }).catchError((Object error, StackTrace stackTrace) {
      FlutterError.reportError(FlutterErrorDetails(
        exception: error,
        stack: stackTrace,
        library: 'HOSSEINI launch logo precache',
      ));
      if (!mounted) return;
      setState(() => _logoReady = true);
      if (_reducedMotion) {
        _fadeInController.value = 1;
      } else {
        _fadeInController.forward();
      }
      _maybeStartBreathing();
      _maybeFinish();
    });
  }

  void _maybeStartBreathing() {
    if (!mounted ||
        !_logoReady ||
        _startupReady ||
        !_breathingThresholdPassed ||
        _reducedMotion ||
        _breathingController.isAnimating) {
      return;
    }
    _breathingController.repeat(reverse: true);
    _lightSweepController.repeat();
  }

  void _maybeFinish() {
    if (!mounted || !_logoReady || !_startupReady || _showHome) return;
    _breathingTimer?.cancel();
    _breathingController.stop();
    _lightSweepController.stop();
    setState(() => _showHome = true);
  }

  @override
  void dispose() {
    _breathingTimer?.cancel();
    _fadeInController.dispose();
    _breathingController.dispose();
    _lightSweepController.dispose();
    super.dispose();
  }

  Widget _buildSplash() => PopScope(
        key: const ValueKey<String>('launch-splash'),
        canPop: false,
        child: Scaffold(
          backgroundColor: HColors.canvas,
          body: Center(
            child: _logoReady
                ? AnimatedBuilder(
                    animation: Listenable.merge([
                      _fadeInController,
                      _breathingController,
                      _lightSweepController,
                    ]),
                    builder: (context, _) {
                      final fade = _reducedMotion
                          ? 1.0
                          : Curves.easeOutCubic.transform(
                              _fadeInController.value,
                            );
                      final breath = _breathingController.isAnimating
                          ? 0.90 +
                              (0.10 *
                                  Curves.easeInOut.transform(
                                    _breathingController.value,
                                  ))
                          : 1.0;
                      final logo = Image.asset(
                        'logo.png',
                        width: 140,
                        height: 140,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.high,
                      );
                      final sweepPhase = _lightSweepController.value;
                      final sweepStart = sweepPhase < 0.72
                          ? -2.0
                          : -2.0 + ((sweepPhase - 0.72) / 0.28 * 4.0);
                      final sweptLogo = _lightSweepController.isAnimating
                          ? ShaderMask(
                              key: const ValueKey<String>('launch-logo-light-sweep'),
                              blendMode: BlendMode.srcATop,
                              shaderCallback: (bounds) => LinearGradient(
                                begin: Alignment(sweepStart - 0.35, -1),
                                end: Alignment(sweepStart + 0.35, 1),
                                colors: [
                                  Colors.transparent,
                                  Colors.white.withValues(alpha: 0.14),
                                  Colors.transparent,
                                ],
                                stops: const [0, 0.5, 1],
                              ).createShader(bounds),
                              child: logo,
                            )
                          : logo;
                      return Opacity(
                        key: const ValueKey<String>('launch-logo-opacity'),
                        opacity: fade * breath,
                        child: sweptLogo,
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
