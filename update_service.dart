import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class UpdateInfo {
  final String latestVersion;
  final String downloadUrl;
  final String notes;
  final bool isApk;

  const UpdateInfo({
    required this.latestVersion,
    required this.downloadUrl,
    required this.notes,
    this.isApk = true,
  });
}

enum UpdateStatus {
  /// يوجد إصدار أحدث على صفحة الإصدارات.
  updateAvailable,

  /// الخادم ردّ بنجاح وأكّد أن الإصدار المنشور ليس أحدث من الحالي.
  upToDate,

  /// لا يوجد أي إصدار منشور بعد (ردّ 404 من صفحة الإصدارات).
  noReleasePublished,

  /// تعذّر إكمال الفحص (شبكة أو خادم). لا يعني أبداً أن التطبيق محدّث.
  failed,
}

class UpdateCheckResult {
  final UpdateStatus status;
  final UpdateInfo? info;
  final String? detail;

  const UpdateCheckResult(this.status, {this.info, this.detail});

  bool get hasUpdate => status == UpdateStatus.updateAvailable;

  /// رسالة عربية واضحة لكل حالة، حتى لا يُقال للمستخدم إنه محدّث
  /// وهو ليس كذلك عند فشل الفحص.
  String get message {
    switch (status) {
      case UpdateStatus.updateAvailable:
        return 'يتوفر إصدار أحدث (${info?.latestVersion ?? ''}) من تطبيق سِراج اليوم.';
      case UpdateStatus.upToDate:
        return 'أنت تستخدم أحدث إصدار متاح (${UpdateService.currentVersion}).';
      case UpdateStatus.noReleasePublished:
        return 'لم يُنشر أي إصدار على صفحة الإصدارات بعد.';
      case UpdateStatus.failed:
        return 'تعذّر إكمال التحقق من التحديث. تأكد من اتصالك بالإنترنت وحاول مرة أخرى.';
    }
  }
}

class UpdateService {
  UpdateService._();
  static final UpdateService instance = UpdateService._();

  /// رقم إصدار التطبيق الحالي. يُقرأ من التطبيق نفسه عند بدء التشغيل عبر
  /// PackageInfo، فلم يبقَ رقم مكتوب يدوياً يمكن أن يُنسى تحديثه.
  static String currentVersion = '0.0.0';

  /// يُستدعى مرة واحدة عند بدء التشغيل قبل أي فحص تحديث.
  static Future<void> loadVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (info.version.isNotEmpty) currentVersion = info.version;
    } catch (_) {
      // لو تعذّرت القراءة يبقى الرقم 0.0.0، فيعرض التطبيق تحديثاً بدل أن
      // يقول للمستخدم إنه محدّث وهو ليس كذلك.
    }
  }

  static const String _webRepo =
      'https://github.com/aaalmktab-dev/siraj-alyawm';
  static const String _latestReleaseApi =
      'https://api.github.com/repos/aaalmktab-dev/siraj-alyawm/releases/latest';

  Future<UpdateCheckResult> checkForUpdate() async {
    http.Response response;
    try {
      response = await http.get(
        Uri.parse(_latestReleaseApi),
        headers: const {'Accept': 'application/vnd.github+json'},
      ).timeout(const Duration(seconds: 8));
    } catch (_) {
      // فشل شبكة: لا نستنتج أن التطبيق محدّث.
      return const UpdateCheckResult(UpdateStatus.failed, detail: 'network');
    }

    if (response.statusCode == 404) {
      return const UpdateCheckResult(UpdateStatus.noReleasePublished);
    }
    if (response.statusCode != 200) {
      return UpdateCheckResult(
        UpdateStatus.failed,
        detail: 'HTTP ${response.statusCode}',
      );
    }

    Map<String, dynamic> data;
    try {
      data = json.decode(response.body) as Map<String, dynamic>;
    } catch (_) {
      return const UpdateCheckResult(UpdateStatus.failed, detail: 'bad json');
    }

    final rawTag = (data['tag_name'] as String? ?? '').trim();
    final latest = _cleanVersion(rawTag);
    if (latest.isEmpty) {
      return const UpdateCheckResult(UpdateStatus.failed, detail: 'no tag');
    }

    if (!isNewer(latest, currentVersion)) {
      return UpdateCheckResult(UpdateStatus.upToDate, detail: latest);
    }

    // رابط تحميل APK الخاص بهذا الإصدار تحديداً (وليس صفحة /latest العامة).
    String? apkUrl;
    final assets = data['assets'];
    if (assets is List) {
      for (final asset in assets) {
        if (asset is! Map) continue;
        final name = (asset['name'] as String? ?? '').toLowerCase();
        final url = asset['browser_download_url'] as String?;
        if (url == null || url.isEmpty || !name.endsWith('.apk')) continue;
        apkUrl ??= url;
        if (name.contains(latest)) {
          apkUrl = url;
          break;
        }
      }
    }

    final htmlUrl = data['html_url'] as String?;
    final releasePage = (htmlUrl != null && htmlUrl.isNotEmpty)
        ? htmlUrl
        : '$_webRepo/releases/tag/$rawTag';

    return UpdateCheckResult(
      UpdateStatus.updateAvailable,
      info: UpdateInfo(
        latestVersion: latest,
        downloadUrl: apkUrl ?? releasePage,
        notes: (data['body'] as String? ?? '').trim(),
        isApk: apkUrl != null,
      ),
    );
  }

  /// يزيل بادئة v ولاحقة البناء (+7) واللاحقة النصية (-beta).
  static String _cleanVersion(String raw) {
    var v = raw.trim();
    while (v.startsWith('v') || v.startsWith('V')) {
      v = v.substring(1);
    }
    v = v.split('+').first;
    v = v.split('-').first;
    return v.trim();
  }

  static List<int> _parts(String version) {
    final parts = <int>[];
    for (final piece in _cleanVersion(version).split('.')) {
      final match = RegExp(r'\d+').firstMatch(piece);
      parts.add(match == null ? 0 : int.parse(match.group(0)!));
    }
    return parts;
  }

  /// مقارنة رقمية للإصدارات: 1.3.10 أحدث من 1.3.9 (وليست مقارنة نصية).
  static bool isNewer(String candidate, String current) {
    final a = _parts(candidate);
    final b = _parts(current);
    if (a.isEmpty || b.isEmpty) return false;
    final len = a.length > b.length ? a.length : b.length;
    for (var i = 0; i < len; i++) {
      final x = i < a.length ? a[i] : 0;
      final y = i < b.length ? b[i] : 0;
      if (x > y) return true;
      if (x < y) return false;
    }
    return false;
  }

  Future<void> showUpdateDialog(
    BuildContext context,
    UpdateInfo info,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('تحديث جديد متاح (${info.latestVersion})'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'الإصدار الجديد: ${info.latestVersion}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text(
                info.notes.isNotEmpty
                    ? info.notes
                    : 'يتوفر إصدار أحدث من تطبيق سِراج اليوم يتضمن تحسينات وإضافات جديدة.',
                style: const TextStyle(height: 1.6),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('لاحقاً'),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              Navigator.pop(ctx);
              final uri = Uri.parse(info.downloadUrl);
              try {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              } catch (_) {
                // إن تعذّر فتح المتصفح لا نفعل شيئاً آخر
              }
            },
            icon: const Icon(Icons.download_rounded),
            label: const Text('تحميل التحديث'),
          ),
        ],
      ),
    );
  }
}
