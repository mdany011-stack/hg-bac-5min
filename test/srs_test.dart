import 'package:flutter_test/flutter_test.dart';
import 'package:hg_bac_5min/data/srs.dart';
import 'package:hg_bac_5min/models/models.dart';

void main() {
  test('knew advances along 1/3/7/16', () {
    final p = CardProgress(cardId: 'x');
    final now = DateTime(2026, 12, 15);
    Srs.apply(p, Grade.knew, now);
    expect(p.intervalDays, 1);
    expect(p.seenCount, 1);
    Srs.apply(p, Grade.knew, now);
    expect(p.intervalDays, 3);
    Srs.apply(p, Grade.knew, now);
    expect(p.intervalDays, 7);
    Srs.apply(p, Grade.knew, now);
    expect(p.intervalDays, 16);
  });

  test('forgot resets to 1 day', () {
    final p = CardProgress(cardId: 'x', mastery: 4, intervalDays: 16);
    Srs.apply(p, Grade.forgot, DateTime(2026, 12, 15));
    expect(p.mastery, 0);
    expect(p.intervalDays, 1);
  });
}
