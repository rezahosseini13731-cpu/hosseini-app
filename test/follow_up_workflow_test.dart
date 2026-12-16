import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hosseini_app/app/screens/follow_up_flows.dart';
import 'package:hosseini_app/app/screens/record_flows.dart';

void main() {
  test('ordinary task stores due time and keeps due-change history', () {
    final store = FollowUpRecords.instance;
    final due = DateTime.now().toUtc().add(const Duration(days: 2));
    final task = store.addTask(title: 'تماس با مشتری', type: 'تماس', dueAt: due, personId: 1);
    expect(task.status, 'در حال پیگیری');
    expect(store.taskById(task.id)?.personId, 1);

    final nextDue = due.add(const Duration(hours: 3));
    store.reschedule(task.id, nextDue);
    expect(store.taskById(task.id)!.dueChanges, hasLength(1));
    expect(store.taskById(task.id)!.dueChanges.single.previousDueAt, due);
    expect(store.taskById(task.id)!.dueChanges.single.newDueAt, nextDue);

    store.deferTask(task.id, nextDue.add(const Duration(days: 1)));
    expect(store.taskById(task.id)!.status, 'به تعویق افتاده');
    expect(store.taskById(task.id)!.dueChanges, hasLength(2));
    store.updateStatus(task.id, 'منتظر پاسخ');
    expect(store.taskById(task.id)!.status, 'منتظر پاسخ');
    store.updateStatus(task.id, 'در حال پیگیری');
    expect(store.taskById(task.id)!.status, 'در حال پیگیری');
  });

  test('completed and cancelled tasks remain distinct terminal outcomes', () {
    final store = FollowUpRecords.instance;
    final due = DateTime.now().toUtc().add(const Duration(days: 1));
    final done = store.addTask(title: 'کار انجام‌شده', type: 'یادآوری', dueAt: due);
    final cancelled = store.addTask(title: 'کار لغوشده', type: 'سایر', dueAt: due);
    store.updateStatus(done.id, 'انجام‌شده');
    store.updateStatus(cancelled.id, 'ردشده / لغوشده');

    expect(store.taskById(done.id)!.status, 'انجام‌شده');
    expect(store.taskById(cancelled.id)!.status, 'ردشده / لغوشده');
    expect(() => store.reschedule(done.id, due.add(const Duration(days: 1))), throwsStateError);
    expect(() => store.updateStatus(done.id, 'در حال پیگیری'), throwsStateError);
    expect(() => store.updateStatus(cancelled.id, 'منتظر پاسخ'), throwsStateError);
  });

  test('viewing request starts awaiting coordination and converts only after owner action', () {
    final store = FollowUpRecords.instance;
    final item = store.addIncoming(type: 'درخواست بازدید', title: 'درخواست بازدید ملک', detail: 'ترجیح عصر', personId: 1, propertyId: 1);
    expect(item.status, 'در انتظار هماهنگی');
    expect(item.requestedVisitAt, isNull);
    expect(store.incoming.any((row) => row.id == item.id), isTrue);

    final visit = store.convertIncoming(item.id,
      dueAt: DateTime.now().toUtc().add(const Duration(days: 2)), visit: true);
    expect(visit.type, 'بازدید');
    expect(visit.visitConfirmed, isTrue);
    expect(visit.personId, 1);
    expect(store.incoming.any((row) => row.id == item.id), isFalse);
  });

  test('incoming item can be deferred with a reminder or explicitly dismissed', () {
    final store = FollowUpRecords.instance;
    final deferred = store.addIncoming(type: 'پیشنهاد تطبیق', title: 'بررسی پیشنهاد');
    final reminder = DateTime.now().toUtc().add(const Duration(days: 3));
    store.deferIncoming(deferred.id, reminder);
    final current = store.incoming.firstWhere((row) => row.id == deferred.id);
    expect(current.status, 'موکول‌شده');
    expect(current.remindAt, reminder);

    final dismissed = store.addIncoming(type: 'سایر ورودی‌ها', title: 'ورودی نامرتبط');
    store.dismissIncoming(dismissed.id);
    expect(store.incoming.any((row) => row.id == dismissed.id), isFalse);
  });

  test('task notes are timestamped and dismissed incoming remains in review history', () {
    final store = FollowUpRecords.instance;
    final task = store.addTask(title: 'پیگیری دارای یادداشت', type: 'تماس',
      dueAt: DateTime.now().toUtc().add(const Duration(days: 2)));
    store.addNote(task.id, 'نتیجه تماس ثبت شد');
    expect(store.taskById(task.id)!.notes.single.body, 'نتیجه تماس ثبت شد');
    expect(store.taskById(task.id)!.notes.single.createdAt, isNotNull);

    final incoming = store.addIncoming(type: 'سایر ورودی‌ها', title: 'ورودی بسته‌شده');
    store.dismissIncoming(incoming.id);
    expect(store.incoming.any((row) => row.id == incoming.id), isFalse);
    expect(store.resolvedIncoming.any((row) => row.id == incoming.id), isTrue);
  });

  testWidgets('Follow-ups screen exposes the approved work groups and incoming section', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: FollowUpsScreen()));
    await tester.pumpAndSettle();
    expect(find.text('ورودی‌های جدید'), findsOneWidget);
    expect(find.text('عقب‌افتاده'), findsOneWidget);
    expect(find.text('امروز'), findsOneWidget);
    expect(find.text('آینده'), findsOneWidget);
    expect(find.text('کارهای انجام‌شده'), findsOneWidget);
    expect(find.text('ردشده / لغوشده'), findsOneWidget);
  });
}
