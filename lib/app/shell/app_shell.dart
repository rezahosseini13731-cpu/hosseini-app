import 'dart:ui' show ImageFilter;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/theme/hosseini_theme.dart';
import '../../core/widgets/hosseini_orb.dart';
import '../screens/record_flows.dart' show PropertyFormScreen;
import '../screens/customer_flows.dart' show QuickCustomerFormSheet;
import '../screens/screens.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int index = 0;
  static const titles = ['', 'فایل‌ها', 'اشخاص', 'پیگیری‌ها'];

  void _openAssistant() {
    Navigator.of(context).push(CupertinoPageRoute<void>(
      builder: (_) => const AssistantScreen(),
    ));
  }

  void _showNotReady(String action) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$action هنوز گردش‌کار تأییدشده و کامل ندارد.')),
    );
  }

  Future<void> _openCreateSheet() async {
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: .28),
      isScrollControlled: true,
      builder: (sheetContext) => ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            height: MediaQuery.of(sheetContext).size.height * .36,
            decoration: BoxDecoration(
              color: HColors.surface.withValues(alpha: .94),
              border: Border.all(color: Colors.white.withValues(alpha: .88)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
                child: Column(children: [
                  Container(width: 34, height: 4,
                    decoration: BoxDecoration(color: HColors.muted.withValues(alpha: .45),
                      borderRadius: BorderRadius.circular(4))),
                  const SizedBox(height: 12),
                  const Align(alignment: Alignment.centerRight,
                    child: Text('ثبت سریع', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800))),
                  const SizedBox(height: 8),
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 3,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: 1.28,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        _CreateGridAction(icon: Icons.apartment_rounded, title: 'ثبت ملک',
                          onTap: () => _selectCreateAction(sheetContext, 'property')),
                        _CreateGridAction(icon: Icons.person_add_alt_1_rounded, title: 'ثبت مشتری',
                          onTap: () => _selectCreateAction(sheetContext, 'customer')),
                        _CreateGridAction(icon: Icons.visibility_outlined, title: 'ثبت بازدید',
                          onTap: () => _selectCreateAction(sheetContext, 'visit')),
                        _CreateGridAction(icon: Icons.notifications_active_outlined, title: 'ثبت پیگیری',
                          onTap: () => _selectCreateAction(sheetContext, 'followup')),
                        _CreateGridAction(icon: Icons.edit_note_rounded, title: 'یادداشت سریع',
                          onTap: () => _selectCreateAction(sheetContext, 'note')),
                      ],
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _selectCreateAction(BuildContext sheetContext, String action) {
    Navigator.pop(sheetContext);
    Future<void>.delayed(const Duration(milliseconds: 220), () {
      if (mounted) _openSelectedAction(action);
    });
  }

  Future<void> _openSelectedAction(String action) async {
    if (!mounted) return;
    if (action == 'property') {
      setState(() => index = 1);
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        enableDrag: false,
        isDismissible: false,
        backgroundColor: Colors.transparent,
        builder: (sheetContext) => SizedBox(
          height: MediaQuery.of(sheetContext).size.height * .78,
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
            child: const PropertyFormScreen(saveDraftOnClose: true),
          ),
        ),
      );
      if (mounted) _openCreateSheet();
      return;
    }
    if (action == 'customer') {
      setState(() => index = 2);
      var saved = false;
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        enableDrag: false,
        isDismissible: false,
        backgroundColor: Colors.transparent,
        builder: (sheetContext) => SizedBox(
          height: MediaQuery.of(sheetContext).size.height * .72,
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
            child: QuickCustomerFormSheet(
              onOpenExisting: (personId) {
                saved = true;
                Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => PersonProfileScreen(id: personId),
                ));
              },
              onSaved: (personId, completeProfile) {
                saved = true;
                if (completeProfile) {
                  Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => PersonProfileScreen(id: personId),
                  ));
                } else {
                  setState(() => index = 0);
                }
              },
            ),
          ),
        ),
      );
      if (mounted && !saved) _openCreateSheet();
      return;
    }
    if (action == 'visit' || action == 'followup') {
      setState(() => index = 3);
      await showFollowUpTaskComposer(
        context,
        initialType: action == 'visit' ? 'بازدید' : 'یادآوری',
      );
      if (mounted) _openCreateSheet();
      return;
    }
    _showNotReady('یادداشت سریع');
    _openCreateSheet();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(onOpenFollowUps: () => setState(() => index = 3)),
      const PropertiesScreen(),
      const PeopleDirectoryScreen(),
      const FollowUpsScreen(),
    ];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: index == 0 ? null : AppBar(title: Text(titles[index])),
        body: SafeArea(
          child: Stack(
            children: [
              IndexedStack(index: index, children: pages),
              Positioned(
                right: 16,
                bottom: 12,
                child: _AssistantOrbButton(onTap: _openAssistant),
              ),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: _openCreateSheet,
          tooltip: 'ثبت مورد جدید',
          elevation: 4,
          backgroundColor: HColors.primary,
          foregroundColor: HColors.ink,
          shape: const CircleBorder(),
          child: const Icon(Icons.add_rounded, size: 31),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        bottomNavigationBar: SizedBox(
          height: 84,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 9),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                boxShadow: [
                  BoxShadow(
                    color: HColors.primary.withValues(alpha: .16),
                    blurRadius: 22,
                    offset: const Offset(0, 7),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(26),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                  child: Container(
                    decoration: BoxDecoration(
                      color: HColors.surface.withValues(alpha: .82),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: .92),
                        width: 1,
                      ),
                    ),
                    child: BottomAppBar(
                      color: Colors.transparent,
                      elevation: 0,
                      shape: const CircularNotchedRectangle(),
                      notchMargin: 8,
                      padding: const EdgeInsets.fromLTRB(8, 7, 8, 5),
                      child: Row(
                        children: [
                          Expanded(
                            child: _NavItem(
                              icon: Icons.home_outlined,
                              selectedIcon: Icons.home_rounded,
                              label: 'خانه',
                              selected: index == 0,
                              onTap: () => setState(() => index = 0),
                            ),
                          ),
                          Expanded(
                            child: _NavItem(
                              icon: Icons.domain_outlined,
                              selectedIcon: Icons.domain_rounded,
                              label: 'فایل‌ها',
                              selected: index == 1,
                              onTap: () => setState(() => index = 1),
                            ),
                          ),
                          const SizedBox(width: 62),
                          Expanded(
                            child: _NavItem(
                              icon: Icons.people_outline_rounded,
                              selectedIcon: Icons.people_rounded,
                              label: 'اشخاص',
                              selected: index == 2,
                              onTap: () => setState(() => index = 2),
                            ),
                          ),
                          Expanded(
                            child: _NavItem(
                              icon: Icons.event_note_outlined,
                              selectedIcon: Icons.event_note_rounded,
                              label: 'پیگیری‌ها',
                              selected: index == 3,
                              onTap: () => setState(() => index = 3),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AssistantOrbButton extends StatelessWidget {
  const _AssistantOrbButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: 'دستیار هوشمند',
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: const Padding(
              padding: EdgeInsets.all(2),
              child: HosseiniOrb(size: 58),
            ),
          ),
        ),
      );
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon, required this.selectedIcon, required this.label,
    required this.selected, required this.onTap,
  });
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? HColors.teal : HColors.muted;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(selected ? selectedIcon : icon, color: color, size: 22),
            const SizedBox(height: 3),
            Text(label, style: TextStyle(
              color: color, fontSize: 10,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
            )),
          ],
        ),
      ),
    );
  }
}

class _CreateGridAction extends StatelessWidget {
  const _CreateGridAction({required this.icon, required this.title, required this.onTap});
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(17),
      child: Container(
        decoration: BoxDecoration(
          color: HColors.canvas.withValues(alpha: .72),
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: HColors.outline),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, size: 25, color: HColors.ink),
          const SizedBox(height: 5),
          Text(title, textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
        ]),
      ),
    ),
  );
}
