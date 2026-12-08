import 'package:fatla/src/updates/app_release.dart';
import 'package:fatla/src/updates/app_version.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('compares GitHub tags with installed app versions', () {
    final installed = AppVersion.parse('1.3.0+4');
    expect(AppVersion.parse('v1.3.1+5').compareTo(installed), greaterThan(0));
    expect(AppVersion.parse('v1.3.0+4').compareTo(installed), 0);
    expect(AppVersion.parse('v1.2.9+99').compareTo(installed), lessThan(0));
  });

  test('accepts only an APK asset from the configured GitHub repository', () {
    final release = AppRelease.fromGithubJson({
      'tag_name': 'v1.3.1+5',
      'assets': [
        {
          'name': 'fatla-1.3.1.apk',
          'browser_download_url':
              'https://github.com/Mo7amed-fawzy/Fatla/releases/download/v1.3.1%2B5/fatla-1.3.1.apk',
        },
      ],
    });

    expect(
      release.version.compareTo(AppVersion.parse('1.3.0+4')),
      greaterThan(0),
    );
    expect(release.downloadUrl.host, 'github.com');
    expect(
      () => AppRelease.fromGithubJson({
        'tag_name': 'v1.3.1+5',
        'assets': [
          {
            'name': 'fatla-1.3.1.apk',
            'browser_download_url': 'https://example.com/fatla-1.3.1.apk',
          },
        ],
      }),
      throwsFormatException,
    );
  });
}
