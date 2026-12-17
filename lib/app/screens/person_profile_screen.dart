import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/hosseini_theme.dart';
import '../../core/utils/jalali_date.dart';
import '../../core/utils/contact_actions.dart';
import 'record_flows.dart' show DemoRecords, PersonRecord, PersonFormScreen, PropertyRecord, PropertyDetailScreen, GuardPropertyAssignment;
import 'customer_flows.dart' show CustomerRecords, CustomerDetailScreen;
import 'follow_up_flows.dart' show FollowUpRecords, FollowUpFullDetailScreen, formatFollowUpDateTime;

const _filters = ['مشتری‌ها','مالکین','نگهبان‌ها','سایر اشخاص'];

class PeopleDirectoryScreen extends StatefulWidget {
  const PeopleDirectoryScreen({super.key});
  @override State<PeopleDirectoryScreen> createState()=>_PeopleDirectoryScreenState();
}
class _PeopleDirectoryScreenState extends State<PeopleDirectoryScreen> {
  String filter='مشتری‌ها', query='';
  bool _inFilter(PersonRecord p)=>switch(filter){
    'مشتری‌ها'=>p.roles.contains('مشتری'),
    'مالکین'=>p.roles.contains('مالک'),
    'نگهبان‌ها'=>p.roles.contains('نگهبان/سرایدار'),
    _=>p.roles.contains('سایر اشخاص'),
  };
  DateTime _last(PersonRecord p){
    final all=<DateTime>[
      ...DemoRecords.instance.personActivityFor(p.id).map((e)=>e.occurredAt),
      ...DemoRecords.instance.communicationsFor(p.id).map((e)=>e.occurredAt),
      if(DemoRecords.instance.lastPersonUpdateAt(p.id)!=null)DemoRecords.instance.lastPersonUpdateAt(p.id)!,
      if(FollowUpRecords.instance.latestActivityForPerson(p.id)!=null)FollowUpRecords.instance.latestActivityForPerson(p.id)!,
    ]..sort((a,b)=>b.compareTo(a));
    return all.isEmpty?DateTime.fromMillisecondsSinceEpoch(0):all.first;
  }
  @override Widget build(BuildContext context)=>AnimatedBuilder(animation:DemoRecords.instance,builder:(context,_)=>
    AnimatedBuilder(animation:FollowUpRecords.instance,builder:(context,_){
    final rows=DemoRecords.instance.people.where((p)=>_inFilter(p)&&'${p.name} ${p.phone} ${p.areas} ${p.relationshipLabel}'.toLowerCase().contains(query.toLowerCase())).toList()..sort((a,b)=>_last(b).compareTo(_last(a)));
    return ListView(padding:const EdgeInsets.fromLTRB(18,10,18,112),children:[
      Row(children:[const Expanded(child:Text('اشخاص',style:TextStyle(fontSize:20,fontWeight:FontWeight.w900))),IconButton(tooltip:'ثبت شخص جدید',onPressed:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>const PersonFormScreen())),icon:const Icon(Icons.person_add_alt_1,color:HColors.teal))]),
      const Text('یک پرونده مشترک با نقش‌های مستقل و قابل ترکیب',style:TextStyle(color:HColors.muted,fontSize:11)),
      const SizedBox(height:12),
      TextField(onChanged:(v)=>setState(()=>query=v),decoration:const InputDecoration(hintText:'جست‌وجوی نام، شماره یا محدوده',prefixIcon:Icon(Icons.search_rounded))),
      const SizedBox(height:10),
      SingleChildScrollView(scrollDirection:Axis.horizontal,child:Row(children:[for(final f in _filters)Padding(padding:const EdgeInsetsDirectional.only(end:6),child:ChoiceChip(label:Text(f),selected:filter==f,onSelected:(_)=>setState(()=>filter=f)))])),
      const SizedBox(height:10),
      for(final p in rows)Card(margin:const EdgeInsets.only(bottom:7),child:ListTile(
        leading:CircleAvatar(
          backgroundColor:HColors.teal.withValues(alpha:.12),
          child:p.photoPath==null
            ? const Icon(Icons.person_outline,color:HColors.teal)
            : ClipOval(child:Image.file(File(p.photoPath!),width:40,height:40,fit:BoxFit.cover,
                errorBuilder:(_,__,___)=>const Icon(Icons.person_outline,color:HColors.teal))),
        ),
        title:Text(p.name,style:const TextStyle(fontWeight:FontWeight.w800)),
        subtitle:Text('${p.roles.join(' · ')}${p.phone.isEmpty?'':'\n${p.phone}'}',style:const TextStyle(fontSize:11,height:1.6)),
        trailing:const Icon(Icons.chevron_left_rounded),
        onTap:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>PersonProfileScreen(id:p.id))),
      )),
      if(rows.isEmpty)Padding(padding:const EdgeInsets.all(28),child:Text(query.isEmpty?'در این گروه هنوز شخصی ثبت نشده است.':'شخصی با این مشخصات پیدا نشد.',textAlign:TextAlign.center,style:const TextStyle(color:HColors.muted))),
      const Text('شماره مشترک به‌تنهایی دلیل ادغام هویت نیست.',textAlign:TextAlign.center,style:TextStyle(color:HColors.muted,fontSize:10)),
    ]);
  }));
}

class PersonProfileScreen extends StatelessWidget {
  const PersonProfileScreen({super.key,required this.id});
  final int id;

  Future<void> _addInternalNote(BuildContext context) async {
    var body = '';
    final saved = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
      title: const Text('یادداشت داخلی جدید'),
      content: TextField(autofocus: true, minLines: 3, maxLines: 6, onChanged: (value) => body = value,
        decoration: const InputDecoration(labelText: 'متن یادداشت *', alignLabelWithHint: true)),
      actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('انصراف')),
        FilledButton(onPressed: () => Navigator.pop(c, body.trim().isNotEmpty), child: const Text('ثبت یادداشت'))],
    ));
    if (saved == true) DemoRecords.instance.addPersonNote(id, body);
  }

  Future<void> _recordCommunication(BuildContext context) async {
    String channel='تماس', direction='خروجی', summary='';
    final saved=await showDialog<bool>(context:context,builder:(c)=>StatefulBuilder(builder:(c,setDialog)=>AlertDialog(
      title:const Text('ثبت تعامل انجام‌شده'),
      content:Column(mainAxisSize:MainAxisSize.min,children:[
        DropdownButtonFormField<String>(value:channel,decoration:const InputDecoration(labelText:'روش ارتباط'),items:['تماس','پیامک','ملاقات','سایر'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>setDialog(()=>channel=v??channel)),
        DropdownButtonFormField<String>(value:direction,decoration:const InputDecoration(labelText:'جهت ارتباط'),items:['ورودی','خروجی'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>setDialog(()=>direction=v??direction)),
        TextField(minLines:2,maxLines:4,onChanged:(value)=>summary=value,decoration:const InputDecoration(labelText:'خلاصه واقعی تعامل *')),
      ]),
      actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('انصراف')),FilledButton(onPressed:()=>Navigator.pop(c,summary.trim().isNotEmpty),child:const Text('ثبت تعامل'))],
    )));
    if(saved==true)DemoRecords.instance.recordPersonCommunication(id,channel:channel,direction:direction,summary:summary);
  }

  Future<void> _assignGuard(BuildContext context) async {
    final properties=DemoRecords.instance.properties;
    if(properties.isEmpty)return;
    int selectedProperty=properties.first.id;
    String selectedRole='نگهبان';
    final selection=await showDialog<(int,String)>(context:context,builder:(c)=>StatefulBuilder(builder:(c,setDialog)=>AlertDialog(
      title:const Text('اتصال نگهبان به ملک'),
      content:Column(mainAxisSize:MainAxisSize.min,children:[
        DropdownButtonFormField<int>(value:selectedProperty,decoration:const InputDecoration(labelText:'ملک'),items:properties.map((p)=>DropdownMenuItem(value:p.id,child:Text('${p.title} · ${p.neighborhood}'))).toList(),onChanged:(v){if(v!=null)setDialog(()=>selectedProperty=v);}),
        DropdownButtonFormField<String>(value:selectedRole,decoration:const InputDecoration(labelText:'نقش در این ملک'),items:['نگهبان','سرایدار'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v){if(v!=null)setDialog(()=>selectedRole=v);}),
      ]),
      actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('انصراف')),FilledButton(onPressed:()=>Navigator.pop(c,(selectedProperty,selectedRole)),child:const Text('ثبت ارتباط'))],
    )));
    if(selection!=null)DemoRecords.instance.addGuardAssignment(id,selection.$1,roleLabel:selection.$2);
  }
  @override Widget build(BuildContext context)=>AnimatedBuilder(animation:DemoRecords.instance,builder:(context,_)=>
    AnimatedBuilder(animation:CustomerRecords.instance,builder:(context,_)=>
      AnimatedBuilder(animation:FollowUpRecords.instance,builder:(context,_){
        final matches=DemoRecords.instance.people.where((p)=>p.id==id);
        if(matches.isEmpty)return const Scaffold(body:Center(child:Text('پرونده شخص پیدا نشد.')));
        final p=matches.first;
        final owned=DemoRecords.instance.properties.where((f)=>DemoRecords.instance.ownersFor(f.id).any((s)=>s.personId==id)).toList();
        final guard=DemoRecords.instance.guardAssignmentsFor(id);
        final comm=DemoRecords.instance.communicationsFor(id);
        final oldPhones=DemoRecords.instance.phoneHistoryFor(id);
        final notes=p.notes.trim();
        final noteHistory=DemoRecords.instance.notesFor(id);
        final activity=DemoRecords.instance.personActivityFor(id);
        final tasks=FollowUpRecords.instance.forPerson(id);
        return Scaffold(appBar:AppBar(title:const Text('پرونده شخص'),actions:[
          PopupMenuButton<String>(tooltip:'عملیات بیشتر',onSelected:(v){if(v=='edit')Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>PersonFormScreen(existing:p)));},itemBuilder:(_)=>const [PopupMenuItem(value:'edit',child:Text('ویرایش اطلاعات شخص'))]),
        ]),body:ListView(padding:const EdgeInsets.fromLTRB(18,10,18,30),children:[
          Row(children:[
            CircleAvatar(
              radius:30,
              backgroundColor:HColors.teal.withValues(alpha:.12),
              child:p.photoPath==null
                ? const Icon(Icons.person_outline_rounded,size:30,color:HColors.teal)
                : ClipOval(child:Image.file(File(p.photoPath!),width:60,height:60,fit:BoxFit.cover,
                    errorBuilder:(_,__,___)=>const Icon(Icons.person_outline_rounded,size:30,color:HColors.teal))),
            ),
            const SizedBox(width:12),
            Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Text(p.name,style:const TextStyle(fontSize:19,fontWeight:FontWeight.w900)),
              const SizedBox(height:5),
              Wrap(spacing:5,runSpacing:4,children:[for(final r in p.roles)Container(padding:const EdgeInsets.symmetric(horizontal:8,vertical:3),decoration:BoxDecoration(color:HColors.teal.withValues(alpha:.08),borderRadius:BorderRadius.circular(9)),child:Text(r,style:const TextStyle(fontSize:10,color:HColors.teal,fontWeight:FontWeight.w700)))]),
            ])),
          ]),
          if(p.phone.trim().isNotEmpty)Padding(padding:const EdgeInsets.only(top:12),child:Column(children:[
            Row(children:[const Icon(Icons.phone_outlined,size:16,color:HColors.muted),const SizedBox(width:8),Expanded(child:SelectableText(p.phone,style:const TextStyle(fontWeight:FontWeight.w700))),IconButton(tooltip:'کپی شماره تماس',onPressed:()=>Clipboard.setData(ClipboardData(text:p.phone)),icon:const Icon(Icons.copy_rounded,size:18))]),
            if(ContactActions.canUsePhone(p.phone))Row(children:[
              IconButton(tooltip:'تماس تلفنی',onPressed:()async{final opened=await ContactActions.call(p.phone);if(!opened&&context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('بازکردن برنامه تماس در این دستگاه در دسترس نیست.')));},icon:const Icon(Icons.call_outlined)),
              IconButton(tooltip:'ارسال پیامک',onPressed:()async{final opened=await ContactActions.sms(p.phone);if(!opened&&context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('بازکردن برنامه پیامک در این دستگاه در دسترس نیست.')));},icon:const Icon(Icons.sms_outlined)),
              IconButton(
                tooltip:'واتساپ — اطلاعات حساب تأییدشده ثبت نشده است',
                onPressed:null,
                icon:const Icon(Icons.chat_outlined),
              ),
              IconButton(
                tooltip:'تلگرام — اطلاعات حساب تأییدشده ثبت نشده است',
                onPressed:null,
                icon:const Icon(Icons.send_outlined),
              ),
            ]),
            const Align(
              alignment:Alignment.centerRight,
              child:Text('میان‌برهای واتساپ و تلگرام تا ثبت راه ارتباطی صریح و تأییدشده غیرفعال‌اند.',
                style:TextStyle(color:HColors.muted,fontSize:10)),
            ),
          ])),
          if(p.telegramHandle.trim().isNotEmpty || p.instagramHandle.trim().isNotEmpty)
            Row(children:[
              if(p.telegramHandle.trim().isNotEmpty)IconButton(
                key:const Key('person-open-telegram'),
                tooltip:'بازکردن Telegram',
                onPressed:()async{
                  final opened=await ContactActions.openTelegram(p.telegramHandle);
                  if(!opened&&context.mounted)ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content:Text('بازکردن Telegram در این دستگاه در دسترس نیست.')),
                  );
                },
                icon:const Icon(Icons.send_outlined),
              ),
              if(p.instagramHandle.trim().isNotEmpty)IconButton(
                key:const Key('person-open-instagram'),
                tooltip:'بازکردن Instagram',
                onPressed:()async{
                  final opened=await ContactActions.openInstagram(p.instagramHandle);
                  if(!opened&&context.mounted)ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content:Text('بازکردن Instagram در این دستگاه در دسترس نیست.')),
                  );
                },
                icon:const Icon(Icons.camera_alt_outlined),
              ),
            ]),
          if(tasks.isNotEmpty)...[
            const _ProfileHeading('قرارها و اقدام‌های نزدیک'),
            for(final t in tasks.take(4))ListTile(dense:true,contentPadding:EdgeInsets.zero,leading:const Icon(Icons.event_note_outlined,color:HColors.teal),title:Text(t.title,style:const TextStyle(fontWeight:FontWeight.w700)),subtitle:Text('${t.visitConfirmed?'بازدید هماهنگ‌شده · ':''}${t.status} · ${formatFollowUpDateTime(t.dueAt)}'),onTap:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>FollowUpFullDetailScreen(taskId:t.id)))),
          ],
          if(p.roles.contains('مشتری'))_CustomerRoleSection(personId:id),
          if(owned.isNotEmpty)_OwnerRoleSection(personId:id,properties:owned),
          if(p.roles.contains('نگهبان/سرایدار'))_GuardRoleSection(personId:id,assignments:guard,onAssign:()=>_assignGuard(context)),
          if(p.roles.contains('سایر اشخاص'))_OtherRoleSection(person:p),
          const SizedBox(height:8),
          ExpansionTile(key:PageStorageKey('person-communications-$id'),title:const Text('سوابق تماس و تعامل',style:TextStyle(fontWeight:FontWeight.w800)),children:[
            if(oldPhones.isNotEmpty)...[
              const Align(alignment:Alignment.centerRight,child:Padding(padding:EdgeInsets.fromLTRB(16,8,16,2),child:Text('شماره‌های قبلی',style:TextStyle(color:HColors.muted,fontSize:11)))),
              for(final old in oldPhones)ListTile(dense:true,leading:const Icon(Icons.history_rounded,color:HColors.muted),title:Text(old.number),subtitle:Text('تغییر شماره: ${JalaliDate.fromGregorian(tehranBusinessDateTime(old.changedAt)).formatted}')),
            ],
            if(comm.isEmpty)const Padding(padding:EdgeInsets.all(12),child:Text('هنوز تعاملی ثبت نشده است.',style:TextStyle(color:HColors.muted,fontSize:11)))
            else for(final e in comm)ListTile(dense:true,leading:const Icon(Icons.forum_outlined,color:HColors.teal),title:Text('${e.direction} · ${e.channel}'),subtitle:Text('${e.summary}\n${JalaliDate.fromGregorian(tehranBusinessDateTime(e.occurredAt)).formatted}'),isThreeLine:true),
            Align(alignment:Alignment.centerRight,child:TextButton.icon(onPressed:()=>_recordCommunication(context),icon:const Icon(Icons.add_comment_outlined),label:const Text('ثبت تعامل انجام‌شده'))),
          ]),
          ExpansionTile(key:PageStorageKey('person-notes-$id'),title:const Text('یادداشت‌های داخلی',style:TextStyle(fontWeight:FontWeight.w800)),children:[
            if(notes.isNotEmpty)ListTile(dense:true,title:const Text('یادداشت موجود'),subtitle:Text(notes)),
            for(final note in noteHistory)ListTile(dense:true,leading:const Icon(Icons.sticky_note_2_outlined,color:HColors.muted),title:Text(note.body),subtitle:Text('${JalaliDate.fromGregorian(tehranBusinessDateTime(note.createdAt)).formatted}${note.author==null?'':' · ${note.author}'}')),
            if(notes.isEmpty&&noteHistory.isEmpty)const Padding(padding:EdgeInsets.all(12),child:Text('یادداشت داخلی ثبت نشده است.',style:TextStyle(color:HColors.muted,fontSize:11))),
            Align(alignment:Alignment.centerRight,child:TextButton.icon(onPressed:()=>_addInternalNote(context),icon:const Icon(Icons.note_add_outlined),label:const Text('افزودن یادداشت'))),
          ]),
          ExpansionTile(key:PageStorageKey('person-activity-$id'),title:const Text('سوابق فعالیت پرونده شخص',style:TextStyle(fontWeight:FontWeight.w800)),children:[
            if(activity.isEmpty)const Padding(padding:EdgeInsets.all(12),child:Text('سابقه‌ای ثبت نشده است.',style:TextStyle(color:HColors.muted,fontSize:11)))
            else for(final e in activity)ListTile(dense:true,leading:const Icon(Icons.circle,size:8,color:HColors.teal),title:Text(e.title),subtitle:Text('${e.detail}\n${JalaliDate.fromGregorian(tehranBusinessDateTime(e.occurredAt)).formatted}'),isThreeLine:true),
          ]),
          const SizedBox(height:12),
          const Text('نسخه نمونه؛ اطلاعات هنوز به سرور یا ذخیره‌سازی امن متصل نیست.',textAlign:TextAlign.center,style:TextStyle(color:HColors.muted,fontSize:10)),
        ]));
      }),
    ),
  );
}

class _CustomerRoleSection extends StatelessWidget {
  const _CustomerRoleSection({required this.personId}); final int personId;
  @override Widget build(BuildContext context){
    final p=CustomerRecords.instance.profileFor(personId);
    return ExpansionTile(key:PageStorageKey('customer-role-$personId'),title:const Text('اطلاعات مشتری',style:TextStyle(fontWeight:FontWeight.w800)),children:[
      ListTile(dense:true,title:const Text('مرحله کاری'),trailing:Text(p.stage)),
      ListTile(dense:true,title:const Text('اولویت'),trailing:Text(p.priority)),
      if(p.budget.isNotEmpty)ListTile(dense:true,title:const Text('بودجه'),subtitle:Text(p.budget)),
      if(p.minArea.isNotEmpty || p.maxArea.isNotEmpty)ListTile(dense:true,title:const Text('محدوده متراژ'),subtitle:Text('${p.minArea.isEmpty?'بدون حداقل':p.minArea} تا ${p.maxArea.isEmpty?'بدون حداکثر':p.maxArea} متر')),
      if(p.preferredLocations.isNotEmpty)ListTile(dense:true,title:const Text('محدوده‌های ترجیحی'),subtitle:Text(p.preferredLocations)),
      if(p.occupation.isNotEmpty)ListTile(dense:true,title:const Text('شرکت یا شغل'),subtitle:Text(p.occupation)),
      const Divider(),
      if(p.needs.isEmpty)const Padding(padding:EdgeInsets.all(10),child:Text('نیازی ثبت نشده است.',style:TextStyle(color:HColors.muted,fontSize:11)))
      else for(final n in p.needs)ListTile(dense:true,leading:const Icon(Icons.search_rounded,color:HColors.teal),title:Text('${n.deal} · ${n.propertyType}'),subtitle:Text([n.areas,n.minSize.isEmpty&&n.maxSize.isEmpty?'':'${n.minSize} تا ${n.maxSize} متر',n.budget].where((s)=>s.trim().isNotEmpty).join(' · '))),
      Align(alignment:Alignment.centerRight,child:TextButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>CustomerDetailScreen(personId:personId))),icon:const Icon(Icons.edit_outlined),label:const Text('مدیریت اطلاعات مشتری'))),
    ]);
  }
}
class _OwnerRoleSection extends StatelessWidget {
  const _OwnerRoleSection({required this.personId,required this.properties}); final int personId; final List<PropertyRecord> properties;
  @override Widget build(BuildContext context)=>ExpansionTile(key:PageStorageKey('owner-role-$personId'),title:const Text('اطلاعات مالک',style:TextStyle(fontWeight:FontWeight.w800)),children:[
    for(final f in properties)Builder(builder:(context){
      final shares=DemoRecords.instance.ownersFor(f.id), total=shares.fold<int>(0,(sum,s)=>sum+s.percent);
      final mine=shares.where((s)=>s.personId==personId);
      final percent=mine.isEmpty?null:mine.first.percent;
      return ListTile(dense:true,leading:const Icon(Icons.apartment_outlined,color:HColors.teal),title:Text(f.title),subtitle:Text('${f.neighborhood} · ${percent==null?'سهم ثبت نشده':'سهم ثبت‌شده: $percent٪'}${total<100?' · مجموع سهم‌ها ناقص است':total>100?' · مجموع سهم‌ها نامعتبر است':''}'),trailing:const Icon(Icons.chevron_left_rounded),onTap:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>PropertyDetailScreen(id:f.id))));
    }),
  ]);
}
class _GuardRoleSection extends StatelessWidget {
  const _GuardRoleSection({required this.personId,required this.assignments,required this.onAssign});
  final int personId; final List<GuardPropertyAssignment> assignments; final VoidCallback onAssign;
  @override Widget build(BuildContext context)=>ExpansionTile(key:PageStorageKey('guard-role-$personId'),title:const Text('اطلاعات نگهبان / سرایدار',style:TextStyle(fontWeight:FontWeight.w800)),children:[
    if(assignments.isEmpty)const Padding(padding:EdgeInsets.all(12),child:Text('ملک مرتبط ثبت نشده است.',style:TextStyle(color:HColors.muted,fontSize:11)))
    else for(final a in assignments)Builder(builder:(context){
      PropertyRecord? property;for(final f in DemoRecords.instance.properties){if(f.id==a.propertyId){property=f;break;}}
      if(property==null)return const SizedBox.shrink();
      final selected=property;
      return ListTile(dense:true,title:Text(selected.title),subtitle:Text('${a.roleLabel} · ${a.isCurrent?'ارتباط فعلی':'ارتباط قبلی'} · شروع: ${JalaliDate.fromGregorian(tehranBusinessDateTime(a.assignedAt)).formatted}${a.endedAt==null?'':' · پایان: ${JalaliDate.fromGregorian(tehranBusinessDateTime(a.endedAt!)).formatted}'}'),trailing:a.isCurrent?TextButton(onPressed:()async{final confirmed=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('پایان ارتباط با ملک؟'),content:Text('ارتباط ${selected.title} به‌عنوان سابقه نگهداری می‌شود.'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('بازگشت')),FilledButton.tonal(onPressed:()=>Navigator.pop(c,true),child:const Text('پایان ارتباط'))]));if(confirmed==true)DemoRecords.instance.endGuardAssignment(personId,selected.id);},child:const Text('پایان ارتباط')):null,onTap:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>PropertyDetailScreen(id:selected.id))));
    }),
    Align(alignment:Alignment.centerRight,child:TextButton.icon(onPressed:onAssign,icon:const Icon(Icons.add_link),label:const Text('اتصال به ملک'))),
  ]);
}
class _OtherRoleSection extends StatelessWidget {
  const _OtherRoleSection({required this.person}); final PersonRecord person;
  @override Widget build(BuildContext context)=>ExpansionTile(key:PageStorageKey('other-role-${person.id}'),title:const Text('سایر اطلاعات',style:TextStyle(fontWeight:FontWeight.w800)),children:[
    if(person.relationshipLabel.isNotEmpty)ListTile(dense:true,title:const Text('نوع ارتباط ثبت‌شده'),subtitle:Text(person.relationshipLabel)),
    if(person.notes.isNotEmpty)ListTile(dense:true,title:const Text('توضیح ثبت‌شده'),subtitle:Text(person.notes)),
    if(person.relationshipLabel.isEmpty&&person.notes.isEmpty)const Padding(padding:EdgeInsets.all(12),child:Text('جزئیات ارتباط دیگری ثبت نشده است.',style:TextStyle(color:HColors.muted,fontSize:11))),
  ]);
}
class _ProfileHeading extends StatelessWidget {
  const _ProfileHeading(this.title); final String title;
  @override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.only(top:10,bottom:6),child:Text(title,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:14)));
}
