import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:hosseini_app/app/hosseini_app.dart';
import 'package:hosseini_app/core/theme/hosseini_theme.dart';

void main() {
  test('light theme uses Cool Mist petrol tokens and Vazirmatn', () {
    final theme = HosseiniTheme.light;

    expect(theme.brightness, Brightness.light);
    expect(theme.scaffoldBackgroundColor, const Color(0xFFF1F4F7));
    expect(theme.colorScheme.primary, const Color(0xFF1F6F8B));
    expect(theme.colorScheme.secondary, const Color(0xFF2A8099));
    expect(theme.colorScheme.surface, const Color(0xFFFFFFFF));
    expect(theme.cardTheme.color, const Color(0xFFFFFFFF));
    expect(theme.inputDecorationTheme.fillColor, const Color(0xFFFFFFFF));
    expect(theme.textTheme.bodyMedium?.fontFamily, 'Vazirmatn');
  });

  testWidgets('application does not select an unapproved system dark theme', (tester) async {
    await tester.pumpWidget(const HosseiniApp(showLaunch: false));

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.light);
    expect(app.darkTheme, isNull);
    expect(app.theme?.brightness, Brightness.light);
  });
}
