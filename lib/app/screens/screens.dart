import 'package:flutter/material.dart';
import '../../core/theme/hosseini_theme.dart';
import '../../core/widgets/section_heading.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});
  @override Widget build(BuildContext context) => ListView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 100), children: [
    Row(children: [
      ClipRRect(borderRadius: BorderRadius.circular(14), child: Image.asset('logo.png', width: 52, height: 52, fit: BoxFit.cover)),
      const SizedBox(width: 12),
      const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('HOSSEINI', textDirection: TextDirection.ltr, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, letterSpacing: 3)),
        Text('REAL ESTATE', textDirection: TextDirection.ltr, style: TextStyle(fontSize: 10, letterSpacing: 3, color: HColors.muted)),
      ]),
      const Spacer(), const Icon(Icons.notifications_none_rounded, size: 25),
    ]),
    const SizedBox(height: 20),
    Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(borderRadius: BorderRadius.circular(22),
      gradient: const LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [HColors.midnight, Color(0xFF344A52)])),
      child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('دوشنبه، ۲۳ آذر ۱۴۰۵', style: TextStyle(color: Colors.white70, fontSize: 13)),
        SizedBox(height: 8), Text('روز کاری خوبی داشته باشید', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        SizedBox(height: 4), Text('نمای کلی فعالیت‌های دفتر شما', style: TextStyle(color: Colors.white70, fontSize: 12)),
      ])),
    const SizedBox(height: 22),
    const SectionHeading(title: 'نمای کلی', subtitle: 'مقادیر نمونه برای نمایش رابط کاربری'),
    const Row(children: [
      Expanded(child: _Metric('فایل فعال', '۱۲۸', Icons.apartment_rounded)),
      SizedBox(width: 9), Expanded(child: _Metric('اشخاص فعال', '۸۶', Icons.people_alt_outlined)),
      SizedBox(width: 9), Expanded(child: _Metric('پیگیری امروز', '۰۷', Icons.event_available_rounded)),
    ]),
    const SizedBox(height: 22),
    const SectionHeading(title: 'برنامه امروز', subtitle: 'اطلاعات ساختگی'),
    const _Agenda('۱۰:۳۰', 'تماس پیگیری فایل اداری', 'ونک · نمونه نمایشی'),
    const SizedBox(height: 8), const _Agenda('۱۲:۰۰', 'بازدید ملک', 'جردن · نمونه نمایشی'),
    const SizedBox(height: 8), const _Agenda('۱۵:۳۰', 'پیگیری درخواست مشتری', 'پارک‌وی · نمونه نمایشی'),
    const SizedBox(height: 22),
    const SectionHeading(title: 'آخرین فایل‌ها', subtitle: 'نمونه‌های نمایشی'),
    const _Listing('واحد اداری مدرن', 'ونک · ۱۸۵ متر', 'قیمت توافقی'),
    const SizedBox(height: 9), const _Listing('دفتر کار بازسازی‌شده', 'جردن · ۱۳۰ متر', '۸۵ میلیارد تومان'),
    const SizedBox(height: 20),
    const Text('این صفحه هنوز به داده واقعی متصل نیست و چیزی ذخیره یا ارسال نمی‌کند.', textAlign: TextAlign.center, style: TextStyle(color: HColors.muted, fontSize: 11)),
  ]);
}
class _Metric extends StatelessWidget {
  const _Metric(this.label, this.value, this.icon);
  final String label, value; final IconData icon;
  @override Widget build(BuildContext context) => Card(child: Padding(padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 5),
    child: Column(children: [Icon(icon, color: HColors.gold, size: 21), const SizedBox(height: 8),
      Text(value, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800)), const SizedBox(height: 3),
      Text(label, style: const TextStyle(fontSize: 10), textAlign: TextAlign.center)])));
}
class _Agenda extends StatelessWidget {
  const _Agenda(this.time, this.title, this.detail);
  final String time, title, detail;
  @override Widget build(BuildContext context) => Card(child: ListTile(
    leading: Container(width: 52, padding: const EdgeInsets.symmetric(vertical: 8), decoration: BoxDecoration(color: HColors.gold.withValues(alpha: .13), borderRadius: BorderRadius.circular(10)),
      child: Text(time, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)), subtitle: Text(detail, style: const TextStyle(fontSize: 11)),
    trailing: const Icon(Icons.chevron_left_rounded, color: HColors.muted)));
}
class _Listing extends StatelessWidget {
  const _Listing(this.title, this.meta, this.price);
  final String title, meta, price;
  @override Widget build(BuildContext context) => Card(child: ListTile(
    leading: Container(width: 48, height: 48, decoration: BoxDecoration(color: HColors.teal.withValues(alpha: .12), borderRadius: BorderRadius.circular(13)),
      child: const Icon(Icons.business_rounded, color: HColors.teal)),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(meta + '\n' + price),
    isThreeLine: true, trailing: const Icon(Icons.chevron_left_rounded)));
}

class PropertiesScreen extends StatefulWidget {
  const PropertiesScreen({super.key});
  @override State<PropertiesScreen> createState() => _PropertiesScreenState();
}
class _PropertiesScreenState extends State<PropertiesScreen> {
  String query = '', filter = 'همه';
  static const data = [
    ['دفتر اداری نوساز', 'ونک', '۱۸۵ متر', 'فروش', '۱۲۵ میلیارد تومان'],
    ['واحد اداری بازسازی‌شده', 'جردن', '۱۳۰ متر', 'اجاره', 'رهن ۵ میلیارد · اجاره ۱۲۰ میلیون'],
    ['مستقلات اداری', 'پارک‌وی', '۲۴۰ متر', 'فروش', 'قیمت توافقی'],
    ['واحد اداری لوکس', 'محمودیه', '۱۶۰ متر', 'اجاره', 'رهن ۸ میلیارد · اجاره ۸۰ میلیون'],
  ];
  @override Widget build(BuildContext context) {
    final rows = data.where((r) => (filter == 'همه' || r[3] == filter) && r.join(' ').contains(query)).toList();
    return ListView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 100), children: [
      const SectionHeading(title: 'پرونده املاک', subtitle: 'جست‌وجو و بررسی فایل‌ها'),
      TextField(onChanged: (v) => setState(() => query = v), decoration: const InputDecoration(hintText: 'عنوان، محله یا مشخصات', prefixIcon: Icon(Icons.search_rounded))),
      const SizedBox(height: 10),
      Wrap(spacing: 8, children: ['همه', 'فروش', 'اجاره'].map((v) => ChoiceChip(label: Text(v), selected: filter == v, onSelected: (_) => setState(() => filter = v))).toList()),
      const SizedBox(height: 12), Text(rows.length.toString() + ' فایل نمایشی', style: const TextStyle(color: HColors.muted, fontSize: 12)),
      const SizedBox(height: 8),
      for (final r in rows) Card(margin: const EdgeInsets.only(bottom: 9), child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: Container(width: 46, height: 46, decoration: BoxDecoration(color: HColors.teal.withValues(alpha: .12), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.apartment_rounded, color: HColors.teal)),
        title: Text(r[0], style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(r[1] + ' · ' + r[2] + '\n' + r[4]), isThreeLine: true,
        trailing: Text(r[3], style: const TextStyle(color: HColors.gold, fontSize: 11, fontWeight: FontWeight.bold)))),
      const Text('این فهرست داده نمونه است و به پرونده یا دیتابیس واقعی متصل نیست.', textAlign: TextAlign.center, style: TextStyle(color: HColors.muted, fontSize: 11)),
    ]);
  }
}

class PeopleScreen extends StatelessWidget {
  const PeopleScreen({super.key});
  static const data = [
    ['مشتری نمونه اول', 'متقاضی خرید', 'ونک و جردن', '۰۹۱۲ *** ۱۲۳۴'],
    ['مالک نمونه دوم', 'مالک ملک اداری', 'پارک‌وی', '۰۹۱۲ *** ۵۶۷۸'],
    ['مشتری نمونه سوم', 'متقاضی اجاره', 'محمودیه', '۰۹۳۵ *** ۹۰۱۲'],
  ];
  @override Widget build(BuildContext context) => ListView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 100), children: [
    const SectionHeading(title: 'اشخاص و ارتباطات', subtitle: 'یک هویت با نقش‌های مرتبط'),
    const TextField(decoration: InputDecoration(hintText: 'جست‌وجوی نام یا شماره تماس', prefixIcon: Icon(Icons.search_rounded))),
    const SizedBox(height: 13),
    for (final p in data) Card(margin: const EdgeInsets.only(bottom: 9), child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      leading: CircleAvatar(backgroundColor: HColors.gold.withValues(alpha: .18), child: const Icon(Icons.person_outline_rounded, color: HColors.gold)),
      title: Text(p[0], style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(p[1] + ' · ' + p[2] + '\n' + p[3]), isThreeLine: true,
      trailing: const Icon(Icons.chevron_left_rounded))),
    const Text('اطلاعات ساختگی است؛ هویت و تاریخچه شماره‌ها هنوز پیاده‌سازی نشده‌اند.', textAlign: TextAlign.center, style: TextStyle(color: HColors.muted, fontSize: 11)),
  ]);
}

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});
  @override Widget build(BuildContext context) => ListView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 100), children: [
    const SectionHeading(title: 'تقویم و پیگیری‌ها', subtitle: 'برنامه روزانه دفتر'),
    Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(children: [
      const Text('آذر ۱۴۰۵', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
      const SizedBox(height: 18),
      const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        _Day('ش','۲۱'), _Day('ی','۲۲'), _Day('د','۲۳',true), _Day('س','۲۴'), _Day('چ','۲۵'), _Day('پ','۲۶'), _Day('ج','۲۷')]),
    ]))),
    const SizedBox(height: 20), const SectionHeading(title: 'پیگیری‌های امروز', subtitle: 'نمونه نمایشی'),
    const _Task('۱۰:۳۰', 'تماس با متقاضی خرید', 'پیگیری فایل اداری ونک'),
    const _Task('۱۲:۰۰', 'بازدید ملک', 'هماهنگی بازدید در جردن'),
    const _Task('۱۵:۳۰', 'ارسال مشخصات فایل', 'اطلاعات تأییدشده برای مشتری'),
    const SizedBox(height: 12),
    const Text('تقویم شمسی و یادآورها هنوز عملیاتی نیستند.', textAlign: TextAlign.center, style: TextStyle(color: HColors.muted, fontSize: 11)),
  ]);
}
class _Day extends StatelessWidget {
  const _Day(this.weekday, this.day, [this.selected = false]);
  final String weekday, day; final bool selected;
  @override Widget build(BuildContext context) => Column(children: [
    Text(weekday, style: const TextStyle(color: HColors.muted, fontSize: 11)), const SizedBox(height: 8),
    CircleAvatar(radius: 16, backgroundColor: selected ? HColors.teal : Colors.transparent,
      child: Text(day, style: TextStyle(color: selected ? Colors.white : null, fontSize: 11))),
  ]);
}
class _Task extends StatelessWidget {
  const _Task(this.time, this.title, this.detail);
  final String time, title, detail;
  @override Widget build(BuildContext context) => Card(margin: const EdgeInsets.only(bottom: 8), child: ListTile(
    leading: Text(time, style: const TextStyle(color: HColors.gold, fontWeight: FontWeight.bold, fontSize: 12)),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(detail),
    trailing: const Icon(Icons.more_horiz_rounded)));
}

class AssistantScreen extends StatelessWidget {
  const AssistantScreen({super.key});
  @override Widget build(BuildContext context) => Directionality(textDirection: TextDirection.rtl, child: Scaffold(
    appBar: AppBar(title: const Text('HOSSEINI AI')),
    body: Column(children: [
      Expanded(child: ListView(padding: const EdgeInsets.all(20), children: [
        Center(child: Container(width: 76, height: 76, decoration: BoxDecoration(shape: BoxShape.circle, color: HColors.gold.withValues(alpha: .16)),
          child: const Icon(Icons.auto_awesome_rounded, size: 38, color: HColors.gold))),
        const SizedBox(height: 18), const Text('دستیار هوشمند HOSSEINI', textAlign: TextAlign.center, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8), const Text('این صفحه برای دستیار مرکزی طراحی شده است. اتصال مدل هوش مصنوعی، دسترسی کنترل‌شده و تأیید عملیات حساس هنوز پیاده‌سازی نشده‌اند.', textAlign: TextAlign.center, style: TextStyle(color: HColors.muted, height: 1.8)),
        const SizedBox(height: 22), const _Prompt('فایل‌های نیازمند به‌روزرسانی را پیدا کن'),
        const _Prompt('پیگیری‌های امروز را خلاصه کن'), const _Prompt('فایل‌های مناسب یک مشتری را بررسی کن'),
      ])),
      SafeArea(top: false, child: Padding(padding: const EdgeInsets.all(14), child: const TextField(enabled: false, decoration: InputDecoration(hintText: 'اتصال دستیار هنوز فعال نیست')))),
    ]),
  ));
}
class _Prompt extends StatelessWidget {
  const _Prompt(this.text); final String text;
  @override Widget build(BuildContext context) => Card(margin: const EdgeInsets.only(bottom: 8), child: ListTile(
    leading: const Icon(Icons.lightbulb_outline_rounded, color: HColors.gold), title: Text(text, style: const TextStyle(fontSize: 13))));
}
