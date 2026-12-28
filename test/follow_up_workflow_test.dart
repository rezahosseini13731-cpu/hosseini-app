import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hosseini_app/app/screens/follow_up_flows.dart';
import 'package:hosseini_app/app/screens/record_flows.dart';
import 'package:hosseini_app/core/utils/jalali_date.dart';

Future<void> _usePhoneViewport(WidgetTester tester) async {
  tester.view.physicalSize = const Size(400, 850);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _selectTomorrowAndConfirmTime(WidgetTester tester, Finder dateButton) async {
  final tehranNow = DateTime.now().toUtc().add(const Duration(hours: 3, minutes: 30));
  final tomorrow = DateTime(tehranNow.year, tehranNow.month, tehranNow.day).add(const Duration(days: 1));
  await tester.ensureVisible(dateButton);
  await tester.tap(dateButton);
  await tester.pumpAndSettle();
  await tester.tap(find.text(tomorrow.day.toString()).last);
  await tester.pumpAndSettle();
  await tester.tap(find.text('OK').last);
  await tester.pumpAndSettle();
  await tester.tap(find.text('OK').last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Jalali calendar opens from its icon and supports month navigation', (tester) async {
    await _usePhoneViewport(tester);
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: FollowUpsScreen())));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('followups-jalali-calendar')), findsNothing);
    await tester.tap(find.byKey(const Key('followups-calendar-toggle')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('followups-jalali-calendar')), findsOneWidget);
    final monthLabel = find.byKey(const Key('followups-calendar-month-label'));
    final initialMonth = tester.widget<Text>(monthLabel).data;
    await tester.tap(find.byTooltip('ماه بعد'));
    await tester.pumpAndSettle();
    final nextMonth = tester.widget<Text>(monthLabel).data;
    expect(nextMonth, isNot(initialMonth));
    await tester.tap(find.byTooltip('ماه قبل'));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(monthLabel).data, initialMonth);
  });

  testWidgets('archived offer follow-up appears on its manually selected Jalali day', (tester) async {
    await _usePhoneViewport(tester);
    final records = DemoRecords.instance;
    records.addOffer(propertyId: 1, deal: 'اجاره', price: 'رهن ۲ میلیارد · اجاره ۵۰ میلیون');
    final offer = records.offersFor(1).firstWhere((item) => item.deal == 'اجاره');
    records.archiveOffer(offer.id);

    final tehranNow = DateTime.now().toUtc().add(const Duration(hours: 3, minutes: 30));
    final dueDay = DateTime(tehranNow.year, tehranNow.month, tehranNow.day)
        .add(const Duration(days: 1));
    records.setOfferArchiveFollowUpDate(offer.id, dueDay);
    final jalali = JalaliDate.fromGregorian(dueDay);
    final currentJalali = JalaliDate.fromGregorian(tehranNow);

    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: FollowUpsScreen())));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('followups-calendar-toggle')));
    await tester.pumpAndSettle();
    if (jalali.year != currentJalali.year || jalali.month != currentJalali.month) {
      await tester.tap(find.byTooltip('ماه بعد'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byKey(Key(
      'followups-calendar-day-${jalali.year}-${jalali.month}-${jalali.day}')));
    await tester.pumpAndSettle();

    expect(find.text('پیگیری پیشنهادهای بایگانی‌شده'), findsOneWidget);
    expect(find.byKey(Key('archive-offer-followup-${offer.id}')), findsOneWidget);
    expect(find.textContaining('دفتر اداری نوساز'), findsOneWidget);
  });

  testWidgets('dialog follow-up form saves free-text references without linking canonical records', (tester) async {
    await _usePhoneViewport(tester);
    final store = FollowUpRecords.instance;
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: FollowUpsScreen())));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('followups-add-task')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'پیگیری از مسیر دیالوگ');
    await tester.ensureVisible(find.byKey(const Key('task-dialog-person')));
    await tester.enterText(find.byKey(const Key('task-dialog-person')), 'مالک احتمالی جدید');
    await tester.ensureVisible(find.byKey(const Key('task-dialog-property')));
    await tester.enterText(find.byKey(const Key('task-dialog-property')), 'دفتر خیابان مثال');
    await _selectTomorrowAndConfirmTime(tester, find.byKey(const Key('task-dialog-due')));
    await tester.ensureVisible(find.byKey(const Key('task-dialog-save')));
    await tester.tap(find.byKey(const Key('task-dialog-save')));
    await tester.pumpAndSettle();
    final saved = store.tasks.firstWhere((task) => task.title == 'پیگیری از مسیر دیالوگ');
    expect(saved.personId, isNull);
    expect(saved.propertyId, isNull);
    expect(saved.description, contains('شخص مرتبط: مالک احتمالی جدید'));
    expect(saved.description, contains('ملک مرتبط: دفتر خیابان مثال'));
  });

  testWidgets('bottom-sheet follow-up composer saves free-text references', (tester) async {
    await _usePhoneViewport(tester);
    final store = FollowUpRecords.instance;
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Builder(builder: (context) =>
      FilledButton(onPressed: () => showFollowUpTaskComposer(context), child: const Text('باز کردن فرم')),
    ))));
    await tester.pumpAndSettle();
    await tester.tap(find.text('باز کردن فرم'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('quick-followup-title')), 'پیگیری از مسیر پنل');
    await tester.ensureVisible(find.byKey(const Key('quick-followup-person')));
    await tester.enterText(find.byKey(const Key('quick-followup-person')), 'مشتری معرفی‌شده');
    await tester.ensureVisible(find.byKey(const Key('quick-followup-property')));
    await tester.enterText(find.byKey(const Key('quick-followup-property')), 'ملک در محدوده ونک');
    await _selectTomorrowAndConfirmTime(tester, find.byKey(const Key('quick-followup-due')));
    await tester.ensureVisible(find.byKey(const Key('quick-followup-save')));
    await tester.tap(find.byKey(const Key('quick-followup-save')));
    await tester.pumpAndSettle();
    final saved = store.tasks.firstWhere((task) => task.title == 'پیگیری از مسیر پنل');
    expect(saved.personId, isNull);
    expect(saved.propertyId, isNull);
    expect(saved.description, contains('شخص مرتبط: مشتری معرفی‌شده'));
    expect(saved.description, contains('ملک مرتبط: ملک در محدوده ونک'));
  });

  testWidgets('empty follow-up submissions are rejected in dialog and composer', (tester) async {
    await _usePhoneViewport(tester);
    final store = FollowUpRecords.instance;
    final before = store.tasks.length;
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: FollowUpsScreen())));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('followups-add-task')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('task-dialog-save')));
    await tester.pump();
    expect(store.tasks, hasLength(before));
    expect(find.text('عنوان و موعد دقیق الزامی است.'), findsWidgets);
    expect(find.text('ثبت پیگیری جدید'), findsOneWidget);

    await tester.tap(find.text('انصراف'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Builder(builder: (context) =>
      FilledButton(onPressed: () => showFollowUpTaskComposer(context), child: const Text('باز کردن فرم')),
    ))));
    await tester.pumpAndSettle();
    await tester.tap(find.text('باز کردن فرم'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('quick-followup-save')));
    await tester.pump();
    expect(store.tasks, hasLength(before));
    expect(find.text('عنوان و موعد دقیق الزامی است.'), findsOneWidget);
    expect(find.byKey(const Key('quick-followup-title')), findsOneWidget);
  });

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

    expect(store.taskById(done.id), isNull);
    expect(store.taskById(cancelled.id)!.status, 'ردشده / لغوشده');
    expect(() => store.reschedule(done.id, due.add(const Duration(days: 1))), throwsArgumentError);
    expect(() => store.updateStatus(done.id, 'در حال پیگیری'), throwsArgumentError);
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

  test('dashboard query includes open overdue and today tasks but excludes future and closed tasks', () {
    final store = FollowUpRecords.instance;
    final now = DateTime.now().toUtc();
    final dueSoon = now.add(const Duration(days: 1));
    final targetDay = tehranBusinessDateTime(dueSoon).add(const Duration(days: 1));
    final overdue = store.addTask(title: 'کار عقب‌افتاده', type: 'تماس', dueAt: dueSoon);
    final dueToday = store.addTask(title: 'کار امروز', type: 'تماس', dueAt: now.add(const Duration(days: 2)));
    final future = store.addTask(title: 'کار آینده', type: 'یادآوری', dueAt: now.add(const Duration(days: 3)));
    final completed = store.addTask(title: 'کار بسته‌شده', type: 'سایر', dueAt: dueSoon);
    store.updateStatus(completed.id, 'انجام‌شده');

    final rows = store.forDashboard(targetDay);
    expect(rows.map((task) => task.id), contains(overdue.id));
    expect(rows.map((task) => task.id), contains(dueToday.id));
    expect(rows.map((task) => task.id), isNot(contains(future.id)));
    expect(rows.map((task) => task.id), isNot(contains(completed.id)));
  });

  test('owner can edit an open task title and description without changing its due date', () {
    final store = FollowUpRecords.instance;
    final due = DateTime.now().toUtc().add(const Duration(days: 2));
    final task = store.addTask(title: 'عنوان اولیه', type: 'تماس', dueAt: due, description: 'شرح اولیه');
    store.updateTaskDetails(task.id, title: 'عنوان اصلاح‌شده', description: 'شرح اصلاح‌شده');
    final updated = store.taskById(task.id)!;
    expect(updated.title, 'عنوان اصلاح‌شده');
    expect(updated.description, 'شرح اصلاح‌شده');
    expect(updated.dueAt, due);
    expect(updated.activity.first.title, 'جزئیات پیگیری ویرایش شد');
    store.updateStatus(task.id, 'انجام‌شده');
    expect(store.taskById(task.id), isNull);
    expect(() => store.updateTaskDetails(task.id, title: 'ویرایش ممنوع', description: ''),
      throwsArgumentError);
  });

}
