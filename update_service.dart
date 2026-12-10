import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class UpdateInfo {
  final String latestVersion;
  final String downloadUrl;
  final String notes;

  const UpdateInfo({
    required this.latestVersion,
    required this.downloadUrl,
    required this.notes,
  });
}

class UpdateService {
  UpdateService._();
  static final UpdateService instance = UpdateService._();

  static const String currentVersion = '1.2.0';
  static const String _latestReleaseApi =
      'https://api.github.com/repos/aaaalmktab-dev/siraj-alyawm/releases/latest';

  Future<UpdateInfo?> checkForUpdate() async {
    try {
      final response = await http
          .get(
            Uri.parse(_latestReleaseApi),
            headers: const {'Accept': 'application/vnd.github+json'},
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode != 200) return null;

      final data = json.decode(response.body) as Map<String, dynamic>;
      final rawTag = (data['tag_name'] as String? ?? '').trim();
      final latest = rawTag.replaceFirst(RegExp(r'^[vV]'), '');
      if (latest.isEmpty || !_isNewer(latest, currentVersion)) {
        return null;
      }

      String downloadUrl = data['html_url'] as String? ??
          'https://github.com/aaaalmktab-dev/siraj-alyawm/releases/latest';
      final assets = data['assets'] as List<dynamic>? ?? [];
      for (final asset in assets) {
        final m = asset as Map<String, dynamic>;
        final name = (m['name'] as String? ?? '').toLowerCase();
        if (name.endsWith('.apk') && m['browser_download_url'] != null) {
          downloadUrl = m['browser_download_url'] as String;
          break;
        }
      }

      return UpdateInfo(
        latestVersion: latest,
        downloadUrl: downloadUrl,
        notes: (data['body'] as String? ?? '').trim(),
      );
    } catch (_) {
      return null;
    }
  }

  bool _isNewer(String latest, String current) {
    final lParts = latest.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final cParts = current.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final len = lParts.length > cParts.length ? lParts.length : cParts.length;
    for (int i = 0; i < len; i++) {
      final l = i < lParts.length ? lParts[i] : 0;
      final c = i < cParts.length ? cParts[i] : 0;
      if (l > c) return true;
      if (l < c) return false;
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
          child: Text(
            info.notes.isNotEmpty
                ? info.notes
                : 'يتوفر إصدار أحدث من تطبيق سِراج اليوم يتضمن تحسينات وإضافات جديدة.',
            style: const TextStyle(height: 1.6),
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
              await launchUrl(uri, mode: LaunchMode.externalApplication);
            },
            icon: const Icon(Icons.download_rounded),
            label: const Text('تحميل التحديث'),
          ),
        ],
      ),
    );
  }
}
