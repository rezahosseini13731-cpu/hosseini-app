import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hosseini_app/app/shell/hosseini_navigation_dock.dart';

void main() {
  testWidgets('renders the four destinations and the centered create action',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            bottomNavigationBar: HosseiniNavigationDock(
              selectedIndex: 0,
              onDestinationSelected: (_) {},
              onCreatePressed: () {},
            ),
          ),
        ),
      ),
    );

    expect(find.text('خانه'), findsOneWidget);
    expect(find.text('فایل‌ها'), findsOneWidget);
    expect(find.text('اشخاص'), findsOneWidget);
    expect(find.text('پیگیری‌ها'), findsOneWidget);
    expect(find.byKey(const Key('nav-create-action')), findsOneWidget);
    expect(find.byType(HosseiniNavigationDock), findsOneWidget);
  });

  testWidgets('reports destination selection and create separately',
      (tester) async {
    int? selected;
    var createPressed = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            bottomNavigationBar: HosseiniNavigationDock(
              selectedIndex: 0,
              onDestinationSelected: (value) => selected = value,
              onCreatePressed: () => createPressed = true,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('nav-destination-files')));
    expect(selected, 1);
    expect(createPressed, isFalse);

    await tester.tap(find.byKey(const Key('nav-create-action')));
    expect(createPressed, isTrue);
  });

  testWidgets('respects reduced-motion accessibility preference',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              bottomNavigationBar: HosseiniNavigationDock(
                selectedIndex: 1,
                onDestinationSelected: (_) {},
                onCreatePressed: () {},
              ),
            ),
          ),
        ),
      ),
    );

    final dock = tester.widget<HosseiniNavigationDock>(
      find.byType(HosseiniNavigationDock),
    );
    expect(dock.selectedIndex, 1);
    expect(find.byKey(const Key('nav-destination-files')), findsOneWidget);
    final selectionAnimation = tester.widget<AnimatedContainer>(
      find.byType(AnimatedContainer).first,
    );
    expect(selectionAnimation.duration, Duration.zero);
  });
}
