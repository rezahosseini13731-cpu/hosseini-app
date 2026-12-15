import 'package:flutter/material.dart';

import '../../core/theme/hosseini_theme.dart';
import '../../core/utils/jalali_date.dart';
import '../../core/widgets/hosseini_orb.dart';
import '../../core/widgets/section_heading.dart';

export 'record_flows.dart' show PeopleScreen, PropertiesScreen;
export 'customer_flows.dart' show CustomersScreen, CustomerDetailScreen, CustomerRecords;

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, this.onOpenFollowUps});
  final VoidCallback? onOpenFollowUps;

  @override
  Widget build(BuildContext context) {
    final tehranNow = tehranBusinessDateTime();
    final jalali = JalaliDate.fromGregorian(tehranNow);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 112),
      children: [
        Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset('logo.png', width: 40, height: 40, fit: BoxFit.contain),
            ),
            const SizedBox(width: 10),
            const Text('HOSSEINI', textDirection: TextDirection.ltr,
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, letterSpacing: 2.2)),
            const Spacer(),
            InkWell(
              onTap: onOpenFollowUps,
              borderRadius: BorderRadius.circular(14),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(persianWeekday(tehranNow), style: const TextStyle(fontSize: 11, color: HColors.muted)),
                    Text(jalali.formatted, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.calendar_month_outlined, size: 20, color: HColors.muted),
          ],
        ),
        const SizedBox(height: 27),
        const SectionHeading(title: 'برنامه امروز'),
        _DailyPlanEmpty(onTap: onOpenFollowUps),
        const SizedBox(height: 24),
        const SectionHeading(title: 'پیگیری‌های مهم'),
        const _CompactEmpty(icon: Icons.notifications_none_rounded,
          message: 'پیگیری فوری یا سررسیدشده‌ای ثبت نشده است.'),
        const SizedBox(height: 24),
        const SectionHeading(title: 'فایل‌های اخیر'),
        const _CompactEmpty(icon: Icons.apartment_outlined,
          message: 'فایلی برای نمایش وجود ندارد.'),
        const SizedBox(height: 24),
        const SectionHeading(title: 'مشتریان نیازمند توجه'),
        const _CompactEmpty(icon: Icons.people_outline_rounded,
          message: 'مشتری نیازمند پیگیری ثبت نشده است.'),
      ],
    );
  }
}

class _DailyPlanEmpty extends StatelessWidget {
  const _DailyPlanEmpty({this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: HColors.teal.withValues(alpha: .10)),
          ),
          child: Row(
            children: [
              const HosseiniOrb(size: 58),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('برنامه‌ای برای امروز ثبت نشده',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                    SizedBox(height: 5),
                    Text('قرار یا پیگیری بعدی را ثبت کن.',
                      style: TextStyle(color: HColors.muted, fontSize: 11)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_left_rounded, color: HColors.muted),
            ],
          ),
        ),
      );
}

class _CompactEmpty extends StatelessWidget {
  const _CompactEmpty({required this.icon, required this.message});
  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(17),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: HColors.muted),
            const SizedBox(width: 11),
            Expanded(child: Text(message,
              style: const TextStyle(fontSize: 12, color: HColors.muted))),
          ],
        ),
      );
}

class FollowUpsScreen extends StatelessWidget {
  const FollowUpsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final now = tehranBusinessDateTime();
    final date = JalaliDate.fromGregorian(now);
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 100),
      children: [
        const SectionHeading(title: 'برنامه و تقویم'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                const Icon(Icons.calendar_month_rounded, color: HColors.teal, size: 26),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${persianWeekday(now)}، ${date.formatted}',
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      const Text('تقویم شمسی و برنامه کاری',
                        style: TextStyle(fontSize: 11, color: HColors.muted)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),
        const SectionHeading(title: 'پیگیری‌ها'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: const [
            _FollowUpType(icon: Icons.call_outlined, label: 'تماس‌ها'),
            _FollowUpType(icon: Icons.notifications_active_outlined, label: 'یادآوری‌ها'),
            _FollowUpType(icon: Icons.visibility_outlined, label: 'بازدیدها'),
            _FollowUpType(icon: Icons.handshake_outlined, label: 'مذاکرات'),
          ],
        ),
        const SizedBox(height: 18),
        const _CompactEmpty(icon: Icons.event_available_outlined,
          message: 'هنوز پیگیری یا قراری ثبت نشده است.'),
      ],
    );
  }
}

class _FollowUpType extends StatelessWidget {
  const _FollowUpType({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Chip(
        avatar: Icon(icon, size: 17, color: HColors.teal),
        label: Text(label, style: const TextStyle(fontSize: 11)),
        side: BorderSide.none,
        backgroundColor: Theme.of(context).colorScheme.surface,
        padding: const EdgeInsets.symmetric(horizontal: 5),
      );
}

/// Source-compatible alias for older navigation references.
class CalendarScreen extends FollowUpsScreen {
  const CalendarScreen({super.key});
}

class AssistantScreen extends StatelessWidget {
  const AssistantScreen({super.key});

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(title: const Text('HOSSEINI AI')),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Center(child: HosseiniOrb(size: 104)),
              const SizedBox(height: 20),
              const Text('دستیار هوشمند HOSSEINI', textAlign: TextAlign.center,
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
              const SizedBox(height: 9),
              const Text('اتصال دستیار، ورودی صوتی و اجرای عملیات هنوز فعال نشده‌اند.',
                textAlign: TextAlign.center,
                style: TextStyle(color: HColors.muted, height: 1.8)),
              const SizedBox(height: 20),
              const _AssistantPrompt('فایل‌های نیازمند به‌روزرسانی را پیدا کن'),
              const _AssistantPrompt('پیگیری‌های امروز را خلاصه کن'),
              const _AssistantPrompt('فایل‌های مناسب یک مشتری را بررسی کن'),
            ],
          ),
        ),
      );
}

class _AssistantPrompt extends StatelessWidget {
  const _AssistantPrompt(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 8),
        child: ListTile(
          leading: const Icon(Icons.lightbulb_outline_rounded, color: HColors.gold),
          title: Text(text, style: const TextStyle(fontSize: 13)),
        ),
      );
}
