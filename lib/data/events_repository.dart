import 'package:cloud_firestore/cloud_firestore.dart';
import '../domain/entities/event.dart';

class EventsRepository {
  final _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _events =>
      _db.collection('events');

  Stream<List<Event>> watchEvents() {
    return _events
        .orderBy('date')
        .snapshots()
        .map((snapshot) => snapshot.docs.map(Event.fromFirestore).toList());
  }

  Future<void> createEvent(Event event) async {
    await _events.add(event.toJson());
  }

  // запись проверяет повтор и свободные места внутри транзакции
  Future<void> join(String eventId, String uid) {
    final ref = _events.doc(eventId);
    return _db.runTransaction((tx) async {
      final event = Event.fromFirestore(await tx.get(ref));
      if (event.participants.contains(uid)) {
        throw Exception('Вы уже записаны на это мероприятие');
      }
      if (event.freeSeats <= 0) {
        throw Exception('Свободных мест нет');
      }
      tx.update(ref, {
        'participants': FieldValue.arrayUnion([uid]),
      });
    });
  }
}