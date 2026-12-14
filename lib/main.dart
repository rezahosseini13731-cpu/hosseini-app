import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const App());

const storeKey = 'properties';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'HOSSEINI',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.teal),
        locale: const Locale('fa'),
        supportedLocales: const [Locale('fa')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const HomePage(),
      );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Map<String, dynamic>> items = [];
  bool loaded = false;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(storeKey);
    setState(() {
      if (raw != null) {
        items = List<Map<String, dynamic>>.from(jsonDecode(raw));
      }
      loaded = true;
    });
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(storeKey, jsonEncode(items));
  }

  Future<void> add() async {
    final item = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => const AddPage()),
    );
    if (item == null) return;
    setState(() => items.insert(0, item));
    await save();
  }

  Future<void> remove(int index) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('این ملک حذف شود؟'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('خیر')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('حذف')),
        ],
      ),
    );
    if (ok != true) return;
    setState(() => items.removeAt(index));
    await save();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('املاک حسینی')),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: loaded ? add : null,
          icon: const Icon(Icons.add),
          label: const Text('ثبت ملک'),
        ),
        body: !loaded
            ? const Center(child: CircularProgressIndicator())
            : items.isEmpty
                ? const Center(child: Text('هنوز ملکی ثبت نشده'))
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 88),
                    itemCount: items.length,
                    itemBuilder: (context, i) {
                      final p = items[i];
                      return Card(
                        margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                        child: ListTile(
                          title: Text('${p['title']} - ${p['area']}'),
                          subtitle: Text(
                              '${p['deal']} | متراژ: ${p['size']} | قیمت: ${p['price']}'),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => remove(i),
                          ),
                        ),
                      );
                    },
                  ),
      );
}

String toEnglishDigits(String text) {
  const fa = '۰۱۲۳۴۵۶۷۸۹';
  const ar = '٠١٢٣٤٥٦٧٨٩';
  for (var i = 0; i < 10; i++) {
    text = text.replaceAll(fa[i], '$i').replaceAll(ar[i], '$i');
  }
  return text;
}

class AddPage extends StatefulWidget {
  const AddPage({super.key});

  @override
  State<AddPage> createState() => _AddPageState();
}

class _AddPageState extends State<AddPage> {
  final title = TextEditingController();
  final size = TextEditingController();
  final price = TextEditingController();
  String area = 'ونک';
  String deal = 'اجاره';

  @override
  void dispose() {
    title.dispose();
    size.dispose();
    price.dispose();
    super.dispose();
  }

  void submit() {
    if (title.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('عنوان را بنویسید')));
      return;
    }
    Navigator.pop(context, <String, dynamic>{
      'title': title.text.trim(),
      'area': area,
      'deal': deal,
      'size': toEnglishDigits(size.text.trim()),
      'price': toEnglishDigits(price.text.trim()),
    });
  }

  Widget field(TextEditingController c, String label, {bool number = false}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: c,
          keyboardType: number ? TextInputType.number : TextInputType.text,
          decoration: InputDecoration(
              labelText: label, border: const OutlineInputBorder()),
        ),
      );

  Widget choice(String label, String value, List<String> options,
          void Function(String) onPick) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: DropdownButtonFormField<String>(
          initialValue: value,
          decoration: InputDecoration(
              labelText: label, border: const OutlineInputBorder()),
          items: [
            for (final o in options) DropdownMenuItem(value: o, child: Text(o))
          ],
          onChanged: (v) => onPick(v!),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('ثبت ملک')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            field(title, 'عنوان (مثلاً دفتر ۱۲۰ متری)'),
            choice('منطقه', area, ['ونک', 'جردن', 'پارک‌وی', 'محمودیه'],
                (v) => area = v),
            choice('نوع معامله', deal, ['اجاره', 'فروش'], (v) => deal = v),
            field(size, 'متراژ', number: true),
            field(price, 'قیمت (تومان)', number: true),
            FilledButton(onPressed: submit, child: const Text('ذخیره')),
          ],
        ),
      );
}
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const App());

const teal = Color(0xFF4A808C);
const ink = Color(0xFF1F2F3D);
const bg = Color(0xFFEFF1F3);
const rentFactor = 30; // هر ۱ میلیارد رهن = ۳۰ میلیون اجاره
const areas = ['ونک', 'جردن', 'پارک‌وی', 'محمودیه', 'سایر'];
typedef Item = Map<String, dynamic>;

List<String> photosOf(Item p) => List<String>.from(p['photos'] ?? const []);

Widget photo(String path, double size) => ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Image.file(File(path),
          width: size,
          height: size,
          fit: BoxFit.cover,
          cacheWidth: 300,
          errorBuilder: (_, __, ___) => Icon(Icons.broken_image, size: size)),
    );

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

/// امتیاز فقط از معیارهای مشخص؛ مقدار خالی صفر حساب نمی‌شود.
(int, int) match(Item p, Item c) {
  if ((p['deal'] == 'اجاره') != (c['deal'] == 'اجاره')) return (0, 0);
  var ok = 0, all = 0;
  void check(bool known, bool Function() test) {
    if (!known) return;
    all++;
    if (test()) ok++;
  }

  check(c['area'] != null, () => p['area'] == c['area']);
  final size = number(p['size']), min = number(c['size']);
  check(size != null && min != null, () => size! >= min!);
  final budget = number(c['budget']);
  double? cost = number(p['price']);
  if (p['deal'] == 'اجاره') {
    final d = number(p['deposit']), r = number(p['rent']);
    cost = d == null || r == null ? null : d + r * 1000 / rentFactor;
  }
  check(budget != null && cost != null, () => cost! <= budget!);
  return (ok, all);
}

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
      setState(() => prefs = p);
    });
  }

  Future<void> edit(String kind, [Item? old]) async {
    final result = await Navigator.push<Object>(context,
        MaterialPageRoute(builder: (_) => FormPage(kind: kind, old: old)));
    if (result == null) return;
    final list = data[kind]!;
    setState(() {
      final i = old == null ? -1 : list.indexOf(old);
      if (result == 'delete') {
        if (i >= 0) list.removeAt(i);
      } else if (i >= 0) {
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
      const SizedBox(height: 20),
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
      final rows = <(int, int, Widget)>[];
      for (final c in clients) {
        for (final p in props) {
          final (ok, all) = match(p, c);
          if (ok == 0) continue;
          rows.add((
            ok,
            all,
            box(
                Text(
                    '${c['title']} ← ${p['title']}\n${fa(ok)} معیار از ${fa(all)} معیار مشخص'),
                onTap: () => edit('properties', p))
          ));
        }
      }
      rows.sort((a, b) => (b.$1 / b.$2).compareTo(a.$1 / a.$2));
      return [
        head('تطبیق فایل و مشتری'),
        if (rows.isEmpty) const Text('فعلاً تطبیقی نیست.'),
        ...rows.map((r) => r.$3),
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
    for (final f in forms[widget.kind]!) {
      if (f.options != null) v[f.key] ??= f.options!.first;
    }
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
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(title: const Text('حذف شود؟'), actions: [
        TextButton(
            onPressed: () => Navigator.pop(c, false), child: const Text('خیر')),
        TextButton(
            onPressed: () => Navigator.pop(c, true), child: const Text('حذف')),
      ]),
    );
    if (ok == true && mounted) Navigator.pop(context, 'delete');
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
              initialValue: '${v[f.key]}',
              decoration: decoration,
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
