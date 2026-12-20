import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:hosseini_app/app/hosseini_app.dart';
import 'package:hosseini_app/app/screens/launch_screen.dart';
import 'package:hosseini_app/app/shell/app_shell.dart';

Future<void> pumpLaunch(
  WidgetTester tester, {
  LaunchInitializer? initialize,
  MediaQueryData? media,
}) async {
  Widget home = LaunchScreen(
    initialize: initialize,
    precache: (provider, context) async {},
  );
  if (media != null) {
    home = MediaQuery(data: media, child: home);
  }

  await tester.pumpWidget(MaterialApp(home: home));
  await tester.pump();
  await tester.pump(LaunchTiming.fadeIn);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('HosseiniApp uses LaunchScreen on a cold start by default', (tester) async {
    await tester.pumpWidget(const HosseiniApp());

    expect(find.byType(LaunchScreen), findsOneWidget);
    expect(find.byType(AppShell), findsNothing);
    // The production asset precache is asynchronous; this test verifies the
    // cold-start entry point, while deterministic readiness is covered below.
    expect(find.byKey(const ValueKey<String>('launch-splash')), findsOneWidget);
  });

  testWidgets('logo is shown while asynchronous startup is still running', (tester) async {
    final startup = Completer<void>();
    await pumpLaunch(tester, initialize: () => startup.future);

    expect(find.byType(Image), findsOneWidget);
    expect(find.byType(AppShell), findsNothing);
    expect(find.byKey(const ValueKey<String>('launch-splash')), findsOneWidget);

    startup.complete();
    await tester.pump();
    await tester.pump(LaunchTiming.fadeOut);
    expect(find.byType(AppShell), findsOneWidget);
  });

  testWidgets('breathing brightness begins only after startup exceeds two seconds', (tester) async {
    final startup = Completer<void>();
    await pumpLaunch(tester, initialize: () => startup.future);

    final opacityFinder = find.byKey(const ValueKey<String>('launch-logo-opacity'));
    expect(tester.widget<Opacity>(opacityFinder).opacity, closeTo(1, 0.001));

    await tester.pump(
      LaunchTiming.breathingDelay -
          LaunchTiming.fadeIn -
          const Duration(milliseconds: 1),
    );
    expect(tester.widget<Opacity>(opacityFinder).opacity, closeTo(1, 0.001));

    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump(const Duration(milliseconds: 700));
    final breathingOpacity = tester.widget<Opacity>(opacityFinder).opacity;
    expect(breathingOpacity, inInclusiveRange(0.90, 1.0));
    expect(breathingOpacity, lessThan(0.999));
    expect(find.byKey(const ValueKey<String>('launch-logo-light-sweep')), findsOneWidget);

    startup.complete();
    await tester.pump();
    await tester.pump(LaunchTiming.fadeOut);
    expect(find.byType(AppShell), findsOneWidget);
  });

  testWidgets('fast startup does not wait for an artificial splash duration', (tester) async {
    await pumpLaunch(tester);
    await tester.pump(LaunchTiming.fadeOut);

    expect(find.byType(AppShell), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('launch-splash')), findsNothing);
  });

  testWidgets('showLaunch false opens AppShell immediately', (tester) async {
    await tester.pumpWidget(const HosseiniApp(showLaunch: false));
    await tester.pumpAndSettle();

    expect(find.byType(AppShell), findsOneWidget);
    expect(find.byType(LaunchScreen), findsNothing);
  });

  testWidgets('Android back is blocked while startup is still running', (tester) async {
    final startup = Completer<void>();
    await pumpLaunch(tester, initialize: () => startup.future);

    final popScope = tester.widget<PopScope>(find.byType(PopScope));
    expect(popScope.canPop, isFalse);
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.byKey(const ValueKey<String>('launch-splash')), findsOneWidget);
    expect(find.byType(AppShell), findsNothing);

    startup.complete();
    await tester.pump();
    await tester.pump(LaunchTiming.fadeOut);
  });

  testWidgets('reduced motion disables the breathing effect', (tester) async {
    final startup = Completer<void>();
    await pumpLaunch(
      tester,
      initialize: () => startup.future,
      media: const MediaQueryData(disableAnimations: true),
    );

    await tester.pump(LaunchTiming.breathingDelay);
    final opacityFinder = find.byKey(const ValueKey<String>('launch-logo-opacity'));
    expect(tester.widget<Opacity>(opacityFinder).opacity, closeTo(1, 0.001));

    startup.complete();
    await tester.pump();
    await tester.pump();
    expect(find.byType(AppShell), findsOneWidget);
  });

  testWidgets('accessible navigation also disables breathing animation', (tester) async {
    final startup = Completer<void>();
    await pumpLaunch(
      tester,
      initialize: () => startup.future,
      media: const MediaQueryData(accessibleNavigation: true),
    );

    await tester.pump(LaunchTiming.breathingDelay);
    final opacityFinder = find.byKey(const ValueKey<String>('launch-logo-opacity'));
    expect(tester.widget<Opacity>(opacityFinder).opacity, closeTo(1, 0.001));

    startup.complete();
    await tester.pump();
    await tester.pump();
    expect(find.byType(AppShell), findsOneWidget);
  });

  testWidgets('logo AssetImage is precached before the image widget is revealed', (tester) async {
    final precacheReady = Completer<void>();
    final startup = Completer<void>();
    ImageProvider<Object>? requestedProvider;
    await tester.pumpWidget(
      MaterialApp(
        home: LaunchScreen(
          initialize: () => startup.future,
          precache: (provider, context) {
            requestedProvider = provider;
            return precacheReady.future;
          },
        ),
      ),
    );

    expect(requestedProvider, isA<AssetImage>());
    expect((requestedProvider! as AssetImage).assetName, 'logo.png');
    expect(find.byKey(const ValueKey<String>('launch-logo-opacity')), findsNothing);

    precacheReady.complete();
    // Keep startup pending so the splash remains visible while the logo fades in.
    await tester.pump();
    await tester.pump(LaunchTiming.fadeIn);
    expect(find.byKey(const ValueKey<String>('launch-logo-opacity')), findsOneWidget);

    startup.complete();
    await tester.pump();
    await tester.pump(LaunchTiming.fadeOut);
    expect(find.byType(AppShell), findsOneWidget);
  });
}
