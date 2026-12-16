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

  test('internal notes are append-only and do not create communication events', () {
    final store = DemoRecords.instance;
    store.addPerson(PersonRecord(id: 0, name: 'یادداشت تست', phone: '',
      roles: const {'سایر اشخاص'}, areas: '', notes: ''));
    final person = store.people.first;
    store.addPersonNote(person.id, 'یادداشت اول');
    store.addPersonNote(person.id, 'یادداشت دوم');

    expect(store.notesFor(person.id), hasLength(2));
    expect(store.notesFor(person.id).first.body, 'یادداشت دوم');
    expect(store.notesFor(person.id).first.createdAt, isNotNull);
    expect(store.communicationsFor(person.id), isEmpty);
    expect(store.personActivityFor(person.id).first.title, 'یادداشت داخلی ثبت شد');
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
}
