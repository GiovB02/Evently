import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:myapp/theme/theme_provider.dart';
import 'package:myapp/state/auth_state.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mi perfil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Column(
            children: [
              const CircleAvatar(radius: 40, child: Icon(Icons.person, size: 40)),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: () => context.push('/profile/edit'),
                icon: const Icon(Icons.edit),
                label: const Text('Editar perfil'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Consumer<AuthState>(
            builder: (context, auth, _) {
              final u = auth.user;
              return Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.badge_outlined),
                    title: Text(u?.name ?? 'Sin nombre'),
                    subtitle: Text(u?.username != null && u!.username!.isNotEmpty ? '@${u.username}' : u?.email ?? ''),
                  ),
                  ListTile(
                    leading: const Icon(Icons.cake_outlined),
                    title: const Text('Cumpleaños'),
                    subtitle: Text(
                      u?.birthday != null
                          ? '${u!.birthday!.day.toString().padLeft(2, '0')}/${u.birthday!.month.toString().padLeft(2, '0')}/${u.birthday!.year}'
                          : 'No especificado',
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 8),
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, _) => SwitchListTile.adaptive(
              value: themeProvider.themeMode == ThemeMode.dark,
              title: const Text('Modo oscuro'),
              onChanged: (v) => themeProvider.toggleTheme(),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () async {
              await context.read<AuthState>().logout();
              if (context.mounted) context.go('/login');
            },
            style: FilledButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.logout),
            label: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );
  }
}
