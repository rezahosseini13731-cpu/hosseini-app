import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:hosseini_app/app/hosseini_app.dart';
import 'package:hosseini_app/app/screens/launch_screen.dart';
import 'package:hosseini_app/app/shell/app_shell.dart';

Future<void> pumpReadyLaunch(
  WidgetTester tester, {
  Duration duration = LaunchTiming.total,
  MediaQueryData? media,
}) async {
  final precacheReady = Completer<void>();
  ImageProvider<Object>? requestedProvider;
  Widget home = LaunchScreen(
    duration: duration,
    precache: (provider, context) {
      requestedProvider = provider;
      return precacheReady.future;
    },
  );
  if (media != null) {
    home = MediaQuery(data: media, child: home);
  }

  await tester.pumpWidget(MaterialApp(home: home));
  expect(requestedProvider, isA<AssetImage>());
  expect((requestedProvider! as AssetImage).assetName, 'logo.png');
  expect(find.byType(Image), findsNothing);

  precacheReady.complete();
  await tester.pump();
  await tester.pump();
  expect(find.byType(Image), findsOneWidget);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('HosseiniApp uses LaunchScreen on a cold start by default', (tester) async {
    await tester.pumpWidget(const HosseiniApp());

    expect(find.byType(LaunchScreen), findsOneWidget);
    expect(find.byType(AppShell), findsNothing);
  });

  testWidgets('cold launch shows only the centered mascot before home', (tester) async {
    tester.view.physicalSize = const Size(400, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpReadyLaunch(tester);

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
    await pumpReadyLaunch(tester);
    await tester.pump(LaunchTiming.fadeIn);

    await tester.pump(const Duration(milliseconds: 1749));
    expect(find.byKey(const ValueKey<String>('launch-splash')), findsOneWidget);
    expect(find.byType(AppShell), findsNothing);

    await tester.pump(const Duration(milliseconds: 1));
    expect(find.byType(AppShell), findsOneWidget);
    await tester.pump(LaunchTiming.fadeOut);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('launch-splash')), findsNothing);
    expect(find.byKey(const Key('app-main-pages')), findsOneWidget);
  });

  testWidgets('showLaunch false opens AppShell immediately', (tester) async {
    await tester.pumpWidget(const HosseiniApp(showLaunch: false));
    await tester.pumpAndSettle();

    expect(find.byType(AppShell), findsOneWidget);
    expect(find.byType(LaunchScreen), findsNothing);
  });

  testWidgets('Android back is blocked while launch screen is visible', (tester) async {
    await pumpReadyLaunch(tester);
    await tester.pump(LaunchTiming.fadeIn);

    final popScope = tester.widget<PopScope>(find.byType(PopScope));
    expect(popScope.canPop, isFalse);
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.byKey(const ValueKey<String>('launch-splash')), findsOneWidget);
    expect(find.byType(AppShell), findsNothing);
  });

  testWidgets('reduced motion skips fades but preserves the total display time', (tester) async {
    await pumpReadyLaunch(
      tester,
      media: const MediaQueryData(disableAnimations: true),
    );

    await tester.pump(const Duration(milliseconds: 2199));
    expect(find.byKey(const ValueKey<String>('launch-splash')), findsOneWidget);
    expect(find.byType(AppShell), findsNothing);

    await tester.pump(const Duration(milliseconds: 1));
    expect(find.byType(AppShell), findsOneWidget);
    await tester.pump();
    expect(find.byKey(const ValueKey<String>('launch-splash')), findsNothing);
  });

  testWidgets('accessible navigation also disables launch animation', (tester) async {
    await pumpReadyLaunch(
      tester,
      media: const MediaQueryData(accessibleNavigation: true),
    );

    final image = tester.widget<Image>(find.byType(Image));
    expect(image.width, 140);
    await tester.pump(LaunchTiming.total);
    expect(find.byType(AppShell), findsOneWidget);
  });

  testWidgets('logo AssetImage is precached before the image widget is revealed', (tester) async {
    final precacheReady = Completer<void>();
    ImageProvider<Object>? requestedProvider;
    await tester.pumpWidget(
      MaterialApp(
        home: LaunchScreen(
          precache: (provider, context) {
            requestedProvider = provider;
            return precacheReady.future;
          },
        ),
      ),
    );

    expect(requestedProvider, isA<AssetImage>());
    expect((requestedProvider! as AssetImage).assetName, 'logo.png');
    expect(find.byType(Image), findsNothing);

    precacheReady.complete();
    await tester.pump();
    expect(find.byType(Image), findsOneWidget);
  });
}
