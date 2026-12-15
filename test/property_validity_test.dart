import 'package:flutter_test/flutter_test.dart';
import 'package:hosseini_app/app/screens/record_flows.dart';

void main() {
  test('verification status, review date, and visit date are independent', () {
    final records = DemoRecords.instance;
    records.addProperty(
      const PropertyRecord(
        id: 0, title: 'Validity test', type: 'اداری',
        neighborhood: 'ونک', size: '۱۰۰', status: 'فعال',
      ),
      deal: 'فروش',
      price: 'قیمت توافقی',
    );
    final propertyId = records.properties.first.id;
    var property = records.properties.first;

    expect(property.verificationStatus, 'تأییدنشده');
    expect(property.lastReviewedAt, isNull);
    expect(property.lastVisitedAt, isNull);

    records.setVerificationStatus(propertyId, 'اظهار مالک');
    property = records.properties.firstWhere((item) => item.id == propertyId);
    expect(property.verificationStatus, 'اظهار مالک');
    expect(property.lastReviewedAt, isNull);
    expect(property.lastVisitedAt, isNull);

    records.markPropertyVisited(propertyId);
    property = records.properties.firstWhere((item) => item.id == propertyId);
    expect(property.lastVisitedAt, isNotNull);
    expect(property.lastReviewedAt, isNull);

    records.reviewProperty(propertyId);
    property = records.properties.firstWhere((item) => item.id == propertyId);
    final reviewedAt = property.lastReviewedAt;
    expect(reviewedAt, isNotNull);
    expect(property.lastVisitedAt, isNotNull);

    records.setVerificationStatus(propertyId, 'نیازمند به‌روزرسانی');
    property = records.properties.firstWhere((item) => item.id == propertyId);
    expect(property.verificationStatus, 'نیازمند به‌روزرسانی');
    expect(property.lastVisitedAt, isNotNull);
    expect(property.lastReviewedAt, reviewedAt);
    expect(records.historyFor(propertyId).map((event) => event.action), containsAll([
      'وضعیت اعتبار اطلاعات تغییر کرد',
      'بازدید ملک ثبت شد',
    ]));
  });

  test('verification status rejects unsupported values', () {
    final records = DemoRecords.instance;
    records.addProperty(
      const PropertyRecord(
        id: 0, title: 'Invalid validity test', type: 'اداری',
        neighborhood: 'جردن', size: '۹۰', status: 'فعال',
      ),
      deal: 'اجاره',
      price: 'رهن توافقی',
    );
    final propertyId = records.properties.first.id;
    expect(
      () => records.setVerificationStatus(propertyId, 'تأیید خودکار'),
      throwsArgumentError,
    );
  });

  test('reviewing information does not imply a property visit', () {
    final records = DemoRecords.instance;
    records.addProperty(
      const PropertyRecord(
        id: 0, title: 'Review-only test', type: 'اداری',
        neighborhood: 'پارک‌وی', size: '۱۱۰', status: 'فعال',
      ),
      deal: 'فروش',
      price: 'قیمت توافقی',
    );
    final propertyId = records.properties.first.id;
    records.reviewProperty(propertyId);
    final property = records.properties.firstWhere((item) => item.id == propertyId);
    expect(property.lastReviewedAt, isNotNull);
    expect(property.lastVisitedAt, isNull);
  });
}
