import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/events_repository.dart';
import '../../domain/entities/event.dart';
import '../helpers.dart';
import 'booking_success_screen.dart';

class EventDetailsScreen extends StatelessWidget {
  const EventDetailsScreen({super.key, required this.event});

  final Event event;

  Future<void> _join(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final repository = context.read<EventsRepository>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await repository.join(event.id, user.uid);
      navigator.pushReplacement(
        MaterialPageRoute(builder: (_) => BookingSuccessScreen(event: event)),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final joined = user != null && event.participants.contains(user.uid);
    final full = event.freeSeats <= 0;
    final description = event.description;

    return Scaffold(
      appBar: AppBar(title: const Text('Сходка')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: ElevatedButton(
            onPressed: joined || full ? null : () => _join(context),
            child: Text(joined
                ? 'Вы записаны'
                : full
                    ? 'Мест нет'
                    : 'Записаться'),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFFB0C4F0),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.title.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        formatEventDate(event.date).toUpperCase(),
                        style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white),
                      ),
                    ],
                  ),
                ),
                CircleAvatar(
                  backgroundColor: const Color(0xFFF4A9B0),
                  child: Text('${event.freeSeats}'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(event.title,
              style:
                  const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(
            description == null || description.isEmpty
                ? 'Описания пока нет'
                : description,
            style: const TextStyle(color: Colors.black54, fontSize: 16),
          ),
          const Divider(height: 32),
          const Text('КОГДА И ГДЕ',
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF5C6BC0))),
          const SizedBox(height: 12),
          Text(formatEventDate(event.date)),
          const SizedBox(height: 8),
          Text(event.place),
          const SizedBox(height: 8),
          Text('${event.freeSeats} из ${event.maxParticipants} мест свободно'),
          const SizedBox(height: 8),
          Text('Организатор: ${event.organizerName}'),
          const SizedBox(height: 8),
          Text(event.isFree ? 'Участие бесплатное' : 'Участие платное'),
        ],
      ),
    );
  }
}