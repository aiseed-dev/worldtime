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
}
