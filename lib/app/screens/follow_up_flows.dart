import 'package:flutter/material.dart';
import '../../core/theme/hosseini_theme.dart';
import '../../core/utils/jalali_date.dart';
import '../../core/widgets/section_heading.dart';
import 'record_flows.dart' show DemoRecords, PersonRecord, PropertyRecord, OfferRecord, PropertyDetailScreen;
import 'person_profile_screen.dart' show PersonProfileScreen;

const followUpTypes = <String>['تماس', 'یادآوری', 'بازدید', 'مذاکره', 'ارسال فایل', 'سایر'];
const followUpOpenStatuses = <String>['در حال پیگیری', 'منتظر پاسخ', 'به تعویق افتاده'];
const followUpClosedStatuses = <String>['انجام‌شده', 'ردشده / لغوشده'];

class FollowUpDueChange {
  const FollowUpDueChange(this.previousDueAt, this.newDueAt, this.changedAt);
  final DateTime previousDueAt, newDueAt, changedAt;
}
class FollowUpActivity {
  const FollowUpActivity(this.id, this.title, this.detail, this.occurredAt);
  final int id;
  final String title, detail;
  final DateTime occurredAt;
}
class FollowUpNote {
  const FollowUpNote(this.body, {this.author, this.createdAt});
  final String body;
  final String? author;
  final DateTime? createdAt;
}
class FollowUpTask {
  const FollowUpTask({
    required this.id, required this.title, required this.type, required this.status,
    required this.dueAt, required this.createdAt, this.description = '',
    this.personId, this.propertyId, this.offerId, this.visitConfirmed = false,
    this.dueChanges = const [], this.notes = const [], this.activity = const [],
  });
  final int id;
  final String title, type, status, description;
  final DateTime dueAt, createdAt;
  final int? personId, propertyId, offerId;
  final bool visitConfirmed;
  final List<FollowUpDueChange> dueChanges;
  final List<FollowUpNote> notes;
  final List<FollowUpActivity> activity;
  FollowUpTask copyWith({String? status, DateTime? dueAt, List<FollowUpDueChange>? dueChanges, List<FollowUpActivity>? activity, List<FollowUpNote>? notes}) =>
    FollowUpTask(id: id, title: title, type: type, status: status ?? this.status,
      dueAt: dueAt ?? this.dueAt, createdAt: createdAt, description: description,
      personId: personId, propertyId: propertyId, offerId: offerId, visitConfirmed: visitConfirmed,
      dueChanges: dueChanges ?? this.dueChanges, notes: notes ?? this.notes, activity: activity ?? this.activity);
}
class IncomingActivity {
  const IncomingActivity(this.title, this.detail, this.occurredAt);
  final String title, detail;
  final DateTime occurredAt;
}
class IncomingWorkItem {
  const IncomingWorkItem({
    required this.id, required this.type, required this.title, required this.status,
    required this.receivedAt, this.detail = '', this.source = 'ثبت دستی مالک',
    this.personId, this.propertyId, this.offerId, this.requestedVisitAt, this.remindAt, this.convertedTaskId,
    this.activity = const [],
  });
  final int id;
  final String type, title, status, detail, source;
  final DateTime receivedAt;
  final int? personId, propertyId, offerId, convertedTaskId;
  final DateTime? requestedVisitAt, remindAt;
  final List<IncomingActivity> activity;
  bool get isOpen => convertedTaskId == null && status != 'ردشده / بسته‌شده';
  IncomingWorkItem copyWith({String? status, DateTime? remindAt, int? convertedTaskId, List<IncomingActivity>? activity}) =>
    IncomingWorkItem(id: id, type: type, title: title, status: status ?? this.status,
      receivedAt: receivedAt, detail: detail, source: source, personId: personId,
      propertyId: propertyId, offerId: offerId, requestedVisitAt: requestedVisitAt,
      remindAt: remindAt ?? this.remindAt, convertedTaskId: convertedTaskId ?? this.convertedTaskId,
      activity: activity ?? this.activity);
}

class FollowUpRecords extends ChangeNotifier {
  FollowUpRecords._();
  static final instance = FollowUpRecords._();
  int _taskId = 1, _incomingId = 1, _activityId = 1;
  final List<FollowUpTask> _tasks = [];
  final List<IncomingWorkItem> _incoming = [];
  final Map<String, String> quickTaskDraft = {};

  void saveQuickTaskDraft(Map<String, String> values) {
    quickTaskDraft
      ..clear()
      ..addAll(values);
  }
  void clearQuickTaskDraft() => quickTaskDraft.clear();
  List<FollowUpTask> get tasks => List.unmodifiable(_tasks);
  List<IncomingWorkItem> get incoming => List.unmodifiable(_incoming.where((e) => e.isOpen));
  List<IncomingWorkItem> get resolvedIncoming => List.unmodifiable(_incoming.where((e) => !e.isOpen));
  FollowUpTask? taskById(int id) { for (final t in _tasks) { if (t.id == id) return t; } return null; }

  void _validateLinks(int? personId, int? propertyId, int? offerId) {
    if (personId != null && !DemoRecords.instance.people.any((p) => p.id == personId)) throw ArgumentError('شخص مرتبط پیدا نشد.');
    if (propertyId != null && !DemoRecords.instance.properties.any((p) => p.id == propertyId)) throw ArgumentError('ملک مرتبط پیدا نشد.');
    if (offerId != null && propertyId == null) throw ArgumentError('ارتباط پیشنهاد بدون ملک مرجع مجاز نیست.');
    if (offerId != null && !DemoRecords.instance.offers.any((o) => o.id == offerId)) throw ArgumentError('پیشنهاد مرتبط پیدا نشد.');
    if (offerId != null && propertyId != null && DemoRecords.instance.offers.firstWhere((o) => o.id == offerId).propertyId != propertyId) throw ArgumentError('پیشنهاد متعلق به ملک انتخاب‌شده نیست.');
  }
  FollowUpTask addTask({required String title, required String type, required DateTime dueAt,
    String description = '', int? personId, int? propertyId, int? offerId, bool visitConfirmed = false}) {
    if (title.trim().isEmpty) throw ArgumentError('عنوان کار الزامی است.');
    if (!followUpTypes.contains(type)) throw ArgumentError.value(type, 'type');
    final now = DateTime.now().toUtc();
    if (!dueAt.toUtc().isAfter(now)) throw ArgumentError.value(dueAt, 'dueAt', 'Task due time must be in the future');
    _validateLinks(personId, propertyId, offerId);
    final task = FollowUpTask(id: _taskId++, title: title.trim(), type: type,
      status: 'در حال پیگیری', dueAt: dueAt.toUtc(), createdAt: now,
      description: description.trim(), personId: personId, propertyId: propertyId, offerId: offerId,
      visitConfirmed: visitConfirmed,
      activity: [FollowUpActivity(_activityId++, 'پیگیری ثبت شد', title.trim(), now)]);
    _tasks.insert(0, task); notifyListeners(); return task;
  }
  void addNote(int id, String body) {
    final i = _tasks.indexWhere((t) => t.id == id);
    if (i < 0) throw ArgumentError.value(id, 'id', 'Task not found');
    if (body.trim().isEmpty) throw ArgumentError.value(body, 'body', 'A note cannot be empty');
    final old = _tasks[i], now = DateTime.now().toUtc();
    _tasks[i] = old.copyWith(notes: [FollowUpNote(body.trim(), createdAt: now), ...old.notes],
      activity: [FollowUpActivity(_activityId++, 'یادداشت پیگیری ثبت شد', 'یادداشت داخلی جدید ثبت شد', now), ...old.activity]);
    notifyListeners();
  }
  void updateStatus(int id, String status) {
    if (![...followUpOpenStatuses, ...followUpClosedStatuses].contains(status)) throw ArgumentError.value(status, 'status');
    final i = _tasks.indexWhere((t) => t.id == id);
    if (i < 0) throw ArgumentError.value(id, 'id', 'Task not found');
    final old = _tasks[i]; if (old.status == status) return;
    if (followUpClosedStatuses.contains(old.status)) throw StateError('وضعیت نهایی پیگیری بدون گردش‌کار تأییدشده قابل بازگشایی نیست.');
    final now = DateTime.now().toUtc();
    _tasks[i] = old.copyWith(status: status, activity: [
      FollowUpActivity(_activityId++, 'وضعیت پیگیری تغییر کرد', '${old.status} ← ${status}', now), ...old.activity,
    ]);
    notifyListeners();
  }
  void reschedule(int id, DateTime dueAt) {
    final i = _tasks.indexWhere((t) => t.id == id);
    if (i < 0) throw ArgumentError.value(id, 'id', 'Task not found');
    final old = _tasks[i];
    if (followUpClosedStatuses.contains(old.status)) throw StateError('کار بسته‌شده قابل تغییر موعد نیست.');
    final now = DateTime.now().toUtc(), next = dueAt.toUtc();
    if (!next.isAfter(now)) throw ArgumentError.value(dueAt, 'dueAt', 'موعد جدید باید در آینده باشد.');
    _tasks[i] = old.copyWith(dueAt: next,
      dueChanges: [...old.dueChanges, FollowUpDueChange(old.dueAt, next, now)],
      activity: [FollowUpActivity(_activityId++, 'موعد تغییر کرد', '${formatFollowUpDateTime(old.dueAt)} ← ${formatFollowUpDateTime(next)}', now), ...old.activity]);
    notifyListeners();
  }
  IncomingWorkItem addIncoming({required String type, required String title, String detail = '',
    int? personId, int? propertyId, int? offerId, DateTime? requestedVisitAt}) {
    if (!['درخواست بازدید', 'پیشنهاد تطبیق', 'سایر ورودی‌ها'].contains(type)) throw ArgumentError.value(type, 'type');
    if (title.trim().isEmpty) throw ArgumentError('عنوان ورودی الزامی است.');
    if (requestedVisitAt != null && type != 'درخواست بازدید') throw ArgumentError('زمان پیشنهادی فقط برای درخواست بازدید قابل ثبت است.');
    if (requestedVisitAt != null && !requestedVisitAt.toUtc().isAfter(DateTime.now().toUtc())) throw ArgumentError('زمان پیشنهادی بازدید باید در آینده باشد.');
    _validateLinks(personId, propertyId, offerId);
    final item = IncomingWorkItem(id: _incomingId++, type: type, title: title.trim(),
      status: type == 'درخواست بازدید' ? 'در انتظار هماهنگی' : 'در انتظار بررسی',
      receivedAt: DateTime.now().toUtc(), detail: detail.trim(),
      personId: personId, propertyId: propertyId, offerId: offerId, requestedVisitAt: requestedVisitAt?.toUtc(),
      activity: [IncomingActivity('ورودی دریافت شد', 'ورودی برای بررسی مالک ثبت شد', DateTime.now().toUtc())]);
    _incoming.insert(0, item); notifyListeners(); return item;
  }
  FollowUpTask convertIncoming(int id, {required DateTime dueAt, required bool visit}) {
    final i = _incoming.indexWhere((e) => e.id == id && e.isOpen);
    if (i < 0) throw StateError('ورودی دیگر باز نیست.');
    final item = _incoming[i];
    if (visit != (item.type == 'درخواست بازدید')) throw StateError('نوع تبدیل با نوع ورودی سازگار نیست.');
    final task = addTask(title: visit ? 'بازدید هماهنگ‌شده: ${item.title}' : 'پیگیری ارسال فایل: ${item.title}',
      type: visit ? 'بازدید' : 'ارسال فایل', dueAt: dueAt, description: item.detail,
      personId: item.personId, propertyId: item.propertyId, offerId: item.offerId, visitConfirmed: visit);
    _incoming[i] = item.copyWith(status: 'تبدیل به پیگیری', convertedTaskId: task.id,
      activity: [IncomingActivity('به پیگیری تبدیل شد', 'پیگیری شماره ${task.id} ایجاد شد', DateTime.now().toUtc()), ...item.activity]);
    notifyListeners(); return task;
  }
  void deferTask(int id, DateTime reminderAt) {
    reschedule(id, reminderAt);
    updateStatus(id, 'به تعویق افتاده');
  }
  void deferIncoming(int id, DateTime reminderAt) {
    final i = _incoming.indexWhere((e) => e.id == id && e.isOpen);
    if (i < 0) throw StateError('ورودی دیگر باز نیست.');
    final reminder = reminderAt.toUtc();
    if (!reminder.isAfter(DateTime.now().toUtc())) throw ArgumentError.value(reminderAt, 'reminderAt', 'زمان یادآوری باید در آینده باشد.');
    final old = _incoming[i];
    _incoming[i] = old.copyWith(status: 'موکول‌شده', remindAt: reminder,
      activity: [IncomingActivity('بررسی به تعویق افتاد', 'یادآوری بررسی: ${formatFollowUpDateTime(reminder)}', DateTime.now().toUtc()), ...old.activity]);
    notifyListeners();
  }
  void dismissIncoming(int id) {
    final i = _incoming.indexWhere((e) => e.id == id && e.isOpen);
    if (i < 0) throw StateError('ورودی دیگر باز نیست.');
    final old = _incoming[i];
    _incoming[i] = old.copyWith(status: 'ردشده / بسته‌شده',
      activity: [IncomingActivity('ورودی رد / بسته شد', 'با تصمیم صریح مالک از موارد باز خارج شد', DateTime.now().toUtc()), ...old.activity]);
    notifyListeners();
  }
  DateTime? latestActivityForPerson(int id) {
    final dates = _tasks.where((task) => task.personId == id)
        .expand((task) => task.activity).map((event) => event.occurredAt).toList()
      ..sort((a,b) => b.compareTo(a));
    return dates.isEmpty ? null : dates.first;
  }
  List<FollowUpTask> forPerson(int id) => _tasks.where((t) => t.personId == id && !followUpClosedStatuses.contains(t.status)).toList()..sort((a,b)=>a.dueAt.compareTo(b.dueAt));
  List<FollowUpTask> forDay(DateTime day) => _tasks.where((t) {
    final d = tehranBusinessDateTime(t.dueAt);
    return d.year == day.year && d.month == day.month && d.day == day.day;
  }).toList()..sort((a,b)=>a.dueAt.compareTo(b.dueAt));
}

String _fa(String s) => s.replaceAll('0','۰').replaceAll('1','۱').replaceAll('2','۲').replaceAll('3','۳').replaceAll('4','۴').replaceAll('5','۵').replaceAll('6','۶').replaceAll('7','۷').replaceAll('8','۸').replaceAll('9','۹');
String formatFollowUpDateTime(DateTime utc) {
  final d = tehranBusinessDateTime(utc), j = JalaliDate.fromGregorian(tehranBusinessDateTime(utc));
  return '${j.formatted} · ${_fa(d.hour.toString().padLeft(2,'0'))}:${_fa(d.minute.toString().padLeft(2,'0'))}';
}
String _bucket(FollowUpTask task, DateTime now) {
  final d = tehranBusinessDateTime(task.dueAt), day = DateTime(d.year,d.month,d.day), today = DateTime(now.year,now.month,now.day);
  return day.isBefore(today) ? 'عقب‌افتاده' : day == today ? 'امروز' : 'آینده';
}
Future<DateTime?> pickFollowUpDateTime(BuildContext context, {DateTime? initial}) async {
  final now = tehranBusinessDateTime(), start = initial == null ? now : tehranBusinessDateTime(initial);
  final first = DateTime(now.year, now.month, now.day);
  final proposed = DateTime(start.year, start.month, start.day);
  final initialDate = proposed.isBefore(first) ? first : proposed;
  final date = await showDatePicker(context: context, initialDate: initialDate,
    firstDate: first, lastDate: DateTime(now.year+5), helpText: 'انتخاب تاریخ موعد');
  if (date == null || !context.mounted) return null;
  if (date.weekday == DateTime.friday) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('توجه: تاریخ انتخاب‌شده جمعه است.')));
  }
  final time = await showTimePicker(context: context, initialTime: TimeOfDay(hour:start.hour,minute:start.minute), helpText:'انتخاب ساعت دقیق');
  if (time == null) return null;
  final result = DateTime.utc(date.year,date.month,date.day,time.hour,time.minute).subtract(const Duration(hours:3,minutes:30));
  if (!result.isAfter(DateTime.now().toUtc())) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('موعد باید در آینده انتخاب شود.')));
    return null;
  }
  return result;
}

class FollowUpsScreen extends StatefulWidget {
  const FollowUpsScreen({super.key});
  @override State<FollowUpsScreen> createState() => _FollowUpsScreenState();
}
class _FollowUpsScreenState extends State<FollowUpsScreen> {
  int? expandedId;
  DateTime selectedDay = tehranBusinessDateTime();
  bool calendarOpen = false;
  void _toggleTask(int id) => setState(() => expandedId = expandedId == id ? null : id);
  Future<void> _newTask() async {
    final draft = await showDialog<_TaskDraft>(context:context,builder:(_)=>const _TaskDialog());
    if (draft != null && mounted) FollowUpRecords.instance.addTask(title:draft.title,type:draft.type,dueAt:draft.dueAt,description:draft.description,personId:draft.personId,propertyId:draft.propertyId,offerId:draft.offerId);
  }
  Future<void> _newIncoming() async {
    final draft = await showDialog<_IncomingDraft>(context:context,builder:(_)=>const _IncomingDialog());
    if (draft != null && mounted) FollowUpRecords.instance.addIncoming(type:draft.type,title:draft.title,detail:draft.detail,personId:draft.personId,propertyId:draft.propertyId,offerId:draft.offerId,requestedVisitAt:draft.requestedVisitAt);
  }
  Future<void> _reschedule(FollowUpTask t) async { final d=await pickFollowUpDateTime(context,initial:t.dueAt); if(d!=null&&mounted) FollowUpRecords.instance.reschedule(t.id,d); }
  Future<void> _cancel(FollowUpTask t) async {
    final ok=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('لغو این پیگیری؟'),content:const Text('این مورد به‌عنوان لغوشده ثبت می‌شود و با کار انجام‌شده یکی نیست.'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('بازگشت')),FilledButton.tonal(onPressed:()=>Navigator.pop(c,true),child:const Text('لغو پیگیری'))]));
    if(ok==true) FollowUpRecords.instance.updateStatus(t.id,'ردشده / لغوشده');
  }
  Future<void> _incomingAction(IncomingWorkItem item,{required bool visit}) async {
    final due=await pickFollowUpDateTime(context,initial:item.requestedVisitAt);
    if(due!=null&&mounted) FollowUpRecords.instance.convertIncoming(item.id,dueAt:due,visit:visit);
  }
  Future<void> _defer(IncomingWorkItem item) async {
    final due=await pickFollowUpDateTime(context,initial:item.remindAt);
    if(due!=null&&mounted) FollowUpRecords.instance.deferIncoming(item.id,due);
  }
  Future<void> _dismissIncoming(IncomingWorkItem item) async {
    final accepted=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(
      title:const Text('بستن این ورودی؟'),
      content:const Text('این ورودی ردشده ثبت می‌شود و از فهرست موارد باز خارج خواهد شد.'),
      actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('بازگشت')),
        FilledButton.tonal(onPressed:()=>Navigator.pop(c,true),child:const Text('رد / بستن'))],
    ));
    if(accepted==true&&mounted)FollowUpRecords.instance.dismissIncoming(item.id);
  }
  @override Widget build(BuildContext context)=>AnimatedBuilder(animation:FollowUpRecords.instance,builder:(context,_) {
    final now=tehranBusinessDateTime(), open=FollowUpRecords.instance.tasks.where((t)=>followUpOpenStatuses.contains(t.status)).toList();
    final groups=['عقب‌افتاده','امروز','آینده'];
    final done=FollowUpRecords.instance.tasks.where((t)=>t.status=='انجام‌شده').toList();
    final cancelled=FollowUpRecords.instance.tasks.where((t)=>t.status=='ردشده / لغوشده').toList();
    final dayTasks=FollowUpRecords.instance.forDay(selectedDay).where((t)=>!followUpClosedStatuses.contains(t.status)).toList();
    return ListView(key:const Key('follow-ups-screen'),padding:const EdgeInsets.fromLTRB(18,10,18,112),children:[
      Row(children:[const Expanded(child:SectionHeading(title:'پیگیری‌ها',subtitle:'ورودی‌ها، کارهای روزمره و تقویم')),IconButton(tooltip:'ثبت پیگیری جدید',onPressed:_newTask,icon:const Icon(Icons.add_task_rounded,color:HColors.teal))]),
      Row(children:[const Expanded(child:SectionHeading(title:'ورودی‌های جدید',subtitle:'مواردی که نیازمند بررسی و تصمیم مالک‌اند')),IconButton(tooltip:'ثبت ورودی دریافتی',onPressed:_newIncoming,icon:const Icon(Icons.add_circle_outline_rounded))]),
      if(FollowUpRecords.instance.incoming.isEmpty) const _Empty('در حال حاضر ورودی جدیدی ثبت نشده است.')
      else for(final item in FollowUpRecords.instance.incoming) _IncomingCard(item:item,onConvert:()=>_incomingAction(item,visit:false),onVisit:()=>_incomingAction(item,visit:true),onDefer:()=>_defer(item),onDismiss:()=>_dismissIncoming(item)),
      if(FollowUpRecords.instance.resolvedIncoming.isNotEmpty) ExpansionTile(
        title:Row(children:[const Expanded(child:Text('ورودی‌های بررسی‌شده',style:TextStyle(fontWeight:FontWeight.w700))),Text(_fa(FollowUpRecords.instance.resolvedIncoming.length.toString()),style:const TextStyle(color:HColors.muted))]),
        children:[for(final item in FollowUpRecords.instance.resolvedIncoming)ExpansionTile(
          key:PageStorageKey('resolved-incoming-${item.id}'),
          title:Text(item.title,style:const TextStyle(fontSize:12,fontWeight:FontWeight.w700)),
          subtitle:Text('${item.type} · ${item.status} · ${formatFollowUpDateTime(item.receivedAt)}',style:const TextStyle(fontSize:10,color:HColors.muted)),
          childrenPadding:const EdgeInsets.fromLTRB(16,0,16,12),
          children:[
            if(item.detail.isNotEmpty)Align(alignment:Alignment.centerRight,child:Text(item.detail)),
            if(item.activity.isNotEmpty)...[
              const _Subheading('سوابق بررسی'),
              for(final event in item.activity)ListTile(dense:true,contentPadding:EdgeInsets.zero,title:Text(event.title),subtitle:Text('${event.detail} · ${formatFollowUpDateTime(event.occurredAt)}')),
            ],
            if(item.convertedTaskId!=null)Align(alignment:Alignment.centerRight,child:TextButton.icon(
              onPressed:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>FollowUpFullDetailScreen(taskId:item.convertedTaskId!))),
              icon:const Icon(Icons.open_in_new_rounded,size:15),label:const Text('مشاهده پیگیری ایجادشده'))),
          ],
        )],
      ),
      Card(child:ListTile(leading:const Icon(Icons.calendar_month_rounded,color:HColors.teal),title:Text('${persianWeekday(selectedDay)}، ${JalaliDate.fromGregorian(selectedDay).formatted}'),subtitle:Text(calendarOpen?'تقویم را ببندید':'تقویم و برنامه روزانه'),trailing:Icon(calendarOpen?Icons.expand_less:Icons.expand_more),onTap:()=>setState(()=>calendarOpen=!calendarOpen))),
      if(calendarOpen)...[
        OutlinedButton.icon(onPressed:()async{final n=tehranBusinessDateTime();final d=await showDatePicker(context:context,initialDate:DateTime(selectedDay.year,selectedDay.month,selectedDay.day),firstDate:DateTime(n.year-1),lastDate:DateTime(n.year+5),helpText:'انتخاب روز');if(d!=null){setState(()=>selectedDay=d);if(d.weekday==DateTime.friday)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('توجه: روز انتخاب‌شده جمعه است.')));}},icon:const Icon(Icons.event),label:const Text('انتخاب تاریخ')),
        if(dayTasks.isEmpty) const _Empty('برای این روز پیگیری ثبت نشده است.') else for(final t in dayTasks) _TaskRow(task:t,expanded:expandedId==t.id,onToggle:()=>_toggleTask(t.id),onComplete:()=>FollowUpRecords.instance.updateStatus(t.id,'انجام‌شده'),onReschedule:()=>_reschedule(t),onCancel:()=>_cancel(t)),
      ],
      const SizedBox(height:10),
      for(final group in groups) _TaskGroup(title:group,tasks:open.where((t)=>_bucket(t,now)==group).toList(),initiallyExpanded:true,expandedId:expandedId,onToggleTask:_toggleTask,onComplete:(t)=>FollowUpRecords.instance.updateStatus(t.id,'انجام‌شده'),onReschedule:_reschedule,onCancel:_cancel),
      _TaskGroup(title:'کارهای انجام‌شده',tasks:done,initiallyExpanded:false,expandedId:expandedId,onToggleTask:_toggleTask,onComplete:(_){},onReschedule:(_ )async{},onCancel:(_ )async{}),
      _TaskGroup(title:'ردشده / لغوشده',tasks:cancelled,initiallyExpanded:false,expandedId:expandedId,onToggleTask:_toggleTask,onComplete:(_){},onReschedule:(_ )async{},onCancel:(_ )async{}),
    ]);
  });
}

class _TaskGroup extends StatelessWidget {
  const _TaskGroup({required this.title,required this.tasks,required this.initiallyExpanded,required this.expandedId,required this.onToggleTask,required this.onComplete,required this.onReschedule,required this.onCancel});
  final String title; final List<FollowUpTask> tasks; final bool initiallyExpanded; final int? expandedId;
  final ValueChanged<int> onToggleTask; final ValueChanged<FollowUpTask> onComplete;
  final Future<void> Function(FollowUpTask) onReschedule,onCancel;
  @override Widget build(BuildContext context)=>Card(margin:const EdgeInsets.only(bottom:8),child:ExpansionTile(initiallyExpanded:initiallyExpanded,title:Row(children:[Expanded(child:Text(title,style:TextStyle(fontWeight:FontWeight.w800,color:title=='عقب‌افتاده'&&tasks.isNotEmpty?Theme.of(context).colorScheme.error:null))),Text(_fa(tasks.length.toString()),style:const TextStyle(color:HColors.muted))]),children:tasks.isEmpty?[const Padding(padding:EdgeInsets.all(14),child:Text('موردی در این بخش وجود ندارد.',style:TextStyle(color:HColors.muted,fontSize:12)))]:[for(final t in tasks)_TaskRow(task:t,expanded:expandedId==t.id,onToggle:()=>onToggleTask(t.id),onComplete:()=>onComplete(t),onReschedule:()=>onReschedule(t),onCancel:()=>onCancel(t))]));
}
class _TaskRow extends StatelessWidget {
  const _TaskRow({required this.task,required this.expanded,required this.onToggle,required this.onComplete,required this.onReschedule,required this.onCancel});
  final FollowUpTask task; final bool expanded; final VoidCallback onToggle,onComplete; final Future<void> Function() onReschedule,onCancel;
  @override Widget build(BuildContext context){
    final person=task.personId==null?null:_person(task.personId!), property=task.propertyId==null?null:_property(task.propertyId!);
    return Padding(padding:const EdgeInsetsDirectional.fromSTEB(12,0,12,8),child:Column(children:[
      InkWell(key:Key('task-row-${task.id}'),onTap:onToggle,borderRadius:BorderRadius.circular(14),child:Padding(padding:const EdgeInsets.symmetric(horizontal:6,vertical:10),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        Row(children:[Text(task.status,style:TextStyle(fontSize:10,color:task.status=='به تعویق افتاده'?HColors.gold:HColors.teal,fontWeight:FontWeight.w800)),if(task.visitConfirmed)Padding(padding:const EdgeInsetsDirectional.only(start:8),child:const Text('بازدید هماهنگ‌شده',style:TextStyle(fontSize:9,color:HColors.teal))),const Spacer(),Text(formatFollowUpDateTime(task.dueAt),style:const TextStyle(fontSize:10,color:HColors.muted))]),
        const SizedBox(height:6),Text(task.title,style:const TextStyle(fontSize:14,fontWeight:FontWeight.w800)),
        if(person!=null||property!=null) Padding(padding:const EdgeInsets.only(top:5),child:Wrap(spacing:12,children:[if(person!=null)_Relation(icon:Icons.person_outline,label:person.name),if(property!=null)_Relation(icon:Icons.apartment_outlined,label:property.title)])),
      ]))),
      AnimatedSize(alignment:Alignment.topCenter,curve:Curves.easeInOut,duration:const Duration(milliseconds:180),child:expanded?_TaskExpanded(task:task,readOnly:followUpClosedStatuses.contains(task.status),onComplete:onComplete,onReschedule:onReschedule,onCancel:onCancel):const SizedBox(width:double.infinity,height:0)),
      const Divider(height:1),
    ]));
  }
}
class _TaskExpanded extends StatelessWidget {
  const _TaskExpanded({required this.task,required this.readOnly,required this.onComplete,required this.onReschedule,required this.onCancel});
  final FollowUpTask task; final bool readOnly; final VoidCallback onComplete; final Future<void> Function() onReschedule,onCancel;
  Future<void> _addNote(BuildContext context) async {
    var body = '';
    final saved = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
      title: const Text('یادداشت پیگیری جدید'),
      content: TextField(autofocus: true, minLines: 3, maxLines: 6,
        onChanged: (value) => body = value,
        decoration: const InputDecoration(labelText: 'متن یادداشت *', alignLabelWithHint: true)),
      actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('انصراف')),
        FilledButton(onPressed: () => Navigator.pop(c, body.trim().isNotEmpty), child: const Text('ثبت یادداشت'))],
    ));
    if (saved == true) FollowUpRecords.instance.addNote(task.id, body);
  }
  @override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.fromLTRB(8,8,8,12),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    if(task.description.isNotEmpty) Text(task.description,style:const TextStyle(height:1.7)),
    _Links(personId:task.personId,propertyId:task.propertyId,offerId:task.offerId),
    if(task.dueChanges.isNotEmpty)...[const _Subheading('تاریخچه تغییر موعد'),for(final d in task.dueChanges.reversed)Text('${formatFollowUpDateTime(d.previousDueAt)} ← ${formatFollowUpDateTime(d.newDueAt)} · ${formatFollowUpDateTime(d.changedAt)}',style:const TextStyle(fontSize:10,color:HColors.muted))],
    if(task.notes.isNotEmpty)...[const _Subheading('یادداشت‌ها'),for(final n in task.notes)ListTile(dense:true,title:Text(n.body),subtitle:n.createdAt==null&&n.author==null?null:Text('${n.createdAt==null?'':'${formatFollowUpDateTime(n.createdAt!)}'}${n.author==null?'':' · ${n.author}'}'))],
    const _Subheading('سوابق فعالیت'),
    for(final a in task.activity.take(3))Text('${a.title} · ${a.detail} · ${formatFollowUpDateTime(a.occurredAt)}',style:const TextStyle(fontSize:10,color:HColors.muted)),
    if(task.activity.isNotEmpty)Align(alignment:Alignment.centerRight,child:TextButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>FollowUpFullDetailScreen(taskId:task.id))),icon:const Icon(Icons.open_in_new_rounded,size:15),label:const Text('مشاهده همه سوابق'))),
    const SizedBox(height:8),
    if(readOnly)const Padding(padding:EdgeInsets.only(top:8),child:Text('این پیگیری بسته شده و فقط برای مشاهده نگهداری می‌شود.',style:TextStyle(color:HColors.muted,fontSize:11))),
    if(!readOnly)Wrap(spacing:6,runSpacing:4,children:[
      FilledButton.icon(onPressed:onComplete,icon:const Icon(Icons.check_rounded),label:const Text('انجام‌شده')),
      OutlinedButton.icon(onPressed:onReschedule,icon:const Icon(Icons.schedule),label:const Text('تغییر موعد')),
      TextButton.icon(onPressed:onCancel,icon:const Icon(Icons.close),label:const Text('لغو / رد')),
      OutlinedButton(onPressed:()async{final due=await pickFollowUpDateTime(context,initial:task.dueAt);if(due!=null)FollowUpRecords.instance.deferTask(task.id,due);},child:const Text('تعویق با یادآوری')),
      TextButton.icon(onPressed:()=>_addNote(context),icon:const Icon(Icons.note_add_outlined),label:const Text('یادداشت')),
      TextButton(onPressed:()=>FollowUpRecords.instance.updateStatus(task.id,task.status=='منتظر پاسخ'?'در حال پیگیری':'منتظر پاسخ'),child:Text(task.status=='منتظر پاسخ'?'ادامه پیگیری':'منتظر پاسخ')),
    ]),
  ]));
}
class _IncomingCard extends StatelessWidget {
  const _IncomingCard({required this.item,required this.onConvert,required this.onVisit,required this.onDefer,required this.onDismiss});
  final IncomingWorkItem item; final VoidCallback onConvert,onVisit,onDefer,onDismiss;
  @override Widget build(BuildContext context){
    final person=item.personId==null?null:_person(item.personId!), property=item.propertyId==null?null:_property(item.propertyId!), offer=item.offerId==null?null:_offer(item.offerId!);
    return Card(margin:const EdgeInsets.only(bottom:8),child:ExpansionTile(key:PageStorageKey('incoming-${item.id}'),title:Row(children:[Expanded(child:Text(item.type,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:13))),Text(item.status,style:const TextStyle(fontSize:10,color:HColors.teal))]),subtitle:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[if(person!=null)Text('${person.name} · ${person.roles.join('، ')}',style:const TextStyle(fontSize:10,color:HColors.muted)),Text(item.title,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:11)),Text('دریافت: ${formatFollowUpDateTime(item.receivedAt)}',style:const TextStyle(fontSize:10,color:HColors.muted))]),childrenPadding:const EdgeInsets.fromLTRB(16,0,16,16),children:[
      const _Subheading('اصل درخواست مشتری'),
      Align(alignment:Alignment.centerRight,child:Text(item.title,style:const TextStyle(fontWeight:FontWeight.w800))),
      if(item.detail.isNotEmpty)Padding(padding:const EdgeInsets.only(top:6),child:Text(item.detail)),
      const _Subheading('اطلاعات و شواهد'),
      Text('منبع: ${item.source}',style:const TextStyle(fontSize:10,color:HColors.muted)),
      if(person==null)const Text('شخص مرتبط: مشخص نشده است.',style:TextStyle(fontSize:11,color:HColors.muted)),
      if(property==null)const Text('ملک مرتبط: مشخص نشده است.',style:TextStyle(fontSize:11,color:HColors.muted)),
      if(item.offerId==null)const Text('پیشنهاد مرتبط: مشخص نشده است.',style:TextStyle(fontSize:11,color:HColors.muted)),
      if(person!=null)_Link(label:'شخص',value:person.name,onTap:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>PersonProfileScreen(id:person.id)))),
      if(property!=null)_Link(label:'ملک',value:property.title,onTap:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>PropertyDetailScreen(id:property.id)))),
      if(offer!=null)_Link(label:'پیشنهاد',value:'${offer.deal} · ${offer.price}',onTap:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>PropertyDetailScreen(id:offer.propertyId)))),
      if(item.type=='درخواست بازدید')Text(item.requestedVisitAt==null?'زمان پیشنهادی مشتری مشخص نشده است.':'زمان پیشنهادی مشتری: ${formatFollowUpDateTime(item.requestedVisitAt!)}'),
      if(item.remindAt!=null)Text('یادآوری بررسی: ${formatFollowUpDateTime(item.remindAt!)}'),
      if(item.activity.isNotEmpty)...[
        const _Subheading('سوابق بررسی'),
        for(final event in item.activity)ListTile(dense:true,contentPadding:EdgeInsets.zero,leading:const Icon(Icons.circle,size:7,color:HColors.muted),title:Text(event.title,style:const TextStyle(fontSize:11,fontWeight:FontWeight.w700)),subtitle:Text('${event.detail} · ${formatFollowUpDateTime(event.occurredAt)}',style:const TextStyle(fontSize:10,color:HColors.muted))),
      ],
      const _Subheading('اقدامات مالک'),
      const SizedBox(height:4),
      Wrap(spacing:6,runSpacing:4,children:[
        if(item.type=='درخواست بازدید')FilledButton(onPressed:onVisit,child:const Text('ثبت بازدید هماهنگ‌شده')),
        if(item.type=='پیشنهاد تطبیق')FilledButton(onPressed:onConvert,child:const Text('ایجاد پیگیری ارسال فایل')),
        if(item.type=='سایر ورودی‌ها')FilledButton(onPressed:onConvert,child:const Text('تبدیل به پیگیری')),
        OutlinedButton(onPressed:onDefer,child:const Text('به تعویق انداختن')),
        TextButton(onPressed:onDismiss,child:const Text('رد / بستن')),
      ]),
    ]));
  }
}
class FollowUpFullDetailScreen extends StatelessWidget {
  const FollowUpFullDetailScreen({super.key,required this.taskId});
  final int taskId;
  @override Widget build(BuildContext context)=>AnimatedBuilder(animation:FollowUpRecords.instance,builder:(context,_) {
    final task=FollowUpRecords.instance.taskById(taskId);
    if(task==null)return const Scaffold(body:Center(child:Text('پیگیری پیدا نشد.')));
    return Scaffold(appBar:AppBar(title:const Text('جزئیات کامل پیگیری')),body:ListView(padding:const EdgeInsets.all(18),children:[
      Card(child:Padding(padding:const EdgeInsets.all(18),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(task.status,style:const TextStyle(color:HColors.teal,fontWeight:FontWeight.w700)),if(task.visitConfirmed)const Padding(padding:EdgeInsets.only(top:4),child:Text('بازدید هماهنگ‌شده',style:TextStyle(fontSize:11,color:HColors.teal))),const SizedBox(height:8),
        Text(task.title,style:const TextStyle(fontSize:20,fontWeight:FontWeight.w900)),
        if(task.description.isNotEmpty)Padding(padding:const EdgeInsets.only(top:8),child:Text(task.description)),
        const SizedBox(height:10),Text('موعد فعلی: ${formatFollowUpDateTime(task.dueAt)}'),
      ]))),
      _Links(personId:task.personId,propertyId:task.propertyId,offerId:task.offerId),
      if(task.dueChanges.isNotEmpty)...[const _Subheading('تاریخچه تغییر موعد'),for(final d in task.dueChanges.reversed)ListTile(dense:true,title:Text('${formatFollowUpDateTime(d.previousDueAt)} ← ${formatFollowUpDateTime(d.newDueAt)}'),subtitle:Text('زمان ثبت تغییر: ${formatFollowUpDateTime(d.changedAt)}'))],
      if(task.notes.isNotEmpty)...[const _Subheading('یادداشت‌ها'),for(final n in task.notes)Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(n.body),if(n.createdAt!=null||n.author!=null)Padding(padding:const EdgeInsets.only(top:6),child:Text('${n.createdAt==null?'':'${formatFollowUpDateTime(n.createdAt!)}'}${n.author==null?'':' · ${n.author}'}',style:const TextStyle(fontSize:10,color:HColors.muted)))])))],
      if(task.activity.isNotEmpty)...[const _Subheading('سوابق فعالیت'),for(final a in task.activity)ListTile(dense:true,leading:const Icon(Icons.circle,size:8,color:HColors.teal),title:Text(a.title),subtitle:Text('${a.detail} · ${formatFollowUpDateTime(a.occurredAt)}'))],
    ]));
  });
}
class _Links extends StatelessWidget {
  const _Links({this.personId,this.propertyId,this.offerId}); final int? personId,propertyId,offerId;
  @override Widget build(BuildContext context){
    final p=personId==null?null:_person(personId!), f=propertyId==null?null:_property(propertyId!), o=offerId==null?null:_offer(offerId!);
    return Column(children:[
      if(p!=null)_Link(label:'شخص مرتبط',value:p.name,onTap:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>PersonProfileScreen(id:p.id)))),
      if(f!=null)_Link(label:'ملک مرتبط',value:f.title,onTap:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>PropertyDetailScreen(id:f.id)))),
      if(o!=null)_Link(label:'پیشنهاد مرتبط',value:'${o.deal} · ${o.price}',onTap:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>PropertyDetailScreen(id:o.propertyId)))),
    ]);
  }
}
class _Link extends StatelessWidget {
  const _Link({required this.label,required this.value,required this.onTap}); final String label,value; final VoidCallback onTap;
  @override Widget build(BuildContext context)=>ListTile(dense:true,contentPadding:EdgeInsets.zero,title:Text(label,style:const TextStyle(fontSize:10,color:HColors.muted)),subtitle:Text(value,style:const TextStyle(fontWeight:FontWeight.w700)),trailing:const Icon(Icons.open_in_new,size:15),onTap:onTap);
}
class _Relation extends StatelessWidget {
  const _Relation({required this.icon,required this.label}); final IconData icon; final String label;
  @override Widget build(BuildContext context)=>Row(mainAxisSize:MainAxisSize.min,children:[Icon(icon,size:13,color:HColors.muted),const SizedBox(width:4),Text(label,style:const TextStyle(fontSize:10,color:HColors.muted))]);
}
class _Subheading extends StatelessWidget {
  const _Subheading(this.title); final String title;
  @override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.only(top:12,bottom:6),child:Text(title,style:const TextStyle(fontWeight:FontWeight.w800)));
}
class _Empty extends StatelessWidget {
  const _Empty(this.message); final String message;
  @override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.symmetric(vertical:18,horizontal:14),child:Text(message,textAlign:TextAlign.center,style:const TextStyle(color:HColors.muted,fontSize:12)));
}
Future<void> showFollowUpTaskComposer(BuildContext context, {String initialType = 'یادآوری'}) async {
  final draft = await showModalBottomSheet<_TaskDraft>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => SizedBox(
      height: MediaQuery.of(sheetContext).size.height * .72,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        child: _TaskComposerSheet(initialType: initialType),
      ),
    ),
  );
  if (draft != null && context.mounted) {
    try {
      FollowUpRecords.instance.addTask(title: draft.title, type: draft.type, dueAt: draft.dueAt,
        description: draft.description, personId: draft.personId, propertyId: draft.propertyId, offerId: draft.offerId);
      FollowUpRecords.instance.clearQuickTaskDraft();
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('ثبت پیگیری انجام نشد: $error')));
    }
  }
}

class _TaskComposerSheet extends StatefulWidget {
  const _TaskComposerSheet({required this.initialType});
  final String initialType;
  @override State<_TaskComposerSheet> createState() => _TaskComposerSheetState();
}
class _TaskComposerSheetState extends State<_TaskComposerSheet> {
  final title = TextEditingController();
  final description = TextEditingController();
  late String type = FollowUpRecords.instance.quickTaskDraft['type'] ?? widget.initialType;
  DateTime? dueAt;
  int? personId, propertyId, offerId;

  @override
  void initState() {
    super.initState();
    final draft = FollowUpRecords.instance.quickTaskDraft;
    title.text = draft['title'] ?? '';
    description.text = draft['description'] ?? '';
    dueAt = DateTime.tryParse(draft['dueAt'] ?? '');
    personId = int.tryParse(draft['personId'] ?? '');
    propertyId = int.tryParse(draft['propertyId'] ?? '');
    offerId = int.tryParse(draft['offerId'] ?? '');
  }

  void _closeAndKeepDraft() {
    FollowUpRecords.instance.saveQuickTaskDraft({
      'title': title.text, 'description': description.text, 'type': type,
      'dueAt': dueAt?.toIso8601String() ?? '', 'personId': personId?.toString() ?? '',
      'propertyId': propertyId?.toString() ?? '', 'offerId': offerId?.toString() ?? '',
    });
    Navigator.pop(context);
  }

  @override
  void dispose() {
    title.dispose();
    description.dispose();
    super.dispose();
  }

  void _save() {
    if (title.text.trim().isEmpty || dueAt == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('عنوان و موعد دقیق الزامی است.')),
      );
      return;
    }
    Navigator.pop(context, _TaskDraft(
      title.text.trim(), type, dueAt!, description.text.trim(), personId, propertyId, offerId,
    ));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: IconButton(tooltip: 'بازگشت و نگه‌داری پیش‌نویس', onPressed: _closeAndKeepDraft,
        icon: const Icon(Icons.arrow_back_rounded)),
      title: Text(type == 'بازدید' ? 'ثبت بازدید' : 'ثبت پیگیری'),
    ),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
      children: [
        TextField(
          key: const Key('quick-followup-title'),
          controller: title,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'عنوان کار *'),
        ),
        DropdownButtonFormField<String>(
          key: const Key('quick-followup-type'),
          initialValue: type,
          decoration: const InputDecoration(labelText: 'نوع کار'),
          items: followUpTypes.map((value) =>
            DropdownMenuItem(value: value, child: Text(value))).toList(),
          onChanged: (value) => setState(() => type = value ?? type),
        ),
        TextField(
          key: const Key('quick-followup-description'),
          controller: description,
          minLines: 2,
          maxLines: 4,
          decoration: const InputDecoration(labelText: 'توضیحات (اختیاری)'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          key: const Key('quick-followup-due'),
          onPressed: () async {
            final picked = await pickFollowUpDateTime(context, initial: dueAt);
            if (picked != null && mounted) setState(() => dueAt = picked);
          },
          icon: const Icon(Icons.schedule_rounded),
          label: Text(dueAt == null ? 'انتخاب تاریخ و ساعت *' : formatFollowUpDateTime(dueAt!)),
        ),
        DropdownButtonFormField<int?>(
          key: const Key('quick-followup-person'),
          value: personId,
          decoration: const InputDecoration(labelText: 'شخص مرتبط (اختیاری)'),
          items: [
            const DropdownMenuItem<int?>(value: null, child: Text('بدون ارتباط')),
            ...DemoRecords.instance.people.map((person) =>
              DropdownMenuItem<int?>(value: person.id, child: Text(person.name))),
          ],
          onChanged: (value) => setState(() => personId = value),
        ),
        DropdownButtonFormField<int?>(
          key: const Key('quick-followup-property'),
          value: propertyId,
          decoration: const InputDecoration(labelText: 'ملک مرتبط (اختیاری)'),
          items: [
            const DropdownMenuItem<int?>(value: null, child: Text('بدون ارتباط')),
            ...DemoRecords.instance.properties.map((property) =>
              DropdownMenuItem<int?>(value: property.id, child: Text(property.title))),
          ],
          onChanged: (value) => setState(() { propertyId = value; offerId = null; }),
        ),
        if (propertyId != null)
          DropdownButtonFormField<int?>(
            key: const Key('quick-followup-offer'),
            value: offerId,
            decoration: const InputDecoration(labelText: 'پیشنهاد مرتبط (اختیاری)'),
            items: [
              const DropdownMenuItem<int?>(value: null, child: Text('بدون پیشنهاد')),
              ...DemoRecords.instance.offers.where((offer) => offer.propertyId == propertyId).map((offer) =>
                DropdownMenuItem<int?>(value: offer.id, child: Text('${offer.deal} · ${offer.price}'))),
            ],
            onChanged: (value) => setState(() => offerId = value),
          ),
        const SizedBox(height: 18),
        FilledButton.icon(
          key: const Key('quick-followup-save'),
          onPressed: _save,
          icon: const Icon(Icons.check_rounded),
          label: const Text('ثبت'),
        ),
      ],
    ),
  );
}

class _TaskDraft { const _TaskDraft(this.title,this.type,this.dueAt,this.description,this.personId,this.propertyId,this.offerId); final String title,type,description; final DateTime dueAt; final int? personId,propertyId,offerId; }
class _TaskDialog extends StatefulWidget { const _TaskDialog({this.initialType = 'یادآوری'}); final String initialType; @override State<_TaskDialog> createState()=>_TaskDialogState(); }
class _TaskDialogState extends State<_TaskDialog> {
  final title=TextEditingController(),description=TextEditingController(); late String type=widget.initialType; DateTime? dueAt; int? personId,propertyId,offerId;
  @override void dispose(){title.dispose();description.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>AlertDialog(title:const Text('ثبت پیگیری جدید'),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
    TextField(controller:title,autofocus:true,decoration:const InputDecoration(labelText:'عنوان کار *')),
    DropdownButtonFormField<String>(value:type,decoration:const InputDecoration(labelText:'نوع کار'),items:followUpTypes.map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>setState(()=>type=v??type)),
    TextField(controller:description,minLines:2,maxLines:4,decoration:const InputDecoration(labelText:'توضیحات (اختیاری)')),
    OutlinedButton.icon(onPressed:()async{final d=await pickFollowUpDateTime(context,initial:dueAt);if(d!=null)setState(()=>dueAt=d);},icon:const Icon(Icons.schedule),label:Text(dueAt==null?'انتخاب تاریخ و ساعت *':formatFollowUpDateTime(dueAt!))),
    DropdownButtonFormField<int?>(value:personId,decoration:const InputDecoration(labelText:'شخص مرتبط (اختیاری)'),items:[const DropdownMenuItem<int?>(value:null,child:Text('بدون ارتباط')),...DemoRecords.instance.people.map((p)=>DropdownMenuItem<int?>(value:p.id,child:Text(p.name)))],onChanged:(v)=>setState(()=>personId=v)),
    DropdownButtonFormField<int?>(value:propertyId,decoration:const InputDecoration(labelText:'ملک مرتبط (اختیاری)'),items:[const DropdownMenuItem<int?>(value:null,child:Text('بدون ارتباط')),...DemoRecords.instance.properties.map((p)=>DropdownMenuItem<int?>(value:p.id,child:Text(p.title)))],onChanged:(v)=>setState(() { propertyId=v; offerId=null; })),
    if(propertyId!=null)DropdownButtonFormField<int?>(value:offerId,decoration:const InputDecoration(labelText:'پیشنهاد مرتبط (اختیاری)'),items:[const DropdownMenuItem<int?>(value:null,child:Text('بدون پیشنهاد')),...DemoRecords.instance.offers.where((o)=>o.propertyId==propertyId).map((o)=>DropdownMenuItem<int?>(value:o.id,child:Text('${o.deal} · ${o.price}')))],onChanged:(v)=>setState(()=>offerId=v)),
  ])),actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('انصراف')),FilledButton(onPressed:(){
    if(title.text.trim().isEmpty||dueAt==null){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('عنوان و موعد دقیق الزامی است.')));return;}
    Navigator.pop(context,_TaskDraft(title.text,type,dueAt!,description.text,personId,propertyId,offerId));
  },child:const Text('ثبت پیگیری'))]);
}
class _IncomingDraft { const _IncomingDraft(this.type,this.title,this.detail,this.personId,this.propertyId,this.offerId,this.requestedVisitAt); final String type,title,detail; final int? personId,propertyId,offerId; final DateTime? requestedVisitAt; }
class _IncomingDialog extends StatefulWidget { const _IncomingDialog(); @override State<_IncomingDialog> createState()=>_IncomingDialogState(); }
class _IncomingDialogState extends State<_IncomingDialog> {
  final title=TextEditingController(),detail=TextEditingController(); String type='سایر ورودی‌ها'; int? personId,propertyId,offerId; DateTime? requestedVisitAt;
  @override void dispose(){title.dispose();detail.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>AlertDialog(title:const Text('ثبت ورودی دریافتی'),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
    DropdownButtonFormField<String>(value:type,decoration:const InputDecoration(labelText:'نوع ورودی'),items:['درخواست بازدید','پیشنهاد تطبیق','سایر ورودی‌ها'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>setState(() { type=v??type; if(type!='درخواست بازدید')requestedVisitAt=null; })),
    TextField(controller:title,decoration:const InputDecoration(labelText:'خلاصه ورودی *')),
    TextField(controller:detail,minLines:2,maxLines:4,decoration:const InputDecoration(labelText:'متن/شواهد دریافت‌شده')),
    if(type=='درخواست بازدید')OutlinedButton.icon(onPressed:()async{final d=await pickFollowUpDateTime(context,initial:requestedVisitAt);if(d!=null)setState(()=>requestedVisitAt=d);},icon:const Icon(Icons.event_available_outlined),label:Text(requestedVisitAt==null?'زمان پیشنهادی مشتری (اختیاری)':formatFollowUpDateTime(requestedVisitAt!))),
    DropdownButtonFormField<int?>(value:personId,decoration:const InputDecoration(labelText:'شخص مشخص (اختیاری)'),items:[const DropdownMenuItem<int?>(value:null,child:Text('نامشخص')),...DemoRecords.instance.people.map((p)=>DropdownMenuItem<int?>(value:p.id,child:Text(p.name)))],onChanged:(v)=>setState(()=>personId=v)),
    DropdownButtonFormField<int?>(value:propertyId,decoration:const InputDecoration(labelText:'ملک مشخص (اختیاری)'),items:[const DropdownMenuItem<int?>(value:null,child:Text('نامشخص')),...DemoRecords.instance.properties.map((p)=>DropdownMenuItem<int?>(value:p.id,child:Text(p.title)))],onChanged:(v)=>setState(() { propertyId=v; offerId=null; })),
    if(propertyId!=null)DropdownButtonFormField<int?>(value:offerId,decoration:const InputDecoration(labelText:'پیشنهاد مرتبط (اختیاری)'),items:[const DropdownMenuItem<int?>(value:null,child:Text('بدون پیشنهاد')),...DemoRecords.instance.offers.where((o)=>o.propertyId==propertyId).map((o)=>DropdownMenuItem<int?>(value:o.id,child:Text('${o.deal} · ${o.price}')))],onChanged:(v)=>setState(()=>offerId=v)),
  ])),actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('انصراف')),FilledButton(onPressed:(){if(title.text.trim().isNotEmpty)Navigator.pop(context,_IncomingDraft(type,title.text,detail.text,personId,propertyId,offerId,requestedVisitAt));},child:const Text('ثبت ورودی'))]);
}
PersonRecord? _person(int id){for(final p in DemoRecords.instance.people){if(p.id==id)return p;}return null;}
PropertyRecord? _property(int id){for(final p in DemoRecords.instance.properties){if(p.id==id)return p;}return null;}
OfferRecord? _offer(int id){for(final o in DemoRecords.instance.offers){if(o.id==id)return o;}return null;}
