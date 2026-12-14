import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_theme.dart';

/// مدينة مصرية بإحداثياتها، تُستخدم لحساب مواقيت الصلاة واتجاه القبلة.
class EgyptCity {
  final String name;
  final String governorate;
  final double latitude;
  final double longitude;

  const EgyptCity(this.name, this.governorate, this.latitude, this.longitude);
}

/// محافظات مصر ومدنها الرئيسية.
/// الإحداثيات مأخوذة من قاعدة GeoNames عبر واجهة Open-Meteo للترميز الجغرافي.
const List<EgyptCity> egyptCities = [
  // عواصم المحافظات
  EgyptCity('القاهرة', 'القاهرة', 30.0626, 31.2497),
  EgyptCity('الجيزة', 'الجيزة', 30.0094, 31.2086),
  EgyptCity('الإسكندرية', 'الإسكندرية', 31.2018, 29.9158),
  EgyptCity('المنصورة', 'الدقهلية', 31.0364, 31.3807),
  EgyptCity('طنطا', 'الغربية', 30.7885, 31.0019),
  EgyptCity('الزقازيق', 'الشرقية', 30.5877, 31.5020),
  EgyptCity('بنها', 'القليوبية', 30.4598, 31.1842),
  EgyptCity('شبين الكوم', 'المنوفية', 30.5526, 31.0090),
  EgyptCity('دمنهور', 'البحيرة', 31.0341, 30.4682),
  EgyptCity('كفر الشيخ', 'كفر الشيخ', 31.1117, 30.9399),
  EgyptCity('دمياط', 'دمياط', 31.4165, 31.8133),
  EgyptCity('بورسعيد', 'بورسعيد', 31.2653, 32.3019),
  EgyptCity('الإسماعيلية', 'الإسماعيلية', 30.6043, 32.2722),
  EgyptCity('السويس', 'السويس', 29.9737, 32.5263),
  EgyptCity('الفيوم', 'الفيوم', 29.3100, 30.8418),
  EgyptCity('بني سويف', 'بني سويف', 29.0744, 31.0979),
  EgyptCity('المنيا', 'المنيا', 28.0919, 30.7581),
  EgyptCity('أسيوط', 'أسيوط', 27.1810, 31.1837),
  EgyptCity('سوهاج', 'سوهاج', 26.5570, 31.6948),
  EgyptCity('قنا', 'قنا', 26.1642, 32.7267),
  EgyptCity('الأقصر', 'الأقصر', 25.6989, 32.6421),
  EgyptCity('أسوان', 'أسوان', 24.0908, 32.8994),
  EgyptCity('الغردقة', 'البحر الأحمر', 27.2574, 33.8129),
  EgyptCity('مرسى مطروح', 'مطروح', 31.3529, 27.2372),
  EgyptCity('العريش', 'شمال سيناء', 31.1316, 33.7984),
  EgyptCity('الطور', 'جنوب سيناء', 28.2417, 33.6222),
  EgyptCity('الخارجة', 'الوادي الجديد', 25.4510, 30.5465),
  // مدن رئيسية
  EgyptCity('شبرا الخيمة', 'القليوبية', 30.1251, 31.2505),
  EgyptCity('المحلة الكبرى', 'الغربية', 30.9706, 31.1669),
  EgyptCity('السادس من أكتوبر', 'الجيزة', 29.9464, 30.9169),
  EgyptCity('الشيخ زايد', 'الجيزة', 30.0200, 31.0000),
  EgyptCity('العاشر من رمضان', 'الشرقية', 30.2964, 31.7463),
  EgyptCity('شرم الشيخ', 'جنوب سيناء', 27.9158, 34.3299),
  EgyptCity('دهب', 'جنوب سيناء', 28.4821, 34.4950),
  EgyptCity('نويبع', 'جنوب سيناء', 29.0468, 34.6634),
  EgyptCity('سفاجا', 'البحر الأحمر', 26.7491, 33.9389),
  EgyptCity('مرسى علم', 'البحر الأحمر', 25.0631, 34.8901),
  EgyptCity('رأس غارب', 'البحر الأحمر', 28.3583, 33.0783),
  EgyptCity('القصير', 'البحر الأحمر', 26.1061, 34.2772),
  EgyptCity('العين السخنة', 'السويس', 29.6002, 32.3167),
  EgyptCity('العلمين', 'مطروح', 30.8301, 28.9550),
  EgyptCity('سيوة', 'مطروح', 29.2032, 25.5196),
  EgyptCity('ملوي', 'المنيا', 27.7326, 30.8413),
  EgyptCity('سمالوط', 'المنيا', 28.3121, 30.7101),
  EgyptCity('أخميم', 'سوهاج', 26.5622, 31.7457),
  EgyptCity('جرجا', 'سوهاج', 26.3372, 31.8929),
  EgyptCity('إدفو', 'أسوان', 24.9792, 32.8772),
  EgyptCity('كوم أمبو', 'أسوان', 24.4767, 32.9463),
  EgyptCity('أرمنت', 'الأقصر', 25.6199, 32.5431),
  EgyptCity('بلبيس', 'الشرقية', 30.4204, 31.5622),
  EgyptCity('ميت غمر', 'الدقهلية', 30.7152, 31.2592),
  EgyptCity('طلخا', 'الدقهلية', 31.0539, 31.3779),
  EgyptCity('السنبلاوين', 'الدقهلية', 30.8825, 31.4627),
  EgyptCity('منوف', 'المنوفية', 30.4660, 30.9320),
  EgyptCity('أشمون', 'المنوفية', 30.2974, 30.9764),
  EgyptCity('قويسنا', 'المنوفية', 30.5648, 31.1578),
  EgyptCity('تلا', 'المنوفية', 30.6798, 30.9436),
  EgyptCity('كفر الزيات', 'الغربية', 30.8248, 30.8180),
  EgyptCity('زفتى', 'الغربية', 30.7142, 31.2443),
];

enum LocationMode { gps, city }

/// الموقع المستخدم حالياً في حساب المواقيت والقبلة.
class SavedLocation {
  final LocationMode mode;
  final double latitude;
  final double longitude;
  final String label;

  const SavedLocation({
    required this.mode,
    required this.latitude,
    required this.longitude,
    required this.label,
  });

  bool get isCity => mode == LocationMode.city;

  /// الاحتياطي القديم: القاهرة، يُستخدم فقط عند تعذّر الوصول إلى GPS.
  static const SavedLocation cairoFallback = SavedLocation(
    mode: LocationMode.gps,
    latitude: 30.0444,
    longitude: 31.2357,
    label: 'القاهرة، مصر (افتراضي)',
  );
}

/// حفظ وقراءة المدينة المختارة في SharedPreferences.
class LocationStore {
  LocationStore._();

  static const String _keyMode = 'location_mode';
  static const String _keyLat = 'location_city_lat';
  static const String _keyLng = 'location_city_lng';
  static const String _keyName = 'location_city_name';
  static const String _keyGov = 'location_city_gov';

  static String labelFor(EgyptCity city) {
    if (city.governorate.isEmpty || city.governorate == city.name) {
      return '${city.name}، مصر';
    }
    return '${city.name}، ${city.governorate}';
  }

  /// ترجع المدينة المحفوظة، أو null إذا كان المستخدم على وضع GPS.
  static Future<SavedLocation?> load() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString(_keyMode) != 'city') return null;
    final lat = prefs.getDouble(_keyLat);
    final lng = prefs.getDouble(_keyLng);
    final name = prefs.getString(_keyName);
    if (lat == null || lng == null || name == null || name.isEmpty) {
      return null;
    }
    final gov = prefs.getString(_keyGov) ?? '';
    final label = (gov.isEmpty || gov == name) ? '$name، مصر' : '$name، $gov';
    return SavedLocation(
      mode: LocationMode.city,
      latitude: lat,
      longitude: lng,
      label: label,
    );
  }

  static Future<void> saveCity(EgyptCity city) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyMode, 'city');
    await prefs.setDouble(_keyLat, city.latitude);
    await prefs.setDouble(_keyLng, city.longitude);
    await prefs.setString(_keyName, city.name);
    await prefs.setString(_keyGov, city.governorate);
  }

  static Future<void> useGps() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyMode, 'gps');
  }
}

/// نتيجة اختيار الموقع من قائمة المدن.
class LocationChoice {
  final bool useGps;
  final EgyptCity? city;

  const LocationChoice.gps()
      : useGps = true,
        city = null;

  const LocationChoice.city(EgyptCity this.city) : useGps = false;
}

String _normalizeArabic(String input) {
  var s = input.trim();
  const diacritics = ['\u064B', '\u064C', '\u064D', '\u064E', '\u064F',
      '\u0650', '\u0651', '\u0652', '\u0640'];
  for (final d in diacritics) {
    s = s.replaceAll(d, '');
  }
  s = s
      .replaceAll('أ', 'ا')
      .replaceAll('إ', 'ا')
      .replaceAll('آ', 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه');
  return s.toLowerCase();
}

/// قائمة اختيار المدينة: بحث + العودة إلى GPS.
/// ترجع null إذا أُغلقت القائمة دون اختيار.
Future<LocationChoice?> showEgyptCityPicker(BuildContext context) {
  return showModalBottomSheet<LocationChoice>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => const _CityPickerSheet(),
  );
}

class _CityPickerSheet extends StatefulWidget {
  const _CityPickerSheet();

  @override
  State<_CityPickerSheet> createState() => _CityPickerSheetState();
}

class _CityPickerSheetState extends State<_CityPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _normalizeArabic(_query);
    final filtered = q.isEmpty
        ? egyptCities
        : egyptCities
            .where((c) =>
                _normalizeArabic(c.name).contains(q) ||
                _normalizeArabic(c.governorate).contains(q))
            .toList();

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.82,
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 14, 20, 4),
              child: Text(
                'اختيار المدينة',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: TextField(
                autofocus: false,
                decoration: InputDecoration(
                  hintText: 'ابحث باسم المدينة أو المحافظة...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (val) => setState(() => _query = val),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.my_location_rounded,
                  color: AppColors.emerald),
              title: const Text('موقعي الحالي (GPS)'),
              subtitle: const Text('تحديد الموقع تلقائياً من الهاتف'),
              onTap: () =>
                  Navigator.pop(context, const LocationChoice.gps()),
            ),
            const Divider(height: 1),
            Expanded(
              child: filtered.isEmpty
                  ? const Center(child: Text('لا توجد مدينة بهذا الاسم'))
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 16),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final city = filtered[index];
                        final sameGovernorate =
                            city.governorate == city.name;
                        return ListTile(
                          leading: const Icon(Icons.location_city_rounded,
                              color: AppColors.gold),
                          title: Text(city.name),
                          subtitle: sameGovernorate
                              ? null
                              : Text('محافظة ${city.governorate}'),
                          onTap: () => Navigator.pop(
                            context,
                            LocationChoice.city(city),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
