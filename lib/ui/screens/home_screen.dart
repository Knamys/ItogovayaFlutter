import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/event.dart';
import '../bloc/events_bloc.dart';
import '../bloc/events_event.dart';
import '../bloc/events_state.dart';
import '../helpers.dart';
import '../widgets/app_text_field.dart';
import '../widgets/event_card.dart';
import 'create_event_screen.dart';
import 'event_details_screen.dart';
import 'profile_screen.dart';
import 'search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  EventCategory? _category; // null означает «Все»

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _open(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EventsBloc, EventsState>(
      builder: (context, state) {
        final events = state is EventsLoadSuccess ? state.events : <Event>[];
        final visible = events
            .where((e) => _category == null || e.category == _category)
            .toList();
        final name = displayNameOf(FirebaseAuth.instance.currentUser);
        final initial = name.isEmpty ? '?' : name[0].toUpperCase();

        final Widget list;
        if (state is EventsLoadInProgress) {
          list = const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          );
        } else if (state is EventsLoadFailure) {
          list = Column(
            children: [
              Text(state.message),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () =>
                    context.read<EventsBloc>().add(EventsLoadRequested()),
                child: const Text('Обновить'),
              ),
            ],
          );
        } else if (visible.isEmpty) {
          list = const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: Text('Мероприятий пока нет')),
          );
        } else {
          list = Column(
            children: [
              for (var i = 0; i < visible.length; i++)
                EventCard(
                  event: visible[i],
                  color: eventCardColor(i),
                  onTap: () => _open(EventDetailsScreen(event: visible[i])),
                ),
            ],
          );
        }

        return Scaffold(
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Row(
                  children: [
                    const Text('Сходка',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                    const Spacer(),
                    IconButton.filledTonal(
                      icon: const Icon(Icons.add),
                      onPressed: () => _open(const CreateEventScreen()),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => _open(ProfileScreen(events: events)),
                      child: CircleAvatar(
                        backgroundColor: const Color(0xFFF4A9B0),
                        child: Text(initial),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Text('Куда выберемся\nна этой неделе?',
                    style:
                        TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('Музеи, прогулки и новые знакомства рядом',
                    style: TextStyle(color: Colors.black54)),
                const SizedBox(height: 20),
                TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _open(SearchScreen(
                    events: events,
                    initialQuery: _searchController.text,
                  )),
                  decoration: appInputDecoration('Куда хочешь сходить?',
                      prefixIcon: const Icon(Icons.search)),
                ),
                const SizedBox(height: 24),
                const Text('Выбирай, что по душе',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('Все'),
                      selected: _category == null,
                      onSelected: (_) => setState(() => _category = null),
                    ),
                    for (final c in EventCategory.values)
                      ChoiceChip(
                        label: Text(c.label),
                        selected: _category == c,
                        onSelected: (_) => setState(() => _category = c),
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                const Text('Ближайшие события',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                list,
              ],
            ),
          ),
        );
      },
    );
  }
}