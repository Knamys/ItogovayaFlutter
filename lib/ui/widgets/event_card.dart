import 'package:flutter/material.dart';
import '../../domain/entities/event.dart';
import '../helpers.dart';

const _cardColors = [Color(0xFFEBEEFF), Color(0xFFFCEBEA), Colors.white];

Color eventCardColor(int index) => _cardColors[index % _cardColors.length];

class EventCard extends StatelessWidget {
  const EventCard({
    super.key,
    required this.event,
    required this.color,
    required this.onTap,
  });

  final Event event;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  formatEventDate(event.date).toUpperCase(),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF5C6BC0),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  event.title,
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  '${event.place} · мест: ${event.freeSeats}',
                  style: const TextStyle(color: Colors.black54),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}