import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/theme/app_theme.dart';

class AdhkarScreen extends StatefulWidget {
  const AdhkarScreen({super.key});

  @override
  State<AdhkarScreen> createState() => _AdhkarScreenState();
}

class _AdhkarScreenState extends State<AdhkarScreen> {
  final List<_DhikrItem> _adhkar = [
    _DhikrItem(
      title: 'أذكار الصباح والمساء',
      text: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
      target: 100,
    ),
    _DhikrItem(
      title: 'سيد الاستغفار',
      text:
          'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ',
      target: 1,
    ),
    _DhikrItem(
      title: 'التهليل',
      text:
          'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
      target: 10,
    ),
    _DhikrItem(
      title: 'الحوقلة',
      text: 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
      target: 33,
    ),
  ];

  int _tasbihCount = 0;
  String _selectedTasbih = 'سبحان الله';
  final List<String> _tasbihOptions = [
    'سبحان الله',
    'الحمد لله',
    'الله أكبر',
    'لا إله إلا الله',
    'أستغفر الله',
  ];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('الأذكار والسبحة'),
          bottom: const TabBar(
            indicatorColor: AppColors.gold,
            labelColor: AppColors.cream,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(text: 'الأذكار اليومية'),
              Tab(text: 'السبحة الإلكترونية'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _adhkar.length,
              itemBuilder: (context, index) {
                final item = _adhkar[index];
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
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                item.title,
                                style: const TextStyle(
                                  color: AppColors.gold,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    tooltip: 'مشاركة الذكر',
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
                                        : AppColors.emerald.withOpacity(0.12),
                                    label: Text(
                                      done ? 'تم' : '${item.remaining}',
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
                            style: const TextStyle(fontSize: 17, height: 1.7),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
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
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 36),
                  GestureDetector(
                    onTap: () => setState(() => _tasbihCount++),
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
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  TextButton.icon(
                    onPressed: () => setState(() => _tasbihCount = 0),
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
  int remaining;

  _DhikrItem({
    required this.title,
    required this.text,
    required int target,
  }) : remaining = target;
}
