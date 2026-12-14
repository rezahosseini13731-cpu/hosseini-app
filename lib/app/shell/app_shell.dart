import 'package:flutter/material.dart';
import '../../core/theme/hosseini_theme.dart';
import '../screens/screens.dart';
import '../screens/record_flows.dart' show PropertyFormScreen, PersonFormScreen;

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override State<AppShell> createState() => _AppShellState();
}
class _AppShellState extends State<AppShell> {
  int index = 0;
  static const pages = [DashboardScreen(), PropertiesScreen(), PeopleScreen(), CalendarScreen()];
  static const titles = ['HOSSEINI', 'املاک', 'اشخاص', 'تقویم'];

  void openAssistant() => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AssistantScreen()));
  void _openPropertyForm() {
    setState(() => index = 1);
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PropertyFormScreen()));
  }
  void _openPersonForm() {
    setState(() => index = 2);
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PersonFormScreen()));
  }
  void createSheet() {
    showModalBottomSheet<void>(
      context: context, showDragHandle: true, backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (sheetContext) => SafeArea(child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 26),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Align(alignment: Alignment.centerRight, child: Text('ایجاد پرونده جدید', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
          const SizedBox(height: 12),
          _Action(icon: Icons.apartment_rounded, title: 'ثبت ملک', onTap: () { Navigator.pop(sheetContext); _openPropertyForm(); }),
          _Action(icon: Icons.person_add_alt_1_rounded, title: 'ثبت شخص یا مشتری', onTap: () { Navigator.pop(sheetContext); _openPersonForm(); }),
          const ListTile(enabled: false, leading: Icon(Icons.event_note_rounded), title: Text('ثبت پیگیری'), subtitle: Text('فرم پیگیری در گام بعدی اضافه می‌شود')),
        ]),
      )),
    );
  }
  @override Widget build(BuildContext context) => Directionality(textDirection: TextDirection.rtl, child: Scaffold(
    appBar: AppBar(title: Text(titles[index], textDirection: TextDirection.ltr),
      actions: [IconButton(tooltip: 'دستیار هوشمند', onPressed: openAssistant,
        icon: const Icon(Icons.auto_awesome_rounded, color: HColors.gold)), const SizedBox(width: 6)]),
    body: SafeArea(child: IndexedStack(index: index, children: pages)),
    floatingActionButton: FloatingActionButton(onPressed: createSheet, tooltip: 'ایجاد مورد جدید', child: const Icon(Icons.add_rounded)),
    floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    bottomNavigationBar: NavigationBar(selectedIndex: index, onDestinationSelected: (v) => setState(() => index = v),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.grid_view_rounded), label: 'خانه'),
        NavigationDestination(icon: Icon(Icons.apartment_rounded), label: 'املاک'),
        NavigationDestination(icon: Icon(Icons.people_alt_outlined), label: 'اشخاص'),
        NavigationDestination(icon: Icon(Icons.calendar_month_rounded), label: 'تقویم'),
      ]),
  ));
}
class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.title, required this.onTap});
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  @override Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: CircleAvatar(backgroundColor: HColors.teal.withValues(alpha: .12), child: Icon(icon)),
    title: Text(title), trailing: const Icon(Icons.chevron_left_rounded), onTap: onTap);
}
