import 'package:flutter/material.dart';

import '../../core/theme/hosseini_theme.dart';
import '../../core/utils/contact_actions.dart';
import '../../core/utils/jalali_date.dart';
import '../../core/widgets/section_heading.dart';
import 'record_flows.dart' show DemoRecords, PersonRecord, propertyTypes;

const customerStages = <String>[
  'مشتری جدید',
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
  });

  final int id;
  final String deal, propertyType, areas, budget, minSize, maxSize;
}

class CustomerProfile {
  const CustomerProfile({
    required this.personId,
    this.stage = 'مشتری جدید',
    this.priority = 'عادی',
    this.needs = const <CustomerNeed>[],
    this.budget = '', this.desiredAreaRange = '', this.preferredLocations = '', this.occupation = '',
  });

  final int personId;
  final String stage, priority;
  final List<CustomerNeed> needs;
  final String budget, desiredAreaRange, preferredLocations, occupation;

  CustomerProfile copyWith({String? stage, String? priority, List<CustomerNeed>? needs,
    String? budget, String? desiredAreaRange, String? preferredLocations, String? occupation}) =>
      CustomerProfile(
        personId: personId,
        stage: stage ?? this.stage,
        priority: priority ?? this.priority,
        needs: needs ?? this.needs,
        budget: budget ?? this.budget,
        desiredAreaRange: desiredAreaRange ?? this.desiredAreaRange,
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

  void updateQuickDetails(int personId, {String budget = '', String desiredAreaRange = '',
    String preferredLocations = '', String occupation = ''}) {
    final old = ensureProfile(personId);
    _profiles[personId] = old.copyWith(
      budget: budget.trim(), desiredAreaRange: desiredAreaRange.trim(),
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
  }) {
    if (deal != 'فروش' && deal != 'اجاره') {
      throw ArgumentError.value(deal, 'deal', 'Need must be sale or rent');
    }
    if (propertyType != 'نامشخص' && !propertyTypes.contains(propertyType)) {
      throw ArgumentError.value(propertyType, 'propertyType', 'Unknown property type');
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
    );
    _profiles[personId] = profile.copyWith(needs: List.unmodifiable([...profile.needs, need]));
    final summary = [deal, propertyType, areas.trim(), budget.trim()]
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

class QuickCustomerFormSheet extends StatefulWidget {
  const QuickCustomerFormSheet({super.key, required this.onSaved});
  final void Function(int personId, bool completeProfile) onSaved;
  @override State<QuickCustomerFormSheet> createState() => _QuickCustomerFormSheetState();
}

class _QuickCustomerFormSheetState extends State<QuickCustomerFormSheet> {
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final phone = TextEditingController();
  final budget = TextEditingController();
  final areaRange = TextEditingController();
  final locations = TextEditingController();
  final occupation = TextEditingController();
  bool saving = false;

  @override
  void initState() {
    super.initState();
    final draft = CustomerRecords.instance.quickCustomerDraft;
    name.text = draft['name'] ?? '';
    phone.text = draft['phone'] ?? '';
    budget.text = draft['budget'] ?? '';
    areaRange.text = draft['areaRange'] ?? '';
    locations.text = draft['locations'] ?? '';
    occupation.text = draft['occupation'] ?? '';
  }

  void _closeAndKeepDraft() {
    CustomerRecords.instance.saveQuickCustomerDraft({
      'name': name.text, 'phone': phone.text, 'budget': budget.text,
      'areaRange': areaRange.text, 'locations': locations.text, 'occupation': occupation.text,
    });
    Navigator.pop(context);
  }

  @override
  void dispose() {
    for (final controller in [name, phone, budget, areaRange, locations, occupation]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<int?> _resolvePerson() async {
    final cleanName = name.text.trim();
    final cleanPhone = phone.text.trim();
    final matches = DemoRecords.instance.people.where((person) =>
      person.phone.trim() == cleanPhone ||
      person.name.trim().toLowerCase() == cleanName.toLowerCase()).toList();
    if (matches.isEmpty) {
      return DemoRecords.instance.addPerson(PersonRecord(
        id: 0, name: cleanName, phone: cleanPhone, roles: const {'مشتری'},
        areas: locations.text.trim(),
      ));
    }
    final choice = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('رکورد مشابه پیدا شد'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('برای جلوگیری از ادغام ناخواسته، خودت مشخص کن این شخص همان هویت قبلی است یا باید پرونده جدا ساخته شود.'),
          const SizedBox(height: 8),
          for (final person in matches)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(person.name),
              subtitle: Text(person.phone),
              onTap: () => Navigator.pop(dialogContext, person.id),
            ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, -1),
            child: const Text('ساخت پرونده جدا')),
          TextButton(onPressed: () => Navigator.pop(dialogContext),
            child: const Text('بازگشت')),
        ],
      ),
    );
    if (choice == null) return null;
    if (choice == -1) {
      return DemoRecords.instance.addPerson(PersonRecord(
        id: 0, name: cleanName, phone: cleanPhone, roles: const {'مشتری'},
        areas: locations.text.trim(),
      ));
    }
    final existing = DemoRecords.instance.people.firstWhere((person) => person.id == choice);
    if (!existing.roles.contains('مشتری')) {
      DemoRecords.instance.updatePerson(existing.copyWith(roles: {...existing.roles, 'مشتری'}));
    }
    return choice;
  }

  Future<void> _save() async {
    if (saving || !formKey.currentState!.validate()) return;
    setState(() => saving = true);
    try {
      final personId = await _resolvePerson();
      if (!mounted || personId == null) return;
      CustomerRecords.instance.updateQuickDetails(
        personId, budget: budget.text, desiredAreaRange: areaRange.text,
        preferredLocations: locations.text, occupation: occupation.text,
      );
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
      widget.onSaved(personId, completeProfile);
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('ثبت مشتری انجام نشد: $error')),
      );
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: IconButton(
        tooltip: 'بازگشت و نگه‌داری پیش‌نویس',
        onPressed: _closeAndKeepDraft,
        icon: const Icon(Icons.arrow_back_rounded),
      ),
      title: const Text('ثبت سریع مشتری'),
    ),
    body: Form(
      key: formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
        children: [
          const Text('اطلاعات هویتی', style: TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          TextFormField(
            key: const Key('quick-customer-name'), controller: name,
            validator: (value) => value == null || value.trim().isEmpty ? 'نام مشتری الزامی است.' : null,
            decoration: const InputDecoration(labelText: 'نام و نام خانوادگی *'),
          ),
          const SizedBox(height: 10),
          TextFormField(
            key: const Key('quick-customer-phone'), controller: phone,
            keyboardType: TextInputType.phone,
            validator: (value) {
              if (value == null || value.trim().isEmpty) return 'شماره موبایل الزامی است.';
              if (!ContactActions.canUsePhone(value)) return 'قالب شماره موبایل معتبر نیست.';
              return null;
            },
            decoration: const InputDecoration(labelText: 'شماره موبایل *'),
          ),
          const SizedBox(height: 18),
          const Text('اطلاعات تکمیلی اختیاری', style: TextStyle(fontWeight: FontWeight.w800)),
          TextFormField(key: const Key('quick-customer-budget'), controller: budget,
            decoration: const InputDecoration(labelText: 'بودجه یا توان مالی')),
          TextFormField(key: const Key('quick-customer-area-range'), controller: areaRange,
            decoration: const InputDecoration(labelText: 'محدوده متراژ موردنظر')),
          TextFormField(key: const Key('quick-customer-locations'), controller: locations,
            decoration: const InputDecoration(labelText: 'محدوده یا محله‌های ترجیحی')),
          TextFormField(key: const Key('quick-customer-occupation'), controller: occupation,
            decoration: const InputDecoration(labelText: 'شرکت یا شغل')),
          const SizedBox(height: 18),
          FilledButton.icon(
            key: const Key('quick-customer-save'),
            onPressed: saving ? null : _save,
            icon: saving ? const SizedBox(width: 17, height: 17, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.check_rounded),
            label: const Text('ثبت مشتری'),
          ),
          const SizedBox(height: 8),
          const Text('شماره یا نام مشابه فقط برای هشدار استفاده می‌شود؛ هیچ هویتی بدون انتخاب صریح ادغام نمی‌شود.',
            textAlign: TextAlign.center, style: TextStyle(color: HColors.muted, fontSize: 10, height: 1.6)),
        ],
      ),
    ),
  );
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
                  margin: const EdgeInsets.only(bottom: 9),
                  child: ListTile(
                    onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                      builder: (_) => CustomerDetailScreen(personId: person.id),
                    )),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    leading: CircleAvatar(
                      backgroundColor: HColors.gold.withValues(alpha: .18),
                      child: const Icon(Icons.person_outline_rounded, color: HColors.gold),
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
              const Padding(
                padding: EdgeInsets.all(28),
                child: Text('مشتری‌ای با این مشخصات پیدا نشد.', textAlign: TextAlign.center),
              ),
            const Text(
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
          appBar: AppBar(title: const Text('پرونده مشتری')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
            children: [
              CircleAvatar(
                radius: 34,
                backgroundColor: HColors.gold.withValues(alpha: .18),
                child: const Icon(Icons.person_outline_rounded, size: 34, color: HColors.gold),
              ),
              const SizedBox(height: 10),
              Text(person.name, textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              Text(person.phone, textAlign: TextAlign.center,
                style: const TextStyle(color: HColors.muted)),
              const SizedBox(height: 18),
              if ([profile.budget, profile.desiredAreaRange, profile.preferredLocations, profile.occupation].any((value) => value.trim().isNotEmpty)) ...[
                const SectionHeading(title: 'اطلاعات اولیه ثبت‌شده'),
                if (profile.budget.isNotEmpty) ListTile(dense: true, title: const Text('بودجه'), subtitle: Text(profile.budget)),
                if (profile.desiredAreaRange.isNotEmpty) ListTile(dense: true, title: const Text('محدوده متراژ'), subtitle: Text(profile.desiredAreaRange)),
                if (profile.preferredLocations.isNotEmpty) ListTile(dense: true, title: const Text('محدوده‌های ترجیحی'), subtitle: Text(profile.preferredLocations)),
                if (profile.occupation.isNotEmpty) ListTile(dense: true, title: const Text('شرکت یا شغل'), subtitle: Text(profile.occupation)),
              ],
              const SectionHeading(title: 'مرحله کاری'),
              DropdownButtonFormField<String>(
                key: const Key('customer-stage'),
                value: profile.stage,
                decoration: const InputDecoration(labelText: 'مرحله مشتری'),
                items: customerStages.map((stage) =>
                  DropdownMenuItem(value: stage, child: Text(stage))).toList(),
                onChanged: (value) {
                  if (value != null) CustomerRecords.instance.updateStage(personId, value);
                },
              ),
              const SizedBox(height: 12),
              const Text('اولویت', style: TextStyle(fontWeight: FontWeight.w700)),
              Wrap(spacing: 8, children: customerPriorities.map((priority) => ChoiceChip(
                key: Key('customer-priority-$priority'),
                label: Text(priority),
                selected: profile.priority == priority,
                onSelected: (_) => CustomerRecords.instance.updatePriority(personId, priority),
              )).toList()),
              const SizedBox(height: 18),
              Row(children: [
                const Expanded(child: SectionHeading(title: 'نیازهای مشتری')),
                TextButton.icon(
                  key: const Key('customer-add-need'),
                  onPressed: () => _addNeed(context),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('افزودن نیاز'),
                ),
              ]),
              if (profile.needs.isEmpty)
                const _CustomerEmpty(message: 'نیازی ثبت نشده است؛ اطلاعات ناقص را حدس نزنید.'),
              for (final need in profile.needs)
                Card(
                  child: ListTile(
                    title: Text('${need.deal} · ${need.propertyType}'),
                    subtitle: Text([
                      if (need.areas.isNotEmpty) 'محدوده: ${need.areas}',
                      if (need.minSize.isNotEmpty || need.maxSize.isNotEmpty)
                        'متراژ: ${need.minSize.isEmpty ? 'نامشخص' : need.minSize} تا ${need.maxSize.isEmpty ? 'نامشخص' : need.maxSize}',
                      if (need.budget.isNotEmpty) 'بودجه: ${need.budget}',
                    ].join('\n')),
                    trailing: IconButton(
                      tooltip: 'حذف نیاز',
                      onPressed: () => CustomerRecords.instance.removeNeed(personId, need.id),
                      icon: const Icon(Icons.delete_outline_rounded),
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              const SectionHeading(title: 'ثبت تعامل'),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final kind in ['تماس', 'پیام', 'یادداشت', 'ارسال فایل', 'بازدید', 'مذاکره'])
                  OutlinedButton(
                    key: Key('customer-log-$kind'),
                    onPressed: () => _log(context, kind),
                    child: Text(kind),
                  ),
              ]),
              const SizedBox(height: 18),
              const SectionHeading(title: 'تاریخچه تعاملات'),
              if (history.isEmpty)
                const _CustomerEmpty(message: 'هنوز تعاملی ثبت نشده است.'),
              for (final item in history)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.history_rounded, color: HColors.teal),
                  title: Text(item.kind),
                  subtitle: Text(item.detail),
                  trailing: Text(
                    _customerActivityTime(item.occurredAt),
                    textAlign: TextAlign.end,
                    style: const TextStyle(fontSize: 10, color: HColors.muted),
                  ),
                ),
              const SizedBox(height: 8),
              const Text(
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
    padding: const EdgeInsets.symmetric(vertical: 14),
    child: Text(message, textAlign: TextAlign.center,
      style: const TextStyle(color: HColors.muted, fontSize: 12)),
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
    title: const Text('ثبت نیاز مشتری'),
    content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
      DropdownButtonFormField<String>(
        key: const Key('need-deal'),
        value: deal,
        decoration: const InputDecoration(labelText: 'نوع معامله'),
        items: const [
          DropdownMenuItem(value: 'خرید', child: Text('خرید')),
          DropdownMenuItem(value: 'اجاره', child: Text('اجاره')),
        ],
        onChanged: (value) => setState(() => deal = value ?? deal),
      ),
      DropdownButtonFormField<String>(
        key: const Key('need-type'),
        value: propertyType,
        decoration: const InputDecoration(labelText: 'نوع ملک'),
        items: [
          const DropdownMenuItem(value: 'نامشخص', child: Text('نامشخص')),
          ...propertyTypes.map((type) => DropdownMenuItem(value: type, child: Text(type))),
        ],
        onChanged: (value) => setState(() => propertyType = value ?? propertyType),
      ),
      TextField(controller: areas, decoration: const InputDecoration(labelText: 'محدوده یا محله')),
      TextField(controller: budget, decoration: const InputDecoration(labelText: 'بودجه یا شرایط مالی')),
      Row(children: [
        Expanded(child: TextField(controller: minSize, keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'حداقل متراژ'))),
        const SizedBox(width: 8),
        Expanded(child: TextField(controller: maxSize, keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'حداکثر متراژ'))),
      ]),
      const SizedBox(height: 8),
      const Text('هر مشتری می‌تواند چند نیاز مستقل داشته باشد؛ موارد نامشخص خالی می‌مانند.',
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
