import 'package:flutter/material.dart';
import '../../core/services/update_service.dart';
import '../../core/theme/app_theme.dart';
import '../adhkar/adhkar_screen.dart';
import '../habits/habit_tracker_screen.dart';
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
    _checkUpdatesSilently();
  }

  Future<void> _checkUpdatesSilently() async {
    final info = await UpdateService.instance.checkForUpdate();
    if (info != null && mounted) {
      UpdateService.instance.showUpdateDialog(context, info);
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

class MoreHubScreen extends StatelessWidget {
  const MoreHubScreen({super.key});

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
                        'أسماء الله الحسنى • قصص الأنبياء • 200 حديث • 1000 سؤال',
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
                      leading: const Icon(Icons.system_update_rounded,
                          color: AppColors.emerald),
                      title: const Text('التحقق من وجود تحديث'),
                      subtitle: const Text('الإصدار الحالي: ${UpdateService.currentVersion}'),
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
                        final info =
                            await UpdateService.instance.checkForUpdate();
                        if (!context.mounted) return;
                        if (info != null) {
                          UpdateService.instance
                              .showUpdateDialog(context, info);
                        } else {
                          messenger.showSnackBar(
                            const SnackBar(
                              content: Text(
                                'أنت تستخدم أحدث إصدار متاح، أو لم يُنشر إصدار جديد على صفحة Releases بعد.',
                              ),
                            ),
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
                  'مظهر التطبيق والألوان المريحة للعين',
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
              const Card(
                child: Column(
                  children: [
                    ListTile(
                      leading:
                          Icon(Icons.favorite_rounded, color: AppColors.gold),
                      title: Text('صدقة جارية ودعوة صادقة'),
                      subtitle: Text(
                        'هذا التطبيق صدقةٌ جاريةٌ لوجه الله تعالى؛ أسأل الله أن ينفع به، ولا تنسوني من صالح دعائكم بالهداية والتوفيق.',
                      ),
                    ),
                    Divider(height: 1),
                    ListTile(
                      leading:
                          Icon(Icons.lightbulb_outline, color: AppColors.gold),
                      title: Text('سِراج اليوم'),
                      subtitle: Text(
                        'السِّراج هو المصباح المضيء؛ صُمّم ليكون رفيقك اليومي للعبادات والأذكار بدون إعلانات.',
                      ),
                    ),
                    Divider(height: 1),
                    ListTile(
                      leading: Icon(Icons.verified_user_outlined,
                          color: AppColors.emerald),
                      title: Text('الخصوصية والأذونات'),
                      subtitle: Text(
                        'يُستخدم الموقع الجغرافي محلياً على جهازك لحساب مواقيت الصلاة واتجاه القبلة ولا تتم مشاركته مع أي جهة.',
                      ),
                    ),
                    Divider(height: 1),
                    ListTile(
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
