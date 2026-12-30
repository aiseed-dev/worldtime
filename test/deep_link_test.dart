import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:worldtime/core/services/deep_link_service.dart';
import 'package:worldtime/features/location/services/location_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  String? id(String url) => cityIdFromLink(Uri.parse(url));

  test('Location と Place のリンクから地点 ID を取り出す', () {
    expect(
      id('https://time-j.net/WorldTime/Location/Asia/Tokyo'),
      'Asia/Tokyo',
    );
    expect(
      id('https://www.time-j.net/WorldTime/Place/Asia/Tokyo'),
      'Asia/Tokyo',
    );
    expect(
      id(
        'https://app.time-j.net/WorldTime/Location/America/Indiana/Knox/?a=1#b',
      ),
      'America/Indiana/Knox',
    );
    expect(id('worldtime://WorldTime/Place/Asia/Tokyo'), 'Asia/Tokyo');
  });

  test('都市以外のリンクと不正な ID は受け付けない', () {
    for (final url in [
      'https://time-j.net/',
      'https://time-j.net/WorldTime/LocationIndex',
      'https://time-j.net/WorldTime/Location/Asia',
      'https://time-j.net/WorldTime/Location/Asia/%2E%2E/search',
      'https://time-j.net/WorldTime/Location/A/B/C/D',
    ]) {
      expect(id(url), isNull, reason: url);
    }
  });

  test('アプリに無い都市はサイトの Location のページに送る', () async {
    expect(
      id('https://time-j.net/WorldTime/Place/America/Nipigon'),
      'America/Nipigon',
    );
    await expectLater(
      LocationService.instance.getLocationData('America/Nipigon'),
      throwsException,
    );
    expect(
      cityWebPage('America/Nipigon').toString(),
      'https://time-j.net/WorldTime/Location/America/Nipigon',
    );
  });

  test('アプリにある都市は読み込める', () async {
    final city = await LocationService.instance.getLocationData('Asia/Tokyo');
    expect(city.name, '東京');
  });

  group('サイトに置くファイルとアプリの設定が一致する', () {
    const hosts = {'time-j.net', 'www.time-j.net', 'app.time-j.net'};
    const paths = {'/WorldTime/Location/', '/WorldTime/Place/'};
    String read(String path) => File(path).readAsStringSync();
    Set<String> all(String pattern, String text) =>
        RegExp(pattern).allMatches(text).map((m) => m[1]!).toSet();

    test('iOS', () {
      expect(
        all('applinks:([^<]+)<', read('ios/Runner/Runner.entitlements')),
        hosts,
      );
      final project = read('ios/Runner.xcodeproj/project.pbxproj');
      final team = all(r'DEVELOPMENT_TEAM = (\w+);', project).single;

      final json = jsonDecode(
        read('doc/well-known/apple-app-site-association'),
      );
      final detail = (json['applinks']['details'] as List).single;
      expect(detail['appIDs'], ['$team.net.timej.worldtime']);
      expect(project, contains('= net.timej.worldtime;'));
      expect(
        {for (final c in detail['components'] as List) c['/']},
        {for (final path in paths) '$path*'},
      );
    });

    test('Android', () {
      final manifest = read('android/app/src/main/AndroidManifest.xml');
      expect(all('android:host="([^"]+)"', manifest), containsAll(hosts));
      expect(all('android:pathPrefix="([^"]+)"', manifest), paths);

      final json = jsonDecode(read('doc/well-known/assetlinks.json')) as List;
      final target = json.single['target'];
      expect(target['package_name'], 'net.timej.worldtime');
      expect(
        (target['sha256_cert_fingerprints'] as List).single,
        matches(RegExp(r'^([0-9A-F]{2}:){31}[0-9A-F]{2}$')),
      );
    });

    test('手順書に載せた内容', () {
      final guide = read('doc/deep_links_server_setup.md');
      for (final name in ['apple-app-site-association', 'assetlinks.json']) {
        expect(guide, contains(read('doc/well-known/$name')), reason: name);
      }
    });
  });
}
