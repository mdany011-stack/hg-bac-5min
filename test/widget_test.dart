import 'package:flutter_test/flutter_test.dart';
import 'package:hg_bac_5min/l10n/strings.dart';

void main() {
  test('Arabic UI strings exist', () {
    final s = S(true);
    expect(s.t('appName'), contains('5'));
    expect(s.t('ok'), isNotEmpty);
  });
}
