import 'package:flutter/material.dart';
import '../../domain/entities/event.dart';
import '../widgets/app_text_field.dart';
import '../widgets/event_card.dart';
import 'event_details_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    required this.events,
    required this.initialQuery,
  });

  final List<Event> events;
  final String initialQuery;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final _controller = TextEditingController(text: widget.initialQuery);
  bool _onlyToday = false;
  bool _onlyFree = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // результаты считаем из данных, отдельно не храним
  List<Event> get _results {
    final query = _controller.text.trim().toLowerCase();
    final now = DateTime.now();
    return widget.events.where((e) {
      final matches = e.title.toLowerCase().contains(query) ||
          (e.description ?? '').toLowerCase().contains(query);
      final isToday = e.date.year == now.year &&
          e.date.month == now.month &&
          e.date.day == now.day;
      return matches && (!_onlyToday || isToday) && (!_onlyFree || e.isFree);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final results = _results;
    return Scaffold(
      appBar: AppBar(title: const Text('Сходка')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('События рядом',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text('Найдено: ${results.length}',
              style: const TextStyle(color: Colors.black54)),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            onChanged: (_) => setState(() {}),
            decoration: appInputDecoration('Музеи, парки, выставки',
                prefixIcon: const Icon(Icons.search)),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              FilterChip(
                label: const Text('Сегодня'),
                selected: _onlyToday,
                onSelected: (v) => setState(() => _onlyToday = v),
              ),
              FilterChip(
                label: const Text('Бесплатно'),
                selected: _onlyFree,
                onSelected: (v) => setState(() => _onlyFree = v),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text('Подходящие события',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          if (results.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: Text('Ничего не нашлось')),
            )
          else
            for (var i = 0; i < results.length; i++)
              EventCard(
                event: results[i],
                color: eventCardColor(i),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EventDetailsScreen(event: results[i]),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}