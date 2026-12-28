import 'package:flutter_test/flutter_test.dart';
import 'package:hosseini_app/app/screens/customer_flows.dart';
import 'package:hosseini_app/app/screens/record_flows.dart';

void main() {
  test('customer can hold multiple independent needs', () {
    final customers = CustomerRecords.instance;
    const personId = 1;

    final first = customers.addNeed(
      personId,
      deal: 'فروش',
      propertyType: 'اداری',
      documentType: 'اداری',
      areas: 'ونک، جردن',
      budget: 'تا ۸۰ میلیارد تومان',
      minSize: '۱۰۰',
      maxSize: '۱۸۰',
    );
    final second = customers.addNeed(
      personId,
      deal: 'اجاره',
      propertyType: 'تجاری',
      areas: 'محمودیه',
    );

    final profile = customers.profileFor(personId);
    expect(profile.needs, hasLength(2));
    expect(profile.needs.map((need) => need.id).toSet(), {first.id, second.id});
    expect(profile.needs.map((need) => need.deal).toSet(), {'فروش', 'اجاره'});
    expect(profile.needs.first.documentType, 'اداری');
    expect(profile.needs.last.documentType, isEmpty);
    expect(profile.needs.last.budget, isEmpty);
    expect(customers.historyFor(personId).where((item) => item.kind == 'نیاز مشتری ثبت شد'), hasLength(2));

    customers.removeNeed(personId, first.id);
    expect(customers.profileFor(personId).needs, hasLength(1));
    expect(customers.profileFor(personId).needs.single.id, second.id);
  });

  test('customer stage, priority and interactions are independent timeline events', () {
    final customers = CustomerRecords.instance;
    const personId = 1;
    customers.updateStage(personId, 'در حال بررسی نیاز');
    customers.updatePriority(personId, 'فوری');
    customers.logInteraction(personId, kind: 'تماس', detail: 'تماس اولیه انجام شد');

    final profile = customers.profileFor(personId);
    expect(profile.stage, 'در حال بررسی نیاز');
    expect(profile.priority, 'فوری');
    expect(customers.historyFor(personId).first.kind, 'تماس');
    expect(customers.historyFor(personId).map((item) => item.kind),
      containsAll(['تغییر مرحله', 'تغییر اولویت', 'تماس']));
    expect(() => customers.updateStage(personId, 'مرحله نامعتبر'), throwsArgumentError);
    expect(() => customers.updatePriority(personId, 'بحرانی'), throwsArgumentError);
    expect(() => customers.logInteraction(personId, kind: 'تماس', detail: '  '), throwsArgumentError);
  });

  test('Canva initial customer stages are valid profile stages', () {
    final customers = CustomerRecords.instance;
    const personId = 1;
    for (final stage in ['آماده خرید', 'پیگیری', 'منتظر پاسخ']) {
      customers.updateStage(personId, stage);
      expect(customers.profileFor(personId).stage, stage);
    }
  });

  test('customer workflow requires an existing person with customer role', () {
    expect(
      () => CustomerRecords.instance.ensureProfile(2),
      throwsArgumentError,
    );
    expect(
      () => CustomerRecords.instance.addNeed(99999, deal: 'فروش'),
      throwsArgumentError,
    );
    expect(
      () => CustomerRecords.instance.addNeed(1, deal: 'مشارکت'),
      throwsArgumentError,
    );
    expect(DemoRecords.instance.people.where((person) => person.id == 1), hasLength(1));
  });
}
