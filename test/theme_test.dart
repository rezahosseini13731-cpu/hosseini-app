import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:hosseini_app/app/hosseini_app.dart';
import 'package:hosseini_app/core/theme/hosseini_theme.dart';

void main() {
  test('four palettes provide coherent light and matte graphite themes', () {
    final sage = HosseiniTheme.forPalette(HosseiniPalette.sageGreen);
    final ice = HosseiniTheme.forPalette(HosseiniPalette.iceBlue);
    final champagne = HosseiniTheme.forPalette(HosseiniPalette.warmChampagne);
    final graphite = HosseiniTheme.forPalette(HosseiniPalette.matteGraphite);

    expect(sage.brightness, Brightness.light);
    expect(ice.brightness, Brightness.light);
    expect(champagne.brightness, Brightness.light);
    expect(graphite.brightness, Brightness.dark);
    expect(sage.scaffoldBackgroundColor, const Color(0xFFF3F6F2));
    expect(ice.scaffoldBackgroundColor, const Color(0xFFF2F5F7));
    expect(champagne.scaffoldBackgroundColor, const Color(0xFFF8F5EF));
    expect(graphite.scaffoldBackgroundColor, const Color(0xFF252E2B));
    for (final theme in [sage, ice, champagne, graphite]) {
      expect(theme.textTheme.bodyMedium?.fontFamily, 'Vazirmatn');
      expect(theme.colorScheme.surface, isNotNull);
    }
  });

  testWidgets('application starts with the default sage palette and does not follow system brightness', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const HosseiniApp());
    await tester.pumpAndSettle();
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.light);
    expect(app.theme?.brightness, Brightness.light);
    expect(app.theme?.scaffoldBackgroundColor, const Color(0xFFF3F6F2));
  });
}
