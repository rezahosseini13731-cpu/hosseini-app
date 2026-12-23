import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../core/theme/hosseini_theme.dart';
import 'screens/launch_screen.dart';
import 'shell/app_shell.dart';

class HosseiniApp extends StatefulWidget {
  const HosseiniApp({
    super.key,
    this.launchDuration = LaunchTiming.total,
    this.showLaunch = true,
  });

  final Duration launchDuration;
  final bool showLaunch;

  @override
  State<HosseiniApp> createState() => _HosseiniAppState();
}

class _HosseiniAppState extends State<HosseiniApp> {
  final _appearance = HosseiniThemeController.instance;

  @override
  void initState() {
    super.initState();
    _appearance.load();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _appearance,
    builder: (context, _) => MaterialApp(
      title: 'HOSSEINI REAL ESTATE',
      debugShowCheckedModeBanner: false,
      locale: const Locale('fa'),
      supportedLocales: const [Locale('fa')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: HosseiniTheme.forPalette(_appearance.palette),
      themeMode: ThemeMode.light,
      home: widget.showLaunch
          ? LaunchScreen(duration: widget.launchDuration)
          : const AppShell(),
    ),
  );
}
