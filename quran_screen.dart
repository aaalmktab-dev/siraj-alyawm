import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_theme.dart';

/// شاشة القصص.
///
/// كانت هذه شاشة المصحف، وقد أُخرج نص القرآن من التطبيق. ستحمل هذه الشاشة
/// قصص الأنبياء والصحابة نصوصاً وفيديوهات في تحديث قادم، وهذا مكانها الآن.
class QuranScreen extends StatelessWidget {
  const QuranScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        title: const Text('قصص الأنبياء والصحابة'),
      ),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[AppColors.emerald, AppColors.darkBackground],
            stops: <double>[0.0, 0.85],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const _StoriesOrnament(),
                const SizedBox(height: 26),
                Container(
                  width: 46,
                  height: 1.4,
                  color: AppColors.gold.withOpacity(0.55),
                ),
                const SizedBox(height: 26),
                const Text(
                  'انتظر التحديث القادم ستجد قصص الأنبياء والصحابة هنا إن شاء الله',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.gold,
                    fontSize: 19,
                    height: 1.9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'نصوص وفيديوهات، قريبًا إن شاء الله',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.cream.withOpacity(0.62),
                    fontSize: 13,
                    height: 1.7,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// زخرفة هادئة من هوية التطبيق: هلال ذهبي داخل حلقة على خلفية زمردية.
class _StoriesOrnament extends StatelessWidget {
  const _StoriesOrnament();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 104,
      height: 104,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.darkSurface.withOpacity(0.55),
        border: Border.all(
          color: AppColors.gold.withOpacity(0.45),
          width: 1.4,
        ),
      ),
      child: const Icon(
        Icons.nightlight_round,
        color: AppColors.gold,
        size: 40,
      ),
    );
  }
}

/// علامة قراءة محفوظة (أكثر من علامة واحدة مسموح).
class _Bookmark {
  final int surah;
  final String surahName;
  final int ayah;

  const _Bookmark({
    required this.surah,
    required this.surahName,
    required this.ayah,
  });

  Map<String, dynamic> toJson() => {
        'surah': surah,
        'name': surahName,
        'ayah': ayah,
      };

  factory _Bookmark.fromJson(Map<String, dynamic> json) => _Bookmark(
        surah: (json['surah'] as num?)?.toInt() ?? 1,
        surahName: (json['name'] as String?) ?? '',
        ayah: (json['ayah'] as num?)?.toInt() ?? 1,
      );
}

/// تخزين العلامات المحفوظة في SharedPreferences (قائمة واحدة).
class _BookmarkStore {
  static const String _key = 'bookmarks_v1';
  static const int _max = 30;

  static Future<List<_Bookmark>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final list = <_Bookmark>[];
    final raw = prefs.getString(_key);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = json.decode(raw);
        if (decoded is List) {
          for (final item in decoded) {
            if (item is Map<String, dynamic>) {
              list.add(_Bookmark.fromJson(item));
            } else if (item is Map) {
              list.add(_Bookmark.fromJson(Map<String, dynamic>.from(item)));
            }
          }
        }
      } catch (_) {
        // ملف قديم تالف: نبدأ بقائمة فارغة
      }
    }
    return list;
  }

  static Future<void> save(List<_Bookmark> bookmarks) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      json.encode(bookmarks.map((b) => b.toJson()).toList()),
    );
  }

  /// يضيف علامة جديدة، ويرفع المكررة (نفس السورة والآية) إلى الأعلى.
  static Future<List<_Bookmark>> add(_Bookmark bookmark) async {
    final list = await load();
    list.removeWhere(
      (b) => b.surah == bookmark.surah && b.ayah == bookmark.ayah,
    );
    list.insert(0, bookmark);
    while (list.length > _max) {
      list.removeLast();
    }
    await save(list);
    return list;
  }

  static Future<List<_Bookmark>> remove(_Bookmark bookmark) async {
    final list = await load();
    list.removeWhere(
      (b) => b.surah == bookmark.surah && b.ayah == bookmark.ayah,
    );
    await save(list);
    return list;
  }
}
