import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../core/theme/hosseini_theme.dart';
import 'screens/launch_screen.dart';
import 'shell/app_shell.dart';

class HosseiniApp extends StatelessWidget {
  const HosseiniApp({
    super.key,
    this.initialize,
    this.showLaunch = true,
  });

  /// Optional asynchronous startup work. Keep network/provider calls out of
  /// this hook unless separately approved; local app initialization only.
  final LaunchInitializer? initialize;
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
            ? LaunchScreen(initialize: initialize)
            : const AppShell(),
      );
}
