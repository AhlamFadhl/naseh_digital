import 'package:flutter_test/flutter_test.dart';
import 'package:naseh_digital/core/utils/formatters.dart';
import 'package:naseh_digital/core/utils/validators.dart';

void main() {
  group('Validators', () {
    test('email', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email(null), isNotNull);
      expect(Validators.email('not-an-email'), isNotNull);
      expect(Validators.email('a.b+c@mail.example.com'), isNull);
    });

    test('required fields', () {
      expect(Validators.password(''), isNotNull);
      expect(Validators.password('x'), isNull);
      expect(Validators.username(''), isNotNull);
      expect(Validators.projectName('p'), isNull);
      expect(Validators.verificationCode(''), isNotNull);
    });

    test('confirmPassword', () {
      expect(Validators.confirmPassword('', 'a'), isNotNull);
      expect(Validators.confirmPassword('b', 'a'), isNotNull);
      expect(Validators.confirmPassword('a', 'a'), isNull);
    });
  });

  group('maskEmail', () {
    test('masks the middle of a long local part', () {
      expect(maskEmail('abcdefgh@mail.com'), 'ab****gh@mail.com');
    });

    test('masks short local parts with 1 visible char', () {
      expect(maskEmail('abc@mail.com'), 'a*c@mail.com');
    });

    test('returns tiny or invalid input unchanged', () {
      expect(maskEmail('a@mail.com'), 'a@mail.com');
      expect(maskEmail('ab@mail.com'), 'ab@mail.com');
      expect(maskEmail(''), '');
      expect(maskEmail('no-at-sign'), 'no-at-sign');
    });
  });

  test('normalizeArabicDigits', () {
    expect(normalizeArabicDigits('٠١٢٣٤٥٦٧٨٩ a1'), '0123456789 a1');
  });
}
