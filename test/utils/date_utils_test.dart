import 'package:flutter_test/flutter_test.dart';
import 'package:arise/utils/date_utils.dart';

void main() {
  group('dateKey', () {
    test('füllt Monat und Tag auf zwei Stellen auf', () {
      expect(dateKey(DateTime(2026, 1, 5)), '2026-01-05');
    });

    test('lässt zweistellige Werte unverändert', () {
      expect(dateKey(DateTime(2026, 12, 31)), '2026-12-31');
    });

    test('ignoriert die Uhrzeit', () {
      expect(dateKey(DateTime(2026, 3, 15, 23, 59, 59)), '2026-03-15');
      expect(dateKey(DateTime(2026, 3, 15, 0, 0, 0)), '2026-03-15');
    });

    test('behandelt den Schalttag korrekt', () {
      expect(dateKey(DateTime(2028, 2, 29)), '2028-02-29');
    });
  });

  group('todayKey / yesterdayKey', () {
    test('richten sich nach der gesetzten Uhr', () {
      withFixedClock(DateTime(2026, 3, 15, 10), () {
        expect(todayKey(), '2026-03-15');
        expect(yesterdayKey(), '2026-03-14');
      });
    });

    test('rechnen über die Monatsgrenze zurück', () {
      withFixedClock(DateTime(2026, 3, 1, 10), () {
        expect(yesterdayKey(), '2026-02-28');
      });
    });

    test('rechnen über die Jahresgrenze zurück', () {
      withFixedClock(DateTime(2026, 1, 1, 10), () {
        expect(yesterdayKey(), '2025-12-31');
      });
    });
  });

  group('withFixedClock', () {
    test('stellt die Systemuhr danach wieder her', () {
      final vorher = todayKey();
      withFixedClock(DateTime(1999, 1, 1), () {
        expect(todayKey(), '1999-01-01');
      });
      expect(todayKey(), vorher);
    });

    test('stellt die Uhr auch nach einer Exception wieder her', () {
      final vorher = todayKey();
      expect(
        () => withFixedClock(DateTime(1999, 1, 1), () {
          throw StateError('boom');
        }),
        throwsStateError,
      );
      expect(todayKey(), vorher);
    });
  });

  group('isSameDate', () {
    test('true bei gleichem Tag trotz anderer Uhrzeit', () {
      expect(
        isSameDate(DateTime(2026, 3, 15, 1), DateTime(2026, 3, 15, 23)),
        isTrue,
      );
    });

    test('false bei benachbarten Tagen', () {
      expect(isSameDate(DateTime(2026, 3, 15), DateTime(2026, 3, 16)), isFalse);
    });
  });
}
