import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:myapp/router/app_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:myapp/state/app_state.dart';
import 'package:myapp/theme/theme_provider.dart';
import 'package:myapp/state/auth_state.dart';
import 'package:myapp/repositories/fake_auth_repository.dart';
import 'package:myapp/repositories/auth_repository.dart';
import 'package:myapp/state/events_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es');
  runApp(
    MultiProvider(
      providers: [
  ChangeNotifierProvider(create: (_) => AppState()),
  ChangeNotifierProvider(create: (_) => EventsState()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
  Provider<IAuthRepository>(create: (_) => FakeAuthRepository()),
  ChangeNotifierProvider(create: (ctx) => AuthState(ctx.read<IAuthRepository>())),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    // Build base themes first, then apply GoogleFonts on those bases to keep correct contrast per brightness.
    final lightBase = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
    );
    final darkBase = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple, brightness: Brightness.dark),
    );

    return MaterialApp.router(
      title: 'Evently',
      theme: lightBase.copyWith(
        textTheme: GoogleFonts.latoTextTheme(lightBase.textTheme),
      ),
      darkTheme: darkBase.copyWith(
        textTheme: GoogleFonts.latoTextTheme(darkBase.textTheme),
      ),
      themeMode: themeProvider.themeMode,
      locale: const Locale('es'),
      supportedLocales: const [Locale('es'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: AppRouter.router,
    );
  }
}
 
