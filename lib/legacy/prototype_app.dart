import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Archived prototype entrypoint; active entrypoint is lib/main.dart.
void legacyMain() => runApp(const App());

const teal = Color(0xFF4A808C);
const ink = Color(0xFF1F2F3D);
const bg = Color(0xFFEFF1F3);
const areas = ['ونک', 'جردن', 'پارک‌وی', 'محمودیه', 'سایر'];
typedef Item = Map<String, dynamic>;

List<String> photosOf(Item p) => List<String>.from(p['photos'] ?? const []);

/// Conservative prototype matching: unknown values stay unknown, and rent
/// is not converted using an unapproved deposit/rent ratio.
String matchStatus(Item property, Item client) {
  final propertyDeal = property['deal'];
  final clientDeal = client['deal'];
  if (propertyDeal == null || clientDeal == null) return 'اطلاعات معامله ناقص';
  if ((propertyDeal == 'اجاره') != (clientDeal == 'اجاره')) return 'نامنطبق';

  var unknown = false;
  final clientArea = client['area'];
  final propertyArea = property['area'];
  if (clientArea == null || propertyArea == null) {
    unknown = true;
  } else if (clientArea != propertyArea) {
    return 'نامنطبق';
  }

  final propertySize = number(property['size']);
  final minimumSize = number(client['size']);
  if (propertySize == null || minimumSize == null) {
    unknown = true;
  } else if (propertySize < minimumSize) {
    return 'نامنطبق';
  }

  if (propertyDeal == 'فروش') {
    final budget = number(client['budget']);
    final price = number(property['price']);
    if (budget == null || price == null) {
      unknown = true;
    } else if (price > budget) {
      return 'نامنطبق';
    }
  } else {
    // Rent budget is a full-deposit equivalent. Until an approved conversion
    // rule exists, the rent-budget criterion remains unknown.
    unknown = true;
  }

  return unknown ? 'نیازمند تکمیل اطلاعات' : 'تطبیق کامل معیارهای مشخص';
}

String en(String t) {
  for (var i = 0; i < 10; i++) {
    t = t.replaceAll('۰۱۲۳۴۵۶۷۸۹'[i], '$i').replaceAll('٠١٢٣٤٥٦٧٨٩'[i], '$i');
  }
  return t.replaceAll(',', '').replaceAll('٬', '').trim();
}

String fa(Object? v) => '${v ?? ''}'
    .replaceAllMapped(RegExp(r'\d'), (m) => '۰۱۲۳۴۵۶۷۸۹'[int.parse(m[0]!)]);
double? number(Object? v) => double.tryParse('${v ?? ''}');
String money(Object? v) {
  final n = number(v);
  if (n == null) return 'نامشخص';
  final s = n.round().toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => '٬');
  return '${fa(s)} تومان';
}

String priceText(Item p) => p['deal'] == 'اجاره'
    ? 'رهن ${money(p['deposit'])}\nاجاره ${money(p['rent'])}'
    : money(p['price']);

class F {
  final String key, label;
  final List<String>? options;
  final bool numeric;
  final String? deal;
  const F(this.key, this.label,
      {this.options, this.numeric = false, this.deal});
}

const forms = <String, List<F>>{
  'properties': [
    F('title', 'عنوان فایل'),
    F('deal', 'نوع معامله', options: ['فروش', 'اجاره']),
    F('area', 'منطقه', options: areas),
    F('address', 'آدرس'),
    F('size', 'متراژ', numeric: true),
    F('price', 'قیمت فروش (تومان)', numeric: true, deal: 'فروش'),
    F('deposit', 'رهن (تومان)', numeric: true, deal: 'اجاره'),
    F('rent', 'اجاره ماهانه (تومان)', numeric: true, deal: 'اجاره'),
    F('rooms', 'تعداد اتاق', numeric: true),
    F('parking', 'تعداد پارکینگ', numeric: true),
    F('owner', 'نام مالک'),
    F('phone', 'تلفن مالک', numeric: true),
  ],
  'clients': [
    F('title', 'نام مشتری'),
    F('phone', 'تلفن', numeric: true),
    F('deal', 'درخواست', options: ['خرید', 'اجاره']),
    F('area', 'منطقه', options: areas),
    F('size', 'حداقل متراژ', numeric: true),
    F('budget', 'بودجه (برای اجاره: معادل رهن کامل)', numeric: true),
  ],
  'tasks': [
    F('title', 'کار (مثلاً تماس با آقای محمدی)'),
    F('time', 'ساعت'),
    F('note', 'توضیح'),
  ],
};
const names = {'properties': 'فایل', 'clients': 'مشتری', 'tasks': 'کار'};

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: teal, primary: teal),
            scaffoldBackgroundColor: bg),
        locale: const Locale('fa'),
        supportedLocales: const [Locale('fa')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const Shell(),
      );
}

Widget box(Widget child, {VoidCallback? onTap, double pad = 14}) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        elevation: 3,
        shadowColor: Colors.black26,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
            onTap: onTap,
            child: Padding(padding: EdgeInsets.all(pad), child: child)),
      ),
    );

Widget head(String t) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 10),
      child: Text(t,
          style: const TextStyle(
              fontSize: 19, fontWeight: FontWeight.bold, color: ink)),
    );

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  final data = <String, List<Item>>{
    'properties': [],
    'clients': [],
    'tasks': []
  };
  SharedPreferences? prefs;
  int tab = 0;
  String query = '';

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      for (final k in data.keys) {
        final raw = p.getString(k);
        if (raw != null) data[k] = List<Item>.from(jsonDecode(raw));
      }
      if (!mounted) return;
      setState(() => prefs = p);
    });
  }

  Future<void> edit(String kind, [Item? old]) async {
    final result = await Navigator.push<Object>(context,
        MaterialPageRoute(builder: (_) => FormPage(kind: kind, old: old)));
    if (result == null || !mounted) return;
    final list = data[kind]!;
    setState(() {
      final i = old == null ? -1 : list.indexOf(old);
      if (i >= 0) {
        list[i] = result as Item;
      } else {
        list.insert(0, result as Item);
      }
    });
    await prefs?.setString(kind, jsonEncode(list));
  }

  bool found(Item x) => x.entries
      .where((e) => e.key != 'photos')
      .map((e) => e.value)
      .join(' ')
      .contains(query);

  Widget property(Item p) => box(
        Row(children: [
          if (photosOf(p).isNotEmpty)
            photo(photosOf(p).first, 82)
          else
            Container(
              width: 82,
              height: 82,
              decoration: BoxDecoration(
                  color: teal.withAlpha(30),
                  borderRadius: BorderRadius.circular(14)),
              child: const Icon(Icons.apartment, color: teal, size: 34),
            ),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${p['title']}',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, color: ink)),
              Text(
                  '${p['deal']} · ${p['area'] ?? ''} · ${fa(p['size'] ?? '؟')} متر'),
              Text(priceText(p), style: const TextStyle(color: teal)),
              Text(
                  'اتاق ${fa(p['rooms'] ?? '؟')} · پارکینگ ${fa(p['parking'] ?? '؟')}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ]),
          ),
        ]),
        onTap: () => edit('properties', p),
      );

  Widget stat(String label, int count, IconData icon, int to) => Expanded(
        child: box(
          Column(children: [
            Icon(icon, color: teal),
            Text(fa(count),
                style: const TextStyle(
                    fontSize: 28, fontWeight: FontWeight.bold, color: ink)),
            Text(label, style: const TextStyle(fontSize: 13)),
          ]),
          onTap: () => setState(() => tab = to),
        ),
      );

  Widget task(Item t) => box(
        Row(children: [
          const Icon(Icons.event_available, color: teal, size: 34),
          const SizedBox(width: 12),
          Expanded(
              child: Text('${t['title']}\n${t['note'] ?? ''}',
                  style: const TextStyle(color: ink))),
          Text(fa(t['time']), style: const TextStyle(color: teal)),
        ]),
        onTap: () => edit('tasks', t),
      );

  List<Widget> home() {
    final p = data['properties']!;
    final shown = p.where(found).take(query.isEmpty ? 5 : p.length);
    return [
      Row(children: [
        Image.asset('logo.png', width: 52, height: 52),
        const SizedBox(width: 10),
        const Text('HOSSEINI\nREAL ESTATE',
            textDirection: TextDirection.ltr,
            style: TextStyle(
                letterSpacing: 3, color: ink, fontWeight: FontWeight.bold)),
      ]),
      const SizedBox(height: 12),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.orange.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.orange.shade200),
        ),
        child: const Text(
          'نسخه آزمایشی — اطلاعات واقعی مشتریان و املاک را وارد نکنید. داده‌ها در این نسخه رمزنگاری نشده‌اند.',
          style: TextStyle(color: Colors.deepOrange),
        ),
      ),
      const SizedBox(height: 12),
      const Text('سلام رضا',
          style: TextStyle(
              fontSize: 28, fontWeight: FontWeight.bold, color: ink)),
      const Text('خوش آمدی به پنل مدیریت املاک'),
      const SizedBox(height: 16),
      TextField(
        onChanged: (v) => setState(() => query = v.trim()),
        decoration: InputDecoration(
            hintText: 'جست‌وجوی فایل…',
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none)),
      ),
      const SizedBox(height: 14),
      Row(children: [
        stat('کارها', data['tasks']!.length, Icons.checklist, 2),
        const SizedBox(width: 8),
        stat('مشتریان', data['clients']!.length, Icons.people_outline, 1),
        const SizedBox(width: 8),
        stat('فایل‌ها', p.length, Icons.description_outlined, 4),
      ]),
      head('برنامه کاری'),
      if (data['tasks']!.isEmpty)
        box(const Text('کاری ثبت نشده. برای افزودن بزنید.'),
            onTap: () => edit('tasks'))
      else
        task(data['tasks']!.first),
      head('آخرین فایل‌ها'),
      if (shown.isEmpty) const Text('فایلی پیدا نشد. با دکمه + ثبت کنید.'),
      ...shown.map(property),
    ];
  }

  List<Widget> page() {
    final clients = data['clients']!, props = data['properties']!;
    if (tab == 1) {
      return [
        head('مشتریان'),
        if (clients.isEmpty) const Text('با دکمه + مشتری ثبت کنید.'),
        for (final c in clients)
          box(
              Text(
                  '${c['title']}\n${c['deal']} · ${c['area'] ?? ''} · بودجه ${money(c['budget'])}\n${fa(c['phone'])}'),
              onTap: () => edit('clients', c)),
      ];
    }
    if (tab == 2) {
      return [
        head('کارها و پیگیری‌ها'),
        if (data['tasks']!.isEmpty) const Text('با دکمه + کار ثبت کنید.'),
        ...data['tasks']!.map(task),
      ];
    }
    if (tab == 3) {
      final rows = <Widget>[];
      for (final c in clients) {
        for (final p in props) {
          final status = matchStatus(p, c);
          if (status == 'نامنطبق') continue;
          rows.add(box(
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${c['title']} ← ${p['title']}',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(status,
                  style: TextStyle(
                    color: status == 'تطبیق کامل معیارهای مشخص'
                        ? teal
                        : Colors.orange.shade800,
                  )),
            ]),
            onTap: () => edit('properties', p),
          ));
        }
      }
      return [
        head('بررسی تطبیق فایل و مشتری'),
        const Text(
          'این نسخه امتیاز یا رتبه‌بندی تولید نمی‌کند. موارد ناقص جداگانه نمایش داده می‌شوند؛ تطبیق اجاره تا تعیین قاعده رسمی تبدیل رهن و اجاره قطعی اعلام نمی‌شود.',
          style: TextStyle(color: Colors.black54),
        ),
        const SizedBox(height: 10),
        if (rows.isEmpty) const Text('مورد قابل بررسی وجود ندارد.'),
        ...rows,
      ];
    }
    if (tab == 4) {
      return [head('همه فایل‌ها'), ...props.map(property)];
    }
    return home();
  }

  Widget nav(IconData icon, String label, int i) => Expanded(
        child: InkWell(
          onTap: () => setState(() => tab = i),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, color: tab == i ? teal : Colors.grey),
            Text(label,
                style: TextStyle(
                    fontSize: 12, color: tab == i ? teal : Colors.grey)),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    if (prefs == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final kind = tab == 1 ? 'clients' : (tab == 2 ? 'tasks' : 'properties');
    return Scaffold(
      body: SafeArea(
          child: ListView(
              key: ValueKey(tab),
              padding: const EdgeInsets.all(16),
              children: page())),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        backgroundColor: teal,
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        tooltip: '${names[kind]} جدید',
        onPressed: () => edit(kind),
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: BottomAppBar(
        color: Colors.white,
        shape: const CircularNotchedRectangle(),
        padding: EdgeInsets.zero,
        child: Row(children: [
          nav(Icons.home, 'خانه', 0),
          nav(Icons.person_outline, 'مشتریان', 1),
          const SizedBox(width: 64),
          nav(Icons.checklist, 'کارها', 2),
          nav(Icons.compare_arrows, 'تطبیق', 3),
        ]),
      ),
    );
  }
}

class FormPage extends StatefulWidget {
  final String kind;
  final Item? old;
  const FormPage({super.key, required this.kind, this.old});
  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  late final Item v = {...?widget.old};

  @override
  void initState() {
    super.initState();
    // Leave optional selections empty; never silently assign the first option.
  }

  void save() {
    String? error;
    if ('${v['title'] ?? ''}'.trim().isEmpty) error = 'عنوان یا نام را بنویسید';
    for (final f in forms[widget.kind]!) {
      final t = '${v[f.key] ?? ''}';
      if (f.numeric && t.isNotEmpty && number(t) == null) {
        error = '${f.label}: فقط عدد وارد کنید';
      }
    }
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    v.removeWhere((key, value) => value == '');
    Navigator.pop(context, v);
  }

  Future<void> remove() async {
    await showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('حذف در نسخه آزمایشی غیرفعال است'),
        content: const Text(
          'سوابق ملک و مشتری باید طبق سیاست بایگانی و نگهداری پروژه حفظ شوند. حذف دائمی تا زمان پیاده‌سازی بایگانی امن و ثبت سابقه تغییرات در دسترس نیست.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('متوجه شدم'),
          ),
        ],
      ),
    );
  }

  Future<void> addPhotos(bool camera) async {
    final picker = ImagePicker();
    final List<XFile> picked;
    if (camera) {
      final one = await picker.pickImage(
          source: ImageSource.camera, maxWidth: 1600, imageQuality: 80);
      picked = [if (one != null) one];
    } else {
      picked = await picker.pickMultiImage(maxWidth: 1600, imageQuality: 80);
    }
    final dir = await getApplicationDocumentsDirectory();
    final list = photosOf(v);
    for (final x in picked) {
      final path =
          '${dir.path}/${DateTime.now().microsecondsSinceEpoch}_${list.length}.jpg';
      await File(x.path).copy(path);
      list.add(path);
    }
    if (mounted) setState(() => v['photos'] = list);
  }

  Widget photos() => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(children: [
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final path in photosOf(v))
              Stack(children: [
                photo(path, 96),
                Positioned(
                  top: 0,
                  left: 0,
                  child: IconButton.filled(
                    iconSize: 14,
                    tooltip: 'حذف عکس',
                    onPressed: () => setState(
                        () => v['photos'] = photosOf(v)..remove(path)),
                    icon: const Icon(Icons.close),
                  ),
                ),
              ]),
          ]),
          const SizedBox(height: 8),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            OutlinedButton.icon(
                onPressed: () => addPhotos(false),
                icon: const Icon(Icons.photo_library),
                label: const Text('گالری')),
            const SizedBox(width: 10),
            OutlinedButton.icon(
                onPressed: () => addPhotos(true),
                icon: const Icon(Icons.photo_camera),
                label: const Text('دوربین')),
          ]),
        ]),
      );

  Widget field(F f) {
    final decoration = InputDecoration(
        labelText: f.label,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)));
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: f.options != null
          ? DropdownButtonFormField<String>(
              initialValue: v[f.key] as String?,
              decoration: decoration.copyWith(hintText: 'انتخاب کنید'),
              items: [
                for (final o in f.options!)
                  DropdownMenuItem(value: o, child: Text(o))
              ],
              onChanged: (x) => setState(() => v[f.key] = x),
            )
          : TextFormField(
              key: ValueKey(f.key),
              initialValue: '${v[f.key] ?? ''}',
              decoration: decoration,
              keyboardType:
                  f.numeric ? TextInputType.number : TextInputType.text,
              onChanged: (x) => v[f.key] = f.numeric ? en(x) : x,
            ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(names[widget.kind]!), actions: [
          if (widget.old != null)
            IconButton(
                onPressed: remove, icon: const Icon(Icons.delete_outline)),
        ]),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            if (widget.kind == 'properties') photos(),
            for (final f in forms[widget.kind]!)
              if (f.deal == null || f.deal == v['deal']) field(f),
            FilledButton(onPressed: save, child: const Text('ذخیره')),
          ]),
        ),
      );
}

Widget photo(String path, double size) => ClipRRect(
  borderRadius: BorderRadius.circular(14),
  child: Image.file(File(path), width: size, height: size, fit: BoxFit.cover,
    errorBuilder: (_, __, ___) => Container(width: size, height: size,
      color: teal.withAlpha(25), child: const Icon(Icons.broken_image_outlined))),
);
