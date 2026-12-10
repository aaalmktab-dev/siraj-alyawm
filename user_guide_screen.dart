import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class UserGuideScreen extends StatelessWidget {
  const UserGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sections = [
      (
        Icons.mosque_rounded,
        '1. مواقيت الصلاة والتنبيهات',
        '• تعرض الصفحة الرئيسية مواقيت الصلوات الخمس والشروق والعدّاد التنازلي للصلاة القادمة مع التاريخ الهجري.\n'
            '• اضغط على أيقونة الجرس في الأعلى لتفعيل تنبيهات الأذان وأذكار الصباح والمساء أو لإرسال تنبيه تجريبي.\n'
            '• اضغط على أيقونة الموقع لتحديث إحداثياتك عبر الـ GPS (مع وجود القاهرة كخيار افتراضي).'
      ),
      (
        Icons.explore_rounded,
        '2. بوصلة القبلة',
        '• يمكنك فتحها من أيقونة البوصلة في أعلى شاشة المواقيت أو من قائمة «المزيد».\n'
            '• وجّه هاتفك أفقياً وحرّكه بشكل رقم 8 للمعايرة؛ ستتحول الشارة للأخضر عند محاذاة اتجاه الكعبة المشرفة.'
      ),
      (
        Icons.menu_book_rounded,
        '3. القرآن الكريم والتفسير والمشاركة',
        '• يظهر في الأعلى ملخص إحصائيات القرآن (114 سورة، 6236 آية، 86 مكية، 28 مدنية) مع شريط البحث.\n'
            '• عند فتح أي سورة: اضغط على أي آية لعرض التفسير الميسر، أو حفظ موضع القراءة، أو مشاركة الآية.\n'
            '• من شريط السورة العلوي يمكنك تكبير/تصغير الخط، التبديل للخلفية الذهبية الهادئة أو الليلية، وتفعيل لون الكلمات الذهبي.'
      ),
      (
        Icons.auto_awesome_rounded,
        '4. الأذكار والأدعية والسبحة',
        '• مقسّمة إلى تبويبين: «الأذكار والأدعية» و«السبحة الإلكترونية».\n'
            '• اختر القسم (أذكار الصباح، المساء، بعد الصلاة، النوم، أو الأدعية المأثورة)، واضغط على البطاقة للعدّ أو أيقونة المشاركة لإرسالها.'
      ),
      (
        Icons.check_circle_rounded,
        '5. متابع العبادات اليومية',
        '• سجّل إنجازك اليومي للصلوات الخمس والأذكار وورد القرآن والسنن، وتابع نسبة تقدمك وسلسلة أيام الالتزام المتتالية.'
      ),
      (
        Icons.library_books_rounded,
        '6. المكتبة الإسلامية',
        '• افتحها من قائمة «المزيد» للوصول إلى:\n'
            '  - أسماء الله الحسنى مع المعاني والبحث.\n'
            '  - نسب النبي ﷺ كاملاً وخريطة الـ 25 نبياً (اختر اسم النبي عليه السلام لقراءة سيرته وقصته كاملة).\n'
            '  - 200 حديث نبوي شريف بتصحيحها وتخريجها وشرحها.\n'
            '  - المسابقة الدينية (بنك من 1000 سؤال بـ 3 اختيارات).'
      ),
      (
        Icons.palette_outlined,
        '7. المظهر الذهبي المريح للعين',
        '• من «المزيد والإعدادات» اختر الخلفية (تلقائي، كريمي، ذهبي هادئ، داكن) وفعّل خيار «لون ذهبي هادئ للكلمات» متى شئت.'
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('دليل استخدام سِراج اليوم')),
      body: ListView(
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
                Text(
                  'مرحباً بك في سِراج اليوم',
                  style: TextStyle(
                    color: AppColors.gold,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'دليل سريع يوضح لك كيفية الوصول إلى جميع ميزات التطبيق بسهولة وبدون إعلانات.',
                  style: TextStyle(color: AppColors.cream, height: 1.6),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ...sections.map((s) {
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(s.$1, color: AppColors.emerald),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            s.$2,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      s.$3,
                      style: const TextStyle(fontSize: 14.5, height: 1.7),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
