import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/hosseini_theme.dart';
import '../../core/utils/jalali_date.dart';
import '../../core/widgets/hosseini_orb.dart';
import '../../core/widgets/section_heading.dart';
import 'follow_up_flows.dart' show FollowUpRecords;
import 'record_flows.dart' show DemoRecords, PropertyDetailScreen;
import 'customer_flows.dart' show CustomerRecords;
import 'person_profile_screen.dart' show PersonProfileScreen;

export 'record_flows.dart' show PropertiesScreen;
export 'customer_flows.dart' show CustomersScreen, CustomerDetailScreen, CustomerRecords;
export 'person_profile_screen.dart' show PeopleDirectoryScreen, PersonProfileScreen;
export 'follow_up_flows.dart' show FollowUpsScreen, FollowUpFullDetailScreen, FollowUpRecords, showFollowUpTaskComposer;

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, this.onOpenFollowUps});
  final VoidCallback? onOpenFollowUps;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with WidgetsBindingObserver {
  static const _messages = [
    (headline: 'بجنگ، بجنگ، بجنگ!', detail: 'تا وقتی هنوز می‌تونی یه قدم دیگه برداری، تموم نشده.'),
    (headline: 'بلند شو؛ وقت تلف کردن بسه.', detail: 'هیچ‌کس قرار نیست راه رو برات صاف کنه. خودت باید بسازیش.'),
    (headline: 'پای تصمیمی که گرفتی وایسا.', detail: 'مسئولیتش رو قبول کن و تا آخرش برو.'),
    (headline: 'کمتر حرف بزن؛ بیشتر عمل کن.', detail: 'قرار نیست همه‌چی عالی پیش بره. فقط کارت رو درست انجام بده.'),
    (headline: 'راه بسته‌ست؟ یه راه تازه پیدا کن.', detail: 'اول فکر کن، بعد محکم قدم بردار.'),
    (headline: 'از سختی کار جا نزن.', detail: 'چیزی که ارزش می‌خوای، بدون تلاش به دست نمیاد.'),
    (headline: 'امروز رو مفت از دست نده.', detail: 'یه کار مهم رو انتخاب کن و همین الان شروعش کن.'),
    (headline: 'ترسیدی؟ اشکالی نداره. وای نستا.', detail: 'شجاعت یعنی با وجود ترس، بازم حرکت کنی.'),
  ];

  static const _dayKeyPreference = 'home_motivation_day';
  static const _indexPreference = 'home_motivation_index';

  int _messageIndex = 0;
  Timer? _midnightTimer;

  String _dayKey(DateTime date) => '${JalaliDate.fromGregorian(date).year}-${JalaliDate.fromGregorian(date).month}-${JalaliDate.fromGregorian(date).day}';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadDailyMessage();
    _scheduleMidnightRefresh();
  }

  Future<void> _loadDailyMessage() async {
    final now = tehranBusinessDateTime();
    final today = _dayKey(now);
    final preferences = await SharedPreferences.getInstance();
    final savedDay = preferences.getString(_dayKeyPreference);
    var index = preferences.getInt(_indexPreference) ?? 0;
    if (savedDay != today) {
      if (savedDay != null) index = (index + 1) % _messages.length;
      await preferences.setInt(_indexPreference, index);
      await preferences.setString(_dayKeyPreference, today);
    }
    if (mounted) setState(() => _messageIndex = index);
  }

  void _scheduleMidnightRefresh() {
    _midnightTimer?.cancel();
    final now = tehranBusinessDateTime();
    final nextMidnight = DateTime.utc(now.year, now.month, now.day + 1);
    final untilMidnight = nextMidnight.difference(now);
    _midnightTimer = Timer(untilMidnight.isNegative ? Duration.zero : untilMidnight, () async {
      await _loadDailyMessage();
      if (mounted) _scheduleMidnightRefresh();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadDailyMessage();
      _scheduleMidnightRefresh();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _midnightTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tehranNow = tehranBusinessDateTime();
    final jalali = JalaliDate.fromGregorian(tehranNow);
    final message = _messages[_messageIndex];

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
              onTap: widget.onOpenFollowUps,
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
        const SizedBox(height: 18),
        Container(
          key: const Key('home-motivation-card'),
          padding: const EdgeInsets.fromLTRB(17, 16, 17, 16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: HColors.primary.withValues(alpha: .22)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .025),
                blurRadius: 16,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.bolt_rounded, size: 17, color: HColors.primary),
                  const SizedBox(width: 6),
                  const Text('تلنگر امروز',
                    style: TextStyle(fontSize: 10, color: HColors.muted, fontWeight: FontWeight.w700)),
                  const Spacer(),
                  const Text('فقط همین امروز',
                    style: TextStyle(fontSize: 10, color: HColors.muted)),
                ],
              ),
              const SizedBox(height: 11),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                child: Column(
                  key: ValueKey(_messageIndex),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(message.headline,
                      style: TextStyle(
                        fontSize: 20,
                        height: 1.45,
                        fontWeight: FontWeight.w900,
                        color: Theme.of(context).colorScheme.onSurface,
                      )),
                    const SizedBox(height: 4),
                    Text(message.detail,
                      style: const TextStyle(fontSize: 12, height: 1.8, color: HColors.muted)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        const SectionHeading(title: 'برنامه امروز'),
        AnimatedBuilder(
          animation: FollowUpRecords.instance,
          builder: (context, _) {
            final tasks = FollowUpRecords.instance.forDay(tehranNow)
                .where((task) => !['انجام‌شده', 'ردشده / لغوشده'].contains(task.status))
                .toList();
            if (tasks.isEmpty) return _DailyPlanEmpty(onTap: widget.onOpenFollowUps);
            return Column(children: [
              for (final task in tasks)
                Card(
                  margin: const EdgeInsets.only(bottom: 7),
                  child: ListTile(
                    dense: true,
                    leading: const Icon(Icons.event_note_outlined, color: HColors.teal),
                    title: Text(task.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(task.status),
                    trailing: const Icon(Icons.chevron_left_rounded),
                    onTap: widget.onOpenFollowUps,
                  ),
                ),
            ]);
          },
        ),
        const SizedBox(height: 24),
        const SectionHeading(title: 'پیگیری‌های مهم'),
        _ImportantFollowUps(now: tehranNow, onOpen: widget.onOpenFollowUps),
        const SizedBox(height: 24),
        const SectionHeading(title: 'فایل‌های اخیر'),
        _RecentPropertyFiles(),
        const SizedBox(height: 24),
        const SectionHeading(title: 'مشتریان نیازمند توجه'),
        _CustomersNeedingAttention(now: tehranNow),
      ],
    );
  }
}

class _ImportantFollowUps extends StatelessWidget {
  const _ImportantFollowUps({required this.now, this.onOpen});
  final DateTime now;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: FollowUpRecords.instance,
    builder: (context, _) {
      final nowUtc = now.toUtc();
      final rows = FollowUpRecords.instance.tasks.where((task) =>
        !['انجام‌شده', 'ردشده / لغوشده'].contains(task.status) &&
        !task.dueAt.isAfter(nowUtc.add(const Duration(hours: 24)))).toList()
        ..sort((a, b) => a.dueAt.compareTo(b.dueAt));
      if (rows.isEmpty) {
        return const _CompactEmpty(
          icon: Icons.notifications_none_rounded,
          message: 'پیگیری سررسیدشده یا موعددارِ ۲۴ ساعت آینده وجود ندارد.',
        );
      }
      return Column(children: [
        for (final task in rows.take(3))
          Card(
            margin: const EdgeInsets.only(bottom: 7),
            child: ListTile(
              dense: true,
              leading: Icon(
                task.dueAt.isBefore(nowUtc) ? Icons.warning_amber_rounded : Icons.event_available_outlined,
                color: task.dueAt.isBefore(nowUtc) ? Colors.orange : HColors.teal,
              ),
              title: Text(task.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(
                '${task.dueAt.isBefore(nowUtc) ? 'سررسید گذشته' : 'موعد نزدیک'} · ${JalaliDate.fromGregorian(tehranBusinessDateTime(task.dueAt)).formatted}',
                style: const TextStyle(fontSize: 11, color: HColors.muted),
              ),
              trailing: const Icon(Icons.chevron_left_rounded),
              onTap: onOpen,
            ),
          ),
      ]);
    },
  );
}

class _RecentPropertyFiles extends StatelessWidget {
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: DemoRecords.instance,
    builder: (context, _) {
      final rows = DemoRecords.instance.properties.where((property) =>
        !{'فروخته‌شده', 'اجاره‌رفته', 'متوقف', 'بایگانی'}.contains(property.status)).toList()
        ..sort((a, b) => (b.updatedAt ?? b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(b.id))
          .compareTo(a.updatedAt ?? a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(a.id)));
      if (rows.isEmpty) {
        return const _CompactEmpty(icon: Icons.apartment_outlined,
          message: 'فایلی برای نمایش وجود ندارد.');
      }
      return Column(children: [
        for (final property in rows.take(3))
          Card(
            margin: const EdgeInsets.only(bottom: 7),
            child: ListTile(
              dense: true,
              leading: const CircleAvatar(
                backgroundColor: Color(0x1F78C6FF),
                child: Icon(Icons.apartment_outlined, color: HColors.teal),
              ),
              title: Text(property.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${property.type} · ${property.neighborhood} · ${property.size} متر',
                style: const TextStyle(fontSize: 11, color: HColors.muted)),
              trailing: const Icon(Icons.chevron_left_rounded),
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => PropertyDetailScreen(id: property.id),
              )),
            ),
          ),
      ]);
    },
  );
}

class _CustomersNeedingAttention extends StatelessWidget {
  const _CustomersNeedingAttention({required this.now});
  final DateTime now;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: DemoRecords.instance,
    builder: (context, _) => AnimatedBuilder(
      animation: CustomerRecords.instance,
      builder: (context, _) => AnimatedBuilder(
        animation: FollowUpRecords.instance,
        builder: (context, _) {
          final horizon = now.toUtc().add(const Duration(hours: 48));
          final people = DemoRecords.instance.people.where((person) {
            if (!person.roles.contains('مشتری')) return false;
            final profile = CustomerRecords.instance.profileFor(person.id);
            final hasNearTask = FollowUpRecords.instance.tasks.any((task) =>
              task.personId == person.id &&
              !['انجام‌شده', 'ردشده / لغوشده'].contains(task.status) &&
              !task.dueAt.isAfter(horizon));
            return profile.priority != 'عادی' || hasNearTask;
          }).toList()
            ..sort((a, b) {
              final pa = CustomerRecords.instance.profileFor(a.id).priority;
              final pb = CustomerRecords.instance.profileFor(b.id).priority;
              final rank = {'فوری': 0, 'مهم': 1, 'عادی': 2};
              return (rank[pa] ?? 2).compareTo(rank[pb] ?? 2);
            });
          if (people.isEmpty) {
            return const _CompactEmpty(icon: Icons.people_outline_rounded,
              message: 'مشتری با اولویت مهم/فوری یا پیگیری نزدیک ثبت نشده است.');
          }
          return Column(children: [
            for (final person in people.take(3))
              Card(
                margin: const EdgeInsets.only(bottom: 7),
                child: ListTile(
                  dense: true,
                  leading: const CircleAvatar(
                    backgroundColor: Color(0x1F78C6FF),
                    child: Icon(Icons.person_outline_rounded, color: HColors.teal),
                  ),
                  title: Text(person.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(
                    '${CustomerRecords.instance.profileFor(person.id).priority} · ${CustomerRecords.instance.profileFor(person.id).stage}',
                    style: const TextStyle(fontSize: 11, color: HColors.muted),
                  ),
                  trailing: const Icon(Icons.chevron_left_rounded),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => PersonProfileScreen(id: person.id),
                  )),
                ),
              ),
          ]);
        },
      ),
    ),
  );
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
            border: Border.all(color: HColors.primary.withValues(alpha: .18)),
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
