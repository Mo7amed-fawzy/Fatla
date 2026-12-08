import 'dart:convert';
import 'dart:io';

import 'app_release.dart';

class GithubUpdateService {
  const GithubUpdateService();

  static final _latestReleaseUrl = Uri.https(
    'api.github.com',
    '/repos/Mo7amed-fawzy/Fatla/releases/latest',
  );

  Future<AppRelease?> latestRelease() async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 10);
    try {
      final request = await client
          .getUrl(_latestReleaseUrl)
          .timeout(const Duration(seconds: 15));
      request.headers.set(HttpHeaders.userAgentHeader, 'Fatla Android');
      request.headers.set(
        HttpHeaders.acceptHeader,
        'application/vnd.github+json',
      );
      final response = await request.close().timeout(
        const Duration(seconds: 20),
      );
      if (response.statusCode == HttpStatus.notFound) return null;
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException('GitHub returned ${response.statusCode}');
      }
      final body = await utf8.decoder
          .bind(response)
          .join()
          .timeout(const Duration(seconds: 20));
      final json = jsonDecode(body);
      if (json is! Map<String, dynamic>) {
        throw const FormatException('Invalid GitHub release');
      }
      return AppRelease.fromGithubJson(json);
    } finally {
      client.close(force: true);
    }
  }
}
