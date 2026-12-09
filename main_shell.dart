import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../adhkar/adhkar_screen.dart';
import '../prayer_times/prayer_times_screen.dart';
import '../quran/quran_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  final List<Widget> _pages = const [
    PrayerTimesScreen(),
    QuranScreen(),
    AdhkarScreen(),
    AboutAppScreen(),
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
            icon: Icon(Icons.info_outline_rounded),
            selectedIcon: Icon(Icons.info_rounded, color: AppColors.emerald),
            label: 'عن التطبيق',
          ),
        ],
      ),
    );
  }
}

class AboutAppScreen extends StatelessWidget {
  const AboutAppScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('عن سِراج اليوم')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: const [
          ListTile(
            leading: Icon(Icons.lightbulb_outline, color: AppColors.gold),
            title: Text('سِراج اليوم'),
            subtitle: Text(
              'السِّراج هو المصباح المضيء؛ صُمّم ليكون رفيقك اليومي للعبادات والأذكار بدون إعلانات.',
            ),
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.verified_user_outlined, color: AppColors.emerald),
            title: Text('الخصوصية والأذونات'),
            subtitle: Text(
              'يُستخدم الموقع الجغرافي محلياً على جهازك لحساب مواقيت الصلاة بدقة ولا تتم مشاركته مع أي جهة.',
            ),
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.code_rounded, color: AppColors.gold),
            title: Text('المالك والمطور'),
            subtitle: Text('النُّطْقٌ | An-Nuṭqu\nalywmsiraj@gmail.com'),
          ),
        ],
      ),
    );
  }
}
