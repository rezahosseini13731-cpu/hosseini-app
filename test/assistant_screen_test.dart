import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hosseini_app/app/screens/screens.dart';

void main() {
  testWidgets('HOSSEINI AI exposes a chat input and test-token control', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AssistantScreen()));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('assistant-message-input')), findsOneWidget);
    expect(find.byKey(const Key('assistant-send-button')), findsOneWidget);
    expect(find.byKey(const Key('assistant-test-token-button')), findsOneWidget);
    expect(find.textContaining('فقط از اطلاعات کاملاً ساختگی استفاده کن'), findsOneWidget);
  });

  testWidgets('unconfigured test endpoint is clearly reported instead of pretending to answer', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AssistantScreen()));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('assistant-message-input')),
      'یک دفتر اداری ساختگی در ونک پیدا کن',
    );
    await tester.tap(find.byKey(const Key('assistant-send-button')));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('محیط اتصال هوش مصنوعی هنوز آماده نشده است'),
      findsOneWidget,
    );
    expect(find.textContaining('مدل واقعی:'), findsNothing);
  });
}
