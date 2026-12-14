import 'package:flutter_test/flutter_test.dart';
import 'package:hosseini_app/app/hosseini_app.dart';

void main() {
  testWidgets('dashboard renders the HOSSEINI UI foundation', (tester) async {
    await tester.pumpWidget(const HosseiniApp());
    await tester.pumpAndSettle();
    expect(find.text('روز کاری خوبی داشته باشید'), findsOneWidget);
    expect(find.text('نمای کلی'), findsOneWidget);
  });

  testWidgets('primary navigation opens the properties screen', (tester) async {
    await tester.pumpWidget(const HosseiniApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('املاک'));
    await tester.pumpAndSettle();
    expect(find.text('پرونده املاک'), findsOneWidget);
  });

  testWidgets('assistant entry opens the assistant placeholder', (tester) async {
    await tester.pumpWidget(const HosseiniApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('دستیار هوشمند'));
    await tester.pumpAndSettle();
    expect(find.text('HOSSEINI AI'), findsOneWidget);
  });
}
