import 'package:booklet_exam/core/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('email', () {
    test('accepts valid email', () => expect(Validators.email('user@mail.kz'), isNull));
    test('rejects invalid email', () => expect(Validators.email('user@'), 'val_email'));
    test('rejects empty email', () => expect(Validators.email('  '), 'val_required'));
  });

  group('password', () {
    test('rejects short password', () => expect(Validators.password('12345'), 'val_password_short'));
    test('accepts 6+ chars', () => expect(Validators.password('123456'), isNull));
    test('confirm must match', () {
      expect(Validators.confirmPassword('abc123', 'abc124'), 'val_password_mismatch');
      expect(Validators.confirmPassword('abc123', 'abc123'), isNull);
    });
  });

  group('integer', () {
    test('rejects text', () => expect(Validators.integer('abc'), 'val_number'));
    test('respects min and max', () {
      expect(Validators.integer('0', min: 1), 'val_number_min');
      expect(Validators.integer('11', max: 10), 'val_number_max');
      expect(Validators.integer('5', min: 1, max: 10), isNull);
    });
    test('allows empty when allowed', () => expect(Validators.integer('', allowEmpty: true), isNull));
  });
}
