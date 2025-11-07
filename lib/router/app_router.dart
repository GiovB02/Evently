import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:myapp/screens/explore_screen.dart';
import 'package:myapp/screens/my_plans_screen.dart';
import 'package:myapp/screens/publish_event_screen.dart';
import 'package:myapp/screens/profile_screen.dart';
import 'package:myapp/screens/edit_profile_screen.dart';
import 'package:myapp/screens/login_screen.dart';
import 'package:myapp/screens/register_screen.dart';
import 'package:myapp/state/auth_state.dart';
import 'package:myapp/screens/event_details_screen.dart';
import 'package:myapp/screens/invite_friends_screen.dart';
import 'package:myapp/screens/not_found_screen.dart';

class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    initialLocation: '/explore',
    redirect: (context, state) {
      if (state.matchedLocation == '/') return '/explore';
      final auth = Provider.of<AuthState?>(context, listen: false);
      final loggedIn = auth?.isAuthenticated ?? false;
      final loggingIn = state.matchedLocation.startsWith('/login');
      if (!loggedIn && !loggingIn) return '/login';
      if (loggedIn && loggingIn) return '/explore';
      return null;
    },
    errorBuilder: (context, state) => NotFoundScreen(error: state.error),
    routes: [
      // Login standalone routes (no bottom bar)
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
        routes: [
          GoRoute(
            path: 'register',
            name: 'register',
            builder: (context, state) => const RegisterScreen(),
          ),
        ],
      ),
      // Tab shell with bottom navigation (protected)
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _ScaffoldWithNavBar(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/explore',
                name: 'explore',
                pageBuilder: (context, state) => const NoTransitionPage(
                  child: ExploreScreen(),
                ),
                routes: [
                  GoRoute(
                    path: 'event/:id',
                    name: 'eventDetails',
                    builder: (context, state) => const EventDetailsScreen(),
                    routes: [
                      GoRoute(
                        path: 'invite',
                        name: 'inviteFriends',
                        builder: (context, state) => const InviteFriendsScreen(),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/my-events',
                name: 'myEvents',
                pageBuilder: (context, state) => const NoTransitionPage(
                  child: MyPlansScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/create',
                name: 'create',
                pageBuilder: (context, state) => const NoTransitionPage(
                  child: PublishEventScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                name: 'profile',
                pageBuilder: (context, state) => const NoTransitionPage(
                  child: ProfileScreen(),
                ),
                routes: [
                  GoRoute(
                    path: 'edit',
                    name: 'editProfile',
                    builder: (context, state) => const EditProfileScreen(),
                  ),
                ],
              ),
            ],
          ),
          // removed login from shell
        ],
      ),

      // No standalone detail routes; nested under /explore so navbar remains visible
    ],
  );
}

class _ScaffoldWithNavBar extends StatelessWidget {
  const _ScaffoldWithNavBar({
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  void _onTap(int index) {
    navigationShell.goBranch(index, initialLocation: index == navigationShell.currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: navigationShell.currentIndex,
        onTap: _onTap,
        selectedItemColor: Colors.deepPurple,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.explore),
            label: 'Inicio',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.event_note_outlined),
            label: 'Mis eventos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle_outline),
            label: 'Crear',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}
