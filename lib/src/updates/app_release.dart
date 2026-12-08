import 'app_version.dart';

class AppRelease {
  const AppRelease({required this.version, required this.downloadUrl});

  final AppVersion version;
  final Uri downloadUrl;

  factory AppRelease.fromGithubJson(Map<String, Object?> json) {
    final tag = json['tag_name'];
    final assets = json['assets'];
    if (tag is! String || assets is! List) {
      throw const FormatException('Invalid GitHub release');
    }

    for (final asset in assets) {
      if (asset is! Map) continue;
      final name = asset['name'];
      final rawUrl = asset['browser_download_url'];
      if (name is! String || !name.toLowerCase().endsWith('.apk')) continue;
      if (rawUrl is! String) continue;
      final url = Uri.tryParse(rawUrl);
      if (url == null ||
          url.scheme != 'https' ||
          url.host != 'github.com' ||
          !url.path.startsWith('/Mo7amed-fawzy/Fatla/releases/download/')) {
        continue;
      }
      return AppRelease(version: AppVersion.parse(tag), downloadUrl: url);
    }

    throw const FormatException('No Android APK in GitHub release');
  }
}
