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
