@TestOn('vm')
library;

import 'dart:io';
import 'dart:isolate';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:timezone/src/tzdata/posix_tz.dart';
import 'package:timezone/tzdata.dart' as tzdata;

int utc(int y, int m, int d, [int h = 0, int min = 0]) =>
    DateTime.utc(y, m, d, h, min).millisecondsSinceEpoch ~/ 1000;

void main() {
  group('PosixTz.tryParse', () {
    test('US Eastern', () {
      final tz = PosixTz.tryParse('EST5EDT,M3.2.0,M11.1.0')!;
      expect(tz.stdName, 'EST');
      expect(tz.stdOffset, -5 * 3600);
      expect(tz.dstName, 'EDT');
      expect(tz.dstOffset, -4 * 3600);
      expect(tz.hasRule, isTrue);
      // 2040: second Sunday of March (Mar 11) 02:00 EST, first Sunday of
      // November (Nov 4) 02:00 EDT.
      final t = tz.transitions(2040, 2040);
      expect(t.map((e) => e.at), [utc(2040, 3, 11, 7), utc(2040, 11, 4, 6)]);
      expect(t.map((e) => e.isDst), [true, false]);
    });

    test('southern hemisphere, quoted names and h:mm offsets', () {
      final tz = PosixTz.tryParse(
        '<+1245>-12:45<+1345>,M9.5.0/2:45,M4.1.0/3:45',
      )!;
      expect(tz.stdName, '+1245');
      expect(tz.stdOffset, 12 * 3600 + 45 * 60);
      expect(tz.dstOffset, 13 * 3600 + 45 * 60);
      final t = tz.transitions(2050, 2050);
      // DST ends first in April, starts in September.
      expect(t.map((e) => e.isDst), [false, true]);
      // First Sunday of April 2050 is Apr 3: 03:45 local DST = 14:00 UTC
      // on Apr 2.
      expect(t.first.at, utc(2050, 4, 2, 14));
      // Last Sunday of September 2050 is Sep 25: 02:45 local std = 14:00
      // UTC on Sep 24.
      expect(t.last.at, utc(2050, 9, 24, 14));
    });

    test('negative and 24h transition times', () {
      final tz = PosixTz.tryParse('<-02>2<-01>,M3.5.0/-1,M10.5.0/0')!;
      // Last Sunday of March 2045 is Mar 26; -1:00 means Mar 25 23:00 local
      // (-02) = Mar 26 01:00 UTC.
      expect(tz.transitions(2045, 2045).first.at, utc(2045, 3, 26, 1));

      final eet = PosixTz.tryParse('EET-2EEST,M4.5.5/0,M10.5.4/24')!;
      // Last Thursday of October 2045 is Oct 26; 24:00 local DST (+3) =
      // Oct 27 00:00 local = Oct 26 21:00 UTC.
      expect(eet.transitions(2045, 2045).last.at, utc(2045, 10, 26, 21));
    });

    test('Julian and zero-based day rules', () {
      // J60 is always March 1; 59 is March 1 only in leap years.
      final j = PosixTz.tryParse('AAA0BBB,J60/0,J300/0')!;
      expect(j.transitions(2048, 2048).first.at, utc(2048, 3, 1));
      expect(j.transitions(2049, 2049).first.at, utc(2049, 3, 1));
      final n = PosixTz.tryParse('AAA0BBB,59/0,300/0')!;
      expect(n.transitions(2048, 2048).first.at, utc(2048, 2, 29));
      expect(n.transitions(2049, 2049).first.at, utc(2049, 3, 1));
    });

    test('default DST offset and no rule', () {
      expect(PosixTz.tryParse('CET-1CEST,M3.5.0,M10.5.0/3')!.dstOffset, 7200);
      final fixed = PosixTz.tryParse('<+09>-9')!;
      expect(fixed.hasRule, isFalse);
      expect(fixed.transitions(2040, 2050), isEmpty);
    });

    test('malformed strings', () {
      for (final s in ['', 'E5', 'EST', 'EST5EDT,M13.1.0,M11.1.0', 'EST5x']) {
        expect(PosixTz.tryParse(s), isNull, reason: s);
      }
    });
  });

  group('Location.fromBytes footer expansion', () {
    late List<int> eastern;

    setUpAll(() async {
      final packageUri = Uri(scheme: 'package', path: 'timezone/timezone.dart');
      final packagePath = p.dirname(
        p.dirname((await Isolate.resolvePackageUri(packageUri))!.toFilePath()),
      );
      eastern = await File(
        p.join(packagePath, 'test', 'data/US/Eastern'),
      ).readAsBytes();
    });

    test('is off by default', () {
      final loc = tzdata.Location.fromBytes('US/Eastern', eastern);
      expect(loc.transitionAt.last, lessThan(utc(2038, 1, 1)));
    });

    test('continues DST after the last explicit transition', () {
      final plain = tzdata.Location.fromBytes('US/Eastern', eastern);
      final loc = tzdata.Location.fromBytes(
        'US/Eastern',
        eastern,
        expandFooterUntilYear: 2100,
      );
      // Explicit transitions are kept unchanged.
      expect(
        loc.transitionAt.sublist(0, plain.transitionAt.length),
        plain.transitionAt,
      );
      expect(loc.transitionAt.last, utc(2100, 11, 7, 6));
      // 2040-07-01 is EDT.
      final i = loc.transitionAt.lastIndexWhere((t) => t <= utc(2040, 7, 1));
      final zone = loc.zones[loc.transitionZone[i]];
      expect(zone.isDst, isTrue);
      expect(zone.offset, -4 * 3600);
      expect(loc.abbreviations[zone.abbreviationIndex], 'EDT');
      // Generated transitions alternate and are strictly increasing.
      for (
        var k = plain.transitionAt.length;
        k < loc.transitionAt.length;
        k++
      ) {
        expect(loc.transitionAt[k], greaterThan(loc.transitionAt[k - 1]));
        expect(
          loc.zones[loc.transitionZone[k]].isDst,
          isNot(loc.zones[loc.transitionZone[k - 1]].isDst),
        );
      }
    });
  });

  // Compares the generated transitions with zic's own output. Set
  // TZ_FAT_DIR to a zoneinfo tree compiled with `zic -b fat` and
  // TZ_RANGE_DIR to the same data compiled with `zic -b fat -r /@<epoch>`,
  // where <epoch> is 2100-01-01T00:00:00Z (4102444800).
  final fatDir = Platform.environment['TZ_FAT_DIR'];
  final rangeDir = Platform.environment['TZ_RANGE_DIR'];
  test(
    'matches zic output for every zone through 2099',
    () {
      var checked = 0;
      for (final f in Directory(fatDir!).listSync(recursive: true)) {
        if (f is! File) continue;
        final name = p.relative(f.path, from: fatDir);
        final bytes = f.readAsBytesSync();
        if (bytes.length < 4 || String.fromCharCodes(bytes, 0, 4) != 'TZif') {
          continue;
        }
        final ours = tzdata.Location.fromBytes(
          name,
          bytes,
          expandFooterUntilYear: 2099,
        );
        final zic = tzdata.Location.fromBytes(
          name,
          File(p.join(rangeDir!, name)).readAsBytesSync(),
        );

        List<String> describe(tzdata.Location l) => [
          for (var k = 0; k < l.transitionAt.length; k++)
            if (l.transitionAt[k] < 4102444800)
              () {
                final z = l.zones[l.transitionZone[k]];
                return '${l.transitionAt[k]} ${z.offset} ${z.isDst} '
                    '${l.abbreviations[z.abbreviationIndex]}';
              }(),
        ];
        expect(describe(ours), describe(zic), reason: name);
        checked++;
      }
      expect(checked, greaterThan(300));
    },
    skip: fatDir == null || rangeDir == null
        ? 'set TZ_FAT_DIR and TZ_RANGE_DIR'
        : false,
  );
}
