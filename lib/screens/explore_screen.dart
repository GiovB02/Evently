import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:myapp/state/events_state.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  int _selectedChip = 0; // 0: Todos, 1: Arte, 2: Deporte, 3: Talleres

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('EEE d MMM • HH:mm', 'es');

    final chips = ['Todos', 'Arte', 'Deporte', 'Talleres'];

    final events = context.watch<EventsState>().events;

    return Column(
      children: [
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: TextField(
            controller: _searchCtrl,
            decoration: InputDecoration(
              hintText: 'Buscar eventos...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              isDense: true,
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 40,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemBuilder: (context, i) => ChoiceChip(
              label: Text(chips[i]),
              selected: _selectedChip == i,
              onSelected: (_) => setState(() => _selectedChip = i),
            ),
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemCount: chips.length,
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.builder(
            itemCount: events.length,
            itemBuilder: (context, index) {
              final event = events[index];
              final query = _searchCtrl.text.toLowerCase();
              if (query.isNotEmpty &&
                  !('${event.title} ${event.location} ${event.description}')
                      .toLowerCase()
                      .contains(query)) {
                return const SizedBox.shrink();
              }
              return Card(
                margin: const EdgeInsets.all(8.0),
                clipBehavior: Clip.hardEdge,
                child: InkWell(
                  onTap: () => context.push('/explore/event/${event.id}'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Image.network(
                        event.imageUrl,
                        height: 180,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            const Center(child: Icon(Icons.image_not_supported)),
                      ),
                      ListTile(
                        title: Text(
                          event.title,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        subtitle: Text(
                          '${df.format(event.date)}\n${event.location}',
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(event.description),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
