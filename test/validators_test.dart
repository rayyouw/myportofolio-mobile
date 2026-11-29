import 'package:flutter_test/flutter_test.dart';
import 'package:myportofolio_mobile/utils/formatters.dart';
import 'package:myportofolio_mobile/utils/validators.dart';

void main() {
  group('required', () {
    final rule = Validators.required('Name');

    test('rejects null, empty and whitespace-only input', () {
      expect(rule(null), 'Name is required.');
      expect(rule(''), 'Name is required.');
      expect(rule('   '), 'Name is required.');
    });

    test('accepts real text', () {
      expect(rule('Universitas Indonesia'), isNull);
    });
  });

  group('length', () {
    final rule = Validators.length('Title', min: 2, max: 5);

    test('ignores empty input so it can be combined with required', () {
      expect(rule(''), isNull);
    });

    test('enforces minimum and maximum on trimmed text', () {
      expect(rule('a'), contains('at least 2'));
      expect(rule('abcdef'), contains('at most 5'));
      expect(rule('  ab  '), isNull);
    });
  });

  group('url', () {
    test('accepts empty and valid http(s) URLs', () {
      expect(Validators.url(''), isNull);
      expect(Validators.url('https://example.com/demo'), isNull);
      expect(Validators.url('http://my.site'), isNull);
    });

    test('rejects other input', () {
      expect(Validators.url('example'), isNotNull);
      expect(Validators.url('ftp://example.com'), isNotNull);
      expect(Validators.url('https://'), isNotNull);
    });
  });

  group('courses', () {
    test('accepts empty input and normal course names', () {
      expect(Validators.courses(''), isNull);
      expect(Validators.courses('PBP, SDA'), isNull);
    });

    test('rejects a course longer than 255 characters', () {
      expect(Validators.courses('PBP, ${'x' * 256}'), isNotNull);
    });
  });

  group('formatters', () {
    test('formatPeriod uses years and "Now" for ongoing education', () {
      expect(formatPeriod(DateTime(2022, 7), DateTime(2025, 6)), '2022 - 2025');
      expect(formatPeriod(DateTime(2025, 8), null), '2025 - Now');
    });

    test('parseCourses trims and drops empty entries', () {
      expect(parseCourses(' PBP, ,SDA ,'), ['PBP', 'SDA']);
      expect(parseCourses(''), isEmpty);
    });
  });

  group('dates', () {
    final start = DateTime(2023, 8, 1);

    test('requiredDate rejects null', () {
      expect(Validators.requiredDate(null, 'start date'), isNotNull);
      expect(Validators.requiredDate(start, 'start date'), isNull);
    });

    test('dateOrder rejects an end before the start', () {
      expect(Validators.dateOrder(start, DateTime(2023, 7, 31)), isNotNull);
      expect(Validators.dateOrder(start, start), isNull);
      expect(Validators.dateOrder(start, DateTime(2027, 7, 1)), isNull);
      expect(Validators.dateOrder(start, null), isNull);
    });
  });

  test('combine returns the first error', () {
    final rule = Validators.combine([
      Validators.required('Field'),
      Validators.length('Field', min: 3, max: 10),
    ]);
    expect(rule(''), 'Field is required.');
    expect(rule('ab'), contains('at least 3'));
    expect(rule('abc'), isNull);
  });
}
