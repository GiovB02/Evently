import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import 'package:myapp/state/events_state.dart';
import 'package:provider/provider.dart';
import 'package:myapp/state/app_state.dart';
import 'package:myapp/state/auth_state.dart';

class EventDetailsScreen extends StatelessWidget {
  const EventDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final id = GoRouterState.of(context).pathParameters['id'];
    final df = DateFormat('EEE d MMM • HH:mm', 'es');

    if (id == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Evento')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Evento no encontrado'),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Volver'),
              ),
            ],
          ),
        ),
      );
    }

  final event = context.read<EventsState>().findById(id);

    if (event == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Evento')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Evento no encontrado'),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Volver'),
              ),
            ],
          ),
        ),
      );
    }

  final appState = context.watch<AppState>();
  final auth = context.watch<AuthState>();

  final attending = appState.isAttending(event.id);
  final saved = auth.isEventSaved(event.id);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalles del evento'),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.network(
              event.imageUrl,
              height: 220,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const SizedBox(
                height: 220,
                child: Center(child: Icon(Icons.image_not_supported)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.event, size: 18),
                      const SizedBox(width: 8),
                      Text(df.format(event.date)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.place, size: 18),
                      const SizedBox(width: 8),
                      Expanded(child: Text(event.location)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.attach_money, size: 18),
                      const SizedBox(width: 8),
                      Text.rich(
                        TextSpan(
                          text: 'Detalles de entradas ',
                          children: [
                            WidgetSpan(
                              child: InkWell(
                                onTap: () {},
                                child: const Text(
                                  'aquí',
                                  style: TextStyle(color: Colors.blue),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(event.description),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          onPressed: () {
                            appState.toggleAttend(event.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(attending ? 'Quitado de tus eventos' : 'Añadido a tus eventos'),
                              ),
                            );
                          },
                          child: Text(attending ? 'Asistiendo' : 'Asistir'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => context.push('/explore/event/${event.id}/invite'),
                          child: const Text('Invitar amigos'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            try {
                              if (saved) {
                                await context.read<AuthState>().unsaveEvent(event.id);
                                // mantener compat con MyPlans basado en AppState
                                if (appState.isSaved(event.id)) appState.toggleSaved(event.id);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Eliminado de guardados')),
                                );
                              } else {
                                await context.read<AuthState>().saveEvent(event.id);
                                if (!appState.isSaved(event.id)) appState.toggleSaved(event.id);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Guardado en tus eventos')),
                                );
                              }
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Error: $e')),
                              );
                            }
                          },
                          child: Text(saved ? 'Guardado' : 'Guardar'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
