import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/theme/app_theme.dart';

class FoodWaterAdabScreen extends StatelessWidget {
  const FoodWaterAdabScreen({super.key});

  static const List<({String title, String detail})> _waterAdab = [
    (
      title: '1. التسمية قبل الشرب',
      detail: 'تقول «بسم الله» قبل البدء في الشرب طلباً للبركة.',
    ),
    (
      title: '2. الشرب باليد اليمنى',
      detail: 'تتناول الكوب وتشرب باليد اليمنى اتباعاً لسنة النبي ﷺ.',
    ),
    (
      title: '3. الشرب جالساً',
      detail:
          'الأفضل والأكمل أن تشرب وأنت جالس، إلا لضرورة أو عذر، فالسنة الجلوس.',
    ),
    (
      title: '4. الشرب على ثلاث دفعات',
      detail:
          'تشرب على ثلاث رشفات وتتوقف بين كل رشفة لتتنفس خارج الإناء؛ فإنه أروى وأهنأ وأبرأ.',
    ),
    (
      title: '5. عدم التنفس أو النفخ في الإناء',
      detail:
          'نهى النبي ﷺ عن التنفس في الإناء أو النفخ فيه حفاظاً على النظافة والصحة.',
    ),
    (
      title: '6. حمد الله بعد الشرب',
      detail:
          'تقول «الحمد لله» بعد الانتهاء شكراً لله على نعمة الماء العذب.',
    ),
    (
      title: '7. تقديم الأيمن عند السقي',
      detail:
          'إذا كنت تسقي غيرك، فالسنة أن تبدأ بمن على يمينك ثم من يليه.',
    ),
  ];

  static const List<({String title, String detail})> _foodAdab = [
    (
      title: '1. غسل اليدين قبل الطعام وبعده',
      detail: 'غسل اليدين نظافةً وطهارةً وتهيئةً للأكل.',
    ),
    (
      title: '2. التسمية عند البدء',
      detail:
          'تقول «بسم الله»، وإذا نسيت في أوله فقل: «بسم الله في أوله وآخره».',
    ),
    (
      title: '3. الأكل باليمين ومما يليك',
      detail:
          'قال النبي ﷺ: «يا غلام، سمِّ الله، وكُل بيمينك، وكُل مما يليك».',
    ),
    (
      title: '4. عدم عيب الطعام أبداً',
      detail:
          'كان النبي ﷺ لا يعيب طعاماً قط؛ إن اشتهاه أكله، وإن كرهه تركه بلطف دون ذم.',
    ),
    (
      title: '5. الاعتدال وعدم الإسراف',
      detail:
          'تتجنب الشبع المفرط؛ فبحسب ابن آدم لقيمات يُقمن صلبه، وثلث للطعام وثلث للشراب وثلث للنفس.',
    ),
    (
      title: '6. عدم الأكل متكئاً',
      detail: 'الجلوس باعتدال وتواضع عند الأكل اقتداءً بهدي النبي ﷺ.',
    ),
    (
      title: '7. احترام النعمة وعدم إهدارها',
      detail:
          'عدم ترك بقايا الطعام وإهداره، والتقاط اللقمة الساقطة وتنظيفها إن أمكن.',
    ),
    (
      title: '8. حمد الله والدعاء بعد الأكل',
      detail:
          'تقول: «الحمد لله الذي أطعمني هذا ورزقنيه من غير حولٍ مني ولا قوة»؛ فيُغفر لك ما تقدم من ذنبك.',
    ),
  ];

  void _shareSection(String title, List<({String title, String detail})> items) {
    final buffer = StringBuffer('$title — تطبيق سِراج اليوم\n\n');
    for (final item in items) {
      buffer.writeln('• ${item.title}: ${item.detail}');
    }
    Share.share(buffer.toString().trim());
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('آداب الطعام والشراب'),
          bottom: const TabBar(
            indicatorColor: AppColors.gold,
            labelColor: AppColors.cream,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(
                icon: Icon(Icons.water_drop_rounded),
                text: 'آداب شرب الماء',
              ),
              Tab(
                icon: Icon(Icons.restaurant_rounded),
                text: 'آداب الأكل',
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildList(
              context: context,
              headerTitle: 'سُنن وآداب شرب الماء',
              headerSubtitle:
                  'خطوات بسيطة تُحوّل شرب الماء اليومي إلى عبادة وطاعة تقتدي فيها بالنبي ﷺ.',
              icon: Icons.water_drop_rounded,
              items: _waterAdab,
              onShare: () => _shareSection('آداب شرب الماء', _waterAdab),
            ),
            _buildList(
              context: context,
              headerTitle: 'سُنن وآداب الطعام',
              headerSubtitle:
                  'من هدي النبي ﷺ في الأكل بركةً وصحةً وشكراً لنعم الله.',
              icon: Icons.restaurant_rounded,
              items: _foodAdab,
              onShare: () => _shareSection('آداب الأكل والطعام', _foodAdab),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList({
    required BuildContext context,
    required String headerTitle,
    required String headerSubtitle,
    required IconData icon,
    required List<({String title, String detail})> items,
    required VoidCallback onShare,
  }) {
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
          child: Row(
            children: [
              Icon(icon, color: AppColors.gold, size: 34),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      headerTitle,
                      style: const TextStyle(
                        color: AppColors.gold,
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      headerSubtitle,
                      style: const TextStyle(
                        color: AppColors.cream,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'مشاركة',
                onPressed: onShare,
                icon: const Icon(Icons.share_rounded, color: AppColors.cream),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ...items.map(
          (item) => Card(
            margin: const EdgeInsets.only(bottom: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: AppColors.emerald,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.detail,
                    style: const TextStyle(fontSize: 14, height: 1.6),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
