import 'package:flutter_test/flutter_test.dart';
import 'package:sawt_admin/data/admin_repository.dart';

void main() {
  test('sanitize removes filter-breaking characters', () {
    expect(AdminRepository.sanitize('a,b(c)*'), 'a b c');
    expect(AdminRepository.sanitize('  hi  '), 'hi');
  });
}
