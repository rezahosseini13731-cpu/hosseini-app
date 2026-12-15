import 'package:flutter_test/flutter_test.dart';
import 'package:hosseini_app/app/screens/record_flows.dart';

void main() {
  test('property photos support cover selection and safe fallback on removal', () {
    final records = DemoRecords.instance;
    records.addProperty(
      const PropertyRecord(
        id: 0, title: 'Media test', type: 'اداری',
        neighborhood: 'ونک', size: '۱۰۰', status: 'فعال',
      ),
      deal: 'فروش',
      price: 'قیمت توافقی',
    );
    final propertyId = records.properties.first.id;

    records.addPropertyMedia(propertyId, const ['/tmp/first.jpg', '/tmp/second.jpg']);
    final photos = records.mediaFor(propertyId);
    expect(photos, hasLength(2));
    expect(records.coverFor(propertyId)?.id, photos.first.id);

    records.setCoverMedia(propertyId, photos.last.id);
    expect(records.coverFor(propertyId)?.path, '/tmp/second.jpg');

    records.removePropertyMedia(propertyId, photos.last.id);
    expect(records.mediaFor(propertyId), hasLength(1));
    expect(records.coverFor(propertyId)?.path, '/tmp/first.jpg');

    records.removePropertyMedia(propertyId, photos.first.id);
    expect(records.mediaFor(propertyId), isEmpty);
    expect(records.coverFor(propertyId), isNull);
  });

  test('property media cannot be attached to a missing property', () {
    expect(
      () => DemoRecords.instance.addPropertyMedia(999999, const ['/tmp/photo.jpg']),
      throwsArgumentError,
    );
  });

  test('cover selection rejects a photo from another property', () {
    final records = DemoRecords.instance;
    records.addProperty(
      const PropertyRecord(
        id: 0, title: 'Media owner A', type: 'اداری',
        neighborhood: 'ونک', size: '۱۰۰', status: 'فعال',
      ),
      deal: 'فروش',
      price: 'قیمت توافقی',
    );
    final firstPropertyId = records.properties.first.id;
    records.addPropertyMedia(firstPropertyId, const ['/tmp/a.jpg']);
    final mediaId = records.mediaFor(firstPropertyId).single.id;

    records.addProperty(
      const PropertyRecord(
        id: 0, title: 'Media owner B', type: 'اداری',
        neighborhood: 'جردن', size: '۱۲۰', status: 'فعال',
      ),
      deal: 'اجاره',
      price: 'رهن توافقی',
    );
    final secondPropertyId = records.properties.first.id;

    expect(
      () => records.setCoverMedia(secondPropertyId, mediaId),
      throwsArgumentError,
    );
  });
}
