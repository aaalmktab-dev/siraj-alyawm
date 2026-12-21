import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_theme.dart';

class QuranScreen extends StatefulWidget {
  const QuranScreen({super.key});

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> {
  String _searchQuery = '';
  List<_Bookmark> _bookmarks = const [];

  @override
  void initState() {
    super.initState();
    _loadBookmarks();
  }

  Future<void> _loadBookmarks() async {
    final list = await _BookmarkStore.load();
    if (!mounted) return;
    setState(() => _bookmarks = list);
  }

  Future<void> _openSurah(int number) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SurahReaderScreen(
          surahNumber: number,
          surahName: _surahs[number - 1].name,
        ),
      ),
    );
    _loadBookmarks();
  }

  /// قائمة كل العلامات المحفوظة مع إمكانية الحذف.
  void _showBookmarksSheet() {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final items = _bookmarks;
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'العلامات المحفوظة',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  if (items.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('لا توجد علامات محفوظة'),
                    )
                  else
                    Flexible(
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final bm = items[index];
                          return ListTile(
                            leading: const Icon(Icons.bookmark_rounded,
                                color: AppColors.gold),
                            title: Text('سورة ${bm.surahName}'),
                            subtitle: Text('الآية ${bm.ayah}'),
                            trailing: IconButton(
                              tooltip: 'حذف العلامة',
                              icon: const Icon(Icons.delete_outline_rounded),
                              onPressed: () async {
                                final updated =
                                    await _BookmarkStore.remove(bm);
                                if (!mounted) return;
                                setState(() => _bookmarks = updated);
                                setSheetState(() {});
                              },
                            ),
                            onTap: () {
                              Navigator.pop(ctx);
                              _openSurah(bm.surah);
                            },
                          );
                        },
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _surahs.where((s) {
      if (_searchQuery.trim().isEmpty) return true;
      return s.name.contains(_searchQuery.trim()) ||
          '${s.number}' == _searchQuery.trim();
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('القرآن الكريم'),
      ),
      body: Column(
        children: [
          if (_bookmarks.isNotEmpty)
            Container(
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              decoration: BoxDecoration(
                color: AppColors.emerald,
                borderRadius: BorderRadius.circular(14),
              ),
              child: ListTile(
                leading: const Icon(Icons.bookmark_rounded,
                    color: AppColors.gold),
                title: Text(
                  'متابعة القراءة: سورة ${_bookmarks.first.surahName}',
                  style: const TextStyle(
                    color: AppColors.cream,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  _bookmarks.length > 1
                      ? 'الآية ${_bookmarks.first.ayah} • ${_bookmarks.length} علامات محفوظة'
                      : 'الآية ${_bookmarks.first.ayah}',
                  style: TextStyle(color: AppColors.cream.withOpacity(0.85)),
                ),
                trailing: IconButton(
                  tooltip: 'كل العلامات المحفوظة',
                  onPressed: _showBookmarksSheet,
                  icon: const Icon(Icons.list_rounded, color: AppColors.gold),
                ),
                onTap: () => _openSurah(_bookmarks.first.surah),
              ),
            ),
          Container(
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.emerald.withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.gold.withOpacity(0.4)),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _QuranStat(label: 'السور', value: '114'),
                _QuranStat(label: 'الآيات', value: '6236'),
                _QuranStat(label: 'مكية', value: '86'),
                _QuranStat(label: 'مدنية', value: '28'),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'ابحث باسم السورة أو رقمها...',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (val) => setState(() => _searchQuery = val),
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              itemCount: filtered.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final surah = filtered[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.emerald.withOpacity(0.12),
                    child: Text(
                      '${surah.number}',
                      style: const TextStyle(
                        color: AppColors.emerald,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    'سورة ${surah.name}',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text('${surah.type} • ${surah.ayahCount} آية'),
                  trailing: const Icon(Icons.menu_book_outlined,
                      color: AppColors.gold),
                  onTap: () => _openSurah(surah.number),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class SurahReaderScreen extends StatefulWidget {
  final int surahNumber;
  final String surahName;

  const SurahReaderScreen({
    super.key,
    required this.surahNumber,
    required this.surahName,
  });

  @override
  State<SurahReaderScreen> createState() => _SurahReaderScreenState();
}

class _SurahReaderScreenState extends State<SurahReaderScreen> {
  List<_AyahData> _ayahs = [];
  bool _loading = true;
  String? _error;
  int _bgModeIndex = 0; // 0: كريمي, 1: ذهبي هادئ, 2: ليلي
  bool _softGoldText = false;
  double _fontSize = 24;

  static const String _keyFontSize = 'reader_font_size';
  static const String _keyBgMode = 'reader_bg_mode';
  static const String _keySoftGold = 'reader_soft_gold_text';

  @override
  void initState() {
    super.initState();
    _loadReaderSettings();
    _loadSurah();
  }

  /// إعدادات القراءة (حجم الخط والخلفية ولون الكلمات) تُحفظ ولا تُفقد.
  Future<void> _loadReaderSettings() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    final size = prefs.getDouble(_keyFontSize) ?? 24.0;
    final bg = prefs.getInt(_keyBgMode) ?? 0;
    setState(() {
      _fontSize = size < 18 ? 18 : (size > 34 ? 34 : size);
      _bgModeIndex = bg < 0 ? 0 : (bg > 2 ? 2 : bg);
      _softGoldText = prefs.getBool(_keySoftGold) ?? false;
    });
  }

  Future<void> _saveReaderSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_keyFontSize, _fontSize);
    await prefs.setInt(_keyBgMode, _bgModeIndex);
    await prefs.setBool(_keySoftGold, _softGoldText);
  }

  Future<void> _loadSurah() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    // النص مضمَّن داخل التطبيق لكل السور، فلا يحتاج فتح السورة اتصالاً بالإنترنت.
    try {
      final raw = await rootBundle.loadString(
        'assets/data/quran/surah_${widget.surahNumber.toString().padLeft(3, '0')}.json',
      );
      final list = _decodeCached(raw);
      if (list.isNotEmpty && mounted) {
        setState(() {
          _ayahs = list;
          _loading = false;
        });
        return;
      }
    } catch (_) {
      // إن تعذّرت قراءة الملف المضمَّن نكمل إلى الاحتياط ثم الشبكة
    }

    // احتياطي داخلي لسورتين قصيرتين
    final fallback = _offlineFallback[widget.surahNumber];
    if (fallback != null && mounted) {
      setState(() {
        _ayahs = fallback;
        _loading = false;
      });
      return;
    }

    try {
      final url = Uri.parse(
        'https://api.alquran.cloud/v1/surah/${widget.surahNumber}/editions/quran-uthmani,ar.muyassar',
      );
      final response = await http.get(url).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        final decoded = json.decode(response.body) as Map<String, dynamic>;
        final data = decoded['data'] as List<dynamic>;
        final uthmaniAyahs = (data[0]['ayahs'] as List<dynamic>);
        final tafsirAyahs = (data[1]['ayahs'] as List<dynamic>);

        final result = <_AyahData>[];
        for (int i = 0; i < uthmaniAyahs.length; i++) {
          result.add(
            _AyahData(
              numberInSurah: uthmaniAyahs[i]['numberInSurah'] as int,
              text: uthmaniAyahs[i]['text'] as String,
              tafsir: tafsirAyahs[i]['text'] as String,
            ),
          );
        }

        if (mounted) {
          setState(() {
            _ayahs = result;
            _loading = false;
          });
        }
      } else {
        throw Exception('HTTP ${response.statusCode}');
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _error =
              'تعذّر تحميل السورة. تأكد من اتصالك بالإنترنت في المرة الأولى لحفظها على جهازك.';
          _loading = false;
        });
      }
    }
  }

  List<_AyahData> _decodeCached(String raw) {
    try {
      final list = json.decode(raw) as List<dynamic>;
      return list
          .map((e) => _AyahData.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _saveBookmark(int ayahNumber) async {
    final updated = await _BookmarkStore.add(
      _Bookmark(
        surah: widget.surahNumber,
        surahName: widget.surahName,
        ayah: ayahNumber,
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'تم حفظ العلامة عند الآية $ayahNumber '
          '(${updated.length} علامات محفوظة)',
        ),
        backgroundColor: AppColors.emerald,
      ),
    );
  }

  void _showTafsir(_AyahData ayah) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'التفسير الميسر — الآية ${ayah.numberInSurah}',
                    style: const TextStyle(
                      color: AppColors.emerald,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'مشاركة الآية',
                        onPressed: () {
                          Share.share(
                            '﴿${ayah.text}﴾ [سورة ${widget.surahName}: ${ayah.numberInSurah}]\n\n— تطبيق سِراج اليوم',
                          );
                        },
                        icon: const Icon(Icons.share_outlined,
                            color: AppColors.gold),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          _saveBookmark(ayah.numberInSurah);
                        },
                        icon: const Icon(Icons.bookmark_add_outlined),
                        label: const Text('حفظ موضع'),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                ayah.tafsir,
                style: const TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 16,
                  height: 1.7,
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = _bgModeIndex == 2
        ? AppColors.darkBackground
        : (_bgModeIndex == 1 ? AppColors.softGoldBackground : AppColors.cream);
    final textColor = _softGoldText
        ? (_bgModeIndex == 2
            ? AppColors.softGoldTextOnDark
            : AppColors.softGoldTextOnLight)
        : (_bgModeIndex == 2 ? AppColors.cream : AppColors.textDark);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text('سورة ${widget.surahName}'),
        actions: [
          IconButton(
            tooltip: 'تصغير الخط',
            onPressed: () {
              if (_fontSize > 18) {
                setState(() => _fontSize -= 2);
                _saveReaderSettings();
              }
            },
            icon: const Icon(Icons.text_decrease_rounded),
          ),
          IconButton(
            tooltip: 'تكبير الخط',
            onPressed: () {
              if (_fontSize < 34) {
                setState(() => _fontSize += 2);
                _saveReaderSettings();
              }
            },
            icon: const Icon(Icons.text_increase_rounded),
          ),
          IconButton(
            tooltip: 'لون الكلمات الذهبي الهادئ',
            onPressed: () {
              setState(() => _softGoldText = !_softGoldText);
              _saveReaderSettings();
            },
            icon: Icon(
              Icons.format_color_text_rounded,
              color: _softGoldText ? AppColors.gold : null,
            ),
          ),
          IconButton(
            tooltip: 'خلفية القراءة (كريمي / ذهبي هادئ / ليلي)',
            onPressed: () {
              setState(() => _bgModeIndex = (_bgModeIndex + 1) % 3);
              _saveReaderSettings();
            },
            icon: Icon(
              _bgModeIndex == 2
                  ? Icons.dark_mode_rounded
                  : (_bgModeIndex == 1
                      ? Icons.wb_sunny_rounded
                      : Icons.light_mode_outlined),
            ),
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (_bgModeIndex == 0)
            Opacity(
              opacity: 0.35,
              child: Image.asset(
                'assets/images/bg_cream_reading.jpg',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          if (_loading)
            const Center(
              child: CircularProgressIndicator(color: AppColors.emerald),
            )
          else if (_error != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: textColor, fontSize: 16),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _loadSurah,
                      child: const Text('إعادة المحاولة'),
                    ),
                  ],
                ),
              ),
            )
          else
            ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (widget.surahNumber != 1 && widget.surahNumber != 9)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: Text(
                      'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Amiri',
                        color: AppColors.gold,
                        fontSize: _fontSize,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ..._ayahs.map((ayah) {
                  return InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => _showTafsir(ayah),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 10, horizontal: 6),
                      child: Text(
                        '${ayah.text} ﴿${ayah.numberInSurah}﴾',
                        textAlign: TextAlign.justify,
                        style: TextStyle(
                          fontFamily: 'Amiri',
                          color: textColor,
                          fontSize: _fontSize,
                          height: 1.9,
                        ),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 12),
                Text(
                  'اضغط على أي آية لعرض التفسير الميسر أو حفظ موضع القراءة',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: textColor.withOpacity(0.6),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
        ],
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
    if (list.isEmpty) {
      // ترحيل العلامة الواحدة القديمة (bookmark_surah/bookmark_ayah) تلقائياً
      final surah = prefs.getInt('bookmark_surah');
      final ayah = prefs.getInt('bookmark_ayah');
      if (surah != null && ayah != null && surah >= 1 && surah <= 114) {
        list.add(
          _Bookmark(
            surah: surah,
            surahName: _surahs[surah - 1].name,
            ayah: ayah,
          ),
        );
        await save(list);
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

class _AyahData {
  final int numberInSurah;
  final String text;
  final String tafsir;

  const _AyahData({
    required this.numberInSurah,
    required this.text,
    required this.tafsir,
  });

  Map<String, dynamic> toJson() => {
        'numberInSurah': numberInSurah,
        'text': text,
        'tafsir': tafsir,
      };

  factory _AyahData.fromJson(Map<String, dynamic> json) => _AyahData(
        numberInSurah: json['numberInSurah'] as int,
        text: json['text'] as String,
        tafsir: json['tafsir'] as String,
      );
}

class _SurahMeta {
  final int number;
  final String name;
  final int ayahCount;
  final String type;

  const _SurahMeta(this.number, this.name, this.ayahCount, this.type);
}

const List<_SurahMeta> _surahs = [
  _SurahMeta(1, 'الفاتحة', 7, 'مكية'),
  _SurahMeta(2, 'البقرة', 286, 'مدنية'),
  _SurahMeta(3, 'آل عمران', 200, 'مدنية'),
  _SurahMeta(4, 'النساء', 176, 'مدنية'),
  _SurahMeta(5, 'المائدة', 120, 'مدنية'),
  _SurahMeta(6, 'الأنعام', 165, 'مكية'),
  _SurahMeta(7, 'الأعراف', 206, 'مكية'),
  _SurahMeta(8, 'الأنفال', 75, 'مدنية'),
  _SurahMeta(9, 'التوبة', 129, 'مدنية'),
  _SurahMeta(10, 'يونس', 109, 'مكية'),
  _SurahMeta(11, 'هود', 123, 'مكية'),
  _SurahMeta(12, 'يوسف', 111, 'مكية'),
  _SurahMeta(13, 'الرعد', 43, 'مدنية'),
  _SurahMeta(14, 'إبراهيم', 52, 'مكية'),
  _SurahMeta(15, 'الحجر', 99, 'مكية'),
  _SurahMeta(16, 'النحل', 128, 'مكية'),
  _SurahMeta(17, 'الإسراء', 111, 'مكية'),
  _SurahMeta(18, 'الكهف', 110, 'مكية'),
  _SurahMeta(19, 'مريم', 98, 'مكية'),
  _SurahMeta(20, 'طه', 135, 'مكية'),
  _SurahMeta(21, 'الأنبياء', 112, 'مكية'),
  _SurahMeta(22, 'الحج', 78, 'مدنية'),
  _SurahMeta(23, 'المؤمنون', 118, 'مكية'),
  _SurahMeta(24, 'النور', 64, 'مدنية'),
  _SurahMeta(25, 'الفرقان', 77, 'مكية'),
  _SurahMeta(26, 'الشعراء', 227, 'مكية'),
  _SurahMeta(27, 'النمل', 93, 'مكية'),
  _SurahMeta(28, 'القصص', 88, 'مكية'),
  _SurahMeta(29, 'العنكبوت', 69, 'مكية'),
  _SurahMeta(30, 'الروم', 60, 'مكية'),
  _SurahMeta(31, 'لقمان', 34, 'مكية'),
  _SurahMeta(32, 'السجدة', 30, 'مكية'),
  _SurahMeta(33, 'الأحزاب', 73, 'مدنية'),
  _SurahMeta(34, 'سبأ', 54, 'مكية'),
  _SurahMeta(35, 'فاطر', 45, 'مكية'),
  _SurahMeta(36, 'يس', 83, 'مكية'),
  _SurahMeta(37, 'الصافات', 182, 'مكية'),
  _SurahMeta(38, 'ص', 88, 'مكية'),
  _SurahMeta(39, 'الزمر', 75, 'مكية'),
  _SurahMeta(40, 'غافر', 85, 'مكية'),
  _SurahMeta(41, 'فصلت', 54, 'مكية'),
  _SurahMeta(42, 'الشورى', 53, 'مكية'),
  _SurahMeta(43, 'الزخرف', 89, 'مكية'),
  _SurahMeta(44, 'الدخان', 59, 'مكية'),
  _SurahMeta(45, 'الجاثية', 37, 'مكية'),
  _SurahMeta(46, 'الأحقاف', 35, 'مكية'),
  _SurahMeta(47, 'محمد', 38, 'مدنية'),
  _SurahMeta(48, 'الفتح', 29, 'مدنية'),
  _SurahMeta(49, 'الحجرات', 18, 'مدنية'),
  _SurahMeta(50, 'ق', 45, 'مكية'),
  _SurahMeta(51, 'الذاريات', 60, 'مكية'),
  _SurahMeta(52, 'الطور', 49, 'مكية'),
  _SurahMeta(53, 'النجم', 62, 'مكية'),
  _SurahMeta(54, 'القمر', 55, 'مكية'),
  _SurahMeta(55, 'الرحمن', 78, 'مدنية'),
  _SurahMeta(56, 'الواقعة', 96, 'مكية'),
  _SurahMeta(57, 'الحديد', 29, 'مدنية'),
  _SurahMeta(58, 'المجادلة', 22, 'مدنية'),
  _SurahMeta(59, 'الحشر', 24, 'مدنية'),
  _SurahMeta(60, 'الممتحنة', 13, 'مدنية'),
  _SurahMeta(61, 'الصف', 14, 'مدنية'),
  _SurahMeta(62, 'الجمعة', 11, 'مدنية'),
  _SurahMeta(63, 'المنافقون', 11, 'مدنية'),
  _SurahMeta(64, 'التغابن', 18, 'مدنية'),
  _SurahMeta(65, 'الطلاق', 12, 'مدنية'),
  _SurahMeta(66, 'التحريم', 12, 'مدنية'),
  _SurahMeta(67, 'الملك', 30, 'مكية'),
  _SurahMeta(68, 'القلم', 52, 'مكية'),
  _SurahMeta(69, 'الحاقة', 52, 'مكية'),
  _SurahMeta(70, 'المعارج', 44, 'مكية'),
  _SurahMeta(71, 'نوح', 28, 'مكية'),
  _SurahMeta(72, 'الجن', 28, 'مكية'),
  _SurahMeta(73, 'المزمل', 20, 'مكية'),
  _SurahMeta(74, 'المدثر', 56, 'مكية'),
  _SurahMeta(75, 'القيامة', 40, 'مكية'),
  _SurahMeta(76, 'الإنسان', 31, 'مدنية'),
  _SurahMeta(77, 'المرسلات', 50, 'مكية'),
  _SurahMeta(78, 'النبأ', 40, 'مكية'),
  _SurahMeta(79, 'النازعات', 46, 'مكية'),
  _SurahMeta(80, 'عبس', 42, 'مكية'),
  _SurahMeta(81, 'التكوير', 29, 'مكية'),
  _SurahMeta(82, 'الانفطار', 19, 'مكية'),
  _SurahMeta(83, 'المطففين', 36, 'مكية'),
  _SurahMeta(84, 'الانشقاق', 25, 'مكية'),
  _SurahMeta(85, 'البروج', 22, 'مكية'),
  _SurahMeta(86, 'الطارق', 17, 'مكية'),
  _SurahMeta(87, 'الأعلى', 19, 'مكية'),
  _SurahMeta(88, 'الغاشية', 26, 'مكية'),
  _SurahMeta(89, 'الفجر', 30, 'مكية'),
  _SurahMeta(90, 'البلد', 20, 'مكية'),
  _SurahMeta(91, 'الشمس', 15, 'مكية'),
  _SurahMeta(92, 'الليل', 21, 'مكية'),
  _SurahMeta(93, 'الضحى', 11, 'مكية'),
  _SurahMeta(94, 'الشرح', 8, 'مكية'),
  _SurahMeta(95, 'التين', 8, 'مكية'),
  _SurahMeta(96, 'العلق', 19, 'مكية'),
  _SurahMeta(97, 'القدر', 5, 'مكية'),
  _SurahMeta(98, 'البينة', 8, 'مدنية'),
  _SurahMeta(99, 'الزلزلة', 8, 'مدنية'),
  _SurahMeta(100, 'العاديات', 11, 'مكية'),
  _SurahMeta(101, 'القارعة', 11, 'مكية'),
  _SurahMeta(102, 'التكاثر', 8, 'مكية'),
  _SurahMeta(103, 'العصر', 3, 'مكية'),
  _SurahMeta(104, 'الهمزة', 9, 'مكية'),
  _SurahMeta(105, 'الفيل', 5, 'مكية'),
  _SurahMeta(106, 'قريش', 4, 'مكية'),
  _SurahMeta(107, 'الماعون', 7, 'مكية'),
  _SurahMeta(108, 'الكوثر', 3, 'مكية'),
  _SurahMeta(109, 'الكافرون', 6, 'مكية'),
  _SurahMeta(110, 'النصر', 3, 'مدنية'),
  _SurahMeta(111, 'المسد', 5, 'مكية'),
  _SurahMeta(112, 'الإخلاص', 4, 'مكية'),
  _SurahMeta(113, 'الفلق', 5, 'مكية'),
  _SurahMeta(114, 'الناس', 6, 'مكية'),
];

const Map<int, List<_AyahData>> _offlineFallback = {
  1: [
    _AyahData(
      numberInSurah: 1,
      text: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
      tafsir: 'أبدأ قراءة القرآن باسم الله مستعيناً به سبحانه، ذي الرحمة الواسعة.',
    ),
    _AyahData(
      numberInSurah: 2,
      text: 'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ',
      tafsir: 'الثناء الكامل والشكر لله وحده خالق جميع المخلوقات ومالكها ومدبرها.',
    ),
    _AyahData(
      numberInSurah: 3,
      text: 'الرَّحْمَٰنِ الرَّحِيمِ',
      tafsir: 'ذي الرحمة العامة لجميع خلقه، والرحمة الخاصة بالمؤمنين.',
    ),
    _AyahData(
      numberInSurah: 4,
      text: 'مَالِكِ يَوْمِ الدِّينِ',
      tafsir: 'المتفرد بالحكم والجزاء في يوم القيامة.',
    ),
    _AyahData(
      numberInSurah: 5,
      text: 'إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ',
      tafsir: 'نخصك وحدك بالعبادة ونطلب منك وحدك العون في كل أمورنا.',
    ),
    _AyahData(
      numberInSurah: 6,
      text: 'اهْدِنَا الصِّرَاطَ الْمُسْتَقِيمَ',
      tafsir: 'دلنا وأرشدنا وثبتنا على الطريق الواضح الموصل إلى رضاك.',
    ),
    _AyahData(
      numberInSurah: 7,
      text: 'صِرَاطَ الَّذِينَ أَنْعَمْتَ عَلَيْهِمْ غَيْرِ الْمَغْضُوبِ عَلَيْهِمْ وَلَا الضَّالِّينَ',
      tafsir: 'طريق الأنبياء والصالحين الذين أنعمت عليهم بالهداية، غير طريق من غضبت عليهم أو ضلوا عن الحق.',
    ),
  ],
  112: [
    _AyahData(
      numberInSurah: 1,
      text: 'قُلْ هُوَ اللَّهُ أَحَدٌ',
      tafsir: 'قل يا محمد: هو الله الواحد الأحد المتفرد بالكمال.',
    ),
    _AyahData(
      numberInSurah: 2,
      text: 'اللَّهُ الصَّمَدُ',
      tafsir: 'السيد المقصود في جميع الحوائج، الغني عن كل ما سواه.',
    ),
    _AyahData(
      numberInSurah: 3,
      text: 'لَمْ يَلِدْ وَلَمْ يُولَدْ',
      tafsir: 'ليس له ولد ولا والد، وتنزه سبحانه عن ذلك.',
    ),
    _AyahData(
      numberInSurah: 4,
      text: 'وَلَمْ يَكُن لَّهُ كُفُوًا أَحَدٌ',
      tafsir: 'وليس له مثيل ولا شبيه ولا نظير في أسمائه وصفاته وأفعاله.',
    ),
  ],
};

class _QuranStat extends StatelessWidget {
  final String label;
  final String value;

  const _QuranStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: const TextStyle(
            color: AppColors.emerald,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }
}