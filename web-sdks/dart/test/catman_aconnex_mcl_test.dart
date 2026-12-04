import 'package:flutter_test/flutter_test.dart';
import 'package:groupvan/groupvan.dart';

void main() {
  test('parses the payload served by POST /v3/catman/aconnex-mcl/preview', () {
    final summary = MclUploadSummary.fromJson({
      'catalogs': [
        {
          'name': 'KOIWH',
          'status': 'changed',
          'error': null,
          'lines_before': 603,
          'lines_after': 586,
          'added': [
            {'code': 'DEN', 'description': 'DENSO'},
          ],
          'removed': [
            {'code': 'GCH AT 5B', 'description': 'GATES'},
          ],
          'changed': [
            {'code': 'WIX', 'before': 'WIX FILTERS', 'after': 'WIX FILTRATION'},
          ],
        },
        {
          'name': 'OE',
          'status': 'invalid',
          'error': 'file is empty',
          'lines_before': 598,
          'lines_after': null,
          'added': [],
          'removed': [],
          'changed': [],
        },
      ],
      'ignored': ['BRANDNEW'],
    });

    expect(summary.ignored, ['BRANDNEW']);
    final koiwh = summary.catalogs.first;
    expect(koiwh.name, 'KOIWH');
    expect(koiwh.linesAfter, 586);
    expect(koiwh.added.single.code, 'DEN');
    expect(koiwh.removed.single.description, 'GATES');
    expect(koiwh.changed.single.after, 'WIX FILTRATION');
    expect(summary.catalogs.last.error, 'file is empty');
    expect(summary.catalogs.last.linesAfter, isNull);
  });
}
