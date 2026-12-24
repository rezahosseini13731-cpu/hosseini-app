import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:hosseini_app/app/hosseini_app.dart';
import 'package:hosseini_app/app/shell/app_shell.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('application opens the home shell directly on a cold start', (tester) async {
    await tester.pumpWidget(const HosseiniApp());
    await tester.pumpAndSettle();

    expect(find.byType(AppShell), findsOneWidget);
    expect(find.byKey(const Key('app-main-pages')), findsOneWidget);
  });
}
