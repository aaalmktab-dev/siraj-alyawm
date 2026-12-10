import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_theme.dart';

class HabitTrackerScreen extends StatefulWidget {
  const HabitTrackerScreen({super.key});

  @override
  State<HabitTrackerScreen> createState() => _HabitTrackerScreenState();
}

class _HabitTrackerScreenState extends State<HabitTrackerScreen> {
  final List<_HabitDef> _habits = const [
    _HabitDef('fajr', 'صلاة الفجر', Icons.wb_twilight_rounded),
    _HabitDef('dhuhr', 'صلاة الظهر', Icons.light_mode_rounded),
    _HabitDef('asr', 'صلاة العصر', Icons.wb_cloudy_outlined),
    _HabitDef('maghrib', 'صلاة المغرب', Icons.nights_stay_outlined),
    _HabitDef('isha', 'صلاة العشاء', Icons.bedtime_rounded),
    _HabitDef('adhkar_am', 'أذكار الصباح', Icons.wb_sunny_outlined),
    _HabitDef('adhkar_pm', 'أذكار المساء', Icons.dark_mode_outlined),
    _HabitDef('quran_wird', 'ورد القرآن اليومي', Icons.menu_book_rounded),
    _HabitDef('duha_witr', 'صلاة الضحى أو الوتر', Icons.auto_awesome_rounded),
    _HabitDef('charity', 'صدقة أو استغفار يومي', Icons.favorite_outline_rounded),
  ];

  Map<String, bool> _completed = {};
  int _streakDays = 0;

  String get _todayKey {
    final now = DateTime.now();
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return 'habits_${now.year}-$m-$d';
  }

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_todayKey);
    final Map<String, bool> map = {};
    if (raw != null) {
      final decoded = json.decode(raw) as Map<String, dynamic>;
      for (final e in decoded.entries) {
        map[e.key] = e.value == true;
      }
    }

    // حساب سلسلة الأيام المتواصلة التي أنجز فيها المستخدم 5 عبادات على الأقل
    int streak = 0;
    final today = DateTime.now();
    for (int i = 0; i < 60; i++) {
      final day = today.subtract(Duration(days: i));
      final m = day.month.toString().padLeft(2, '0');
      final d = day.day.toString().padLeft(2, '0');
      final key = 'habits_${day.year}-$m-$d';
      final dayRaw = prefs.getString(key);
      if (dayRaw == null) {
        if (i == 0) continue; // اليوم لم يكتمل بعد
        break;
      }
      final dayMap = json.decode(dayRaw) as Map<String, dynamic>;
      final count = dayMap.values.where((v) => v == true).length;
      if (count >= 5) {
        streak++;
      } else {
        if (i == 0) continue;
        break;
      }
    }

    if (mounted) {
      setState(() {
        _completed = map;
        _streakDays = streak;
      });
    }
  }

  Future<void> _toggle(String id) async {
    setState(() {
      _completed[id] = !(_completed[id] ?? false);
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_todayKey, json.encode(_completed));
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    final doneCount = _habits.where((h) => _completed[h.id] == true).length;
    final progress = doneCount / _habits.length;

    return Scaffold(
      appBar: AppBar(title: const Text('متابع العبادات اليومية')),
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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'إنجاز اليوم: $doneCount من ${_habits.length}',
                      style: const TextStyle(
                        color: AppColors.cream,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.gold.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.gold),
                      ),
                      child: Text(
                        'السلسلة: $_streakDays يوم',
                        style: const TextStyle(
                          color: AppColors.gold,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 10,
                    backgroundColor: Colors.white24,
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(AppColors.gold),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  progress == 1.0
                      ? 'ما شاء الله! أتممت جميع عبادات اليوم'
                      : '«أحب الأعمال إلى الله أدومها وإن قل»',
                  style: TextStyle(
                    color: AppColors.cream.withOpacity(0.85),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ..._habits.map((habit) {
            final checked = _completed[habit.id] == true;
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                  color: checked
                      ? AppColors.emerald
                      : Colors.grey.withOpacity(0.2),
                ),
              ),
              child: CheckboxListTile(
                value: checked,
                activeColor: AppColors.emerald,
                secondary: Icon(
                  habit.icon,
                  color: checked ? AppColors.emerald : AppColors.gold,
                ),
                title: Text(
                  habit.title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    decoration: checked ? TextDecoration.lineThrough : null,
                  ),
                ),
                onChanged: (_) => _toggle(habit.id),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _HabitDef {
  final String id;
  final String title;
  final IconData icon;

  const _HabitDef(this.id, this.title, this.icon);
}
