import 'dart:async';
import 'dart:io';
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/hosseini_theme.dart';
import '../../core/utils/jalali_date.dart';
import '../../core/widgets/hosseini_orb.dart';
import 'follow_up_flows.dart' show FollowUpRecords;
import '../services/hosseini_ai_test_service.dart';
import 'record_flows.dart' show DemoRecords, PropertyDetailScreen;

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

    return DecoratedBox(
      decoration: const BoxDecoration(gradient: HColors.canvasGradient),
      child: ListView(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 112),
      children: [
        Row(
          children: [
            SizedBox(
              key: const Key('home-brand-avatar'),
              width: 44,
              height: 44,
              child: Image.asset(
                'logo.png',
                key: const Key('home-brand-logo'),
                width: 44,
                height: 44,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
              ),
            ),
            const SizedBox(width: 10),
            const Flexible(
              child: Text(
                'HOSSEINI',
                textDirection: TextDirection.ltr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, letterSpacing: 2),
              ),
            ),
            const Spacer(),
            _HomeDateButton(
              weekday: persianWeekday(tehranNow),
              date: jalali.dayMonth,
              onTap: widget.onOpenFollowUps,
            ),
          ],
        ),
        const SizedBox(height: 14),
        const _HomeSearchBar(),
        Padding(
          key: const Key('home-daily-quote'),
          padding: const EdgeInsets.only(top: 18, left: 2, right: 2),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            child: Column(
              key: ValueKey(_messageIndex),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  message.headline,
                  textAlign: TextAlign.right,
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.9,
                    fontWeight: FontWeight.w400,
                    color: HColors.muted,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  message.source,
                  textAlign: TextAlign.right,
                  textDirection: TextDirection.rtl,
                  style: const TextStyle(fontSize: 10, height: 1.2, fontWeight: FontWeight.w400, color: HColors.muted),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),
        const _HomeSectionHeading(title: 'برنامه‌های امروز'),
        AnimatedBuilder(
          animation: FollowUpRecords.instance,
          builder: (context, _) {
            final tasks = FollowUpRecords.instance.forDay(tehranNow)
                .where((task) => !['انجام‌شده', 'ردشده / لغوشده'].contains(task.status))
                .toList();
            if (tasks.isEmpty) return _DailyPlanEmpty(onTap: widget.onOpenFollowUps);
            return Container(
              decoration: BoxDecoration(
                gradient: HColors.cardGradient,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: HColors.outline),
                boxShadow: const [BoxShadow(color: HColors.cardShadow, blurRadius: 18, offset: Offset(0, 6))],
              ),
              foregroundDecoration: const BoxDecoration(
                border: Border(top: BorderSide(color: HColors.cardTopHighlight, width: 1)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Column(children: [
                for (var i = 0; i < tasks.length; i++) ...[
                  if (i > 0) const Divider(height: 1),
                  ListTile(
                    minLeadingWidth: 36,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
                    leading: const _HomeIconChip(icon: Icons.event_note_outlined),
                    title: Text(tasks[i].title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                    subtitle: Text(tasks[i].status, style: const TextStyle(fontSize: 11, color: HColors.muted)),
                    trailing: const Icon(Icons.chevron_left_rounded, size: 20, color: HColors.muted),
                    onTap: widget.onOpenFollowUps,
                  ),
                ],
              ]),
            );
          },
        ),
        const SizedBox(height: 28),
        const _HomeSectionHeading(title: 'آگهی‌های فعال'),
        _ActiveListings(),
        const SizedBox(height: 24),
      ],
      ),
    );
  }
}

class _HomeSectionHeading extends StatelessWidget {
  const _HomeSectionHeading({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: Text(title, style: const TextStyle(
        fontSize: 12, fontWeight: FontWeight.w400, color: HColors.muted,
      )),
    ),
  );
}

class _HomeDateButton extends StatelessWidget {
  const _HomeDateButton({required this.weekday, required this.date, this.onTap});
  final String weekday;
  final String date;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(24),
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
      child: Material(
        color: HColors.glassFill,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          key: const Key('home-date-button'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: HColors.glassBorder),
              boxShadow: const [BoxShadow(color: HColors.glassRing, blurRadius: 14, offset: Offset(0, 5))],
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 150),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.calendar_month_outlined, size: 16, color: HColors.primary),
                const SizedBox(width: 6),
                Flexible(
                  child: Text('$weekday $date', maxLines: 1, softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, height: 1.1)),
                ),
              ]),
            ),
          ),
        ),
      ),
    ),
  );
}

class _HomeSearchBar extends StatelessWidget {
  const _HomeSearchBar();

  @override
  Widget build(BuildContext context) => Container(
    height: 44,
    padding: const EdgeInsets.symmetric(horizontal: 16),
    decoration: BoxDecoration(
      gradient: HColors.cardGradient,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: HColors.outline, width: 1),
      boxShadow: const [BoxShadow(color: HColors.cardShadow, blurRadius: 18, offset: Offset(0, 6))],
    ),
    child: Row(children: [
      const Icon(Icons.search_rounded, size: 18, color: HColors.muted),
      const SizedBox(width: 9),
      const Expanded(child: Text('جستجوی فایل، مشتری، محله',
        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w400, color: HColors.placeholder),
        maxLines: 1, overflow: TextOverflow.ellipsis)),
      const SizedBox(width: 8),
      const Icon(Icons.tune_rounded, size: 18, color: HColors.muted),
    ]),
  );
}

class _HomeIconChip extends StatelessWidget {
  const _HomeIconChip({required this.icon});
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    width: 36,
    height: 36,
    decoration: const BoxDecoration(color: HColors.iconChip, shape: BoxShape.circle),
    child: Icon(icon, size: 18, color: HColors.icon),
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
        return const _CompactEmpty(icon: Icons.campaign_outlined, message: 'آگهی فعال برای نمایش وجود ندارد.');
      }
      return SizedBox(
        key: const Key('home-active-listings'),
        height: 178,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          reverse: false,
          padding: EdgeInsets.zero,
          itemCount: rows.length,
          separatorBuilder: (_, __) => const SizedBox(width: 10),
          itemBuilder: (context, index) {
            final property = rows[index];
            final cover = DemoRecords.instance.coverFor(property.id);
            final offer = DemoRecords.instance.primaryOfferFor(property.id);
            return _ActiveListingCard(
              property: property,
              coverPath: cover?.path,
              price: offer?.price,
            );
          },
        ),
      );
    },
  );
}

class _ActiveListingCard extends StatefulWidget {
  const _ActiveListingCard({required this.property, required this.coverPath, required this.price});
  final dynamic property;
  final String? coverPath;
  final String? price;

  @override
  State<_ActiveListingCard> createState() => _ActiveListingCardState();
}

class _ActiveListingCardState extends State<_ActiveListingCard> {
  bool _favorite = false;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 238,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Material(
        color: HColors.surface,
        child: InkWell(
          key: Key('active-listing-${widget.property.id}'),
          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => PropertyDetailScreen(id: widget.property.id),
          )),
          child: Stack(fit: StackFit.expand, children: [
            if (widget.coverPath != null)
              Image.file(File(widget.coverPath!), fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const ColoredBox(color: HColors.iconChip))
            else
              const DecoratedBox(
                decoration: BoxDecoration(gradient: LinearGradient(
                  begin: Alignment.topRight, end: Alignment.bottomLeft,
                  colors: [HColors.photoPlaceholderStart, HColors.photoPlaceholderEnd],
                )),
                child: Center(child: Icon(Icons.apartment_rounded, size: 52, color: HColors.photoPlaceholderIcon)),
              ),
            const DecoratedBox(
              decoration: BoxDecoration(gradient: LinearGradient(
                begin: Alignment.topCenter, end: Alignment.bottomCenter,
                colors: [HColors.photoShadeStart, Colors.transparent],
                stops: [0, .34],
              )),
            ),
            PositionedDirectional(
              top: 9, start: 9,
              child: _ListingGlassChip(text: 'فعال', showDot: true),
            ),
            PositionedDirectional(
              top: 9, end: 9,
              child: _ListingGlassChip(text: '${widget.property.neighborhood} · ${widget.property.size} متر'),
            ),
            Positioned(
              left: 8, right: 8, bottom: 8,
              child: Container(
                key: Key('home-active-plaque-${widget.property.id}'),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  gradient: HColors.cardGradient,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: HColors.outline),
                  boxShadow: const [BoxShadow(color: HColors.cardShadow, blurRadius: 12, offset: Offset(0, 3))],
                ),
                foregroundDecoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: HColors.cardTopHighlight, width: 1)),
                ),
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Text(widget.property.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: HColors.ink))),
                    const SizedBox(width: 5),
                    Material(
                      color: HColors.glassFill,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => setState(() => _favorite = !_favorite),
                        child: SizedBox(width: 28, height: 28, child: Icon(
                          _favorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          size: 16, color: _favorite ? HColors.favorite : HColors.muted,
                        )),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 2),
                  SizedBox(
                    width: double.infinity,
                    child: FittedBox(
                      key: Key('home-listing-price-${widget.property.id}'),
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        widget.price?.trim().isNotEmpty == true ? widget.price! : 'قیمت توافقی',
                        maxLines: 1,
                        softWrap: false,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: HColors.ink),
                      ),
                    ),
                  ),
                ]),
              ),
            ),
          ]),
        ),
      ),
    ),
  );
}

class _ListingGlassChip extends StatelessWidget {
  const _ListingGlassChip({required this.text, this.showDot = false});
  final String text;
  final bool showDot;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(maxWidth: 150, minHeight: 28),
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
    decoration: BoxDecoration(
      color: HColors.chipOverlay,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: HColors.chipBorder, width: .7),
    ),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      if (showDot) ...[
        Container(width: 6, height: 6, decoration: const BoxDecoration(color: HColors.success, shape: BoxShape.circle)),
        const SizedBox(width: 5),
      ],
      Flexible(child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 11, color: HColors.onPhoto, fontWeight: FontWeight.w400))),
    ]),
  );
}
 
class _DailyPlanEmpty extends StatelessWidget {
  const _DailyPlanEmpty({this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: HColors.surface,
    borderRadius: BorderRadius.circular(20),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        constraints: const BoxConstraints(minHeight: 76),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          gradient: HColors.cardGradient,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: HColors.outline),
          boxShadow: const [BoxShadow(color: HColors.cardShadow, blurRadius: 18, offset: Offset(0, 6))],
        ),
        foregroundDecoration: const BoxDecoration(
          border: Border(top: BorderSide(color: HColors.cardTopHighlight, width: 1)),
        ),
        child: Row(children: [
          const _HomeIconChip(icon: Icons.calendar_month_outlined),
          const SizedBox(width: 12),
          const Expanded(child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('برنامه‌ای برای امروز ثبت نشده', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
              SizedBox(height: 4),
              Text('قرار یا پیگیری بعدی را ثبت کن.', style: TextStyle(fontSize: 11, color: HColors.muted)),
            ],
          )),
          const Icon(Icons.chevron_left_rounded, size: 20, color: HColors.muted),
        ]),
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

class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  static const _suggestions = [
    'یک دفتر اداری در ونک حدود ۱۵۰ متر برای خرید پیدا کن',
    'مالک‌های آزمایشی را نشان بده',
    'نیاز مشتری فرضی نازنین را با فایل‌ها تطبیق بده',
  ];

  final _service = HosseiniAiTestService();
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final List<_AssistantChatMessage> _messages = [];
  String? _ownerTestToken;
  bool _sending = false;

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    _ownerTestToken = null;
    super.dispose();
  }

  Future<String?> _requestTestToken() async {
    final controller = TextEditingController();
    final token = await showDialog<String>(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('کد دسترسی آزمایشی'),
          content: TextField(
            controller: controller,
            autofocus: true,
            obscureText: true,
            decoration: const InputDecoration(hintText: 'کد را وارد کن'),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('انصراف')),
            FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()),
              child: const Text('تأیید')),
          ],
        ),
      ),
    );
    controller.dispose();
    if (token != null && token.isNotEmpty && mounted) {
      setState(() => _ownerTestToken = token);
    }
    return token;
  }

  Future<void> _send([String? suggestedText]) async {
    final text = (suggestedText ?? _input.text).trim();
    if (text.isEmpty || _sending) return;
    if (!_service.isConfigured) {
      setState(() {
        _messages.add(const _AssistantChatMessage(
          text: 'محیط اتصال هوش مصنوعی هنوز آماده نشده است. صفحه گفتگو آماده تست رابط کاربری است؛ پس از راه‌اندازی سرویس آزمایشی، همین بخش به مدل واقعی متصل می‌شود.',
          isUser: false,
        ));
      });
      _input.clear();
      _scrollToEnd();
      return;
    }

    var token = _ownerTestToken;
    if (token == null || token.isEmpty) {
      token = await _requestTestToken();
      if (token == null || token.isEmpty || !mounted) return;
    }

    setState(() {
      _messages.add(_AssistantChatMessage(text: text, isUser: true));
      _sending = true;
    });
    _input.clear();
    _scrollToEnd();

    try {
      final reply = await _service.sendMessage(text, ownerTestToken: token);
      if (!mounted) return;
      setState(() {
        _messages.add(_AssistantChatMessage(
          text: reply.displayText,
          isUser: false,
          metadata: 'مدل واقعی: ${reply.model} · داده ساختگی',
        ));
      });
    } on HosseiniAiTestException catch (error) {
      if (!mounted) return;
      setState(() => _messages.add(_AssistantChatMessage(text: error.message, isUser: false)));
    } finally {
      if (mounted) {
        setState(() => _sending = false);
        _scrollToEnd();
      }
    }
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(
        title: const Text('HOSSEINI AI'),
        actions: [
          IconButton(
            key: const Key('assistant-test-token-button'),
            tooltip: 'کد دسترسی آزمایشی',
            onPressed: _requestTestToken,
            icon: const Icon(Icons.key_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: HColors.gold.withValues(alpha: .10),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: HColors.gold.withValues(alpha: .35)),
            ),
            child: const Text(
              'محیط آزمایشی — فقط از اطلاعات کاملاً ساختگی استفاده کن. اطلاعات واقعی مالک، مشتری یا ملک را وارد نکن.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, height: 1.7, color: HColors.muted),
            ),
          ),
          Expanded(
            child: _messages.isEmpty
              ? ListView(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
                  children: [
                    const Center(child: HosseiniOrb(size: 88)),
                    const SizedBox(height: 14),
                    const Text('دستیار هوشمند HOSSEINI',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text(
                      _service.isConfigured
                        ? 'برای شروع، یکی از درخواست‌های آزمایشی را انتخاب کن.'
                        : 'رابط گفتگو آماده است؛ اتصال مدل واقعی پس از راه‌اندازی سرویس آزمایشی فعال می‌شود.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: HColors.muted, height: 1.8, fontSize: 12),
                    ),
                    const SizedBox(height: 18),
                    for (var index = 0; index < _suggestions.length; index++)
                      Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          key: Key('assistant-suggestion-$index'),
                          leading: const Icon(Icons.lightbulb_outline_rounded, color: HColors.gold),
                          title: Text(_suggestions[index], style: const TextStyle(fontSize: 12)),
                          onTap: () => _send(_suggestions[index]),
                        ),
                      ),
                  ],
                )
              : ListView.builder(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 18),
                  itemCount: _messages.length + (_sending ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (_sending && index == _messages.length) {
                      return const Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Padding(
                          padding: EdgeInsets.all(12),
                          child: SizedBox(width: 20, height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2)),
                        ),
                      );
                    }
                    final message = _messages[index];
                    return _AssistantMessageBubble(message: message);
                  },
                ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('assistant-message-input'),
                      controller: _input,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: 'درخواست آزمایشی را بنویس…',
                        filled: true,
                        fillColor: HColors.surface,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide(color: HColors.outline),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide(color: HColors.outline),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    key: const Key('assistant-send-button'),
                    onPressed: _sending ? null : () => _send(),
                    icon: const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _AssistantChatMessage {
  const _AssistantChatMessage({required this.text, required this.isUser, this.metadata});
  final String text;
  final bool isUser;
  final String? metadata;
}

class _AssistantMessageBubble extends StatelessWidget {
  const _AssistantMessageBubble({required this.message});
  final _AssistantChatMessage message;

  @override
  Widget build(BuildContext context) => Align(
    alignment: message.isUser ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
    child: Container(
      constraints: const BoxConstraints(maxWidth: 330),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: message.isUser ? HColors.primary.withValues(alpha: .12) : HColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: HColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message.text, style: const TextStyle(fontSize: 12, height: 1.8)),
          if (message.metadata != null) ...[
            const SizedBox(height: 6),
            Text(message.metadata!, style: const TextStyle(fontSize: 9, color: HColors.muted)),
          ],
        ],
      ),
    ),
  );
}
