import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hosseini_app/app/screens/screens.dart';
import 'package:hosseini_app/core/theme/hosseini_theme.dart';

void main() {
  testWidgets('dashboard recent customer cards open the canonical customer record', (tester) async {
    tester.view.physicalSize = const Size(900, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(MaterialApp(
      theme: HosseiniTheme.light,
      home: const DashboardScreen(),
    ));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home-recent-clients')), findsOneWidget);
    expect(find.text('مشتری نمونه اول'), findsOneWidget);

    await tester.tap(find.byKey(const Key('home-recent-client-1')));
    await tester.pumpAndSettle();

    expect(find.text('پرونده مشتری'), findsOneWidget);
  });
}
