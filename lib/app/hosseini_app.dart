import 'package:flutter/material.dart';
import '../core/theme/hosseini_theme.dart';
import 'shell/app_shell.dart';
class HosseiniApp extends StatelessWidget {
  const HosseiniApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'HOSSEINI REAL ESTATE', debugShowCheckedModeBanner: false,
    locale: const Locale('fa'), supportedLocales: const [Locale('fa')],
    theme: HosseiniTheme.light, darkTheme: HosseiniTheme.dark,
    themeMode: ThemeMode.system, home: const AppShell(),
  );
}
