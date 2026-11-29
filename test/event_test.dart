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
  });
}
