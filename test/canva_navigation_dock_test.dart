import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hosseini_app/app/shell/hosseini_navigation_dock.dart';
import 'package:hosseini_app/core/theme/hosseini_theme.dart';

void main() {
  testWidgets('floating dock expands the selected destination label', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: HosseiniTheme.light,
      home: Scaffold(
        body: SizedBox(
          height: 60,
          child: HosseiniNavigationDock(
            selectedIndex: 1,
            onDestinationSelected: (_) {},
            onCreatePressed: () {},
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text('املاک'), findsOneWidget);
    expect(find.text('خانه'), findsNothing);
    expect(find.text('اشخاص'), findsNothing);
  });
}
