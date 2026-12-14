import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:adhan/adhan.dart';
import '../../core/data/egypt_locations.dart';
import '../../core/services/notification_service.dart';
import '../../core/theme/app_theme.dart';

class AdhkarScreen extends StatefulWidget {
  const AdhkarScreen({super.key});

  @override
  State<AdhkarScreen> createState() => _AdhkarScreenState();
}

class _AdhkarScreenState extends State<AdhkarScreen>
    with WidgetsBindingObserver {
  Map<String, List<_DhikrItem>> _categories = {};
  String _selectedCategory = 'أذكار الصباح';
  bool _loading = true;

  int _tasbihCount = 0;
  String _selectedTasbih = 'سبحان الله';

  // مفاتيح حفظ العدّادات حتى لا تُصفَّر عند إغلاق الشاشة أو التطبيق
  static const String _keyRemaining = 'adhkar_remaining_v2';
  static const String _keyTasbihCount = 'tasbih_count_v1';
  static const String _keyTasbihSelected = 'tasbih_selected_v1';

  // اليوم المحلي (سنة-شهر-يوم) الذي تنتمي إليه حالة الإنجاز لكل قائمة أذكار،
  // فإذا تغيّر اليوم المحلي عُدّت القائمة جديدة وبدأت من أولها.
  final Map<String, String> _categoryDay = {};

  // أذكار ما بعد الصلاة تتبع نافذة الصلاة الحالية لا منتصف الليل،
  // ويبقى مفتاحها على تاريخ اليوم إن تعذّر حساب المواقيت.
  static const String _postPrayerCategory = 'أذكار بعد الصلاة';
  static const String _morningCategory = 'أذكار الصباح';
  static const String _eveningCategory = 'أذكار المساء';
  double? _lat;
  double? _lng;
  // آخر قسم اقترحه الوقت، حتى لا يُلغى اختيار المستخدم اليدوي قبل النافذة التالية.
  String? _lastAutoCategory;
  final List<String> _tasbihOptions = const [
    'سبحان الله',
    'الحمد لله',
    'الله أكبر',
    'لا إله إلا الله',
    'أستغفر الله',
    'اللهم صلّ على محمد',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadAdhkar();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // العودة إلى التطبيق بعد منتصف الليل: تُصفَّر قوائم اليوم السابق
    if (state == AppLifecycleState.resumed) _refreshForNewDay();
  }

  String _todayKey() {
    final now = DateTime.now();
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '${now.year}-$m-$d';
  }

  String _dateKeyOf(DateTime d) {
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$m-$day';
  }

  PrayerTimes _prayerTimesFor(DateTime day, double lat, double lng) {
    return PrayerTimes(
      Coordinates(lat, lng),
      DateComponents.from(day),
      CalculationMethod.egyptian.getParameters(),
    );
  }

  String _prayerKeyName(Prayer p) {
    if (p == Prayer.fajr) return 'fajr';
    if (p == Prayer.dhuhr) return 'dhuhr';
    if (p == Prayer.asr) return 'asr';
    if (p == Prayer.maghrib) return 'maghrib';
    if (p == Prayer.isha) return 'isha';
    return 'none';
  }

  PrayerTimes? _timesFor(DateTime day) {
    final lat = _lat;
    final lng = _lng;
    if (lat == null || lng == null) return null;
    try {
      return _prayerTimesFor(day, lat, lng);
    } catch (_) {
      return null;
    }
  }

  /// مفتاح نافذة الصلاة الحالية مثل 2026-12-14:asr، من وقت الصلاة إلى وقت
  /// الصلاة التالية. يُرجع null إن لم تكن هناك مدينة محفوظة أو تعذّر الحساب.
  String? _currentPrayerWindowKey() {
    final now = DateTime.now();
    final today = _timesFor(now);
    if (today == null) return null;
    try {
      const prayers = <Prayer>[
        Prayer.fajr,
        Prayer.dhuhr,
        Prayer.asr,
        Prayer.maghrib,
        Prayer.isha,
      ];
      Prayer? lastPrayer;
      DateTime? lastTime;
      for (final p in prayers) {
        final t = today.timeForPrayer(p);
        if (t != null && !t.isAfter(now)) {
          lastPrayer = p;
          lastTime = t;
        }
      }
      if (lastPrayer == null || lastTime == null) {
        // قبل فجر اليوم: ما زلنا في نافذة عشاء أمس.
        final yesterday = _timesFor(now.subtract(const Duration(days: 1)));
        final isha = yesterday?.timeForPrayer(Prayer.isha);
        if (isha == null) return null;
        return '${_dateKeyOf(isha)}:isha';
      }
      return '${_dateKeyOf(lastTime)}:${_prayerKeyName(lastPrayer)}';
    } catch (_) {
      return null;
    }
  }

  /// مفتاح نافذة الصباح: فجر اليوم، أو فجر أمس قبل الفجر.
  String? _morningWindowKey() {
    final now = DateTime.now();
    final today = _timesFor(now);
    if (today == null) return null;
    try {
      if (!now.isBefore(today.fajr)) return '${_dateKeyOf(today.fajr)}:fajr';
      final yesterday = _timesFor(now.subtract(const Duration(days: 1)));
      if (yesterday == null) return null;
      return '${_dateKeyOf(yesterday.fajr)}:fajr';
    } catch (_) {
      return null;
    }
  }

  /// مفتاح نافذة المساء: عصر اليوم، أو عصر أمس قبل العصر.
  String? _eveningWindowKey() {
    final now = DateTime.now();
    final today = _timesFor(now);
    if (today == null) return null;
    try {
      if (!now.isBefore(today.asr)) return '${_dateKeyOf(today.asr)}:asr';
      final yesterday = _timesFor(now.subtract(const Duration(days: 1)));
      if (yesterday == null) return null;
      return '${_dateKeyOf(yesterday.asr)}:asr';
    } catch (_) {
      return null;
    }
  }

  /// المفتاح المتوقّع لكل قائمة: الصباح تتبع الفجر، والمساء تتبع العصر، وما بعد
  /// الصلاة يتبع نافذة الصلاة الحالية، والبقية تتبع اليوم المحلي. وكلها ترجع
  /// إلى اليوم المحلي إذا تعذّر حساب المواقيت.
  String _expectedKeyFor(String category) {
    String? key;
    if (category == _morningCategory) key = _morningWindowKey();
    if (category == _eveningCategory) key = _eveningWindowKey();
    if (category == _postPrayerCategory) key = _currentPrayerWindowKey();
    return key ?? _todayKey();
  }

  /// القسم الذي يقترحه الوقت الحالي، أو null إن لم تكن هناك نافذة واضحة.
  /// الصباح: من الفجر إلى الشروق. المساء: من العصر إلى الفجر.
  /// وما بعد الصلاة: أول ٤٥ دقيقة بعد كل صلاة.
  String? _autoCategoryForNow() {
    final now = DateTime.now();
    final today = _timesFor(now);
    if (today == null) return null;
    try {
      const postPrayerWindow = NotificationService.postPrayerAdhkarDelay;
      for (final t in <DateTime>[
        today.fajr,
        today.dhuhr,
        today.asr,
        today.maghrib,
        today.isha,
      ]) {
        if (!now.isBefore(t) && now.isBefore(t.add(postPrayerWindow))) {
          return _postPrayerCategory;
        }
      }
      if (!now.isBefore(today.fajr) && now.isBefore(today.sunrise)) {
        return _morningCategory;
      }
      if (!now.isBefore(today.asr) || now.isBefore(today.fajr)) {
        return _eveningCategory;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  // يُصفّر كل قائمة تنتمي إلى يوم سابق، ويُرجع true إذا جرى تصفير
  bool _resetStaleCategories() {
    var changed = false;
    for (final entry in _categories.entries) {
      final expected = _expectedKeyFor(entry.key);
      if (_categoryDay[entry.key] == expected) continue;
      for (final item in entry.value) {
        item.remaining = item.total;
      }
      _categoryDay[entry.key] = expected;
      changed = true;
    }
    return changed;
  }

  void _refreshForNewDay() {
    if (!mounted || _loading) return;
    var changed = _resetStaleCategories();
    final auto = _autoCategoryForNow();
    if (auto != null && auto != _lastAutoCategory) {
      // بدأت نافذة جديدة: نعرض قسمها. الاختيار اليدوي يبقى حتى النافذة التالية.
      _lastAutoCategory = auto;
      if (_categories.containsKey(auto) && _selectedCategory != auto) {
        _selectedCategory = auto;
        changed = true;
      }
    }
    if (changed) {
      setState(() {});
      _saveRemaining();
    }
  }

  Future<void> _loadAdhkar() async {
    final prefs = await SharedPreferences.getInstance();
    try {
      // المدينة المحفوظة فقط، بدون أي طلب موقع من هذه الشاشة.
      try {
        final savedLocation = await LocationStore.load();
        _lat = savedLocation?.latitude;
        _lng = savedLocation?.longitude;
      } catch (_) {}
      final raw = await rootBundle.loadString('assets/data/adhkar_and_duas.json');
      final decoded = json.decode(raw) as Map<String, dynamic>;
      final parsed = <String, List<_DhikrItem>>{};
      for (final entry in decoded.entries) {
        final list = (entry.value as List<dynamic>).map((item) {
          final m = item as Map<String, dynamic>;
          return _DhikrItem(
            title: m['title'] as String,
            text: m['text'] as String,
            target: m['count'] as int,
          );
        }).toList();
        parsed[entry.key] = list;
      }
      // استرجاع ما تبقّى من كل ذكر كما تركه المستخدم آخر مرة،
      // لكن فقط إذا كان محفوظاً من اليوم المحلي نفسه؛ وإلا تبدأ القائمة جديدة
      final saved = _decodeRemaining(prefs.getString(_keyRemaining));
      for (final entry in parsed.entries) {
        final expected = _expectedKeyFor(entry.key);
        _categoryDay[entry.key] = expected;
        final savedEntry = saved[entry.key];
        if (savedEntry == null || savedEntry.date != expected) continue;
        final savedList = savedEntry.remaining;
        for (var i = 0; i < entry.value.length && i < savedList.length; i++) {
          final item = entry.value[i];
          final value = savedList[i];
          item.remaining =
              value < 0 ? 0 : (value > item.total ? item.total : value);
        }
      }
      if (mounted) {
        setState(() {
          _categories = parsed;
          final auto = _autoCategoryForNow();
          if (auto != null && parsed.containsKey(auto)) {
            _selectedCategory = auto;
            _lastAutoCategory = auto;
          }
          if (parsed.isNotEmpty && !parsed.containsKey(_selectedCategory)) {
            _selectedCategory = parsed.keys.first;
          }
          _tasbihCount = prefs.getInt(_keyTasbihCount) ?? 0;
          final tasbih = prefs.getString(_keyTasbihSelected);
          if (tasbih != null && _tasbihOptions.contains(tasbih)) {
            _selectedTasbih = tasbih;
          }
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Map<String, _SavedAdhkar> _decodeRemaining(String? raw) {
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = json.decode(raw);
      final result = <String, _SavedAdhkar>{};
      if (decoded is Map) {
        decoded.forEach((key, value) {
          if (value is Map &&
              value['date'] is String &&
              value['remaining'] is List) {
            result[key.toString()] = _SavedAdhkar(
              date: value['date'] as String,
              remaining: (value['remaining'] as List)
                  .map((e) => e is num ? e.toInt() : 0)
                  .toList(),
            );
          }
        });
      }
      return result;
    } catch (_) {
      return {};
    }
  }

  Future<void> _saveRemaining() async {
    // لا تُحفظ حالة يوم سابق موسومةً باليوم الحالي
    _resetStaleCategories();
    final prefs = await SharedPreferences.getInstance();
    final data = <String, dynamic>{
      for (final entry in _categories.entries)
        entry.key: <String, dynamic>{
          'date': _categoryDay[entry.key] ?? _expectedKeyFor(entry.key),
          'remaining': entry.value.map((e) => e.remaining).toList(),
        },
    };
    await prefs.setString(_keyRemaining, json.encode(data));
  }

  Future<void> _saveTasbihCount() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyTasbihCount, _tasbihCount);
  }

  Future<void> _saveTasbihSelected(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyTasbihSelected, value);
  }

  @override
  Widget build(BuildContext context) {
    // فحص تغيّر اليوم عند إعادة بناء الشاشة (مثل التنقل بين التبويبات)
    WidgetsBinding.instance.addPostFrameCallback((_) => _refreshForNewDay());
    final currentItems = _categories[_selectedCategory] ?? [];

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('الأذكار والأدعية والسبحة'),
          bottom: const TabBar(
            indicatorColor: AppColors.gold,
            labelColor: AppColors.cream,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(text: 'الأذكار والأدعية'),
              Tab(text: 'السبحة الإلكترونية'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _loading
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.emerald))
                : Column(
                    children: [
                      SizedBox(
                        height: 54,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          children: _categories.keys.map((cat) {
                            final selected = cat == _selectedCategory;
                            return Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: ChoiceChip(
                                label: Text(cat),
                                selected: selected,
                                selectedColor: AppColors.emerald,
                                labelStyle: TextStyle(
                                  color: selected ? AppColors.cream : null,
                                  fontWeight: FontWeight.w600,
                                ),
                                onSelected: (_) {
                                  setState(() => _selectedCategory = cat);
                                },
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                          itemCount: currentItems.length,
                          itemBuilder: (context, index) {
                            final item = currentItems[index];
                            final done = item.remaining == 0;
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                                side: BorderSide(
                                  color: done
                                      ? AppColors.emerald
                                      : Colors.grey.withOpacity(0.2),
                                ),
                              ),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: () {
                                  if (_resetStaleCategories()) setState(() {});
                                  if (item.remaining > 0) {
                                    setState(() => item.remaining--);
                                    _saveRemaining();
                                  }
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              item.title,
                                              style: const TextStyle(
                                                color: AppColors.gold,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 13.5,
                                              ),
                                            ),
                                          ),
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              IconButton(
                                                tooltip: 'مشاركة',
                                                icon: const Icon(
                                                  Icons.share_outlined,
                                                  size: 20,
                                                  color: AppColors.gold,
                                                ),
                                                onPressed: () {
                                                  Share.share(
                                                    '${item.title}:\n${item.text}\n\n— تطبيق سِراج اليوم',
                                                  );
                                                },
                                              ),
                                              Chip(
                                                backgroundColor: done
                                                    ? AppColors.emerald
                                                    : AppColors.emerald
                                                        .withOpacity(0.12),
                                                label: Text(
                                                  done
                                                      ? 'تم'
                                                      : '${item.remaining}',
                                                  style: TextStyle(
                                                    color: done
                                                        ? AppColors.cream
                                                        : AppColors.emerald,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        item.text,
                                        style: const TextStyle(
                                            fontSize: 17, height: 1.75),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: _tasbihOptions.map((option) {
                      final selected = option == _selectedTasbih;
                      return ChoiceChip(
                        label: Text(option),
                        selected: selected,
                        selectedColor: AppColors.emerald,
                        labelStyle: TextStyle(
                          color: selected ? AppColors.cream : null,
                        ),
                        onSelected: (_) {
                          setState(() => _selectedTasbih = option);
                          _saveTasbihSelected(option);
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 36),
                  GestureDetector(
                    onTap: () {
                      setState(() => _tasbihCount++);
                      _saveTasbihCount();
                    },
                    child: Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.emerald,
                        border: Border.all(color: AppColors.gold, width: 4),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.emerald.withOpacity(0.25),
                            blurRadius: 16,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$_tasbihCount',
                            style: const TextStyle(
                              color: AppColors.cream,
                              fontSize: 44,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _selectedTasbih,
                            style: const TextStyle(
                              color: AppColors.gold,
                              fontSize: 15,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  TextButton.icon(
                    onPressed: () {
                      setState(() => _tasbihCount = 0);
                      _saveTasbihCount();
                    },
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('تصفير العداد'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DhikrItem {
  final String title;
  final String text;
  final int total;
  int remaining;

  _DhikrItem({
    required this.title,
    required this.text,
    required int target,
  })  : total = target,
        remaining = target;
}

/// ما حُفظ لذكر واحد: عدّاداته المتبقية واليوم المحلي الذي تنتمي إليه.
class _SavedAdhkar {
  final String date;
  final List<int> remaining;

  _SavedAdhkar({required this.date, required this.remaining});
}
