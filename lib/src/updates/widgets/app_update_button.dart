import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_release.dart';
import '../app_version.dart';
import '../github_update_service.dart';

class AppUpdateButton extends StatefulWidget {
  const AppUpdateButton({super.key});

  @override
  State<AppUpdateButton> createState() => _AppUpdateButtonState();
}

class _AppUpdateButtonState extends State<AppUpdateButton> {
  bool _checking = false;

  Future<void> _showMessage(String title, String message) async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('تمام'),
          ),
        ],
      ),
    );
  }

  Future<void> _showUpdate(AppRelease release) async {
    final download = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تحديث جديد متاح'),
        content: Text(
          'الإصدار ${release.version} متاح. هيفتح المتصفح لتنزيل النسخة، وبعد التنزيل ثبّتها لتحديث التطبيق.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('لاحقًا'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('تنزيل التحديث'),
          ),
        ],
      ),
    );
    if (download != true || !mounted) return;
    try {
      final opened = await launchUrl(
        release.downloadUrl,
        mode: LaunchMode.externalApplication,
      );
      if (!opened) throw StateError('Could not open update URL');
    } catch (_) {
      if (mounted) {
        await _showMessage(
          'تعذر فتح التحميل',
          'حاول مرة تانية بعد التأكد من وجود متصفح.',
        );
      }
    }
  }

  Future<void> _checkForUpdate() async {
    if (_checking) return;
    setState(() => _checking = true);
    try {
      final release = await const GithubUpdateService().latestRelease();
      if (!mounted) return;
      if (release == null) {
        await _showMessage('تحديث التطبيق', 'لسه مفيش نسخة منشورة على GitHub.');
        return;
      }
      final packageInfo = await PackageInfo.fromPlatform();
      if (!mounted) return;
      final installedVersion = AppVersion.parse(
        '${packageInfo.version}+${packageInfo.buildNumber}',
      );
      if (release.version.compareTo(installedVersion) <= 0) {
        await _showMessage(
          'التطبيق محدّث',
          'نسختك هي الأحدث: $installedVersion',
        );
      } else {
        await _showUpdate(release);
      }
    } catch (_) {
      if (mounted) {
        await _showMessage('تعذر فحص التحديث', 'اتأكد من الإنترنت وحاول تاني.');
      }
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'تحديث التطبيق',
    onPressed: _checking ? null : _checkForUpdate,
    icon: _checking
        ? const SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : const Icon(Icons.system_update_alt),
  );
}
