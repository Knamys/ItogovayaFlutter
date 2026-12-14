import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/events_repository.dart';
import '../../domain/entities/event.dart';
import '../helpers.dart';
import '../widgets/app_text_field.dart';
import 'event_published_screen.dart';

class CreateEventScreen extends StatefulWidget {
  const CreateEventScreen({super.key});

  @override
  State<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _place = TextEditingController();
  final _seats = TextEditingController();
  EventCategory _category = EventCategory.museum;
  DateTime? _date;
  TimeOfDay? _time;
  bool _isFree = true;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _place.dispose();
    _seats.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? TimeOfDay.now(),
    );
    if (picked != null) setState(() => _time = picked);
  }

  Future<void> _publish() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final title = _title.text.trim();
    final place = _place.text.trim();
    final seats = int.tryParse(_seats.text.trim());
    final date = _date;
    final time = _time;
    if (title.isEmpty ||
        place.isEmpty ||
        seats == null ||
        seats < 1 ||
        date == null ||
        time == null) {
      setState(() => _error =
          'Заполните название, дату, время, место и число участников');
      return;
    }

    final event = Event(
      id: '',
      title: title,
      description: _description.text.trim(),
      category: _category,
      date: DateTime(date.year, date.month, date.day, time.hour, time.minute),
      place: place,
      maxParticipants: seats,
      isFree: _isFree,
      organizerId: user.uid,
      organizerName: displayNameOf(user),
    );

    final repository = context.read<EventsRepository>();
    final navigator = Navigator.of(context);
    try {
      await repository.createEvent(event);
      navigator.pushReplacement(
        MaterialPageRoute(builder: (_) => const EventPublishedScreen()),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Не удалось опубликовать: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final date = _date;
    final time = _time;
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Создать мероприятие',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          const Text('Расскажи, куда собираешься и кого хочешь пригласить.',
              style: TextStyle(color: Colors.black54)),
          const SizedBox(height: 20),
          AppTextField(
            controller: _title,
            label: 'Название мероприятия',
            hint: 'Например, прогулка по центру',
          ),
          const Text('Категория', style: TextStyle(fontSize: 13)),
          DropdownButton<EventCategory>(
            isExpanded: true,
            value: _category,
            items: [
              for (final c in EventCategory.values)
                DropdownMenuItem(value: c, child: Text(c.label)),
            ],
            onChanged: (v) {
              if (v != null) setState(() => _category = v);
            },
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: _description,
            label: 'Описание',
            hint: 'Что будем делать? Где встретимся? Что взять с собой?',
            maxLines: 4,
          ),
          const Text('Дата и время', style: TextStyle(fontSize: 13)),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _pickDate,
                  child: Text(date == null
                      ? 'Дата'
                      : '${date.day}.${date.month}.${date.year}'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: _pickTime,
                  child: Text(time == null ? 'Время' : time.format(context)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: _place,
            label: 'Место встречи',
            hint: 'Адрес или название места',
          ),
          AppTextField(
            controller: _seats,
            label: 'Количество участников',
            hint: 'Например, до 10 человек',
            keyboardType: TextInputType.number,
          ),
          CheckboxListTile(
            value: _isFree,
            onChanged: (v) => setState(() => _isFree = v ?? true),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
            title: const Text('Участие бесплатное'),
          ),
          if (_error != null) ...[
            Text(_error!, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 12),
          ],
          ElevatedButton(
            onPressed: _publish,
            child: const Text('Опубликовать мероприятие'),
          ),
        ],
      ),
    );
  }
}