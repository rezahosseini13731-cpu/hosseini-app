/// Deterministic, explainable matching for the in-memory HOSSEINI prototype.
/// No Flutter, database, network, or LLM dependency.
enum MatchOutcome { matched, reviewRequired, notMatched, excluded }
enum CriterionState { passed, failed, unknown }

class MatchNeedInput {
  const MatchNeedInput({
    required this.personId, required this.personName, required this.needId,
    required this.deal, required this.propertyType, required this.areas,
    required this.budget, required this.minSize, required this.maxSize,
    this.isActive = true,
  });
  final int personId, needId;
  final String personName, deal, propertyType, areas, budget, minSize, maxSize;
  final bool isActive;
}
class MatchPropertyInput {
  const MatchPropertyInput({
    required this.id, required this.title, required this.type,
    required this.neighborhood, required this.size, required this.status,
    required this.verificationStatus,
  });
  final int id;
  final String title, type, neighborhood, size, status, verificationStatus;
}
class MatchOfferInput {
  const MatchOfferInput({
    required this.id, required this.propertyId, required this.deal,
    required this.price, required this.status,
  });
  final int id, propertyId;
  final String deal, price, status;
}
class MatchCriterionResult {
  const MatchCriterionResult({
    required this.key, required this.label, required this.state, required this.detail,
  });
  final String key, label, detail;
  final CriterionState state;
}
class MatchCandidate {
  const MatchCandidate({
    required this.personId, required this.personName, required this.needId,
    required this.propertyId, required this.propertyTitle, required this.offerId,
    required this.deal, required this.offerPrice, required this.outcome,
    required this.criteria,
  });
  final int personId, needId, propertyId, offerId;
  final String personName, propertyTitle, deal, offerPrice;
  final MatchOutcome outcome;
  final List<MatchCriterionResult> criteria;
  bool get isSuggestion => outcome == MatchOutcome.matched ||
      outcome == MatchOutcome.reviewRequired;
  int get passedCount => criteria.where((x) => x.state == CriterionState.passed).length;
  int get failedCount => criteria.where((x) => x.state == CriterionState.failed).length;
  int get unknownCount => criteria.where((x) => x.state == CriterionState.unknown).length;
  String get outcomeLabel => switch (outcome) {
    MatchOutcome.matched => 'منطبق',
    MatchOutcome.reviewRequired => 'نیازمند بررسی',
    MatchOutcome.notMatched => 'نامنطبق',
    MatchOutcome.excluded => 'خارج از پیشنهاد فعال',
  };
}

class CustomerPropertyMatcher {
  const CustomerPropertyMatcher();

  List<MatchCandidate> evaluateAll({
    required Iterable<MatchNeedInput> needs,
    required Iterable<MatchPropertyInput> properties,
    required Iterable<MatchOfferInput> offers,
  }) {
    final propertyById = {for (final item in properties) item.id: item};
    final results = <MatchCandidate>[];
    for (final need in needs) {
      for (final offer in offers) {
        final property = propertyById[offer.propertyId];
        if (property != null) {
          results.add(evaluate(need: need, property: property, offer: offer));
        }
      }
    }
    return List.unmodifiable(results);
  }

  MatchCandidate evaluate({
    required MatchNeedInput need,
    required MatchPropertyInput property,
    required MatchOfferInput offer,
  }) {
    final criteria = <MatchCriterionResult>[];
    if (!need.isActive || offer.status != 'فعال' ||
        const {'متوقف', 'بایگانی', 'ناموجود', 'فروخته‌شده', 'اجاره‌رفته'}
            .contains(property.status)) {
      return _candidate(need, property, offer, MatchOutcome.excluded, criteria);
    }
    _add(criteria, 'deal', 'نوع معامله', _compareKnown(
      need.deal, offer.deal, 'درخواست: ' + need.deal + ' · پیشنهاد: ' + offer.deal));
    if (need.propertyType.trim().isNotEmpty && need.propertyType != 'نامشخص') {
      _add(criteria, 'type', 'نوع ملک', _compareKnown(
        need.propertyType, property.type, 'درخواست: ' + need.propertyType + ' · ملک: ' + property.type));
    }
    if (need.areas.trim().isNotEmpty) {
      final wanted = _splitAreas(need.areas);
      final actual = _normalizeText(property.neighborhood);
      if (actual.isEmpty || wanted.isEmpty) {
        _add(criteria, 'area', 'محدوده', _unknown('اطلاعات محدوده برای بررسی کافی نیست.'));
      } else if (wanted.contains(actual)) {
        _add(criteria, 'area', 'محدوده', _passed('محله ملک در محدوده‌های درخواستی است.'));
      } else {
        _add(criteria, 'area', 'محدوده',
          _failed('محله ملک (' + property.neighborhood + ') در محدوده‌های ثبت‌شده نیست.'));
      }
    }
    final minSize = _parsePositiveInteger(need.minSize);
    final maxSize = _parsePositiveInteger(need.maxSize);
    if (need.minSize.trim().isNotEmpty || need.maxSize.trim().isNotEmpty) {
      final actualSize = _parsePositiveInteger(property.size);
      if ((need.minSize.trim().isNotEmpty && minSize == null) ||
          (need.maxSize.trim().isNotEmpty && maxSize == null) ||
          (minSize != null && maxSize != null && minSize > maxSize)) {
        _add(criteria, 'size', 'متراژ', _unknown('بازه متراژ درخواست معتبر یا کامل نیست.'));
      } else if (actualSize == null) {
        _add(criteria, 'size', 'متراژ', _unknown('متراژ ملک برای بررسی عددی ثبت نشده است.'));
      } else if ((minSize != null && actualSize < minSize) ||
          (maxSize != null && actualSize > maxSize)) {
        _add(criteria, 'size', 'متراژ',
          _failed('متراژ ملک ' + actualSize.toString() + ' متر خارج از بازه درخواستی است.'));
      } else {
        _add(criteria, 'size', 'متراژ',
          _passed('متراژ ملک ' + actualSize.toString() + ' متر در بازه درخواستی است.'));
      }
    }
    if (need.budget.trim().isNotEmpty) {
      if (need.deal != 'فروش') {
        _add(criteria, 'budget', 'شرایط مالی', _unknown(
          'بودجه اجاره در مدل فعلی به رهن و اجاره ماهانه تفکیک نشده؛ مقایسه حدسی انجام نمی‌شود.'));
      } else {
        final budget = _parseTomanAmount(need.budget);
        final price = _parseTomanAmount(offer.price);
        if (budget == null || price == null) {
          _add(criteria, 'budget', 'بودجه', _unknown(
            'مبلغ درخواست یا قیمت فروش به‌صورت عددی و قابل مقایسه ثبت نشده است.'));
        } else if (price > budget) {
          _add(criteria, 'budget', 'بودجه', _failed('قیمت فروش از سقف بودجه ثبت‌شده بیشتر است.'));
        } else {
          _add(criteria, 'budget', 'بودجه', _passed('قیمت فروش در سقف بودجه ثبت‌شده قرار دارد.'));
        }
      }
    }
    if (property.status == 'فعال') {
      _add(criteria, 'property_status', 'وضعیت پرونده ملک', _passed('پرونده ملک فعال است.'));
    } else {
      _add(criteria, 'property_status', 'وضعیت پرونده ملک',
        _unknown('وضعیت ملک «' + property.status + '» است و نیاز به بررسی دارد.'));
    }
    if (property.verificationStatus == 'تأییدشده') {
      _add(criteria, 'verification', 'اعتبار اطلاعات ملک', _passed('اطلاعات ملک تأیید شده است.'));
    } else {
      _add(criteria, 'verification', 'اعتبار اطلاعات ملک',
        _unknown('وضعیت اعتبار اطلاعات: ' + property.verificationStatus + '.'));
    }
    final failed = criteria.any((x) => x.state == CriterionState.failed);
    final unknown = criteria.any((x) => x.state == CriterionState.unknown);
    final outcome = failed ? MatchOutcome.notMatched
        : unknown ? MatchOutcome.reviewRequired : MatchOutcome.matched;
    return _candidate(need, property, offer, outcome, criteria);
  }

  MatchCandidate _candidate(MatchNeedInput need, MatchPropertyInput property,
      MatchOfferInput offer, MatchOutcome outcome, List<MatchCriterionResult> criteria) =>
    MatchCandidate(personId: need.personId, personName: need.personName,
      needId: need.needId, propertyId: property.id, propertyTitle: property.title,
      offerId: offer.id, deal: offer.deal, offerPrice: offer.price,
      outcome: outcome, criteria: List.unmodifiable(criteria));

  void _add(List<MatchCriterionResult> list, String key, String label, _Value value) {
    list.add(MatchCriterionResult(key: key, label: label, state: value.state, detail: value.detail));
  }
  _Value _compareKnown(String requested, String actual, String detail) {
    if (requested.trim().isEmpty || actual.trim().isEmpty) {
      return _unknown('اطلاعات لازم برای مقایسه کامل نیست.');
    }
    return _normalizeText(requested) == _normalizeText(actual)
        ? _passed(detail) : _failed(detail);
  }
  String _normalizeText(String value) => value.trim().replaceAll('ي', 'ی')
      .replaceAll('ك', 'ک').replaceAll('\u200c', ' ')
      .replaceAll(RegExp(r'\s+'), ' ').toLowerCase();
  List<String> _splitAreas(String value) => value
      .split(RegExp(r'[,،;؛/|]|\s+و\s+'))
      .map(_normalizeText).where((x) => x.isNotEmpty).toSet().toList();
  String _digits(String value) {
    const persian = '۰۱۲۳۴۵۶۷۸۹', arabic = '٠١٢٣٤٥٦٧٨٩';
    var output = value;
    for (var i = 0; i < 10; i++) {
      output = output.replaceAll(persian[i], '$i').replaceAll(arabic[i], '$i');
    }
    return output.replaceAll('٬', '').replaceAll(',', '').replaceAll(' ', '');
  }
  int? _parsePositiveInteger(String value) {
    final normalized = _digits(value);
    // Decimal or multi-value input must not be collapsed into a different
    // integer (for example, 185.5 must never become 1855 square meters).
    if (RegExp(r'[.٫]').hasMatch(normalized)) return null;
    final matches = RegExp(r'\d+').allMatches(normalized).toList();
    if (matches.length != 1) return null;
    final parsed = int.tryParse(matches.single.group(0)!);
    return parsed != null && parsed > 0 ? parsed : null;
  }
  int? _parseTomanAmount(String value) {
    // Property offers may include both total price and price per square meter.
    // The explicitly labelled total is the comparable offer amount.
    final totalPrice = RegExp(r'قیمت\s*کل\s*[:：]?\s*([^·|]+)').firstMatch(value);
    final normalized = _digits(totalPrice?.group(1) ?? value);
    final numbers = RegExp(r'\d+').allMatches(normalized).toList();
    if (numbers.length != 1) return null;
    final amount = int.tryParse(numbers.single.group(0)!);
    if (amount == null || amount <= 0) return null;
    final scale = normalized.contains('میلیارد') ? 1000000000
        : normalized.contains('میلیون') ? 1000000
        : normalized.contains('هزار') ? 1000 : 1;
    return amount * scale;
  }
}
class _Value {
  const _Value(this.state, this.detail);
  final CriterionState state;
  final String detail;
}
_Value _passed(String detail) => _Value(CriterionState.passed, detail);
_Value _failed(String detail) => _Value(CriterionState.failed, detail);
_Value _unknown(String detail) => _Value(CriterionState.unknown, detail);
