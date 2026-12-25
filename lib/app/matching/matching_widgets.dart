import 'package:flutter/material.dart';

import '../screens/customer_flows.dart' show CustomerNeed, CustomerRecords;
import '../screens/person_profile_screen.dart' show PersonProfileScreen;
import '../screens/record_flows.dart'
    show DemoRecords, OfferRecord, PropertyDetailScreen, PropertyRecord;
import 'customer_property_matcher.dart';

const _matcher = CustomerPropertyMatcher();

MatchNeedInput _needInput(int personId, String name, CustomerNeed need, {bool isActive = true}) =>
    MatchNeedInput(personId: personId, personName: name, needId: need.id,
      deal: need.deal, propertyType: need.propertyType, areas: need.areas,
      budget: need.budget, minSize: need.minSize, maxSize: need.maxSize,
      isActive: isActive);

MatchPropertyInput _propertyInput(PropertyRecord p) => MatchPropertyInput(
  id: p.id, title: p.title, type: p.type, neighborhood: p.neighborhood,
  size: p.size, status: p.status, verificationStatus: p.verificationStatus,
);
MatchOfferInput _offerInput(OfferRecord o) => MatchOfferInput(
  id: o.id, propertyId: o.propertyId, deal: o.deal, price: o.price, status: o.status,
);

List<MatchNeedInput> _allCustomerNeeds() {
  final rows = <MatchNeedInput>[];
  for (final person in DemoRecords.instance.people) {
    if (!person.roles.contains('مشتری')) continue;
    final profile = CustomerRecords.instance.profileFor(person.id);
    if (profile.stage == 'بدون نتیجه / بایگانی') continue;
    for (final need in profile.needs) {
      rows.add(_needInput(person.id, person.name, need));
    }
  }
  return rows;
}

class CustomerNeedMatchingSection extends StatelessWidget {
  const CustomerNeedMatchingSection({super.key, required this.personId, required this.need});
  final int personId;
  final CustomerNeed need;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: DemoRecords.instance,
    builder: (context, _) => AnimatedBuilder(
      animation: CustomerRecords.instance,
      builder: (context, _) {
        final person = DemoRecords.instance.people.where((p) => p.id == personId);
        if (person.isEmpty) return const SizedBox.shrink();
        final profile = CustomerRecords.instance.profileFor(personId);
        final candidates = _matcher.evaluateAll(
          needs: [_needInput(personId, person.first.name, need,
            isActive: profile.stage != 'بدون نتیجه / بایگانی')],
          properties: DemoRecords.instance.properties.map(_propertyInput),
          offers: DemoRecords.instance.offers.map(_offerInput),
        ).where((x) => x.isSuggestion).toList()
          ..sort((a, b) {
            final status = a.outcome.index.compareTo(b.outcome.index);
            return status != 0 ? status : a.propertyTitle.compareTo(b.propertyTitle);
          });
        final grouped = <int, List<MatchCandidate>>{};
        for (final item in candidates) {
          grouped.putIfAbsent(item.propertyId, () => []).add(item);
        }
        return Card(
          margin: const EdgeInsets.only(top: 5, bottom: 8),
          child: ExpansionTile(
            key: PageStorageKey('need-matches-' + personId.toString() + '-' + need.id.toString()),
            title: const Text('املاک منطبق با این درخواست',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
            subtitle: Text(candidates.length.toString() + ' پیشنهاد قابل بررسی'),
            children: [
              if (grouped.isEmpty)
                const Padding(padding: EdgeInsets.all(14),
                  child: Text('در پیشنهادهای فعال، مورد منطبق یا نیازمند بررسی پیدا نشد.',
                    textAlign: TextAlign.center)),
              for (final entry in grouped.entries)
                ExpansionTile(
                  key: PageStorageKey('need-match-property-' + personId.toString() +
                      '-' + need.id.toString() + '-' + entry.key.toString()),
                  title: Text(entry.value.first.propertyTitle),
                  subtitle: Text(entry.value.length.toString() + ' پیشنهاد مستقل'),
                  children: [
                    for (final item in entry.value)
                      ListTile(
                        dense: true,
                        title: Text(item.deal + ' · ' + item.offerPrice),
                        subtitle: Text(item.outcomeLabel + '\n' + _candidateDetails(item),
                          maxLines: 4, overflow: TextOverflow.ellipsis),
                        isThreeLine: true,
                        trailing: const Icon(Icons.chevron_left_rounded),
                        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                          builder: (_) => PropertyDetailScreen(id: item.propertyId))),
                      ),
                  ],
                ),
            ],
          ),
        );
      },
    ),
  );
}

class PropertyMatchingSection extends StatelessWidget {
  const PropertyMatchingSection({super.key, required this.propertyId});
  final int propertyId;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: DemoRecords.instance,
    builder: (context, _) => AnimatedBuilder(
      animation: CustomerRecords.instance,
      builder: (context, _) {
        final properties = DemoRecords.instance.properties.where((p) => p.id == propertyId);
        if (properties.isEmpty) return const SizedBox.shrink();
        final candidates = _matcher.evaluateAll(
          needs: _allCustomerNeeds(),
          properties: [_propertyInput(properties.first)],
          offers: DemoRecords.instance.offersFor(propertyId).map(_offerInput),
        ).where((x) => x.isSuggestion).toList()
          ..sort((a, b) {
            final status = a.outcome.index.compareTo(b.outcome.index);
            return status != 0 ? status : a.personName.compareTo(b.personName);
          });
        final grouped = <int, List<MatchCandidate>>{};
        for (final item in candidates) {
          grouped.putIfAbsent(item.personId, () => []).add(item);
        }
        return Card(
          child: ExpansionTile(
            key: PageStorageKey('property-matching-' + propertyId.toString()),
            title: const Text('مشتریان منطبق با این فایل',
              style: TextStyle(fontWeight: FontWeight.w800)),
            subtitle: Text(candidates.length.toString() + ' درخواست قابل بررسی از ' +
                grouped.length.toString() + ' مشتری'),
            children: [
              if (grouped.isEmpty)
                const Padding(padding: EdgeInsets.all(14),
                  child: Text('برای پیشنهادهای فعال این ملک، مورد منطبق یا نیازمند بررسی پیدا نشد.',
                    textAlign: TextAlign.center)),
              for (final entry in grouped.entries)
                ExpansionTile(
                  key: PageStorageKey('property-match-person-' + propertyId.toString() +
                      '-' + entry.key.toString()),
                  title: Text(entry.value.first.personName),
                  subtitle: Text(entry.value.length.toString() + ' درخواست مستقل'),
                  children: [
                    for (final item in entry.value)
                      ListTile(
                        dense: true,
                        title: Text('نیاز شماره ' + item.needId.toString() + ' · ' + item.deal),
                        subtitle: Text(item.outcomeLabel + ' · ' + item.offerPrice +
                            '\n' + _candidateDetails(item),
                          maxLines: 4, overflow: TextOverflow.ellipsis),
                        isThreeLine: true,
                        trailing: const Icon(Icons.chevron_left_rounded),
                        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                          builder: (_) => PersonProfileScreen(id: item.personId))),
                      ),
                  ],
                ),
            ],
          ),
        );
      },
    ),
  );
}

String _candidateDetails(MatchCandidate candidate) {
  final relevant = candidate.criteria.where((item) =>
      item.state != CriterionState.passed || candidate.criteria.length <= 3);
  final details = relevant.map((item) => item.label + ': ' + item.detail).toList();
  return details.isEmpty ? 'همه شروط ثبت‌شده تأیید شده‌اند.' : details.join(' · ');
}
