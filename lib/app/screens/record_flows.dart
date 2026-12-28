import 'dart:io';
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../matching/matching_widgets.dart';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/services.dart';
import 'follow_up_flows.dart' as followups;
import '../../core/utils/persian_numbers.dart';
import '../../core/theme/hosseini_theme.dart';
import '../../core/utils/jalali_date.dart';
import '../../core/utils/contact_actions.dart';
import '../../core/widgets/section_heading.dart';
import '../../core/widgets/hosseini_glass.dart';

class PropertyDetails {
  const PropertyDetails({
    this.buildingAge = '', this.floor = '', this.unitCount = '', this.bedrooms = '',
    this.parking = '', this.elevator = '', this.storage = '', this.ceilingHeight = '',
    this.usableCeilingHeight = '', this.landArea = '', this.buildingArea = '',
    this.frontage = '', this.doorwayWidth = '', this.landLength = '', this.landWidth = '',
    this.floorCount = '', this.yardArea = '', this.usage = '', this.goodwill = '',
    this.rentalIncome = '', this.participationIntent = 'نامشخص',
    this.guardPersonId, this.guardRole = 'نگهبان',
    this.viewingSchedule = '', this.viewingNotes = '',
  });
  final String buildingAge, floor, unitCount, bedrooms, parking, elevator, storage;
  final String ceilingHeight, usableCeilingHeight, landArea, buildingArea;
  final String frontage, doorwayWidth, landLength, landWidth, floorCount, yardArea;
  final String usage, goodwill, rentalIncome, participationIntent;
  final int? guardPersonId;
  final String guardRole, viewingSchedule, viewingNotes;
}

const List<String> propertyTypes = [
  'اداری', 'مسکونی', 'تجاری', 'مستغلات', 'ویلایی', 'زمین', 'کلنگی',
];
const List<String> propertyVerificationStatuses = [
  'تأییدشده', 'اظهار مالک', 'تأییدنشده', 'نیازمند به‌روزرسانی',
];

class PropertyDraftRecord {
  const PropertyDraftRecord({required this.id, required this.values, required this.updatedAt});
  final int id;
  final Map<String, String> values;
  final DateTime updatedAt;
}

class PropertyRecord {
  const PropertyRecord({required this.id, required this.title, required this.type,
    required this.neighborhood, required this.size, required this.status,
    this.notes = '', this.details = const PropertyDetails(),
    this.address = '', this.mapLink = '', this.documentType = '', this.ownerPersonId,
    this.verificationStatus = 'تأییدنشده', this.lastReviewedAt, this.lastVisitedAt,
    this.createdAt, this.updatedAt});
  final int id;
  final String title, type, neighborhood, size, status, notes, verificationStatus;
  final String address, mapLink, documentType;
  final int? ownerPersonId;
  final DateTime? lastReviewedAt, lastVisitedAt, createdAt, updatedAt;
  final PropertyDetails details;
  PropertyRecord copyWith({String? title, String? type, String? neighborhood,
    String? size, String? status, String? notes, PropertyDetails? details,
    String? address, String? mapLink, String? documentType, int? ownerPersonId,
    String? verificationStatus, DateTime? lastReviewedAt, DateTime? lastVisitedAt,
    DateTime? createdAt, DateTime? updatedAt}) => PropertyRecord(
      id: id, title: title ?? this.title, type: type ?? this.type,
      neighborhood: neighborhood ?? this.neighborhood, size: size ?? this.size,
      status: status ?? this.status, notes: notes ?? this.notes, details: details ?? this.details,
      address: address ?? this.address, mapLink: mapLink ?? this.mapLink,
      documentType: documentType ?? this.documentType, ownerPersonId: ownerPersonId ?? this.ownerPersonId,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
      lastVisitedAt: lastVisitedAt ?? this.lastVisitedAt,
      createdAt: createdAt ?? this.createdAt, updatedAt: updatedAt ?? this.updatedAt);
}

class OfferRecord {
  const OfferRecord({required this.id, required this.propertyId, required this.deal,
    required this.price, required this.status, this.statusBeforeArchive,
    this.archivedAt, this.archiveFollowUpDate});
  final int id, propertyId;
  final String deal, price, status;
  final String? statusBeforeArchive;
  final DateTime? archivedAt;
  /// A date-only Gregorian calendar day selected in the Jalali UI (local midnight).
  final DateTime? archiveFollowUpDate;

  OfferRecord copyWith({String? deal, String? price, String? status,
    String? statusBeforeArchive, DateTime? archivedAt, DateTime? archiveFollowUpDate,
    bool clearArchiveMetadata = false, bool clearArchiveFollowUpDate = false}) => OfferRecord(
      id: id, propertyId: propertyId, deal: deal ?? this.deal,
      price: price ?? this.price, status: status ?? this.status,
      statusBeforeArchive: clearArchiveMetadata ? null : statusBeforeArchive ?? this.statusBeforeArchive,
      archivedAt: clearArchiveMetadata ? null : archivedAt ?? this.archivedAt,
      archiveFollowUpDate: clearArchiveMetadata || clearArchiveFollowUpDate
          ? null : archiveFollowUpDate ?? this.archiveFollowUpDate);
}

class PersonRecord {
  const PersonRecord({required this.id, required this.name, required this.phone,
    required this.roles, required this.areas, this.notes = '', this.relationshipLabel = '',
    this.telegramHandle = '', this.instagramHandle = '', this.photoPath});
  final int id;
  final String name, phone, areas, notes, relationshipLabel, telegramHandle, instagramHandle;
  final String? photoPath;
  final Set<String> roles;
  PersonRecord copyWith({String? name, String? phone, Set<String>? roles, String? areas,
    String? notes, String? relationshipLabel, String? telegramHandle, String? instagramHandle,
    String? photoPath, bool clearPhoto = false}) =>
    PersonRecord(id: id, name: name ?? this.name, phone: phone ?? this.phone,
      roles: roles ?? this.roles, areas: areas ?? this.areas, notes: notes ?? this.notes,
      relationshipLabel: relationshipLabel ?? this.relationshipLabel,
      telegramHandle: telegramHandle ?? this.telegramHandle,
      instagramHandle: instagramHandle ?? this.instagramHandle,
      photoPath: clearPhoto ? null : photoPath ?? this.photoPath);
}

class PersonPhoneHistoryRecord {
  const PersonPhoneHistoryRecord({required this.number, required this.changedAt});
  final String number;
  final DateTime changedAt;
}
class PersonCommunicationRecord {
  const PersonCommunicationRecord({required this.id, required this.channel, required this.direction, required this.summary, required this.occurredAt});
  final int id;
  final String channel, direction, summary;
  final DateTime occurredAt;
}
class PersonActivityRecord {
  const PersonActivityRecord({required this.id, required this.title, required this.detail, required this.occurredAt});
  final int id;
  final String title, detail;
  final DateTime occurredAt;
}
class PersonInternalNoteRecord {
  const PersonInternalNoteRecord({required this.id, required this.body, required this.createdAt, this.author});
  final int id;
  final String body;
  final DateTime createdAt;
  final String? author;
}
class GuardPropertyAssignment {
  const GuardPropertyAssignment({required this.personId, required this.propertyId, required this.roleLabel, required this.isCurrent, required this.assignedAt, this.endedAt});
  final int personId, propertyId;
  final String roleLabel;
  final bool isCurrent;
  final DateTime assignedAt;
  final DateTime? endedAt;
}
class OwnershipShare {
  const OwnershipShare({required this.personId, required this.percent});
  final int personId;
  final int percent;
}

class PropertyMediaRecord {
  const PropertyMediaRecord({required this.id, required this.propertyId, required this.path, required this.addedAt});
  final int id, propertyId;
  final String path;
  final DateTime addedAt;
}

class PropertyVideoRecord {
  const PropertyVideoRecord({required this.id, required this.propertyId, required this.path, required this.addedAt});
  final int id, propertyId;
  final String path;
  final DateTime addedAt;
}

class PropertyActivityRecord {
  const PropertyActivityRecord({
    required this.id, required this.propertyId, required this.action,
    required this.detail, required this.occurredAt,
  });
  final int id, propertyId;
  final String action, detail;
  final DateTime occurredAt;
}

class OfferActivityRecord {
  const OfferActivityRecord({required this.id, required this.offerId,
    required this.action, required this.detail, required this.occurredAt});
  final int id, offerId;
  final String action, detail;
  final DateTime occurredAt;
}

class DemoRecords extends ChangeNotifier {
  DemoRecords._();
  static final instance = DemoRecords._();
  int _nextPropertyId = 5, _nextOfferId = 5, _nextPersonId = 4, _nextActivityId = 1, _nextMediaId = 1, _nextVideoId = 1, _nextDraftId = 1;
  final List<PropertyDraftRecord> propertyDrafts = [];
  final Map<int, List<OwnershipShare>> _ownership = {};
  final Map<int, List<PropertyActivityRecord>> _activity = {};
  final Map<int, List<OfferActivityRecord>> _offerActivity = {};
  final Map<int, List<OfferRecord>> _offerUndoStates = {};
  final Map<int, List<PropertyMediaRecord>> _media = {};
  final Map<int, List<PropertyVideoRecord>> _videos = {};
  final Map<int, int> _coverMediaIds = {};
  int _nextPersonEventId = 1;
  final Map<int, List<PersonPhoneHistoryRecord>> _phoneHistory = {};
  final Map<int, List<PersonCommunicationRecord>> _communications = {};
  final Map<int, List<PersonActivityRecord>> _personActivity = {};
  final Map<int, List<PersonInternalNoteRecord>> _personNotes = {};
  final Map<int, List<GuardPropertyAssignment>> _guardAssignments = {};
  final Map<int, DateTime> _personUpdatedAt = {};

  List<PersonPhoneHistoryRecord> phoneHistoryFor(int personId) =>
      List.unmodifiable(_phoneHistory[personId] ?? const <PersonPhoneHistoryRecord>[]);
  List<PersonCommunicationRecord> communicationsFor(int personId) =>
      List.unmodifiable(_communications[personId] ?? const <PersonCommunicationRecord>[]);
  List<PersonActivityRecord> personActivityFor(int personId) =>
      List.unmodifiable(_personActivity[personId] ?? const <PersonActivityRecord>[]);
  List<PersonInternalNoteRecord> notesFor(int personId) =>
      List.unmodifiable(_personNotes[personId] ?? const <PersonInternalNoteRecord>[]);
  List<GuardPropertyAssignment> guardAssignmentsFor(int personId) =>
      List.unmodifiable(_guardAssignments[personId] ?? const <GuardPropertyAssignment>[]);
  DateTime? lastPersonUpdateAt(int personId) => _personUpdatedAt[personId];

  void _recordPersonActivity(int personId, String title, String detail) {
    final rows = _personActivity.putIfAbsent(personId, () => <PersonActivityRecord>[]);
    rows.insert(0, PersonActivityRecord(id: _nextPersonEventId++, title: title,
      detail: detail, occurredAt: DateTime.now().toUtc()));
    _personUpdatedAt[personId] = DateTime.now().toUtc();
  }

  void addPersonNote(int personId, String body) {
    if (!people.any((person) => person.id == personId)) throw ArgumentError.value(personId, 'personId', 'Person does not exist');
    if (body.trim().isEmpty) throw ArgumentError.value(body, 'body', 'A note cannot be empty');
    final rows = _personNotes.putIfAbsent(personId, () => <PersonInternalNoteRecord>[]);
    rows.insert(0, PersonInternalNoteRecord(id: _nextPersonEventId++, body: body.trim(), createdAt: DateTime.now().toUtc()));
    _recordPersonActivity(personId, 'یادداشت داخلی ثبت شد', 'یک یادداشت داخلی جدید ثبت شد');
    notifyListeners();
  }

  void recordPersonCommunication(int personId, {required String channel, required String direction, required String summary}) {
    if (!people.any((person) => person.id == personId)) throw ArgumentError.value(personId, 'personId', 'Person does not exist');
    if (summary.trim().isEmpty) throw ArgumentError.value(summary, 'summary', 'A factual interaction summary is required');
    if (!['تماس', 'پیامک', 'ملاقات', 'سایر'].contains(channel)) throw ArgumentError.value(channel, 'channel');
    if (!['ورودی', 'خروجی'].contains(direction)) throw ArgumentError.value(direction, 'direction');
    final rows = _communications.putIfAbsent(personId, () => <PersonCommunicationRecord>[]);
    rows.insert(0, PersonCommunicationRecord(id: _nextPersonEventId++, channel: channel,
      direction: direction, summary: summary.trim(), occurredAt: DateTime.now().toUtc()));
    notifyListeners();
  }

  void setPropertyGuard(int propertyId, int? personId, {required String roleLabel}) {
    if (!properties.any((property) => property.id == propertyId)) {
      throw ArgumentError.value(propertyId, 'propertyId', 'Property does not exist');
    }
    if (personId != null) {
      final person = people.where((item) => item.id == personId);
      if (person.isEmpty || !person.first.roles.contains('نگهبان/سرایدار')) {
        throw ArgumentError.value(personId, 'personId', 'A registered guard/caretaker is required');
      }
    }
    final current = <int>[];
    for (final entry in _guardAssignments.entries) {
      if (entry.value.any((assignment) => assignment.propertyId == propertyId && assignment.isCurrent)) {
        current.add(entry.key);
      }
    }
    if (personId != null && current.length == 1 && current.first == personId) {
      final assignment = guardAssignmentsFor(personId).firstWhere((a) => a.propertyId == propertyId && a.isCurrent);
      if (assignment.roleLabel == roleLabel) return;
    }
    for (final oldPersonId in current) {
      endGuardAssignment(oldPersonId, propertyId);
    }
    if (personId != null) addGuardAssignment(personId, propertyId, roleLabel: roleLabel);
  }

  int savePropertyDraft(Map<String, String> values, {int? draftId}) {
    final cleaned = Map<String, String>.unmodifiable(values);
    final index = propertyDrafts.indexWhere((draft) => draft.id == draftId);
    if (index >= 0) {
      propertyDrafts[index] = PropertyDraftRecord(
        id: propertyDrafts[index].id, values: cleaned, updatedAt: DateTime.now().toUtc(),
      );
      notifyListeners();
      return propertyDrafts[index].id;
    }
    final draft = PropertyDraftRecord(
      id: _nextDraftId++, values: cleaned, updatedAt: DateTime.now().toUtc(),
    );
    propertyDrafts.insert(0, draft);
    notifyListeners();
    return draft.id;
  }

  void removePropertyDraft(int draftId) {
    propertyDrafts.removeWhere((draft) => draft.id == draftId);
    notifyListeners();
  }

  void addGuardAssignment(int personId, int propertyId, {required String roleLabel}) {
    final person = people.where((p) => p.id == personId);
    if (person.isEmpty || !person.first.roles.contains('نگهبان/سرایدار')) throw ArgumentError('نقش نگهبان/سرایدار باید صریحاً ثبت شده باشد.');
    if (!properties.any((p) => p.id == propertyId)) throw ArgumentError('ملک انتخاب‌شده وجود ندارد.');
    if (!['نگهبان', 'سرایدار'].contains(roleLabel)) throw ArgumentError.value(roleLabel, 'roleLabel', 'نقش ارتباط باید نگهبان یا سرایدار باشد.');
    final rows = _guardAssignments.putIfAbsent(personId, () => <GuardPropertyAssignment>[]);
    final current = rows.where((a) => a.propertyId == propertyId && a.isCurrent);
    if (current.isNotEmpty) {
      if (current.first.roleLabel != roleLabel) throw StateError('برای تغییر نقش، ابتدا ارتباط فعلی را پایان دهید و سپس ارتباط جدید را ثبت کنید.');
      return;
    }
    rows.insert(0, GuardPropertyAssignment(personId: personId, propertyId: propertyId,
      roleLabel: roleLabel, isCurrent: true, assignedAt: DateTime.now().toUtc()));
    _recordPersonActivity(personId, 'ارتباط با ملک ثبت شد', 'ارتباط با ملک شماره $propertyId ثبت شد');
    notifyListeners();
  }

  void endGuardAssignment(int personId, int propertyId) {
    final rows = _guardAssignments[personId];
    if (rows == null) return;
    final index = rows.indexWhere((a) => a.propertyId == propertyId && a.isCurrent);
    if (index < 0) return;
    final old = rows[index];
    rows[index] = GuardPropertyAssignment(personId: old.personId, propertyId: old.propertyId,
      roleLabel: old.roleLabel, isCurrent: false, assignedAt: old.assignedAt, endedAt: DateTime.now().toUtc());
    _recordPersonActivity(personId, 'ارتباط با ملک پایان یافت', 'ارتباط با ملک شماره $propertyId پایان یافت');
    notifyListeners();
  }

  List<OwnershipShare> ownersFor(int propertyId) =>
      List.unmodifiable(_ownership[propertyId] ?? const <OwnershipShare>[]);

  List<PropertyActivityRecord> historyFor(int propertyId) =>
      List.unmodifiable(_activity[propertyId] ?? const <PropertyActivityRecord>[]);

  List<OfferActivityRecord> offerHistoryFor(int offerId) =>
      List.unmodifiable(_offerActivity[offerId] ?? const <OfferActivityRecord>[]);

  void _recordOfferActivity(int offerId, String action, String detail) {
    final rows = _offerActivity.putIfAbsent(offerId, () => <OfferActivityRecord>[]);
    rows.insert(0, OfferActivityRecord(id: _nextActivityId++, offerId: offerId,
      action: action, detail: detail, occurredAt: DateTime.now().toUtc()));
  }

  List<PropertyMediaRecord> mediaFor(int propertyId) =>
      List.unmodifiable(_media[propertyId] ?? const <PropertyMediaRecord>[]);

  List<PropertyVideoRecord> videosFor(int propertyId) =>
      List.unmodifiable(_videos[propertyId] ?? const <PropertyVideoRecord>[]);

  void addPropertyVideos(int propertyId, Iterable<String> paths) {
    if (!properties.any((property) => property.id == propertyId)) {
      throw ArgumentError.value(propertyId, 'propertyId', 'Property does not exist');
    }
    final validPaths = paths.map((path) => path.trim()).where((path) => path.isNotEmpty).toList();
    if (validPaths.isEmpty) return;
    final rows = _videos.putIfAbsent(propertyId, () => []);
    for (final path in validPaths) {
      rows.add(PropertyVideoRecord(
        id: _nextVideoId++, propertyId: propertyId, path: path, addedAt: DateTime.now().toUtc(),
      ));
    }
    _recordActivity(propertyId, 'ویدئو به پرونده افزوده شد', '${validPaths.length} ویدئو انتخاب شد');
    notifyListeners();
  }

  void removePropertyVideo(int propertyId, int videoId) {
    final rows = _videos[propertyId];
    if (rows == null || !rows.any((video) => video.id == videoId)) return;
    rows.removeWhere((video) => video.id == videoId);
    _recordActivity(propertyId, 'ویدئو از پرونده حذف شد', 'یک ویدئو از رسانه‌های پرونده حذف شد');
    notifyListeners();
  }

  PropertyMediaRecord? coverFor(int propertyId) {
    final coverId = _coverMediaIds[propertyId];
    if (coverId == null) return null;
    for (final item in mediaFor(propertyId)) {
      if (item.id == coverId) return item;
    }
    return null;
  }

  void addPropertyMedia(int propertyId, Iterable<String> paths) {
    if (!properties.any((property) => property.id == propertyId)) {
      throw ArgumentError.value(propertyId, 'propertyId', 'Property does not exist');
    }
    final validPaths = paths.map((path) => path.trim()).where((path) => path.isNotEmpty).toList();
    if (validPaths.isEmpty) return;
    final rows = _media.putIfAbsent(propertyId, () => []);
    for (final path in validPaths) {
      rows.add(PropertyMediaRecord(
        id: _nextMediaId++, propertyId: propertyId, path: path, addedAt: DateTime.now().toUtc(),
      ));
    }
    _coverMediaIds.putIfAbsent(propertyId, () => rows.first.id);
    _recordActivity(propertyId, 'عکس به پرونده افزوده شد', '${validPaths.length} عکس انتخاب شد');
    notifyListeners();
  }

  void setCoverMedia(int propertyId, int mediaId) {
    final item = mediaFor(propertyId).where((media) => media.id == mediaId);
    if (item.isEmpty) throw ArgumentError.value(mediaId, 'mediaId', 'Photo does not belong to this property');
    if (_coverMediaIds[propertyId] == mediaId) return;
    _coverMediaIds[propertyId] = mediaId;
    _recordActivity(propertyId, 'عکس کاور تغییر کرد', 'عکس کاور پرونده تغییر کرد');
    notifyListeners();
  }

  void removePropertyMedia(int propertyId, int mediaId) {
    final rows = _media[propertyId];
    if (rows == null || !rows.any((media) => media.id == mediaId)) return;
    rows.removeWhere((media) => media.id == mediaId);
    if (_coverMediaIds[propertyId] == mediaId) {
      if (rows.isEmpty) {
        _coverMediaIds.remove(propertyId);
      } else {
        _coverMediaIds[propertyId] = rows.first.id;
      }
    }
    _recordActivity(propertyId, 'عکس از پرونده حذف شد', 'یک عکس از گالری نمونه حذف شد');
    notifyListeners();
  }

  void _recordActivity(int propertyId, String action, String detail) {
    final now = DateTime.now().toUtc();
    final propertyIndex = properties.indexWhere((item) => item.id == propertyId);
    if (propertyIndex >= 0) {
      properties[propertyIndex] = properties[propertyIndex].copyWith(updatedAt: now);
    }
    final rows = _activity.putIfAbsent(propertyId, () => []);
    rows.insert(0, PropertyActivityRecord(
      id: _nextActivityId++, propertyId: propertyId, action: action,
      detail: detail, occurredAt: now,
    ));
  }
  final List<PropertyRecord> properties = [
    const PropertyRecord(id: 1, title: 'دفتر اداری نوساز', type: 'اداری', neighborhood: 'ونک', size: '۱۸۵', status: 'فعال'),
    const PropertyRecord(id: 2, title: 'واحد اداری بازسازی‌شده', type: 'اداری', neighborhood: 'جردن', size: '۱۳۰', status: 'فعال'),
    const PropertyRecord(id: 3, title: 'مستقلات اداری', type: 'مستغلات', neighborhood: 'پارک‌وی', size: '۲۴۰', status: 'نیازمند بررسی'),
    const PropertyRecord(id: 4, title: 'واحد اداری لوکس', type: 'اداری', neighborhood: 'محمودیه', size: '۱۶۰', status: 'فعال'),
  ];
  final List<OfferRecord> offers = [
    const OfferRecord(id: 1, propertyId: 1, deal: 'فروش', price: '۱۲۵ میلیارد تومان', status: 'فعال'),
    const OfferRecord(id: 2, propertyId: 2, deal: 'اجاره', price: 'رهن ۵ میلیارد · اجاره ۱۲۰ میلیون', status: 'فعال'),
    const OfferRecord(id: 3, propertyId: 3, deal: 'فروش', price: 'قیمت توافقی', status: 'فعال'),
    const OfferRecord(id: 4, propertyId: 4, deal: 'اجاره', price: 'رهن ۸ میلیارد · اجاره ۸۰ میلیون', status: 'فعال'),
  ];
  final List<PersonRecord> people = [
    const PersonRecord(id: 1, name: 'مشتری نمونه اول', phone: '۰۹۱۲ ۰۰۰ ۰۰۰۱', roles: {'مشتری'}, areas: 'ونک و جردن'),
    const PersonRecord(id: 2, name: 'مالک نمونه دوم', phone: '۰۹۱۲ ۰۰۰ ۰۰۰۲', roles: {'مالک'}, areas: 'پارک‌وی'),
    const PersonRecord(id: 3, name: 'شخص نمونه سوم', phone: '۰۹۳۵ ۰۰۰ ۰۰۰۳', roles: {'مالک', 'مشتری'}, areas: 'محمودیه'),
  ];
  List<OfferRecord> offersFor(int propertyId) =>
      offers.where((offer) => offer.propertyId == propertyId).toList(growable: false);

  List<OfferRecord> archiveFollowUpsForDay(DateTime day) => offers.where((offer) {
    final due = offer.archiveFollowUpDate;
    return offer.status == 'بایگانی' && due != null &&
        due.year == day.year && due.month == day.month && due.day == day.day;
  }).toList(growable: false);

  OfferRecord? primaryOfferFor(int propertyId) {
    final matches = offersFor(propertyId);
    return matches.isEmpty ? null : matches.first;
  }

  void _validateOffer({required String deal, required String price, required String status}) {
    if (deal != 'فروش' && deal != 'اجاره') {
      throw ArgumentError.value(deal, 'deal', 'Offer type must be sale or rent');
    }
    if (price.trim().isEmpty) {
      throw ArgumentError.value(price, 'price', 'Offer price or terms are required');
    }
    final allowedStatuses = deal == 'فروش'
        ? ['فعال', 'متوقف', 'فروخته‌شده', 'ناموجود', 'بایگانی']
        : ['فعال', 'متوقف', 'اجاره‌رفته', 'ناموجود', 'بایگانی'];
    if (!allowedStatuses.contains(status)) {
      throw ArgumentError.value(status, 'status', 'Status is not valid for this offer type');
    }
  }

  void addOffer({required int propertyId, required String deal, required String price,
    String status = 'فعال'}) {
    if (!properties.any((property) => property.id == propertyId)) {
      throw ArgumentError.value(propertyId, 'propertyId', 'Property does not exist');
    }
    _validateOffer(deal: deal, price: price, status: status);
    final offer = OfferRecord(id: _nextOfferId++, propertyId: propertyId,
      deal: deal, price: price, status: status);
    offers.insert(0, offer);
    _recordOfferActivity(offer.id, 'پیشنهاد ثبت شد', '$deal · $price · وضعیت: $status');
    _recordActivity(propertyId, 'پیشنهاد معامله ثبت شد', '$deal · $price · وضعیت: $status');
    notifyListeners();
  }

  void updateOffer(OfferRecord value) {
    final index = offers.indexWhere((offer) => offer.id == value.id);
    if (index < 0) throw ArgumentError.value(value.id, 'id', 'Offer does not exist');
    if (!properties.any((property) => property.id == value.propertyId)) {
      throw ArgumentError.value(value.propertyId, 'propertyId', 'Property does not exist');
    }
    _validateOffer(deal: value.deal, price: value.price, status: value.status);
    final previous = offers[index];
    if (previous == value) return;
    if (previous.status == 'بایگانی' && value.status != 'بایگانی') {
      value = value.copyWith(clearArchiveMetadata: true);
    }
    _offerUndoStates.putIfAbsent(value.id, () => <OfferRecord>[]).add(previous);
    offers[index] = value;
    _recordOfferActivity(value.id, 'پیشنهاد ویرایش شد',
      'قبل: ${previous.deal} · ${previous.price} · ${previous.status} | بعد: ${value.deal} · ${value.price} · ${value.status}');
    _recordActivity(value.propertyId, 'پیشنهاد معامله ویرایش شد',
      '${previous.deal} ← ${value.deal} · ${value.price} · وضعیت: ${value.status}');
    notifyListeners();
  }

  bool canUndoOffer(int offerId) => (_offerUndoStates[offerId]?.isNotEmpty ?? false);

  void archiveOffer(int offerId, {DateTime? followUpDate}) {
    final index = offers.indexWhere((offer) => offer.id == offerId);
    if (index < 0) throw ArgumentError.value(offerId, 'offerId', 'Offer does not exist');
    final previous = offers[index];
    if (previous.status == 'بایگانی') throw StateError('پیشنهاد از قبل بایگانی شده است.');
    DateTime? normalizedDate;
    if (followUpDate != null) {
      normalizedDate = DateTime(followUpDate.year, followUpDate.month, followUpDate.day);
      final today = tehranBusinessDateTime();
      if (normalizedDate.isBefore(DateTime(today.year, today.month, today.day))) {
        throw ArgumentError.value(followUpDate, 'followUpDate', 'Follow-up date cannot be in the past');
      }
    }
    updateOffer(previous.copyWith(status: 'بایگانی',
      statusBeforeArchive: previous.status, archivedAt: DateTime.now().toUtc(),
      archiveFollowUpDate: normalizedDate));
    _recordOfferActivity(offerId, 'پیشنهاد به بایگانی منتقل شد',
      normalizedDate == null ? 'بدون تاریخ پیگیری' : 'تاریخ پیگیری: ${_formatOfferArchiveDate(normalizedDate)}');
    notifyListeners();
  }

  void setOfferArchiveFollowUpDate(int offerId, DateTime date) {
    final index = offers.indexWhere((offer) => offer.id == offerId);
    if (index < 0) throw ArgumentError.value(offerId, 'offerId', 'Offer does not exist');
    final previous = offers[index];
    if (previous.status != 'بایگانی') throw StateError('تاریخ پیگیری فقط برای پیشنهاد بایگانی‌شده قابل ثبت است.');
    final normalized = DateTime(date.year, date.month, date.day);
    final today = tehranBusinessDateTime();
    if (normalized.isBefore(DateTime(today.year, today.month, today.day))) {
      throw ArgumentError.value(date, 'date', 'Follow-up date cannot be in the past');
    }
    if (previous.archiveFollowUpDate == normalized) return;
    updateOffer(previous.copyWith(archiveFollowUpDate: normalized));
    _recordOfferActivity(offerId, 'تاریخ پیگیری بایگانی ثبت شد',
      _formatOfferArchiveDate(normalized));
    notifyListeners();
  }

  void cancelOfferArchiveFollowUpDate(int offerId) {
    final index = offers.indexWhere((offer) => offer.id == offerId);
    if (index < 0) throw ArgumentError.value(offerId, 'offerId', 'Offer does not exist');
    final previous = offers[index];
    if (previous.status != 'بایگانی') throw StateError('پیشنهاد بایگانی نشده است.');
    if (previous.archiveFollowUpDate == null) return;
    updateOffer(previous.copyWith(clearArchiveFollowUpDate: true));
    _recordOfferActivity(offerId, 'تاریخ پیگیری بایگانی لغو شد',
      'پیشنهاد همچنان در بایگانی باقی ماند.');
    notifyListeners();
  }

  void reactivateOffer(int offerId) {
    final index = offers.indexWhere((offer) => offer.id == offerId);
    if (index < 0) throw ArgumentError.value(offerId, 'offerId', 'Offer does not exist');
    final previous = offers[index];
    if (previous.status != 'بایگانی') throw StateError('فقط پیشنهاد بایگانی‌شده قابل بازگردانی است.');
    final restoredStatus = previous.statusBeforeArchive ?? 'فعال';
    updateOffer(previous.copyWith(status: restoredStatus, clearArchiveMetadata: true));
    _recordOfferActivity(offerId, 'پیشنهاد از بایگانی بازگردانی شد',
      'وضعیت قبلی بازیابی شد: $restoredStatus · یادآوری معوق لغو شد.');
    notifyListeners();
  }

  bool undoLastOfferChange(int offerId) {
    final index = offers.indexWhere((offer) => offer.id == offerId);
    if (index < 0) throw ArgumentError.value(offerId, 'offerId', 'Offer does not exist');
    final stack = _offerUndoStates[offerId];
    if (stack == null || stack.isEmpty) return false;
    final current = offers[index];
    final previous = stack.removeLast();
    offers[index] = previous;
    _recordOfferActivity(offerId, 'آخرین تغییر پیشنهاد برگردانده شد',
      'وضعیت: ${current.status} ← ${previous.status} · تاریخچه قبلی حفظ شد.');
    notifyListeners();
    return true;
  }

  void addProperty(PropertyRecord value, {required String deal, required String price}) {
    _validateOffer(deal: deal, price: price, status: 'فعال');
    final id = _nextPropertyId++;
    final now = DateTime.now().toUtc();
    properties.insert(0, PropertyRecord(id: id, title: value.title, type: value.type,
      neighborhood: value.neighborhood, size: value.size, status: value.status,
      notes: value.notes, details: value.details, address: value.address, mapLink: value.mapLink,
      documentType: value.documentType, ownerPersonId: value.ownerPersonId,
      createdAt: now, updatedAt: now));
    final offer = OfferRecord(id: _nextOfferId++, propertyId: id,
      deal: deal, price: price, status: 'فعال');
    offers.insert(0, offer);
    _recordOfferActivity(offer.id, 'پیشنهاد ثبت شد', '$deal · $price · وضعیت: فعال');
    _recordActivity(id, 'پرونده ملک ایجاد شد', '${value.title} · $deal');
    notifyListeners();
  }

  void updateProperty(PropertyRecord value) {
    final i = properties.indexWhere((e) => e.id == value.id);
    if (i < 0) throw ArgumentError.value(value.id, 'id', 'Property does not exist');
    final previous = properties[i];
    final now = DateTime.now().toUtc();
    properties[i] = value.copyWith(createdAt: previous.createdAt ?? now, updatedAt: now);
    if (previous.title != value.title || previous.type != value.type ||
        previous.neighborhood != value.neighborhood || previous.size != value.size ||
        previous.status != value.status || previous.notes != value.notes ||
        previous.address != value.address || previous.mapLink != value.mapLink ||
        previous.documentType != value.documentType || previous.ownerPersonId != value.ownerPersonId ||
        previous.details != value.details) {
      _recordActivity(value.id, 'مشخصات ملک ویرایش شد',
        '${previous.title} · ${previous.neighborhood} ← ${value.title} · ${value.neighborhood}');
    }
    notifyListeners();
  }

  void restorePausedProperty(int propertyId, String destination) {
    const destinations = {'فعال', 'ناموجود', 'بایگانی'};
    if (!destinations.contains(destination)) {
      throw ArgumentError.value(destination, 'destination', 'Invalid restore destination');
    }
    final index = properties.indexWhere((property) => property.id == propertyId);
    if (index < 0) throw ArgumentError.value(propertyId, 'propertyId', 'Property does not exist');
    final previous = properties[index];
    if (previous.status != 'متوقف') {
      throw StateError('Only paused properties can use the paused restore flow');
    }
    properties[index] = previous.copyWith(status: destination);
    _recordActivity(propertyId, 'پرونده متوقف بازگردانی شد', 'وضعیت: متوقف ← $destination');
    notifyListeners();
  }

  void setOwnerShares(int propertyId, List<OwnershipShare> shares) {
    if (!properties.any((property) => property.id == propertyId)) {
      throw ArgumentError.value(propertyId, 'propertyId', 'Property does not exist');
    }
    final personIds = shares.map((share) => share.personId).toList();
    if (personIds.toSet().length != personIds.length) {
      throw ArgumentError('An owner can only be listed once per property');
    }
    var total = 0;
    for (final share in shares) {
      if (share.percent < 1 || share.percent > 100) {
        throw ArgumentError.value(share.percent, 'percent', 'Ownership share must be 1..100');
      }
      final person = people.where((item) => item.id == share.personId);
      if (person.isEmpty || !person.first.roles.contains('مالک')) {
        throw ArgumentError.value(share.personId, 'personId', 'A registered owner is required');
      }
      total += share.percent;
    }
    if (total > 100) throw ArgumentError.value(total, 'total', 'Ownership shares cannot exceed 100%');
    final old = ownersFor(propertyId);
    final unchanged = old.length == shares.length && old.every((item) =>
      shares.any((next) => next.personId == item.personId && next.percent == item.percent));
    if (unchanged) return;
    _ownership[propertyId] = List.unmodifiable(shares);
    final names = shares.map((share) {
      final person = people.firstWhere((item) => item.id == share.personId);
      return '${person.name}: ${share.percent}٪';
    }).join('، ');
    final completeness = total == 100 ? 'سهم مالکیت کامل است' : 'سهم مالکیت ناقص است؛ $total٪ ثبت شده';
    _recordActivity(propertyId, 'ترکیب مالکیت تغییر کرد',
      '${names.isEmpty ? 'هیچ مالکی ثبت نشده' : names} · $completeness');
    notifyListeners();
  }

  void setVerificationStatus(int propertyId, String status) {
    if (!propertyVerificationStatuses.contains(status)) {
      throw ArgumentError.value(status, 'status', 'Unknown property verification status');
    }
    final index = properties.indexWhere((property) => property.id == propertyId);
    if (index < 0) throw ArgumentError.value(propertyId, 'propertyId', 'Property does not exist');
    final previous = properties[index];
    if (previous.verificationStatus == status) return;
    properties[index] = previous.copyWith(verificationStatus: status);
    _recordActivity(propertyId, 'وضعیت اعتبار اطلاعات تغییر کرد',
      '${previous.verificationStatus} ← $status');
    notifyListeners();
  }

  void reviewProperty(int propertyId) {
    final index = properties.indexWhere((property) => property.id == propertyId);
    if (index < 0) throw ArgumentError.value(propertyId, 'propertyId', 'Property does not exist');
    properties[index] = properties[index].copyWith(lastReviewedAt: DateTime.now().toUtc());
    _recordActivity(propertyId, 'اطلاعات ملک بازبینی شد',
      'وضعیت فعلی: ${properties[index].verificationStatus}');
    notifyListeners();
  }

  void markPropertyVisited(int propertyId) {
    final index = properties.indexWhere((property) => property.id == propertyId);
    if (index < 0) throw ArgumentError.value(propertyId, 'propertyId', 'Property does not exist');
    properties[index] = properties[index].copyWith(lastVisitedAt: DateTime.now().toUtc());
    _recordActivity(propertyId, 'بازدید ملک ثبت شد', 'بازدید حضوری ثبت شد');
    notifyListeners();
  }

  int addPerson(PersonRecord value) {
    _validatePerson(value);
    final id = _nextPersonId++;
    people.insert(0, PersonRecord(
      id: id,
      name: value.name.trim(),
      phone: value.phone.trim(),
      roles: Set.unmodifiable(value.roles),
      areas: value.areas.trim(),
      notes: value.notes.trim(),
      relationshipLabel: value.relationshipLabel.trim(),
      telegramHandle: value.telegramHandle.trim(),
      instagramHandle: value.instagramHandle.trim(),
      photoPath: value.photoPath,
    ));
    _recordPersonActivity(id, 'پرونده شخص ثبت شد', 'هویت جدید در فهرست اشخاص ثبت شد');
    notifyListeners();
    return id;
  }
  void _validatePerson(PersonRecord value) {
    if (value.name.trim().isEmpty) throw ArgumentError('نام شخص الزامی است.');
    if (value.roles.isEmpty || !value.roles.every((role) => ['مالک','مشتری','نگهبان/سرایدار','سایر اشخاص'].contains(role))) {
      throw ArgumentError('حداقل یک نقش معتبر برای شخص انتخاب کنید.');
    }
    if (value.phone.trim().isNotEmpty && !ContactActions.canUsePhone(value.phone)) {
      throw ArgumentError('قالب شماره تماس معتبر نیست.');
    }
  }
  void updatePerson(PersonRecord value) {
    _validatePerson(value);
    final i = people.indexWhere((e) => e.id == value.id);
    if (i < 0) throw ArgumentError.value(value.id, 'id', 'Person does not exist');
    final old = people[i];
    final hasOwnership = properties.any((property) => ownersFor(property.id).any((share) => share.personId == value.id));
    if (hasOwnership && !value.roles.contains('مالک')) {
      throw StateError('ابتدا باید رابطه مالکیت واقعی تعیین تکلیف شود؛ نقش مالک قابل حذف نیست.');
    }
    if (guardAssignmentsFor(value.id).any((a) => a.isCurrent) && !value.roles.contains('نگهبان/سرایدار')) {
      throw StateError('ابتدا ارتباط‌های فعلی با ملک را تعیین تکلیف کنید؛ نقش نگهبان/سرایدار قابل حذف نیست.');
    }
    if (old.phone.trim() != value.phone.trim() && old.phone.trim().isNotEmpty) {
      _phoneHistory.putIfAbsent(value.id, () => <PersonPhoneHistoryRecord>[]).insert(0,
        PersonPhoneHistoryRecord(number: old.phone.trim(), changedAt: DateTime.now().toUtc()));
    }
    final changes = <String>[];
    if (old.name != value.name) changes.add('نام');
    if (old.phone != value.phone) changes.add('شماره اصلی');
    if (old.photoPath != value.photoPath) changes.add('عکس پروفایل');
    if (old.areas != value.areas) changes.add('محدوده');
    if (old.roles.length != value.roles.length || !old.roles.containsAll(value.roles)) changes.add('نقش‌ها');
    if (old.notes != value.notes) changes.add('یادداشت');
    if (old.relationshipLabel != value.relationshipLabel) changes.add('نوع ارتباط');
    if (old.telegramHandle != value.telegramHandle) changes.add('حساب Telegram');
    if (old.instagramHandle != value.instagramHandle) changes.add('حساب Instagram');
    people[i] = PersonRecord(
      id: value.id,
      name: value.name.trim(),
      phone: value.phone.trim(),
      roles: Set.unmodifiable(value.roles),
      areas: value.areas.trim(),
      notes: value.notes.trim(),
      relationshipLabel: value.relationshipLabel.trim(),
      telegramHandle: value.telegramHandle.trim(),
      instagramHandle: value.instagramHandle.trim(),
      photoPath: value.photoPath,
    );
    if (changes.isNotEmpty) _recordPersonActivity(value.id, 'اطلاعات شخص ویرایش شد', changes.join('، '));
    notifyListeners();
  }
}


class PropertiesScreen extends StatefulWidget {
  const PropertiesScreen({super.key});
  @override State<PropertiesScreen> createState() => _PropertiesScreenState();
}

class _PropertiesScreenState extends State<PropertiesScreen> {
  String query = '', dealFilter = 'همه معاملات', typeFilter = 'همه', statusFilter = 'همه وضعیت‌ها', sortBy = 'جدیدترین';
  final TextEditingController searchController = TextEditingController();
  bool cardView = true, searchWithinFilters = false, archiveView = false;

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  static const icons = <String, IconData>{
    'اداری': Icons.business_center_outlined, 'مسکونی': Icons.home_outlined,
    'تجاری': Icons.storefront_outlined, 'مستغلات': Icons.apartment_rounded,
    'ویلایی': Icons.villa_outlined, 'زمین': Icons.landscape_outlined,
    'کلنگی': Icons.construction_outlined,
  };

  String digits(String v) => v.replaceAll('۰','0').replaceAll('۱','1').replaceAll('۲','2')
    .replaceAll('۳','3').replaceAll('۴','4').replaceAll('۵','5').replaceAll('۶','6')
    .replaceAll('۷','7').replaceAll('۸','8').replaceAll('۹','9');

  double number(String v) {
    final m = RegExp(r'\d+(?:\.\d+)?').firstMatch(digits(v).replaceAll(',', '').replaceAll('٬', ''));
    return m == null ? double.infinity : double.tryParse(m.group(0)!) ?? double.infinity;
  }

  bool matches(PropertyRecord p) {
    final records = DemoRecords.instance;
    final offerText = records.offersFor(p.id)
        .map((offer) => '${offer.deal} ${offer.price} ${offer.status}').join(' ');
    final ownerText = records.ownersFor(p.id).map((share) =>
      records.people.where((person) => person.id == share.personId)
        .map((person) => '${person.name} ${person.phone}').join(' ')).join(' ');
    final d = p.details;
    return [
      p.title, p.neighborhood, p.type, p.size, p.status, p.notes, p.address, p.mapLink, p.documentType, offerText, ownerText,
      p.verificationStatus, d.buildingAge, d.floor, d.unitCount, d.bedrooms,
      d.parking, d.elevator, d.storage, d.ceilingHeight, d.usableCeilingHeight,
      d.landArea, d.buildingArea, d.frontage, d.doorwayWidth, d.landLength,
      d.landWidth, d.floorCount, d.yardArea, d.usage, d.goodwill, d.rentalIncome,
    ].join(' ').toLowerCase().contains(query.trim().toLowerCase());
  }

  List<OfferRecord> _offersInCurrentDealFilter(PropertyRecord property) {
    final linked = DemoRecords.instance.offersFor(property.id);
    return dealFilter == 'همه معاملات'
        ? linked
        : linked.where((offer) => offer.deal == dealFilter).toList(growable: false);
  }

  bool _belongsInCurrentArchiveView(PropertyRecord property) {
    const archivedStatuses = {'فروخته‌شده', 'اجاره‌رفته', 'متوقف', 'بایگانی'};
    final linked = DemoRecords.instance.offersFor(property.id);
    final relevant = _offersInCurrentDealFilter(property);
    if (relevant.isEmpty) {
      return linked.isEmpty && archivedStatuses.contains(property.status) == archiveView;
    }
    // The archive view groups inactive and completed offers without merging
    // their distinct business statuses. Placement is still offer-level.
    return archiveView
        ? relevant.any((offer) => archivedStatuses.contains(offer.status))
        : relevant.any((offer) => !archivedStatuses.contains(offer.status));
  }

  bool _matchesStatusFilter(PropertyRecord property) {
    if (statusFilter == 'همه وضعیت‌ها') return true;
    final relevant = _offersInCurrentDealFilter(property);
    return relevant.isEmpty
        ? property.status == statusFilter
        : relevant.any((offer) => offer.status == statusFilter);
  }

  String priceFor(PropertyRecord property) {
    const archivedStatuses = {'فروخته‌شده', 'اجاره‌رفته', 'متوقف', 'بایگانی'};
    final selected = _offersInCurrentDealFilter(property)
        .where((offer) => archiveView
            ? archivedStatuses.contains(offer.status)
            : !archivedStatuses.contains(offer.status))
        .toList(growable: false);
    return selected.isEmpty ? '' : selected.first.price;
  }

  List<PropertyRecord> results(List<PropertyRecord> all) {
    final global = query.trim().isNotEmpty && !searchWithinFilters;
    final found = all.where((p) {
      if (!_belongsInCurrentArchiveView(p)) return false;
      return global ? matches(p) :
        (dealFilter == 'همه معاملات' || DemoRecords.instance.offersFor(p.id).any((offer) => offer.deal == dealFilter)) &&
        (typeFilter == 'همه' || p.type == typeFilter) &&
        _matchesStatusFilter(p) &&
        (query.trim().isEmpty || matches(p));
    }).toList();
    if (sortBy == 'قیمت') {
      found.sort((a,b) => number(priceFor(a)).compareTo(number(priceFor(b))));
    } else if (sortBy == 'متراژ') {
      found.sort((a,b) => number(a.size).compareTo(number(b.size)));
    } else if (sortBy == 'آخرین به‌روزرسانی') {
      found.sort((a,b) => (b.updatedAt ?? b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(b.id))
          .compareTo(a.updatedAt ?? a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(a.id)));
    } else {
      found.sort((a,b) => (b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(b.id))
          .compareTo(a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(a.id)));
    }
    return found;
  }

  void advanced() {
    var draftStatus = statusFilter;
    var draftSearchWithinFilters = searchWithinFilters;
    final statusOptions = archiveView
        ? const ['همه وضعیت‌ها', 'متوقف', 'فروخته‌شده', 'اجاره‌رفته', 'بایگانی']
        : const ['همه وضعیت‌ها', 'فعال', 'ناموجود'];

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheet) => StatefulBuilder(
        builder: (context, update) => SafeArea(
          child: Padding(
            padding:  EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: HosseiniGlass(
              padding:  EdgeInsets.fromLTRB(16, 16, 16, 12),
              borderRadius: BorderRadius.circular(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                   Text('فیلترهای پیشرفته',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                   SizedBox(height: 5),
                  Text(archiveView ? 'فیلتر وضعیت در بایگانی' : 'فیلتر وضعیت فایل‌های فعال',
                    style:  TextStyle(fontSize: 11, color: HColors.muted)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 7,
                    runSpacing: 6,
                    children: statusOptions.map((value) => ChoiceChip(
                      key: Key('files-status-option-$value'),
                      label: Text(value),
                      selected: draftStatus == value,
                      onSelected: (_) => update(() => draftStatus = value),
                    )).toList(),
                  ),
                  const SizedBox(height: 8),
                  Material(
                    color: Colors.transparent,
                    child: SwitchListTile(
                      key: const Key('files-search-within-filters'),
                      contentPadding: EdgeInsets.zero,
                      title: const Text('جست‌وجو فقط در محدوده فیلترهای انتخاب‌شده',
                        style: TextStyle(fontSize: 12)),
                      value: draftSearchWithinFilters,
                      onChanged: (value) => update(() => draftSearchWithinFilters = value),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    runSpacing: 4,
                    spacing: 6,
                    children: [
                      TextButton(
                        key: const Key('files-filter-cancel'),
                        onPressed: () => Navigator.pop(sheet),
                        child: const Text('انصراف'),
                      ),
                      TextButton(
                        key: const Key('files-filter-reset-draft'),
                        onPressed: () => update(() {
                          draftStatus = 'همه وضعیت‌ها';
                          draftSearchWithinFilters = false;
                        }),
                        child: const Text('بازنشانی'),
                      ),
                      FilledButton(
                        key: const Key('files-filter-apply'),
                        onPressed: () {
                          setState(() {
                            statusFilter = draftStatus;
                            searchWithinFilters = draftSearchWithinFilters;
                          });
                          Navigator.pop(sheet);
                        },
                        child: const Text('اعمال فیلترها'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void clearFilters() {
    setState(() {
      query = '';
      searchController.clear();
      dealFilter = 'همه معاملات';
      typeFilter = 'همه';
      statusFilter = 'همه وضعیت‌ها';
      sortBy = 'جدیدترین';
      searchWithinFilters = false;
    });
  }

  void openSortSheet() {
    const options = <String>[
      'جدیدترین', 'آخرین به‌روزرسانی', 'قیمت', 'متراژ',
    ];
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: false,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding:  EdgeInsets.fromLTRB(12, 8, 12, 12),
          child: HosseiniGlass(
            padding:  EdgeInsets.fromLTRB(16, 16, 16, 10),
            borderRadius: BorderRadius.circular(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                 Text('مرتب‌سازی پرونده‌ها',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                 SizedBox(height: 8),
                for (final option in options)
                  Material(
                    color: Colors.transparent,
                    child: ListTile(
                      key: Key('files-sort-option-$option'),
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(option == 'آخرین به‌روزرسانی'
                        ? 'آخرین ویرایش' : option),
                      trailing: Icon(
                        sortBy == option
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_off_rounded,
                        color: sortBy == option ? HColors.primary : HColors.muted,
                        size: 20,
                      ),
                      onTap: () {
                        setState(() => sortBy = option);
                        Navigator.pop(sheet);
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override Widget build(BuildContext context) => AnimatedBuilder(
    animation: DemoRecords.instance,
    builder: (context, _) {
      final all = DemoRecords.instance.properties;
      final rows = results(all);
      final globalSearch = query.trim().isNotEmpty && !searchWithinFilters;
      // Category counts use the same offer-level archive scope as the result list,
      // but intentionally omit the selected category so every tile stays useful.
      final categoryBase = all.where((p) {
        if (!_belongsInCurrentArchiveView(p)) return false;
        if (globalSearch) return matches(p);
        return (dealFilter == 'همه معاملات' ||
                DemoRecords.instance.offersFor(p.id).any((offer) => offer.deal == dealFilter)) &&
            _matchesStatusFilter(p) &&
            (query.trim().isEmpty || matches(p));
      }).toList(growable: false);
      final counts = <String, int>{
        'همه': categoryBase.length,
        for (final type in propertyTypes)
          type: categoryBase.where((property) => property.type == type).length,
      };
      final active = dealFilter != 'همه معاملات' || typeFilter != 'همه' ||
          statusFilter != 'همه وضعیت‌ها' || sortBy != 'جدیدترین' || searchWithinFilters;
      final categories = ['همه', ...propertyTypes];
      return ListView(
        key:  Key('files-screen'),
        padding:  EdgeInsets.fromLTRB(18, 4, 18, 112),
        children: [
           _PropertyDraftList(),
          HosseiniGlass(
            padding:  EdgeInsets.symmetric(horizontal: 10),
            child: SizedBox(
              height: 44,
              child: TextField(
                key:  Key('files-search'),
                controller: searchController,
                onChanged: (v) => setState(() => query = v),
                style:  TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
                decoration: InputDecoration(
                  isDense: true,
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  hintText: 'جست‌وجوی عنوان، محله یا مشخصات',
                  hintStyle:  TextStyle(fontSize: 11, color: HColors.placeholder),
                  prefixIcon: const Icon(Icons.search_rounded, size: 19),
                  prefixIconConstraints: const BoxConstraints(minWidth: 34, minHeight: 44),
                  suffixIcon: query.isEmpty ? null : IconButton(
                    tooltip: 'پاک‌کردن جست‌وجو',
                    onPressed: () => setState(() {
                      query = '';
                      searchController.clear();
                    }),
                    icon:  Icon(Icons.close_rounded, size: 18),
                    constraints:  BoxConstraints(minWidth: 36, minHeight: 36),
                    padding: EdgeInsets.zero,
                  ),
                ),
              ),
            ),
          ),
           SizedBox(height: 12),
          Row(children: [
             Text('نوع معامله', style: TextStyle(
              fontSize: 12, fontWeight: FontWeight.w500, color: HColors.ink,
            )),
             Spacer(),
            IconButton(
              key:  Key('files-advanced-filters'),
              tooltip: 'فیلترهای پیشرفته',
              visualDensity: VisualDensity.compact,
              onPressed: advanced,
              icon:  Icon(Icons.tune_rounded, size: 19),
            ),
          ]),
          SizedBox(
            height: 36,
            child: SegmentedButton<String>(
              key:  Key('files-deal-filter'),
              showSelectedIcon: false,
              segments:  [
                ButtonSegment(value: 'همه معاملات', label: Text('همه معاملات')),
                ButtonSegment(value: 'فروش', label: Text('فروش')),
                ButtonSegment(value: 'اجاره', label: Text('اجاره')),
              ],
              selected: {dealFilter},
              onSelectionChanged: (value) => setState(() => dealFilter = value.first),
              style: ButtonStyle(
                minimumSize:  WidgetStatePropertyAll(Size(0, 36)),
                padding:  WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 8)),
                visualDensity: VisualDensity.compact,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                textStyle:  WidgetStatePropertyAll(TextStyle(
                  fontSize: 11, fontWeight: FontWeight.w500,
                )),
                side:  WidgetStatePropertyAll(BorderSide(color: HColors.outline)),
                shape: WidgetStatePropertyAll(RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                )),
              ),
            ),
          ),
           SizedBox(height: 14),
          Row(children: [
             Expanded(child: Text('دسته‌بندی فایل‌ها', style: TextStyle(
              fontSize: 14, fontWeight: FontWeight.w500, color: HColors.ink,
            ))),
            Text('${rows.length} فایل', style:  TextStyle(
              fontSize: 11, color: HColors.muted, fontWeight: FontWeight.w400,
            )),
          ]),
          const SizedBox(height: 8),
          GridView.builder(
            key: const Key('files-category-grid'),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: categories.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              mainAxisExtent: 62,
            ),
            itemBuilder: (context, i) {
              final type = categories[i];
              final selected = typeFilter == type;
              return Material(
                color: selected ? HColors.primary.withValues(alpha: .10) : HColors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: selected ? HColors.primary.withValues(alpha: .45) : HColors.outline,
                    width: selected ? 1.1 : .8,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  key: Key('files-category-$type'),
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => setState(() => typeFilter = selected || type == 'همه' ? 'همه' : type),
                  child: Semantics(
                    button: true,
                    selected: selected,
                    label: '$type، ${counts[type]} فایل',
                    child: Padding(
                      padding:  EdgeInsets.symmetric(horizontal: 3, vertical: 3),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (type == 'همه')
                            Icon(Icons.grid_view_rounded,
                              color: selected ? HColors.primary : HColors.icon, size: 16)
                          else
                            Icon(icons[type],
                              color: selected ? HColors.primary : HColors.icon, size: 16),
                           SizedBox(height: 1),
                          Text(type, maxLines: 1, overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: selected ? HColors.primary : HColors.ink,
                              fontSize: 10,
                              fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
                            )),
                          Text('${counts[type]} فایل', maxLines: 1,
                            style:  TextStyle(fontSize: 8, color: HColors.muted)),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          SegmentedButton<bool>(
            key: const Key('files-archive-toggle'),
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: false, label: Text('فایل‌های فعال')),
              ButtonSegment(value: true, label: Text('بایگانی پیشنهادها')),
            ],
            selected: {archiveView},
            onSelectionChanged: (value) => setState(() {
              archiveView = value.first;
              statusFilter = 'همه وضعیت‌ها';
            }),
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: Text(typeFilter == 'همه'
                ? (archiveView ? 'بایگانی فایل‌ها' : 'نتایج فایل‌های فعال')
                : (archiveView ? 'بایگانی $typeFilter' : 'فایل‌های فعال $typeFilter'),
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500))),
            IconButton(
              key: const Key('files-sort'),
              tooltip: 'مرتب‌سازی',
              visualDensity: VisualDensity.compact,
              onPressed: openSortSheet,
              icon: const Icon(Icons.sort_rounded, size: 20),
            ),
            SegmentedButton<bool>(
              key: const Key('files-view-mode'),
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: true, icon: Icon(Icons.grid_view_rounded, size: 17)),
                ButtonSegment(value: false, icon: Icon(Icons.view_list_rounded, size: 19)),
              ],
              selected: {cardView},
              onSelectionChanged: (v) => setState(() => cardView = v.first),
            ),
          ]),
          if (active || query.isNotEmpty || archiveView) Wrap(
            spacing: 5,
            runSpacing: 5,
            children: [
              if (archiveView) InputChip(
                key: const Key('files-filter-archive'),
                label: const Text('بایگانی پیشنهادها و پرونده‌های قدیمی'),
                deleteIcon: const Icon(
                  Icons.close_rounded,
                  size: 18,
                  key: Key('files-filter-archive-delete'),
                ),
                onDeleted: () => setState(() {
                  archiveView = false;
                  statusFilter = 'همه وضعیت‌ها';
                }),
              ),
              if (dealFilter != 'همه معاملات') InputChip(
                key: const Key('files-filter-deal'),
                label: Text(dealFilter),
                onDeleted: () => setState(() => dealFilter = 'همه معاملات'),
              ),
              if (typeFilter != 'همه') InputChip(
                key: const Key('files-filter-type'),
                label: Text(typeFilter),
                onDeleted: () => setState(() => typeFilter = 'همه'),
              ),
              if (statusFilter != 'همه وضعیت‌ها') InputChip(
                key: const Key('files-filter-status'),
                label: Text(statusFilter),
                onDeleted: () => setState(() => statusFilter = 'همه وضعیت‌ها'),
              ),
              if (query.isNotEmpty && searchWithinFilters) InputChip(
                key: const Key('files-filter-search-scope'),
                label: const Text('جست‌وجو در فیلترها'),
                onDeleted: () => setState(() => searchWithinFilters = false),
              ),
              if (query.isNotEmpty) InputChip(
                key: const Key('files-filter-query'),
                label: Text('جست‌وجو: $query'),
                deleteIcon: const Icon(Icons.close_rounded, key: Key('files-filter-query-delete')),
                onDeleted: () => setState(() {
                  query = '';
                  searchController.clear();
                }),
              ),
              if (sortBy != 'جدیدترین') InputChip(
                label: Text('مرتب‌سازی: ${sortBy == 'آخرین به‌روزرسانی' ? 'آخرین ویرایش' : sortBy}'),
                onDeleted: () => setState(() => sortBy = 'جدیدترین'),
              ),
              if (active || query.isNotEmpty)
                ActionChip(
                  key:  Key('files-clear-filters'),
                  avatar:  Icon(Icons.filter_alt_off_rounded, size: 16),
                  label:  Text('پاک‌کردن فیلترها'),
                  onPressed: clearFilters,
                ),
            ],
          ),
           SizedBox(height: 8),
          Text('${rows.length} پرونده', style:  TextStyle(
            color: HColors.muted, fontSize: 11,
          )),
           SizedBox(height: 7),
          if (rows.isEmpty)  Padding(
            padding: EdgeInsets.symmetric(vertical: 28),
            child: Column(children: [
              Icon(Icons.search_off_rounded, size: 34, color: HColors.muted),
              SizedBox(height: 8),
              Text('فایلی با این مشخصات پیدا نشد.'),
              Text('فیلترها را تغییر بده یا عبارت جست‌وجو را پاک کن.',
                style: TextStyle(color: HColors.muted, fontSize: 11)),
            ]),
          ) else if (cardView)
            GridView.builder(
              key: const Key('files-property-grid'),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                mainAxisExtent: 240,
              ),
              itemCount: rows.length,
              itemBuilder: (context, index) => _PropertyFileTile(
                property: rows[index],
                cardView: true,
                selectedDeal: dealFilter,
                propertyIds: rows.map((item) => item.id).toList(growable: false),
              ),
            )
          else for (final p in rows) _PropertyFileTile(
            property: p,
            cardView: false,
            selectedDeal: dealFilter,
            propertyIds: rows.map((item) => item.id).toList(growable: false),
          ),
           SizedBox(height: 12),
           Text(
            'این فهرست هنوز از داده‌های نمونه و موقت استفاده می‌کند. پیشنهادهای فروش و اجاره در مدل مستقل معامله در مراحل بعدی تکمیل می‌شوند.',
            textAlign: TextAlign.center,
            style: TextStyle(color: HColors.muted, fontSize: 10, height: 1.7),
          ),
        ],
      );
    },
  );
}

class _PropertyDraftList extends StatelessWidget {
  const _PropertyDraftList();
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: DemoRecords.instance,
    builder: (context, _) {
      final drafts = DemoRecords.instance.propertyDrafts;
      if (drafts.isEmpty) return const SizedBox.shrink();
      return Card(
        margin:  EdgeInsets.only(bottom: 12),
        child: ExpansionTile(
          key:  Key('property-drafts-section'),
          title:  Text('پیش‌نویس‌های ناتمام', style: TextStyle(fontWeight: FontWeight.w800)),
          subtitle: Text('${drafts.length} پیش‌نویس در حافظه موقت'),
          children: [
            for (final draft in drafts)
              ListTile(
                key: Key('property-draft-${draft.id}'),
                dense: true,
                leading:  Icon(Icons.edit_note_rounded, color: HColors.teal),
                title: Text(draft.values['title']?.trim().isNotEmpty == true
                  ? draft.values['title']! : 'پرونده بدون عنوان'),
                subtitle: Text('${draft.values['type']?.isNotEmpty == true ? draft.values['type'] : 'نوع ثبت نشده'} · ${draft.values['neighborhood']?.isNotEmpty == true ? draft.values['neighborhood'] : 'محله ثبت نشده'}'),
                trailing: IconButton(
                  tooltip: 'حذف پیش‌نویس',
                  onPressed: () => DemoRecords.instance.removePropertyDraft(draft.id),
                  icon: const Icon(Icons.delete_outline_rounded),
                ),
                onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => PropertyFormScreen(draft: draft, saveDraftOnClose: true),
                )),
              ),
          ],
        ),
      );
    },
  );
}

Future<void> _restorePausedProperty(BuildContext context, PropertyRecord property) async {
  final destination = await showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      key: const Key('paused-restore-dialog'),
      title: const Text('بازگردانی فایل متوقف‌شده'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('مشخص کنید فایل با چه وضعیتی بازگردد:'),
          const SizedBox(height: 12),
          FilledButton.tonal(
            key: const Key('paused-restore-option-فعال'),
            onPressed: () => Navigator.of(dialogContext).pop('فعال'),
            child: const Text('فعال'),
          ),
          const SizedBox(height: 6),
          OutlinedButton(
            key: const Key('paused-restore-option-ناموجود'),
            onPressed: () => Navigator.of(dialogContext).pop('ناموجود'),
            child: const Text('ناموجود'),
          ),
          const SizedBox(height: 6),
          TextButton.icon(
            key: const Key('paused-restore-option-بایگانی'),
            onPressed: () => Navigator.of(dialogContext).pop('بایگانی'),
            icon: const Icon(Icons.archive_outlined),
            label: const Text('بایگانی'),
          ),
        ],
      ),
      actions: [
        TextButton(
          key: const Key('paused-restore-cancel'),
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('انصراف'),
        ),
      ],
    ),
  );

  if (destination == null || !context.mounted) return;
  try {
    DemoRecords.instance.restorePausedProperty(property.id, destination);
    final message = destination == 'فعال'
        ? 'پرونده به فهرست فعال بازگشت.'
        : destination == 'ناموجود'
            ? 'پرونده با وضعیت ناموجود به فهرست فعال بازگشت.'
            : 'پرونده مستقیماً به بایگانی منتقل شد.';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  } on StateError {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('وضعیت پرونده تغییر کرده است؛ فهرست را دوباره بررسی کنید.'),
    ));
  }
}

class _PropertyGlassChip extends StatelessWidget {
  const _PropertyGlassChip({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    constraints:  BoxConstraints(maxWidth: 150, minHeight: 28),
    padding:  EdgeInsets.symmetric(horizontal: 8, vertical: 5),
    decoration: BoxDecoration(
      color: HColors.chipOverlay,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: HColors.chipBorder, width: .7),
    ),
    child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis,
      style:  TextStyle(fontSize: 11, color: HColors.onPhoto, fontWeight: FontWeight.w400)),
  );
}

class _PropertyFileTile extends StatelessWidget {
  const _PropertyFileTile({
    required this.property,
    required this.cardView,
    required this.selectedDeal,
    required this.propertyIds,
  });

  final PropertyRecord property;
  final bool cardView;
  final String selectedDeal;
  final List<int> propertyIds;

  Widget _propertyImage({required double? size, required double height, required double radius, Key? key}) {
    final p = property;
    final cover = DemoRecords.instance.coverFor(p.id);
    Widget fallback() => Container(
      color: HColors.teal.withValues(alpha: .12),
      alignment: Alignment.center,
      child:  Icon(Icons.apartment_rounded, color: HColors.teal, size: 28),
    );
    Widget image = cover == null
      ? fallback()
      : Image.file(
          File(cover.path),
          width: size,
          height: height,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => fallback(),
        );
    if (p.status == 'بایگانی') {
      image = ColorFiltered(
        colorFilter: const ColorFilter.matrix(<double>[
          .55, .55, .55, 0, 0,
          .55, .55, .55, 0, 0,
          .55, .55, .55, 0, 0,
          0, 0, 0, 1, 0,
        ]),
        child: image,
      );
    }
    return ClipRRect(
      key: key,
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: size,
        height: height,
        child: image,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = property;
    final linkedOffers = DemoRecords.instance.offersFor(p.id);
    final shownOffers = selectedDeal == 'همه معاملات'
      ? linkedOffers
      : linkedOffers.where((offer) => offer.deal == selectedDeal).toList();
    final dealLabel = shownOffers.isEmpty
      ? 'بدون معامله'
      : shownOffers.map((offer) => offer.deal).toSet().join(' و ');
    final priceLabel = shownOffers.isEmpty
      ? 'قیمت ثبت نشده'
      : shownOffers.length == 1
        ? shownOffers.first.price
        : '${shownOffers.length} پیشنهاد معامله';

    return Card(
      margin:  EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => PropertyDetailScreen(id: p.id, propertyIds: propertyIds),
        )),
        child: cardView
          ? SizedBox(
              key: Key('property-card-${p.id}'),
              height: 240,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'property-image-${p.id}',
                    child: _propertyImage(size: null, height: 240, radius: 0),
                  ),
                   DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [HColors.photoShadeStart, Colors.transparent, Colors.black26],
                        stops: [0, .34, 1],
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    top: 9,
                    start: 9,
                    child: _PropertyGlassChip(text: p.status),
                  ),
                  PositionedDirectional(
                    top: 9,
                    end: 9,
                    child: _PropertyGlassChip(text: '${p.neighborhood} · ${p.size} متر'),
                  ),
                  if (p.status == 'متوقف')
                    PositionedDirectional(
                      top: 1,
                      end: 4,
                      child: IconButton(
                        key: Key('property-restore-paused-${p.id}'),
                        tooltip: 'بازگردانی فایل متوقف‌شده',
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.black54,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () => _restorePausedProperty(context, p),
                        icon: const Icon(Icons.settings_backup_restore_rounded, size: 19),
                      ),
                    )
                  else if (p.status == 'بایگانی')
                    PositionedDirectional(
                      top: 1,
                      end: 4,
                      child: IconButton(
                        key: Key('property-unarchive-${p.id}'),
                        tooltip: 'بازگرداندن به فایل‌های فعال',
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.black54,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () {
                          DemoRecords.instance.updateProperty(p.copyWith(status: 'فعال'));
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                            content: Text('پرونده بایگانی‌شده فعال شد؛ وضعیت پیشنهادهای معامله تغییر نکرد.'),
                          ));
                        },
                        icon:  Icon(Icons.unarchive_outlined, size: 19),
                      ),
                    ),
                  Positioned(
                    left: 8,
                    right: 8,
                    bottom: 8,
                    child: Container(
                      key: Key('files-property-plaque-${p.id}'),
                      padding:  EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(
                        gradient: HColors.cardGradient,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: HColors.outline),
                        boxShadow:  [BoxShadow(color: HColors.cardShadow, blurRadius: 12, offset: Offset(0, 3))],
                      ),
                      foregroundDecoration:  BoxDecoration(
                        border: Border(top: BorderSide(color: HColors.cardTopHighlight, width: 1)),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style:  TextStyle(fontWeight: FontWeight.w500, fontSize: 13, color: HColors.ink)),
                           SizedBox(height: 2),
                          Row(
                            children: [
                              Expanded(
                                child: Text('${p.type} · $dealLabel',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style:  TextStyle(color: HColors.muted, fontSize: 10)),
                              ),
                               SizedBox(width: 6),
                              Flexible(
                                child: Text(priceLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.end,
                                  style:  TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: HColors.ink)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            )
          : ListTile(
              key: Key('property-list-row-${p.id}'),
              contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
              leading: _propertyImage(
                size: 54, height: 54, radius: 12,
                key: Key('property-thumbnail-${p.id}'),
              ),
              title: Text(p.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
              subtitle: Text('${p.type} · ${p.neighborhood} · ${p.size} متر\n$dealLabel · $priceLabel',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 10, height: 1.55)),
              isThreeLine: true,
              trailing: p.status == 'متوقف'
                ? IconButton(
                    key: Key('property-restore-paused-row-${p.id}'),
                    tooltip: 'بازگردانی فایل متوقف‌شده',
                    onPressed: () => _restorePausedProperty(context, p),
                    icon: const Icon(Icons.settings_backup_restore_rounded),
                  )
                : p.status == 'بایگانی'
                    ? IconButton(
                        tooltip: 'بازگرداندن به فایل‌های فعال',
                        onPressed: () {
                          DemoRecords.instance.updateProperty(p.copyWith(status: 'فعال'));
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                            content: Text('پرونده فعال شد؛ وضعیت پیشنهادهای معامله تغییر نکرد.'),
                          ));
                        },
                        icon:  Icon(Icons.unarchive_outlined),
                      )
                    :  Icon(Icons.chevron_left_rounded, color: HColors.muted),
            ),
      ),
    );
  }
}

class PeopleScreen extends StatefulWidget {
  const PeopleScreen({super.key});
  @override State<PeopleScreen> createState() => _PeopleScreenState();
}
class _PeopleScreenState extends State<PeopleScreen> {
  String query = '';
  String filter = 'همه';
  @override Widget build(BuildContext context) => AnimatedBuilder(
    animation: DemoRecords.instance,
    builder: (context, _) {
      final rows = DemoRecords.instance.people.where((p) =>
        (filter == 'همه' || p.roles.contains(filter)) &&
        '${p.name} ${p.phone} ${p.areas}'.toLowerCase().contains(query.toLowerCase())).toList();
      return ListView(padding:  EdgeInsets.fromLTRB(18, 8, 18, 100), children: [
         SectionHeading(title: 'اشخاص و ارتباطات', subtitle: 'هر شخص یک هویت با نقش‌های قابل ترکیب'),
        TextField(onChanged: (v) => setState(() => query = v),
          decoration:  InputDecoration(hintText: 'جست‌وجوی نام یا شماره تماس', prefixIcon: Icon(Icons.search_rounded))),
         SizedBox(height: 10),
        Wrap(spacing: 7, children: ['همه', 'مالک', 'مشتری'].map((v) =>
          ChoiceChip(label: Text(v), selected: filter == v, onSelected: (_) => setState(() => filter = v))).toList()),
         SizedBox(height: 12),
        for (final p in rows) Card(margin:  EdgeInsets.only(bottom: 9), child: ListTile(
          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => PersonDetailScreen(id: p.id))),
          contentPadding:  EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          leading: CircleAvatar(backgroundColor: HColors.gold.withValues(alpha: .18),
            child:  Icon(Icons.person_outline_rounded, color: HColors.gold)),
          title: Text(p.name, style:  TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text('${p.roles.join(' و ')} · ${p.areas}\n${p.phone}', style:  TextStyle(height: 1.7)),
          isThreeLine: true, trailing:  Icon(Icons.chevron_left_rounded))),
        if (rows.isEmpty)  Padding(padding: EdgeInsets.all(28), child: Text('شخصی پیدا نشد.', textAlign: TextAlign.center)),
         Text('شماره‌های نمونه‌اند. شماره مشترک به‌تنهایی دلیل ادغام هویت نیست.', textAlign: TextAlign.center,
          style: TextStyle(color: HColors.muted, fontSize: 11)),
      ]);
    });
}

class PropertyDetailScreen extends StatelessWidget {
  const PropertyDetailScreen({super.key, required this.id, this.propertyIds});
  final int id;
  final List<int>? propertyIds;
  @override Widget build(BuildContext context) => AnimatedBuilder(
    animation: DemoRecords.instance,
    builder: (context, _) {
      final matches = DemoRecords.instance.properties.where((p) => p.id == id);
      if (matches.isEmpty) return const Scaffold(body: Center(child: Text('پرونده پیدا نشد.')));
      final p = matches.first;
      final ownerMatches = p.ownerPersonId == null ? <PersonRecord>[] : DemoRecords.instance.people.where((person) => person.id == p.ownerPersonId).toList();
      final ownerContact = ownerMatches.isEmpty ? null : ownerMatches.first;
      final adjacentPropertyIds = propertyIds ?? DemoRecords.instance.properties
          .map((item) => item.id).toList(growable: false);
      final propertyPhotos = DemoRecords.instance.mediaFor(p.id);
      final cover = DemoRecords.instance.coverFor(p.id);
      final orderedPhotos = cover == null ? propertyPhotos : <PropertyMediaRecord>[
        cover, ...propertyPhotos.where((photo) => photo.id != cover.id),
      ];
      return Scaffold(
        appBar: AppBar(title: const Text('جزئیات ملک'), actions: [
          if (p.status == 'متوقف')
            IconButton(
              key: const Key('property-detail-restore-paused'),
              tooltip: 'بازگردانی فایل متوقف‌شده',
              onPressed: () => _restorePausedProperty(context, p),
              icon: const Icon(Icons.settings_backup_restore_rounded),
            ),
          if (!['فروخته‌شده', 'اجاره‌رفته', 'متوقف', 'بایگانی'].contains(p.status))
            IconButton(
              key: const Key('property-archive-action'),
              tooltip: 'بایگانی ملک',
              onPressed: () async {
                final approved = await showDialog<bool>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: const Text('بایگانی این ملک؟'),
                    content: const Text('پرونده به بخش بایگانی همه املاک منتقل می‌شود. سوابق و پیشنهادهای معامله حذف یا تغییر نمی‌کنند.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('انصراف')),
                      FilledButton.tonal(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('بایگانی ملک')),
                    ],
                  ),
                );
                if (approved == true) {
                  DemoRecords.instance.updateProperty(p.copyWith(status: 'بایگانی'));
                  if (context.mounted) Navigator.of(context).pop();
                }
              },
              icon: const Icon(Icons.archive_outlined),
            ),
          IconButton(
            tooltip: 'افزودن پیشنهاد معامله',
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => OfferFormScreen(propertyId: p.id),
            )),
            icon: const Icon(Icons.add_business_outlined),
          ),
          IconButton(tooltip: 'ویرایش مشخصات ملک', onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => PropertyFormScreen(existing: p))),
            icon: const Icon(Icons.edit_outlined)),
        ]),
        body: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onHorizontalDragEnd: (details) {
            final velocity = details.primaryVelocity ?? 0;
            if (velocity.abs() < 350) return;
            final currentIndex = adjacentPropertyIds.indexOf(p.id);
            if (currentIndex < 0) return;
            final nextIndex = velocity < 0 ? currentIndex + 1 : currentIndex - 1;
            if (nextIndex < 0 || nextIndex >= adjacentPropertyIds.length) return;
            Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
              builder: (_) => PropertyDetailScreen(
                id: adjacentPropertyIds[nextIndex], propertyIds: adjacentPropertyIds,
              ),
            ));
          },
          child: ListView(key:  Key('property-detail-screen'), padding:  EdgeInsets.all(18), children: [
          Hero(
            tag: 'property-image-${p.id}',
            child: GestureDetector(
              onTap: orderedPhotos.isEmpty ? null : () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => _PropertyGalleryScreen(photos: orderedPhotos),
              )),
              child: Container(
                key: Key('property-hero-${p.id}'),
                height: 218,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient:  LinearGradient(
                    begin: Alignment.topRight, end: Alignment.bottomLeft,
                    colors: [HColors.midnight, HColors.primary, HColors.secondary],
                  ),
                ),
                child: Stack(fit: StackFit.expand, children: [
                  if (orderedPhotos.isNotEmpty)
                    PageView.builder(
                      key: Key('property-hero-gallery-${p.id}'),
                      itemCount: orderedPhotos.length,
                      itemBuilder: (context, index) => Image.file(
                        File(orderedPhotos[index].path), fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>  SizedBox.shrink(),
                      ),
                    ),
                   Positioned(left: 18, top: 16, child: Icon(
                    Icons.apartment_rounded, color: Colors.white24, size: 112,
                  )),
                  DecoratedBox(decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter, end: Alignment.bottomCenter,
                      colors: [Colors.black.withValues(alpha: .05), Colors.black.withValues(alpha: .68)],
                    ),
                  )),
                  Positioned(left: 15, top: 14, child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: .28),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: Padding(
                      padding:  EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      child: Text(p.status, style:  TextStyle(color: Colors.white, fontSize: 10)),
                    ),
                  )),
                  Positioned(right: 15, top: 14, child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: .28),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: Padding(
                      padding:  EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      child: Text(p.type, style:  TextStyle(color: Colors.white, fontSize: 10)),
                    ),
                  )),
                  Positioned(
                    right: 16, left: 16, bottom: 53,
                    child: Text(p.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                      style:  TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800)),
                  ),
                  Positioned(right: 16, bottom: 29, child: Text(
                    '${p.neighborhood} · ${p.size} متر',
                    style:  TextStyle(color: Colors.white70, fontSize: 11),
                  )),
                  Positioned(left: 16, bottom: 13, child: Text(
                    DemoRecords.instance.primaryOfferFor(p.id)?.price ?? 'بدون پیشنهاد معامله',
                    style:  TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                  )),
                ]),
              ),
            ),
          ),
          if (orderedPhotos.isNotEmpty || DemoRecords.instance.videosFor(p.id).isNotEmpty)
            Align(alignment: Alignment.centerLeft, child: Padding(
              padding:  EdgeInsets.only(top: 5),
              child: Text(
                '${orderedPhotos.isEmpty ? 'بدون عکس' : 'برای مشاهده آلبوم، تصویر را لمس کن · ${orderedPhotos.length} عکس'}'
                '${DemoRecords.instance.videosFor(p.id).isEmpty ? '' : ' · ${DemoRecords.instance.videosFor(p.id).length} ویدئو؛ مدیریت در ویرایش پرونده'}',
                style:  TextStyle(fontSize: 10, color: HColors.muted),
              ),
            )),
           SizedBox(height: 14),
          _PropertyValiditySection(propertyId: p.id),
           SizedBox(height: 12),
          _InfoCard(items: [
            ('متراژ اصلی', '${p.size} متر'), ('وضعیت ملک', p.status),
            if (p.address.isNotEmpty) ('آدرس دقیق', p.address),
            if (p.documentType.isNotEmpty) ('نوع سند', p.documentType),
            if (p.mapLink.isNotEmpty) ('لینک نقشه', p.mapLink),
            if (ownerContact != null) ('مالک و تماس', '${ownerContact.name} · ${ownerContact.phone}'),
          ]),
           SizedBox(height: 12),
          _OwnershipSection(propertyId: p.id),
          if (DemoRecords.instance.offersFor(p.id).isNotEmpty) ...[
             SizedBox(height: 12),
            Card(child: ExpansionTile(
              key: PageStorageKey('property-offers-${p.id}'),
              initiallyExpanded: false,
              title:  Text('پیشنهادهای معامله', style: TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text('${DemoRecords.instance.offersFor(p.id).length} پیشنهاد مستقل'),
              children: [
                for (final offer in DemoRecords.instance.offersFor(p.id))
                  _OfferDetailTile(propertyId: p.id, offer: offer),
              ],
            )),
          ],
           SizedBox(height: 12),
          PropertyMatchingSection(propertyId: p.id),
          _PropertyRelatedWorkSection(propertyId: p.id),
          if (_propertyDetailItems(p).isNotEmpty) ...[
             SizedBox(height: 12),
            Card(child: ExpansionTile(
              key: PageStorageKey('property-specs-${p.id}'),
              initiallyExpanded: false,
              title:  Text('مشخصات ملک', style: TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text('${_propertyDetailItems(p).length} مشخصه ثبت‌شده'),
              children: [Padding(padding:  EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: _InfoCard(items: _propertyDetailItems(p)))],
            )),
          ],
          if (p.notes.isNotEmpty) ...[ SizedBox(height: 12), Card(child: ExpansionTile(
            key: PageStorageKey('property-notes-${p.id}'), initiallyExpanded: false,
            title:  Text('توضیحات و یادداشت ملک', style: TextStyle(fontWeight: FontWeight.w800)),
            children: [Padding(padding:  EdgeInsets.fromLTRB(16, 0, 16, 16), child: Text(p.notes))],
          ))],
           SizedBox(height: 12),
          _PropertyHistorySection(propertyId: p.id),
           SizedBox(height: 14),
           Text('پرونده نمایشی؛ هنوز به اطلاعات سرور متصل نیست.', textAlign: TextAlign.center,
            style: TextStyle(color: HColors.muted, fontSize: 11)),
          ]),
        ),
      );
    });
}

String _normalizeOwnerDigits(String value) => value
    .replaceAll('۰','0').replaceAll('۱','1').replaceAll('۲','2')
    .replaceAll('۳','3').replaceAll('۴','4').replaceAll('۵','5')
    .replaceAll('۶','6').replaceAll('۷','7').replaceAll('۸','8').replaceAll('۹','9');

class _OwnershipSection extends StatelessWidget {
  const _OwnershipSection({required this.propertyId});
  final int propertyId;

  Future<void> _editOwner(BuildContext context, {OwnershipShare? existing}) async {
    final records = DemoRecords.instance;
    final current = records.ownersFor(propertyId);
    final available = records.people.where((person) =>
      person.roles.contains('مالک') &&
      (person.id == existing?.personId ||
        !current.any((share) => share.personId == person.id))).toList();
    if (available.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ابتدا یک شخص با نقش مالک در پرونده اشخاص ثبت کنید.')),
      );
      return;
    }
    final controller = TextEditingController(text: existing?.percent.toString() ?? '');
    int? selectedId = existing?.personId ?? available.first.id;
    final formKey = GlobalKey<FormState>();
    try {
      final result = await showDialog<OwnershipShare>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(existing == null ? 'افزودن مالک' : 'ویرایش سهم مالکیت'),
          content: Form(
            key: formKey,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              DropdownButtonFormField<int>(
                initialValue: selectedId,
                decoration: const InputDecoration(labelText: 'مالک'),
                items: available.map((person) => DropdownMenuItem(
                  value: person.id, child: Text(person.name),
                )).toList(),
                onChanged: (value) => selectedId = value,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: controller,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9۰-۹٠-٩٬,٫.]')),
                  const PersianThousandsInputFormatter(),
                ],
                decoration: const InputDecoration(labelText: 'درصد سهم مالکیت'),
                validator: (value) {
                  final amount = int.tryParse(_normalizeOwnerDigits(value ?? '').trim());
                  if (amount == null || amount < 1 || amount > 100) {
                    return 'درصد باید عددی بین ۱ تا ۱۰۰ باشد.';
                  }
                  return null;
                },
              ),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('انصراف')),
            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate() || selectedId == null) return;
                Navigator.pop(dialogContext, OwnershipShare(
                  personId: selectedId!,
                  percent: int.parse(_normalizeOwnerDigits(controller.text.trim())),
                ));
              },
              child: const Text('ذخیره سهم'),
            ),
          ],
        ),
      );
      if (result == null || !context.mounted) return;
      final next = [...current];
      if (existing == null) {
        next.add(result);
      } else {
        final index = next.indexWhere((share) => share.personId == existing.personId);
        if (index >= 0) next[index] = result;
      }
      records.setOwnerShares(propertyId, next);
    } on ArgumentError catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message.toString())),
        );
      }
    } finally {
      controller.dispose();
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: DemoRecords.instance,
    builder: (context, _) {
      final records = DemoRecords.instance;
      final shares = records.ownersFor(propertyId);
      final total = shares.fold<int>(0, (sum, share) => sum + share.percent);
      final complete = total == 100;
      return Card(
        child: ExpansionTile(
          key: PageStorageKey('property-owners-$propertyId'),
          initiallyExpanded: false,
          title:  Text('مالکین و سهم مالکیت',
            style: TextStyle(fontWeight: FontWeight.w800)),
          subtitle: Text(shares.isEmpty ? 'مالک ثبت‌شده‌ای وجود ندارد' :
            '${shares.length} مالک · ${total}٪ سهم ثبت‌شده · ${complete ? 'کامل' : 'ناقص'}'),
          childrenPadding:  EdgeInsets.fromLTRB(12, 0, 12, 12),
          children: [
            Align(alignment: Alignment.centerRight, child: TextButton.icon(
              key:  Key('property-add-owner'),
              onPressed: () => _editOwner(context),
              icon:  Icon(Icons.person_add_alt_1_rounded, size: 17),
              label:  Text('افزودن مالک'),
            )),
            if (shares.isEmpty)
               Padding(padding: EdgeInsets.only(bottom: 10),
                child: Text('هنوز مالکی برای این پرونده ثبت نشده است.',
                  style: TextStyle(color: HColors.muted, fontSize: 12)))
            else ...[
              for (final share in shares)
                Builder(builder: (context) {
                  final person = records.people.firstWhere((item) => item.id == share.personId);
                  return ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(person.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(person.phone),
                    leading: const CircleAvatar(radius: 17,
                      child: Icon(Icons.person_outline_rounded, size: 18)),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      Text('${share.percent}٪', style: const TextStyle(fontWeight: FontWeight.w800)),
                      IconButton(tooltip: 'ویرایش سهم',
                        onPressed: () => _editOwner(context, existing: share),
                        icon: const Icon(Icons.edit_outlined, size: 18)),
                      IconButton(tooltip: 'حذف مالک از این پرونده',
                        onPressed: () => records.setOwnerShares(propertyId,
                          shares.where((item) => item.personId != share.personId).toList()),
                        icon: const Icon(Icons.close_rounded, size: 18)),
                    ]),
                  );
                }),
               Divider(height: 16),
              Row(children: [
                 Text('مجموع سهم ثبت‌شده', style: TextStyle(fontSize: 12)),
                 Spacer(),
                Text('${total}٪ · ${complete ? 'کامل' : 'ناقص'}',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800,
                    color: complete ? HColors.teal : HColors.gold)),
              ]),
              if (!complete)
                 Padding(padding: EdgeInsets.only(top: 5),
                  child: Text('درصدهای ثبت‌شده کمتر از ۱۰۰٪ است؛ سیستم سهم باقی‌مانده را حدس نمی‌زند.',
                    style: TextStyle(color: HColors.muted, fontSize: 10, height: 1.6))),
            ],
          ],
        ),
      );
    },
  );
}

class _PropertyHistorySection extends StatelessWidget {
  const _PropertyHistorySection({required this.propertyId});
  final int propertyId;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: DemoRecords.instance,
    builder: (context, _) {
      final history = DemoRecords.instance.historyFor(propertyId);
      return Card(child: ExpansionTile(
        key: PageStorageKey('property-history-$propertyId'),
        initiallyExpanded: false,
        title:  Text('تاریخچه پرونده', style: TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Text('${history.length} رویداد ثبت‌شده · جدیدترین ابتدا'),
        childrenPadding:  EdgeInsets.fromLTRB(12, 0, 12, 12),
        children: [
          if (history.isEmpty)
             Padding(padding: EdgeInsets.symmetric(vertical: 10),
              child: Text('هنوز رویدادی در تاریخچه این پرونده ثبت نشده است.',
                style: TextStyle(color: HColors.muted, fontSize: 12)))
          else
            for (final item in history)
              Card(margin:  EdgeInsets.only(bottom: 7), child: ListTile(
                dense: true,
                leading:  Icon(Icons.history_rounded, color: HColors.teal),
                title: Text(item.action, style:  TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                subtitle: Text(item.detail, style:  TextStyle(fontSize: 11, height: 1.6)),
                trailing: Text(_formatPropertyTimestamp(item.occurredAt),
                  textAlign: TextAlign.end,
                  style:  TextStyle(color: HColors.muted, fontSize: 9, height: 1.6)),
              )),
           Text('این تاریخچه فقط رویدادهای همین نمونه موقت را نگه می‌دارد؛ گزارش ممیزی پایدار سمت سرور هنوز پیاده‌سازی نشده است.',
            style: TextStyle(color: HColors.muted, fontSize: 10, height: 1.6)),
        ],
      ));
    },
  );
}

String _formatPropertyTimestamp(DateTime? value) {
  if (value == null) return 'ثبت نشده';
  final tehran = tehranBusinessDateTime(value);
  final jalali = JalaliDate.fromGregorian(tehran);
  final month = jalali.month.toString().padLeft(2, '0');
  final day = jalali.day.toString().padLeft(2, '0');
  final hour = tehran.hour.toString().padLeft(2, '0');
  final minute = tehran.minute.toString().padLeft(2, '0');
  return '${jalali.year}/$month/$day · $hour:$minute';
}

class _PropertyValiditySection extends StatelessWidget {
  const _PropertyValiditySection({required this.propertyId});
  final int propertyId;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: DemoRecords.instance,
    builder: (context, _) {
      final records = DemoRecords.instance;
      final property = records.properties.firstWhere((item) => item.id == propertyId);
      return Card(child: ExpansionTile(
        key: PageStorageKey('property-validity-$propertyId'),
        initiallyExpanded: false,
        title:  Text('اعتبار و بازبینی اطلاعات',
          style: TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Text('وضعیت فعلی: ${property.verificationStatus}'),
        childrenPadding:  EdgeInsets.fromLTRB(14, 0, 14, 14),
        children: [
           Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Text(
              'این بخش میزان بررسی و اتکاپذیری اطلاعات پرونده را نشان می‌دهد؛ با وضعیت فعال یا بایگانی ملک یکی نیست. تغییر این گزینه فقط ارزیابی شما را ثبت می‌کند و هیچ فایل یا پیشنهادی را خودکار حذف یا بایگانی نمی‌کند.',
              style: TextStyle(color: HColors.muted, fontSize: 11, height: 1.7),
            ),
          ),
          DropdownButtonFormField<String>(
            key: const Key('property-verification-status'),
            initialValue: property.verificationStatus,
            decoration: const InputDecoration(labelText: 'وضعیت اعتبار اطلاعات'),
            items: propertyVerificationStatuses.map((status) =>
              DropdownMenuItem(value: status, child: Text(status))).toList(),
            onChanged: (value) {
              if (value != null) records.setVerificationStatus(propertyId, value);
            },
          ),
          Padding(
            padding:  EdgeInsets.only(top: 6),
            child: Text(
              switch (property.verificationStatus) {
                'تأییدشده' => 'اطلاعات با منبع یا مدرک بررسی شده است.',
                'اظهار مالک' => 'اطلاعات از طرف مالک اعلام شده و هنوز بررسی مستقل نشده است.',
                'نیازمند به‌روزرسانی' => 'اطلاعات قبلاً بررسی شده اما باید دوباره کنترل شود.',
                _ => 'هنوز بررسی یا تأیید مستقلی برای اطلاعات ثبت نشده است.',
              },
              style:  TextStyle(color: HColors.muted, fontSize: 10, height: 1.6),
            ),
          ),
           SizedBox(height: 10),
          _validityDateRow('آخرین بازبینی', property.lastReviewedAt),
           SizedBox(height: 5),
          _validityDateRow('آخرین بازدید', property.lastVisitedAt),
           SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 6, children: [
            OutlinedButton.icon(
              key:  Key('property-mark-reviewed'),
              onPressed: () => records.reviewProperty(propertyId),
              icon:  Icon(Icons.fact_check_outlined, size: 17),
              label:  Text('ثبت بازبینی'),
            ),
            FilledButton.tonalIcon(
              key:  Key('property-mark-visited'),
              onPressed: () => records.markPropertyVisited(propertyId),
              icon:  Icon(Icons.location_on_outlined, size: 17),
              label:  Text('ثبت بازدید'),
            ),
          ]),
           SizedBox(height: 6),
           Text('وضعیت اعتبار، بازبینی اطلاعات و بازدید حضوری سه داده مستقل‌اند؛ سیستم هیچ‌کدام را از دیگری نتیجه نمی‌گیرد.',
            style: TextStyle(color: HColors.muted, fontSize: 10, height: 1.6)),
        ],
      ));
    },
  );

  Widget _validityDateRow(String label, DateTime? value) => Row(children: [
    Text(label, style:  TextStyle(fontSize: 11, color: HColors.muted)),
    const Spacer(),
    Text(_formatPropertyTimestamp(value),
      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
  ]);
}

class _PropertyRelatedWorkSection extends StatelessWidget {
  const _PropertyRelatedWorkSection({required this.propertyId});
  final int propertyId;

  String _personName(int? id) {
    if (id == null) return 'شخص ثبت نشده';
    final rows = DemoRecords.instance.people.where((person) => person.id == id);
    return rows.isEmpty ? 'شخص در دسترس نیست' : rows.first.name;
  }

  String _offerLabel(int? id) {
    if (id == null) return 'پیشنهاد ثبت نشده';
    final rows = DemoRecords.instance.offers.where((offer) => offer.id == id);
    return rows.isEmpty ? 'پیشنهاد در دسترس نیست' : '${rows.first.deal} · ${rows.first.price}';
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: followups.FollowUpRecords.instance,
    builder: (context, _) {
      final store = followups.FollowUpRecords.instance;
      final incoming = [...store.incoming, ...store.resolvedIncoming]
          .where((item) => item.propertyId == propertyId && item.convertedTaskId == null).toList()
        ..sort((a, b) => b.receivedAt.compareTo(a.receivedAt));
      final tasks = store.tasks.where((task) => task.propertyId == propertyId).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return Card(
        child: ExpansionTile(
          key: PageStorageKey('property-related-work-$propertyId'),
          initiallyExpanded: false,
          title:  Text('مشتریان مرتبط و درخواست‌ها',
            style: TextStyle(fontWeight: FontWeight.w800)),
          subtitle: Text('${incoming.length} ورودی · ${tasks.length} پیگیری'),
          childrenPadding:  EdgeInsets.fromLTRB(12, 0, 12, 12),
          children: [
            if (incoming.isEmpty && tasks.isEmpty)
               Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('هنوز درخواست یا پیگیری ثبت‌شده‌ای برای این ملک وجود ندارد.',
                  style: TextStyle(color: HColors.muted, fontSize: 12)),
              ),
            if (incoming.isNotEmpty) ...[
               Align(alignment: Alignment.centerRight,
                child: Padding(padding: EdgeInsets.only(top: 6, bottom: 4),
                  child: Text('ورودی‌ها و درخواست‌ها',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)))),
              for (final item in incoming)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading:  Icon(Icons.inbox_outlined, color: HColors.teal),
                  title: Text(item.title, style:  TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  subtitle: Text('${item.type} · ${_personName(item.personId)} · ${_offerLabel(item.offerId)} · ${item.status}',
                    style:  TextStyle(fontSize: 10, height: 1.6)),
                ),
            ],
            if (tasks.isNotEmpty) ...[
               Align(alignment: Alignment.centerRight,
                child: Padding(padding: EdgeInsets.only(top: 8, bottom: 4),
                  child: Text('کارها و پیگیری‌ها',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)))),
              for (final task in tasks)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading:  Icon(Icons.task_alt_rounded, color: HColors.teal),
                  title: Text(task.title, style:  TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  subtitle: Text('${task.type} · ${_personName(task.personId)} · ${_offerLabel(task.offerId)} · ${task.status}',
                    style:  TextStyle(fontSize: 10, height: 1.6)),
                  trailing:  Icon(Icons.chevron_left_rounded, size: 18),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => followups.FollowUpFullDetailScreen(taskId: task.id))),
                ),
            ],
             Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text('فقط ورودی‌ها و پیگیری‌هایی نمایش داده می‌شوند که به همین پرونده ملک متصل شده‌اند؛ بازشدن یا ارسال فایل به‌تنهایی نشانه علاقه‌مندی مشتری نیست.',
                style: TextStyle(color: HColors.muted, fontSize: 10, height: 1.6)),
            ),
          ],
        ),
      );
    },
  );
}


class _PropertyGalleryScreen extends StatefulWidget {
  const _PropertyGalleryScreen({required this.photos, this.initialIndex = 0});
  final List<PropertyMediaRecord> photos;
  final int initialIndex;
  @override State<_PropertyGalleryScreen> createState() => _PropertyGalleryScreenState();
}

class _PropertyGalleryScreenState extends State<_PropertyGalleryScreen> {
  late final PageController _controller = PageController(initialPage: widget.initialIndex);
  @override void initState() { super.initState(); _index = widget.initialIndex; }
  int _index = 0;
  @override void dispose() { _controller.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white,
      title: Text('${_index + 1} از ${widget.photos.length}', style: const TextStyle(fontSize: 14)),
      actions: [IconButton(tooltip: 'بستن گالری', onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded))]),
    body: SafeArea(child: GestureDetector(
      onVerticalDragEnd: (details) {
        if ((details.primaryVelocity ?? 0) > 450) Navigator.maybePop(context);
      },
      child: PageView.builder(
        controller: _controller, itemCount: widget.photos.length,
        onPageChanged: (value) => setState(() => _index = value),
        itemBuilder: (context, index) => Center(child: InteractiveViewer(
          minScale: 1, maxScale: 4,
          child: Image.file(File(widget.photos[index].path), fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Icon(Icons.broken_image_outlined, color: Colors.white54, size: 56)),
        )),
      ),
    )),
  );
}

String _offerFaDigits(int value) => value.toString().replaceAllMapped(
  RegExp(r'\d'), (match) => '۰۱۲۳۴۵۶۷۸۹'[int.parse(match.group(0)!)]);

String _formatOfferArchiveDate(DateTime date) =>
    JalaliDate.fromGregorian(date).formatted;

const _offerJalaliMonths = <String>[
  'فروردین', 'اردیبهشت', 'خرداد', 'تیر', 'مرداد', 'شهریور',
  'مهر', 'آبان', 'آذر', 'دی', 'بهمن', 'اسفند',
];

Future<DateTime?> _pickOfferArchiveFollowUpDate(BuildContext context, {DateTime? initial}) {
  return showDialog<DateTime>(
    context: context,
    builder: (_) => _OfferArchiveJalaliDateDialog(initial: initial),
  );
}

class _OfferArchiveJalaliDateDialog extends StatefulWidget {
  const _OfferArchiveJalaliDateDialog({this.initial});
  final DateTime? initial;
  @override State<_OfferArchiveJalaliDateDialog> createState() => _OfferArchiveJalaliDateDialogState();
}

class _OfferArchiveJalaliDateDialogState extends State<_OfferArchiveJalaliDateDialog> {
  late DateTime? selected = widget.initial;
  late int year = JalaliDate.fromGregorian(
      widget.initial ?? tehranBusinessDateTime()).year;
  late int month = JalaliDate.fromGregorian(
      widget.initial ?? tehranBusinessDateTime()).month;

  DateTime _firstDay() {
    var day = DateTime(year + 621, 3, 15);
    for (var i = 0; i < 370; i++, day = day.add(const Duration(days: 1))) {
      final j = JalaliDate.fromGregorian(day);
      if (j.year == year && j.month == month && j.day == 1) return day;
    }
    throw StateError('شروع ماه شمسی پیدا نشد.');
  }

  void _moveMonth(int delta) {
    var nextMonth = month + delta;
    var nextYear = year;
    if (nextMonth < 1) { nextMonth = 12; nextYear--; }
    if (nextMonth > 12) { nextMonth = 1; nextYear++; }
    setState(() { month = nextMonth; year = nextYear; });
  }

  @override Widget build(BuildContext context) {
    final first = _firstDay();
    final offset = (first.weekday + 1) % 7;
    final gridStart = first.subtract(Duration(days: offset));
    final now = tehranBusinessDateTime();
    final today = DateTime(now.year, now.month, now.day);
    return AlertDialog(
      key:  Key('offer-archive-jalali-picker'),
      title:  Text('انتخاب تاریخ پیگیری'),
      content: SizedBox(width: 320, child: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          IconButton(tooltip: 'ماه قبل', onPressed: () => _moveMonth(-1), icon:  Icon(Icons.chevron_left)),
          Text('${_offerJalaliMonths[month - 1]} ${_offerFaDigits(year)}',
            style:  TextStyle(fontWeight: FontWeight.w700)),
          IconButton(tooltip: 'ماه بعد', onPressed: () => _moveMonth(1), icon:  Icon(Icons.chevron_right)),
        ]),
        Row(children: [
          Expanded(child: Center(child: Text('ش', style:  TextStyle(fontSize: 11, color: HColors.muted)))),
          Expanded(child: Center(child: Text('ی', style:  TextStyle(fontSize: 11, color: HColors.muted)))),
          Expanded(child: Center(child: Text('د', style:  TextStyle(fontSize: 11, color: HColors.muted)))),
          Expanded(child: Center(child: Text('س', style:  TextStyle(fontSize: 11, color: HColors.muted)))),
          Expanded(child: Center(child: Text('چ', style:  TextStyle(fontSize: 11, color: HColors.muted)))),
          Expanded(child: Center(child: Text('پ', style:  TextStyle(fontSize: 11, color: HColors.muted)))),
          Expanded(child: Center(child: Text('ج', style:  TextStyle(fontSize: 11, color: HColors.muted)))),
        ]),
        const SizedBox(height: 6),
        SizedBox(height: 228, child: GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7, mainAxisSpacing: 2, crossAxisSpacing: 2),
          itemCount: 42,
          itemBuilder: (context, index) {
            final day = gridStart.add(Duration(days: index));
            final j = JalaliDate.fromGregorian(day);
            final inMonth = j.year == year && j.month == month;
            final normalized = DateTime(day.year, day.month, day.day);
            final disabled = normalized.isBefore(today);
            final isSelected = selected != null &&
                normalized == DateTime(selected!.year, selected!.month, selected!.day);
            return TextButton(
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                backgroundColor: isSelected ? HColors.primary.withValues(alpha: .14) : null,
                foregroundColor: disabled || !inMonth ? HColors.muted.withValues(alpha: .45) : HColors.ink,
                shape: const CircleBorder(),
              ),
              onPressed: !inMonth || disabled ? null : () => Navigator.pop(context, normalized),
              child: Text(_offerFaDigits(j.day)),
            );
          },
        )),
         Text('یادآوری فقط بر اساس روز ثبت می‌شود؛ انتخاب ساعت وجود ندارد.',
          style: TextStyle(fontSize: 10, color: HColors.muted)),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('انصراف')),
      ],
    );
  }
}

class _OfferDetailTile extends StatelessWidget {
  const _OfferDetailTile({required this.propertyId, required this.offer});
  final int propertyId;
  final OfferRecord offer;

  Future<void> _handleAction(BuildContext context, String action) async {
    final records = DemoRecords.instance;
    switch (action) {
      case 'archive':
        records.archiveOffer(offer.id);
        break;
      case 'reactivate':
        records.reactivateOffer(offer.id);
        break;
      case 'set-date':
        final date = await _pickOfferArchiveFollowUpDate(context, initial: offer.archiveFollowUpDate);
        if (date != null) records.setOfferArchiveFollowUpDate(offer.id, date);
        break;
      case 'clear-date':
        records.cancelOfferArchiveFollowUpDate(offer.id);
        break;
      case 'undo':
        records.undoLastOfferChange(offer.id);
        break;
    }
  }

  @override Widget build(BuildContext context) {
    final records = DemoRecords.instance;
    final history = records.offerHistoryFor(offer.id);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      ListTile(
        title: Text(offer.deal, style:  TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Text('${offer.price} · وضعیت: ${offer.status}${offer.archiveFollowUpDate == null ? '' : ' · پیگیری: ${_formatOfferArchiveDate(offer.archiveFollowUpDate!)}'}'),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          PopupMenuButton<String>(
            tooltip: 'عملیات پیشنهاد',
            onSelected: (value) => _handleAction(context, value),
            itemBuilder: (_) => [
              if (offer.status != 'بایگانی')
                 PopupMenuItem(value: 'archive', child: Text('انتقال به بایگانی')),
              if (offer.status == 'بایگانی') ...[
                 PopupMenuItem(value: 'reactivate', child: Text('بازگردانی پیشنهاد')),
                PopupMenuItem(value: 'set-date', child: Text(offer.archiveFollowUpDate == null ? 'تعیین تاریخ پیگیری' : 'تغییر تاریخ پیگیری')),
                if (offer.archiveFollowUpDate != null)
                   PopupMenuItem(value: 'clear-date', child: Text('لغو تاریخ پیگیری')),
              ],
              if (records.canUndoOffer(offer.id))
                 PopupMenuItem(value: 'undo', child: Text('برگرداندن آخرین تغییر')),
            ],
          ),
          IconButton(tooltip: 'ویرایش پیشنهاد', icon:  Icon(Icons.edit_outlined),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => OfferFormScreen(propertyId: propertyId, existing: offer))),),
        ]),
      ),
      if (history.isNotEmpty) Padding(padding:  EdgeInsets.fromLTRB(16, 0, 16, 10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
           Text('تاریخچه همین پیشنهاد', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
          for (final item in history.take(5)) Padding(padding:  EdgeInsets.only(top: 5),
            child: Text('${item.action}: ${item.detail} · ${_formatPropertyTimestamp(item.occurredAt)}',
              style:  TextStyle(fontSize: 10, color: HColors.muted, height: 1.5))),
        ])),
      const Divider(height: 1),
    ]);
  }
}

class _PropertyMediaSection extends StatefulWidget {
  const _PropertyMediaSection({required this.propertyId});
  final int propertyId;
  @override State<_PropertyMediaSection> createState() => _PropertyMediaSectionState();
}

class _PropertyMediaSectionState extends State<_PropertyMediaSection> {
  final ImagePicker _picker = ImagePicker();
  bool _pickingPhotos = false;
  bool _pickingVideos = false;

  Future<void> _addPhotos() async {
    if (_pickingPhotos) return;
    setState(() => _pickingPhotos = true);
    try {
      final selected = await _picker.pickMultiImage(imageQuality: 88);
      if (!mounted || selected.isEmpty) return;
      DemoRecords.instance.addPropertyMedia(widget.propertyId, selected.map((file) => file.path));
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('انتخاب عکس انجام نشد: $error')),
      );
    } finally {
      if (mounted) setState(() => _pickingPhotos = false);
    }
  }

  Future<void> _addVideo() async {
    if (_pickingVideos) return;
    setState(() => _pickingVideos = true);
    try {
      final selected = await _picker.pickVideo(source: ImageSource.gallery);
      if (!mounted || selected == null) return;
      DemoRecords.instance.addPropertyVideos(widget.propertyId, [selected.path]);
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('انتخاب ویدئو انجام نشد: $error')),
      );
    } finally {
      if (mounted) setState(() => _pickingVideos = false);
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: DemoRecords.instance,
    builder: (context, _) {
      final records = DemoRecords.instance;
      final photos = records.mediaFor(widget.propertyId);
      final videos = records.videosFor(widget.propertyId);
      final cover = records.coverFor(widget.propertyId);
      return Card(child: ExpansionTile(
        key: PageStorageKey('property-media-section-${widget.propertyId}'),
        initiallyExpanded: false,
        title:  Text('مدیریت رسانه‌های ملک', style: TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Text('${photos.length} عکس · ${videos.length} ویدئو · ${cover == null ? 'بدون کاور' : 'کاور انتخاب‌شده'}'),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          IconButton(
            key:  Key('property-add-photos'),
            tooltip: 'افزودن عکس',
            onPressed: _pickingPhotos ? null : _addPhotos,
            icon: _pickingPhotos
              ?  SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
              :  Icon(Icons.add_photo_alternate_outlined),
          ),
          IconButton(
            key:  Key('property-add-videos'),
            tooltip: 'افزودن ویدئو',
            onPressed: _pickingVideos ? null : _addVideo,
            icon: _pickingVideos
              ?  SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
              :  Icon(Icons.video_call_outlined),
          ),
        ]),
        childrenPadding:  EdgeInsets.fromLTRB(12, 0, 12, 14),
        children: [
          if (photos.isEmpty && videos.isEmpty)
             Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Text('هنوز عکس یا ویدئویی برای این پرونده انتخاب نشده است.',
                style: TextStyle(color: HColors.muted, fontSize: 12)),
            ),
          if (photos.isNotEmpty) ...[
            const Align(alignment: Alignment.centerRight,
              child: Padding(padding: EdgeInsets.only(top: 6, bottom: 4),
                child: Text('عکس‌ها', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)))),
            GridView.builder(
              key: const Key('property-media-grid'),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: photos.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3, crossAxisSpacing: 8, mainAxisSpacing: 8,
              ),
              itemBuilder: (context, index) {
                final photo = photos[index];
                final isCover = cover?.id == photo.id;
                return ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Stack(fit: StackFit.expand, children: [
                    Material(
                      color: HColors.teal.withValues(alpha: .10),
                      child: InkWell(
                        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                          builder: (_) => _PropertyGalleryScreen(photos: photos, initialIndex: index))),
                        child: Image.file(File(photo.path), fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>  Icon(Icons.broken_image_outlined, color: HColors.muted)),
                      ),
                    ),
                    if (isCover)
                      const Positioned(right: 5, top: 5, child: DecoratedBox(
                        decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.all(Radius.circular(8))),
                        child: Padding(padding: EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                          child: Text('کاور', style: TextStyle(color: Colors.white, fontSize: 9))),
                      )),
                    Positioned(left: 2, top: 2, child: IconButton(
                      tooltip: 'حذف عکس',
                      visualDensity: VisualDensity.compact,
                      style: IconButton.styleFrom(backgroundColor: Colors.black54, foregroundColor: Colors.white,
                        minimumSize: const Size(28, 28), maximumSize: const Size(28, 28)),
                      onPressed: () => records.removePropertyMedia(widget.propertyId, photo.id),
                      icon: const Icon(Icons.close_rounded, size: 16),
                    )),
                    if (!isCover)
                      Positioned(left: 3, bottom: 3, child: IconButton(
                        tooltip: 'انتخاب به‌عنوان کاور',
                        visualDensity: VisualDensity.compact,
                        style: IconButton.styleFrom(backgroundColor: Colors.black54, foregroundColor: Colors.white,
                          minimumSize: const Size(28, 28), maximumSize: const Size(28, 28)),
                        onPressed: () => records.setCoverMedia(widget.propertyId, photo.id),
                        icon: const Icon(Icons.photo_outlined, size: 15),
                      )),
                  ]),
                );
              },
            ),
             SizedBox(height: 8),
             Text('برای مشاهده تمام‌صفحه هر عکس را لمس کن. عکس کاور در کارت فایل و تصویر اصلی جزئیات نمایش داده می‌شود.',
              style: TextStyle(color: HColors.muted, fontSize: 10, height: 1.6)),
          ],
          if (videos.isNotEmpty) ...[
             Align(alignment: Alignment.centerRight,
              child: Padding(padding: EdgeInsets.only(top: 12, bottom: 4),
                child: Text('ویدئوها', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)))),
            for (final video in videos)
              ListTile(
                key: Key('property-video-${video.id}'),
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading:  Icon(Icons.videocam_outlined, color: HColors.teal),
                title: Text(File(video.path).uri.pathSegments.isEmpty
                  ? 'ویدئوی انتخاب‌شده' : File(video.path).uri.pathSegments.last,
                  maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle:  Text('ویدئو به پرونده پیوست شده است.'),
                trailing: IconButton(
                  key: Key('property-remove-video-${video.id}'),
                  tooltip: 'حذف ویدئو',
                  onPressed: () => records.removePropertyVideo(widget.propertyId, video.id),
                  icon:  Icon(Icons.delete_outline_rounded),
                ),
              ),
             Text('در این مرحله افزودن و حذف ویدئو فعال است؛ پخش درون‌برنامه‌ای هنوز پیاده‌سازی نشده است.',
              style: TextStyle(color: HColors.muted, fontSize: 10, height: 1.6)),
          ],
           Text('رسانه‌ها فعلاً با مسیر محلی و در حافظه موقت نمونه نگه‌داری می‌شوند؛ ذخیره امن دائمی و بارگذاری سرور فعال نیست.',
            style: TextStyle(color: HColors.muted, fontSize: 10, height: 1.6)),
        ],
      ));
    },
  );
}

class OfferFormScreen extends StatefulWidget {
  const OfferFormScreen({super.key, required this.propertyId, this.existing});
  final int propertyId;
  final OfferRecord? existing;
  @override State<OfferFormScreen> createState() => _OfferFormScreenState();
}

class _OfferFormScreenState extends State<OfferFormScreen> {
  final formKey = GlobalKey<FormState>();
  late final price = TextEditingController(text: widget.existing?.price ?? '');
  late String deal = widget.existing?.deal ?? 'فروش';
  late String status = widget.existing?.status ?? 'فعال';

  List<String> get statuses => [
    ...(deal == 'فروش'
        ? ['فعال', 'متوقف', 'فروخته‌شده', 'ناموجود']
        : ['فعال', 'متوقف', 'اجاره‌رفته', 'ناموجود']),
    if (widget.existing?.status == 'بایگانی') 'بایگانی',
  ];

  @override
  void dispose() {
    price.dispose();
    super.dispose();
  }

  void save() {
    if (!formKey.currentState!.validate()) return;
    if (widget.existing == null) {
      DemoRecords.instance.addOffer(
        propertyId: widget.propertyId,
        deal: deal,
        price: price.text.trim(),
        status: status,
      );
    } else {
      DemoRecords.instance.updateOffer(widget.existing!.copyWith(
        deal: deal,
        price: price.text.trim(),
        status: status,
      ));
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.existing == null ? 'افزودن پیشنهاد معامله' : 'ویرایش پیشنهاد معامله')),
    body: Form(
      key: formKey,
      child: ListView(
        padding:  EdgeInsets.fromLTRB(18, 12, 18, 30),
        children: [
           Text(
            'این پیشنهاد مستقل از وضعیت و مشخصات خود ملک مدیریت می‌شود.',
            style: TextStyle(color: HColors.muted, fontSize: 12, height: 1.7),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            key: const Key('offer-deal'),
            initialValue: deal,
            decoration: const InputDecoration(labelText: 'نوع پیشنهاد'),
            items: const ['فروش', 'اجاره'].map((value) =>
              DropdownMenuItem(value: value, child: Text(value))).toList(),
            onChanged: (value) => setState(() {
              deal = value ?? deal;
              if (!statuses.contains(status)) status = 'فعال';
            }),
          ),
          const SizedBox(height: 12),
          TextFormField(
            key: const Key('offer-price'),
            controller: price,
            validator: (value) => value == null || value.trim().isEmpty ? 'شرایط مالی را وارد کنید.' : null,
            decoration: const InputDecoration(labelText: 'قیمت یا شرایط مالی (تومان)'),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            key: const Key('offer-status'),
            initialValue: status,
            decoration: const InputDecoration(labelText: 'وضعیت این پیشنهاد'),
            items: statuses.map((value) => DropdownMenuItem(
              value: value,
              enabled: value != 'بایگانی' || widget.existing?.status == 'بایگانی',
              child: Text(value),
            )).toList(),
            onChanged: (value) => setState(() => status = value ?? status),
          ),
          const SizedBox(height: 22),
          FilledButton.icon(
            key: const Key('offer-save'),
            onPressed: save,
            icon: const Icon(Icons.check_rounded),
            label: Text(widget.existing == null ? 'ثبت پیشنهاد' : 'ذخیره پیشنهاد'),
          ),
        ],
      ),
    ),
  );
}

class PersonDetailScreen extends StatelessWidget {
  const PersonDetailScreen({super.key, required this.id});
  final int id;
  @override Widget build(BuildContext context) => AnimatedBuilder(
    animation: DemoRecords.instance,
    builder: (context, _) {
      final matches = DemoRecords.instance.people.where((p) => p.id == id);
      if (matches.isEmpty) return const Scaffold(body: Center(child: Text('شخص پیدا نشد.')));
      final p = matches.first;
      return Scaffold(
        appBar: AppBar(title:  Text('پرونده شخص'), actions: [
          IconButton(tooltip: 'ویرایش شخص', onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => PersonFormScreen(existing: p))),
            icon:  Icon(Icons.edit_outlined)),
        ]),
        body: ListView(padding:  EdgeInsets.all(18), children: [
          CircleAvatar(radius: 38, backgroundColor: HColors.gold.withValues(alpha: .18),
            child:  Icon(Icons.person_outline_rounded, size: 38, color: HColors.gold)),
           SizedBox(height: 15),
          Text(p.name, textAlign: TextAlign.center, style:  TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
           SizedBox(height: 5),
          Text(p.roles.join(' و '), textAlign: TextAlign.center, style:  TextStyle(color: HColors.muted)),
           SizedBox(height: 18),
          _InfoCard(items: [('شماره تماس', p.phone), ('نقش‌ها', p.roles.join('، ')), ('محدوده موردنظر', p.areas)]),
          if (p.notes.isNotEmpty) ...[ SizedBox(height: 12), _InfoCard(items: [('یادداشت', p.notes)])],
           SizedBox(height: 14),
           Text('پرونده شخص نمونه است؛ سوابق تماس و ارتباطات هنوز متصل نیستند.', textAlign: TextAlign.center,
            style: TextStyle(color: HColors.muted, fontSize: 11)),
        ]),
      );
    });
}

List<(String, String)> _propertyDetailItems(PropertyRecord p) {
  final d = p.details;
  final items = <(String, String)>[];
  void add(String label, String value) { if (value.trim().isNotEmpty && value != 'نامشخص') items.add((label, value)); }
  if (d.buildingAge.isNotEmpty) add('سن بنا', '${d.buildingAge} سال');
  if (d.floor.isNotEmpty) add('طبقه', d.floor);
  if (d.unitCount.isNotEmpty) add('تعداد واحد', d.unitCount);
  if (d.bedrooms.isNotEmpty) add('اتاق خواب', d.bedrooms);
  add('پارکینگ', d.parking); add('آسانسور', d.elevator); add('انباری', d.storage);
  if (d.ceilingHeight.isNotEmpty) add('ارتفاع سقف اصلی', '${d.ceilingHeight} متر');
  if (d.usableCeilingHeight.isNotEmpty) add('ارتفاع مفید زیر سقف کاذب', '${d.usableCeilingHeight} متر');
  if (d.landArea.isNotEmpty) add('مساحت زمین', '${d.landArea} مترمربع');
  if (d.buildingArea.isNotEmpty) add('زیربنا', '${d.buildingArea} مترمربع');
  if (d.frontage.isNotEmpty) add('عرض بر', '${d.frontage} متر');
  if (d.doorwayWidth.isNotEmpty) add('عرض دهنه', '${d.doorwayWidth} متر');
  if (d.landLength.isNotEmpty) add('طول زمین', '${d.landLength} متر');
  if (d.landWidth.isNotEmpty) add('عرض زمین', '${d.landWidth} متر');
  if (d.floorCount.isNotEmpty) add('تعداد طبقات', d.floorCount);
  if (d.yardArea.isNotEmpty) add('مساحت حیاط', '${d.yardArea} مترمربع');
  add('کاربری', d.usage); add('سرقفلی', d.goodwill);
  if (d.rentalIncome.isNotEmpty) add('درآمد اجاره‌ای', d.rentalIncome);
  if (p.type == 'کلنگی' && d.participationIntent != 'نامشخص') add('تمایل به مشارکت', d.participationIntent);
  final linkedGuards = DemoRecords.instance.people.where((person) =>
    DemoRecords.instance.guardAssignmentsFor(person.id).any(
      (assignment) => assignment.propertyId == p.id && assignment.isCurrent,
    )).toList();
  final linkedGuardId = d.guardPersonId ?? (linkedGuards.isEmpty ? null : linkedGuards.first.id);
  if (linkedGuardId != null) {
    final guard = DemoRecords.instance.people.where((person) => person.id == linkedGuardId);
    if (guard.isNotEmpty) {
      final assignment = DemoRecords.instance.guardAssignmentsFor(linkedGuardId).where(
        (item) => item.propertyId == p.id && item.isCurrent,
      );
      final role = assignment.isEmpty ? d.guardRole : assignment.first.roleLabel;
      add(role, guard.first.phone.isEmpty ? guard.first.name : '${guard.first.name} · ${guard.first.phone}');
    }
  }
  add('زمان بازدید', d.viewingSchedule);
  add('شرایط هماهنگی بازدید', d.viewingNotes);
  return items;
}
class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.items});
  final List<(String, String)> items;
  @override Widget build(BuildContext context) => Card(child: Padding(padding: const EdgeInsets.all(16),
    child: Column(children: [
      for (var i = 0; i < items.length; i++) ...[
        if (i > 0)  Divider(height: 20),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 105, child: Text(items[i].$1, style:  TextStyle(color: HColors.muted, fontSize: 12))),
          Expanded(child: Text(items[i].$2, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
        ]),
      ],
    ])));
}

class PropertyFormScreen extends StatefulWidget {
  const PropertyFormScreen({super.key, this.existing, this.draft, this.saveDraftOnClose = false});
  final PropertyRecord? existing;
  final PropertyDraftRecord? draft;
  final bool saveDraftOnClose;
  @override State<PropertyFormScreen> createState() => _PropertyFormScreenState();
}
class _PropertyFormScreenState extends State<PropertyFormScreen> {
  final formKey = GlobalKey<FormState>();
  static const _draftStorage = FlutterSecureStorage();
  static const _draftStorageKey = 'hosseini.property.initial_draft.v1';
  bool _savingDraft = false;
  bool _savingProperty = false;
  bool _draftLoading = false;
  bool _allowInitialClose = false;
  bool _manualPricePerMeter = false;
  int step = 0;
  Set<int> ownerIds = {};
  final Map<int, TextEditingController> ownerShares = {};
  final ImagePicker _propertyImagePicker = ImagePicker();
  final List<String> pendingPhotoPaths = [];
  final List<String> pendingVideoPaths = [];
  int pendingCoverIndex = 0;
  bool pickingPhotos = false;
  bool pickingVideos = false;

  String _initial(String key, String fallback) => widget.draft?.values[key] ?? fallback;
  late final neighborhood = TextEditingController(text: _initial('neighborhood', widget.existing?.neighborhood ?? ''));
  late final ownerName = TextEditingController(text: _initial('ownerName', ''));
  late final ownerPhone = TextEditingController(text: _initial('ownerPhone', ''));
  late final guardName = TextEditingController(text: _initial('guardName', ''));
  late final guardPhone = TextEditingController(text: _initial('guardPhone', ''));
  late final address = TextEditingController(text: _initial('address', widget.existing?.address ?? ''));
  late final mapLink = TextEditingController(text: _initial('mapLink', widget.existing?.mapLink ?? ''));
  late final documentType = TextEditingController(text: _initial('documentType', widget.existing?.documentType ?? ''));
  late final size = TextEditingController(text: _initial('size', widget.existing?.size ?? ''));
  late final price = TextEditingController(text: _initial('price',
    widget.existing == null ? '' : (DemoRecords.instance.primaryOfferFor(widget.existing!.id)?.price ?? '')));
  late final saleTotalPrice = TextEditingController(text: _initial('saleTotalPrice', ''));
  late final salePricePerMeter = TextEditingController(text: _initial('salePricePerMeter', ''));
  late final rentDeposit = TextEditingController(text: _initial('rentDeposit', ''));
  late final rentMonthly = TextEditingController(text: _initial('rentMonthly', ''));
  final FocusNode _neighborhoodFocus = FocusNode();
  static final Set<String> _neighborhoodOptions = {
    'ونک','جردن','پارک‌وی','محمودیه','الهیه','زعفرانیه','فرشته','میرداماد','گاندی','ظفر',
  };
  late final notes = TextEditingController(text: _initial('notes', widget.existing?.notes ?? ''));
  late final buildingAge = TextEditingController(text: _initial('buildingAge', widget.existing?.details.buildingAge ?? ''));
  late final floor = TextEditingController(text: _initial('floor', widget.existing?.details.floor ?? ''));
  late final unitCount = TextEditingController(text: _initial('unitCount', widget.existing?.details.unitCount ?? ''));
  late final bedrooms = TextEditingController(text: _initial('bedrooms', widget.existing?.details.bedrooms ?? ''));
  late final parking = TextEditingController(text: _initial('parking', widget.existing?.details.parking ?? ''));
  late final elevator = TextEditingController(text: _initial('elevator', widget.existing?.details.elevator ?? ''));
  late final storage = TextEditingController(text: _initial('storage', widget.existing?.details.storage ?? ''));
  late final ceilingHeight = TextEditingController(text: _initial('ceilingHeight', widget.existing?.details.ceilingHeight ?? ''));
  late final usableCeilingHeight = TextEditingController(text: _initial('usableCeilingHeight', widget.existing?.details.usableCeilingHeight ?? ''));
  late final landArea = TextEditingController(text: _initial('landArea', widget.existing?.details.landArea ?? ''));
  late final buildingArea = TextEditingController(text: _initial('buildingArea', widget.existing?.details.buildingArea ?? ''));
  late final frontage = TextEditingController(text: _initial('frontage', widget.existing?.details.frontage ?? ''));
  late final doorwayWidth = TextEditingController(text: _initial('doorwayWidth', widget.existing?.details.doorwayWidth ?? ''));
  late final landLength = TextEditingController(text: _initial('landLength', widget.existing?.details.landLength ?? ''));
  late final landWidth = TextEditingController(text: _initial('landWidth', widget.existing?.details.landWidth ?? ''));
  late final floorCount = TextEditingController(text: _initial('floorCount', widget.existing?.details.floorCount ?? ''));
  late final yardArea = TextEditingController(text: _initial('yardArea', widget.existing?.details.yardArea ?? ''));
  late final usage = TextEditingController(text: _initial('usage', widget.existing?.details.usage ?? ''));
  late final goodwill = TextEditingController(text: _initial('goodwill', widget.existing?.details.goodwill ?? ''));
  late final rentalIncome = TextEditingController(text: _initial('rentalIncome', widget.existing?.details.rentalIncome ?? ''));
  late final viewingSchedule = TextEditingController(text: _initial('viewingSchedule', widget.existing?.details.viewingSchedule ?? ''));
  late final viewingNotes = TextEditingController(text: _initial('viewingNotes', widget.existing?.details.viewingNotes ?? ''));
  late String type = _initial('type', widget.existing == null ? '' : _normalizeType(widget.existing?.type));
  late String deal = _initial('deal', widget.existing == null ? 'فروش' : (DemoRecords.instance.primaryOfferFor(widget.existing!.id)?.deal ?? ''));
  late String status = _initial('status', widget.existing?.status ?? 'فعال');
  late String participationIntent = _initial('participationIntent', widget.existing?.details.participationIntent ?? 'نامشخص');
  String get _displayTitle => [type, deal].where((part) => part.trim().isNotEmpty).join(' ');
  String get _financialTerms {
    if (deal == 'فروش' && saleTotalPrice.text.trim().isNotEmpty && salePricePerMeter.text.trim().isNotEmpty) {
      return 'قیمت کل: ${formatPersianNumber(saleTotalPrice.text)} تومان · قیمت هر متر: ${formatPersianNumber(salePricePerMeter.text)} تومان';
    }
    if (deal == 'اجاره' && rentDeposit.text.trim().isNotEmpty && rentMonthly.text.trim().isNotEmpty) {
      return 'ودیعه: ${formatPersianNumber(rentDeposit.text)} تومان · اجاره ماهانه: ${formatPersianNumber(rentMonthly.text)} تومان';
    }
    return '';
  }

  int? _linkedGuardPersonId() {
    final propertyId = widget.existing?.id;
    if (propertyId == null) return null;
    if (widget.existing?.details.guardPersonId != null) return widget.existing!.details.guardPersonId;
    for (final person in DemoRecords.instance.people) {
      if (DemoRecords.instance.guardAssignmentsFor(person.id).any(
        (assignment) => assignment.propertyId == propertyId && assignment.isCurrent,
      )) return person.id;
    }
    return null;
  }

  String _linkedGuardRole() {
    final propertyId = widget.existing?.id;
    if (propertyId == null) return 'نگهبان';
    for (final person in DemoRecords.instance.people) {
      final assignments = DemoRecords.instance.guardAssignmentsFor(person.id).where(
        (assignment) => assignment.propertyId == propertyId && assignment.isCurrent,
      );
      if (assignments.isNotEmpty) return assignments.first.roleLabel;
    }
    return 'نگهبان';
  }

  late int? guardPersonId = int.tryParse(_initial('guardPersonId', _linkedGuardPersonId()?.toString() ?? ''));
  late String guardRole = _initial('guardRole', widget.existing?.details.guardRole ?? _linkedGuardRole());

  @override
  void initState() {
    super.initState();
    if (widget.existing == null && widget.draft == null) {
      _draftLoading = true;
      _restoreEncryptedDraft();
    }
    final savedOwners = widget.draft?.values['ownerIds'];
    if (savedOwners != null) {
      ownerIds = savedOwners.split(',').where((v) => v.isNotEmpty).map(int.parse).toSet();
    } else if (widget.existing != null) {
      ownerIds = DemoRecords.instance.ownersFor(widget.existing!.id).map((share) => share.personId).toSet();
    }
    for (final id in ownerIds) {
      final current = DemoRecords.instance.ownersFor(widget.existing?.id ?? -1)
          .where((share) => share.personId == id);
      ownerShares[id] = TextEditingController(
        text: widget.draft?.values['ownerShare_$id'] ??
          (current.isEmpty ? '' : current.first.percent.toString()),
      );
    }
    final savedPhotos = widget.draft?.values['photoPaths'];
    if (savedPhotos != null && savedPhotos.isNotEmpty) {
      pendingPhotoPaths.addAll(savedPhotos.split('\n').where((path) => path.isNotEmpty));
      pendingCoverIndex = int.tryParse(widget.draft?.values['pendingCoverIndex'] ?? '') ?? 0;
      if (pendingCoverIndex >= pendingPhotoPaths.length) pendingCoverIndex = 0;
    }
    final savedVideos = widget.draft?.values['videoPaths'];
    if (savedVideos != null && savedVideos.isNotEmpty) {
      pendingVideoPaths.addAll(savedVideos.split('\n').where((path) => path.isNotEmpty));
    }
  }

  Future<void> _pickNewPhotos() async {
    if (pickingPhotos) return;
    setState(() => pickingPhotos = true);
    try {
      final selected = await _propertyImagePicker.pickMultiImage(imageQuality: 88);
      if (mounted && selected.isNotEmpty) {
        setState(() {
          for (final image in selected) {
            if (!pendingPhotoPaths.contains(image.path)) pendingPhotoPaths.add(image.path);
          }
          if (pendingCoverIndex >= pendingPhotoPaths.length) pendingCoverIndex = 0;
        });
      }
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('انتخاب عکس انجام نشد: $error')),
      );
    } finally {
      if (mounted) setState(() => pickingPhotos = false);
    }
  }

  Future<void> _pickNewVideos() async {
    if (pickingVideos) return;
    setState(() => pickingVideos = true);
    try {
      final selected = await _propertyImagePicker.pickVideo(source: ImageSource.gallery);
      if (mounted && selected != null && !pendingVideoPaths.contains(selected.path)) {
        setState(() => pendingVideoPaths.add(selected.path));
      }
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('انتخاب ویدئو انجام نشد: $error')),
      );
    } finally {
      if (mounted) setState(() => pickingVideos = false);
    }
  }

  void _removePendingVideo(int index) {
    setState(() => pendingVideoPaths.removeAt(index));
  }

  void _removePendingPhoto(int index) {
    setState(() {
      pendingPhotoPaths.removeAt(index);
      if (pendingPhotoPaths.isEmpty) {
        pendingCoverIndex = 0;
      } else if (pendingCoverIndex == index) {
        pendingCoverIndex = 0;
      } else if (pendingCoverIndex > index) {
        pendingCoverIndex--;
      }
    });
  }

  Widget _newPropertyMediaFields() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
       Text('رسانه‌های ملک', style: TextStyle(fontWeight: FontWeight.w800)),
       Text('عکس کاور در کارت فایل و تصویر اصلی پرونده نمایش داده می‌شود.',
        style: TextStyle(color: HColors.muted, fontSize: 11)),
       SizedBox(height: 8),
      Wrap(spacing: 8, runSpacing: 4, children: [
        OutlinedButton.icon(
          key:  Key('property-add-new-photos'),
          onPressed: pickingPhotos ? null : _pickNewPhotos,
          icon: pickingPhotos
            ?  SizedBox(width: 17, height: 17, child: CircularProgressIndicator(strokeWidth: 2))
            :  Icon(Icons.add_photo_alternate_outlined),
          label:  Text('افزودن عکس'),
        ),
        OutlinedButton.icon(
          key:  Key('property-add-new-videos'),
          onPressed: pickingVideos ? null : _pickNewVideos,
          icon: pickingVideos
            ?  SizedBox(width: 17, height: 17, child: CircularProgressIndicator(strokeWidth: 2))
            :  Icon(Icons.video_call_outlined),
          label:  Text('افزودن ویدئو'),
        ),
      ]),
      if (pendingPhotoPaths.isNotEmpty)
        GridView.builder(
          key:  Key('property-new-media-grid'),
          shrinkWrap: true,
          physics:  NeverScrollableScrollPhysics(),
          itemCount: pendingPhotoPaths.length,
          gridDelegate:  SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3, crossAxisSpacing: 7, mainAxisSpacing: 7,
          ),
          itemBuilder: (context, index) => ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(fit: StackFit.expand, children: [
              Image.file(File(pendingPhotoPaths[index]), fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>  ColoredBox(
                  color: HColors.outline, child: Icon(Icons.image_not_supported_outlined),
                )),
              if (pendingCoverIndex == index)
                const Positioned(right: 4, bottom: 4, child: DecoratedBox(
                  decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.all(Radius.circular(7))),
                  child: Padding(padding: EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    child: Text('کاور', style: TextStyle(color: Colors.white, fontSize: 9))),
                )),
              Positioned(left: 2, top: 2, child: IconButton(
                tooltip: 'حذف عکس',
                visualDensity: VisualDensity.compact,
                style: IconButton.styleFrom(backgroundColor: Colors.black54, foregroundColor: Colors.white,
                  minimumSize: const Size(28, 28), maximumSize: const Size(28, 28)),
                onPressed: () => _removePendingPhoto(index),
                icon: const Icon(Icons.close_rounded, size: 15),
              )),
              if (pendingCoverIndex != index)
                Positioned(left: 2, bottom: 2, child: IconButton(
                  tooltip: 'انتخاب به‌عنوان کاور',
                  visualDensity: VisualDensity.compact,
                  style: IconButton.styleFrom(backgroundColor: Colors.black54, foregroundColor: Colors.white,
                    minimumSize: const Size(28, 28), maximumSize: const Size(28, 28)),
                  onPressed: () => setState(() => pendingCoverIndex = index),
                  icon: const Icon(Icons.photo_outlined, size: 15),
                )),
            ]),
          ),
        ),
      if (pendingVideoPaths.isNotEmpty) ...[
        const SizedBox(height: 10),
        const Text('ویدئوهای انتخاب‌شده', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
        for (var index = 0; index < pendingVideoPaths.length; index++)
          ListTile(
            key: Key('property-new-video-$index'),
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading:  Icon(Icons.videocam_outlined, color: HColors.teal),
            title: Text(File(pendingVideoPaths[index]).uri.pathSegments.last,
              maxLines: 1, overflow: TextOverflow.ellipsis),
            trailing: IconButton(
              tooltip: 'حذف ویدئو',
              onPressed: () => _removePendingVideo(index),
              icon:  Icon(Icons.delete_outline_rounded),
            ),
          ),
      ],
       SizedBox(height: 6),
       Text('رسانه‌ها تا زمان اتصال ذخیره‌سازی امن فقط در حافظه و مسیر موقت دستگاه نگه‌داری می‌شوند؛ پخش درون‌برنامه‌ای و بارگذاری سرور فعال نیست.',
        style: TextStyle(color: HColors.muted, fontSize: 10)),
    ],
  );

  static String _normalizeType(String? value) {
    if (value == 'آپارتمان مسکونی') return 'مسکونی';
    if (value == 'اداری/تجاری') return 'اداری';
    if (value == 'مستقلات/ویلا') return 'ویلایی';
    if (value == 'مستقلات') return 'مستغلات';
    if (value == 'کلنگی/مشارکت') return 'کلنگی';
    return propertyTypes.contains(value) ? value! : 'اداری';
  }
  bool get isOffice => type == 'اداری';
  bool get isResidential => type == 'مسکونی';
  bool get isCommercial => type == 'تجاری';
  bool get isEstate => type == 'مستغلات';
  bool get isVilla => type == 'ویلایی';
  bool get isLand => type == 'زمین';
  bool get isOld => type == 'کلنگی';

  @override
  void dispose() {
    _neighborhoodFocus.dispose();
    for (final c in [neighborhood, ownerName, ownerPhone, guardName, guardPhone, address, mapLink, documentType, size, price, saleTotalPrice, salePricePerMeter, rentDeposit, rentMonthly, notes, buildingAge, floor, unitCount,
      bedrooms, parking, elevator, storage, ceilingHeight, usableCeilingHeight, landArea,
      buildingArea, frontage, doorwayWidth, landLength, landWidth, floorCount, yardArea,
      usage, goodwill, rentalIncome, viewingSchedule, viewingNotes, ...ownerShares.values]) {
      c.dispose();
    }
    super.dispose();
  }

  String? requiredValue(String? v) => v == null || v.trim().isEmpty ? 'این فیلد الزامی است.' : null;
  String _normalizeDigits(String value) => value.trim()
      .replaceAll('۰','0').replaceAll('۱','1').replaceAll('۲','2').replaceAll('۳','3')
      .replaceAll('۴','4').replaceAll('۵','5').replaceAll('۶','6').replaceAll('۷','7')
      .replaceAll('۸','8').replaceAll('۹','9').replaceAll('٠','0').replaceAll('١','1')
      .replaceAll('٢','2').replaceAll('٣','3').replaceAll('٤','4').replaceAll('٥','5')
      .replaceAll('٦','6').replaceAll('٧','7').replaceAll('٨','8').replaceAll('٩','9')
      .replaceAll('٫','.').replaceAll('٬','').replaceAll(',','');
  String? positiveNumber(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    final n = parsePersianNumber(v);
    return n == null || n <= 0 ? 'عدد باید بزرگ‌تر از صفر باشد.' : null;
  }
  String? nonNegativeNumber(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    final n = parsePersianNumber(v);
    return n == null || n < 0 ? 'عدد نمی‌تواند منفی باشد.' : null;
  }
  String? requiredPositiveNumber(String? v) =>
      v == null || v.trim().isEmpty ? 'این فیلد الزامی است.' : positiveNumber(v);
  String? requiredNonNegativeNumber(String? v) =>
      v == null || v.trim().isEmpty ? 'این فیلد الزامی است.' : nonNegativeNumber(v);
  Widget _field(TextEditingController controller, String label, {Key? key, String? Function(String?)? validator, TextInputType? keyboardType, void Function(String)? onChanged}) =>
    Padding(padding: const EdgeInsets.only(top: 12), child: TextFormField(
      key: key, controller: controller, validator: validator, keyboardType: keyboardType, onChanged: onChanged,
      inputFormatters: keyboardType == null ? null : [
        FilteringTextInputFormatter.allow(RegExp(r'[0-9۰-۹٠-٩٬,٫.]')),
        const PersianThousandsInputFormatter(),
      ],
      decoration: InputDecoration(labelText: label)));
  Widget _moneyField(TextEditingController controller, String label, Key key, {bool allowZero = false}) =>
    Padding(
      padding:  EdgeInsets.only(top: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        TextFormField(
          key: key,
          controller: controller,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9۰-۹٠-٩٬,٫.]')),
             PersianThousandsInputFormatter(),
          ],
          validator: allowZero ? requiredNonNegativeNumber : requiredPositiveNumber,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(labelText: label),
        ),
        if (persianAmountInWords(controller.text).isNotEmpty)
          Padding(
            padding:  EdgeInsets.only(top: 5, right: 4),
            child: Text(persianAmountInWords(controller.text),
              style:  TextStyle(fontSize: 11, color: HColors.muted)),
          ),
      ]),
    );

  Future<void> _addNeighborhood() async {
    final controller = TextEditingController();
    final value = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('افزودن محله'),
        content: TextField(controller: controller, autofocus: true,
          decoration: const InputDecoration(labelText: 'نام محله جدید')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('انصراف')),
          FilledButton(onPressed: () {
            final clean = controller.text.trim();
            if (clean.isNotEmpty) Navigator.pop(dialogContext, clean);
          }, child: const Text('افزودن')),
        ],
      ),
    );
    controller.dispose();
    if (value == null || value.trim().isEmpty || !mounted) return;
    setState(() {
      _neighborhoodOptions.add(value.trim());
      neighborhood.text = value.trim();
    });
  }

  Widget _neighborhoodField() => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Row(children: [
      Expanded(child: RawAutocomplete<String>(
        textEditingController: neighborhood,
        focusNode: _neighborhoodFocus,
        optionsBuilder: (value) {
          final query = value.text.trim();
          if (query.isEmpty) return _neighborhoodOptions.toList()..sort();
          return _neighborhoodOptions.where((item) => item.contains(query)).toList()..sort();
        },
        fieldViewBuilder: (context, controller, focusNode, onSubmitted) => TextFormField(
          key:  Key('property-neighborhood'),
          controller: controller,
          focusNode: focusNode,
          validator: (value) => value == null || value.trim().isEmpty ? 'محله را وارد کنید.' : null,
          decoration:  InputDecoration(labelText: 'محله', hintText: 'انتخاب یا تایپ محله'),
          onFieldSubmitted: (_) => onSubmitted(),
        ),
        optionsViewBuilder: (context, onSelected, options) => Align(
          alignment: Alignment.topRight,
          child: Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(12),
            child: ConstrainedBox(
              constraints:  BoxConstraints(maxHeight: 220, maxWidth: 360),
              child: ListView(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                children: options.map((option) => ListTile(
                  dense: true,
                  title: Text(option),
                  onTap: () => onSelected(option),
                )).toList(),
              ),
            ),
          ),
        ),
        onSelected: (value) => neighborhood.text = value,
      )),
      IconButton(
        key:  Key('property-add-neighborhood'),
        tooltip: 'افزودن محله جدید',
        onPressed: _addNeighborhood,
        icon:  Icon(Icons.add_circle_outline_rounded, color: HColors.teal),
      ),
    ]),
  );

  Widget _choice(String label, String value, List<String> options, ValueChanged<String?> onChanged,
      {Key? key, bool required = false}) =>
    Padding(padding: const EdgeInsets.only(top: 12), child: DropdownButtonFormField<String>(
      key: key,
      initialValue: value.isEmpty ? null : value,
      validator: required ? (v) => v == null ? 'این فیلد الزامی است.' : null : null,
      decoration: InputDecoration(labelText: label, hintText: value.isEmpty ? 'انتخاب کنید' : null),
      items: options.map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
      onChanged: onChanged));

  List<Widget> _specificFields() {
    final fields = <Widget>[];
    if (isOffice) {
      fields.addAll([
        const Padding(padding: EdgeInsets.only(top: 22), child: Text('مشخصات ملک اداری', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
        _field(buildingAge, 'سن بنا (سال)', validator: nonNegativeNumber, keyboardType: TextInputType.number),
        _field(floor, 'طبقه', keyboardType: TextInputType.number),
        _choice('پارکینگ', parking.text.isEmpty ? 'نامشخص' : parking.text, ['نامشخص','دارد','ندارد'], (v) { parking.text = v ?? 'نامشخص'; setState(() {}); }),
        _choice('آسانسور', elevator.text.isEmpty ? 'نامشخص' : elevator.text, ['نامشخص','دارد','ندارد'], (v) { elevator.text = v ?? 'نامشخص'; setState(() {}); }),
      ]);
    } else if (isResidential) {
      fields.addAll([
        const Padding(padding: EdgeInsets.only(top: 22), child: Text('مشخصات ملک مسکونی', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
        _field(buildingAge, 'سن بنا (سال)', validator: nonNegativeNumber, keyboardType: TextInputType.number),
        _field(floor, 'طبقه', keyboardType: TextInputType.number),
        _field(bedrooms, 'تعداد اتاق', validator: nonNegativeNumber, keyboardType: TextInputType.number),
        _choice('پارکینگ', parking.text.isEmpty ? 'نامشخص' : parking.text, ['نامشخص','دارد','ندارد'], (v) { parking.text = v ?? 'نامشخص'; setState(() {}); }),
        _choice('آسانسور', elevator.text.isEmpty ? 'نامشخص' : elevator.text, ['نامشخص','دارد','ندارد'], (v) { elevator.text = v ?? 'نامشخص'; setState(() {}); }),
        _choice('انباری', storage.text.isEmpty ? 'نامشخص' : storage.text, ['نامشخص','دارد','ندارد'], (v) { storage.text = v ?? 'نامشخص'; setState(() {}); }),
      ]);
    } else if (isCommercial) {
      fields.addAll([
        const Padding(padding: EdgeInsets.only(top: 22), child: Text('مشخصات ملک تجاری', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
        _field(usage, 'نوع کاربری'),
        _field(goodwill, 'وضعیت یا مبلغ سرقفلی'),
        _field(frontage, 'عرض بر (متر)', validator: positiveNumber, keyboardType: const TextInputType.numberWithOptions(decimal: true)),
        _field(doorwayWidth, 'عرض دهنه (متر)', validator: positiveNumber, keyboardType: const TextInputType.numberWithOptions(decimal: true)),
        _field(ceilingHeight, 'ارتفاع سقف اصلی (متر)', validator: positiveNumber, keyboardType: const TextInputType.numberWithOptions(decimal: true)),
        _field(usableCeilingHeight, 'ارتفاع مفید زیر سقف کاذب (متر)', validator: positiveNumber, keyboardType: const TextInputType.numberWithOptions(decimal: true)),
      ]);
    } else if (isEstate) {
      fields.addAll([
        const Padding(padding: EdgeInsets.only(top: 22), child: Text('مشخصات مستغلات', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
        _field(unitCount, 'تعداد واحدها', validator: positiveNumber, keyboardType: TextInputType.number),
        _field(buildingArea, 'مجموع زیربنا (مترمربع)', validator: positiveNumber, keyboardType: TextInputType.number),
        _field(rentalIncome, 'درآمد اجاره‌ای فعلی'),
      ]);
    } else if (isVilla) {
      fields.addAll([
        const Padding(padding: EdgeInsets.only(top: 22), child: Text('مشخصات خانه و ویلا', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
        _field(landArea, 'مساحت زمین (مترمربع)', validator: positiveNumber, keyboardType: TextInputType.number),
        _field(buildingArea, 'زیربنا (مترمربع)', validator: positiveNumber, keyboardType: TextInputType.number),
        _field(floorCount, 'تعداد طبقات', validator: positiveNumber, keyboardType: TextInputType.number),
        _field(yardArea, 'مساحت حیاط (مترمربع)', validator: positiveNumber, keyboardType: TextInputType.number),
        _choice('پارکینگ', parking.text.isEmpty ? 'نامشخص' : parking.text, ['نامشخص','دارد','ندارد'], (v) { parking.text = v ?? 'نامشخص'; setState(() {}); }),
      ]);
    } else if (isLand) {
      fields.addAll([
        const Padding(padding: EdgeInsets.only(top: 22), child: Text('مشخصات زمین', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
        _field(landArea, 'مساحت زمین (مترمربع)', validator: requiredPositiveNumber, keyboardType: TextInputType.number),
        _field(frontage, 'عرض بر (متر)', validator: positiveNumber, keyboardType: const TextInputType.numberWithOptions(decimal: true)),
        _field(landLength, 'طول زمین (متر)', validator: positiveNumber, keyboardType: const TextInputType.numberWithOptions(decimal: true)),
        _field(landWidth, 'عرض زمین (متر)', validator: positiveNumber, keyboardType: const TextInputType.numberWithOptions(decimal: true)),
        _field(usage, 'کاربری زمین'),
      ]);
    } else if (isOld) {
      fields.addAll([
         Padding(padding: EdgeInsets.only(top: 22), child: Text('مشخصات ملک کلنگی', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
        _field(landArea, 'مساحت زمین (مترمربع)', validator: requiredPositiveNumber, keyboardType: TextInputType.number),
        _field(buildingArea, 'زیربنای موجود (مترمربع)', validator: positiveNumber, keyboardType: TextInputType.number),
        _field(frontage, 'عرض بر (متر)', validator: requiredPositiveNumber, keyboardType:  TextInputType.numberWithOptions(decimal: true)),
        _field(landLength, 'طول زمین (متر)', validator: positiveNumber, keyboardType:  TextInputType.numberWithOptions(decimal: true)),
        _field(landWidth, 'عرض زمین (متر)', validator: positiveNumber, keyboardType:  TextInputType.numberWithOptions(decimal: true)),
        _field(floorCount, 'تعداد طبقات موجود', validator: positiveNumber, keyboardType: TextInputType.number),
        _field(buildingAge, 'سن بنای موجود (سال)', validator: nonNegativeNumber, keyboardType: TextInputType.number),
        _choice('تمایل مالک به مشارکت', participationIntent, ['نامشخص','دارد','ندارد'], (v) => setState(() => participationIntent = v ?? 'نامشخص')),
         Padding(padding: EdgeInsets.only(top: 8), child: Text('کلنگی بودن ملک به‌معنی تمایل مالک به مشارکت نیست؛ این موضوع مستقل و صریح ثبت می‌شود.', style: TextStyle(color: HColors.muted, fontSize: 11))),
      ]);
    }
    return fields;
  }


  List<Widget> _ownerFields() {
    final owners = DemoRecords.instance.people.where((person) => person.roles.contains('مالک')).toList();
    return [
       SizedBox(height: 8),
       Text('مالکین پرونده', style: TextStyle(fontWeight: FontWeight.w800)),
       Text('هر مالک باید جداگانه انتخاب شود؛ مجموع سهم‌ها نباید از ۱۰۰٪ بیشتر شود.',
        style: TextStyle(color: HColors.muted, fontSize: 11)),
      if (owners.isEmpty)
        const Padding(padding: EdgeInsets.only(top: 8), child: Text('برای افزودن مالک، ابتدا شخصی با نقش مالک در بخش اشخاص ثبت کنید.')),
      Wrap(spacing: 7, runSpacing: 4, children: [
        for (final person in owners)
          FilterChip(
            key: Key('property-owner-${person.id}'),
            label: Text(person.name),
            selected: ownerIds.contains(person.id),
            onSelected: (selected) => setState(() {
              if (selected) {
                ownerIds.add(person.id);
                ownerShares[person.id] = TextEditingController(text: ownerIds.length == 1 ? '100' : '');
              } else {
                ownerIds.remove(person.id);
                ownerShares.remove(person.id)?.dispose();
              }
            }),
          ),
      ]),
      for (final person in owners.where((person) => ownerIds.contains(person.id)))
        _field(ownerShares[person.id]!, 'سهم ${person.name} (درصد)',
          key: Key('property-owner-share-${person.id}'),
          keyboardType: TextInputType.number,
          validator: (value) {
            if (value == null || value.trim().isEmpty) return 'درصد سهم را وارد کنید.';
            final parsed = int.tryParse(_normalizeDigits(value));
            if (parsed == null || parsed < 1 || parsed > 100) return 'سهم باید عدد صحیح بین ۱ تا ۱۰۰ باشد.';
            return null;
          }),
    ];
  }

  List<Widget> _stepFields() {
    switch (step) {
      case 0:
        return [
           Text('مرحله ۱ از ۶ · دسته‌بندی و نوع معامله', style: TextStyle(fontWeight: FontWeight.w800)),
           Padding(
            padding: EdgeInsets.only(top: 10),
            child: Text('عنوان پرونده به‌صورت خودکار از نوع ملک و نوع معامله ساخته می‌شود.',
              style: TextStyle(color: HColors.muted, fontSize: 11)),
          ),
          if (_displayTitle.isNotEmpty)
            Padding(padding: const EdgeInsets.only(top: 6),
              child: Text('عنوان نمایشی: $_displayTitle', style: const TextStyle(fontWeight: FontWeight.w800))),
          _choice('دسته‌بندی نوع ملک', type, propertyTypes, (v) => setState(() => type = v ?? ''),
            key: const Key('property-type'), required: true),
          if (widget.existing == null)
            _choice('نوع معامله', deal, ['فروش','اجاره'], (v) => setState(() => deal = v ?? ''),
              key: const Key('property-deal'), required: true),
        ];
      case 1:
        return [
          const Text('مرحله ۲ از ۶ · موقعیت ملک', style: TextStyle(fontWeight: FontWeight.w800)),
          _neighborhoodField(),
          _field(size, 'متراژ اصلی (مترمربع)', key: const Key('property-size'),
            keyboardType: TextInputType.number, validator: positiveNumber),
        ];
      case 2:
        return [
          const Text('مرحله ۳ از ۶ · مشخصات اختصاصی دسته‌بندی', style: TextStyle(fontWeight: FontWeight.w800)),
          ..._specificFields(),
        ];
      case 3:
        return [
          const Text('مرحله ۴ از ۶ · قیمت و شرایط مالی', style: TextStyle(fontWeight: FontWeight.w800)),
          if (widget.existing == null && deal == 'فروش') ...[
            _moneyField(saleTotalPrice, 'قیمت کل (تومان)', const Key('property-sale-total')),
            _moneyField(salePricePerMeter, 'قیمت هر متر (تومان)', const Key('property-sale-per-meter')),
          ] else if (widget.existing == null && deal == 'اجاره') ...[
            _moneyField(rentDeposit, 'ودیعه (تومان)', const Key('property-rent-deposit'), allowZero: true),
            _moneyField(rentMonthly, 'اجاره ماهانه (تومان)', const Key('property-rent-monthly')),
          ] else if (widget.existing == null)
            const Padding(padding: EdgeInsets.only(top: 10), child: Text('ابتدا نوع معامله را انتخاب کنید.'))
          else
            const Padding(padding: EdgeInsets.only(top: 10), child: Text('پیشنهادهای فروش و اجاره در پرونده ملک، جداگانه و مستقل مدیریت می‌شوند.')),
          _choice('وضعیت پرونده', status, ['فعال','متوقف','فروخته‌شده','اجاره‌رفته','ناموجود','بایگانی'],
            (v) => setState(() => status = v ?? status)),
        ];
      case 4:
        final guards = DemoRecords.instance.people.where((person) =>
          person.roles.contains('نگهبان/سرایدار')).toList();
        return [
          const Text('مرحله ۵ از ۶ · مالکین، نگهبان و شرایط بازدید', style: TextStyle(fontWeight: FontWeight.w800)),
          ..._ownerFields(),
          const SizedBox(height: 18),
          DropdownButtonFormField<int>(
            key: const Key('property-guard-person'),
            initialValue: guardPersonId ?? -1,
            decoration: const InputDecoration(labelText: 'نگهبان یا سرایدار مرتبط'),
            items: [
              const DropdownMenuItem(value: -1, child: Text('ثبت نشده')),
              ...guards.map((person) => DropdownMenuItem(value: person.id,
                child: Text('${person.name} · ${person.phone}'))),
            ],
            onChanged: (value) => setState(() => guardPersonId = value == null || value == -1 ? null : value),
          ),
          DropdownButtonFormField<String>(
            key: const Key('property-guard-role'),
            initialValue: guardRole,
            decoration: const InputDecoration(labelText: 'نوع ارتباط'),
            items: const ['نگهبان','سرایدار'].map((value) =>
              DropdownMenuItem(value: value, child: Text(value))).toList(),
            onChanged: (value) => setState(() => guardRole = value ?? guardRole),
          ),
          _field(viewingSchedule, 'زمان یا برنامهٔ امکان بازدید', key: const Key('property-viewing-schedule')),
          Padding(padding: const EdgeInsets.only(top: 12), child: TextFormField(
            key: const Key('property-viewing-notes'),
            controller: viewingNotes, minLines: 2, maxLines: 4,
            decoration: const InputDecoration(labelText: 'شرایط هماهنگی و توضیحات بازدید'),
          )),
        ];
      default:
        return [
          const Text('مرحله ۶ از ۶ · عکس‌ها، توضیحات و بازبینی نهایی', style: TextStyle(fontWeight: FontWeight.w800)),
          TextFormField(controller: notes, minLines: 3, maxLines: 5,
            decoration: const InputDecoration(labelText: 'توضیحات تکمیلی (اختیاری)', alignLabelWithHint: true)),
          if (widget.existing != null) ...[
            const SizedBox(height: 16),
            _PropertyMediaSection(propertyId: widget.existing!.id),
          ] else ...[
            const SizedBox(height: 16),
            _newPropertyMediaFields(),
          ],
          const SizedBox(height: 14),
          _InfoCard(items: [
            ('عنوان نمایشی', _displayTitle.isEmpty ? 'پس از انتخاب نوع ملک و معامله ساخته می‌شود' : _displayTitle),
            ('دسته‌بندی', type.isEmpty ? 'ثبت نشده' : type),
            ('محله', neighborhood.text.trim().isEmpty ? 'ثبت نشده' : neighborhood.text.trim()),
            ('متراژ', size.text.trim().isEmpty ? 'ثبت نشده' : '${size.text.trim()} متر'),
            ('معامله', widget.existing == null ? (deal.isEmpty ? 'ثبت نشده' : deal) : 'پیشنهادهای مستقل'),
            if (widget.existing == null) ('شرایط مالی', _financialTerms.isEmpty ? 'ثبت نشده' : _financialTerms),
            ('مالکین', '${ownerIds.length} مالک انتخاب‌شده'),
            ('شرایط بازدید', viewingSchedule.text.trim().isEmpty ? 'ثبت نشده' : viewingSchedule.text.trim()),
          ]),
        ];
    }
  }

  Map<String, String> _draftValues() {
    final values = <String, String>{
      'title': _displayTitle, 'neighborhood': neighborhood.text, 'size': size.text,
      'price': price.text, 'saleTotalPrice': saleTotalPrice.text,
      'salePricePerMeter': salePricePerMeter.text, 'rentDeposit': rentDeposit.text,
      'rentMonthly': rentMonthly.text, 'notes': notes.text, 'type': type, 'deal': deal,
      'status': status, 'participationIntent': participationIntent,
      'buildingAge': buildingAge.text, 'floor': floor.text, 'unitCount': unitCount.text,
      'bedrooms': bedrooms.text, 'parking': parking.text, 'elevator': elevator.text,
      'storage': storage.text, 'ceilingHeight': ceilingHeight.text,
      'usableCeilingHeight': usableCeilingHeight.text, 'landArea': landArea.text,
      'buildingArea': buildingArea.text, 'frontage': frontage.text, 'doorwayWidth': doorwayWidth.text,
      'landLength': landLength.text, 'landWidth': landWidth.text, 'floorCount': floorCount.text,
      'yardArea': yardArea.text, 'usage': usage.text, 'goodwill': goodwill.text,
      'rentalIncome': rentalIncome.text, 'viewingSchedule': viewingSchedule.text,
      'viewingNotes': viewingNotes.text, 'guardPersonId': guardPersonId?.toString() ?? '',
      'guardRole': guardRole, 'ownerIds': ownerIds.join(','),
      'photoPaths': pendingPhotoPaths.join('\n'), 'pendingCoverIndex': pendingCoverIndex.toString(),
      'videoPaths': pendingVideoPaths.join('\n'),
    };
    for (final entry in ownerShares.entries) {
      values['ownerShare_${entry.key}'] = entry.value.text;
    }
    return values;
  }

  Future<void> _confirmInitialClose() async {
    if (_savingDraft || _savingProperty) return;
    final choice = await showDialog<String>(context: context, builder: (dialogContext) => AlertDialog(
      title: const Text('بستن فرم ثبت ملک؟'),
      content: const Text('اطلاعات واردشده را چه کار کنیم؟'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext, 'continue'), child: const Text('ادامه ویرایش')),
        TextButton(onPressed: () => Navigator.pop(dialogContext, 'save'), child: const Text('ذخیره به‌عنوان پیش‌نویس')),
        TextButton(onPressed: () => Navigator.pop(dialogContext, 'discard'), child: const Text('دور ریختن اطلاعات')),
      ],
    ));
    if (!mounted || choice == null || choice == 'continue') return;
    if (choice == 'save') { await saveDraft(); return; }
    await _draftStorage.delete(key: _draftStorageKey);
    if (mounted) { _allowInitialClose = true; Navigator.pop(context); }
  }

  Future<void> _restoreEncryptedDraft() async {
    try {
      final raw = await _draftStorage.read(key: _draftStorageKey);
      if (!mounted || raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      if (decoded['values'] is! Map) return;
      final values = (decoded['values'] as Map).map((key, value) => MapEntry(key.toString(), value.toString()));
      setState(() {
        neighborhood.text = values['neighborhood'] ?? '';
        size.text = values['size'] ?? '';
        ownerName.text = values['ownerName'] ?? '';
        ownerPhone.text = values['ownerPhone'] ?? '';
        guardName.text = values['guardName'] ?? '';
        guardPhone.text = values['guardPhone'] ?? '';
        address.text = values['address'] ?? '';
        mapLink.text = values['mapLink'] ?? '';
        documentType.text = values['documentType'] ?? '';
        notes.text = values['notes'] ?? '';
        saleTotalPrice.text = values['saleTotalPrice'] ?? '';
        salePricePerMeter.text = values['salePricePerMeter'] ?? '';
        rentDeposit.text = values['rentDeposit'] ?? '';
        rentMonthly.text = values['rentMonthly'] ?? '';
        type = values['type'] ?? type;
        deal = values['deal'] ?? deal;
        guardRole = values['guardRole'] ?? guardRole;
        _manualPricePerMeter = values['manualPricePerMeter'] == 'true';
      });
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('بازیابی پیش‌نویس امن انجام نشد.')));
    } finally { if (mounted) setState(() => _draftLoading = false); }
  }

  Future<void> saveDraft() async {
    if (widget.existing != null || _savingDraft || _savingProperty) return;
    final hasMeaningfulInput = [
      type, neighborhood.text, size.text, notes.text, ownerName.text, ownerPhone.text,
      guardName.text, guardPhone.text, address.text, mapLink.text, documentType.text,
      saleTotalPrice.text, salePricePerMeter.text,
      rentDeposit.text, rentMonthly.text, buildingAge.text, floor.text,
      unitCount.text, bedrooms.text, parking.text, elevator.text,
      storage.text, ceilingHeight.text, usableCeilingHeight.text,
      landArea.text, buildingArea.text, frontage.text, doorwayWidth.text,
      landLength.text, landWidth.text, floorCount.text, yardArea.text,
      usage.text, goodwill.text, rentalIncome.text, viewingSchedule.text,
      viewingNotes.text,
    ].any((value) => value.trim().isNotEmpty) ||
      ownerIds.isNotEmpty || pendingPhotoPaths.isNotEmpty || pendingVideoPaths.isNotEmpty;
    if (!hasMeaningfulInput) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('پیش‌نویس خالی ثبت نمی‌شود؛ ابتدا حداقل یک مشخصه وارد کنید.'),
      ));
      return;
    }
    setState(() => _savingDraft = true);
    try {
      final values = _draftValues();
      values.addAll({'ownerName': ownerName.text, 'ownerPhone': ownerPhone.text,
        'guardName': guardName.text, 'guardPhone': guardPhone.text, 'address': address.text,
        'mapLink': mapLink.text, 'documentType': documentType.text,
        'guardRole': guardRole, 'manualPricePerMeter': _manualPricePerMeter.toString()});
      await _draftStorage.write(key: _draftStorageKey, value: jsonEncode({'values': values, 'updatedAt': DateTime.now().toUtc().toIso8601String()}));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('پیش‌نویس به‌صورت رمزگذاری‌شده ذخیره شد.')));
      Navigator.pop(context);
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ذخیرهٔ امن پیش‌نویس انجام نشد؛ اطلاعات در فرم باقی مانده‌اند.')));
    } finally { if (mounted) setState(() => _savingDraft = false); }
  }

  void _nextStep() {
    if (step <= 4 && !(formKey.currentState?.validate() ?? true)) return;
    setState(() => step = step < 5 ? step + 1 : 5);
  }

  void _showStepError(String message, int targetStep) {
    setState(() => step = targetStep);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) formKey.currentState?.validate();
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  void save() {
    if (type.isEmpty) { _showStepError('دسته‌بندی ملک را انتخاب کنید.', 0); return; }
    if (neighborhood.text.trim().isEmpty || positiveNumber(size.text) != null || size.text.trim().isEmpty) {
      _showStepError('محله و متراژ معتبر را وارد کنید.', 1); return;
    }
    if (widget.existing == null && deal.isEmpty) {
      _showStepError('نوع معامله را انتخاب کنید.', 0); return;
    }
    if (widget.existing == null) {
      final financialValid = deal == 'فروش'
        ? positiveNumber(saleTotalPrice.text) == null && positiveNumber(salePricePerMeter.text) == null
        : deal == 'اجاره'
          ? nonNegativeNumber(rentDeposit.text) == null && positiveNumber(rentMonthly.text) == null
          : false;
      if (!financialValid) {
        _showStepError('تمام فیلدهای مالی را با مقدار معتبر تکمیل کنید.', 3); return;
      }
    }
    final shares = <OwnershipShare>[];
    for (final id in ownerIds) {
      final raw = ownerShares[id]?.text ?? '';
      final percent = int.tryParse(_normalizeDigits(raw));
      if (percent == null || percent < 1 || percent > 100) {
        _showStepError('درصد سهم هر مالک باید عدد صحیح بین ۱ تا ۱۰۰ باشد.', 4); return;
      }
      shares.add(OwnershipShare(personId: id, percent: percent));
    }
    if (shares.fold<int>(0, (sum, share) => sum + share.percent) > 100) {
      _showStepError('مجموع سهم مالکیت نمی‌تواند بیشتر از ۱۰۰٪ باشد.', 4); return;
    }

    final old = widget.existing;
    final details = PropertyDetails(
      buildingAge: (isOffice || isResidential || isOld) ? buildingAge.text.trim() : '',
      floor: (isOffice || isResidential) ? floor.text.trim() : '',
      unitCount: isEstate ? unitCount.text.trim() : '',
      bedrooms: isResidential ? bedrooms.text.trim() : '',
      parking: (isResidential || isOffice || isVilla) ? parking.text.trim() : '',
      elevator: (isResidential || isOffice) ? elevator.text.trim() : '',
      storage: isResidential ? storage.text.trim() : '',
      ceilingHeight: isCommercial ? ceilingHeight.text.trim() : '',
      usableCeilingHeight: isCommercial ? usableCeilingHeight.text.trim() : '',
      landArea: (isVilla || isLand || isOld) ? landArea.text.trim() : '',
      buildingArea: (isEstate || isVilla || isOld) ? buildingArea.text.trim() : '',
      frontage: (isCommercial || isLand || isOld) ? frontage.text.trim() : '',
      doorwayWidth: isCommercial ? doorwayWidth.text.trim() : '',
      landLength: (isLand || isOld) ? landLength.text.trim() : '',
      landWidth: (isLand || isOld) ? landWidth.text.trim() : '',
      floorCount: (isVilla || isOld) ? floorCount.text.trim() : '',
      yardArea: isVilla ? yardArea.text.trim() : '',
      usage: (isCommercial || isLand) ? usage.text.trim() : '',
      goodwill: isCommercial ? goodwill.text.trim() : '',
      rentalIncome: isEstate ? rentalIncome.text.trim() : '',
      participationIntent: isOld ? participationIntent : 'نامشخص',
      guardPersonId: guardPersonId, guardRole: guardRole,
      viewingSchedule: viewingSchedule.text.trim(), viewingNotes: viewingNotes.text.trim(),
    );
    final value = PropertyRecord(id: old?.id ?? 0, title: _displayTitle, type: type,
      neighborhood: neighborhood.text.trim(), size: size.text.trim(),
      status: status, notes: notes.text.trim(), details: details,
      verificationStatus: old?.verificationStatus ?? 'تأییدنشده',
      lastReviewedAt: old?.lastReviewedAt, lastVisitedAt: old?.lastVisitedAt);
    if (old == null) {
      DemoRecords.instance.addProperty(value, deal: deal, price: _financialTerms);
    } else {
      DemoRecords.instance.updateProperty(value);
    }
    final savedId = old?.id ?? DemoRecords.instance.properties.first.id;
    if (old == null && pendingPhotoPaths.isNotEmpty) {
      DemoRecords.instance.addPropertyMedia(savedId, pendingPhotoPaths);
      final savedPhotos = DemoRecords.instance.mediaFor(savedId);
      if (pendingCoverIndex >= 0 && pendingCoverIndex < savedPhotos.length) {
        DemoRecords.instance.setCoverMedia(savedId, savedPhotos[pendingCoverIndex].id);
      }
    }
    if (old == null && pendingVideoPaths.isNotEmpty) {
      DemoRecords.instance.addPropertyVideos(savedId, pendingVideoPaths);
    }
    DemoRecords.instance.setOwnerShares(savedId, shares);
    DemoRecords.instance.setPropertyGuard(savedId, guardPersonId, roleLabel: guardRole);
    if (widget.draft != null) DemoRecords.instance.removePropertyDraft(widget.draft!.id);
    Navigator.pop(context);
  }

  Widget _buildInitialForm() {
    final isSale = deal == 'فروش';
    final showDocumentType = type == 'اداری' || type == 'مسکونی';
    Widget section(String title) => Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 8),
      child: Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
    );
    if (_draftLoading) return const Center(child: CircularProgressIndicator());
    return Form(key: formKey, child: ListView(
      key: const Key('property-form-scroll'),
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 30),
      children: [
        _choice('نوع معامله', deal, const ['فروش','اجاره'],
          (v) => setState(() => deal = v ?? ''), key: const Key('property-deal'), required: true),
        const SizedBox(height: 12),
        _choice('نوع ملک', type, propertyTypes,
          (v) => setState(() => type = v ?? ''), key: const Key('property-type'), required: true),
        section('اطلاعات مالک'),
        _field(ownerName, 'نام مالک', key: const Key('property-owner-name')),
        _field(ownerPhone, 'شماره تماس مالک', key: const Key('property-owner-phone'), keyboardType: TextInputType.phone),
        section('موقعیت ملک'),
        _neighborhoodField(),
        _field(address, 'آدرس دقیق', key: const Key('property-address')),
        _field(mapLink, 'لوکیشن یا لینک نقشه', key: const Key('property-map-link'), keyboardType: TextInputType.url),
        if (showDocumentType) ...[
          section('نوع سند'),
          _choice('نوع سند', documentType.text, const ['اداری','مسکونی'],
            (v) { setState(() => documentType.text = v ?? ''); },
            key: const Key('property-document-type')),
        ],
        section('اطلاعات نگهبان یا سرایدار'),
        _choice('نوع ارتباط', guardRole, const ['نگهبان','سرایدار'], (v) => setState(() => guardRole = v ?? guardRole), key: const Key('property-guard-role')),
        _field(guardName, 'نام نگهبان یا سرایدار', key: const Key('property-guard-name')),
        _field(guardPhone, 'شماره تماس نگهبان یا سرایدار', key: const Key('property-guard-phone'), keyboardType: TextInputType.phone),
        section('متراژ و شرایط مالی'),
        _field(size, 'متراژ (مترمربع)', key: const Key('property-size'), keyboardType: TextInputType.number, validator: positiveNumber, onChanged: (_) {
          if (_manualPricePerMeter || deal != 'فروش') return;
          final area = double.tryParse(_normalizeDigits(size.text).replaceAll(',', ''));
          final total = double.tryParse(_normalizeDigits(saleTotalPrice.text).replaceAll(',', ''));
          if (area != null && area > 0 && total != null) salePricePerMeter.text = (total / area).round().toString();
        }),
        if (isSale) ...[
          _field(saleTotalPrice, 'قیمت کل (تومان)', key: const Key('property-sale-total'), keyboardType: TextInputType.number,
            validator: positiveNumber, onChanged: (_) {
              if (_manualPricePerMeter) return;
              final area = double.tryParse(_normalizeDigits(size.text).replaceAll(',', ''));
              final total = double.tryParse(_normalizeDigits(saleTotalPrice.text).replaceAll(',', ''));
              if (area != null && area > 0 && total != null) {
                salePricePerMeter.text = (total / area).round().toString();
              }
            }),
          _field(salePricePerMeter, 'قیمت هر متر (تومان)', key: const Key('property-sale-per-meter'), keyboardType: TextInputType.number,
            validator: positiveNumber, onChanged: (_) => _manualPricePerMeter = true),
        ] else ...[
          _field(rentDeposit, 'ودیعه (تومان)', key: const Key('property-rent-deposit'), keyboardType: TextInputType.number, validator: nonNegativeNumber),
          _field(rentMonthly, 'اجاره ماهانه (تومان)', key: const Key('property-rent-monthly'), keyboardType: TextInputType.number, validator: positiveNumber),
        ],
        section('یادداشت'),
        TextFormField(controller: notes, key: const Key('property-notes'), minLines: 2, maxLines: 4,
          decoration: const InputDecoration(labelText: 'یادداشت (اختیاری)', alignLabelWithHint: true)),
        const SizedBox(height: 22),
        FilledButton.icon(key: const Key('property-save'),
          onPressed: (_savingDraft || _savingProperty) ? null : _saveInitialProperty,
          icon: _savingProperty
            ? const SizedBox(width: 17, height: 17, child: CircularProgressIndicator(strokeWidth: 2))
            : const Icon(Icons.check_rounded),
          label: Text(_savingProperty ? 'در حال ثبت…' : 'ثبت ملک')),
        OutlinedButton.icon(key: const Key('property-save-draft'), onPressed: _savingDraft ? null : saveDraft,
          icon: const Icon(Icons.save_outlined), label: Text(_savingDraft ? 'در حال ذخیره…' : 'ذخیره به‌عنوان پیش‌نویس')),
      ],
    ));
  }

  Future<void> _saveInitialProperty() async {
    if (type.isEmpty || deal.isEmpty || neighborhood.text.trim().isEmpty ||
        positiveNumber(size.text) != null || size.text.trim().isEmpty ||
        ownerName.text.trim().isEmpty || ownerPhone.text.trim().isEmpty ||
        address.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('نوع معامله، نوع ملک، مالک، محله، آدرس و متراژ معتبر الزامی هستند.')));
      return;
    }
    final guardPhoneValue = guardPhone.text.trim();
    final hasGuard = guardName.text.trim().isNotEmpty || guardPhoneValue.isNotEmpty;
    if (deal == 'فروش' && salePricePerMeter.text.trim().isEmpty) {
      final area = parsePersianNumber(size.text);
      final total = parsePersianNumber(saleTotalPrice.text);
      if (area != null && area > 0 && total != null && total > 0) {
        salePricePerMeter.text = (total / area).round().toString();
      }
    }
    final validFinancial = deal == 'فروش'
      ? saleTotalPrice.text.trim().isNotEmpty && salePricePerMeter.text.trim().isNotEmpty &&
        positiveNumber(saleTotalPrice.text) == null && positiveNumber(salePricePerMeter.text) == null
      : rentDeposit.text.trim().isNotEmpty && rentMonthly.text.trim().isNotEmpty &&
        nonNegativeNumber(rentDeposit.text) == null && positiveNumber(rentMonthly.text) == null;
    if (!validFinancial) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اطلاعات مالی الزامی است و باید معتبر باشد.')));
      return;
    }
    if (!ContactActions.canUsePhone(ownerPhone.text) ||
        (hasGuard && (guardName.text.trim().isEmpty || guardPhoneValue.isEmpty || !ContactActions.canUsePhone(guardPhoneValue)))) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('شماره تماس مالک یا اطلاعات نگهبان/سرایدار معتبر نیست.')));
      return;
    }
    if (_savingProperty) return;
    setState(() => _savingProperty = true);
    try {
    final ownerId = DemoRecords.instance.addPerson(PersonRecord(
      id: 0, name: ownerName.text.trim(), phone: ownerPhone.text.trim(),
      roles: const {'مالک'}, areas: neighborhood.text.trim()));
    int? newGuardId;
    if (hasGuard) {
      newGuardId = DemoRecords.instance.addPerson(PersonRecord(
        id: 0, name: guardName.text.trim(), phone: guardPhoneValue,
        roles: const {'نگهبان/سرایدار'}, areas: neighborhood.text.trim()));
    }
    final terms = deal == 'فروش'
      ? 'قیمت کل: ${formatPersianNumber(saleTotalPrice.text)} تومان · قیمت هر متر: ${formatPersianNumber(salePricePerMeter.text)} تومان'
      : 'ودیعه: ${formatPersianNumber(rentDeposit.text)} تومان · اجاره ماهانه: ${formatPersianNumber(rentMonthly.text)} تومان';
    final record = PropertyRecord(id: 0, title: _displayTitle, type: type,
      neighborhood: neighborhood.text.trim(), size: size.text.trim(), status: 'فعال',
      notes: notes.text.trim(), address: address.text.trim(), mapLink: mapLink.text.trim(),
      documentType: documentType.text.trim(), ownerPersonId: ownerId);
    DemoRecords.instance.addProperty(record, deal: deal, price: terms);
    final propertyId = DemoRecords.instance.properties.first.id;
    if (newGuardId != null) DemoRecords.instance.setPropertyGuard(propertyId, newGuardId, roleLabel: guardRole);
    await _draftStorage.delete(key: _draftStorageKey);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ملک ذخیره شد.')));
    _allowInitialClose = true;
    Navigator.pop(context);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('ثبت ملک انجام نشد: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _savingProperty = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const labels = ['دسته‌بندی', 'موقعیت', 'مشخصات', 'مالی', 'مالک و بازدید', 'رسانه و بازبینی'];
    if (widget.existing == null) {
      return WillPopScope(
        onWillPop: () async { if (_allowInitialClose) return true; await _confirmInitialClose(); return false; },
        child: Scaffold(
          appBar: AppBar(leading: IconButton(tooltip: 'بستن', onPressed: _confirmInitialClose, icon: const Icon(Icons.close_rounded)), title: const Text('ثبت ملک جدید')),
          body: _buildInitialForm(),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'بازگشت',
          onPressed: () {
            if (widget.saveDraftOnClose && widget.existing == null) {
              saveDraft();
            } else {
              Navigator.pop(context);
            }
          },
          icon:  Icon(Icons.arrow_back_rounded),
        ),
        title: Text(widget.existing == null ? 'ثبت ملک جدید' : 'ویرایش پرونده ملک'),
      ),
      body: Form(
        key: formKey,
        child: ListView(
          key:  Key('property-form-scroll'),
          padding:  EdgeInsets.fromLTRB(18, 8, 18, 30),
          children: [
            Text('مرحله ${step + 1} از ۶', style:  TextStyle(fontWeight: FontWeight.w800)),
             SizedBox(height: 7),
            LinearProgressIndicator(value: (step + 1) / 6, minHeight: 5),
             SizedBox(height: 8),
            Text(labels[step], style:  TextStyle(color: HColors.muted, fontSize: 11)),
             SizedBox(height: 12),
            ..._stepFields(),
             SizedBox(height: 22),
            if (step < 5)
              FilledButton.icon(
                key:  Key('property-wizard-next'),
                onPressed: _nextStep,
                icon:  Icon(Icons.arrow_forward_rounded),
                label:  Text('مرحله بعد'),
              )
            else
              FilledButton.icon(
                key:  Key('property-save'),
                onPressed: save,
                icon:  Icon(Icons.check_rounded),
                label: Text(widget.existing == null ? 'ثبت پرونده و پیشنهاد' : 'ذخیره تغییرات'),
              ),
            if (step > 0)
              OutlinedButton(
                key:  Key('property-wizard-back'),
                onPressed: () => setState(() => step--),
                child:  Text('مرحله قبل'),
              ),
            if (widget.existing == null)
              TextButton.icon(
                key:  Key('property-save-draft'),
                onPressed: saveDraft,
                icon:  Icon(Icons.save_outlined),
                label:  Text('ذخیره پیش‌نویس و خروج'),
              ),
             SizedBox(height: 10),
             Text('پیش‌نویس‌ها فقط در حافظهٔ موقت این نشست نگه‌داری می‌شوند. ذخیرهٔ امن و بازیابی پس از بستن برنامه تا آماده‌شدن زیرساخت رمزگذاری‌شده فعال نیست.',
              textAlign: TextAlign.center, style: TextStyle(color: HColors.muted, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

class PersonFormScreen extends StatefulWidget {
  const PersonFormScreen({super.key, this.existing, this.initialRoles = const <String>{}});
  final PersonRecord? existing;
  final Set<String> initialRoles;
  @override State<PersonFormScreen> createState() => _PersonFormScreenState();
}
class _PersonFormScreenState extends State<PersonFormScreen> {
  final formKey = GlobalKey<FormState>();
  final ImagePicker _personImagePicker = ImagePicker();
  String? photoPath;
  bool pickingPhoto = false;

  @override
  void initState() {
    super.initState();
    photoPath = widget.existing?.photoPath;
  }

  Future<void> _pickPhoto() async {
    if (pickingPhoto) return;
    setState(() => pickingPhoto = true);
    try {
      final image = await _personImagePicker.pickImage(source: ImageSource.gallery, imageQuality: 86);
      if (mounted && image != null) setState(() => photoPath = image.path);
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('انتخاب عکس شخص انجام نشد: $error')),
      );
    } finally {
      if (mounted) setState(() => pickingPhoto = false);
    }
  }
  late final name = TextEditingController(text: widget.existing?.name ?? '');
  late final phone = TextEditingController(text: widget.existing?.phone ?? '');
  late final areas = TextEditingController(text: widget.existing?.areas ?? '');
  late final notes = TextEditingController(text: widget.existing?.notes ?? '');
  late final relationshipLabel = TextEditingController(text: widget.existing?.relationshipLabel ?? '');
  late final telegramHandle = TextEditingController(text: widget.existing?.telegramHandle ?? '');
  late final instagramHandle = TextEditingController(text: widget.existing?.instagramHandle ?? '');
  late Set<String> roles = {...(widget.existing?.roles ?? widget.initialRoles)};
  @override void dispose() {
    name.dispose(); phone.dispose(); areas.dispose(); notes.dispose();
    relationshipLabel.dispose(); telegramHandle.dispose(); instagramHandle.dispose();
    super.dispose();
  }
  String? requiredValue(String? v) => v == null || v.trim().isEmpty ? 'این فیلد الزامی است.' : null;
  String? validatePhone(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    if (!ContactActions.canUsePhone(v)) return 'قالب شماره تماس را بررسی کنید.';
    return null;
  }
  void save() {
    if (!formKey.currentState!.validate()) return;
    if (roles.isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('حداقل یک نقش انتخاب کنید.'))); return; }
    final old = widget.existing;
    final value = PersonRecord(id: old?.id ?? 0, name: name.text.trim(), phone: phone.text.trim(),
      roles: Set.unmodifiable(roles), areas: areas.text.trim(), notes: old?.notes ?? '',
      relationshipLabel: relationshipLabel.text.trim(),
      telegramHandle: telegramHandle.text.trim(), instagramHandle: instagramHandle.text.trim(),
      photoPath: photoPath);
    if (old == null) {
      final id = DemoRecords.instance.addPerson(value);
      if (notes.text.trim().isNotEmpty) DemoRecords.instance.addPersonNote(id, notes.text);
    } else {
      DemoRecords.instance.updatePerson(value);
    }
    Navigator.pop(context);
  }
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.existing == null ? 'ثبت شخص جدید' : 'ویرایش پرونده شخص')),
    body: Form(key: formKey, child: ListView(padding:  EdgeInsets.fromLTRB(18, 8, 18, 30), children: [
       Text('اطلاعات هویتی', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
       SizedBox(height: 14),
      Row(children: [
        CircleAvatar(
          radius: 34,
          backgroundColor: HColors.gold.withValues(alpha: .16),
          child: photoPath == null
            ?  Icon(Icons.person_outline_rounded, size: 32, color: HColors.gold)
            : ClipOval(child: Image.file(File(photoPath!), width: 68, height: 68, fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>  Icon(Icons.person_outline_rounded, size: 32, color: HColors.gold))),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          OutlinedButton.icon(
            key: const Key('person-pick-photo'),
            onPressed: pickingPhoto ? null : _pickPhoto,
            icon: const Icon(Icons.photo_library_outlined),
            label: Text(pickingPhoto ? 'در حال انتخاب…' : 'انتخاب عکس شخص'),
          ),
          if (photoPath != null)
            TextButton.icon(
              key: const Key('person-remove-photo'),
              onPressed: () => setState(() => photoPath = null),
              icon: const Icon(Icons.delete_outline_rounded, size: 17),
              label: const Text('حذف عکس'),
            ),
        ])),
      ]),
      const SizedBox(height: 12),
      TextFormField(key: const Key('person-name'), controller: name, validator: requiredValue,
        decoration: const InputDecoration(labelText: 'نام و نام خانوادگی')),
      const SizedBox(height: 12),
      TextFormField(key: const Key('person-phone'), controller: phone, validator: validatePhone, keyboardType: TextInputType.phone,
        decoration: const InputDecoration(labelText: 'شماره تماس')),
      const SizedBox(height: 18),
      const Text('نقش‌های این شخص', style: TextStyle(fontWeight: FontWeight.w700)),
      const SizedBox(height: 8),
      Wrap(spacing: 8, children: ['مالک', 'مشتری', 'نگهبان/سرایدار', 'سایر اشخاص'].map((role) => FilterChip(
        label: Text(role), selected: roles.contains(role),
        onSelected: (selected) => setState(() { if (selected) { roles.add(role); } else { roles.remove(role); } }),
      )).toList()),
       SizedBox(height: 12),
      TextFormField(controller: areas, decoration:  InputDecoration(labelText: 'محله‌ها یا محدوده‌های موردنظر')),
      if (roles.contains('سایر اشخاص')) TextFormField(controller: relationshipLabel, decoration:  InputDecoration(labelText: 'نوع ارتباط ثبت‌شده (اختیاری)')),
       SizedBox(height: 12),
       Text('راه‌های ارتباطی شبکه‌های اجتماعی (اختیاری)', style: TextStyle(fontWeight: FontWeight.w700)),
      TextFormField(
        key:  Key('person-telegram-handle'),
        controller: telegramHandle,
        decoration:  InputDecoration(labelText: 'نام کاربری یا پیوند Telegram'),
      ),
      TextFormField(
        key:  Key('person-instagram-handle'),
        controller: instagramHandle,
        decoration:  InputDecoration(labelText: 'نام کاربری یا پیوند Instagram'),
      ),
       SizedBox(height: 12),
      TextFormField(key:  Key('person-initial-note'), controller: notes, minLines: 3, maxLines: 5, readOnly: widget.existing != null,
        decoration: InputDecoration(labelText: widget.existing == null ? 'یادداشت داخلی اولیه (اختیاری)' : 'یادداشت ثبت‌شده (فقط مشاهده)',
          helperText: widget.existing == null ? 'یادداشت اولیه به‌صورت سابقه جدید ثبت می‌شود.' : 'برای حفظ سابقه، یادداشت قبلی قابل بازنویسی نیست؛ یادداشت تازه را از پرونده شخص اضافه کنید.',
          alignLabelWithHint: true)),
       SizedBox(height: 20),
      FilledButton.icon(key:  Key('person-save'), onPressed: save, icon:  Icon(Icons.check_rounded),
        label: Text(widget.existing == null ? 'ثبت در نمونه موقت' : 'ذخیره تغییرات موقت')),
       SizedBox(height: 10),
       Text('شماره تماس به‌تنهایی هویت اشخاص را ادغام نمی‌کند. داده‌ها فقط موقت‌اند.',
        textAlign: TextAlign.center, style: TextStyle(color: HColors.muted, fontSize: 11)),
    ])),
  );
}
