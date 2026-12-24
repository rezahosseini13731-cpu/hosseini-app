import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:hosseini_app/core/theme/hosseini_theme.dart';
import 'package:hosseini_app/core/widgets/hosseini_glass.dart';

void main() {
  testWidgets('renders its child inside the shared frosted-glass treatment', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: HosseiniGlass(
            child: Text('Glass content'),
          ),
        ),
      ),
    );

    expect(find.text('Glass content'), findsOneWidget);
    expect(find.byType(ClipRRect), findsOneWidget);
    expect(find.byType(BackdropFilter), findsOneWidget);

    final glass = tester.widget<HosseiniGlass>(find.byType(HosseiniGlass));
    expect(glass.borderRadius, const BorderRadius.all(Radius.circular(20)));
    expect(glass.blurSigma, 18);
  });

  testWidgets('supports custom radius, blur and padding without changing palette tokens', (tester) async {
    const radius = BorderRadius.all(Radius.circular(12));
    const padding = EdgeInsets.all(8);
    final paletteGlassFill = HColors.glassFill;
    final paletteGlassBorder = HColors.glassBorder;
    final paletteGlassRing = HColors.glassRing;

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: HosseiniGlass(
            borderRadius: radius,
            blurSigma: 10,
            padding: padding,
            child: Text('Custom glass'),
          ),
        ),
      ),
    );

    final glass = tester.widget<HosseiniGlass>(find.byType(HosseiniGlass));
    final paddingWidget = tester.widget<Padding>(
      find.descendant(
        of: find.byType(HosseiniGlass),
        matching: find.byType(Padding),
      ),
    );

    expect(glass.borderRadius, radius);
    expect(glass.blurSigma, 10);
    expect(glass.padding, padding);
    expect(paddingWidget.padding, padding);
    expect(HColors.glassFill, paletteGlassFill);
    expect(HColors.glassBorder, paletteGlassBorder);
    expect(HColors.glassRing, paletteGlassRing);
  });
}
