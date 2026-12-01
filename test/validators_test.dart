import 'package:evntly/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('required fields reject blank input', () {
    expect(validateRequired(null), isNotNull);
    expect(validateRequired('   '), isNotNull);
    expect(validateRequired('Hack Night'), isNull);
  });

  test('registration link must be a full web address', () {
    expect(validateRegistrationLink('https://example.com/register'), isNull);
    expect(validateRegistrationLink('  http://example.com  '), isNull);
    expect(validateRegistrationLink(''), 'Required');
    expect(validateRegistrationLink('abc'), isNotNull);
    expect(validateRegistrationLink('example.com'), isNotNull);
    expect(validateRegistrationLink('https://'), isNotNull);
    expect(validateRegistrationLink('ftp://example.com'), isNotNull);
  });

  group('schedule', () {
    final now = DateTime(2026, 5, 1);
    final eventDate = DateTime(2026, 5, 10);

    String? check(DateTime deadline) =>
        validateSchedule(eventDate: eventDate, deadline: deadline, now: now);

    test('accepts a future deadline before the event', () {
      expect(check(DateTime(2026, 5, 8)), isNull);
      expect(check(eventDate), isNull);
    });

    test('rejects a past deadline', () {
      expect(check(DateTime(2026, 4, 30)), isNotNull);
    });

    test('rejects a deadline after the event', () {
      expect(check(DateTime(2026, 5, 11)), isNotNull);
    });
  });
}
