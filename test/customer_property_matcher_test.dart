import 'package:flutter_test/flutter_test.dart';
import 'package:hosseini_app/app/matching/customer_property_matcher.dart';

void main() {
  const matcher = CustomerPropertyMatcher();

  MatchNeedInput need({
    int id = 1, String deal = 'فروش', String type = 'اداری',
    String areas = 'ونک', String budget = '۱۳۰ میلیارد تومان',
    String min = '۱۰۰', String max = '۲۰۰', bool active = true,
  }) => MatchNeedInput(
    personId: 7, personName: 'مشتری آزمایشی', needId: id,
    deal: deal, propertyType: type, areas: areas, budget: budget,
    minSize: min, maxSize: max, isActive: active,
  );

  const property = MatchPropertyInput(
    id: 11, title: 'دفتر نمونه', type: 'اداری', neighborhood: 'ونک',
    size: '۱۸۵', status: 'فعال', verificationStatus: 'تأییدشده',
  );
  const sale = MatchOfferInput(
    id: 21, propertyId: 11, deal: 'فروش',
    price: '۱۲۵ میلیارد تومان', status: 'فعال',
  );

  test('all known required criteria passing produces MATCHED', () {
    final result = matcher.evaluate(need: need(), property: property, offer: sale);
    expect(result.outcome, MatchOutcome.matched);
    expect(result.failedCount, 0);
    expect(result.unknownCount, 0);
  });
  test('deal mismatch is a known failure', () {
    final result = matcher.evaluate(need: need(deal: 'اجاره', budget: ''),
      property: property, offer: sale);
    expect(result.outcome, MatchOutcome.notMatched);
    expect(result.criteria.first.key, 'deal');
  });
  test('property type mismatch is not rescued by other passing criteria', () {
    final result = matcher.evaluate(need: need(type: 'تجاری'), property: property, offer: sale);
    expect(result.outcome, MatchOutcome.notMatched);
  });
  test('area accepts one of multiple explicit neighborhoods', () {
    final result = matcher.evaluate(need: need(areas: 'جردن و ونک'), property: property, offer: sale);
    expect(result.outcome, MatchOutcome.matched);
  });
  test('area matching normalizes Persian zero-width joiner spacing', () {
    const parkWay = MatchPropertyInput(id: 12, title: 'ملک پارک وی', type: 'اداری',
      neighborhood: 'پارک‌وی', size: '۱۸۵', status: 'فعال', verificationStatus: 'تأییدشده');
    const parkWayOffer = MatchOfferInput(id: 28, propertyId: 12, deal: 'فروش',
      price: '۱۲۵ میلیارد تومان', status: 'فعال');
    final result = matcher.evaluate(need: need(areas: 'پارک وی'), property: parkWay, offer: parkWayOffer);
    expect(result.outcome, MatchOutcome.matched);
  });
  test('area mismatch is not matched', () {
    final result = matcher.evaluate(need: need(areas: 'جردن'), property: property, offer: sale);
    expect(result.outcome, MatchOutcome.notMatched);
  });
  test('size outside requested bounds is not matched', () {
    final result = matcher.evaluate(need: need(min: '۱۹۰', max: '۲۲۰'), property: property, offer: sale);
    expect(result.outcome, MatchOutcome.notMatched);
  });
  test('unknown property size produces review required, not zero', () {
    const unknownSize = MatchPropertyInput(id: 11, title: 'دفتر نمونه', type: 'اداری',
      neighborhood: 'ونک', size: '', status: 'فعال', verificationStatus: 'تأییدشده');
    final result = matcher.evaluate(need: need(), property: unknownSize, offer: sale);
    expect(result.outcome, MatchOutcome.reviewRequired);
    expect(result.criteria.any((x) => x.key == 'size' && x.state == CriterionState.unknown), isTrue);
  });
  test('fractional size is unknown rather than concatenated into another integer', () {
    const fractionalSize = MatchPropertyInput(id: 11, title: 'دفتر نمونه', type: 'اداری',
      neighborhood: 'ونک', size: '۱۸۵٫۵', status: 'فعال', verificationStatus: 'تأییدشده');
    final result = matcher.evaluate(need: need(), property: fractionalSize, offer: sale);
    expect(result.outcome, MatchOutcome.reviewRequired);
    expect(result.criteria.singleWhere((x) => x.key == 'size').state, CriterionState.unknown);
  });
  test('multiple numeric size values are ambiguous and remain unknown', () {
    const ambiguousSize = MatchPropertyInput(id: 11, title: 'دفتر نمونه', type: 'اداری',
      neighborhood: 'ونک', size: '۱۸۵ تا ۱۹۰', status: 'فعال', verificationStatus: 'تأییدشده');
    final result = matcher.evaluate(need: need(), property: ambiguousSize, offer: sale);
    expect(result.outcome, MatchOutcome.reviewRequired);
    expect(result.criteria.singleWhere((x) => x.key == 'size').state, CriterionState.unknown);
  });
  test('sale budget compares Persian digits and billion Toman units', () {
    final result = matcher.evaluate(need: need(budget: '۱۳۰ میلیارد'), property: property, offer: sale);
    expect(result.outcome, MatchOutcome.matched);
  });
  test('sale budget reads labelled total price, not price per square meter', () {
    const detailedOffer = MatchOfferInput(id: 27, propertyId: 11, deal: 'فروش',
      price: 'قیمت کل: ۱۲۵ میلیارد تومان · قیمت هر متر: ۶۸۰ میلیون تومان', status: 'فعال');
    final result = matcher.evaluate(need: need(budget: '۱۳۰ میلیارد'),
      property: property, offer: detailedOffer);
    expect(result.outcome, MatchOutcome.matched);
    expect(result.criteria.singleWhere((x) => x.key == 'budget').state, CriterionState.passed);
  });
  test('price above budget is a known failure', () {
    const expensive = MatchOfferInput(id: 22, propertyId: 11, deal: 'فروش',
      price: '۱۴۰ میلیارد تومان', status: 'فعال');
    final result = matcher.evaluate(need: need(budget: '۱۳۰ میلیارد'),
      property: property, offer: expensive);
    expect(result.outcome, MatchOutcome.notMatched);
  });
  test('unparseable sale price remains unknown', () {
    const negotiable = MatchOfferInput(id: 23, propertyId: 11, deal: 'فروش',
      price: 'قیمت توافقی', status: 'فعال');
    final result = matcher.evaluate(need: need(), property: property, offer: negotiable);
    expect(result.outcome, MatchOutcome.reviewRequired);
  });
  test('rent budget is not converted into a guessed deposit/rent score', () {
    const rentNeed = MatchNeedInput(personId: 7, personName: 'مشتری آزمایشی', needId: 2,
      deal: 'اجاره', propertyType: 'اداری', areas: 'ونک',
      budget: 'رهن ۵ میلیارد · اجاره ۱۰۰ میلیون', minSize: '۱۰۰', maxSize: '۲۰۰');
    const rentOffer = MatchOfferInput(id: 24, propertyId: 11, deal: 'اجاره',
      price: 'رهن ۵ میلیارد · اجاره ۱۲۰ میلیون', status: 'فعال');
    final result = matcher.evaluate(need: rentNeed, property: property, offer: rentOffer);
    expect(result.outcome, MatchOutcome.reviewRequired);
    expect(result.criteria.singleWhere((x) => x.key == 'budget').state, CriterionState.unknown);
  });
  test('non-active offer is excluded from active suggestions', () {
    const archived = MatchOfferInput(id: 25, propertyId: 11, deal: 'فروش',
      price: '۱۲۵ میلیارد تومان', status: 'بایگانی');
    final result = matcher.evaluate(need: need(), property: property, offer: archived);
    expect(result.outcome, MatchOutcome.excluded);
    expect(result.isSuggestion, isFalse);
  });
  test('inactive need is excluded', () {
    final result = matcher.evaluate(need: need(active: false), property: property, offer: sale);
    expect(result.outcome, MatchOutcome.excluded);
  });
  test('property requiring review remains a review candidate', () {
    const reviewProperty = MatchPropertyInput(id: 11, title: 'دفتر نمونه', type: 'اداری',
      neighborhood: 'ونک', size: '۱۸۵', status: 'نیازمند بررسی', verificationStatus: 'اظهار مالک');
    final result = matcher.evaluate(need: need(budget: ''), property: reviewProperty, offer: sale);
    expect(result.outcome, MatchOutcome.reviewRequired);
  });
  test('known failure takes precedence over another unknown criterion', () {
    const incomplete = MatchPropertyInput(id: 11, title: 'دفتر نمونه', type: 'اداری',
      neighborhood: 'جردن', size: '', status: 'فعال', verificationStatus: 'تأییدنشده');
    final result = matcher.evaluate(need: need(), property: incomplete, offer: sale);
    expect(result.outcome, MatchOutcome.notMatched);
    expect(result.unknownCount, greaterThan(0));
    expect(result.failedCount, greaterThan(0));
  });
  test('one physical property can expose separate sale and rent offer candidates', () {
    const rentNeed = MatchNeedInput(personId: 7, personName: 'مشتری آزمایشی', needId: 2,
      deal: 'اجاره', propertyType: 'اداری', areas: 'ونک', budget: '',
      minSize: '۱۰۰', maxSize: '۲۰۰');
    const rentOffer = MatchOfferInput(id: 26, propertyId: 11, deal: 'اجاره',
      price: 'رهن ۵ میلیارد · اجاره ۱۲۰ میلیون', status: 'فعال');
    final results = matcher.evaluateAll(needs: [need(), rentNeed],
      properties: [property], offers: [sale, rentOffer]);
    expect(results, hasLength(4));
    expect(results.where((x) => x.needId == 1 && x.offerId == 21), hasLength(1));
    expect(results.where((x) => x.needId == 2 && x.offerId == 26), hasLength(1));
    expect(results.where((x) => x.outcome == MatchOutcome.notMatched), hasLength(2));
  });
  test('multiple needs preserve independent need IDs for one person', () {
    final results = matcher.evaluateAll(
      needs: [need(id: 101), need(id: 102, areas: 'جردن')],
      properties: [property], offers: [sale]);
    expect(results.map((x) => x.needId), [101, 102]);
    expect(results.map((x) => x.personId).toSet(), {7});
  });
}
