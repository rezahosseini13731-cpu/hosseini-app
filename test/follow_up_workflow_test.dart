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

  testWidgets('Follow-ups screen hides incoming items from the ordinary view and preserves their records', (tester) async {
    final store = FollowUpRecords.instance;
    final incoming = store.addIncoming(type: 'درخواست بازدید', title: 'ورودی فقط برای تاریخچه');
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: FollowUpsScreen())));
    await tester.pumpAndSettle();
    expect(find.text('ورودی‌های جدید'), findsNothing);
    expect(find.text('ورودی فقط برای تاریخچه'), findsNothing);
    expect(store.incoming.any((row) => row.id == incoming.id), isTrue);
    expect(find.text('عقب‌افتاده'), findsOneWidget);
    expect(find.text('امروز'), findsOneWidget);
    expect(find.text('آینده'), findsOneWidget);
    expect(find.byKey(const Key('followups-calendar-toggle')), findsOneWidget);
    expect(find.byKey(const Key('followups-add-task')), findsOneWidget);
  });
  test('task notes are timestamped, newest first and reflected in activity', () {
    final store = FollowUpRecords.instance;
    final task = store.addTask(title: 'ثبت یادداشت پیگیری', type: 'تماس',
      dueAt: DateTime.now().toUtc().add(const Duration(days: 2)));
    store.addNote(task.id, 'نتیجه تماس اول');
    store.addNote(task.id, 'نتیجه تماس دوم');
    final saved = store.taskById(task.id)!;
    expect(saved.notes, hasLength(2));
    expect(saved.notes.first.body, 'نتیجه تماس دوم');
    expect(saved.notes.first.createdAt, isNotNull);
    expect(saved.activity.first.title, 'یادداشت پیگیری ثبت شد');
    expect(() => store.addNote(task.id, ' '), throwsArgumentError);
  });

  test('incoming review keeps resolved items and validates visit conversions', () {
    final store = FollowUpRecords.instance;
    final incoming = store.addIncoming(type: 'درخواست بازدید', title: 'درخواست بازدید با زمان',
      requestedVisitAt: DateTime.now().toUtc().add(const Duration(days: 1)));
    expect(() => store.convertIncoming(incoming.id,
      dueAt: DateTime.now().toUtc().add(const Duration(days: 2)), visit: false), throwsStateError);
    store.dismissIncoming(incoming.id);
    expect(store.incoming.any((row) => row.id == incoming.id), isFalse);
    final resolved = store.resolvedIncoming.firstWhere((row) => row.id == incoming.id);
    expect(resolved.activity.first.title, 'ورودی رد / بسته شد');
    expect(resolved.activity.first.occurredAt, isNotNull);
    expect(() => store.addIncoming(type: 'درخواست بازدید', title: 'زمان گذشته',
      requestedVisitAt: DateTime.now().toUtc().subtract(const Duration(days: 1))), throwsArgumentError);
    expect(() => store.addIncoming(type: 'سایر ورودی‌ها', title: 'زمان نامرتبط',
      requestedVisitAt: DateTime.now().toUtc().add(const Duration(days: 1))), throwsArgumentError);
  });

  testWidgets('incoming decisions are absent from ordinary follow-ups but remain in store history', (tester) async {
    final store = FollowUpRecords.instance;
    final item = store.addIncoming(type: 'درخواست بازدید', title: 'درخواست بازدید ویژه تست',
      detail: 'مشتری عصر را ترجیح می‌دهد.');
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: FollowUpsScreen())));
    await tester.pumpAndSettle();

    expect(find.text('درخواست بازدید ویژه تست'), findsNothing);
    expect(find.text('ثبت بازدید هماهنگ‌شده'), findsNothing);
    expect(store.incoming.any((row) => row.id == item.id), isTrue);
    store.dismissIncoming(item.id);
    expect(store.incoming.any((row) => row.id == item.id), isFalse);
    expect(store.resolvedIncoming.any((row) => row.id == item.id), isTrue);
    expect(store.resolvedIncoming.firstWhere((row) => row.id == item.id).detail,
      'مشتری عصر را ترجیح می‌دهد.');
  });

  test('task links reject mismatched offer and property records', () {
    final store = FollowUpRecords.instance;
    final offer = DemoRecords.instance.offers.first;
    final otherProperty = DemoRecords.instance.properties.firstWhere((p) => p.id != offer.propertyId);
    expect(() => store.addTask(title: 'پیگیری پیشنهاد ناسازگار', type: 'ارسال فایل',
      dueAt: DateTime.now().toUtc().add(const Duration(days: 1)),
      propertyId: otherProperty.id, offerId: offer.id), throwsArgumentError);
  });

  testWidgets('only one ordinary task detail remains expanded at a time', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final store = FollowUpRecords.instance;
    final first = store.addTask(title: 'کار اول برای بازشدن', type: 'تماس',
      dueAt: DateTime.now().toUtc().add(const Duration(days: 2)),
      description: 'شرح اختصاصی کار اول');
    final second = store.addTask(title: 'کار دوم برای بازشدن', type: 'یادآوری',
      dueAt: DateTime.now().toUtc().add(const Duration(days: 3)),
      description: 'شرح اختصاصی کار دوم');
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: FollowUpsScreen())));
    await tester.pumpAndSettle();
    final firstRow = find.byKey(Key('task-row-${first.id}'));
    final secondRow = find.byKey(Key('task-row-${second.id}'));
    await tester.tap(firstRow);
    await tester.pumpAndSettle();
    expect(find.text('شرح اختصاصی کار اول'), findsOneWidget);
    await tester.tap(secondRow);
    await tester.pumpAndSettle();
    expect(find.text('شرح اختصاصی کار اول'), findsNothing);
    expect(find.text('شرح اختصاصی کار دوم'), findsOneWidget);
  });

}
