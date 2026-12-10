import 'package:adhan/adhan.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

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

  Future<void> requestPermissions() async {
    await init();
    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidImpl == null) return;
    await androidImpl.requestNotificationsPermission();
    final canExact = await androidImpl.canScheduleExactNotifications();
    if (canExact == false) {
      await androidImpl.requestExactAlarmsPermission();
    }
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
    final tzTime = tz.TZDateTime.from(target, tz.UTC);
    await _safeZonedSchedule(
      id: 998,
      title: 'اختبار التنبيه المجدول',
      body: 'التنبيهات المجدولة تعمل بنجاح في الخلفية — سِراج اليوم',
      tzTime: tzTime,
      details: details,
      repeatDaily: false,
    );
  }

  Future<void> _safeZonedSchedule({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime tzTime,
    required NotificationDetails details,
    bool repeatDaily = true,
  }) async {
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
          matchDateTimeComponents:
              repeatDaily ? DateTimeComponents.time : null,
        );
        return;
      } catch (_) {
        // جرب الوضع التالي إذا لم يسمح النظام بهذا الوضع
      }
    }
  }

  Future<void> schedulePrayerNotifications(
    PrayerTimes prayerTimes,
    bool enabled,
  ) async {
    await init();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notif_prayers_enabled', enabled);

    for (int id = 101; id <= 105; id++) {
      await _plugin.cancel(id);
    }
    if (!enabled) return;

    await requestPermissions();

    final entries = [
      (101, 'صلاة الفجر', prayerTimes.fajr),
      (102, 'صلاة الظهر', prayerTimes.dhuhr),
      (103, 'صلاة العصر', prayerTimes.asr),
      (104, 'صلاة المغرب', prayerTimes.maghrib),
      (105, 'صلاة العشاء', prayerTimes.isha),
    ];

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
    for (final entry in entries) {
      var target = entry.$3;
      if (!target.isAfter(now)) {
        target = target.add(const Duration(days: 1));
      }
      final tzTime = tz.TZDateTime.from(target, tz.UTC);
      await _safeZonedSchedule(
        id: entry.$1,
        title: 'حان وقت ${entry.$2}',
        body: 'حيّ على الصلاة — سِراج اليوم',
        tzTime: tzTime,
        details: details,
      );
    }
  }

  Future<void> scheduleAdhkarReminders(bool enabled) async {
    await init();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notif_adhkar_enabled', enabled);

    await _plugin.cancel(201);
    await _plugin.cancel(202);
    if (!enabled) return;

    await requestPermissions();

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'siraj_adhkar_channel',
        'تذكير الأذكار',
        channelDescription: 'تذكير يومي بأذكار الصباح والمساء',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );

    await _scheduleDailyAt(
      id: 201,
      hour: 6,
      minute: 30,
      title: 'أذكار الصباح',
      body: 'ابدأ يومك بذكر الله وحصّن نفسك بأذكار الصباح',
      details: details,
    );
    await _scheduleDailyAt(
      id: 202,
      hour: 17,
      minute: 30,
      title: 'أذكار المساء',
      body: 'موعد أذكار المساء — ألا بذكر الله تطمئن القلوب',
      details: details,
    );
  }

  Future<void> _scheduleDailyAt({
    required int id,
    required int hour,
    required int minute,
    required String title,
    required String body,
    required NotificationDetails details,
  }) async {
    final now = DateTime.now();
    var target = DateTime(now.year, now.month, now.day, hour, minute);
    if (!target.isAfter(now)) {
      target = target.add(const Duration(days: 1));
    }
    final tzTime = tz.TZDateTime.from(target, tz.UTC);
    await _safeZonedSchedule(
      id: id,
      title: title,
      body: body,
      tzTime: tzTime,
      details: details,
    );
  }
}
