import 'dart:ui' show ImageFilter;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/theme/hosseini_theme.dart';
import 'hosseini_navigation_dock.dart';
import '../screens/record_flows.dart' show PropertyFormScreen;
import '../screens/customer_flows.dart' show QuickCustomerFormScreen;
import '../screens/screens.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int index = 0;
  static const titles = ['', 'فایل‌ها', 'مشتری‌ها', 'پیگیری‌ها'];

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
    String? selectedAction;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: .28),
      isScrollControlled: true,
      builder: (sheetContext) => ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
          child: Container(
            height: MediaQuery.of(sheetContext).size.height * .40,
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
                  const SizedBox(height: 8),
                  Row(children: [
                    const Expanded(child: Text('ایجاد مورد جدید',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500))),
                    IconButton(
                      key: const Key('create-panel-close'),
                      tooltip: 'بستن پنل',
                      onPressed: () => Navigator.pop(sheetContext),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ]),
                  const SizedBox(height: 4),
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 3,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      mainAxisExtent: 76,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        _CreateGridAction(icon: Icons.apartment_rounded, title: 'ثبت ملک',
                          onTap: () { selectedAction = 'property'; Navigator.pop(sheetContext); }),
                        _CreateGridAction(icon: Icons.person_add_alt_1_rounded, title: 'ثبت مشتری',
                          onTap: () { selectedAction = 'customer'; Navigator.pop(sheetContext); }),
                        _CreateGridAction(icon: Icons.visibility_outlined, title: 'ثبت بازدید',
                          onTap: () { selectedAction = 'visit'; Navigator.pop(sheetContext); }),
                        _CreateGridAction(icon: Icons.event_note_outlined, title: 'ثبت پیگیری',
                          onTap: () { selectedAction = 'followup'; Navigator.pop(sheetContext); }),
                        _CreateGridAction(icon: Icons.edit_note_rounded, title: 'یادداشت سریع',
                          onTap: () { selectedAction = 'note'; Navigator.pop(sheetContext); }),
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
    if (mounted && selectedAction != null) {
      await _openSelectedAction(selectedAction!);
    }
  }

  Future<void> _openSelectedAction(String action) async {
    if (!mounted) return;
    if (action == 'property') {
      // Keep the current destination underneath the composer. Closing the
      // property form should return the owner to the screen they came from.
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
      return;
    }
    if (action == 'customer') {
      setState(() => index = 2);
      await Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => QuickCustomerFormScreen(
          onOpenExisting: (personId) {
            Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => PersonProfileScreen(id: personId),
            ));
          },
          onSaved: (personId, completeProfile) {
            if (completeProfile) {
              Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => PersonProfileScreen(id: personId),
              ));
            } else {
              setState(() => index = 0);
            }
          },
        ),
      ));
      return;
    }
    if (action == 'visit' || action == 'followup') {
      setState(() => index = 3);
      await showFollowUpTaskComposer(
        context,
        initialType: action == 'visit' ? 'بازدید' : 'یادآوری',
      );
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
        extendBody: true,
        appBar: index == 0 ? null : AppBar(title: Text(titles[index])),
        body: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.only(bottom: index == 0 ? 0 : 84),
            child: SizedBox.expand(
              child: IndexedStack(
              key: const Key('app-main-pages'),
              sizing: StackFit.expand,
              index: index,
              children: pages,
              ),
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
            child: SizedBox(
              height: 60,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Transform.translate(
                    offset: const Offset(-2, -4),
                    child: _AssistantButton(onTap: _openAssistant),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Transform.translate(
                      offset: const Offset(0, -4),
                      child: HosseiniNavigationDock(
                        selectedIndex: index,
                        onDestinationSelected: (destination) {
                          setState(() => index = destination);
                        },
                        onCreatePressed: _openCreateSheet,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

const bool _kAssistantShowsGlassBackdrop = false;

class _AssistantButton extends StatelessWidget {
  const _AssistantButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
        message: 'دستیار هوشمند',
        child: Semantics(
          key: const Key('assistant-entry-button'),
          button: true,
          label: 'دستیار هوشمند',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: SizedBox(
              width: 60,
              height: 60,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (_kAssistantShowsGlassBackdrop)
                    ClipOval(
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                        child: Material(
                          color: HColors.glassFill,
                          shape: const CircleBorder(),
                          child: Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: HColors.glassBorder),
                            ),
                          ),
                        ),
                      ),
                    ),
                  Image.asset(
                    'logo.png',
                    key: const Key('assistant-mascot-image'),
                    width: 54,
                    height: 54,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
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
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, size: 25, color: HColors.ink),
          const SizedBox(height: 5),
          Text(title, textAlign: TextAlign.center, maxLines: 1, softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500)),
        ]),
      ),
    ),
  );
}
