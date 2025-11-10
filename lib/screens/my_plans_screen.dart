import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:myapp/state/app_state.dart';
import 'package:myapp/state/events_state.dart';
import 'package:myapp/state/auth_state.dart';

class MyPlansScreen extends StatelessWidget {
  const MyPlansScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mis planes')),
      body: Consumer3<AppState, EventsState, AuthState>(
        builder: (context, appState, eventsState, authState, _) {
          final events = eventsState.events;
          final savedIds = authState.user?.savedEvents ?? const <String>[];
          final saved = events.where((e) => savedIds.contains(e.id)).toList();
          final attendingIds = <String>{
            ...appState.attendingIds,
            ...?authState.user?.attendingEvents,
          };
          final attending = events.where((e) => attendingIds.contains(e.id)).toList();
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('Eventos guardados', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              if (saved.isEmpty)
                const Text('Aún no guardaste eventos')
              else
                ...saved.map((e) => Card(
                      child: ListTile(
                        leading: const Icon(Icons.bookmark_outline),
                        title: Text(e.title),
                        subtitle: Text('${e.location}'),
                      ),
                    )),
              const SizedBox(height: 16),
              Text('Eventos a los que asistiré', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              if (attending.isEmpty)
                const Text('Aún no te has unido a eventos')
              else
                ...attending.map((e) => Card(
                      child: ListTile(
                        leading: const Icon(Icons.event_available),
                        title: Text(e.title),
                        subtitle: Text(e.location),
                      ),
                    )),
            ],
          );
        },
      ),
    );
  }
}
