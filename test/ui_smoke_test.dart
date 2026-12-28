import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hosseini_app/app/hosseini_app.dart';
import 'package:hosseini_app/app/shell/app_shell.dart';
import 'package:hosseini_app/app/screens/screens.dart' show DashboardScreen, PropertiesScreen;
import 'package:hosseini_app/app/screens/person_profile_screen.dart' show PeopleDirectoryScreen;
import 'package:hosseini_app/core/theme/hosseini_theme.dart';
import 'package:hosseini_app/app/screens/customer_flows.dart';
import 'package:hosseini_app/app/screens/record_flows.dart';

Future<void> pumpAppShell(WidgetTester tester) async {
  tester.view.physicalSize = const Size(400, 850);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(MaterialApp(
    theme: HosseiniTheme.light,
    locale: const Locale('fa'),
    supportedLocales: const [Locale('fa')],
    localizationsDelegates: const [
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: const AppShell(),
  ));
  await tester.pumpAndSettle();
}

Future<void> pumpDashboard(WidgetTester tester) async {
  tester.view.physicalSize = const Size(400, 850);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(MaterialApp(
    theme: HosseiniTheme.light,
    locale: const Locale('fa'),
    supportedLocales: const [Locale('fa')],
    localizationsDelegates: const [
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: const Scaffold(body: DashboardScreen()),
  ));
  await tester.pumpAndSettle();
}

Future<void> pumpPropertiesScreen(WidgetTester tester) async {
  tester.view.physicalSize = const Size(400, 850);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(MaterialApp(
    theme: HosseiniTheme.light,
    home: const Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(body: PropertiesScreen()),
    ),
  ));
  await tester.pumpAndSettle();
}

Future<void> pumpPeopleDirectory(WidgetTester tester) async {
  tester.view.physicalSize = const Size(400, 850);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(MaterialApp(
    theme: HosseiniTheme.light,
    home: const Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(body: PeopleDirectoryScreen()),
    ),
  ));
  await tester.pumpAndSettle();
}

Future<void> scrollFormTo(WidgetTester tester, Finder target) async {
  final filesScreen = find.byKey(const Key('files-screen'));
  final propertyForm = find.byKey(const Key('property-form-scroll'));
  final targetScrollables = find.ancestor(of: target, matching: find.byType(Scrollable));

  final Finder scrollSurface;
  // The keyed ListView is the gesture surface. Its nested GridView also owns a
  // Scrollable, but that inner viewport is shrink-wrapped and must not be used.
  if (propertyForm.evaluate().isNotEmpty) {
    scrollSurface = propertyForm;
  } else if (filesScreen.evaluate().isNotEmpty) {
    scrollSurface = filesScreen;
  } else if (targetScrollables.evaluate().isNotEmpty) {
    scrollSurface = targetScrollables.first;
  } else {
    throw TestFailure('No active scroll surface found for target: $target');
  }

  // ListView children are lazy. Drag the keyed outer ListView until the target
  // is built, then bring it fully into view.
  for (var attempt = 0; attempt < 30 && target.evaluate().isEmpty; attempt++) {
    await tester.drag(scrollSurface, const Offset(0, -260));
    await tester.pumpAndSettle();
  }
  expect(target, findsWidgets, reason: 'Target should be built by scrolling its active form.');
  await tester.ensureVisible(target.first);
  await tester.pumpAndSettle();
}

const _secureStorageChannel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
final _secureValues = <String, String>{};

void _installSecureStorageMock() {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(_secureStorageChannel, (call) async {
    final args = call.arguments is Map
        ? Map<dynamic, dynamic>.from(call.arguments as Map)
        : <dynamic, dynamic>{};
    final key = args['key']?.toString() ?? '';
    switch (call.method) {
      case 'read':
        return _secureValues[key];
      case 'write':
        _secureValues[key] = args['value']?.toString() ?? '';
        return null;
      case 'delete':
        _secureValues.remove(key);
        return null;
      case 'deleteAll':
        _secureValues.clear();
        return null;
      case 'readAll':
        return Map<String, String>.from(_secureValues);
      case 'containsKey':
        return _secureValues.containsKey(key);
      default:
        return null;
    }
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    _secureValues.clear();
    _installSecureStorageMock();
  });
  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_secureStorageChannel, null);
  });
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('app shell opens immediately when launch is disabled for tests', (tester) async {
    tester.view.physicalSize = const Size(400, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const HosseiniApp());
    await tester.pumpAndSettle();

    final pageFinder = find.byKey(const Key('app-main-pages'));
    expect(tester.getSize(pageFinder).height, greaterThan(0));
    expect(find.byType(AppShell), findsOneWidget);
    expect(find.byKey(const Key('home-daily-quote')), findsOneWidget);
    expect(find.text('برنامه امروز'), findsOneWidget);
    expect(find.text('پیگیری‌های مهم'), findsNothing);
    expect(find.text('مشتریان اخیر'), findsOneWidget);
    expect(find.text('مشتریان نیازمند توجه'), findsNothing);
    expect(find.text('جستجوی ملک یا مشتری'), findsOneWidget);
    expect(find.text('ملک‌های فعال'), findsOneWidget);
    expect(find.byKey(const Key('nav-destination-home')), findsOneWidget);
    expect(find.byKey(const Key('nav-create-action')), findsOneWidget);
    expect(find.byTooltip('پیگیری‌ها'), findsNothing);
  });

  testWidgets('dashboard header and assistant use the unframed mascot asset', (tester) async {
    await pumpAppShell(tester);

    final header = find.byKey(const Key('home-brand-avatar'));
    expect(header, findsOneWidget);
    final headerImage = tester.widget<Image>(
      find.byKey(const Key('home-brand-logo')),
    );
    expect(headerImage.width, 44);
    expect(headerImage.height, 44);
    expect(headerImage.fit, BoxFit.contain);
    expect(headerImage.filterQuality, FilterQuality.high);
    final brandText = tester.widget<Text>(find.text('HOSSEINI'));
    expect(brandText.style?.fontSize, 13);
    expect(brandText.style?.fontWeight, FontWeight.w500);
    expect(brandText.style?.letterSpacing, 2);
    expect(brandText.textDirection, TextDirection.ltr);

    final assistant = find.byKey(const Key('assistant-entry-button'));
    expect(assistant, findsOneWidget);
    expect(tester.getSize(assistant), const Size(60, 60));
    expect(find.byTooltip('دستیار هوشمند'), findsOneWidget);
    final assistantImage = tester.widget<Image>(
      find.byKey(const Key('assistant-mascot-image')),
    );
    expect(assistantImage.width, 54);
    expect(assistantImage.height, 54);
    expect(assistantImage.fit, BoxFit.contain);
    expect(assistantImage.filterQuality, FilterQuality.high);

    for (final surface in [header, assistant]) {
      expect(find.descendant(of: surface, matching: find.byType(ClipOval)), findsNothing);
      expect(find.descendant(of: surface, matching: find.byType(CircleAvatar)), findsNothing);
      final decorations = tester.widgetList<DecoratedBox>(
        find.descendant(of: surface, matching: find.byType(DecoratedBox)),
      );
      expect(
        decorations.where((item) =>
          item.decoration is BoxDecoration &&
          (item.decoration as BoxDecoration).shape == BoxShape.circle),
        isEmpty,
      );
    }

    await tester.tap(assistant);
    await tester.pumpAndSettle();
    expect(find.text('HOSSEINI AI'), findsOneWidget);
  });

  testWidgets('Persian Material localizations are available', (tester) async {
    await tester.pumpWidget(const HosseiniApp());
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(Scaffold).first);
    expect(Localizations.localeOf(context).languageCode, 'fa');
    expect(MaterialLocalizations.of(context), isA<MaterialLocalizations>());
  });

  testWidgets('dashboard is minimal and shows meaningful empty states', (tester) async {
    await pumpDashboard(tester);
    await tester.pumpAndSettle();
    expect(find.text('برنامه امروز'), findsOneWidget);
    expect(find.text('پیگیری‌های مهم'), findsNothing);
    expect(find.text('مشتریان نیازمند توجه'), findsNothing);
    expect(find.text('ملک‌های فعال'), findsOneWidget);
    expect(find.text('فایل‌های اخیر'), findsNothing);
    expect(find.text('جستجوی ملک یا مشتری'), findsOneWidget);
    expect(find.text('روز کاری خوبی داشته باشید'), findsNothing);
    await tester.dragUntilVisible(
      find.text('مشتریان اخیر'),
      find.byType(Scrollable).first,
      const Offset(0, -260),
    );
    expect(find.text('مشتریان اخیر'), findsOneWidget);
  });

  testWidgets('Canva welcome header remains stable without daily quote state', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await pumpDashboard(tester);
    await tester.pumpAndSettle();

    expect(find.text('خوش آمدی'), findsOneWidget);
    expect(find.text('فایل‌ها، مشتری‌ها و برنامه امروز را یک‌جا مدیریت کن.'), findsOneWidget);
    expect(find.byKey(const Key('home-motivation-card')), findsNothing);
    await tester.pump(const Duration(seconds: 8));
    expect(find.text('خوش آمدی'), findsOneWidget);

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getInt('home_motivation_index'), isNull);
    expect(preferences.getString('home_motivation_day'), isNull);
  });

  testWidgets('active listings use horizontal photo and plaque cards', (tester) async {
    final store = DemoRecords.instance;
    store.addProperty(const PropertyRecord(
      id: 0, title: 'آگهی افقی اول', type: 'اداری',
      neighborhood: 'ونک', size: '۱۰۰', status: 'فعال',
    ), deal: 'فروش', price: '۱۰ میلیارد تومان');
    final firstId = store.properties.first.id;
    store.addProperty(const PropertyRecord(
      id: 0, title: 'آگهی افقی دوم', type: 'مسکونی',
      neighborhood: 'جردن', size: '۱۲۰', status: 'فعال',
    ), deal: 'اجاره', price: 'رهن ۲ میلیارد · اجاره ۵۰ میلیون');
    final secondId = store.properties.first.id;
    await pumpDashboard(tester);
    await tester.dragUntilVisible(
      find.byKey(const Key('home-active-listings')),
      find.byType(Scrollable).first,
      const Offset(0, -280),
    );
    expect(find.byKey(Key('active-listing-$firstId')), findsOneWidget);
    expect(find.byKey(Key('home-active-plaque-$firstId')), findsOneWidget);
    final horizontalScroll = find.descendant(
      of: find.byKey(const Key('home-active-listings')),
      matching: find.byType(Scrollable),
    );
    expect(horizontalScroll, findsOneWidget);
    await tester.drag(horizontalScroll, const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(find.byKey(Key('active-listing-$secondId')), findsOneWidget);
  });

  testWidgets('three-position navigation keeps follow-ups accessible from the home calendar', (tester) async {
    await pumpAppShell(tester);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('nav-destination-people')), findsOneWidget);
    expect(find.byKey(const Key('nav-destination-followups')), findsNothing);
    expect(find.byTooltip('املاک'), findsOneWidget);
    expect(find.byTooltip('پیگیری‌ها'), findsNothing);
    await tester.tap(find.byKey(const Key('nav-destination-files')));
    await tester.pumpAndSettle();
    expect(find.text('فایل‌ها'), findsOneWidget);
    await tester.tap(find.byKey(const Key('nav-destination-home')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('home-date-button')));
    await tester.pumpAndSettle();
    expect(find.text('پیگیری‌ها'), findsAtLeastNWidgets(1));
  });

  testWidgets('files workspace shows all categories, filters, and both layouts', (tester) async {
    DemoRecords.instance.addProperty(
      const PropertyRecord(
        id: 0, title: 'آگهی مسکونی تست', type: 'مسکونی',
        neighborhood: 'ونک', size: '۸۵', status: 'فعال',
      ),
      deal: 'فروش',
      price: '۹ میلیارد تومان',
    );
    await pumpPropertiesScreen(tester);

    for (final category in ['اداری', 'مسکونی', 'تجاری', 'مستغلات', 'ویلایی', 'زمین', 'کلنگی']) {
      expect(find.byKey(Key('files-category-$category')), findsOneWidget);
    }
    expect(find.text('همه معاملات'), findsOneWidget);
    expect(find.text('فروش'), findsWidgets);
    expect(find.text('اجاره'), findsWidgets);
    expect(find.text('پرونده املاک'), findsNothing);
    expect(find.text('جست‌وجو و مدیریت فایل‌ها'), findsNothing);

    await tester.tap(find.byKey(const Key('files-category-مسکونی')));
    await tester.pumpAndSettle();
    // The explicit fixture above must remain visible after changing card layout.
    expect(find.text('آگهی مسکونی تست'), findsOneWidget);
    expect(find.text('فایلی با این مشخصات پیدا نشد.'), findsNothing);
    final propertyId = DemoRecords.instance.properties.firstWhere(
      (item) => item.title == 'آگهی مسکونی تست',
    ).id;
    expect(find.byKey(Key('files-property-plaque-$propertyId')), findsOneWidget);

    await scrollFormTo(tester, find.byIcon(Icons.view_list_rounded));
    await tester.tap(find.byIcon(Icons.view_list_rounded));
    await tester.pumpAndSettle();
    expect(find.text('آگهی مسکونی تست'), findsOneWidget);
  });


  testWidgets('property detail archives a file only after explicit confirmation', (tester) async {
    final store = DemoRecords.instance;
    store.addProperty(
      const PropertyRecord(id: 0, title: 'ملک برای بایگانی مستقیم', type: 'اداری',
        neighborhood: 'ونک', size: '۱۰۰', status: 'فعال'),
      deal: 'فروش',
      price: 'قیمت کل: ۱۰ میلیارد تومان · قیمت هر متر: ۱۰۰ میلیون تومان',
    );
    final property = store.properties.last;
    final offerBefore = store.primaryOfferFor(property.id)!.status;
    await tester.pumpWidget(MaterialApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(body: Builder(builder: (context) => Center(
          child: FilledButton(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => PropertyDetailScreen(id: property.id),
            )),
            child: const Text('باز کردن پرونده'),
          ),
        ))),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('باز کردن پرونده'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('property-archive-action')), findsOneWidget);
    await tester.tap(find.byKey(const Key('property-archive-action')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('بایگانی ملک').last);
    await tester.pumpAndSettle();
    expect(store.properties.firstWhere((item) => item.id == property.id).status, 'بایگانی');
    expect(store.primaryOfferFor(property.id)!.status, offerBefore);
    expect(store.historyFor(property.id).first.action, 'مشخصات ملک ویرایش شد');
  });

  testWidgets('global archive contains all property categories and preserves sold status', (tester) async {
    final store = DemoRecords.instance;
    store.addProperty(
      const PropertyRecord(
        id: 0, title: 'پرونده بایگانی تست', type: 'اداری',
        neighborhood: 'ونک', size: '۱۰۰', status: 'فعال',
      ),
      deal: 'فروش',
      price: 'قیمت توافقی',
    );
    final property = store.properties.first;
    store.updateProperty(property.copyWith(status: 'فروخته‌شده'));
    final saleOffer = store.offersFor(property.id).single;
    store.updateOffer(saleOffer.copyWith(status: 'فروخته‌شده'));

    await tester.pumpWidget(MaterialApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: const Scaffold(body: PropertiesScreen()),
      ),
    ));
    await tester.pumpAndSettle();
    final categoryTile = find.byKey(const Key('files-category-اداری'));
    await scrollFormTo(tester, categoryTile);
    expect(categoryTile, findsOneWidget);
    final archiveToggleLabel = find.text('بایگانی پیشنهادها');
    await scrollFormTo(tester, archiveToggleLabel);
    await tester.tap(archiveToggleLabel);
    await tester.pumpAndSettle();
    final archivedProperty = find.text('پرونده بایگانی تست');
    await tester.ensureVisible(archivedProperty);
    await tester.pumpAndSettle();
    expect(archivedProperty, findsOneWidget);
    expect(store.properties.firstWhere((item) => item.id == property.id).status, 'فروخته‌شده');
    expect(find.byKey(Key('property-unarchive-${property.id}')), findsNothing);
    expect(store.properties.firstWhere((item) => item.id == property.id).status, 'فروخته‌شده');
  });

  testWidgets('a property can add a separate offer without changing property status', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: const PropertyDetailScreen(id: 1),
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('property-hero-1')), findsOneWidget);
    expect(find.byType(Hero), findsWidgets);
    expect(find.text('مدیریت رسانه‌های ملک'), findsNothing);
    await tester.tap(find.byTooltip('ویرایش مشخصات ملک'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 5; i++) {
      await scrollFormTo(tester, find.byKey(const Key('property-wizard-next')));
      await tester.tap(find.byKey(const Key('property-wizard-next')));
      await tester.pumpAndSettle();
    }
    await tester.ensureVisible(find.text('مدیریت رسانه‌های ملک'));
    await tester.tap(find.text('مدیریت رسانه‌های ملک'));
    await tester.pumpAndSettle();
    expect(find.text('هنوز عکس یا ویدئویی برای این پرونده انتخاب نشده است.'), findsOneWidget);
    expect(find.byKey(const Key('property-add-videos')), findsOneWidget);
    DemoRecords.instance.addPropertyVideos(1, ['/tmp/property-test-video.mp4']);
    await tester.pumpAndSettle();
    expect(find.text('property-test-video.mp4'), findsOneWidget);
    final video = DemoRecords.instance.videosFor(1).single;
    await tester.tap(find.byKey(Key('property-remove-video-${video.id}')));
    await tester.pumpAndSettle();
    expect(DemoRecords.instance.videosFor(1), isEmpty);
    await tester.tap(find.byTooltip('بازگشت'));
    await tester.pumpAndSettle();

    final detailScroll = find.descendant(
      of: find.byKey(const Key('property-detail-screen')),
      matching: find.byType(Scrollable),
    ).first;
    await tester.dragUntilVisible(
      find.text('اعتبار و بازبینی اطلاعات'),
      detailScroll,
      const Offset(0, -260),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('اعتبار و بازبینی اطلاعات'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('property-verification-status')), findsOneWidget);
    await tester.tap(find.byKey(const Key('property-verification-status')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تأییدشده').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('property-mark-visited')));
    await tester.pumpAndSettle();
    expect(find.text('ثبت نشده'), findsOneWidget);
    await tester.tap(find.byKey(const Key('property-mark-reviewed')));
    await tester.pumpAndSettle();
    expect(find.text('ثبت نشده'), findsNothing);
    await tester.dragUntilVisible(
      find.text('وضعیت ملک'),
      detailScroll,
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();
    expect(find.text('وضعیت ملک'), findsOneWidget);

    await tester.dragUntilVisible(
      find.text('مالکین و سهم مالکیت'),
      detailScroll,
      const Offset(0, -260),
    );
    await tester.pumpAndSettle();
    expect(find.text('مالکین و سهم مالکیت'), findsOneWidget);
    await tester.dragUntilVisible(
      find.text('پیشنهادهای معامله'),
      detailScroll,
      const Offset(0, -260),
    );
    await tester.pumpAndSettle();
    expect(find.text('پیشنهادهای معامله'), findsOneWidget);
    await tester.tap(find.text('پیشنهادهای معامله'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('افزودن پیشنهاد معامله'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('offer-deal')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('اجاره').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('offer-price')), 'رهن ۴ میلیارد · اجاره ۹۰ میلیون');
    await tester.tap(find.byKey(const Key('offer-save')));
    await tester.pumpAndSettle();

    await tester.drag(find.byKey(const Key('property-detail-screen')), const Offset(0, -280));
    await tester.pumpAndSettle();
    expect(find.text('فروش'), findsOneWidget);
    expect(find.text('اجاره'), findsOneWidget);
    await tester.drag(find.byKey(const Key('property-detail-screen')), const Offset(0, -420));
    await tester.pumpAndSettle();
    expect(find.textContaining('رهن ۴ میلیارد · اجاره ۹۰ میلیون'), findsNWidgets(2));
    final property = DemoRecords.instance.properties.firstWhere(
      (item) => item.title == 'دفتر اداری نوساز',
    );
    expect(property.status, 'فعال');
  });

  testWidgets('customer screen supports multiple needs, stage and priority workflow', (tester) async {
    await pumpPeopleDirectory(tester);
    expect(find.text('مالکین'), findsOneWidget);
    expect(find.text('نگهبان‌ها'), findsOneWidget);
    expect(find.text('سایر اشخاص'), findsOneWidget);
    await tester.tap(find.text('مشتری نمونه اول'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('person-open-telegram')), findsNothing);
    expect(find.byKey(const Key('person-open-instagram')), findsNothing);
    expect(find.text('اطلاعات مشتری'), findsOneWidget);
    await tester.tap(find.text('اطلاعات مشتری'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('مدیریت اطلاعات مشتری'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('customer-stage')), findsOneWidget);
    expect(find.byKey(const Key('customer-add-need')), findsOneWidget);
    await tester.tap(find.byKey(const Key('customer-add-need')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('need-type')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('اداری').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('need-save')));
    await tester.pumpAndSettle();
    expect(find.text('فروش · اداری'), findsWidgets);

    await tester.tap(find.byKey(const Key('customer-priority-فوری')));
    await tester.pumpAndSettle();
    expect(CustomerRecords.instance.profileFor(1).priority, 'فوری');

    await tester.tap(find.byKey(const Key('customer-stage')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('در حال مذاکره').last);
    await tester.pumpAndSettle();
    expect(CustomerRecords.instance.profileFor(1).stage, 'در حال مذاکره');
    expect(CustomerRecords.instance.historyFor(1).map((item) => item.kind),
      containsAll(['نیاز مشتری ثبت شد', 'تغییر مرحله', 'تغییر اولویت']));
  });

  testWidgets('central create action exposes only property, customer and visit paths', (tester) async {
    await pumpAppShell(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('ثبت مورد جدید'));
    await tester.pumpAndSettle();
    expect(find.text('ایجاد مورد جدید'), findsOneWidget);
    expect(find.text('ثبت ملک'), findsOneWidget);
    expect(find.text('ثبت مشتری'), findsOneWidget);
    expect(find.text('ثبت بازدید'), findsOneWidget);
    expect(find.text('ثبت پیگیری'), findsNothing);
    expect(find.text('یادداشت سریع'), findsNothing);
    await tester.tap(find.text('ثبت بازدید'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('quick-followup-title')), findsOneWidget);
    await tester.tap(find.byTooltip('بازگشت و نگه‌داری پیش‌نویس'));
    await tester.pumpAndSettle();
  });

  testWidgets('property wizard validates and adds an in-memory record', (tester) async {
    await pumpAppShell(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('ثبت مورد جدید'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ثبت ملک'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('property-title')), findsNothing);
    await tester.tap(find.byKey(const Key('property-type')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('اداری').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('property-deal')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('فروش').last);
    await tester.pumpAndSettle();
    await scrollFormTo(tester, find.byKey(const Key('property-wizard-next')));
    await tester.tap(find.byKey(const Key('property-wizard-next')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('property-neighborhood')), 'ونک');
    await tester.pumpAndSettle();
    if (find.text('ونک').evaluate().isNotEmpty) {
      await tester.tap(find.text('ونک').last);
      await tester.pumpAndSettle();
    }
    await tester.enterText(find.byKey(const Key('property-size')), '۱۲۰');
    await scrollFormTo(tester, find.byKey(const Key('property-wizard-next')));
    await tester.tap(find.byKey(const Key('property-wizard-next')));
    await tester.pumpAndSettle();
    await scrollFormTo(tester, find.byKey(const Key('property-wizard-next')));
    await tester.tap(find.byKey(const Key('property-wizard-next')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('property-sale-total')), '125000000000');
    await tester.enterText(find.byKey(const Key('property-sale-per-meter')), '125000000');
    await scrollFormTo(tester, find.byKey(const Key('property-wizard-next')));
    await tester.tap(find.byKey(const Key('property-wizard-next')));
    await tester.pumpAndSettle();
    await scrollFormTo(tester, find.byKey(const Key('property-wizard-next')));
    await tester.tap(find.byKey(const Key('property-wizard-next')));
    await tester.pumpAndSettle();

    await scrollFormTo(tester, find.byKey(const Key('property-add-new-photos')));
    expect(find.byKey(const Key('property-add-new-photos')), findsOneWidget);
    expect(find.byKey(const Key('property-add-new-videos')), findsOneWidget);
    await scrollFormTo(tester, find.byKey(const Key('property-save')));
    await tester.tap(find.byKey(const Key('property-save')));
    await tester.pumpAndSettle();

    // Saving the property already pops the modal form.
    await tester.pumpAndSettle();
    expect(
      DemoRecords.instance.properties.any((item) => item.title == 'اداری فروش'),
      isTrue,
      reason: 'The wizard should persist the newly created property in the in-memory prototype store.',
    );
    expect(find.byKey(const Key('home-daily-quote')), findsOneWidget,
      reason: 'Closing the property composer must return to the dashboard that opened it.');
    expect(find.byKey(const Key('app-main-pages')), findsOneWidget);
    expect(find.byKey(const Key('nav-destination-home')), findsOneWidget);
  });

  testWidgets('rent property form separates deposit and monthly rent', (tester) async {
    await pumpAppShell(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('ثبت مورد جدید'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ثبت ملک'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('property-type')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('مسکونی').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('property-deal')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('اجاره').last);
    await tester.pumpAndSettle();
    await scrollFormTo(tester, find.byKey(const Key('property-wizard-next')));
    await tester.tap(find.byKey(const Key('property-wizard-next')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('property-neighborhood')), 'ونک');
    await tester.pumpAndSettle();
    if (find.text('ونک').evaluate().isNotEmpty) {
      await tester.tap(find.text('ونک').last);
      await tester.pumpAndSettle();
    }
    await tester.enterText(find.byKey(const Key('property-size')), '۱۲۰');
    await scrollFormTo(tester, find.byKey(const Key('property-wizard-next')));
    await tester.tap(find.byKey(const Key('property-wizard-next')));
    await tester.pumpAndSettle();
    await scrollFormTo(tester, find.byKey(const Key('property-wizard-next')));
    await tester.tap(find.byKey(const Key('property-wizard-next')));
    await tester.pumpAndSettle();
    await scrollFormTo(tester, find.byKey(const Key('property-rent-deposit')));
    expect(find.byKey(const Key('property-rent-deposit')), findsOneWidget);
    expect(find.byKey(const Key('property-rent-monthly')), findsOneWidget);
    expect(find.byKey(const Key('property-sale-total')), findsNothing);
    expect(find.byKey(const Key('property-sale-per-meter')), findsNothing);
    await tester.enterText(find.byKey(const Key('property-rent-deposit')), '5000000000');
    await tester.ensureVisible(find.byKey(const Key('property-rent-monthly')));
    await tester.enterText(find.byKey(const Key('property-rent-monthly')), '90000000');
    await tester.pumpAndSettle();
    expect(find.text('پنج میلیارد تومان'), findsOneWidget);
    expect(find.text('نود میلیون تومان'), findsOneWidget);
  });

  testWidgets('property draft can be resumed within the current session', (tester) async {
    await pumpAppShell(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('ثبت مورد جدید'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ثبت ملک'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('property-type')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('اداری').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('property-deal')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('فروش').last);
    await tester.pumpAndSettle();
    await scrollFormTo(tester, find.byKey(const Key('property-save-draft')));
    await scrollFormTo(tester, find.byKey(const Key('property-save-draft')));
    await tester.tap(find.byKey(const Key('property-save-draft')));
    await tester.pumpAndSettle();
    final savedDraftId = DemoRecords.instance.propertyDrafts.first.id;

    await tester.pumpAndSettle();
    expect(find.byKey(const Key('property-form-scroll')), findsNothing,
      reason: 'Saving a draft should close the property composer.');
    await pumpPropertiesScreen(tester);
    await scrollFormTo(tester, find.text('پیش‌نویس‌های ناتمام'));
    await tester.tap(find.text('پیش‌نویس‌های ناتمام'));
    await tester.pumpAndSettle();
    expect(find.text('اداری فروش').last, findsOneWidget);
    expect(find.byKey(const Key('property-title')), findsNothing);
    // The save-draft SnackBar can cover the lower part of the list after the
    // composer is popped. Let its normal display duration finish before tapping.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    final draftRow = find.byKey(Key('property-draft-$savedDraftId'));
    expect(draftRow, findsOneWidget);
    await tester.ensureVisible(draftRow);
    await tester.tap(draftRow);
    await tester.pumpAndSettle();
    expect(find.byType(PropertyFormScreen), findsOneWidget);
    expect(find.text('دسته‌بندی'), findsOneWidget);
  });

  testWidgets('person form supports both owner and customer roles', (tester) async {
    await pumpPeopleDirectory(tester);
    await tester.tap(find.byTooltip('ثبت شخص جدید'));
    await tester.pumpAndSettle();
    expect(find.text('ثبت شخص جدید'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('person-name')), 'شخص تست UI');
    await tester.enterText(find.byKey(const Key('person-phone')), '09120000004');
    await tester.tap(find.text('مالک'));
    await tester.tap(find.text('مشتری'));
    await scrollFormTo(tester, find.byKey(const Key('person-telegram-handle')));
    await tester.enterText(find.byKey(const Key('person-telegram-handle')), '@sample_handle');
    await scrollFormTo(tester, find.byKey(const Key('person-instagram-handle')));
    await tester.enterText(find.byKey(const Key('person-instagram-handle')), 'sample.profile');
    await scrollFormTo(tester, find.byKey(const Key('person-save')));
    await tester.tap(find.byKey(const Key('person-save')));
    await tester.pumpAndSettle();
    expect(find.text('شخص تست UI'), findsOneWidget);
    final savedPerson = DemoRecords.instance.people.firstWhere((person) => person.name == 'شخص تست UI');
    expect(savedPerson.telegramHandle, '@sample_handle');
    expect(savedPerson.instagramHandle, 'sample.profile');
    await tester.tap(find.text('شخص تست UI'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('person-open-telegram')), findsOneWidget);
    expect(find.byKey(const Key('person-open-instagram')), findsOneWidget);
  });

  testWidgets('quick customer sheet saves optional details and opens canonical profile', (tester) async {
    await pumpAppShell(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('ثبت مورد جدید'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ثبت مشتری'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('quick-customer-name')), '۱۲۳۴۵');
    await tester.enterText(find.byKey(const Key('quick-customer-phone')), '09121112222');
    await scrollFormTo(tester, find.byKey(const Key('quick-customer-save')));
    await tester.tap(find.byKey(const Key('quick-customer-save')));
    await tester.pumpAndSettle();
    expect(find.text('نام باید شامل حروف باشد.'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('quick-customer-name')), 'مشتری سریع تست');
    await tester.enterText(find.byKey(const Key('quick-customer-budget')), '۵۰ میلیارد');
    await tester.enterText(find.byKey(const Key('quick-customer-min-area')), '۱۵۰');
    await tester.enterText(find.byKey(const Key('quick-customer-max-area')), '۱۰۰');
    await tester.enterText(find.byKey(const Key('quick-customer-locations')), 'ونک');
    await scrollFormTo(tester, find.byKey(const Key('quick-customer-save')));
    await scrollFormTo(tester, find.byKey(const Key('quick-customer-save')));
    await tester.tap(find.byKey(const Key('quick-customer-save')));
    await tester.pumpAndSettle();
    expect(find.text('حداقل متراژ نمی‌تواند از حداکثر متراژ بیشتر باشد.'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('quick-customer-max-area')), '۲۰۰');
    await scrollFormTo(tester, find.byKey(const Key('quick-customer-save')));
    await scrollFormTo(tester, find.byKey(const Key('quick-customer-save')));
    await tester.tap(find.byKey(const Key('quick-customer-save')));
    // The form intentionally remains in a saving state while the owner chooses
    // the post-save action in the dialog; pump one frame instead of settling
    // while its progress indicator is animating.
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('ذخیره و تکمیل پروفایل'));
    await tester.pumpAndSettle();

    expect(find.text('مشتری سریع تست'), findsOneWidget);
    await tester.tap(find.text('اطلاعات مشتری'));
    await tester.pumpAndSettle();
    expect(find.text('۵۰ میلیارد'), findsOneWidget);
    expect(find.text('۱۵۰ تا ۲۰۰ متر'), findsOneWidget);
    expect(find.text('ونک'), findsWidgets);
  });

  testWidgets('quick customer creation stops on duplicate Iranian mobile and opens existing profile', (tester) async {
    final store = DemoRecords.instance;
    const existingName = 'مالک با شماره تکراری';
    final existingId = store.addPerson(const PersonRecord(
      id: 0, name: existingName, phone: '09129998877',
      roles: {'مالک'}, areas: 'ونک',
    ));
    final countBefore = store.people.length;

    await pumpAppShell(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('ثبت مورد جدید'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ثبت مشتری'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('quick-customer-name')), 'نام متفاوت');
    await tester.enterText(find.byKey(const Key('quick-customer-phone')), '۰۹۱۲۹۹۹۸۸۷۷');
    await scrollFormTo(tester, find.byKey(const Key('quick-customer-save')));
    await tester.tap(find.byKey(const Key('quick-customer-save')));
    // Duplicate review opens while the save indicator is active.
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('این شماره قبلاً ثبت شده است'), findsOneWidget);
    expect(store.people.length, countBefore);
    await tester.tap(find.text(existingName));
    await tester.pumpAndSettle();

    expect(find.text(existingName), findsOneWidget);
    expect(store.people.length, countBefore);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(tester.widget<TextFormField>(find.byKey(const Key('quick-customer-name'))).controller!.text, 'نام متفاوت');
    expect(tester.widget<TextFormField>(find.byKey(const Key('quick-customer-phone'))).controller!.text, '۰۹۱۲۹۹۹۸۸۷۷');
    expect(store.people.firstWhere((person) => person.id == existingId).roles, contains('مالک'));
  });

  testWidgets('editing a property updates its record and returns to its detail', (tester) async {
    const propertyId = 1;
    await tester.pumpWidget(MaterialApp(
      theme: HosseiniTheme.light,
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: const PropertyDetailScreen(id: propertyId),
      ),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('ویرایش مشخصات ملک'));
    await tester.pumpAndSettle();
    expect(find.text('ویرایش پرونده ملک'), findsOneWidget);

    await scrollFormTo(tester, find.byKey(const Key('property-wizard-next')));
    await tester.tap(find.byKey(const Key('property-wizard-next')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('property-neighborhood')), 'جردن تست');
    await tester.enterText(find.byKey(const Key('property-size')), '۱۲۵');

    for (var step = 0; step < 4; step++) {
      await scrollFormTo(tester, find.byKey(const Key('property-wizard-next')));
      await tester.tap(find.byKey(const Key('property-wizard-next')));
      await tester.pumpAndSettle();
    }

    await scrollFormTo(tester, find.byKey(const Key('property-save')));
    await tester.tap(find.byKey(const Key('property-save')));
    await tester.pumpAndSettle();

    final updated = DemoRecords.instance.properties.firstWhere((item) => item.id == propertyId);
    expect(updated.neighborhood, 'جردن تست');
    expect(updated.size, '۱۲۵');
    expect(find.byKey(const Key('property-detail-screen')), findsOneWidget,
      reason: 'Saving an edit must return to the property detail, not discard its route.');
  });

  testWidgets('assistant mascot remains tappable with content extended behind the dock', (tester) async {
    await pumpAppShell(tester);
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
    expect(scaffold.extendBody, isTrue);
    expect(find.byKey(const Key('nav-create-action')), findsOneWidget);
    await tester.tap(find.byKey(const Key('nav-create-action')));
    await tester.pumpAndSettle();
    expect(find.text('ایجاد مورد جدید'), findsOneWidget);
    await tester.tap(find.byKey(const Key('create-panel-close')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('assistant-entry-button')));
    await tester.pumpAndSettle();
    expect(find.text('HOSSEINI AI'), findsOneWidget);
  });

  testWidgets('home date omits year and listing plaque price uses scaleDown at 238px', (tester) async {
    await pumpAppShell(tester);
    final dateText = tester.widget<Text>(
      find.descendant(of: find.byKey(const Key('home-date-button')), matching: find.byType(Text)),
    );
    expect(dateText.data, isNot(contains('۱۴۰۵')));
    expect(dateText.maxLines, 1);
    expect(dateText.style?.fontSize, 11);

    final active = DemoRecords.instance.properties.where((property) =>
      !{'فروخته‌شده', 'اجاره‌رفته', 'متوقف', 'بایگانی'}.contains(property.status)).toList()
      ..sort((a, b) => (b.updatedAt ?? b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(b.id))
        .compareTo(a.updatedAt ?? a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(a.id)));
    final firstId = active.first.id;
    final card = find.byKey(Key('active-listing-$firstId'));
    expect(tester.getSize(card).width, 238);
    final price = tester.widget<FittedBox>(find.byKey(Key('home-listing-price-$firstId')));
    expect(price.fit, BoxFit.scaleDown);
    final priceText = tester.widget<Text>(find.descendant(of: find.byKey(Key('home-listing-price-$firstId')), matching: find.byType(Text)));
    expect(priceText.maxLines, 1);
    expect(priceText.softWrap, isFalse);
  });

  testWidgets('first active listing starts at the right edge under RTL', (tester) async {
    await pumpAppShell(tester);
    final active = DemoRecords.instance.properties.where((property) =>
      !{'فروخته‌شده', 'اجاره‌رفته', 'متوقف', 'بایگانی'}.contains(property.status)).toList()
      ..sort((a, b) => (b.updatedAt ?? b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(b.id))
        .compareTo(a.updatedAt ?? a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(a.id)));
    final viewport = tester.getRect(find.byKey(const Key('home-active-listings')));
    final firstCard = tester.getRect(find.byKey(Key('active-listing-${active.first.id}')));
    expect(firstCard.right, closeTo(viewport.right, 1));
  });

  testWidgets('home layout has no overflow at 360/390px and 1.3 text scale', (tester) async {
    for (final width in [360.0, 390.0]) {
      tester.view.physicalSize = Size(width, 850);
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(MaterialApp(
        theme: HosseiniTheme.light,
        home: MediaQuery(
          data: MediaQueryData(size: Size(width, 850), textScaler: TextScaler.linear(1.3)),
          child: const AppShell(),
        ),
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Unexpected layout exception at width $width');
    }
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });

  testWidgets('assistant orb opens the assistant screen', (tester) async {
    await pumpAppShell(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('assistant-entry-button')));
    await tester.pumpAndSettle();
    expect(find.text('HOSSEINI AI'), findsOneWidget);
  });
}
