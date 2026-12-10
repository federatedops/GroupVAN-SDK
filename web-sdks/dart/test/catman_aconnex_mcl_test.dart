import 'package:flutter_test/flutter_test.dart';
import 'package:groupvan/groupvan.dart';

void main() {
  test('parses the payload served by POST /v3/catman/aconnex-mcl/preview', () {
    final summary = MclUploadSummary.fromJson({
      'catalogs': [
        {
          'name': 'KOIWH',
          'uploaded_as': 'KOIWH1',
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
      'ignored': [
        {'name': 'BRANDNEW', 'did_you_mean': null},
        {'name': 'BERODIN', 'did_you_mean': 'BERRODIN'},
      ],
    });

    expect(summary.ignored.first.name, 'BRANDNEW');
    expect(summary.ignored.first.didYouMean, isNull);
    expect(summary.ignored.last.didYouMean, 'BERRODIN');
    final koiwh = summary.catalogs.first;
    expect(koiwh.name, 'KOIWH');
    expect(koiwh.uploadedAs, 'KOIWH1');
    expect(summary.catalogs.last.uploadedAs, 'OE');
    expect(koiwh.linesAfter, 586);
    expect(koiwh.added.single.code, 'DEN');
    expect(koiwh.removed.single.description, 'GATES');
    expect(koiwh.changed.single.after, 'WIX FILTRATION');
    expect(summary.catalogs.last.error, 'file is empty');
    expect(summary.catalogs.last.linesAfter, isNull);
  });
}
