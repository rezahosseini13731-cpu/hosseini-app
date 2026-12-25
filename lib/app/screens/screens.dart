import 'dart:io';
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../core/theme/hosseini_theme.dart';
import '../../core/utils/jalali_date.dart';
import 'appearance_screen.dart';
import 'customer_flows.dart' show CustomerDetailScreen, CustomerRecords;

import 'follow_up_flows.dart' show FollowUpRecords, FollowUpTask;
import 'record_flows.dart' show DemoRecords, PropertyDetailScreen;

export 'assistant_screen.dart' show AssistantScreen;

export 'record_flows.dart' show PropertiesScreen;
export 'customer_flows.dart' show CustomersScreen, CustomerDetailScreen, CustomerRecords;
export 'person_profile_screen.dart' show PeopleDirectoryScreen, PersonProfileScreen;
export 'follow_up_flows.dart' show FollowUpsScreen, FollowUpFullDetailScreen, FollowUpRecords, showFollowUpTaskComposer;

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    this.onOpenFollowUps,
    this.onOpenProperties,
    this.onOpenPeople,
  });

  final VoidCallback? onOpenFollowUps;
  final VoidCallback? onOpenProperties;
  final VoidCallback? onOpenPeople;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  Widget build(BuildContext context) {
    final tehranNow = tehranBusinessDateTime();
    final jalali = JalaliDate.fromGregorian(tehranNow);

    return DecoratedBox(
      decoration: BoxDecoration(gradient: HColors.canvasGradient),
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
              IconButton(
                tooltip: 'ظاهر برنامه',
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const AppearanceScreen()),
                ),
                icon: Icon(Icons.palette_outlined, color: HColors.primary),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Padding(
            key: const Key('home-daily-quote'),
            padding: const EdgeInsetsDirectional.only(start: 2, end: 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'خوش آمدی',
                  style: TextStyle(
                    fontSize: 21,
                    height: 1.5,
                    fontWeight: FontWeight.w600,
                    color: HColors.ink,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'فایل‌ها، مشتری‌ها و برنامه امروز را یک‌جا مدیریت کن.',
                  style: TextStyle(fontSize: 12, height: 1.8, color: HColors.muted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const _HomeSearchBar(),
          const SizedBox(height: 24),
          _HomeSectionHeading(
            title: 'برنامه امروز',
            actionLabel: 'تقویم',
            onAction: widget.onOpenFollowUps,
          ),
          AnimatedBuilder(
            animation: FollowUpRecords.instance,
            builder: (context, _) {
              final tasks = FollowUpRecords.instance.forDashboard(tehranNow);
              if (tasks.isEmpty) return _DailyPlanEmpty(onTap: widget.onOpenFollowUps);
              return Container(
                decoration: BoxDecoration(
                  gradient: HColors.cardGradient,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: HColors.outline),
                  boxShadow: [
                    BoxShadow(color: HColors.cardShadow, blurRadius: 18, offset: const Offset(0, 6)),
                  ],
                ),
                foregroundDecoration: BoxDecoration(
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
                      title: Text(tasks[i].title,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                      subtitle: Text(
                        _dashboardTaskSubtitle(tasks[i], tehranNow),
                        style: TextStyle(fontSize: 11, color: HColors.muted),
                      ),
                      trailing: Icon(Icons.chevron_left_rounded, size: 20, color: HColors.muted),
                      onTap: widget.onOpenFollowUps,
                    ),
                  ],
                ]),
              );
            },
          ),
          const SizedBox(height: 26),
          _HomeSectionHeading(
            title: 'ملک‌های فعال',
            actionLabel: 'همه',
            onAction: widget.onOpenProperties,
          ),
          _ActiveListings(),
          const SizedBox(height: 24),
          _HomeSectionHeading(
            title: 'مشتریان اخیر',
            actionLabel: 'همه',
            onAction: widget.onOpenPeople,
          ),
          const _RecentClients(),
        ],
      ),
    );
  }
}

String _dashboardTaskSubtitle(FollowUpTask task, DateTime now) {
  final due = tehranBusinessDateTime(task.dueAt);
  final today = DateTime(now.year, now.month, now.day);
  final dueDay = DateTime(due.year, due.month, due.day);
  if (dueDay.isBefore(today)) {
    return 'عقب‌افتاده · ${JalaliDate.fromGregorian(due).dayMonth} · ${task.status}';
  }
  return task.status;
}

class _HomeSectionHeading extends StatelessWidget {
  const _HomeSectionHeading({required this.title, this.actionLabel, this.onAction});
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(children: [
      Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: HColors.ink)),
      const Spacer(),
      if (actionLabel != null && onAction != null)
        TextButton(
          onPressed: onAction,
          style: TextButton.styleFrom(
            minimumSize: const Size(0, 32),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(actionLabel!, style: TextStyle(fontSize: 11, color: HColors.primary)),
        ),
    ]),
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
          key:  Key('home-date-button'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            constraints:  BoxConstraints(minHeight: 44),
            padding:  EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: HColors.glassBorder),
              boxShadow:  [BoxShadow(color: HColors.glassRing, blurRadius: 14, offset: Offset(0, 5))],
            ),
            child: ConstrainedBox(
              constraints:  BoxConstraints(maxWidth: 150),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                 Icon(Icons.calendar_month_outlined, size: 16, color: HColors.primary),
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
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(22),
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: HColors.glassFill,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: HColors.glassBorder, width: 1),
          boxShadow: [
            BoxShadow(color: HColors.cardShadow, blurRadius: 18, offset: const Offset(0, 6)),
          ],
        ),
        child: Row(children: [
          Icon(Icons.search_rounded, size: 18, color: HColors.muted),
          const SizedBox(width: 9),
          Expanded(child: Text('جستجوی ملک یا مشتری',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w400, color: HColors.placeholder),
            maxLines: 1, overflow: TextOverflow.ellipsis)),
          const SizedBox(width: 8),
          Icon(Icons.tune_rounded, size: 18, color: HColors.muted),
        ]),
      ),
    ),
  );
}

class _HomeIconChip extends StatelessWidget {
  const _HomeIconChip({required this.icon});
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    width: 36,
    height: 36,
    decoration:  BoxDecoration(color: HColors.iconChip, shape: BoxShape.circle),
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
        height: 226,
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
                errorBuilder: (_, __, ___) =>  ColoredBox(color: HColors.iconChip))
            else
               DecoratedBox(
                decoration: BoxDecoration(gradient: LinearGradient(
                  begin: Alignment.topRight, end: Alignment.bottomLeft,
                  colors: [HColors.photoPlaceholderStart, HColors.photoPlaceholderEnd],
                )),
                child: Center(child: Icon(Icons.apartment_rounded, size: 52, color: HColors.photoPlaceholderIcon)),
              ),
             DecoratedBox(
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
                padding:  EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  gradient: HColors.cardGradient,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: HColors.outline),
                  boxShadow:  [BoxShadow(color: HColors.cardShadow, blurRadius: 12, offset: Offset(0, 3))],
                ),
                foregroundDecoration:  BoxDecoration(
                  border: Border(top: BorderSide(color: HColors.cardTopHighlight, width: 1)),
                ),
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Text(widget.property.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style:  TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: HColors.ink))),
                     SizedBox(width: 5),
                    Material(
                      color: HColors.glassFill,
                      shape:  CircleBorder(),
                      child: InkWell(
                        customBorder:  CircleBorder(),
                        onTap: () => setState(() => _favorite = !_favorite),
                        child: SizedBox(width: 28, height: 28, child: Icon(
                          _favorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          size: 16, color: _favorite ? HColors.favorite : HColors.muted,
                        )),
                      ),
                    ),
                  ]),
                   SizedBox(height: 2),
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
                        style:  TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: HColors.ink),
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
    constraints:  BoxConstraints(maxWidth: 150, minHeight: 28),
    padding:  EdgeInsets.symmetric(horizontal: 8, vertical: 5),
    decoration: BoxDecoration(
      color: HColors.chipOverlay,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: HColors.chipBorder, width: .7),
    ),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      if (showDot) ...[
        Container(width: 6, height: 6, decoration:  BoxDecoration(color: HColors.success, shape: BoxShape.circle)),
         SizedBox(width: 5),
      ],
      Flexible(child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis,
        style:  TextStyle(fontSize: 11, color: HColors.onPhoto, fontWeight: FontWeight.w400))),
    ]),
  );
}
 
class _RecentClients extends StatelessWidget {
  const _RecentClients();

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: DemoRecords.instance,
    builder: (context, _) => AnimatedBuilder(
      animation: CustomerRecords.instance,
      builder: (context, _) {
        final people = DemoRecords.instance.people
            .where((person) => person.roles.contains('مشتری'))
            .toList()
          ..sort((a, b) {
            final aHistory = CustomerRecords.instance.historyFor(a.id);
            final bHistory = CustomerRecords.instance.historyFor(b.id);
            final aAt = aHistory.isEmpty ? DemoRecords.instance.lastPersonUpdateAt(a.id) : aHistory.first.occurredAt;
            final bAt = bHistory.isEmpty ? DemoRecords.instance.lastPersonUpdateAt(b.id) : bHistory.first.occurredAt;
            if (aAt == null && bAt == null) return b.id.compareTo(a.id);
            if (aAt == null) return 1;
            if (bAt == null) return -1;
            return bAt.compareTo(aAt);
          });

        if (people.isEmpty) {
          return const _CompactEmpty(
            icon: Icons.people_outline_rounded,
            message: 'هنوز مشتری‌ای ثبت نشده است.',
          );
        }

        return SizedBox(
          key: const Key('home-recent-clients'),
          height: 116,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.zero,
            itemCount: people.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final person = people[index];
              final profile = CustomerRecords.instance.profileFor(person.id);
              final history = CustomerRecords.instance.historyFor(person.id);
              final lastActivity = history.isEmpty ? null : history.first;
              final words = person.name.trim().split(RegExp(r'\s+')).where((word) => word.isNotEmpty).take(2);
              final initials = words.map((word) => String.fromCharCode(word.runes.first)).join();
              final request = profile.needs.isNotEmpty
                  ? '${profile.needs.first.deal} · ${profile.needs.first.propertyType}'
                  : person.areas.trim().isNotEmpty ? person.areas : 'نیاز هنوز ثبت نشده';
              final dateLabel = lastActivity == null
                  ? 'بدون تعامل ثبت‌شده'
                  : JalaliDate.fromGregorian(tehranBusinessDateTime(lastActivity.occurredAt)).dayMonth;
              final archived = profile.stage.contains('بایگانی');
              final statusColor = archived
                  ? HColors.muted
                  : profile.stage.contains('مذاکره') || profile.stage.contains('موفق')
                      ? HColors.success
                      : HColors.primary;

              return SizedBox(
                width: 258,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                    child: Material(
                      color: HColors.glassFill,
                      child: InkWell(
                      key: Key('home-recent-client-${person.id}'),
                      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                        builder: (_) => CustomerDetailScreen(personId: person.id),
                      )),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                        decoration: BoxDecoration(
                          border: Border.all(color: HColors.glassBorder),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(color: HColors.cardShadow, blurRadius: 14, offset: const Offset(0, 4)),
                          ],
                        ),
                        child: Row(children: [
                          Container(
                            width: 42,
                            height: 42,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: .14),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(initials,
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: statusColor)),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(person.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                                const SizedBox(height: 3),
                                Text(request, maxLines: 1, overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 10, color: HColors.muted)),
                                const SizedBox(height: 4),
                                Row(children: [
                                  Container(width: 6, height: 6,
                                    decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle)),
                                  const SizedBox(width: 5),
                                  Expanded(
                                    child: Text(profile.stage, maxLines: 1, overflow: TextOverflow.ellipsis,
                                      style: TextStyle(fontSize: 9, color: statusColor)),
                                  ),
                                  const SizedBox(width: 4),
                                  SizedBox(
                                    width: 58,
                                    child: Text(dateLabel, maxLines: 1, overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.end,
                                      style: TextStyle(fontSize: 9, color: HColors.muted)),
                                  ),
                                ]),
                              ],
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(Icons.chevron_left_rounded, size: 17, color: HColors.muted),
                        ]),
                      ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    ),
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
        constraints:  BoxConstraints(minHeight: 76),
        padding:  EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          gradient: HColors.cardGradient,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: HColors.outline),
          boxShadow:  [BoxShadow(color: HColors.cardShadow, blurRadius: 18, offset: Offset(0, 6))],
        ),
        foregroundDecoration:  BoxDecoration(
          border: Border(top: BorderSide(color: HColors.cardTopHighlight, width: 1)),
        ),
        child: Row(children: [
           _HomeIconChip(icon: Icons.calendar_month_outlined),
           SizedBox(width: 12),
           Expanded(child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('برنامه‌ای برای امروز ثبت نشده', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
              SizedBox(height: 4),
              Text('قرار یا پیگیری بعدی را ثبت کن.', style: TextStyle(fontSize: 11, color: HColors.muted)),
            ],
          )),
           Icon(Icons.chevron_left_rounded, size: 20, color: HColors.muted),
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
        padding:  EdgeInsets.symmetric(horizontal: 14, vertical: 15),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(17),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: HColors.muted),
             SizedBox(width: 11),
            Expanded(child: Text(message,
              style:  TextStyle(fontSize: 12, color: HColors.muted))),
          ],
        ),
      );
}
