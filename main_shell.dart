import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/services/update_service.dart';
import '../../core/theme/app_theme.dart';
import '../adhkar/adhkar_screen.dart';
import '../habits/habit_tracker_screen.dart';
import '../library/food_water_adab_screen.dart';
import '../library/islamic_library_screen.dart';
import '../prayer_times/prayer_times_screen.dart';
import '../qibla/qibla_screen.dart';
import '../quran/quran_screen.dart';
import 'user_guide_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await UpdateService.loadVersion();
      _checkPrivacyConsent();
    });
  }

  Future<void> _checkPrivacyConsent() async {
    final prefs = await SharedPreferences.getInstance();
    final accepted = prefs.getBool('privacy_policy_accepted_v1') ?? false;
    if (!accepted && mounted) {
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.verified_user_rounded, color: AppColors.emerald),
              SizedBox(width: 8),
              Expanded(child: Text('سياسة الخصوصية والأذونات')),
            ],
          ),
          content: const SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'مرحباً بك في تطبيق «سِراج اليوم». حفاظاً على شفافية الخصوصية، نوضح لك ما يلي:',
                  style: TextStyle(fontWeight: FontWeight.bold, height: 1.5),
                ),
                SizedBox(height: 10),
                Text(
                  '• التطبيق مجاني تماماً وخالٍ من أي إعلانات أو تتبع.\n'
                  '• الموقع الجغرافي (GPS) يُستخدم محلياً على جهازك فقط لحساب مواقيت الصلاة واتجاه القبلة ولا يُرسل لأي جهة.\n'
                  '• جميع أذكارك وسجل عباداتك وإعداداتك تُحفظ محلياً على هاتفك.\n'
                  '• الإنترنت يُستخدم للتحقق من وجود تحديث للتطبيق، ولجلب نص السورة من مصدره إذا تعذّرت قراءة النسخة المضمَّنة في الجهاز.',
                  style: TextStyle(fontSize: 13.5, height: 1.65),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => _showFullPrivacyDialog(ctx),
              child: const Text('عرض التفاصيل'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.emerald,
                foregroundColor: AppColors.cream,
              ),
              onPressed: () async {
                await prefs.setBool('privacy_policy_accepted_v1', true);
                if (ctx.mounted) Navigator.pop(ctx);
                _checkUpdatesSilently();
              },
              child: const Text('أوافق، ابدأ الاستخدام'),
            ),
          ],
        ),
      );
    } else {
      _checkUpdatesSilently();
    }
  }

  bool _updateRetryScheduled = false;

  Future<void> _checkUpdatesSilently() async {
    final result = await UpdateService.instance.checkForUpdate();
    if (result.hasUpdate && result.info != null && mounted) {
      UpdateService.instance.showUpdateDialog(context, result.info!);
      return;
    }
    // فحص واحد عند بدء التشغيل قد يفشل لسبب عابر: شبكة، أو حد الطلبات على
    // واجهة جيت هاب. نعيد المحاولة مرة واحدة بعد 30 ثانية قبل أن نستسلم.
    if (result.status == UpdateStatus.failed && !_updateRetryScheduled) {
      _updateRetryScheduled = true;
      Future<void>.delayed(const Duration(seconds: 30), () async {
        if (!mounted) return;
        final retry = await UpdateService.instance.checkForUpdate();
        if (retry.hasUpdate && retry.info != null && mounted) {
          UpdateService.instance.showUpdateDialog(context, retry.info!);
        }
      });
    }
  }

  final List<Widget> _pages = const [
    PrayerTimesScreen(),
    QuranScreen(),
    AdhkarScreen(),
    HabitTrackerScreen(),
    MoreHubScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        indicatorColor: AppColors.emerald.withOpacity(0.18),
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.mosque_outlined),
            selectedIcon: Icon(Icons.mosque_rounded, color: AppColors.emerald),
            label: 'المواقيت',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon:
                Icon(Icons.menu_book_rounded, color: AppColors.emerald),
            label: 'القرآن',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_awesome_outlined),
            selectedIcon:
                Icon(Icons.auto_awesome_rounded, color: AppColors.emerald),
            label: 'الأذكار',
          ),
          NavigationDestination(
            icon: Icon(Icons.check_circle_outline_rounded),
            selectedIcon:
                Icon(Icons.check_circle_rounded, color: AppColors.emerald),
            label: 'العبادات',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon:
                Icon(Icons.grid_view_rounded, color: AppColors.emerald),
            label: 'المزيد',
          ),
        ],
      ),
    );
  }
}

void _showFullPrivacyDialog(BuildContext context) {
  showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('سياسة الخصوصية الكاملة'),
      content: const SingleChildScrollView(
        child: Text(
          'تطبيق سِراج اليوم — المالك والمطور: النُّطْقٌ | An-Nuṭqu\n'
          'البريد الإلكتروني: alywmsiraj@gmail.com\n\n'
          '1. جمع البيانات: لا يجمع التطبيق أي بيانات شخصية أو حسابات أو تحليلات استخدام، ولا يحتوي على أي إعلانات.\n\n'
          '2. الموقع الجغرافي: يُطلب فقط لحساب مواقيت الصلاة واتجاه القبلة محلياً على جهازك، ولا يتم تخزينه على خوادم خارجية.\n\n'
          '3. التنبيهات: تُجدول تنبيهات الصلاة والأذكار محلياً على هاتفك.\n\n'
          '4. التخزين المحلي: تُحفظ أذكارك وسجل العبادات والإعدادات داخل جهازك فقط.\n\n'
          '5. التواصل: يمكنك مراسلتنا في أي وقت عبر البريد alywmsiraj@gmail.com لأي استفسار أو اقتراح.',
          style: TextStyle(fontSize: 13.5, height: 1.65),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('إغلاق'),
        ),
      ],
    ),
  );
}

class MoreHubScreen extends StatelessWidget {
  const MoreHubScreen({super.key});

  Future<void> _contactDeveloper(BuildContext context) async {
    final uri = Uri(
      scheme: 'mailto',
      path: 'alywmsiraj@gmail.com',
      query: 'subject=اقتراح لتطبيق سِراج اليوم',
    );
    try {
      final launched =
          await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (launched) return;
    } catch (_) {
      // المتابعة للنسخ الاحتياطي
    }
    await Clipboard.setData(const ClipboardData(text: 'alywmsiraj@gmail.com'));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'تم نسخ البريد الإلكتروني للتواصل: alywmsiraj@gmail.com',
          ),
        ),
      );
    }
  }

  static final Uri _whatsappChannelUri =
      Uri.parse('https://whatsapp.com/channel/0029VbEFyUC4SpkQ1xxyJJ1K');

  /// يفتح قناة التطبيق على واتساب خارج التطبيق، ولو تعذّر ينسخ اللينك.
  Future<void> _joinWhatsAppChannel(BuildContext context) async {
    try {
      final launched = await launchUrl(
        _whatsappChannelUri,
        mode: LaunchMode.externalApplication,
      );
      if (launched) return;
    } catch (_) {
      // المتابعة للنسخ الاحتياطي
    }
    await Clipboard.setData(
      const ClipboardData(
        text: 'https://whatsapp.com/channel/0029VbEFyUC4SpkQ1xxyJJ1K',
      ),
    );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'تعذّر فتح الرابط. نسخنا لك لينك القناة، تقدر تفتحه من المتصفح.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('المزيد والإعدادات')),
      body: ValueListenableBuilder<AppThemeSettings>(
        valueListenable: ThemeController.instance.notifier,
        builder: (context, settings, _) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => _joinWhatsAppChannel(context),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'انضم لقناة التطبيق على واتساب',
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'كل جديد عن سِراج اليوم وأحدث الفيديوهات',
                                textAlign: TextAlign.right,
                                style: TextStyle(fontSize: 12.5, height: 1.5),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 7),
                          decoration: BoxDecoration(
                            color: AppColors.emerald,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'انضم',
                            style: TextStyle(
                              color: AppColors.cream,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.explore_rounded,
                          color: AppColors.emerald),
                      title: const Text('بوصلة القبلة'),
                      subtitle: const Text('تحديد اتجاه الكعبة المشرفة'),
                      trailing: const Icon(Icons.arrow_forward_ios_rounded,
                          size: 16),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) => const QiblaScreen()),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.library_books_rounded,
                          color: AppColors.gold),
                      title: const Text('المكتبة الإسلامية'),
                      subtitle: const Text(
                        'السيرة النبوية ﷺ • أسماء الله الحسنى • الأنبياء • 200 حديث • 1000 سؤال',
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios_rounded,
                          size: 16),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) => const IslamicLibraryScreen()),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.water_drop_rounded,
                          color: AppColors.emerald),
                      title: const Text('آداب الطعام والشراب'),
                      subtitle: const Text(
                        'سُنن وآداب شرب الماء والأكل بأسلوب مبسط',
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios_rounded,
                          size: 16),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) => const FoodWaterAdabScreen()),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.help_outline_rounded,
                          color: AppColors.emerald),
                      title: const Text('دليل استخدام التطبيق'),
                      subtitle: const Text(
                        'شرح واضح للوصول إلى جميع ميزات سِراج اليوم',
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios_rounded,
                          size: 16),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) => const UserGuideScreen()),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.mail_outline_rounded,
                          color: AppColors.gold),
                      title: const Text('تواصل معنا واقترح ميزة'),
                      subtitle: const Text('alywmsiraj@gmail.com'),
                      trailing: const Icon(Icons.arrow_forward_ios_rounded,
                          size: 16),
                      onTap: () => _contactDeveloper(context),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.system_update_rounded,
                          color: AppColors.emerald),
                      title: const Text('التحقق من وجود تحديث'),
                      subtitle: const _CurrentVersionText(),
                      trailing: const Icon(Icons.arrow_forward_ios_rounded,
                          size: 16),
                      onTap: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        messenger.showSnackBar(
                          const SnackBar(
                            content: Text('جاري التحقق من التحديثات...'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                        final result =
                            await UpdateService.instance.checkForUpdate();
                        if (!context.mounted) return;
                        if (result.hasUpdate && result.info != null) {
                          UpdateService.instance
                              .showUpdateDialog(context, result.info!);
                        } else {
                          messenger.showSnackBar(
                            SnackBar(content: Text(result.message)),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                child: Text(
                  'مظهر التطبيق والخطوط والألوان',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ),
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('لون الخلفية العام:'),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ChoiceChip(
                            label: const Text('تلقائي'),
                            selected: settings.bgMode == AppBgMode.system,
                            onSelected: (_) => ThemeController.instance
                                .setBgMode(AppBgMode.system),
                          ),
                          ChoiceChip(
                            label: const Text('كريمي فاتح'),
                            selected: settings.bgMode == AppBgMode.light,
                            onSelected: (_) => ThemeController.instance
                                .setBgMode(AppBgMode.light),
                          ),
                          ChoiceChip(
                            label: const Text('ذهبي هادئ'),
                            selected: settings.bgMode == AppBgMode.softGold,
                            onSelected: (_) => ThemeController.instance
                                .setBgMode(AppBgMode.softGold),
                          ),
                          ChoiceChip(
                            label: const Text('داكن'),
                            selected: settings.bgMode == AppBgMode.dark,
                            onSelected: (_) => ThemeController.instance
                                .setBgMode(AppBgMode.dark),
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      const Text('نوع خط التطبيق (اختياري):'),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ChoiceChip(
                            label: const Text('الافتراضي (واضح)'),
                            selected: settings.fontStyle == AppFontStyle.cairo,
                            onSelected: (_) => ThemeController.instance
                                .setFontStyle(AppFontStyle.cairo),
                          ),
                          ChoiceChip(
                            label: const Text('خط الرقعة'),
                            selected: settings.fontStyle == AppFontStyle.ruqaa,
                            onSelected: (_) => ThemeController.instance
                                .setFontStyle(AppFontStyle.ruqaa),
                          ),
                          ChoiceChip(
                            label: const Text('النسخ التراثي (أميري)'),
                            selected: settings.fontStyle == AppFontStyle.amiri,
                            onSelected: (_) => ThemeController.instance
                                .setFontStyle(AppFontStyle.amiri),
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('لون ذهبي هادئ للكلمات'),
                        subtitle: const Text(
                          'تلوين النصوص بدرجة ذهبية دافئة مريحة للعين',
                        ),
                        value: settings.softGoldText,
                        activeColor: AppColors.emerald,
                        onChanged: (val) =>
                            ThemeController.instance.setSoftGoldText(val),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Column(
                  children: [
                    const ListTile(
                      leading:
                          Icon(Icons.favorite_rounded, color: AppColors.gold),
                      title: Text('صدقة جارية ودعوة صادقة'),
                      subtitle: Text(
                        'هذا التطبيق صدقةٌ جاريةٌ لوجه الله تعالى؛ أسأل الله أن ينفع به، ولا تنسوني من صالح دعائكم بالهداية والتوفيق.',
                      ),
                    ),
                    const Divider(height: 1),
                    const ListTile(
                      leading:
                          Icon(Icons.lightbulb_outline, color: AppColors.gold),
                      title: Text('سِراج اليوم'),
                      subtitle: Text(
                        'السِّراج هو المصباح المضيء؛ صُمّم ليكون رفيقك اليومي للعبادات والأذكار بدون إعلانات.',
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.verified_user_outlined,
                          color: AppColors.emerald),
                      title: const Text('سياسة الخصوصية والأذونات'),
                      subtitle: const Text(
                        'اضغط هنا لقراءة سياسة الخصوصية الكاملة للتطبيق.',
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios_rounded,
                          size: 16),
                      onTap: () => _showFullPrivacyDialog(context),
                    ),
                    const Divider(height: 1),
                    const ListTile(
                      leading:
                          Icon(Icons.code_rounded, color: AppColors.gold),
                      title: Text('المالك والمطور'),
                      subtitle:
                          Text('النُّطْقٌ | An-Nuṭqu\nalywmsiraj@gmail.com'),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// رقم الإصدار كما يقرأه التطبيق من نفسه. يبدأ التحميل عند أول بناء،
/// ويُعاد البناء بعد أن يكتمل، فلا يظهر «0.0.0» في قائمة المزيد.
class _CurrentVersionText extends StatefulWidget {
  const _CurrentVersionText();

  @override
  State<_CurrentVersionText> createState() => _CurrentVersionTextState();
}

class _CurrentVersionTextState extends State<_CurrentVersionText> {
  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    await UpdateService.loadVersion();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Text('الإصدار الحالي: ${UpdateService.currentVersion}');
  }
}
