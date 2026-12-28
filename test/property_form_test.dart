import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hosseini_app/app/hosseini_app.dart';
import 'package:hosseini_app/app/screens/record_flows.dart';

const _secureStorageChannel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
final _secureValues = <String, String>{};

void _mockSecureStorage() {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(_secureStorageChannel, (call) async {
    final args = call.arguments is Map
        ? Map<dynamic, dynamic>.from(call.arguments as Map)
        : <dynamic, dynamic>{};
    final key = args['key']?.toString() ?? '';
    switch (call.method) {
      case 'read':
        return _secureValues[key];
      case 'write':
        _secureValues[key] = args['value']?.toString() ?? '';
        return null;
      case 'delete':
        _secureValues.remove(key);
        return null;
      case 'deleteAll':
        _secureValues.clear();
        return null;
      case 'readAll':
        return Map<String, String>.from(_secureValues);
      case 'containsKey':
        return _secureValues.containsKey(key);
      default:
        return null;
    }
  });
}

Future<void> _openNewPropertyForm(WidgetTester tester) async {
  await tester.pumpWidget(const HosseiniApp());
  await tester.pumpAndSettle();
  await tester.tap(find.byTooltip('ثبت مورد جدید'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('ثبت ملک'));
  await tester.pumpAndSettle();
}

Future<void> _select(WidgetTester tester, String key, String value) async {
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
  await tester.tap(find.text(value).last);
  await tester.pumpAndSettle();
}

Future<void> _scrollTo(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    _secureValues.clear();
    _mockSecureStorage();
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_secureStorageChannel, null);
  });

  testWidgets('new property intake is one page and exposes seven approved categories', (tester) async {
    await _openNewPropertyForm(tester);
    expect(find.byKey(const Key('property-form-scroll')), findsOneWidget);
    expect(find.byKey(const Key('property-wizard-next')), findsNothing);
    expect(find.byKey(const Key('property-owner-name')), findsOneWidget);
    expect(find.byKey(const Key('property-address')), findsOneWidget);
    expect(find.byKey(const Key('property-map-link')), findsOneWidget);
    expect(find.byKey(const Key('property-size')), findsOneWidget);

    await tester.tap(find.byKey(const Key('property-type')));
    await tester.pumpAndSettle();
    for (final category in ['اداری', 'مسکونی', 'تجاری', 'مستغلات', 'ویلایی', 'زمین', 'کلنگی']) {
      expect(find.text(category), findsWidgets);
    }
  });

  testWidgets('empty property draft is rejected without creating a blank record', (tester) async {
    await _openNewPropertyForm(tester);
    final before = DemoRecords.instance.properties.length;
    await tester.ensureVisible(find.byKey(const Key('property-save-draft')));
    await tester.tap(find.byKey(const Key('property-save-draft')));
    await tester.pumpAndSettle();
    expect(DemoRecords.instance.properties, hasLength(before));
    expect(_secureValues.containsKey('hosseini.property.initial_draft.v1'), isFalse);
    expect(find.text('پیش‌نویس خالی ثبت نمی‌شود؛ ابتدا حداقل یک مشخصه وارد کنید.'), findsOneWidget);
  });

  testWidgets('sale and rent financial fields are mutually conditional', (tester) async {
    await _openNewPropertyForm(tester);
    expect(find.byKey(const Key('property-sale-total')), findsOneWidget);
    expect(find.byKey(const Key('property-sale-per-meter')), findsOneWidget);
    expect(find.byKey(const Key('property-rent-deposit')), findsNothing);

    await _select(tester, 'property-deal', 'اجاره');
    expect(find.byKey(const Key('property-rent-deposit')), findsOneWidget);
    expect(find.byKey(const Key('property-rent-monthly')), findsOneWidget);
    expect(find.byKey(const Key('property-sale-total')), findsNothing);
    expect(find.byKey(const Key('property-sale-per-meter')), findsNothing);
  });

  testWidgets('secure property draft restores after closing and reopening the form', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Builder(builder: (context) => Scaffold(
        body: Center(child: ElevatedButton(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => const PropertyFormScreen(),
          )),
          child: const Text('باز کردن فرم ملک'),
        )),
      )),
    ));
    await tester.tap(find.text('باز کردن فرم ملک'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('property-owner-name')), 'مالک پیش‌نویس');
    await tester.ensureVisible(find.byKey(const Key('property-save-draft')));
    await tester.tap(find.byKey(const Key('property-save-draft')));
    await tester.pumpAndSettle();

    expect(_secureValues.containsKey('hosseini.property.initial_draft.v1'), isTrue);
    await tester.tap(find.text('باز کردن فرم ملک'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextFormField>(find.byKey(const Key('property-owner-name'))).controller!.text,
      'مالک پیش‌نویس',
    );
  });

  testWidgets('existing property edit retains the multi-step detail workflow', (tester) async {
    final existing = DemoRecords.instance.properties.first;
    await tester.pumpWidget(MaterialApp(
      home: PropertyFormScreen(existing: existing),
    ));
    await tester.pumpAndSettle();
    expect(find.text('ویرایش پرونده ملک'), findsOneWidget);
    expect(find.byKey(const Key('property-wizard-next')), findsOneWidget);
  });
}
