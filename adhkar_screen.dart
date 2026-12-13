import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_theme.dart';

class AdhkarScreen extends StatefulWidget {
  const AdhkarScreen({super.key});

  @override
  State<AdhkarScreen> createState() => _AdhkarScreenState();
}

class _AdhkarScreenState extends State<AdhkarScreen> {
  Map<String, List<_DhikrItem>> _categories = {};
  String _selectedCategory = 'أذكار الصباح';
  bool _loading = true;

  int _tasbihCount = 0;
  String _selectedTasbih = 'سبحان الله';

  // مفاتيح حفظ العدّادات حتى لا تُصفَّر عند إغلاق الشاشة أو التطبيق
  static const String _keyRemaining = 'adhkar_remaining_v1';
  static const String _keyTasbihCount = 'tasbih_count_v1';
  static const String _keyTasbihSelected = 'tasbih_selected_v1';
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
    _loadAdhkar();
  }

  Future<void> _loadAdhkar() async {
    final prefs = await SharedPreferences.getInstance();
    try {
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
      // استرجاع ما تبقّى من كل ذكر كما تركه المستخدم آخر مرة
      final saved = _decodeRemaining(prefs.getString(_keyRemaining));
      for (final entry in parsed.entries) {
        final savedList = saved[entry.key];
        if (savedList == null) continue;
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

  Map<String, List<int>> _decodeRemaining(String? raw) {
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = json.decode(raw);
      final result = <String, List<int>>{};
      if (decoded is Map) {
        decoded.forEach((key, value) {
          if (value is List) {
            result[key.toString()] =
                value.map((e) => e is num ? e.toInt() : 0).toList();
          }
        });
      }
      return result;
    } catch (_) {
      return {};
    }
  }

  Future<void> _saveRemaining() async {
    final prefs = await SharedPreferences.getInstance();
    final data = <String, List<int>>{
      for (final entry in _categories.entries)
        entry.key: entry.value.map((e) => e.remaining).toList(),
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