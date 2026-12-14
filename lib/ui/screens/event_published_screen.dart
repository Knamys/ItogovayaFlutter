import 'package:flutter/material.dart';

class EventPublishedScreen extends StatelessWidget {
  const EventPublishedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              const CircleAvatar(
                radius: 50,
                backgroundColor: Color(0xFFEBEEFF),
                child: Icon(Icons.check, size: 56, color: Color(0xFF5C6BC0)),
              ),
              const SizedBox(height: 24),
              const Text('Мероприятие\nопубликовано!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text(
                'Теперь другие пользователи смогут увидеть встречу и присоединиться к ней.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54),
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: () =>
                    Navigator.of(context).popUntil((route) => route.isFirst),
                child: const Text('На главную'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}