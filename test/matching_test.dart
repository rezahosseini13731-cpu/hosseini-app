import 'package:flutter_test/flutter_test.dart';
import 'package:hosseini_app/main.dart';

void main() {
  group('matchStatus', () {
    final property = <String, dynamic>{
      'deal': 'فروش',
      'area': 'ونک',
      'size': 120,
      'price': 50000000000,
    };
    final client = <String, dynamic>{
      'deal': 'خرید',
      'area': 'ونک',
      'size': 100,
      'budget': 60000000000,
    };

    test('confirms only when every supported sale criterion is known and met', () {
      expect(matchStatus(property, client), 'تطبیق کامل معیارهای مشخص');
    });

    test('keeps missing area as incomplete instead of treating it as a match', () {
      final incompleteClient = <String, dynamic>{...client}..remove('area');
      expect(
        matchStatus(property, incompleteClient),
        'نیازمند تکمیل اطلاعات',
      );
    });

    test('rejects a known area mismatch', () {
      final otherArea = <String, dynamic>{...client, 'area': 'جردن'};
      expect(matchStatus(property, otherArea), 'نامنطبق');
    });

    test('does not apply an unapproved rent conversion ratio', () {
      final rentalProperty = <String, dynamic>{
        'deal': 'اجاره',
        'area': 'ونک',
        'size': 120,
        'deposit': 30000000000,
        'rent': 100000000,
      };
      final rentalClient = <String, dynamic>{
        'deal': 'اجاره',
        'area': 'ونک',
        'size': 100,
        'budget': 30000000000,
      };
      expect(
        matchStatus(rentalProperty, rentalClient),
        'نیازمند تکمیل اطلاعات',
      );
    });

    test('rejects incompatible sale and rent transaction types', () {
      final rentalClient = <String, dynamic>{...client, 'deal': 'اجاره'};
      expect(matchStatus(property, rentalClient), 'نامنطبق');
    });
  });
}
