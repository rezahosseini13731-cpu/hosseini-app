import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../matching/matching_widgets.dart';

import '../../core/theme/hosseini_theme.dart';
import '../../core/utils/contact_actions.dart';
import '../../core/utils/jalali_date.dart';
import '../../core/utils/persian_numbers.dart';
import '../../core/widgets/section_heading.dart';
import 'record_flows.dart' show DemoRecords, PersonRecord, propertyTypes;

const customerPropertyOptions = <String>['آپارتمان', 'دفتر کار', 'کلنگی', 'مستغلات'];

String _customerDomainPropertyType(String label) => switch (label) {
  'آپارتمان' => 'مسکونی',
  'دفتر کار' => 'اداری',
  'کلنگی' => 'کلنگی',
  'مستغلات' => 'مستغلات',
  _ => throw ArgumentError.value(label, 'propertyType', 'Unknown customer property type'),
};

const customerStages = <String>[
  'مشتری جدید',
  'آماده خرید',
  'پیگیری',
  'منتظر پاسخ',
  'در حال بررسی نیاز',
  'فایل معرفی‌شده',
  'در انتظار بازدید',
  'بازدید انجام‌شده',
  'در حال مذاکره',
  'معامله موفق',
  'بدون نتیجه / بایگانی',
];

const customerPriorities = <String>['عادی', 'مهم', 'فوری'];

class CustomerNeed {
  const CustomerNeed({
    required this.id,
    required this.deal,
    this.propertyType = 'نامشخص',
    this.areas = '',
    this.budget = '',
    this.minSize = '',
    this.maxSize = '',
    this.documentType = '',
  });

  final int id;
  final String deal, propertyType, areas, budget, minSize, maxSize, documentType;
}

class CustomerProfile {
  const CustomerProfile({
    required this.personId,
    this.stage = 'مشتری جدید',
    this.priority = 'عادی',
    this.needs = const <CustomerNeed>[],
    this.budget = '', this.minArea = '', this.maxArea = '', this.preferredLocations = '', this.occupation = '',
  });

  final int personId;
  final String stage, priority;
  final List<CustomerNeed> needs;
  final String budget, minArea, maxArea, preferredLocations, occupation;

  CustomerProfile copyWith({String? stage, String? priority, List<CustomerNeed>? needs,
    String? budget, String? minArea, String? maxArea, String? preferredLocations, String? occupation}) =>
      CustomerProfile(
        personId: personId,
        stage: stage ?? this.stage,
        priority: priority ?? this.priority,
        needs: needs ?? this.needs,
        budget: budget ?? this.budget,
        minArea: minArea ?? this.minArea,
        maxArea: maxArea ?? this.maxArea,
        preferredLocations: preferredLocations ?? this.preferredLocations,
        occupation: occupation ?? this.occupation,
      );
}

class CustomerActivity {
  const CustomerActivity({
    required this.id,
    required this.personId,
    required this.kind,
    required this.detail,
    required this.occurredAt,
  });

  final int id, personId;
  final String kind, detail;
  final DateTime occurredAt;
}

/// In-memory customer workflow prototype. This is intentionally separate from
/// PersonRecord: a person can be both an owner and a customer without duplicating
/// their identity.
class CustomerRecords extends ChangeNotifier {
  CustomerRecords._();
  static final instance = CustomerRecords._();

  int _nextNeedId = 1, _nextActivityId = 1;
  final Map<int, CustomerProfile> _profiles = {};
  final Map<int, List<CustomerActivity>> _activities = {};
  final Map<String, String> quickCustomerDraft = {};

  void saveQuickCustomerDraft(Map<String, String> values) {
    quickCustomerDraft
      ..clear()
      ..addAll(values);
  }

  void clearQuickCustomerDraft() => quickCustomerDraft.clear();

  CustomerProfile ensureProfile(int personId) {
    final person = DemoRecords.instance.people.where((item) => item.id == personId);
    if (person.isEmpty || !person.first.roles.contains('مشتری')) {
      throw ArgumentError.value(personId, 'personId', 'A registered customer is required');
    }
    return _profiles.putIfAbsent(personId, () => CustomerProfile(personId: personId));
  }

  CustomerProfile profileFor(int personId) =>
      _profiles[personId] ?? CustomerProfile(personId: personId);

  List<CustomerActivity> historyFor(int personId) =>
      List.unmodifiable(_activities[personId] ?? const <CustomerActivity>[]);

  void _record(int personId, String kind, String detail) {
    final rows = _activities.putIfAbsent(personId, () => <CustomerActivity>[]);
    rows.insert(0, CustomerActivity(
      id: _nextActivityId++,
      personId: personId,
      kind: kind,
      detail: detail,
      occurredAt: DateTime.now().toUtc(),
    ));
  }

  void updateQuickDetails(int personId, {String budget = '', String minArea = '', String maxArea = '',
    String preferredLocations = '', String occupation = ''}) {
    final old = ensureProfile(personId);
    _profiles[personId] = old.copyWith(
      budget: budget.trim(), minArea: minArea.trim(), maxArea: maxArea.trim(),
      preferredLocations: preferredLocations.trim(), occupation: occupation.trim(),
    );
    _record(personId, 'اطلاعات اولیه مشتری ثبت شد', 'اطلاعات اختیاری ثبت/به‌روزرسانی شد');
    notifyListeners();
  }

  void updateStage(int personId, String stage) {
    if (!customerStages.contains(stage)) {
      throw ArgumentError.value(stage, 'stage', 'Unknown customer stage');
    }
    final old = ensureProfile(personId);
    if (old.stage == stage) return;
    _profiles[personId] = old.copyWith(stage: stage);
    _record(personId, 'تغییر مرحله', '${old.stage} ← $stage');
    notifyListeners();
  }

  void updatePriority(int personId, String priority) {
    if (!customerPriorities.contains(priority)) {
      throw ArgumentError.value(priority, 'priority', 'Unknown customer priority');
    }
    final old = ensureProfile(personId);
    if (old.priority == priority) return;
    _profiles[personId] = old.copyWith(priority: priority);
    _record(personId, 'تغییر اولویت', '${old.priority} ← $priority');
    notifyListeners();
  }

  CustomerNeed addNeed(
    int personId, {
    required String deal,
    String propertyType = 'نامشخص',
    String areas = '',
    String budget = '',
    String minSize = '',
    String maxSize = '',
    String documentType = '',
  }) {
    if (deal != 'فروش' && deal != 'اجاره') {
      throw ArgumentError.value(deal, 'deal', 'Need must be sale or rent');
    }
    if (propertyType != 'نامشخص' && !propertyTypes.contains(propertyType)) {
      throw ArgumentError.value(propertyType, 'propertyType', 'Unknown property type');
    }
    if (documentType.isNotEmpty && !const {'مسکونی', 'اداری'}.contains(documentType)) {
      throw ArgumentError.value(documentType, 'documentType', 'Unknown document type');
    }
    final profile = ensureProfile(personId);
    final need = CustomerNeed(
      id: _nextNeedId++,
      deal: deal,
      propertyType: propertyType,
      areas: areas.trim(),
      budget: budget.trim(),
      minSize: minSize.trim(),
      maxSize: maxSize.trim(),
      documentType: documentType.trim(),
    );
    _profiles[personId] = profile.copyWith(needs: List.unmodifiable([...profile.needs, need]));
    final summary = [deal, propertyType, documentType.trim(), areas.trim(), budget.trim()]
        .where((part) => part.isNotEmpty && part != 'نامشخص').join(' · ');
    _record(personId, 'نیاز مشتری ثبت شد', summary.isEmpty ? 'نیاز ناقص ثبت شد' : summary);
    notifyListeners();
    return need;
  }

  void removeNeed(int personId, int needId) {
    final profile = ensureProfile(personId);
    final target = profile.needs.where((need) => need.id == needId);
    if (target.isEmpty) return;
    final removed = target.first;
    _profiles[personId] = profile.copyWith(
      needs: List.unmodifiable(profile.needs.where((need) => need.id != needId)),
    );
    _record(personId, 'نیاز مشتری حذف شد', '${removed.deal} · ${removed.propertyType}');
    notifyListeners();
  }

  void logInteraction(int personId, {required String kind, required String detail}) {
    ensureProfile(personId);
    final clean = detail.trim();
    if (clean.isEmpty) throw ArgumentError.value(detail, 'detail', 'Activity detail is required');
    const allowed = {'تماس', 'پیام', 'یادداشت', 'ارسال فایل', 'بازدید', 'مذاکره'};
    if (!allowed.contains(kind)) throw ArgumentError.value(kind, 'kind', 'Unknown activity kind');
    _record(personId, kind, clean);
    notifyListeners();
  }
}

class QuickCustomerFormScreen extends StatefulWidget {
  const QuickCustomerFormScreen({super.key, required this.onSaved, required this.onOpenExisting});
  final void Function(int personId, bool completeProfile, DateTime? contactAt) onSaved;
  final void Function(int personId) onOpenExisting;
  @override State<QuickCustomerFormScreen> createState() => _QuickCustomerFormScreenState();
}

class _QuickCustomerFormScreenState extends State<QuickCustomerFormScreen> {
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final phone = TextEditingController();
  final budget = TextEditingController();
  final deposit = TextEditingController();
  final monthlyRent = TextEditingController();
  final locations = TextEditingController();
  final notes = TextEditingController();
  String deal = 'فروش';
  String? propertyType;
  String? documentType;
  String stage = 'مشتری جدید';
  DateTime? contactAt;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    final draft = CustomerRecords.instance.quickCustomerDraft;
    name.text = draft['name'] ?? '';
    phone.text = draft['phone'] ?? '';
    budget.text = draft['budget'] ?? '';
    deposit.text = draft['deposit'] ?? '';
    monthlyRent.text = draft['monthlyRent'] ?? '';
    locations.text = draft['locations'] ?? '';
    notes.text = draft['notes'] ?? '';
    deal = draft['deal'] ?? deal;
    propertyType = draft['propertyType'];
    if (propertyType == 'مسکونی') propertyType = 'آپارتمان';
    if (propertyType == 'اداری') propertyType = 'دفتر کار';
    documentType = draft['documentType'];
    stage = draft['stage'] ?? stage;
    contactAt = DateTime.tryParse(draft['contactAt'] ?? '');
  }

  @override
  void dispose() {
    for (final controller in [name, phone, budget, deposit, monthlyRent, locations, notes]) {
      controller.dispose();
    }
    super.dispose();
  }

  String _normalizeName(String value) => value.trim().replaceAll(RegExp(r'\s+'), ' ');
  String _normalizeDigits(String value) => ContactActions.normalizePhone(value);
  List<TextInputFormatter> get _numericFormatters => [
    FilteringTextInputFormatter.allow(RegExp(r'[0-9۰-۹٠-٩٬,٫.]')),
    const PersianThousandsInputFormatter(),
  ];

  String? _validateName(String? value) {
    final normalized = _normalizeName(value ?? '');
    if (normalized.isEmpty) return 'نام مشتری الزامی است.';
    if (RegExp(r'^[0-9۰-۹٠-٩]+$').hasMatch(normalized)) return 'نام باید شامل حروف باشد.';
    return null;
  }

  String? _validateMoney(String? value, {bool required = false, bool allowZero = false}) {
    final raw = (value ?? '').trim();
    if (raw.isEmpty) return required ? 'این فیلد الزامی است.' : null;
    final normalized = normalizePersianDigits(raw).replaceAll('٬', '').replaceAll(',', '').replaceAll('٫', '.');
    final amount = num.tryParse(normalized);
    if (amount == null || amount < 0 || (!allowZero && amount == 0)) return 'مبلغ معتبر وارد کن.';
    return null;
  }

  Future<DateTime?> _pickContactAt() async {
    final now = tehranBusinessDateTime();
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year, now.month, now.day),
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 5),
      helpText: 'انتخاب زمان تماس یا مراجعه',
    );
    if (date == null || !mounted) return null;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: now.hour, minute: now.minute),
      helpText: 'انتخاب ساعت',
    );
    if (time == null) return null;
    final utc = DateTime.utc(date.year, date.month, date.day, time.hour, time.minute)
        .subtract(const Duration(hours: 3, minutes: 30));
    if (!utc.isAfter(DateTime.now().toUtc())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('زمان تماس باید در آینده باشد.')),
      );
      return null;
    }
    return utc;
  }

  String _financialSummary() => deal == 'فروش'
      ? budget.text.trim()
      : 'ودیعه: ' + deposit.text.trim() + ' تومان · اجاره ماهانه: ' + monthlyRent.text.trim() + ' تومان';

  String? _validateMobile(String? value) {
    final normalized = _normalizeDigits(value ?? '');
    if (normalized.isEmpty) return null;
    if (!RegExp(r'^09[0-9]{9}$').hasMatch(normalized)) {
      return 'شماره باید موبایل ایرانی و با قالب 09xxxxxxxxx باشد.';
    }
    return null;
  }

  List<PersonRecord> _sameNameMatches() {
    final normalized = _normalizeName(name.text).toLowerCase();
    if (normalized.isEmpty) return [];
    return DemoRecords.instance.people.where((person) =>
      _normalizeName(person.name).toLowerCase() == normalized).toList();
  }

  List<PersonRecord> _phoneMatches(String normalizedPhone) {
    return DemoRecords.instance.people.where((person) {
      final current = ContactActions.normalizePhone(person.phone);
      final previous = DemoRecords.instance.phoneHistoryFor(person.id).any(
        (history) => ContactActions.normalizePhone(history.number) == normalizedPhone,
      );
      return current == normalizedPhone || previous;
    }).toList();
  }

  void _closeAndKeepDraft() {
    CustomerRecords.instance.saveQuickCustomerDraft({
      'name': name.text, 'phone': phone.text, 'budget': budget.text,
      'deposit': deposit.text, 'monthlyRent': monthlyRent.text,
      'locations': locations.text, 'notes': notes.text, 'deal': deal,
      'propertyType': propertyType ?? '', 'documentType': documentType ?? '', 'stage': stage,
      'contactAt': contactAt?.toIso8601String() ?? '',
    });
    Navigator.pop(context);
  }

  Future<void> _openPhoneMatch(List<PersonRecord> matches) async {
    final selectedId = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('این شماره قبلاً ثبت شده است'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('برای جلوگیری از ساخت هویت تکراری، ثبت مشتری جدید متوقف شد. می‌توانی پرونده موجود را ببینی یا به فرم برگردی و شماره را اصلاح کنی.'),
          const SizedBox(height: 8),
          for (final person in matches)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(person.name),
              subtitle: Text(person.phone),
              trailing: const Icon(Icons.chevron_left_rounded),
              onTap: () => Navigator.pop(dialogContext, person.id),
            ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext),
            child: const Text('بازگشت به فرم')),
        ],
      ),
    );
    if (!mounted || selectedId == null) return;
    widget.onOpenExisting(selectedId);
  }

  Future<void> _save() async {
    if (saving || !formKey.currentState!.validate()) return;
    if (propertyType == null || propertyType!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('نوع ملک را انتخاب کن.')));
      return;
    }
    if ((deal == 'فروش' && _validateMoney(budget.text, required: true) != null) ||
        (deal == 'اجاره' && (_validateMoney(deposit.text, required: true) != null ||
          _validateMoney(monthlyRent.text, required: true) != null))) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اطلاعات مالی درخواست مشتری کامل و معتبر نیست.')));
      return;
    }
    setState(() => saving = true);
    try {
      final normalizedPhone = _normalizeDigits(phone.text);
      final phoneMatches = normalizedPhone.isEmpty ? <PersonRecord>[] : _phoneMatches(normalizedPhone);
      if (phoneMatches.isNotEmpty) {
        await _openPhoneMatch(phoneMatches);
        return;
      }

      final personId = DemoRecords.instance.addPerson(PersonRecord(
        id: 0,
        name: _normalizeName(name.text),
        phone: normalizedPhone,
        roles: const {'مشتری'},
        areas: locations.text.trim(),
      ));
      CustomerRecords.instance.addNeed(
        personId,
        deal: deal,
        propertyType: _customerDomainPropertyType(propertyType!),
        documentType: documentType ?? '',
        areas: locations.text.trim(),
        budget: _financialSummary(),
      );
      CustomerRecords.instance.updateQuickDetails(
        personId,
        budget: _financialSummary(),
        preferredLocations: locations.text,
      );
      CustomerRecords.instance.updateStage(personId, stage);
      if (notes.text.trim().isNotEmpty) {
        CustomerRecords.instance.logInteraction(personId, kind: 'یادداشت', detail: notes.text.trim());
      }
      CustomerRecords.instance.clearQuickCustomerDraft();
      final completeProfile = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('مشتری ثبت شد'),
          content: const Text('پرونده مشتری به هویت مشترک اشخاص متصل شد. مرحله بعد را انتخاب کن.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('ذخیره و بازگشت')),
            FilledButton(onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('ذخیره و تکمیل پروفایل')),
          ],
        ),
      );
      if (!mounted || completeProfile == null) return;
      Navigator.pop(context);
      widget.onSaved(personId, completeProfile, contactAt);
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('ثبت مشتری انجام نشد: $error')),
      );
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final nameMatches = _sameNameMatches();
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'بازگشت و نگه‌داری پیش‌نویس',
          onPressed: _closeAndKeepDraft,
          icon:  Icon(Icons.arrow_back_rounded),
        ),
        title:  Text('ثبت سریع مشتری'),
      ),
      body: Form(
        key: formKey,
        child: ListView(
          padding:  EdgeInsets.fromLTRB(18, 8, 18, 20),
          children: [
             Text('اطلاعات هویتی', style: TextStyle(fontWeight: FontWeight.w800)),
             SizedBox(height: 8),
            TextFormField(
              key:  Key('quick-customer-name'), controller: name,
              onChanged: (_) => setState(() {}),
              validator: _validateName,
              decoration:  InputDecoration(labelText: 'نام و نام خانوادگی *'),
            ),
            if (nameMatches.isNotEmpty)
              Padding(
                padding:  EdgeInsets.only(top: 5),
                child: Text(
                  'نام یکسان در پرونده اشخاص: ${nameMatches.map((person) => '${person.name} · ${person.phone}').join('، ')}. این شباهت فقط اطلاع‌رسانی است و مانع ثبت فرد متفاوت نمی‌شود.',
                  style:  TextStyle(color: HColors.muted, fontSize: 10, height: 1.5),
                ),
              ),
             SizedBox(height: 10),
            TextFormField(
              key:  Key('quick-customer-phone'), controller: phone,
              keyboardType: TextInputType.phone,
              validator: _validateMobile,
              decoration:  InputDecoration(labelText: 'شماره موبایل ایرانی (اختیاری)'),
            ),
             SizedBox(height: 18),
             Text('درخواست اولیه', style: TextStyle(fontWeight: FontWeight.w800)),
            DropdownButtonFormField<String>(
              key: const Key('quick-customer-deal'),
              initialValue: deal == 'فروش' ? 'خرید' : 'اجاره',
              decoration: const InputDecoration(labelText: 'نیاز مشتری'),
              items: const ['خرید', 'اجاره'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
              onChanged: (v) => setState(() => deal = v == 'اجاره' ? 'اجاره' : 'فروش'),
            ),
            DropdownButtonFormField<String>(
              key: const Key('quick-customer-property-type'),
              initialValue: propertyType,
              decoration: const InputDecoration(labelText: 'نوع ملک *'),
              items: customerPropertyOptions.map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
              onChanged: (v) => setState(() {
                propertyType = v;
                documentType = v == 'آپارتمان' ? 'مسکونی' : v == 'دفتر کار' ? 'اداری' : null;
              }),
            ),
            if (propertyType == 'آپارتمان' || propertyType == 'دفتر کار')
              DropdownButtonFormField<String>(
                key: const Key('quick-customer-document-type'),
                initialValue: documentType,
                decoration: const InputDecoration(labelText: 'نوع سند'),
                items: const ['مسکونی', 'اداری'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
                onChanged: (v) => setState(() => documentType = v),
              ),
            TextFormField(key: const Key('quick-customer-locations'), controller: locations,
              decoration: const InputDecoration(labelText: 'منطقه یا محله موردنظر')),
            if (deal == 'فروش')
              TextFormField(key: const Key('quick-customer-budget'), controller: budget,
                keyboardType: TextInputType.number, inputFormatters: _numericFormatters,
                validator: (v) => _validateMoney(v, required: true),
                decoration: const InputDecoration(labelText: 'بودجه خرید (تومان) *'))
            else ...[
              TextFormField(key: const Key('quick-customer-deposit'), controller: deposit,
                keyboardType: TextInputType.number, inputFormatters: _numericFormatters,
                validator: (v) => _validateMoney(v, required: true, allowZero: true),
                decoration: const InputDecoration(labelText: 'ودیعه (تومان) *')),
              TextFormField(key: const Key('quick-customer-monthly-rent'), controller: monthlyRent,
                keyboardType: TextInputType.number, inputFormatters: _numericFormatters,
                validator: (v) => _validateMoney(v, required: true),
                decoration: const InputDecoration(labelText: 'اجاره ماهانه (تومان) *')),
            ],
            DropdownButtonFormField<String>(
              key: const Key('quick-customer-stage'),
              initialValue: stage,
              decoration: const InputDecoration(labelText: 'وضعیت اولیه مشتری'),
              items: const ['مشتری جدید', 'آماده خرید', 'پیگیری', 'منتظر پاسخ']
                  .map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
              onChanged: (v) => setState(() => stage = v ?? stage),
            ),
            OutlinedButton.icon(
              key: const Key('quick-customer-contact-at'),
              onPressed: () async {
                final picked = await _pickContactAt();
                if (picked != null && mounted) setState(() => contactAt = picked);
              },
              icon: const Icon(Icons.event_available_outlined),
              label: Text(contactAt == null ? 'زمان مراجعه یا تماس (اختیاری)' :
                JalaliDate.fromGregorian(tehranBusinessDateTime(contactAt!)).formatted + ' · ' +
                tehranBusinessDateTime(contactAt!).hour.toString().padLeft(2, '0') + ':' +
                tehranBusinessDateTime(contactAt!).minute.toString().padLeft(2, '0')),
            ),
            if (contactAt != null)
              Align(alignment: AlignmentDirectional.centerStart,
                child: TextButton(onPressed: () => setState(() => contactAt = null),
                  child: const Text('حذف زمان انتخاب‌شده'))),
            TextFormField(key: const Key('quick-customer-notes'), controller: notes,
              minLines: 2, maxLines: 4,
              decoration: const InputDecoration(labelText: 'یادداشت (اختیاری)', alignLabelWithHint: true)),
             SizedBox(height: 18),
            FilledButton.icon(
              key:  Key('quick-customer-save'),
              onPressed: saving ? null : _save,
              icon: saving ?  SizedBox(width: 17, height: 17, child: CircularProgressIndicator(strokeWidth: 2))
                :  Icon(Icons.check_rounded),
              label:  Text('ثبت مشتری'),
            ),
             SizedBox(height: 8),
             Text('شماره موبایل تکراری مانع ایجاد هویت جدید می‌شود؛ نام مشابه فقط پیشنهاد بررسی است و ادغام خودکار انجام نمی‌شود.',
              textAlign: TextAlign.center, style: TextStyle(color: HColors.muted, fontSize: 10, height: 1.6)),
             SizedBox(height: 5),
             Text('پیش‌نویس با بازگشت در همین نشست حفظ می‌شود؛ پس از بستن برنامه باقی نمی‌ماند.',
              textAlign: TextAlign.center, style: TextStyle(color: HColors.muted, fontSize: 9)),
          ],
        ),
      ),
    );
  }
}

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});
  @override State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  String query = '', stageFilter = 'همه';
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: DemoRecords.instance,
    builder: (context, _) => AnimatedBuilder(
      animation: CustomerRecords.instance,
      builder: (context, _) {
        final people = DemoRecords.instance.people.where((person) {
          if (!person.roles.contains('مشتری')) return false;
          final profile = CustomerRecords.instance.profileFor(person.id);
          return (stageFilter == 'همه' || profile.stage == stageFilter) &&
              '${person.name} ${person.phone} ${person.areas}'.toLowerCase().contains(query.toLowerCase());
        }).toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 100),
          children: [
            const SectionHeading(title: 'مشتریان', subtitle: 'نیاز، مرحله کاری و آخرین تعامل هر مشتری'),
            TextField(
              onChanged: (value) => setState(() => query = value),
              decoration: const InputDecoration(
                hintText: 'جست‌وجوی نام یا شماره تماس',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                _StageFilterChip(label: 'همه', selected: stageFilter == 'همه',
                  onTap: () => setState(() => stageFilter = 'همه')),
                for (final stage in customerStages)
                  _StageFilterChip(label: stage, selected: stageFilter == stage,
                    onTap: () => setState(() => stageFilter = stage)),
              ]),
            ),
            const SizedBox(height: 12),
            for (final person in people)
              Builder(builder: (context) {
                final profile = CustomerRecords.instance.profileFor(person.id);
                final history = CustomerRecords.instance.historyFor(person.id);
                return Card(
                  margin:  EdgeInsets.only(bottom: 9),
                  child: ListTile(
                    onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                      builder: (_) => CustomerDetailScreen(personId: person.id),
                    )),
                    contentPadding:  EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    leading: CircleAvatar(
                      backgroundColor: HColors.gold.withValues(alpha: .18),
                      child:  Icon(Icons.person_outline_rounded, color: HColors.gold),
                    ),
                    title: Text(person.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(
                      '${profile.stage} · اولویت ${profile.priority}\n${person.phone} · ${profile.needs.length} نیاز ثبت‌شده'
                      '${history.isEmpty ? '' : '\nآخرین تعامل: ${history.first.kind}'}',
                      style: const TextStyle(height: 1.7),
                    ),
                    isThreeLine: true,
                    trailing: const Icon(Icons.chevron_left_rounded),
                  ),
                );
              }),
            if (people.isEmpty)
               Padding(
                padding: EdgeInsets.all(28),
                child: Text('مشتری‌ای با این مشخصات پیدا نشد.', textAlign: TextAlign.center),
              ),
             Text(
              'این فهرست به هویت اشخاص ثبت‌شده متصل است؛ شماره تماس به‌تنهایی موجب ادغام دو پرونده نمی‌شود.',
              textAlign: TextAlign.center,
              style: TextStyle(color: HColors.muted, fontSize: 11),
            ),
          ],
        );
      },
    ),
  );
}

class _StageFilterChip extends StatelessWidget {
  const _StageFilterChip({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(end: 6),
    child: ChoiceChip(label: Text(label), selected: selected, onSelected: (_) => onTap()),
  );
}

class CustomerDetailScreen extends StatelessWidget {
  const CustomerDetailScreen({super.key, required this.personId});
  final int personId;

  Future<void> _addNeed(BuildContext context) async {
    final result = await showDialog<_NeedDraft>(
      context: context,
      builder: (_) => const CustomerNeedDialog(),
    );
    if (result == null) return;
    CustomerRecords.instance.addNeed(
      personId,
      deal: result.deal,
      propertyType: result.propertyType,
      areas: result.areas,
      budget: result.budget,
      minSize: result.minSize,
      maxSize: result.maxSize,
    );
  }

  Future<void> _log(BuildContext context, String kind) async {
    final controller = TextEditingController();
    final detail = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('ثبت $kind'),
        content: TextField(
          controller: controller,
          autofocus: true,
          minLines: 2,
          maxLines: 4,
          decoration: const InputDecoration(hintText: 'خلاصه واقعی تعامل را بنویسید'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('انصراف')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('ثبت')),
        ],
      ),
    );
    controller.dispose();
    if (detail == null || detail.trim().isEmpty) return;
    CustomerRecords.instance.logInteraction(personId, kind: kind, detail: detail);
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: DemoRecords.instance,
    builder: (context, _) => AnimatedBuilder(
      animation: CustomerRecords.instance,
      builder: (context, _) {
        final matches = DemoRecords.instance.people.where((person) =>
          person.id == personId && person.roles.contains('مشتری'));
        if (matches.isEmpty) {
          return const Scaffold(body: Center(child: Text('پرونده مشتری پیدا نشد.')));
        }
        final person = matches.first;
        final profile = CustomerRecords.instance.ensureProfile(personId);
        final history = CustomerRecords.instance.historyFor(personId);
        return Scaffold(
          appBar: AppBar(title:  Text('پرونده مشتری')),
          body: ListView(
            padding:  EdgeInsets.fromLTRB(18, 12, 18, 32),
            children: [
              CircleAvatar(
                radius: 34,
                backgroundColor: HColors.gold.withValues(alpha: .18),
                child:  Icon(Icons.person_outline_rounded, size: 34, color: HColors.gold),
              ),
               SizedBox(height: 10),
              Text(person.name, textAlign: TextAlign.center,
                style:  TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              Text(person.phone, textAlign: TextAlign.center,
                style:  TextStyle(color: HColors.muted)),
              const SizedBox(height: 18),
              if ([profile.budget, profile.preferredLocations, profile.occupation].any((value) => value.trim().isNotEmpty) || profile.minArea.isNotEmpty || profile.maxArea.isNotEmpty) ...[
                const SectionHeading(title: 'اطلاعات اولیه ثبت‌شده'),
                if (profile.budget.isNotEmpty) ListTile(dense: true, title: const Text('بودجه'), subtitle: Text(profile.budget)),
                if (profile.minArea.isNotEmpty || profile.maxArea.isNotEmpty) ListTile(dense: true, title: const Text('محدوده متراژ'), subtitle: Text('${profile.minArea.isEmpty ? 'بدون حداقل' : profile.minArea} تا ${profile.maxArea.isEmpty ? 'بدون حداکثر' : profile.maxArea} متر')),
                if (profile.preferredLocations.isNotEmpty) ListTile(dense: true, title: const Text('محدوده‌های ترجیحی'), subtitle: Text(profile.preferredLocations)),
                if (profile.occupation.isNotEmpty) ListTile(dense: true, title: const Text('شرکت یا شغل'), subtitle: Text(profile.occupation)),
              ],
              const SectionHeading(title: 'مرحله کاری'),
              DropdownButtonFormField<String>(
                key: const Key('customer-stage'),
                value: profile.stage,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'مرحله مشتری'),
                items: customerStages.map((stage) =>
                  DropdownMenuItem(value: stage,
                    child: Text(stage, maxLines: 1, overflow: TextOverflow.ellipsis))).toList(),
                onChanged: (value) {
                  if (value != null) CustomerRecords.instance.updateStage(personId, value);
                },
              ),
               SizedBox(height: 12),
               Text('اولویت', style: TextStyle(fontWeight: FontWeight.w700)),
              Wrap(spacing: 8, children: customerPriorities.map((priority) => ChoiceChip(
                key: Key('customer-priority-$priority'),
                label: Text(priority),
                selected: profile.priority == priority,
                onSelected: (_) => CustomerRecords.instance.updatePriority(personId, priority),
              )).toList()),
               SizedBox(height: 18),
              Row(children: [
                 Expanded(child: SectionHeading(title: 'نیازهای مشتری')),
                TextButton.icon(
                  key:  Key('customer-add-need'),
                  onPressed: () => _addNeed(context),
                  icon:  Icon(Icons.add_rounded),
                  label:  Text('افزودن نیاز'),
                ),
              ]),
              if (profile.needs.isEmpty)
                 _CustomerEmpty(message: 'نیازی ثبت نشده است؛ اطلاعات ناقص را حدس نزنید.'),
              for (final need in profile.needs) ...[
                Card(
                  child: ListTile(
                    title: Text('${need.deal} · ${need.propertyType}'),
                    subtitle: Text([
                      if (need.documentType.isNotEmpty) 'نوع سند: ${need.documentType}',
                      if (need.areas.isNotEmpty) 'محدوده: ${need.areas}',
                      if (need.minSize.isNotEmpty || need.maxSize.isNotEmpty)
                        'متراژ: ${need.minSize.isEmpty ? 'نامشخص' : need.minSize} تا ${need.maxSize.isEmpty ? 'نامشخص' : need.maxSize} متر',
                      if (need.budget.isNotEmpty) 'بودجه: ${need.budget}',
                    ].join('\n')),
                    trailing: IconButton(
                      tooltip: 'حذف نیاز',
                      onPressed: () => CustomerRecords.instance.removeNeed(personId, need.id),
                      icon:  Icon(Icons.delete_outline_rounded),
                    ),
                  ),
                ),
                CustomerNeedMatchingSection(personId: personId, need: need),
              ],
              SizedBox(height: 16),
               SectionHeading(title: 'ثبت تعامل'),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final kind in ['تماس', 'پیام', 'یادداشت', 'ارسال فایل', 'بازدید', 'مذاکره'])
                  OutlinedButton(
                    key: Key('customer-log-$kind'),
                    onPressed: () => _log(context, kind),
                    child: Text(kind),
                  ),
              ]),
               SizedBox(height: 18),
               SectionHeading(title: 'تاریخچه تعاملات'),
              if (history.isEmpty)
                 _CustomerEmpty(message: 'هنوز تعاملی ثبت نشده است.'),
              for (final item in history)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading:  Icon(Icons.history_rounded, color: HColors.teal),
                  title: Text(item.kind),
                  subtitle: Text(item.detail),
                  trailing: Text(
                    _customerActivityTime(item.occurredAt),
                    textAlign: TextAlign.end,
                    style:  TextStyle(fontSize: 10, color: HColors.muted),
                  ),
                ),
               SizedBox(height: 8),
               Text(
                'سوابق این نمونه موقت‌اند. ارسال فایل یا بازدید فقط با ثبت صریح کاربر وارد تاریخچه می‌شود.',
                textAlign: TextAlign.center,
                style: TextStyle(color: HColors.muted, fontSize: 11),
              ),
            ],
          ),
        );
      },
    ),
  );
}

class _CustomerEmpty extends StatelessWidget {
  const _CustomerEmpty({required this.message});
  final String message;
  @override
  Widget build(BuildContext context) => Padding(
    padding:  EdgeInsets.symmetric(vertical: 14),
    child: Text(message, textAlign: TextAlign.center,
      style:  TextStyle(color: HColors.muted, fontSize: 12)),
  );
}

class _NeedDraft {
  const _NeedDraft({
    required this.deal,
    required this.propertyType,
    required this.areas,
    required this.budget,
    required this.minSize,
    required this.maxSize,
  });
  final String deal, propertyType, areas, budget, minSize, maxSize;
}

class CustomerNeedDialog extends StatefulWidget {
  const CustomerNeedDialog({super.key});
  @override State<CustomerNeedDialog> createState() => _CustomerNeedDialogState();
}

class _CustomerNeedDialogState extends State<CustomerNeedDialog> {
  final areas = TextEditingController();
  final budget = TextEditingController();
  final minSize = TextEditingController();
  final maxSize = TextEditingController();
  String deal = 'خرید', propertyType = 'نامشخص';

  @override
  void dispose() {
    areas.dispose(); budget.dispose(); minSize.dispose(); maxSize.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title:  Text('ثبت نیاز مشتری'),
    content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
      DropdownButtonFormField<String>(
        key:  Key('need-deal'),
        value: deal,
        decoration:  InputDecoration(labelText: 'نوع معامله'),
        items:  [
          DropdownMenuItem(value: 'خرید', child: Text('خرید')),
          DropdownMenuItem(value: 'اجاره', child: Text('اجاره')),
        ],
        onChanged: (value) => setState(() => deal = value ?? deal),
      ),
      DropdownButtonFormField<String>(
        key:  Key('need-type'),
        value: propertyType,
        decoration:  InputDecoration(labelText: 'نوع ملک'),
        items: [
           DropdownMenuItem(value: 'نامشخص', child: Text('نامشخص')),
          ...propertyTypes.map((type) => DropdownMenuItem(value: type, child: Text(type))),
        ],
        onChanged: (value) => setState(() => propertyType = value ?? propertyType),
      ),
      TextField(controller: areas, decoration:  InputDecoration(labelText: 'محدوده یا محله')),
      TextField(controller: budget,
        inputFormatters:  [PersianThousandsInputFormatter()],
        decoration:  InputDecoration(labelText: 'بودجه یا شرایط مالی')),
      Row(children: [
        Expanded(child: TextField(controller: minSize, keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9۰-۹٠-٩٬,٫.]')),
             PersianThousandsInputFormatter(),
          ],
          decoration:  InputDecoration(labelText: 'حداقل متراژ'))),
         SizedBox(width: 8),
        Expanded(child: TextField(controller: maxSize, keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9۰-۹٠-٩٬,٫.]')),
             PersianThousandsInputFormatter(),
          ],
          decoration:  InputDecoration(labelText: 'حداکثر متراژ'))),
      ]),
       SizedBox(height: 8),
       Text('هر مشتری می‌تواند چند نیاز مستقل داشته باشد؛ موارد نامشخص خالی می‌مانند.',
        style: TextStyle(fontSize: 11, color: HColors.muted)),
    ])),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('انصراف')),
      FilledButton(
        key: const Key('need-save'),
        onPressed: () => Navigator.pop(context, _NeedDraft(
          deal: deal == 'خرید' ? 'فروش' : 'اجاره',
          propertyType: propertyType,
          areas: areas.text,
          budget: budget.text,
          minSize: minSize.text,
          maxSize: maxSize.text,
        )),
        child: const Text('ثبت نیاز'),
      ),
    ],
  );
}

String _customerActivityTime(DateTime utc) {
  final tehran = tehranBusinessDateTime(utc);
  final jalali = JalaliDate.fromGregorian(tehran);
  String two(int value) => value.toString().padLeft(2, '0')
      .split('').map((digit) => '۰۱۲۳۴۵۶۷۸۹'[int.parse(digit)]).join();
  return '${jalali.formatted}\n${two(tehran.hour)}:${two(tehran.minute)}';
}

