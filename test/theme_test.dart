import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:hosseini_app/app/hosseini_app.dart';
import 'package:hosseini_app/core/theme/hosseini_theme.dart';

void main() {
  test('light theme uses the owner-provided icy palette', () {
    final theme = HosseiniTheme.light;

    expect(theme.brightness, Brightness.light);
    expect(theme.scaffoldBackgroundColor, const Color(0xFFF5FBFF));
    expect(theme.colorScheme.primary, const Color(0xFF78C6FF));
    expect(theme.colorScheme.secondary, const Color(0xFF9DD7FF));
    expect(theme.colorScheme.surface, const Color(0xFFEAF7FF));
    expect(theme.cardTheme.color, const Color(0xFFEAF7FF));
    expect(theme.inputDecorationTheme.fillColor, const Color(0xFFEAF7FF));
  });

  testWidgets('application does not select an unapproved system dark theme', (tester) async {
    await tester.pumpWidget(const HosseiniApp());

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.light);
    expect(app.darkTheme, isNull);
    expect(app.theme?.brightness, Brightness.light);
  });
}
