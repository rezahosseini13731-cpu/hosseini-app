import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hosseini_app/app/shell/hosseini_navigation_dock.dart';
import 'package:hosseini_app/app/shell/app_shell.dart';
import 'package:hosseini_app/core/theme/hosseini_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('renders four destinations and the centered create action',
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

    expect(find.byTooltip('خانه'), findsOneWidget);
    expect(find.byTooltip('فایل‌ها'), findsOneWidget);
    expect(find.byTooltip('مشتری‌ها'), findsOneWidget);
    expect(find.byTooltip('پیگیری‌ها'), findsNothing);
    expect(find.text('مشتری‌ها'), findsNothing);
    expect(find.byKey(const Key('nav-create-action')), findsOneWidget);
    expect(find.byType(HosseiniNavigationDock), findsOneWidget);
  });

  testWidgets('follow-up page index remains valid without a follow-ups dock icon', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            bottomNavigationBar: HosseiniNavigationDock(
              selectedIndex: 3,
              onDestinationSelected: (_) {},
              onCreatePressed: () {},
            ),
          ),
        ),
      ),
    );

    expect(find.byTooltip('پیگیری‌ها'), findsNothing);
    expect(tester.takeException(), isNull);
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
  testWidgets('assistant mascot button remains present and tappable', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(400, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: HosseiniTheme.light,
        home: const AppShell(),
      ),
    );
    await tester.pumpAndSettle();

    final button = find.byKey(const Key('assistant-entry-button'));
    expect(button, findsOneWidget);
    expect(find.byKey(const Key('assistant-mascot-image')), findsOneWidget);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text('HOSSEINI AI'), findsOneWidget);
  });

}
