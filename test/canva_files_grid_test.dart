import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hosseini_app/app/screens/screens.dart';
import 'package:hosseini_app/core/theme/hosseini_theme.dart';

void main() {
  testWidgets('files default to the Canva two-column property card layout', (tester) async {
    tester.view.physicalSize = const Size(900, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(MaterialApp(
      theme: HosseiniTheme.light,
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(body: PropertiesScreen()),
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('files-property-grid')), findsOneWidget);
    expect(find.byKey(const Key('property-card-1')), findsOneWidget);
  });
}
