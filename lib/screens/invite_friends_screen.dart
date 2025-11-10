import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:myapp/state/app_state.dart';

class InviteFriendsScreen extends StatefulWidget {
  const InviteFriendsScreen({super.key});

  @override
  State<InviteFriendsScreen> createState() => _InviteFriendsScreenState();
}

class _InviteFriendsScreenState extends State<InviteFriendsScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  final Set<String> _selected = {};

  final List<Map<String, String>> _myFriends = const [
    {'name': 'Ethan Bennett', 'phone': '(+503) 7645 - 8712'},
    {'name': 'Noah Parker', 'phone': '(+503) 7645 - 8712'},
    {'name': 'Sofi Carter', 'phone': '(+503) 7645 - 8712'},
    {'name': 'Olivia Hayes', 'phone': '(+503) 7645 - 8712'},
  ];

  final List<Map<String, String>> _contacts = const [
    {'name': 'Ricardo Arjona', 'phone': '(+503) 7645 - 8712'},
    {'name': 'Julieta Venegas', 'phone': '(+503) 7645 - 8712'},
    {'name': 'Mon Laferta', 'phone': '(+503) 7645 - 8712'},
    {'name': 'Cristian Castro', 'phone': '(+503) 7645 - 8712'},
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget searchField = TextField(
      controller: _searchCtrl,
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.search),
        hintText: 'Buscar amigos...',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        isDense: true,
      ),
      onChanged: (_) => setState(() {}),
    );

    List<Map<String, String>> filter(List<Map<String, String>> source) {
      final q = _searchCtrl.text.toLowerCase();
      if (q.isEmpty) return source;
      return source
          .where((e) => e['name']!.toLowerCase().contains(q) || e['phone']!.toLowerCase().contains(q))
          .toList();
    }

    Widget section(String title, List<Map<String, String>> items) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Text(title, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          ...filter(items).map((e) {
            final id = e['name']!;
            final checked = _selected.contains(id);
            return ListTile(
              leading: CircleAvatar(child: Text(e['name']!.characters.first)),
              title: Text(e['name']!),
              subtitle: Text(e['phone']!),
              trailing: Checkbox(
                value: checked,
                onChanged: (_) {
                  setState(() {
                    if (checked) {
                      _selected.remove(id);
                    } else {
                      _selected.add(id);
                    }
                  });
                },
              ),
            );
          }),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Invitar amigos')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            searchField,
            section('Mis amigos', _myFriends),
            section('Todos los contactos', _contacts),
            const SizedBox(height: 80),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Consumer<AppState>(
            builder: (context, appState, _) => FilledButton(
              onPressed: _selected.isEmpty
                  ? null
                  : () async {
                      await appState.sendInvites(
                        eventId: 'unknown',
                        contacts: _selected.toList(),
                      );
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Mensaje SMS enviado exitosamente')),
                      );
                    },
              child: Text(_selected.isEmpty
                  ? 'Enviar invitaciones'
                  : 'Enviar invitaciones (${_selected.length})'),
            ),
          ),
        ),
      ),
    );
  }
}
