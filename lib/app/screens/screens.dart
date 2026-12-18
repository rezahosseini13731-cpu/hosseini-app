import 'dart:async';
import 'dart:io';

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
    (headline: 'اگه برنده بشی زنده می‌مونی، اگه ببازی می‌میری، اگه مبارزه نکنی نمی‌تونی ببری!', source: 'ارن'),
    (headline: 'من وقت این رو ندارم که نگران درستی و نادرستی باشم، یه داستان ترسناک هیچوقت پایان خوشحال کننده‌ای نخواهد داشت!', source: 'ارن'),
    (headline: 'برای پیشی گرفتن از هیولاها، باید حاضر باشید تا انسانیت خودتون رو دور بندازید!', source: 'آرمین'),
    (headline: 'آدم‌هایی که توان دور انداختن چیزهای با ارزش رو ندارن، هیچوقت نمی‌تونن امیدوار باشن که چیزی را تغییر بدن!', source: 'آرمین'),
    (headline: 'فقط افراد پیروز حق زندگی کردن دارن! این دنیا به همین اندازه ظالمه!', source: 'میکاسا'),
    (headline: 'درسته این دنیا بی‌رحمه، اما درعین‌حال خیلی زیباست!', source: 'میکاسا'),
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
    index %= _messages.length;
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
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 1.6)),
            const Spacer(),
            SizedBox(
              width: 116,
              child: InkWell(
                onTap: widget.onOpenFollowUps,
                borderRadius: BorderRadius.circular(14),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(persianWeekday(tehranNow), maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 10, color: HColors.muted)),
                      Text(jalali.formatted, maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 3),
            IconButton(
              tooltip: 'تقویم و پیگیری‌ها',
              onPressed: widget.onOpenFollowUps,
              icon: const Icon(Icons.calendar_month_outlined, size: 18, color: HColors.muted),
              visualDensity: VisualDensity.compact,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              padding: EdgeInsets.zero,
            ),
          ],
        ),
        const SizedBox(height: 18),
        Padding(
          key: const Key('home-daily-quote'),
          padding: const EdgeInsets.only(top: 16, left: 3, right: 3),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            child: Column(
              key: ValueKey(_messageIndex),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  message.headline,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.65,
                    fontWeight: FontWeight.w500,
                    color: Theme.of(context).colorScheme.onSurface,
                    shadows: [
                      Shadow(
                        color: Colors.black.withValues(alpha: .12),
                        blurRadius: 3,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  message.source,
                  textAlign: TextAlign.left,
                  style: const TextStyle(
                    fontSize: 9,
                    height: 1.2,
                    fontWeight: FontWeight.w400,
                    color: HColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),
        const SectionHeading(title: 'برنامه‌های امروز'),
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
                  margin: const EdgeInsets.only(bottom: 9),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 76),
                    child: ListTile(
                    dense: false,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    leading: const Icon(Icons.event_note_outlined, color: HColors.teal),
                    title: Text(task.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(task.status),
                    trailing: const Icon(Icons.chevron_left_rounded),
                    onTap: widget.onOpenFollowUps,
                    ),
                  ),
                ),
            ]);
          },
        ),
        const SizedBox(height: 44),
        const SectionHeading(title: 'آگهی‌های فعال'),
        _ActiveListings(),
        const SizedBox(height: 44),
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
            margin: const EdgeInsets.only(bottom: 9),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 76),
              child: ListTile(
              dense: false,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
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
          ),
      ]);
    },
  );
}

class _ActiveListings extends StatelessWidget {
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: DemoRecords.instance,
    builder: (context, _) {
      final rows = DemoRecords.instance.properties.where((property) =>
        !{'فروخته‌شده', 'اجاره‌رفته', 'متوقف', 'بایگانی'}.contains(property.status)).toList()
        ..sort((a, b) => (b.updatedAt ?? b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(b.id))
          .compareTo(a.updatedAt ?? a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(a.id)));
      if (rows.isEmpty) {
        return const _CompactEmpty(
          icon: Icons.campaign_outlined,
          message: 'آگهی فعال برای نمایش وجود ندارد.',
        );
      }
      return SizedBox(
        key: const Key('home-active-listings'),
        height: 174,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: rows.length,
          separatorBuilder: (_, __) => const SizedBox(width: 10),
          itemBuilder: (context, index) {
            final property = rows[index];
            final cover = DemoRecords.instance.coverFor(property.id);
            final offer = DemoRecords.instance.primaryOfferFor(property.id);
            return SizedBox(
              width: 252,
              child: Card(
                clipBehavior: Clip.antiAlias,
                margin: EdgeInsets.zero,
                child: InkWell(
                  key: Key('active-listing-${property.id}'),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => PropertyDetailScreen(id: property.id),
                  )),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (cover != null)
                        Image.file(File(cover.path), key: Key('home-active-photo-${property.id}'), fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const ColoredBox(color: HColors.secondary))
                      else
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topRight, end: Alignment.bottomLeft,
                              colors: [HColors.secondary, HColors.accent],
                            ),
                          ),
                          child: Center(child: Icon(Icons.apartment_rounded, size: 58, color: Colors.white38)),
                        ),
                      Positioned(left: 9, top: 9, child: DecoratedBox(
                        decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(16)),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          child: Text(property.status, style: const TextStyle(color: Colors.white, fontSize: 9)),
                        ),
                      )),
                      Positioned(left: 8, right: 8, bottom: 7, child: Container(
                        key: Key('home-active-plaque-${property.id}'),
                        padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                        decoration: BoxDecoration(
                          color: HColors.surface.withValues(alpha: .97),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: HColors.primary.withValues(alpha: .22)),
                          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .10), blurRadius: 10)],
                        ),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                          Text(property.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11)),
                          const SizedBox(height: 3),
                          Text('${property.neighborhood} · ${property.size} متر',
                            maxLines: 1, overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 9, color: HColors.muted)),
                          const SizedBox(height: 3),
                          Text(offer?.price ?? 'قیمت ثبت نشده',
                            maxLines: 1, overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800)),
                        ]),
                      )),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );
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
