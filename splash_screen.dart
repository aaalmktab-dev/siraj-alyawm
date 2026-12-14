import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import '../../core/theme/app_theme.dart';

class SplashScreen extends StatefulWidget {
  final Widget nextScreen;

  const SplashScreen({super.key, required this.nextScreen});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const List<String> _fallbackDuas = [
    'اللَّهُمَّ بَارِكْ لَنَا فِي يَوْمِنَا هَذَا',
    'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، سُبْحَانَ اللَّهِ الْعَظِيمِ',
    'رَبِّ اشْرَحْ لِي صَدْرِي وَيَسِّرْ لِي أَمْرِي',
    'اللَّهُمَّ أَعِنِّي عَلَى ذِكْرِكَ وَشُكْرِكَ وَحُسْنِ عِبَادَتِكَ',
  ];

  String _currentDua = _fallbackDuas.first;
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();
    _loadRandomDua();
    _navigationTimer = Timer(const Duration(seconds: 3), _goToNext);
  }

  Future<void> _loadRandomDua() async {
    try {
      final rawJson =
          await rootBundle.loadString('assets/data/welcome_duas.json');
      final decoded = json.decode(rawJson);
      // الملف مصفوفة من نصوص عادية، وندعم أيضاً صيغة الكائنات {text: ...}
      // حتى لا تفشل القراءة وتظهر الأذكار الاحتياطية فقط.
      final duas = <String>[];
      if (decoded is List) {
        for (final item in decoded) {
          if (item is String && item.trim().isNotEmpty) {
            duas.add(item.trim());
          } else if (item is Map && item['text'] is String) {
            final text = (item['text'] as String).trim();
            if (text.isNotEmpty) duas.add(text);
          }
        }
      }
      if (duas.isNotEmpty && mounted) {
        setState(() {
          _currentDua = duas[Random().nextInt(duas.length)];
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _currentDua = _fallbackDuas[Random().nextInt(_fallbackDuas.length)];
        });
      }
    }
  }

  void _goToNext() {
    _navigationTimer?.cancel();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => widget.nextScreen),
    );
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.emerald,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/bg_emerald_geometric.jpg',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(color: AppColors.emerald),
          ),
          Container(
            color: AppColors.emerald.withOpacity(0.35),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
              child: Column(
                children: [
                  const Spacer(flex: 2),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: Image.asset(
                      'assets/icon/app_icon.jpg',
                      width: 112,
                      height: 112,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.nights_stay_rounded,
                        size: 88,
                        color: AppColors.gold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'سِراج اليوم',
                    style: TextStyle(
                      color: AppColors.gold,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    _currentDua,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.cream,
                      fontSize: 22,
                      height: 1.7,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(flex: 3),
                  TextButton(
                    onPressed: _goToNext,
                    child: const Text(
                      'تخطي',
                      style: TextStyle(
                        color: AppColors.gold,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}