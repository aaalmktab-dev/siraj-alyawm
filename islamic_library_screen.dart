import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/theme/app_theme.dart';

class IslamicLibraryScreen extends StatelessWidget {
  const IslamicLibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('المكتبة الإسلامية'),
          bottom: const TabBar(
            isScrollable: true,
            indicatorColor: AppColors.gold,
            labelColor: AppColors.cream,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(text: 'السيرة النبوية ﷺ'),
              Tab(text: 'أسماء الله الحسنى'),
              Tab(text: 'النبي والأنبياء'),
              Tab(text: 'الأحاديث النبوية'),
              Tab(text: 'المسابقة الدينية'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _SeerahTab(),
            _NamesOfAllahTab(),
            _ProphetsTab(),
            _HadithsTab(),
            _QuizTab(),
          ],
        ),
      ),
    );
  }
}

class _NamesOfAllahTab extends StatefulWidget {
  const _NamesOfAllahTab();

  @override
  State<_NamesOfAllahTab> createState() => _NamesOfAllahTabState();
}

class _NamesOfAllahTabState extends State<_NamesOfAllahTab> {
  String _query = '';

  // رقم كل اسم حسب موضعه في القائمة الكاملة (١..٩٩)، فلا يتغيّر بترتيب البحث.
  // «الله» ليست في الخريطة، فلا يظهر على بطاقتها رقم.
  static final Map<String, int> _nameNumbers = {
    for (var i = 1; i < _namesOfAllah.length; i++) _namesOfAllah[i].$1: i,
  };

  @override
  Widget build(BuildContext context) {
    final filtered = _namesOfAllah.where((item) {
      if (_query.trim().isEmpty) return true;
      return item.$1.contains(_query.trim()) || item.$2.contains(_query.trim());
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(14),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'ابحث في أسماء الله الحسنى...',
              prefixIcon: const Icon(Icons.search_rounded),
              filled: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
            itemCount: filtered.length,
            itemBuilder: (context, index) {
              final item = filtered[index];
              final number = _nameNumbers[item.$1];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: number == null
                      ? null
                      : CircleAvatar(
                          backgroundColor:
                              AppColors.emerald.withOpacity(0.14),
                          child: Text(
                            '$number',
                            style: const TextStyle(
                              color: AppColors.emerald,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                  title: Text(
                    item.$1,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                  subtitle: Text(item.$2),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ProphetsTab extends StatefulWidget {
  const _ProphetsTab();

  @override
  State<_ProphetsTab> createState() => _ProphetsTabState();
}

class _ProphetsTabState extends State<_ProphetsTab> {
  List<Map<String, dynamic>> _prophets = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProphets();
  }

  Future<void> _loadProphets() async {
    try {
      final raw = await rootBundle.loadString('assets/data/prophets.json');
      final list = json.decode(raw) as List<dynamic>;
      if (mounted) {
        setState(() {
          _prophets = list.cast<Map<String, dynamic>>();
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
          child: CircularProgressIndicator(color: AppColors.emerald));
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.emerald, Color(0xFF0A3629)],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.star_rounded, color: AppColors.gold),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'الاسم والنسب الكامل للنبي محمد ﷺ',
                      style: TextStyle(
                        color: AppColors.gold,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10),
              Text(
                'محمد بن عبد الله بن عبد المطلب (شيبة) بن هاشم (عمرو) بن عبد مناف (المغيرة) بن قصي (زيد) بن كلاب بن مرة بن كعب بن لؤي بن غالب بن فهر (قريش) بن مالك بن النضر (قيس) بن كنانة بن خزيمة بن مدركة (عامر) بن إلياس بن مضر بن نزار بن معد بن عدنان.',
                style: TextStyle(
                  color: AppColors.cream,
                  fontSize: 15,
                  height: 1.8,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'تنبيه موثق: هذا النسب إلى عدنان متفق عليه بين أهل السيرة والنسب، وما فوق عدنان إلى نبي الله إسماعيل بن إبراهيم عليهما السلام فقد اختلف فيه النسابون.',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12.5,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'خريطة وقصص الأنبياء (اختر اسم النبي عليه السلام لقراءة سيرته كاملة)',
          style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        ..._prophets.map((p) {
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.gold.withOpacity(0.2),
                child: Text(
                  '${p['id']}',
                  style: const TextStyle(
                    color: AppColors.emerald,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              title: Text(
                p['name'] as String,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text('${p['title']} • ${p['people']}'),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 15),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ProphetDetailScreen(prophet: p),
                  ),
                );
              },
            ),
          );
        }),
      ],
    );
  }
}

class ProphetDetailScreen extends StatelessWidget {
  final Map<String, dynamic> prophet;

  const ProphetDetailScreen({super.key, required this.prophet});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(prophet['name'] as String)),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.emerald, Color(0xFF0A3629)],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  prophet['title'] as String,
                  style: const TextStyle(
                    color: AppColors.gold,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'القوم: ${prophet['people']}',
                  style: const TextStyle(color: AppColors.cream, fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  'أبرز السور: ${prophet['surahs']}',
                  style: TextStyle(
                    color: AppColors.cream.withOpacity(0.85),
                    fontSize: 13.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _StorySectionCard(
            icon: Icons.auto_stories_rounded,
            title: 'القصة والدعوة',
            body: prophet['story'] as String,
          ),
          _StorySectionCard(
            icon: Icons.bolt_rounded,
            title: 'أبرز المواقف والمعجزات',
            body: prophet['highlights'] as String,
          ),
          _StorySectionCard(
            icon: Icons.lightbulb_outline_rounded,
            title: 'الدروس المستفادة',
            body: prophet['lessons'] as String,
          ),
        ],
      ),
    );
  }
}

class _StorySectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;

  const _StorySectionCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppColors.gold),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.emerald,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(body, style: const TextStyle(fontSize: 15.5, height: 1.8)),
          ],
        ),
      ),
    );
  }
}

class _HadithsTab extends StatefulWidget {
  const _HadithsTab();

  @override
  State<_HadithsTab> createState() => _HadithsTabState();
}

class _HadithsTabState extends State<_HadithsTab> {
  List<Map<String, dynamic>> _hadiths = [];
  String _query = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadHadiths();
  }

  Future<void> _loadHadiths() async {
    try {
      final raw = await rootBundle.loadString('assets/data/hadiths.json');
      final list = json.decode(raw) as List<dynamic>;
      if (mounted) {
        setState(() {
          _hadiths = list.cast<Map<String, dynamic>>();
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
          child: CircularProgressIndicator(color: AppColors.emerald));
    }

    final filtered = _hadiths.where((h) {
      final q = _query.trim();
      if (q.isEmpty) return true;
      return (h['title'] ?? '').toString().contains(q) ||
          (h['text'] ?? '').toString().contains(q) ||
          (h['source'] ?? '').toString().contains(q);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'ابحث في ${_hadiths.length} حديث نبوي...',
              prefixIcon: const Icon(Icons.search_rounded),
              filled: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
            itemCount: filtered.length,
            itemBuilder: (context, index) {
              final h = filtered[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: AppColors.gold.withOpacity(0.35)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 14,
                            backgroundColor:
                                AppColors.emerald.withOpacity(0.12),
                            child: Text(
                              '${h['id']}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.emerald,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              h['title'] ?? '',
                              style: const TextStyle(
                                color: AppColors.emerald,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'مشاركة الحديث',
                            icon: const Icon(Icons.share_outlined,
                                color: AppColors.gold),
                            onPressed: () {
                              Share.share(
                                '${h['text']}\n\nالحكم: ${h['grade']}\nالتخريج: ${h['source']}\n\n— تطبيق سِراج اليوم',
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        h['text'] ?? '',
                        style: const TextStyle(fontSize: 16, height: 1.8),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.emerald.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'الحكم: ${h['grade']}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.emerald,
                                fontSize: 13.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'التخريج: ${h['source']}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'الشرح: ${h['explanation']}',
                        style: const TextStyle(fontSize: 14, height: 1.6),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _QuizTab extends StatefulWidget {
  const _QuizTab();

  @override
  State<_QuizTab> createState() => _QuizTabState();
}

class _QuizTabState extends State<_QuizTab> {
  List<Map<String, dynamic>> _allQuestions = [];
  List<Map<String, dynamic>> _roundQuestions = [];
  int _currentIndex = 0;
  int _score = 0;
  int? _selectedOption;
  bool _loading = true;
  static const int _roundSize = 20;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    try {
      final raw =
          await rootBundle.loadString('assets/data/quiz_questions.json');
      final list = json.decode(raw) as List<dynamic>;
      if (mounted) {
        _allQuestions = list.cast<Map<String, dynamic>>();
        _startNewRound();
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _startNewRound() {
    final copy = List<Map<String, dynamic>>.from(_allQuestions);
    copy.shuffle(Random());
    setState(() {
      _roundQuestions = copy.take(min(_roundSize, copy.length)).toList();
      _currentIndex = 0;
      _score = 0;
      _selectedOption = null;
      _loading = false;
    });
  }

  void _select(int idx) {
    if (_selectedOption != null) return;
    final correct = _roundQuestions[_currentIndex]['correctIndex'] as int;
    setState(() {
      _selectedOption = idx;
      if (idx == correct) _score++;
    });
  }

  void _next() {
    setState(() {
      _currentIndex++;
      _selectedOption = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
          child: CircularProgressIndicator(color: AppColors.emerald));
    }
    if (_roundQuestions.isEmpty) {
      return const Center(child: Text('لا توجد أسئلة محملة حالياً.'));
    }
    if (_currentIndex >= _roundQuestions.length) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.emoji_events_rounded,
                  size: 72, color: AppColors.gold),
              const SizedBox(height: 16),
              Text(
                'أحسنت! نتيجتك: $_score من ${_roundQuestions.length}',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text('بنك الأسئلة الكلي: ${_allQuestions.length} سؤال'),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _startNewRound,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('جولة جديدة (20 سؤالاً)'),
              ),
            ],
          ),
        ),
      );
    }

    final q = _roundQuestions[_currentIndex];
    final options = (q['options'] as List<dynamic>).cast<String>();
    final correct = q['correctIndex'] as int;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'السؤال ${_currentIndex + 1} من ${_roundQuestions.length} (من أصل ${_allQuestions.length})',
              style: const TextStyle(
                color: AppColors.gold,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
            Text(
              'النقاط: $_score',
              style: const TextStyle(
                color: AppColors.emerald,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Text(
              q['question'] as String,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                height: 1.6,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        ...options.asMap().entries.map((entry) {
          final i = entry.key;
          final text = entry.value;
          Color? bg;
          if (_selectedOption != null) {
            if (i == correct) {
              bg = AppColors.emerald.withOpacity(0.18);
            } else if (i == _selectedOption) {
              bg = Colors.red.withOpacity(0.15);
            }
          }
          return Card(
            color: bg,
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              title: Text(text, style: const TextStyle(fontSize: 16)),
              trailing: _selectedOption == null
                  ? const Icon(Icons.circle_outlined)
                  : i == correct
                      ? const Icon(Icons.check_circle, color: AppColors.emerald)
                      : i == _selectedOption
                          ? const Icon(Icons.cancel, color: Colors.red)
                          : null,
              onTap: () => _select(i),
            ),
          );
        }),
        if (_selectedOption != null) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.gold.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              q['explanation'] as String,
              style: const TextStyle(fontSize: 14, height: 1.6),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _next,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.emerald,
              foregroundColor: AppColors.cream,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Text('السؤال التالي'),
          ),
        ],
      ],
    );
  }
}

const List<(String, String)> _namesOfAllah = [
  ('الله', 'الاسم الأعظم الدال على الإله المعبود بحق.'),
  ('الرحمن', 'ذو الرحمة الواسعة الشاملة لجميع الخلق.'),
  ('الرحيم', 'المتصف بالرحمة الخاصة بعباده المؤمنين.'),
  ('الملك', 'صاحب الملك التام والتصرف المطلق في الكون.'),
  ('القدوس', 'المنزّه عن كل نقص وعيب.'),
  ('السلام', 'السالم من كل نقص، ومانح الأمان والسلام.'),
  ('المؤمن', 'الذي أمّن خلقه من الظلم، وصدّق رسله.'),
  ('المهيمن', 'الرقيب الحافظ الشاهد على كل شيء.'),
  ('العزيز', 'الغالب القوي الذي لا يُغلب.'),
  ('الجبار', 'الذي يجبر الكسير ويقهر الجبابرة.'),
  ('المتكبر', 'المتعالي عن صفات الخلق والنقص.'),
  ('الخالق', 'المُوجد للأشياء من العدم.'),
  ('البارئ', 'الذي خلق الخلق بريئاً من التفاوت.'),
  ('المصور', 'الذي أعطى كل مخلوق صورته وشكله.'),
  ('الغفار', 'كثير المغفرة لذنوب عباده التائبين.'),
  ('القهار', 'الذي خضعت له الرقاب وذلّت له الجبابرة.'),
  ('الوهاب', 'كثير العطاء والمنح بلا عوض.'),
  ('الرزاق', 'المتكفل بأرزاق جميع المخلوقات.'),
  ('الفتاح', 'الذي يفتح أبواب الرزق والرحمة والعدل.'),
  ('العليم', 'المحيط علمه بكل ظاهر وباطن.'),
  ('القابض', 'الذي يقبض الأرواح والأرزاق بحكمته.'),
  ('الباسط', 'الذي يبسط الرزق والرحمة لعباده.'),
  ('الخافض', 'الذي يخفض من استحق الخفض بعدله.'),
  ('الرافع', 'الذي يرفع أولياءه وأهل طاعته.'),
  ('المعز', 'الذي يهب العزة لمن يشاء من عباده.'),
  ('المذل', 'الذي يذل من يشاء بعدله وحكمته.'),
  ('السميع', 'الذي يسمع كل الأصوات على اختلافها.'),
  ('البصير', 'الذي يرى كل شيء ولا يخفى عليه شيء.'),
  ('الحكم', 'الذي يحكم بين عباده بالحق والعدل.'),
  ('العدل', 'المنزّه عن الظلم، التام في عدله.'),
  ('اللطيف', 'الرفيق بعباده المحسن إليهم من حيث لا يشعرون.'),
  ('الخبير', 'العالم ببواطن الأمور وخفاياها.'),
  ('الحليم', 'الذي لا يعاجل العصاة بالعقوبة.'),
  ('العظيم', 'البالغ غاية العظمة والجلال.'),
  ('الغفور', 'الذي يغفر الذنوب ويستر العيوب.'),
  ('الشكور', 'الذي يثيب على العمل القليل بالأجر الكثير.'),
  ('العلي', 'المتعالي فوق خلقه بذاته وقدره.'),
  ('الكبير', 'الذي كل شيء دونه صغير.'),
  ('الحفيظ', 'الذي يحفظ السماوات والأرض وعباده.'),
  ('المقيت', 'المقتدر، والموصل للأقوات إلى الأبدان.'),
  ('الحسيب', 'الكافي لعباده والمحاسب لهم.'),
  ('الجليل', 'عظيم القدر والصفات.'),
  ('الكريم', 'كثير الخير والجود والعطاء.'),
  ('الرقيب', 'المطلع على كل حركة وسكون.'),
  ('المجيب', 'الذي يجيب دعاء الداعين.'),
  ('الواسع', 'الذي وسع علمه ورحمته وفضله كل شيء.'),
  ('الحكيم', 'الذي يضع كل شيء في موضعه الصحيح.'),
  ('الودود', 'المحب لعباده الصالحين المحبوب في قلوبهم.'),
  ('المجيد', 'عظيم الشرف والكرم والمجد.'),
  ('الباعث', 'الذي يبعث الموتى يوم القيامة ويرسل الرسل.'),
  ('الشهيد', 'الحاضر المطلع الذي لا يغيب عنه شيء.'),
  ('الحق', 'الثابت وجوده وربوبيته وألوهيته.'),
  ('الوكيل', 'الكفيل بأرزاق العباد وتدبير أمورهم.'),
  ('القوي', 'صاحب القوة الكاملة التي لا يعجزها شيء.'),
  ('المتين', 'شديد القوة والقدرة.'),
  ('الولي', 'الناصر والمحب لعباده المؤمنين.'),
  ('الحميد', 'المستحق للحمد والثناء في كل حال.'),
  ('المحصي', 'الذي أحصى كل شيء عدداً.'),
  ('المبدئ', 'الذي بدأ خلق الأشياء من غير مثال سابق.'),
  ('المعيد', 'الذي يعيد الخلق بعد الموت.'),
  ('المحيي', 'واهب الحياة للأجساد والقلوب.'),
  ('المميت', 'مقدّر الموت على كل حي.'),
  ('الحي', 'الدائم الحياة الباقي بلا زوال.'),
  ('القيوم', 'القائم بنفسه المقيم لغيره.'),
  ('الواجد', 'الغني الذي لا يفتقر إلى شيء.'),
  ('الماجد', 'عظيم المجد والكرم.'),
  ('الواحد', 'المتفرد في ذاته وصفاته وأفعاله.'),
  ('الأحد', 'المنفرد بالوحدانية لا شريك له.'),
  ('الصمد', 'السيد الذي يُقصد في جميع الحوائج.'),
  ('القادر', 'المتمكن من فعل ما يشاء بلا عجز.'),
  ('المقتدر', 'التام القدرة وعظيم السلطان.'),
  ('المقدم', 'الذي يقدم من يشاء بحكمته.'),
  ('المؤخر', 'الذي يؤخر من يشاء بحكمته.'),
  ('الأول', 'الذي ليس قبله شيء.'),
  ('الآخر', 'الذي ليس بعده شيء.'),
  ('الظاهر', 'الذي ظهر فوق كل شيء وعلا عليه.'),
  ('الباطن', 'العالم بالخفايا المحتجب عن الأبصار في الدنيا.'),
  ('الوالي', 'المالك للأمور المتصرف فيها.'),
  ('المتعالي', 'المتنزه عن كل نقص، المرتفع عن خلقه.'),
  ('البر', 'كثير الإحسان والعطف على عباده.'),
  ('التواب', 'الذي يوفق للتوبة ويقبلها من عباده.'),
  ('المنتقم', 'الذي ينتقم من الظالمين والمعاندين بعدله.'),
  ('العفو', 'الذي يمحو السيئات ويتجاوز عن الذنوب.'),
  ('الرؤوف', 'شديد الرحمة واللطف بعباده.'),
  ('مالك الملك', 'المتصرف في ملكه كيف يشاء.'),
  ('ذو الجلال والإكرام', 'صاحب العظمة والفضل والإكرام.'),
  ('المقسط', 'العادل في حكمه وقضائه.'),
  ('الجامع', 'الذي يجمع الخلائق ليوم القيامة.'),
  ('الغني', 'المستغني عن كل ما سواه.'),
  ('المغني', 'الذي يغني من يشاء من عباده.'),
  ('المانع', 'الذي يمنع البلاء أو يمنع العطاء لحكمة.'),
  ('الضار', 'المقدّر للضر والابتلاء لحكمة يعلمها.'),
  ('النافع', 'المقدّر للنفع والخير لمن يشاء.'),
  ('النور', 'منوّر السماوات والأرض وقلوب المؤمنين.'),
  ('الهادي', 'الذي يهدي القلوب إلى الحق.'),
  ('البديع', 'الذي أبدع الخلق على غير مثال سابق.'),
  ('الباقي', 'الدائم الوجود بلا فناء.'),
  ('الوارث', 'الباقي بعد فناء الخلق.'),
  ('الرشيد', 'المرشد إلى الصواب، الحكيم في أفعاله.'),
  ('الصبور', 'الذي لا يعاجل العصاة بالعقاب مع قدرته.'),
];

class _SeerahTab extends StatefulWidget {
  const _SeerahTab();

  @override
  State<_SeerahTab> createState() => _SeerahTabState();
}

class _SeerahTabState extends State<_SeerahTab> {
  List<Map<String, dynamic>> _stages = [];
  bool _loading = true;
  String _selectedCat = 'الكل';

  static const List<String> _categories = [
    'الكل',
    'قبل البعثة',
    'العهد المكي',
    'العهد المدني',
    'الغزوات والمعارك',
    'ختام الرسالة',
  ];

  @override
  void initState() {
    super.initState();
    _loadSeerah();
  }

  Future<void> _loadSeerah() async {
    try {
      final raw = await rootBundle.loadString('assets/data/seerah.json');
      final list = json.decode(raw) as List<dynamic>;
      if (mounted) {
        setState(() {
          _stages = list.cast<Map<String, dynamic>>();
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.emerald),
      );
    }

    final filtered = _selectedCat == 'الكل'
        ? _stages
        : _stages
            .where((s) => (s['category'] ?? '') == _selectedCat)
            .toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.emerald, Color(0xFF0A3629)],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.auto_stories_rounded, color: AppColors.gold),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'السيرة النبوية الكاملة ﷺ',
                      style: TextStyle(
                        color: AppColors.gold,
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8),
              Text(
                'من مولده الشريف في عام الفيل حتى لحاقه بالرفيق الأعلى ﷺ، شاملةً البعثة والهجرة والغزوات والمعارك الكبرى.',
                style: TextStyle(
                  color: AppColors.cream,
                  fontSize: 13.5,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _categories.map((cat) {
              final selected = cat == _selectedCat;
              return Padding(
                padding: const EdgeInsets.only(left: 8),
                child: ChoiceChip(
                  label: Text(cat),
                  selected: selected,
                  onSelected: (_) => setState(() => _selectedCat = cat),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 12),
        ...filtered.map((item) {
          final stage = item['stage']?.toString() ?? '';
          final title = item['title']?.toString() ?? '';
          final period = item['period']?.toString() ?? '';
          final category = item['category']?.toString() ?? '';
          final summary = item['summary']?.toString() ?? '';

          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => _SeerahDetailScreen(stage: item),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 14,
                          backgroundColor:
                              AppColors.emerald.withOpacity(0.14),
                          child: Text(
                            stage,
                            style: const TextStyle(
                              color: AppColors.emerald,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            title,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15.5,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 15,
                          color: Colors.grey,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      children: [
                        Chip(
                          label: Text(
                            period,
                            style: const TextStyle(fontSize: 11.5),
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                        Chip(
                          label: Text(
                            category,
                            style: const TextStyle(fontSize: 11.5),
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      summary,
                      style: const TextStyle(fontSize: 13.5, height: 1.55),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _SeerahDetailScreen extends StatelessWidget {
  final Map<String, dynamic> stage;
  const _SeerahDetailScreen({required this.stage});

  @override
  Widget build(BuildContext context) {
    final title = stage['title']?.toString() ?? '';
    final period = stage['period']?.toString() ?? '';
    final category = stage['category']?.toString() ?? '';
    final summary = stage['summary']?.toString() ?? '';
    final details = stage['details']?.toString() ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            tooltip: 'مشاركة',
            icon: const Icon(Icons.share_rounded),
            onPressed: () {
              Share.share(
                '$title ($period)\n\n$summary\n\n$details\n\n— تطبيق سِراج اليوم',
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Wrap(
            spacing: 8,
            children: [
              Chip(
                avatar: const Icon(Icons.calendar_today_rounded, size: 16),
                label: Text(period),
              ),
              Chip(
                avatar: const Icon(Icons.bookmark_outline_rounded, size: 16),
                label: Text(category),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.gold.withOpacity(0.14),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.gold.withOpacity(0.35)),
            ),
            child: Text(
              summary,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                height: 1.65,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            details,
            style: const TextStyle(fontSize: 15.5, height: 1.85),
          ),
        ],
      ),
    );
  }
}
