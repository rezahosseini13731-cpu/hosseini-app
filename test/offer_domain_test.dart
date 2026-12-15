import 'package:flutter_test/flutter_test.dart';
import 'package:hosseini_app/app/screens/record_flows.dart';

void main() {
  test('one physical property can own independent sale and rent offers', () {
    final records = DemoRecords.instance;
    final property = records.properties.firstWhere((item) => item.id == 1);
    final propertyCount = records.properties.length;
    final sale = records.offersFor(property.id).single;

    records.addOffer(
      propertyId: property.id,
      deal: 'اجاره',
      price: 'رهن ۴ میلیارد · اجاره ۹۰ میلیون',
    );

    final linked = records.offersFor(property.id);
    expect(linked, hasLength(2));
    expect(linked.map((offer) => offer.deal).toSet(), {'فروش', 'اجاره'});
    expect(records.properties, hasLength(propertyCount));
    expect(records.properties.where((item) => item.id == property.id), hasLength(1));

    final rent = linked.firstWhere((offer) => offer.deal == 'اجاره');
    records.updateOffer(sale.copyWith(status: 'فروخته‌شده'));

    expect(records.offersFor(property.id).firstWhere((offer) => offer.id == sale.id).status, 'فروخته‌شده');
    expect(records.offersFor(property.id).firstWhere((offer) => offer.id == rent.id).status, 'فعال');
    expect(records.properties.firstWhere((item) => item.id == property.id).status, property.status);
  });

  test('ownership shares enforce explicit percentages and record property history', () {
    final records = DemoRecords.instance;
    records.addProperty(
      const PropertyRecord(
        id: 0, title: 'ملک آزمایشی مالکیت', type: 'اداری',
        neighborhood: 'ونک', size: '۱۰۰', status: 'فعال',
      ),
      deal: 'فروش',
      price: 'توافقی',
    );
    final property = records.properties.first;
    final initialHistoryCount = records.historyFor(property.id).length;

    records.setOwnerShares(property.id, const [
      OwnershipShare(personId: 2, percent: 60),
      OwnershipShare(personId: 3, percent: 30),
    ]);
    expect(records.ownersFor(property.id), hasLength(2));
    expect(records.ownersFor(property.id).fold<int>(0, (sum, item) => sum + item.percent), 90);
    expect(records.historyFor(property.id), hasLength(initialHistoryCount + 1));
    expect(records.historyFor(property.id).first.detail, contains('ناقص'));

    records.setOwnerShares(property.id, const [
      OwnershipShare(personId: 2, percent: 60),
      OwnershipShare(personId: 3, percent: 40),
    ]);
    expect(records.ownersFor(property.id).fold<int>(0, (sum, item) => sum + item.percent), 100);
    expect(records.historyFor(property.id).first.detail, contains('کامل'));

    expect(
      () => records.setOwnerShares(property.id, const [
        OwnershipShare(personId: 2, percent: 60),
        OwnershipShare(personId: 3, percent: 50),
      ]),
      throwsArgumentError,
    );
    expect(
      () => records.setOwnerShares(property.id, const [
        OwnershipShare(personId: 2, percent: 50),
        OwnershipShare(personId: 2, percent: 50),
      ]),
      throwsArgumentError,
    );
    expect(
      () => records.setOwnerShares(property.id, const [
        OwnershipShare(personId: 1, percent: 100),
      ]),
      throwsArgumentError,
    );
    expect(records.ownersFor(property.id).fold<int>(0, (sum, item) => sum + item.percent), 100);
  });

  test('an offer cannot be attached to a missing property or updated with a missing id', () {
    final records = DemoRecords.instance;
    expect(
      () => records.addOffer(propertyId: 99999, deal: 'فروش', price: 'توافقی'),
      throwsArgumentError,
    );
    expect(
      () => records.updateOffer(const OfferRecord(
        id: 99999, propertyId: 1, deal: 'فروش', price: 'توافقی', status: 'فعال',
      )),
      throwsArgumentError,
    );
    expect(
      () => records.addOffer(propertyId: 1, deal: 'مشارکت', price: 'توافقی'),
      throwsArgumentError,
    );
    expect(
      () => records.addOffer(propertyId: 1, deal: 'فروش', price: ''),
      throwsArgumentError,
    );
    expect(
      () => records.addOffer(propertyId: 1, deal: 'فروش', price: 'توافقی', status: 'اجاره‌رفته'),
      throwsArgumentError,
    );
  });
}
