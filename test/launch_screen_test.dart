import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:hosseini_app/app/hosseini_app.dart';
import 'package:hosseini_app/app/screens/launch_screen.dart';
import 'package:hosseini_app/app/shell/app_shell.dart';

Future<void> pumpUntilLogoReady(WidgetTester tester) async {
  final launchContext = tester.element(find.byType(LaunchScreen));
  // Asset decoding uses the real image codec; warm the same cache entry before
  // advancing fake time so the widget's own precache completion is deterministic.
  await tester.runAsync(() async {
    await precacheImage(const AssetImage('logo.png'), launchContext);
  });
  await tester.pumpAndSettle(const Duration(milliseconds: 1));
  expect(find.byType(Image), findsOneWidget);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('cold launch shows only the centered mascot before home', (tester) async {
    tester.view.physicalSize = const Size(400, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const HosseiniApp());
    await pumpUntilLogoReady(tester);

    expect(find.byType(Image), findsOneWidget);
    final logo = tester.widget<Image>(find.byType(Image));
    expect(logo.width, 140);
    expect(logo.height, 140);
    expect(logo.fit, BoxFit.contain);
    expect(logo.filterQuality, FilterQuality.high);
    expect(find.byType(Text), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.byType(AppShell), findsNothing);
  });

  testWidgets('home appears after the full launch duration and fade transition', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LaunchScreen()));
    await pumpUntilLogoReady(tester);
    await tester.pump(const Duration(milliseconds: 450));

    await tester.pump(const Duration(milliseconds: 1749));
    expect(find.byKey(const ValueKey<String>('launch-splash')), findsOneWidget);
    expect(find.byType(AppShell), findsNothing);

    await tester.pump(const Duration(milliseconds: 1));
    expect(find.byType(AppShell), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 280));
    expect(find.byKey(const ValueKey<String>('launch-splash')), findsNothing);
    expect(find.byKey(const Key('app-main-pages')), findsOneWidget);
  });

  testWidgets('showLaunch false opens AppShell immediately', (tester) async {
    await tester.pumpWidget(const HosseiniApp(showLaunch: false));
    await tester.pumpAndSettle();

    expect(find.byType(AppShell), findsOneWidget);
    expect(find.byKey(const Key('launch-splash')), findsNothing);
  });

  testWidgets('Android back is blocked while launch screen is visible', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LaunchScreen()));
    await pumpUntilLogoReady(tester);
    await tester.pump(const Duration(milliseconds: 450));

    final popScope = tester.widget<PopScope>(find.byType(PopScope));
    expect(popScope.canPop, isFalse);
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.byKey(const ValueKey<String>('launch-splash')), findsOneWidget);
    expect(find.byType(AppShell), findsNothing);
  });

  testWidgets('reduced motion skips fades but preserves the total display time', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: LaunchScreen(),
        ),
      ),
    );
    await pumpUntilLogoReady(tester);

    await tester.pump(const Duration(milliseconds: 2198));
    expect(find.byKey(const ValueKey<String>('launch-splash')), findsOneWidget);
    expect(find.byType(AppShell), findsNothing);

    await tester.pump(const Duration(milliseconds: 2));
    expect(find.byType(AppShell), findsOneWidget);
    await tester.pump();
    expect(find.byKey(const ValueKey<String>('launch-splash')), findsNothing);
  });

  testWidgets('accessible navigation also disables launch animation', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(accessibleNavigation: true),
          child: LaunchScreen(),
        ),
      ),
    );
    await pumpUntilLogoReady(tester);

    final image = tester.widget<Image>(find.byType(Image));
    expect(image.width, 140);
    await tester.pump(const Duration(milliseconds: 2200));
    expect(find.byType(AppShell), findsOneWidget);
  });

  testWidgets('mascot asset is in the image cache before it is shown', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LaunchScreen()));
    await pumpUntilLogoReady(tester);

    final launchContext = tester.element(
      find.byKey(const ValueKey<String>('launch-splash')),
    );
    final assetKey = await const AssetImage('logo.png').obtainKey(
      createLocalImageConfiguration(launchContext),
    );
    expect(tester.binding.imageCache.containsKey(assetKey), isTrue);
    expect(find.byType(Image), findsOneWidget);
  });
}
