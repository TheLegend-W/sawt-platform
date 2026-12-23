import 'package:flutter_test/flutter_test.dart';
import 'package:sawt/features/discovery/domain/query_utils.dart';

void main() {
  group('sanitizeSearchTerm', () {
    test('removes PostgREST-sensitive characters', () {
      expect(sanitizeSearchTerm('a,b(c)'), 'a b c');
      expect(sanitizeSearchTerm('50%*wild'), '50 wild');
      expect(sanitizeSearchTerm('x\\"y'), 'x y');
    });

    test('collapses whitespace and trims', () {
      expect(sanitizeSearchTerm('   hello    world  '), 'hello world');
    });

    test('keeps Arabic text intact', () {
      expect(sanitizeSearchTerm('  أم كلثوم  '), 'أم كلثوم');
    });

    test('caps length at 60 characters', () {
      final long = 'a' * 100;
      expect(sanitizeSearchTerm(long).length, lessThanOrEqualTo(60));
    });

    test('empty input stays empty', () {
      expect(sanitizeSearchTerm('   '), '');
      expect(sanitizeSearchTerm(',()'), '');
    });
  });

  group('onlyUuids', () {
    test('drops anything that is not a UUID', () {
      final ids = [
        '3f2504e0-4f89-11d3-9a0c-0305e82c3301',
        'not-an-id',
        'x),(title.ilike.*',
      ];
      expect(onlyUuids(ids), ['3f2504e0-4f89-11d3-9a0c-0305e82c3301']);
    });
  });

  group('buildFeedOrFilter', () {
    test('empty term produces no filter', () {
      expect(buildFeedOrFilter('', ['3f2504e0-4f89-11d3-9a0c-0305e82c3301']), '');
    });

    test('title only when no singer matches', () {
      expect(buildFeedOrFilter('abc', []), 'title.ilike.*abc*');
    });

    test('adds singer match when valid ids exist', () {
      const id = '3f2504e0-4f89-11d3-9a0c-0305e82c3301';
      expect(
        buildFeedOrFilter('abc', [id]),
        'title.ilike.*abc*,singer_id.in.($id)',
      );
    });
  });
}
