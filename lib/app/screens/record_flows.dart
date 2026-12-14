import 'package:flutter/material.dart';
import '../../core/theme/hosseini_theme.dart';
import '../../core/widgets/section_heading.dart';

class PropertyRecord {
  const PropertyRecord({required this.id, required this.title, required this.type, required this.deal,
    required this.neighborhood, required this.size, required this.price, required this.status, this.notes = ''});
  final int id;
  final String title, type, deal, neighborhood, size, price, status, notes;
  PropertyRecord copyWith({String? title, String? type, String? deal, String? neighborhood,
    String? size, String? price, String? status, String? notes}) => PropertyRecord(
      id: id, title: title ?? this.title, type: type ?? this.type, deal: deal ?? this.deal,
      neighborhood: neighborhood ?? this.neighborhood, size: size ?? this.size,
      price: price ?? this.price, status: status ?? this.status, notes: notes ?? this.notes);
}

class PersonRecord {
  const PersonRecord({required this.id, required this.name, required this.phone,
    required this.roles, required this.areas, this.notes = ''});
  final int id;
  final String name, phone, areas, notes;
  final Set<String> roles;
  PersonRecord copyWith({String? name, String? phone, Set<String>? roles, String? areas, String? notes}) =>
    PersonRecord(id: id, name: name ?? this.name, phone: phone ?? this.phone,
      roles: roles ?? this.roles, areas: areas ?? this.areas, notes: notes ?? this.notes);
}

class DemoRecords extends ChangeNotifier {
  DemoRecords._();
  static final instance = DemoRecords._();
  int _nextPropertyId = 5, _nextPersonId = 4;
  final List<PropertyRecord> properties = [
    const PropertyRecord(id: 1, title: 'دفتر اداری نوساز', type: 'اداری', deal: 'فروش', neighborhood: 'ونک', size: '۱۸۵', price: '۱۲۵ میلیارد تومان', status: 'فعال'),
    const PropertyRecord(id: 2, title: 'واحد اداری بازسازی‌شده', type: 'اداری', deal: 'اجاره', neighborhood: 'جردن', size: '۱۳۰', price: 'رهن ۵ میلیارد · اجاره ۱۲۰ میلیون', status: 'فعال'),
    const PropertyRecord(id: 3, title: 'مستقلات اداری', type: 'مستقلات', deal: 'فروش', neighborhood: 'پارک‌وی', size: '۲۴۰', price: 'قیمت توافقی', status: 'نیازمند بررسی'),
    const PropertyRecord(id: 4, title: 'واحد اداری لوکس', type: 'اداری', deal: 'اجاره', neighborhood: 'محمودیه', size: '۱۶۰', price: 'رهن ۸ میلیارد · اجاره ۸۰ میلیون', status: 'فعال'),
  ];
  final List<PersonRecord> people = [
    const PersonRecord(id: 1, name: 'مشتری نمونه اول', phone: '۰۹۱۲ ۰۰۰ ۰۰۰۱', roles: {'مشتری'}, areas: 'ونک و جردن'),
    const PersonRecord(id: 2, name: 'مالک نمونه دوم', phone: '۰۹۱۲ ۰۰۰ ۰۰۰۲', roles: {'مالک'}, areas: 'پارک‌وی'),
    const PersonRecord(id: 3, name: 'شخص نمونه سوم', phone: '۰۹۳۵ ۰۰۰ ۰۰۰۳', roles: {'مالک', 'مشتری'}, areas: 'محمودیه'),
  ];
  void addProperty(PropertyRecord value) {
    properties.insert(0, PropertyRecord(id: _nextPropertyId++, title: value.title, type: value.type,
      deal: value.deal, neighborhood: value.neighborhood, size: value.size, price: value.price,
      status: value.status, notes: value.notes));
    notifyListeners();
  }
  void updateProperty(PropertyRecord value) {
    final i = properties.indexWhere((e) => e.id == value.id);
    if (i >= 0) properties[i] = value;
    notifyListeners();
  }
  void addPerson(PersonRecord value) {
    people.insert(0, PersonRecord(id: _nextPersonId++, name: value.name, phone: value.phone,
      roles: Set.unmodifiable(value.roles), areas: value.areas, notes: value.notes));
    notifyListeners();
  }
  void updatePerson(PersonRecord value) {
    final i = people.indexWhere((e) => e.id == value.id);
    if (i >= 0) people[i] = value;
    notifyListeners();
  }
}

class PropertiesScreen extends StatefulWidget {
  const PropertiesScreen({super.key});
  @override State<PropertiesScreen> createState() => _PropertiesScreenState();
}
class _PropertiesScreenState extends State<PropertiesScreen> {
  String query = '', filter = 'همه';
  @override Widget build(BuildContext context) => AnimatedBuilder(
    animation: DemoRecords.instance,
    builder: (context, _) {
      final rows = DemoRecords.instance.properties.where((p) =>
        (filter == 'همه' || p.deal == filter) &&
        '${p.title} ${p.neighborhood} ${p.type} ${p.size} ${p.price}'.toLowerCase().contains(query.toLowerCase())).toList();
      return ListView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 100), children: [
        const SectionHeading(title: 'پرونده املاک', subtitle: 'جست‌وجو، بررسی و مدیریت فایل‌ها'),
        TextField(onChanged: (v) => setState(() => query = v),
          decoration: const InputDecoration(hintText: 'عنوان، محله یا مشخصات', prefixIcon: Icon(Icons.search_rounded))),
        const SizedBox(height: 10),
        Wrap(spacing: 8, children: ['همه', 'فروش', 'اجاره'].map((v) =>
          ChoiceChip(label: Text(v), selected: filter == v, onSelected: (_) => setState(() => filter = v))).toList()),
        const SizedBox(height: 12),
        Text('${rows.length} پرونده نمونه', style: const TextStyle(color: HColors.muted, fontSize: 12)),
        const SizedBox(height: 8),
        for (final p in rows) Card(margin: const EdgeInsets.only(bottom: 9), child: ListTile(
          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => PropertyDetailScreen(id: p.id))),
          contentPadding: const EdgeInsets.all(12),
          leading: Container(width: 46, height: 46, decoration: BoxDecoration(color: HColors.teal.withValues(alpha: .12), borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.apartment_rounded, color: HColors.teal)),
          title: Text(p.title, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text('${p.neighborhood} · ${p.size} متر\n${p.price}', style: const TextStyle(height: 1.7)),
          isThreeLine: true,
          trailing: Text(p.deal, style: const TextStyle(color: HColors.gold, fontSize: 11, fontWeight: FontWeight.bold)))),
        if (rows.isEmpty) const Padding(padding: EdgeInsets.all(28), child: Text('موردی با این مشخصات پیدا نشد.', textAlign: TextAlign.center)),
        const Text('تمام پرونده‌های این نسخه نمونه و موقت هستند؛ اطلاعات واقعی وارد نکنید.', textAlign: TextAlign.center,
          style: TextStyle(color: HColors.muted, fontSize: 11)),
      ]);
    });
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
      return ListView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 100), children: [
        const SectionHeading(title: 'اشخاص و ارتباطات', subtitle: 'هر شخص یک هویت با نقش‌های قابل ترکیب'),
        TextField(onChanged: (v) => setState(() => query = v),
          decoration: const InputDecoration(hintText: 'جست‌وجوی نام یا شماره تماس', prefixIcon: Icon(Icons.search_rounded))),
        const SizedBox(height: 10),
        Wrap(spacing: 7, children: ['همه', 'مالک', 'مشتری'].map((v) =>
          ChoiceChip(label: Text(v), selected: filter == v, onSelected: (_) => setState(() => filter = v))).toList()),
        const SizedBox(height: 12),
        for (final p in rows) Card(margin: const EdgeInsets.only(bottom: 9), child: ListTile(
          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => PersonDetailScreen(id: p.id))),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          leading: CircleAvatar(backgroundColor: HColors.gold.withValues(alpha: .18),
            child: const Icon(Icons.person_outline_rounded, color: HColors.gold)),
          title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text('${p.roles.join(' و ')} · ${p.areas}\n${p.phone}', style: const TextStyle(height: 1.7)),
          isThreeLine: true, trailing: const Icon(Icons.chevron_left_rounded))),
        if (rows.isEmpty) const Padding(padding: EdgeInsets.all(28), child: Text('شخصی پیدا نشد.', textAlign: TextAlign.center)),
        const Text('شماره‌های نمونه‌اند. شماره مشترک به‌تنهایی دلیل ادغام هویت نیست.', textAlign: TextAlign.center,
          style: TextStyle(color: HColors.muted, fontSize: 11)),
      ]);
    });
}

class PropertyDetailScreen extends StatelessWidget {
  const PropertyDetailScreen({super.key, required this.id});
  final int id;
  @override Widget build(BuildContext context) => AnimatedBuilder(
    animation: DemoRecords.instance,
    builder: (context, _) {
      final matches = DemoRecords.instance.properties.where((p) => p.id == id);
      if (matches.isEmpty) return const Scaffold(body: Center(child: Text('پرونده پیدا نشد.')));
      final p = matches.first;
      return Scaffold(
        appBar: AppBar(title: const Text('جزئیات ملک'), actions: [
          IconButton(tooltip: 'ویرایش پرونده', onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => PropertyFormScreen(existing: p))),
            icon: const Icon(Icons.edit_outlined)),
        ]),
        body: ListView(padding: const EdgeInsets.all(18), children: [
          Container(height: 150, decoration: BoxDecoration(borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(colors: [HColors.midnight, Color(0xFF536B70)])),
            child: const Center(child: Icon(Icons.apartment_rounded, color: Colors.white70, size: 58))),
          const SizedBox(height: 18),
          Text(p.title, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
          const SizedBox(height: 5),
          Text('${p.neighborhood} · ${p.type}', style: const TextStyle(color: HColors.muted)),
          const SizedBox(height: 14),
          _InfoCard(items: [('نوع معامله', p.deal), ('متراژ', '${p.size} متر'), ('قیمت اعلامی', p.price), ('وضعیت', p.status)]),
          if (p.notes.isNotEmpty) ...[const SizedBox(height: 12), _InfoCard(items: [('توضیحات', p.notes)])],
          const SizedBox(height: 14),
          const Text('پرونده نمایشی؛ هنوز به اطلاعات سرور متصل نیست.', textAlign: TextAlign.center,
            style: TextStyle(color: HColors.muted, fontSize: 11)),
        ]),
      );
    });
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
        appBar: AppBar(title: const Text('پرونده شخص'), actions: [
          IconButton(tooltip: 'ویرایش شخص', onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => PersonFormScreen(existing: p))),
            icon: const Icon(Icons.edit_outlined)),
        ]),
        body: ListView(padding: const EdgeInsets.all(18), children: [
          CircleAvatar(radius: 38, backgroundColor: HColors.gold.withValues(alpha: .18),
            child: const Icon(Icons.person_outline_rounded, size: 38, color: HColors.gold)),
          const SizedBox(height: 15),
          Text(p.name, textAlign: TextAlign.center, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
          const SizedBox(height: 5),
          Text(p.roles.join(' و '), textAlign: TextAlign.center, style: const TextStyle(color: HColors.muted)),
          const SizedBox(height: 18),
          _InfoCard(items: [('شماره تماس', p.phone), ('نقش‌ها', p.roles.join('، ')), ('محدوده موردنظر', p.areas)]),
          if (p.notes.isNotEmpty) ...[const SizedBox(height: 12), _InfoCard(items: [('یادداشت', p.notes)])],
          const SizedBox(height: 14),
          const Text('پرونده شخص نمونه است؛ سوابق تماس و ارتباطات هنوز متصل نیستند.', textAlign: TextAlign.center,
            style: TextStyle(color: HColors.muted, fontSize: 11)),
        ]),
      );
    });
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.items});
  final List<(String, String)> items;
  @override Widget build(BuildContext context) => Card(child: Padding(padding: const EdgeInsets.all(16),
    child: Column(children: [
      for (var i = 0; i < items.length; i++) ...[
        if (i > 0) const Divider(height: 20),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 105, child: Text(items[i].$1, style: const TextStyle(color: HColors.muted, fontSize: 12))),
          Expanded(child: Text(items[i].$2, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
        ]),
      ],
    ])));
}

class PropertyFormScreen extends StatefulWidget {
  const PropertyFormScreen({super.key, this.existing});
  final PropertyRecord? existing;
  @override State<PropertyFormScreen> createState() => _PropertyFormScreenState();
}
class _PropertyFormScreenState extends State<PropertyFormScreen> {
  final formKey = GlobalKey<FormState>();
  late final title = TextEditingController(text: widget.existing?.title ?? '');
  late final neighborhood = TextEditingController(text: widget.existing?.neighborhood ?? '');
  late final size = TextEditingController(text: widget.existing?.size ?? '');
  late final price = TextEditingController(text: widget.existing?.price ?? '');
  late final notes = TextEditingController(text: widget.existing?.notes ?? '');
  late String type = widget.existing?.type ?? 'اداری';
  late String deal = widget.existing?.deal ?? 'فروش';
  late String status = widget.existing?.status ?? 'فعال';
  @override void dispose() { title.dispose(); neighborhood.dispose(); size.dispose(); price.dispose(); notes.dispose(); super.dispose(); }
  String? requiredValue(String? v) => v == null || v.trim().isEmpty ? 'این فیلد الزامی است.' : null;
  void save() {
    if (!formKey.currentState!.validate()) return;
    final old = widget.existing;
    final value = PropertyRecord(id: old?.id ?? 0, title: title.text.trim(), type: type, deal: deal,
      neighborhood: neighborhood.text.trim(), size: size.text.trim(), price: price.text.trim(),
      status: status, notes: notes.text.trim());
    if (old == null) { DemoRecords.instance.addProperty(value); }
    else { DemoRecords.instance.updateProperty(value); }
    Navigator.pop(context);
  }
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.existing == null ? 'ثبت ملک جدید' : 'ویرایش پرونده ملک')),
    body: Form(key: formKey, child: ListView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 30), children: [
      const Text('مشخصات اصلی', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
      const SizedBox(height: 14),
      TextFormField(key: const Key('property-title'), controller: title, validator: requiredValue,
        decoration: const InputDecoration(labelText: 'عنوان پرونده', hintText: 'مثلاً دفتر اداری نوساز')),
      const SizedBox(height: 12),
      DropdownButtonFormField<String>(value: type, decoration: const InputDecoration(labelText: 'نوع ملک'),
        items: ['آپارتمان', 'اداری', 'مستقلات', 'زمین', 'کلنگی'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
        onChanged: (v) => setState(() => type = v ?? type)),
      const SizedBox(height: 12),
      DropdownButtonFormField<String>(value: deal, decoration: const InputDecoration(labelText: 'نوع معامله'),
        items: ['فروش', 'اجاره'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
        onChanged: (v) => setState(() => deal = v ?? deal)),
      const SizedBox(height: 12),
      TextFormField(key: const Key('property-neighborhood'), controller: neighborhood, validator: requiredValue, decoration: const InputDecoration(labelText: 'محله')),
      const SizedBox(height: 12),
      TextFormField(key: const Key('property-size'), controller: size, validator: requiredValue, keyboardType: TextInputType.number,
        decoration: const InputDecoration(labelText: 'متراژ (متر)')),
      const SizedBox(height: 12),
      TextFormField(key: const Key('property-price'), controller: price, validator: requiredValue, decoration: const InputDecoration(labelText: 'قیمت یا شرایط مالی', hintText: 'به تومان')),
      const SizedBox(height: 12),
      DropdownButtonFormField<String>(value: status, decoration: const InputDecoration(labelText: 'وضعیت پرونده'),
        items: ['فعال', 'متوقف', 'فروخته‌شده', 'اجاره‌رفته', 'ناموجود', 'بایگانی'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
        onChanged: (v) => setState(() => status = v ?? status)),
      const SizedBox(height: 12),
      TextFormField(controller: notes, minLines: 3, maxLines: 5, decoration: const InputDecoration(labelText: 'توضیحات (اختیاری)', alignLabelWithHint: true)),
      const SizedBox(height: 20),
      FilledButton.icon(key: const Key('property-save'), onPressed: save, icon: const Icon(Icons.check_rounded),
        label: Text(widget.existing == null ? 'ثبت در نمونه موقت' : 'ذخیره تغییرات موقت')),
      const SizedBox(height: 10),
      const Text('اطلاعات فقط تا زمان بسته‌شدن برنامه در حافظه موقت می‌ماند؛ ذخیره دائمی انجام نمی‌شود.',
        textAlign: TextAlign.center, style: TextStyle(color: HColors.muted, fontSize: 11)),
    ])),
  );
}

class PersonFormScreen extends StatefulWidget {
  const PersonFormScreen({super.key, this.existing});
  final PersonRecord? existing;
  @override State<PersonFormScreen> createState() => _PersonFormScreenState();
}
class _PersonFormScreenState extends State<PersonFormScreen> {
  final formKey = GlobalKey<FormState>();
  late final name = TextEditingController(text: widget.existing?.name ?? '');
  late final phone = TextEditingController(text: widget.existing?.phone ?? '');
  late final areas = TextEditingController(text: widget.existing?.areas ?? '');
  late final notes = TextEditingController(text: widget.existing?.notes ?? '');
  late Set<String> roles = {...?widget.existing?.roles};
  @override void dispose() { name.dispose(); phone.dispose(); areas.dispose(); notes.dispose(); super.dispose(); }
  String? requiredValue(String? v) => v == null || v.trim().isEmpty ? 'این فیلد الزامی است.' : null;
  String? validatePhone(String? v) {
    if (v == null || v.trim().isEmpty) return 'شماره تماس الزامی است.';
    if (!RegExp(r'^[0-9۰-۹+() -]{7,22}$').hasMatch(v.trim())) return 'قالب شماره تماس را بررسی کنید.';
    return null;
  }
  void save() {
    if (!formKey.currentState!.validate()) return;
    if (roles.isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('حداقل یک نقش انتخاب کنید.'))); return; }
    final old = widget.existing;
    final value = PersonRecord(id: old?.id ?? 0, name: name.text.trim(), phone: phone.text.trim(),
      roles: Set.unmodifiable(roles), areas: areas.text.trim(), notes: notes.text.trim());
    if (old == null) DemoRecords.instance.addPerson(value); else DemoRecords.instance.updatePerson(value);
    Navigator.pop(context);
  }
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.existing == null ? 'ثبت شخص جدید' : 'ویرایش پرونده شخص')),
    body: Form(key: formKey, child: ListView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 30), children: [
      const Text('اطلاعات هویتی', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
      const SizedBox(height: 14),
      TextFormField(key: const Key('person-name'), controller: name, validator: requiredValue,
        decoration: const InputDecoration(labelText: 'نام و نام خانوادگی')),
      const SizedBox(height: 12),
      TextFormField(key: const Key('person-phone'), controller: phone, validator: validatePhone, keyboardType: TextInputType.phone,
        decoration: const InputDecoration(labelText: 'شماره تماس')),
      const SizedBox(height: 18),
      const Text('نقش‌های این شخص', style: TextStyle(fontWeight: FontWeight.w700)),
      const SizedBox(height: 8),
      Wrap(spacing: 8, children: ['مالک', 'مشتری'].map((role) => FilterChip(
        label: Text(role), selected: roles.contains(role),
        onSelected: (selected) => setState(() { if (selected) { roles.add(role); } else { roles.remove(role); } }),
      )).toList()),
      const SizedBox(height: 12),
      TextFormField(controller: areas, decoration: const InputDecoration(labelText: 'محله‌ها یا محدوده‌های موردنظر')),
      const SizedBox(height: 12),
      TextFormField(controller: notes, minLines: 3, maxLines: 5,
        decoration: const InputDecoration(labelText: 'یادداشت (اختیاری)', alignLabelWithHint: true)),
      const SizedBox(height: 20),
      FilledButton.icon(key: const Key('person-save'), onPressed: save, icon: const Icon(Icons.check_rounded),
        label: Text(widget.existing == null ? 'ثبت در نمونه موقت' : 'ذخیره تغییرات موقت')),
      const SizedBox(height: 10),
      const Text('شماره تماس به‌تنهایی هویت اشخاص را ادغام نمی‌کند. داده‌ها فقط موقت‌اند.',
        textAlign: TextAlign.center, style: TextStyle(color: HColors.muted, fontSize: 11)),
    ])),
  );
}
