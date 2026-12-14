import 'package:adhan/adhan.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import '../data/egypt_locations.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  // نجدول أسبوعين قادمين بالوقت المحلي، وتُعاد الجدولة كل مرة يُفتح التطبيق.
  static const int _daysAhead = 14;
  static const int _prayerIdBase = 1100; // 1100 + (يوم × 10) + ترتيب الصلاة
  static const int _adhkarIdBase = 2100; // 2100 + (يوم × 2) + الترتيب

  // المدة التي تظل فيها الشاشة تعرض «أذكار بعد الصلاة» بعد كل صلاة، ويُبنى
  // عليها أيضاً موعد تذكير المساء. مكان واحد لتغييرها.
  static const Duration postPrayerAdhkarDelay = Duration(minutes: 45);

  // معرّفات النسخ القديمة (كانت على UTC) تُلغى بعد التحديث.
  static const List<int> _legacyIds = [101, 102, 103, 104, 105, 201, 202];

  Future<void> init() async {
    if (_initialized) return;
    tz_data.initializeTimeZones();

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);
    await _plugin.initialize(initSettings);

    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidImpl != null) {
      await androidImpl.createNotificationChannel(
        const AndroidNotificationChannel(
          'siraj_prayer_channel',
          'تنبيهات مواقيت الصلاة',
          description: 'تذكير يومي بأوقات الصلوات الخمس',
          importance: Importance.max,
          playSound: true,
          enableVibration: true,
        ),
      );
      await androidImpl.createNotificationChannel(
        const AndroidNotificationChannel(
          'siraj_adhkar_channel',
          'تذكير الأذكار',
          description: 'تذكير يومي بأذكار الصباح والمساء',
          importance: Importance.high,
          playSound: true,
          enableVibration: true,
        ),
      );
      await androidImpl.createNotificationChannel(
        const AndroidNotificationChannel(
          'siraj_test_channel',
          'تنبيهات سِراج اليوم',
          description: 'تنبيهات تجريبية لتطبيق سِراج اليوم',
          importance: Importance.max,
          playSound: true,
          enableVibration: true,
        ),
      );
    }

    _initialized = true;
  }

  /// يطلب إذن التنبيهات ويُرجع هل التنبيهات مسموح بها فعلاً على الجهاز.
  Future<bool> requestPermissions() async {
    await init();
    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidImpl == null) return true;
    await androidImpl.requestNotificationsPermission();
    final allowed = await androidImpl.areNotificationsEnabled() ?? true;
    if (!allowed) return false;
    final canExact = await androidImpl.canScheduleExactNotifications();
    if (canExact == false) {
      await androidImpl.requestExactAlarmsPermission();
    }
    return true;
  }

  Future<void> showTestNotification() async {
    await init();
    await requestPermissions();
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'siraj_test_channel',
        'تنبيهات سِراج اليوم',
        channelDescription: 'تنبيهات تجريبية لتطبيق سِراج اليوم',
        importance: Importance.max,
        priority: Priority.high,
      ),
    );
    await _plugin.show(
      999,
      'سِراج اليوم',
      'تم تفعيل التنبيهات بنجاح — جعل الله يومك عامراً بذكره',
      details,
    );
  }

  Future<void> scheduleDelayedTestNotification() async {
    await init();
    await requestPermissions();
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'siraj_test_channel',
        'تنبيهات سِراج اليوم',
        channelDescription: 'تنبيهات تجريبية لتطبيق سِراج اليوم',
        importance: Importance.max,
        priority: Priority.high,
      ),
    );
    final target = DateTime.now().add(const Duration(seconds: 5));
    await _safeZonedSchedule(
      id: 998,
      title: 'اختبار التنبيه المجدول',
      body: 'التنبيهات المجدولة تعمل بنجاح في الخلفية — سِراج اليوم',
      target: target,
      details: details,
    );
  }

  Future<void> _cancelRange(int base, int count) async {
    for (var id = base; id < base + count; id++) {
      await _plugin.cancel(id);
    }
  }

  Future<void> _cancelLegacy() async {
    for (final id in _legacyIds) {
      await _plugin.cancel(id);
    }
  }

  /// يُجدول تنبيهاً في وقت محلي محدد.
  ///
  /// التحويل إلى UTC يتم من الوقت المحلي نفسه، أي بفارق التوقيت الصحيح لذلك
  /// اليوم، لذلك لا يتأثر موعد التنبيه بتغيير التوقيت الصيفي. الجدولة يومية
  /// صريحة (لا تكرار بـ matchDateTimeComponents) لضمان بقاء الوقت المحلي ثابتاً.
  Future<void> _safeZonedSchedule({
    required int id,
    required String title,
    required String body,
    required DateTime target,
    required NotificationDetails details,
  }) async {
    final tzTime = tz.TZDateTime.from(target.toUtc(), tz.UTC);
    final modes = [
      AndroidScheduleMode.alarmClock,
      AndroidScheduleMode.exactAllowWhileIdle,
      AndroidScheduleMode.inexactAllowWhileIdle,
    ];
    for (final mode in modes) {
      try {
        await _plugin.zonedSchedule(
          id,
          title,
          body,
          tzTime,
          details,
          androidScheduleMode: mode,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
        return;
      } catch (_) {
        // جرب الوضع التالي إذا لم يسمح النظام بهذا الوضع
      }
    }
  }

  /// يُرجع false إذا طُلبت التنبيهات لكن الإذن لم يُمنح، فلا يُحفظ المفتاح مُفعّلاً.
  Future<bool> schedulePrayerNotifications(
    PrayerTimes prayerTimes,
    bool enabled,
  ) async {
    await init();
    final prefs = await SharedPreferences.getInstance();
    if (enabled && !await requestPermissions()) {
      await prefs.setBool('notif_prayers_enabled', false);
      return false;
    }
    await prefs.setBool('notif_prayers_enabled', enabled);

    await _cancelRange(_prayerIdBase, _daysAhead * 10);
    await _cancelLegacy();
    if (!enabled) return true;

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'siraj_prayer_channel',
        'تنبيهات مواقيت الصلاة',
        channelDescription: 'تذكير يومي بأوقات الصلوات الخمس',
        importance: Importance.max,
        priority: Priority.high,
      ),
    );

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final coordinates = prayerTimes.coordinates;
    final params = prayerTimes.calculationParameters;

    for (var day = 0; day < _daysAhead; day++) {
      final base = today.add(Duration(days: day));
      final dayTimes = day == 0
          ? prayerTimes
          : PrayerTimes(coordinates, DateComponents.from(base), params);
      final entries = [
        (0, 'صلاة الفجر', dayTimes.fajr),
        (1, 'صلاة الظهر', dayTimes.dhuhr),
        (2, 'صلاة العصر', dayTimes.asr),
        (3, 'صلاة المغرب', dayTimes.maghrib),
        (4, 'صلاة العشاء', dayTimes.isha),
      ];
      for (final entry in entries) {
        if (!entry.$3.isAfter(now)) continue;
        await _safeZonedSchedule(
          id: _prayerIdBase + day * 10 + entry.$1,
          title: 'حان وقت ${entry.$2}',
          body: 'حيّ على الصلاة — سِراج اليوم',
          target: entry.$3,
          details: details,
        );
      }
    }
    return true;
  }

  /// يُرجع false إذا طُلبت التذكيرات لكن الإذن لم يُمنح.
  /// تتبع التذكيرات الفجر، والعصر + postPrayerAdhkarDelay، لمدينة المستخدم،
  /// وترجع إلى 6:30 و16:30 إذا تعذّر حساب المواقيت.
  Future<bool> scheduleAdhkarReminders(
    bool enabled, {
    PrayerTimes? prayerTimes,
  }) async {
    await init();
    final prefs = await SharedPreferences.getInstance();
    if (enabled && !await requestPermissions()) {
      await prefs.setBool('notif_adhkar_enabled', false);
      return false;
    }
    await prefs.setBool('notif_adhkar_enabled', enabled);

    await _cancelRange(_adhkarIdBase, _daysAhead * 2);
    await _cancelLegacy();
    if (!enabled) return true;

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'siraj_adhkar_channel',
        'تذكير الأذكار',
        channelDescription: 'تذكير يومي بأذكار الصباح والمساء',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final baseTimes = prayerTimes ?? await _savedCityPrayerTimes();
    for (var day = 0; day < _daysAhead; day++) {
      final base = today.add(Duration(days: day));
      PrayerTimes? dayTimes;
      if (baseTimes != null) {
        try {
          dayTimes = day == 0
              ? baseTimes
              : PrayerTimes(
                  baseTimes.coordinates,
                  DateComponents.from(base),
                  baseTimes.calculationParameters,
                );
        } catch (_) {
          dayTimes = null;
        }
      }
      final morningTarget =
          dayTimes?.fajr ?? DateTime(base.year, base.month, base.day, 6, 30);
      final eveningTarget = dayTimes != null
          ? dayTimes.asr.add(postPrayerAdhkarDelay)
          : DateTime(base.year, base.month, base.day, 16, 30);
      final slots = [
        (
          0,
          morningTarget,
          'أذكار الصباح',
          'ابدأ يومك بذكر الله وحصّن نفسك بأذكار الصباح',
        ),
        (
          1,
          eveningTarget,
          'أذكار المساء',
          'موعد أذكار المساء — ألا بذكر الله تطمئن القلوب',
        ),
      ];
      for (final slot in slots) {
        if (!slot.$2.isAfter(now)) continue;
        await _safeZonedSchedule(
          id: _adhkarIdBase + day * 2 + slot.$1,
          title: slot.$3,
          body: slot.$4,
          target: slot.$2,
          details: details,
        );
      }
    }
    return true;
  }

  /// مواقيت مدينة المستخدم المحفوظة، أو null إذا لم تكن هناك مدينة محفوظة.
  Future<PrayerTimes?> _savedCityPrayerTimes() async {
    try {
      final saved = await LocationStore.load();
      if (saved == null) return null;
      return PrayerTimes(
        Coordinates(saved.latitude, saved.longitude),
        DateComponents.from(DateTime.now()),
        CalculationMethod.egyptian.getParameters(),
      );
    } catch (_) {
      return null;
    }
  }
}
