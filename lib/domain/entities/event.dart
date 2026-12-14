import 'package:cloud_firestore/cloud_firestore.dart';

enum EventCategory {
  museum('Музеи'),
  park('Парки'),
  other('Другое');

  const EventCategory(this.label);
  final String label;
}

class Event {
  const Event({
    required this.id,
    required this.title,
    required this.category,
    required this.date,
    required this.place,
    required this.maxParticipants,
    required this.isFree,
    required this.organizerId,
    required this.organizerName,
    this.participants = const [],
    this.description,
  });

  factory Event.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return Event(
      id: doc.id,
      title: data['title'] as String? ?? '',
      description: data['description'] as String?,
      category:
          EventCategory.values.byName(data['category'] as String? ?? 'other'),
      date: (data['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      place: data['place'] as String? ?? '',
      maxParticipants: (data['maxParticipants'] as num?)?.toInt() ?? 0,
      isFree: data['isFree'] as bool? ?? true,
      organizerId: data['organizerId'] as String? ?? '',
      organizerName: data['organizerName'] as String? ?? '',
      participants: List<String>.from(data['participants'] as List? ?? []),
    );
  }

  final String id;
  final String title;
  final String? description;
  final EventCategory category;
  final DateTime date;
  final String place;
  final int maxParticipants;
  final bool isFree;
  final String organizerId;
  final String organizerName;
  final List<String> participants;

  int get freeSeats => maxParticipants - participants.length;

  // id не отправляем: его выдаёт Firestore
  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description ?? '',
      'category': category.name,
      'date': Timestamp.fromDate(date),
      'place': place,
      'maxParticipants': maxParticipants,
      'isFree': isFree,
      'organizerId': organizerId,
      'organizerName': organizerName,
      'participants': participants,
    };
  }
}