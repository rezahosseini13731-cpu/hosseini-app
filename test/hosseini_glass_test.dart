import 'dart:ui' show BackdropFilter;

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
    final decorated = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byType(HosseiniGlass),
        matching: find.byType(DecoratedBox),
      ).last,
    );

    expect(glass.borderRadius, radius);
    expect(glass.blurSigma, 10);
    expect(glass.padding, padding);
    expect(decorated.decoration, isA<BoxDecoration>());
    expect(HColors.glassFill, const Color(0x9EFFFFFF));
    expect(HColors.glassBorder, const Color(0xF2FFFFFF));
    expect(HColors.glassRing, const Color(0x140F1B2D));
  });
}
