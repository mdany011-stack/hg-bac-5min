import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hg_bac_5min/models/models.dart';

void main() {
  test('v1 ships two real units with enough cards', () {
    final hist = Unit.fromJson(
      jsonDecode(File('assets/content/histoire_algerie_1945_1989.json').readAsStringSync())
          as Map<String, dynamic>,
    );
    final geo = Unit.fromJson(
      jsonDecode(File('assets/content/geo_puissances.json').readAsStringSync())
          as Map<String, dynamic>,
    );
    expect(hist.subject, Subject.histoire);
    expect(geo.subject, Subject.geo);
    expect(hist.allCards.length, greaterThanOrEqualTo(40));
    expect(geo.allCards.length, greaterThanOrEqualTo(40));
    expect(hist.allCards.length + geo.allCards.length, inInclusiveRange(80, 130));
    for (final c in [...hist.allCards, ...geo.allCards]) {
      expect(c.front.trim(), isNotEmpty);
      expect(c.back.trim(), isNotEmpty);
      expect(c.id, isNotEmpty);
    }
  });
}
