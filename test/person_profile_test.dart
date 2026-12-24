import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hosseini_app/app/screens/person_profile_screen.dart';
import 'package:hosseini_app/app/screens/record_flows.dart';

void main() {
  test('changing a primary phone retains the previous number and factual activity', () {
    final store = DemoRecords.instance;
    store.addPerson(PersonRecord(id: 0, name: 'تماس تست', phone: '09121111111',
      roles: const {'مشتری'}, areas: '', notes: ''));
    final person = store.people.first;
    store.updatePerson(PersonRecord(id: person.id, name: person.name, phone: '09122222222',
      roles: person.roles, areas: person.areas, notes: person.notes));

    expect(store.phoneHistoryFor(person.id), hasLength(1));
    expect(store.phoneHistoryFor(person.id).single.number, '09121111111');
    expect(store.people.firstWhere((p) => p.id == person.id).phone, '09122222222');
    expect(store.personActivityFor(person.id).first.title, 'اطلاعات شخص ویرایش شد');
    expect(store.communicationsFor(person.id), isEmpty);
  });

  test('ownership relationship prevents removal of the registered owner role', () {
    final store = DemoRecords.instance;
    store.addPerson(PersonRecord(id: 0, name: 'مالک تست', phone: '09123333333',
      roles: const {'مالک'}, areas: '', notes: ''));
    final person = store.people.first;
    store.setOwnerShares(1, [OwnershipShare(personId: person.id, percent: 40)]);

    expect(() => store.updatePerson(PersonRecord(id: person.id, name: person.name,
      phone: person.phone, roles: const {'مشتری'}, areas: '', notes: '')), throwsStateError);
    expect(store.people.firstWhere((p) => p.id == person.id).roles, contains('مالک'));
    expect(store.ownersFor(1).single.percent, 40);
  });

  test('guard assignments are explicit and must end before guard role removal', () {
    final store = DemoRecords.instance;
    store.addPerson(PersonRecord(id: 0, name: 'نگهبان تست', phone: '09124444444',
      roles: const {'نگهبان/سرایدار'}, areas: '', notes: ''));
    final person = store.people.first;
    store.addGuardAssignment(person.id, 1, roleLabel: 'نگهبان');
    expect(store.guardAssignmentsFor(person.id).single.isCurrent, isTrue);
    expect(() => store.updatePerson(PersonRecord(id: person.id, name: person.name,
      phone: person.phone, roles: const {'سایر اشخاص'}, areas: '', notes: '')), throwsStateError);

    store.endGuardAssignment(person.id, 1);
    expect(store.guardAssignmentsFor(person.id).single.isCurrent, isFalse);
    store.updatePerson(PersonRecord(id: person.id, name: person.name,
      phone: person.phone, roles: const {'سایر اشخاص'}, areas: '', notes: ''));
    expect(store.people.firstWhere((p) => p.id == person.id).roles, contains('سایر اشخاص'));
  });

  testWidgets('other-person relationship label is shown only when explicitly recorded', (tester) async {
    final store = DemoRecords.instance;
    store.addPerson(PersonRecord(id: 0, name: 'نماینده تست', phone: '09126666666',
      roles: const {'سایر اشخاص'}, areas: '', notes: '', relationshipLabel: 'نماینده مالک'));
    final person = store.people.first;
    await tester.pumpWidget(MaterialApp(home: PersonProfileScreen(id: person.id)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('سایر اطلاعات'));
    await tester.pumpAndSettle();
    expect(find.text('نوع ارتباط ثبت‌شده'), findsOneWidget);
    expect(find.text('نماینده مالک'), findsOneWidget);
  });

  testWidgets('person profile hides owner section without a recorded ownership relationship', (tester) async {
    final store = DemoRecords.instance;
    store.addPerson(PersonRecord(id: 0, name: 'مالک بدون ملک تست', phone: '09125555555',
      roles: const {'مالک'}, areas: '', notes: ''));
    final person = store.people.first;
    await tester.pumpWidget(MaterialApp(home: PersonProfileScreen(id: person.id)));
    await tester.pumpAndSettle();
    expect(find.text('مالک بدون ملک تست'), findsOneWidget);
    expect(find.text('اطلاعات مالک'), findsNothing);
    expect(find.text('یادداشت‌های داخلی'), findsOneWidget);
    expect(find.text('سوابق فعالیت پرونده شخص'), findsOneWidget);
  });
  test('internal notes are append-only and appear in profile history', () {
    final store = DemoRecords.instance;
    store.addPerson(PersonRecord(id: 0, name: 'یادداشت تست', phone: '09127777777',
      roles: const {'مشتری'}, areas: '', notes: ''));
    final person = store.people.first;
    store.addPersonNote(person.id, 'تماس واقعی انجام شد؛ منتظر پاسخ');
    store.addPersonNote(person.id, 'پیگیری مجدد هفته آینده');
    expect(store.notesFor(person.id), hasLength(2));
    expect(store.notesFor(person.id).first.body, 'پیگیری مجدد هفته آینده');
    expect(store.personActivityFor(person.id).first.title, 'یادداشت داخلی ثبت شد');
    expect(() => store.addPersonNote(person.id, '  '), throwsArgumentError);
  });

  test('verified social handles are preserved when a person is created and edited', () {
    final store = DemoRecords.instance;
    store.addPerson(PersonRecord(
      id: 0,
      name: 'حساب‌های ارتباطی تست',
      phone: '',
      roles: const {'مشتری'},
      areas: '',
      telegramHandle: '@hosseini_test',
      instagramHandle: 'hosseini.test',
    ));
    final person = store.people.first;
    expect(person.telegramHandle, '@hosseini_test');
    expect(person.instagramHandle, 'hosseini.test');

    store.updatePerson(PersonRecord(
      id: person.id,
      name: person.name,
      phone: person.phone,
      roles: person.roles,
      areas: person.areas,
      notes: person.notes,
      telegramHandle: '@hosseini_test_updated',
      instagramHandle: 'hosseini.test.updated',
    ));
    final updated = store.people.firstWhere((item) => item.id == person.id);
    expect(updated.telegramHandle, '@hosseini_test_updated');
    expect(updated.instagramHandle, 'hosseini.test.updated');
  });

  test('person store rejects missing identity, empty roles and invalid phone formats', () {
    final store = DemoRecords.instance;
    expect(() => store.addPerson(PersonRecord(id: 0, name: ' ', phone: '09120000000',
      roles: const {'مشتری'}, areas: '')), throwsArgumentError);
    expect(() => store.addPerson(PersonRecord(id: 0, name: 'شخص نامعتبر', phone: '09120000000',
      roles: const {}, areas: '')), throwsArgumentError);
    expect(() => store.addPerson(PersonRecord(id: 0, name: 'شماره نامعتبر', phone: 'abc',
      roles: const {'مشتری'}, areas: '')), throwsArgumentError);
  });

  test('person identity may exist without a phone but rejects malformed dialable values', () {
    final store = DemoRecords.instance;
    store.addPerson(PersonRecord(id: 0, name: 'شخص بدون شماره', phone: '',
      roles: const {'سایر اشخاص'}, areas: ''));
    expect(store.people.first.name, 'شخص بدون شماره');
    expect(store.people.first.phone, isEmpty);
    expect(() => store.addPerson(PersonRecord(id: 0, name: 'شماره با علامت نامعتبر',
      phone: '++09121234567', roles: const {'مشتری'}, areas: '')), throwsArgumentError);
  });

  test('guard assignment cannot silently overwrite a different current role', () {
    final store = DemoRecords.instance;
    store.addPerson(PersonRecord(id: 0, name: 'نگهبان تغییر نقش', phone: '09128888888',
      roles: const {'نگهبان/سرایدار'}, areas: ''));
    final person = store.people.first;
    store.addGuardAssignment(person.id, 1, roleLabel: 'نگهبان');
    expect(() => store.addGuardAssignment(person.id, 1, roleLabel: 'سرایدار'), throwsStateError);
    expect(store.guardAssignmentsFor(person.id).single.roleLabel, 'نگهبان');
  });

  testWidgets('people directory supports the four approved role filters', (tester) async {
    final store = DemoRecords.instance;
    store.addPerson(PersonRecord(id: 0, name: 'مالک فیلتر تست', phone: '09129999991',
      roles: const {'مالک'}, areas: 'ونک'));
    store.addPerson(PersonRecord(id: 0, name: 'نگهبان فیلتر تست', phone: '09129999992',
      roles: const {'نگهبان/سرایدار'}, areas: 'جردن'));
    store.addPerson(PersonRecord(id: 0, name: 'سایر فیلتر تست', phone: '09129999993',
      roles: const {'سایر اشخاص'}, areas: 'محمودیه', relationshipLabel: 'نماینده مالک'));
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: PeopleDirectoryScreen())));
    await tester.pumpAndSettle();
    await tester.tap(find.text('مالکین'));
    await tester.pumpAndSettle();
    expect(find.text('مالک فیلتر تست'), findsOneWidget);
    expect(find.text('نگهبان فیلتر تست'), findsNothing);
    await tester.tap(find.text('نگهبان‌ها'));
    await tester.pumpAndSettle();
    expect(find.text('نگهبان فیلتر تست'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'سایر اشخاص'));
    await tester.pumpAndSettle();
    expect(find.text('سایر فیلتر تست'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'نماینده مالک');
    await tester.pumpAndSettle();
    expect(find.text('سایر فیلتر تست'), findsOneWidget);
  });

  testWidgets('new-person form permits missing phone and appends its initial note', (tester) async {
    tester.view.physicalSize = const Size(400, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home: Builder(builder: (context) => Scaffold(body: TextButton(
      onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const PersonFormScreen(initialRoles: {'مشتری'}))),
      child: const Text('بازکردن فرم'),
    )))));
    await tester.tap(find.text('بازکردن فرم'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('person-name')), 'مشتری بدون شماره');
    await tester.enterText(find.byKey(const Key('person-initial-note')), 'یادداشت زمان ایجاد پرونده');
    await tester.dragUntilVisible(find.byKey(const Key('person-save')), find.byType(Scrollable).last, const Offset(0, -260));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('person-save')));
    await tester.pumpAndSettle();

    final person = DemoRecords.instance.people.firstWhere((p) => p.name == 'مشتری بدون شماره');
    expect(person.phone, isEmpty);
    expect(person.notes, isEmpty);
    expect(DemoRecords.instance.notesFor(person.id).single.body, 'یادداشت زمان ایجاد پرونده');
  });

  testWidgets('person profile can append an internal note', (tester) async {
    final store = DemoRecords.instance;
    store.addPerson(PersonRecord(id: 0, name: 'یادداشت رابط تست', phone: '09120000009',
      roles: const {'مشتری'}, areas: '', notes: ''));
    final person = store.people.first;
    await tester.pumpWidget(MaterialApp(home: PersonProfileScreen(id: person.id)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('یادداشت‌های داخلی'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('افزودن یادداشت'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'یادداشت ثبت‌شده از رابط');
    await tester.tap(find.text('ثبت یادداشت'));
    await tester.pumpAndSettle();
    expect(find.text('یادداشت ثبت‌شده از رابط'), findsOneWidget);
    expect(store.notesFor(person.id), hasLength(1));
  });

}
