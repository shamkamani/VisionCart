import 'package:flutter_test/flutter_test.dart';
// Replace "visioncart" with the name: line in pubspec.yaml, and adjust the path if needed.
import 'package:visioncart/core/utils/validators.dart';

void main() {
  group('Validators.email', () {
    test('rejects null and empty', () {
      expect(Validators.email(null), 'Email is required');
      expect(Validators.email(''), 'Email is required');
    });
    test('rejects invalid formats', () {
      expect(Validators.email('abc'), 'Enter a valid email');
      expect(Validators.email('user@example'), 'Enter a valid email');
      expect(Validators.email('user@.com'), 'Enter a valid email');
    });
    test('accepts valid emails', () {
      expect(Validators.email('user@example.com'), isNull);
      expect(Validators.email('first.last@mail.example.co'), isNull);
    });
  });

  group('Validators.password', () {
    test('rejects null and empty', () {
      expect(Validators.password(null), 'Password is required');
      expect(Validators.password(''), 'Password is required');
    });
    test('rejects short passwords', () {
      expect(Validators.password('Ab1@'), 'Minimum 8 characters');
    });
    test('rejects passwords missing a character class', () {
      const msg = 'Use uppercase, lowercase, number & special char';
      expect(Validators.password('password123'), msg); // no uppercase, no special
      expect(Validators.password('TEST@12345'), msg); // no lowercase
      expect(Validators.password('Test@abcde'), msg); // no digit
      expect(Validators.password('Test12345'), msg); // no special character
    });
    test('accepts a strong password', () {
      expect(Validators.password('Test@12345'), isNull);
    });
  });

  group('Validators.confirmPassword', () {
    test('rejects empty and mismatching values', () {
      expect(Validators.confirmPassword('', 'Test@12345'), 'Please confirm password');
      expect(Validators.confirmPassword('Other@123', 'Test@12345'), 'Passwords do not match');
    });
    test('accepts a match', () {
      expect(Validators.confirmPassword('Test@12345', 'Test@12345'), isNull);
    });
  });

  group('Validators.required', () {
    test('rejects blank values and names the field', () {
      expect(Validators.required(null), 'This field is required');
      expect(Validators.required('   '), 'This field is required');
      expect(Validators.required('', 'City'), 'City is required');
    });
    test('accepts text', () {
      expect(Validators.required('Karachi', 'City'), isNull);
    });
  });

  group('Validators.phone', () {
    test('rejects null and empty', () {
      expect(Validators.phone(null), 'Phone is required');
      expect(Validators.phone(''), 'Phone is required');
    });
    test('rejects wrong formats', () {
      expect(Validators.phone('3001234567'), 'Must be 03XXXXXXXXX');
      expect(Validators.phone('0300123456'), 'Must be 03XXXXXXXXX'); // 10 digits
      expect(Validators.phone('+923001234567'), 'Must be 03XXXXXXXXX');
      expect(Validators.phone('030012345678'), 'Must be 03XXXXXXXXX'); // 12 digits
    });
    test('accepts a Pakistani mobile number', () {
      expect(Validators.phone('03001234567'), isNull);
    });
  });

  group('Validators.username', () {
    test('rejects empty and short names', () {
      expect(Validators.username(''), 'Username required');
      expect(Validators.username('abc'), 'Must be more than 3 characters');
    });
    test('accepts four or more characters', () {
      expect(Validators.username('abcd'), isNull);
    });
  });
}