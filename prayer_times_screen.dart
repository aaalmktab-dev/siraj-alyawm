import 'dart:async';

import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/data/egypt_locations.dart';
import '../../core/services/notification_service.dart';
import '../../core/theme/app_theme.dart';
import '../qibla/qibla_screen.dart';

class PrayerTimesScreen extends StatefulWidget {
  const PrayerTimesScreen({super.key});

  @override
  State<PrayerTimesScreen> createState() => _PrayerTimesScreenState();
}

class _PrayerTimesScreenState extends State<PrayerTimesScreen>
    with WidgetsBindingObserver {
  // احتياطي: القاهرة، يُستخدم فقط عند تعذّر الوصول إلى GPS.
  double _latitude = 30.0444;
  double _longitude = 31.2357;
  String _locationLabel = 'القاهرة، مصر (افتراضي)';
  bool _loadingLocation = true;
  // هل نستخدم مدينة اختارها المستخدم من القائمة؟
  bool _usingSavedCity = false;
  bool _prayerNotifsEnabled = false;
  bool _adhkarNotifsEnabled = false;

  late PrayerTimes _prayerTimes;
  // اليوم المحلي الذي حُسبت له المواقيت الحالية. إذا تغيّر (تطبيق تُرك مفتوحاً
  // حتى منتصف الليل) تُعاد الحسابات حتى لا تبقى مواقيت الأمس معروضة.
  DateTime _timesDate = DateTime.now();
  Timer? _countdownTimer;
  Duration _remaining = Duration.zero;
  Prayer _nextPrayer = Prayer.fajr;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    HijriCalendar.setLocal('ar');
    _calculatePrayerTimes();
    _loadNotificationPrefs();
    _initLocation();
    _countdownTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) {
        if (_refreshForNewDay()) return;
        _updateCountdown();
      },
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _countdownTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // العودة إلى التطبيق بعد منتصف الليل: أعِد الحساب ثم حدّث العدّاد فوراً.
    if (state != AppLifecycleState.resumed) return;
    if (_refreshForNewDay()) return;
    _updateCountdown();
  }

  /// يعيد حساب المواقيت إذا تغيّر اليوم المحلي، ويُرجع true إذا جرى إعادة الحساب.
  bool _refreshForNewDay() {
    if (!mounted) return false;
    if (DateUtils.isSameDay(DateTime.now(), _timesDate)) return false;
    _calculatePrayerTimes();
    setState(() {});
    return true;
  }

  Future<void> _loadNotificationPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _prayerNotifsEnabled = prefs.getBool('notif_prayers_enabled') ?? false;
      _adhkarNotifsEnabled = prefs.getBool('notif_adhkar_enabled') ?? false;
    });
    if (_prayerNotifsEnabled) {
      final granted = await NotificationService.instance
          .schedulePrayerNotifications(_prayerTimes, true);
      if (!granted && mounted) setState(() => _prayerNotifsEnabled = false);
    }
    if (_adhkarNotifsEnabled) {
      final granted =
          await NotificationService.instance.scheduleAdhkarReminders(
            true,
            prayerTimes: _prayerTimes,
          );
      if (!granted && mounted) setState(() => _adhkarNotifsEnabled = false);
    }
  }

  void _calculatePrayerTimes() {
    _timesDate = DateTime.now();
    final coordinates = Coordinates(_latitude, _longitude);
    final params = CalculationMethod.egyptian.getParameters();
    params.madhab = Madhab.shafi;
    _prayerTimes = PrayerTimes.today(coordinates, params);
    _updateCountdown();
    if (_prayerNotifsEnabled) {
      NotificationService.instance
          .schedulePrayerNotifications(_prayerTimes, true)
          .then((granted) {
        if (!granted && mounted) setState(() => _prayerNotifsEnabled = false);
      });
    }
    if (_adhkarNotifsEnabled) {
      // المواقيت تتغيّر مع المدينة والتاريخ، فتُعاد جدولة تذكيرات الأذكار معها.
      NotificationService.instance.scheduleAdhkarReminders(
        true,
        prayerTimes: _prayerTimes,
      );
    }
  }

  void _updateCountdown() {
    final now = DateTime.now();
    var next = _prayerTimes.nextPrayer();
    DateTime? nextTime;

    if (next == Prayer.none) {
      next = Prayer.fajr;
      final tomorrow = DateComponents.from(now.add(const Duration(days: 1)));
      final tomorrowPrayers = PrayerTimes(
        Coordinates(_latitude, _longitude),
        tomorrow,
        CalculationMethod.egyptian.getParameters(),
      );
      nextTime = tomorrowPrayers.fajr;
    } else {
      nextTime = _prayerTimes.timeForPrayer(next);
    }

    if (mounted && nextTime != null) {
      final diff = nextTime.difference(now);
      setState(() {
        _nextPrayer = next;
        _remaining = diff.isNegative ? Duration.zero : diff;
      });
    }
  }

  /// يقرأ المدينة المحفوظة إن وُجدت، وإلا يستخدم GPS (الوضع الافتراضي).
  Future<void> _initLocation() async {
    final saved = await LocationStore.load();
    if (!mounted) return;
    if (saved != null) {
      setState(() {
        _latitude = saved.latitude;
        _longitude = saved.longitude;
        _locationLabel = saved.label;
        _usingSavedCity = true;
        _loadingLocation = false;
        _calculatePrayerTimes();
      });
      return;
    }
    await _resolveLocation();
  }

  /// فتح قائمة المدن: اختيار مدينة أو العودة إلى GPS.
  Future<void> _openCityPicker() async {
    final choice = await showEgyptCityPicker(context);
    if (choice == null || !mounted) return;
    if (choice.useGps) {
      await LocationStore.useGps();
      if (!mounted) return;
      setState(() {
        _usingSavedCity = false;
        _loadingLocation = true;
      });
      await _resolveLocation();
      return;
    }
    final city = choice.city;
    if (city == null) return;
    await LocationStore.saveCity(city);
    if (!mounted) return;
    setState(() {
      _latitude = city.latitude;
      _longitude = city.longitude;
      _locationLabel = LocationStore.labelFor(city);
      _usingSavedCity = true;
      _loadingLocation = false;
      _calculatePrayerTimes();
    });
  }

  Future<void> _resolveLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          setState(() {
            if (!_usingSavedCity) {
              _locationLabel = 'القاهرة (خدمة الموقع متوقفة)';
            }
            _loadingLocation = false;
          });
        }
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (mounted) {
          setState(() {
            if (!_usingSavedCity) {
              _locationLabel = 'القاهرة (بدون إذن الموقع)';
            }
            _loadingLocation = false;
          });
        }
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 10),
        ),
      );

      await LocationStore.useGps();
      if (mounted) {
        setState(() {
          _latitude = pos.latitude;
          _longitude = pos.longitude;
          _locationLabel = 'موقعك الحالي (GPS)';
          _usingSavedCity = false;
          _loadingLocation = false;
          _calculatePrayerTimes();
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loadingLocation = false;
        });
      }
    }
  }

  void _showNotificationsSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'تنبيهات الأذان والأذكار',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    title: const Text('تنبيهات أوقات الصلوات الخمس'),
                    subtitle: const Text('إشعار عند دخول وقت كل صلاة'),
                    value: _prayerNotifsEnabled,
                    activeColor: AppColors.emerald,
                    onChanged: (val) async {
                      if (!val) {
                        setState(() => _prayerNotifsEnabled = false);
                        setSheetState(() {});
                        await NotificationService.instance
                            .schedulePrayerNotifications(_prayerTimes, false);
                        return;
                      }
                      // نطلب الإذن أولاً، ولا يُحفظ المفتاح مُفعّلاً إلا إذا مُنح
                      final granted = await NotificationService.instance
                          .schedulePrayerNotifications(_prayerTimes, true);
                      if (!mounted) return;
                      setState(() => _prayerNotifsEnabled = granted);
                      if (ctx.mounted) {
                        setSheetState(() {});
                        if (!granted) _showNotificationsBlockedDialog();
                      }
                    },
                  ),
                  SwitchListTile(
                    title: const Text('تذكير أذكار الصباح والمساء'),
                    subtitle: const Text('عند الفجر وبعد العصر حسب مدينتك'),
                    value: _adhkarNotifsEnabled,
                    activeColor: AppColors.emerald,
                    onChanged: (val) async {
                      if (!val) {
                        setState(() => _adhkarNotifsEnabled = false);
                        setSheetState(() {});
                        await NotificationService.instance
                            .scheduleAdhkarReminders(false);
                        return;
                      }
                      // نطلب الإذن أولاً، ولا يُحفظ المفتاح مُفعّلاً إلا إذا مُنح
                      final granted = await NotificationService.instance
                          .scheduleAdhkarReminders(
                        true,
                        prayerTimes: _prayerTimes,
                      );
                      if (!mounted) return;
                      setState(() => _adhkarNotifsEnabled = granted);
                      if (ctx.mounted) {
                        setSheetState(() {});
                        if (!granted) _showNotificationsBlockedDialog();
                      }
                    },
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await NotificationService.instance
                            .showTestNotification();
                      },
                      icon: const Icon(Icons.notifications_active_outlined),
                      label: const Text('إرسال تنبيه تجريبي فوري'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.emerald,
                        foregroundColor: AppColors.cream,
                      ),
                      onPressed: () async {
                        await NotificationService.instance
                            .scheduleDelayedTestNotification();
                        if (ctx.mounted) {
                          Navigator.pop(ctx);
                        }
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'سيصل تنبيه مجدول بعد 5 ثوانٍ — يمكنك تصغير التطبيق للتجربة',
                              ),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.alarm_on_rounded),
                      label: const Text('اختبار تنبيه مجدول (بعد 5 ثوانٍ)'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'ملاحظة: على بعض الأجهزة (مثل شاومي) يُنصح بتفعيل «التشغيل التلقائي» وجعل البطارية «بلا قيود» لضمان وصول تنبيهات الصلاة في وقتها.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  /// رسالة قصيرة عند رفض إذن التنبيهات، مع طريق سريع لإعدادات التطبيق.
  Future<void> _showNotificationsBlockedDialog() async {
    await showDialog<void>(
      context: context,
      builder: (dctx) => AlertDialog(
        title: const Text('التنبيهات متوقفة'),
        content: const Text(
          'التنبيهات مش مسموح بها للتطبيق. من إعدادات الهاتف فعّل التنبيهات لسِراج اليوم، وبعدين شغّل المفتاح تاني.',
          style: TextStyle(height: 1.6),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dctx),
            child: const Text('تمام'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dctx);
              await Geolocator.openAppSettings();
            },
            child: const Text('فتح الإعدادات'),
          ),
        ],
      ),
    );
  }

  String _prayerName(Prayer prayer) {
    switch (prayer) {
      case Prayer.fajr:
        return 'الفجر';
      case Prayer.sunrise:
        return 'الشروق';
      case Prayer.dhuhr:
        return 'الظهر';
      case Prayer.asr:
        return 'العصر';
      case Prayer.maghrib:
        return 'المغرب';
      case Prayer.isha:
        return 'العشاء';
      case Prayer.none:
        return 'الفجر';
    }
  }

  String _formatTime(DateTime dt) {
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'م' : 'ص';
    return '$hour12:$minute $period';
  }

  String _formatDuration(Duration d) {
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    // فحص تغيّر اليوم عند إعادة بناء الشاشة (مثل التنقل بين التبويبات)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshForNewDay();
    });
    final hijri = HijriCalendar.now();
    final hijriText = '${hijri.hDay} ${hijri.longMonthName} ${hijri.hYear} هـ';

    final prayers = [
      (Prayer.fajr, 'الفجر', _prayerTimes.fajr, Icons.wb_twilight_rounded),
      (Prayer.sunrise, 'الشروق', _prayerTimes.sunrise, Icons.wb_sunny_outlined),
      (Prayer.dhuhr, 'الظهر', _prayerTimes.dhuhr, Icons.light_mode_rounded),
      (Prayer.asr, 'العصر', _prayerTimes.asr, Icons.wb_cloudy_outlined),
      (Prayer.maghrib, 'المغرب', _prayerTimes.maghrib, Icons.nights_stay_outlined),
      (Prayer.isha, 'العشاء', _prayerTimes.isha, Icons.bedtime_rounded),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('سِراج اليوم'),
        actions: [
          IconButton(
            tooltip: 'بوصلة القبلة',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const QiblaScreen()),
              );
            },
            icon: const Icon(Icons.explore_outlined),
          ),
          IconButton(
            tooltip: 'التنبيهات',
            onPressed: _showNotificationsSheet,
            icon: Icon(
              (_prayerNotifsEnabled || _adhkarNotifsEnabled)
                  ? Icons.notifications_active_rounded
                  : Icons.notifications_none_rounded,
            ),
          ),
          IconButton(
            tooltip: 'تحديد موقعي الحالي (GPS)',
            onPressed: () {
              setState(() => _loadingLocation = true);
              _resolveLocation();
            },
            icon: _loadingLocation
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.cream,
                    ),
                  )
                : const Icon(Icons.my_location_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.emerald, Color(0xFF0A3629)],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined,
                        color: AppColors.gold, size: 18),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        _locationLabel,
                        style: const TextStyle(
                          color: AppColors.cream,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    TextButton.icon(
                      onPressed: _openCityPicker,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.gold,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        minimumSize: const Size(0, 32),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      icon: const Icon(Icons.edit_location_alt_outlined,
                          size: 16),
                      label: const Text(
                        'تغيير المدينة',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  hijriText,
                  style: TextStyle(
                    color: AppColors.cream.withOpacity(0.85),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.gold.withOpacity(0.35),
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'الصلاة القادمة: ${_prayerName(_nextPrayer)}',
                        style: const TextStyle(
                          color: AppColors.gold,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _formatDuration(_remaining),
                        style: const TextStyle(
                          color: AppColors.cream,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          ...prayers.map((item) {
            final isNext = item.$1 == _nextPrayer;
            return Card(
              elevation: isNext ? 2 : 0,
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                  color: isNext
                      ? AppColors.emerald
                      : Colors.grey.withOpacity(0.2),
                  width: isNext ? 1.5 : 1,
                ),
              ),
              child: ListTile(
                leading: Icon(
                  item.$4,
                  color: isNext ? AppColors.emerald : AppColors.gold,
                ),
                title: Text(
                  item.$2,
                  style: TextStyle(
                    fontWeight: isNext ? FontWeight.bold : FontWeight.w500,
                    fontSize: 16,
                  ),
                ),
                trailing: Text(
                  _formatTime(item.$3),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: isNext ? AppColors.emerald : null,
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
