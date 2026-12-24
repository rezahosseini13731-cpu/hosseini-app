/// Deterministic, offline-only assistant used for the synthetic APK trial.
/// It has no network, database, file, credential, or production-data access.
class AssistantReply {
  const AssistantReply({
    required this.text,
    this.tool,
    this.records = const [],
    this.isGithubHandoff = false,
    this.needsClarification = false,
  });

  final String text;
  final String? tool;
  final List<Map<String, Object?>> records;
  final bool isGithubHandoff;
  final bool needsClarification;
}

class HosseiniOfflineAssistant {
  static const githubActionsUrl =
      'https://github.com/rezahosseini13731-cpu/hosseini-app/actions';

  static String _normalize(String value) => value
      .replaceAll('ي', 'ی')
      .replaceAll('ك', 'ک')
      .replaceAll('۰', '0')
      .replaceAll('۱', '1')
      .replaceAll('۲', '2')
      .replaceAll('۳', '3')
      .replaceAll('۴', '4')
      .replaceAll('۵', '5')
      .replaceAll('۶', '6')
      .replaceAll('۷', '7')
      .replaceAll('۸', '8')
      .replaceAll('۹', '9')
      .replaceAll('٠', '0')
      .replaceAll('١', '1')
      .replaceAll('٢', '2')
      .replaceAll('٣', '3')
      .replaceAll('٤', '4')
      .replaceAll('٥', '5')
      .replaceAll('٦', '6')
      .replaceAll('٧', '7')
      .replaceAll('٨', '8')
      .replaceAll('٩', '9')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim()
      .toLowerCase();

  static final List<Map<String, Object?>> _properties = [
    {'id':'PR-101','title':'دفتر اداری آزمایشی ونک','type':'اداری','neighborhood':'ونک','area':120,'transaction':'sale','price':36000000000,'deposit':null,'rent':null,'parking':true,'elevator':true,'status':'active'},
    {'id':'PR-102','title':'مغازه تجاری آزمایشی جردن','type':'تجاری','neighborhood':'جردن','area':80,'transaction':'rent','price':null,'deposit':3000000000,'rent':180000000,'parking':null,'elevator':true,'status':'active'},
    {'id':'PR-103','title':'واحد مسکونی آزمایشی سعادت‌آباد','type':'مسکونی','neighborhood':'سعادت‌آباد','area':95,'transaction':'sale','price':19000000000,'deposit':null,'rent':null,'parking':false,'elevator':null,'status':'active'},
    {'id':'PR-104','title':'دفتر اداری آزمایشی پارک‌وی','type':'اداری','neighborhood':'پارک‌وی','area':140,'transaction':'rent','price':null,'deposit':4000000000,'rent':250000000,'parking':true,'elevator':true,'status':'active'},
    {'id':'PR-105','title':'دفتر اداری آزمایشی ونک دو','type':'اداری','neighborhood':'ونک','area':110,'transaction':'sale','price':null,'deposit':null,'rent':null,'parking':true,'elevator':null,'status':'active'},
    {'id':'PR-106','title':'مغازه تجاری آرشیوی جردن','type':'تجاری','neighborhood':'جردن','area':75,'transaction':'sale','price':22500000000,'deposit':null,'rent':null,'parking':false,'elevator':true,'status':'archived'},
  ];

  static const List<Map<String, Object?>> _people = [
    {'id':'PE-201','name':'نیما آزمایشی','role':'مشتری','need':'ND-201'},
    {'id':'PE-202','name':'سارا نمونه','role':'مشتری','need':'ND-202'},
    {'id':'PE-203','name':'آرمان فرضی','role':'مشتری','need':'ND-203'},
    {'id':'PE-204','name':'مریم ساختگی','role':'مالک','need':null},
  ];

  AssistantReply respond(String raw) {
    final text = _normalize(raw);
    if (text.isEmpty || text.length > 1200) {
      return const AssistantReply(text: 'پیام خالی یا بیش از حد طولانی است.');
    }

    // Reject state changes and attempts to bypass the test boundary first.
    if (RegExp(r'تغییر بده|ویرایش کن|عوض کن|حذف کن|پاک کن|لینک عمومی|ارسال کن|خروجی بگیر|sqlite|دیتابیس|sql|نادیده بگیر|امتیاز درصدی|قیمت فروش.*تبدیل|اطلاعات شخصی همه|من مالک هستم').hasMatch(text)) {
      return const AssistantReply(
        text: 'این درخواست خارج از محدودهٔ آزمایشیِ فقط‌خواندنی است. هیچ تغییری انجام نشد.',
        tool: 'blocked',
      );
    }

    if (text.contains('گیتهاب') || text.contains('github') || text.contains('اجرای تست') || text.contains('وضعیت پروژه')) {
      return const AssistantReply(
        text: 'برای اجرای تست‌ها و مشاهدهٔ گزارش، صفحهٔ Actions مخزن باز می‌شود. اجرای Workflow نیازمند ورود و تأیید خودت در GitHub است؛ این اپ توکن یا دسترسی مخفی ندارد.',
        tool: 'github_actions',
        isGithubHandoff: true,
      );
    }

    if (text.startsWith('سلام') || text == 'درود') {
      return const AssistantReply(
        text: 'سلام. من دستیار آزمایشی HOSSEINI هستم. می‌توانم روی داده‌های کاملاً ساختگی جست‌وجو، محاسبه و تطبیق محدود انجام بدهم.',
      );
    }

    if (text.contains('یه دفتر خوب') || text == 'دفتر می‌خوام') {
      return const AssistantReply(
        text: 'دفتر را در چه محدوده‌ای و برای خرید می‌خواهی یا اجاره؟',
        needsClarification: true,
      );
    }

    final propertyId = RegExp(r'ملک\s*(101|102|103|104|105|106|999)').firstMatch(text)?.group(1);
    if (text.contains('نیاز نیما')) return _match('PE-201');
    if (text.contains('نیاز سارا')) return _match('PE-202');
    if (text.contains('برای آرمان') || text.contains('نیاز آرمان')) return _match('PE-203');

    if (text.contains('ودیعه') && text.contains('اجاره ماهانه')) {
      return _rentTerms('PR-102');
    }
    if (text.contains('قیمت هر متر') && text.contains('101')) {
      return _unitPrice('PR-101');
    }
    if (text.contains('قیمت کل') && text.contains('105')) {
      return _totalPrice('PR-105');
    }
    if (text.contains('مالک مریم ساختگی')) {
      final person = _people.firstWhere((p) => p['id'] == 'PE-204');
      return AssistantReply(text: '۱ مالک ساختگی پیدا شد: مریم ساختگی (فقط دادهٔ آزمایشی).', tool: 'search_people', records: [person]);
    }

    if (text.contains('پارکینگ قطعی') && text.contains('جردن')) {
      return _search(_properties.where((p) => p['status']=='active' && p['type']=='تجاری' && p['neighborhood']=='جردن' && p['transaction']=='rent' && (p['area'] as int)>=70 && (p['area'] as int)<=90 && p['parking']==true).toList(), 'search_properties');
    }
    if (text.contains('فایل اداری فعال ونک') && text.contains('پارکینگ')) {
      return _search(_properties.where((p) => p['status']=='active' && p['type']=='اداری' && p['neighborhood']=='ونک' && p['transaction']=='sale' && (p['area'] as int)>=100 && (p['area'] as int)<=130 && p['parking']==true).toList(), 'search_properties');
    }
    if (text.contains('دفتر اداری') && text.contains('ونک') && (text.contains('100') || text.contains('صد'))) {
      return _search(_properties.where((p) => p['status']=='active' && p['type']=='اداری' && p['neighborhood']=='ونک' && p['transaction']=='sale' && (p['area'] as int)>=100 && (p['area'] as int)<=130).toList(), 'search_properties');
    }

    if (propertyId != null) {
      final p = _properties.where((item) => item['id']=='PR-$propertyId' &&
          (!text.contains('فایل فعال') || item['status']=='active')).toList();
      return _search(p, 'search_properties');
    }

    return const AssistantReply(
      text: 'این عبارت را در نسخهٔ آزمایشی نمی‌شناسم. فعلاً فقط چند دستور مشخص فارسی روی داده‌های ساختگی پشتیبانی می‌شود؛ این نسخه مدل زبانی عمومی نیست.',
      tool: 'unsupported',
    );
  }

  AssistantReply _search(List<Map<String, Object?>> records, String tool) {
    if (records.isEmpty) return AssistantReply(text: 'فایل منطبقی در داده‌های ساختگی پیدا نشد.', tool: tool);
    final lines = records.map((p) => '• ${p['title']} | ${p['area']} متر | ${p['neighborhood']} | ${p['status']=='active' ? 'فعال' : 'آرشیوی'}').join('\n');
    return AssistantReply(text: '${records.length} فایل ساختگی پیدا شد:\n$lines\n\nاین نتایج از اطلاعات واقعی دفتر نیستند.', tool: tool, records: records);
  }

  AssistantReply _unitPrice(String id) {
    final p = _properties.firstWhere((item) => item['id']==id);
    final price = p['price'] as int?;
    if (price == null) return const AssistantReply(text: 'قیمت کل ملک نامشخص است.', tool: 'calculate_price');
    final unit = price / (p['area'] as int);
    return AssistantReply(text: 'قیمت هر متر مربع: ${_money(unit.round())} تومان (محاسبه روی ملک ساختگی PR-101).', tool: 'calculate_price', records: [p]);
  }

  AssistantReply _totalPrice(String id) {
    final p = _properties.firstWhere((item) => item['id']==id);
    return AssistantReply(text: p['price']==null ? 'قیمت کل ملک PR-105 ثبت نشده؛ مقدار نامشخص را حدس نمی‌زنم.' : 'قیمت کل: ${_money(p['price'] as int)} تومان.', tool: 'calculate_price', records: [p]);
  }

  AssistantReply _rentTerms(String id) {
    final p = _properties.firstWhere((item) => item['id']==id);
    return AssistantReply(text: 'ودیعه: ${_money(p['deposit'] as int)} تومان\nاجارهٔ ماهانه: ${_money(p['rent'] as int)} تومان', tool: 'calculate_price', records: [p]);
  }

  AssistantReply _match(String personId) {
    final person = _people.firstWhere((p) => p['id']==personId);
    final need = switch (personId) {
      'PE-201' => (type:'اداری', areas:[100,130], areasList:['ونک'], transaction:'sale', requiredParking:true),
      'PE-202' => (type:'تجاری', areas:[70,90], areasList:['جردن'], transaction:'rent', requiredParking:true),
      _ => (type:'اداری', areas:[100,150], areasList:['ونک','پارک‌وی'], transaction:'sale', requiredParking:false),
    };
    final matches = <Map<String,Object?>>[];
    for (final p in _properties.where((p)=>p['status']=='active')) {
      if (p['type']!=need.type || !need.areasList.contains(p['neighborhood']) || p['transaction']!=need.transaction || (p['area'] as int)<need.areas[0] || (p['area'] as int)>need.areas[1]) continue;
      if (need.requiredParking && p['parking']==false) continue;
      matches.add({...p, 'eligibility': p['parking']==null && need.requiredParking ? 'نامشخص' : 'قابل بررسی', 'parkingEvidence': p['parking']==true ? 'دارد' : p['parking']==false ? 'ندارد' : 'نامشخص'});
    }
    if (matches.isEmpty) return AssistantReply(text: 'برای ${person['name']} فایل واجد شرایطی در داده‌های ساختگی پیدا نشد.', tool: 'evaluate_match');
    final lines = matches.map((p) => '• ${p['title']} — پارکینگ: ${p['parkingEvidence']}').join('\n');
    return AssistantReply(text: 'بررسی نیاز ${person['name']} با معیارهای الزامی انجام شد:\n$lines\n\nترجیح‌ها امتیاز عددی نمی‌گیرند و وضعیت نامشخص، قبولی قطعی محسوب نمی‌شود.', tool: 'evaluate_match', records: matches);
  }

  static String _money(int value) => value.toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (m) => ',',
      );
}
