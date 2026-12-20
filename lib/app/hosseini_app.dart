import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../core/theme/hosseini_theme.dart';
import 'screens/launch_screen.dart';
import 'shell/app_shell.dart';

class HosseiniApp extends StatelessWidget {
  const HosseiniApp({
    super.key,
    this.launchDuration = LaunchTiming.total,
    this.showLaunch = true,
  });

  final Duration launchDuration;
  final bool showLaunch;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'HOSSEINI REAL ESTATE',
        debugShowCheckedModeBanner: false,
        locale: const Locale('fa'),
        supportedLocales: const [Locale('fa')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: HosseiniTheme.light,
        // Keep the app on the approved light palette until the owner supplies
        // and approves a separate dark-mode palette.
        themeMode: ThemeMode.light,
        home: showLaunch
            ? LaunchScreen(duration: launchDuration)
            : const AppShell(),
      );
}
