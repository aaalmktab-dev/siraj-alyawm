import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/theme/app_theme.dart';

class IslamicLibraryScreen extends StatelessWidget {
  const IslamicLibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('المكتبة الإسلامية'),
          bottom: const TabBar(
            isScrollable: true,
            indicatorColor: AppColors.gold,
            labelColor: AppColors.cream,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(text: 'أسماء الله الحسنى'),
              Tab(text: 'النبي والأنبياء'),
              Tab(text: 'الأحاديث النبوية'),
              Tab(text: 'المسابقة الدينية'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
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
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.emerald.withOpacity(0.14),
                    child: Text(
                      '${index + 1}',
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

class _ProphetsTab extends StatelessWidget {
  const _ProphetsTab();

  @override
  Widget build(BuildContext context) {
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
          'خريطة الأنبياء المذكورين في القرآن الكريم (25 نبياً)',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        ..._prophetsTimeline.asMap().entries.map((entry) {
          final idx = entry.key + 1;
          final p = entry.value;
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.gold.withOpacity(0.2),
                child: Text(
                  '$idx',
                  style: const TextStyle(
                    color: AppColors.emerald,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              title: Text(
                p.$1,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(p.$2),
            ),
          );
        }),
      ],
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
    if (_hadiths.isEmpty) {
      return const Center(child: Text('لا توجد أحاديث محملة حالياً.'));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _hadiths.length,
      itemBuilder: (context, index) {
        final h = _hadiths[index];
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
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Chip(
                      label: Text('الحكم: ${h['grade']}'),
                      backgroundColor: AppColors.emerald.withOpacity(0.12),
                    ),
                    Chip(
                      label: Text('التخريج: ${h['source']}'),
                      backgroundColor: AppColors.gold.withOpacity(0.15),
                    ),
                  ],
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
    );
  }
}

class _QuizTab extends StatefulWidget {
  const _QuizTab();

  @override
  State<_QuizTab> createState() => _QuizTabState();
}

class _QuizTabState extends State<_QuizTab> {
  List<Map<String, dynamic>> _questions = [];
  int _currentIndex = 0;
  int _score = 0;
  int? _selectedOption;
  bool _loading = true;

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
        setState(() {
          _questions = list.cast<Map<String, dynamic>>();
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _select(int idx) {
    if (_selectedOption != null) return;
    final correct = _questions[_currentIndex]['correctIndex'] as int;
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

  void _restart() {
    setState(() {
      _currentIndex = 0;
      _score = 0;
      _selectedOption = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
          child: CircularProgressIndicator(color: AppColors.emerald));
    }
    if (_questions.isEmpty) {
      return const Center(child: Text('لا توجد أسئلة محملة حالياً.'));
    }
    if (_currentIndex >= _questions.length) {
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
                'أحسنت! نتيجتك: $_score من ${_questions.length}',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _restart,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('إعادة المسابقة'),
              ),
            ],
          ),
        ),
      );
    }

    final q = _questions[_currentIndex];
    final options = (q['options'] as List<dynamic>).cast<String>();
    final correct = q['correctIndex'] as int;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'السؤال ${_currentIndex + 1} من ${_questions.length}',
              style: const TextStyle(
                color: AppColors.gold,
                fontWeight: FontWeight.bold,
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

const List<(String, String)> _prophetsTimeline = [
  ('آدم عليه السلام', 'أبو البشر وأول الأنبياء، خلقه الله بيده وأسجد له الملائكة.'),
  ('إدريس عليه السلام', 'نبي كريم رفعه الله مكاناً علياً، واشتُهر بالصدق والحكمة.'),
  ('نوح عليه السلام', 'أول الرسل إلى أهل الأرض، دعا قومه 950 عاماً وبنى السفينة.'),
  ('هود عليه السلام', 'أُرسل إلى قوم عاد يدعوهم إلى التوحيد وترك الكِبر.'),
  ('صالح عليه السلام', 'أُرسل إلى قوم ثمود وكانت آيته الناقة.'),
  ('إبراهيم عليه السلام', 'خليل الرحمن وأبو الأنبياء، بنى الكعبة المشرفة مع ابنه إسماعيل.'),
  ('لوط عليه السلام', 'آمن مع إبراهيم عليه السلام وأُرسل إلى قومه ينهاهم عن الفاحشة.'),
  ('إسماعيل عليه السلام', 'ذبيح الله وابن إبراهيم عليه السلام، وشارك في بناء الكعبة.'),
  ('إسحاق عليه السلام', 'ابن إبراهيم عليه السلام وأبو نبي الله يعقوب.'),
  ('يعقوب عليه السلام', 'هو إسرائيل عليه السلام، أبو الأسباط الاثني عشر ومنهم يوسف.'),
  ('يوسف عليه السلام', 'الصديق ابن يعقوب، آتاه الله الحسن وتأويل الأحاديث ومكّنه في مصر.'),
  ('أيوب عليه السلام', 'نبي الصبر والشكر، ابتلاه الله في صحته وماله فصبر فأبدله خيراً.'),
  ('شعيب عليه السلام', 'خطيب الأنبياء، أُرسل إلى أهل مدين يدعوهم للتوحيد والعدل في الميزان.'),
  ('موسى عليه السلام', 'كليم الله وأكثر الأنبياء ذكراً في القرآن، أُرسل إلى فرعون وبني إسرائيل.'),
  ('هارون عليه السلام', 'أخو موسى عليه السلام ووزيره وشريكه في تبليغ الرسالة.'),
  ('ذو الكفل عليه السلام', 'نبي صالح من الصابرين أثنى الله عليه في القرآن الكريم.'),
  ('داود عليه السلام', 'جمع الله له الملك والنبوة، وآتاه الزبور وألان له الحديد.'),
  ('سليمان عليه السلام', 'ابن داود عليه السلام، سخر الله له الريح والجن وعلمه منطق الطير.'),
  ('إلياس عليه السلام', 'نبي كريم دعا قومه إلى عبادة الله وحده وترك عبادة بعل.'),
  ('اليسع عليه السلام', 'نبي صالح من بني إسرائيل خَلَفَ إلياس في الدعوة إلى الله.'),
  ('يونس عليه السلام', 'ذو النون، أُرسل إلى أهل نينوى والتقمه الحوت فسبّح الله فنجاه.'),
  ('زكريا عليه السلام', 'كافل مريم عليها السلام، رزقه الله يحيى على كِبرٍ استجابة لدعائه.'),
  ('يحيى عليه السلام', 'آتاه الله الحكم صبياً وكان سيداً وحصوراً ونبياً من الصالحين.'),
  ('عيسى عليه السلام', 'كلمة الله وروح منه، ابن مريم البتول، أُيد بالمعجزات وأنزل الله عليه الإنجيل.'),
  ('محمد ﷺ', 'خاتم الأنبياء والمرسلين، أُرسل رحمة للعالمين وأنزل الله عليه القرآن الكريم.'),
];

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
