import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../domain/entities/event.dart';
import '../helpers.dart';
import 'event_details_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.events});

  final List<Event> events;

  void _signOut(BuildContext context) {
    // сначала на корневой экран, потом выход
    Navigator.of(context).popUntil((route) => route.isFirst);
    FirebaseAuth.instance.signOut();
  }

  void _soon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Появится в следующих версиях')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final uid = user?.uid ?? '';
    final name = displayNameOf(user);
    final joined = events.where((e) => e.participants.contains(uid)).toList();
    final created = events.where((e) => e.organizerId == uid).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Мой профиль')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 36,
                backgroundColor: const Color(0xFFB0C4F0),
                child: Text(name.isEmpty ? '?' : name[0].toUpperCase(),
                    style: const TextStyle(fontSize: 28)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name,
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold)),
                    Text(user?.email ?? '',
                        style: const TextStyle(color: Colors.black54)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE6E4F0)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _Stat(value: joined.length, label: 'участия'),
                _Stat(value: created, label: 'создано'),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text('Мои мероприятия',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          if (joined.isEmpty)
            const Text('Вы пока никуда не записались')
          else
            for (final e in joined)
              Card(
                child: ListTile(
                  title: Text(e.title),
                  subtitle: Text(formatEventDate(e.date)),
                  trailing: const Text('Записан'),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => EventDetailsScreen(event: e)),
                  ),
                ),
              ),
          const SizedBox(height: 24),
          const Text('Аккаунт',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              title: const Text('Личные данные и настройки'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _soon(context),
            ),
          ),
          Card(
            child: ListTile(
              title: const Text('Приватность и уведомления'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _soon(context),
            ),
          ),
          TextButton(
            onPressed: () => _signOut(context),
            child: const Text('Выйти из аккаунта'),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('$value',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.black54)),
      ],
    );
  }
}