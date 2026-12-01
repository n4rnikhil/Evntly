import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:evntly/models/event.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final eventDate = DateTime(2026, 5, 10, 9);
  final deadline = DateTime(2026, 5, 8, 23, 59);

  Event buildEvent() => Event(
        id: 'test-id',
        title: 'HackSRM',
        description: '36 hour hackathon',
        category: 'Hackathons',
        date: eventDate,
        registrationDeadline: deadline,
        location: 'Main Campus',
        registrationLink: 'https://example.com',
        imageUrl: 'https://example.com/poster.jpg',
        submittedBy: 'user-1',
        createdAt: DateTime(2026, 5, 1),
      );

  group('Event', () {
    test('new events default to unpublished review state', () {
      final event = buildEvent();

      expect(event.status, 'pending');
      expect(event.isFeatured, isFalse);
      expect(event.isActive, isTrue);
      expect(event.rejectionReason, isNull);
    });

    test('toMap uses the Firestore field names and types', () {
      final map = buildEvent().toMap();

      expect(map['date'], Timestamp.fromDate(eventDate));
      expect(map['lastDateToRegister'], Timestamp.fromDate(deadline));
      expect(map.containsKey('registrationDeadline'), isFalse);
      expect(map.containsKey('id'), isFalse);
      expect(map['status'], 'pending');
      expect(map['submittedBy'], 'user-1');
    });

    test('search matches title and location, ignoring case and extra spaces', () {
      final event = buildEvent();

      expect(event.matchesQuery('hacksrm'), isTrue);
      expect(event.matchesQuery('  MAIN campus '), isTrue);
      expect(event.matchesQuery(''), isTrue);
      expect(event.matchesQuery('robotics'), isFalse);
    });

    test('is closing soon only in the last 48 open hours', () {
      final event = buildEvent();
      DateTime before(Duration d) => deadline.subtract(d);

      expect(event.isClosingSoon(before(const Duration(hours: 49))), isFalse);
      expect(event.isClosingSoon(before(const Duration(hours: 47))), isTrue);
      expect(event.isClosingSoon(before(const Duration(minutes: 1))), isTrue);
    });

    test('closes at the deadline and stops showing as closing soon', () {
      final event = buildEvent();
      final later = deadline.add(const Duration(days: 1));

      expect(event.isRegistrationClosed(deadline.subtract(const Duration(seconds: 1))), isFalse);
      expect(event.isRegistrationClosed(deadline), isTrue);
      expect(event.isRegistrationClosed(later), isTrue);
      expect(event.isClosingSoon(later), isFalse);
    });
  });
}
