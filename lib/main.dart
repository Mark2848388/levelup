import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'models/user_model.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';
import 'services/auth_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const url = String.fromEnvironment('SUPABASE_URL', defaultValue: 'https://umipwilgvuccxssbzwwk.supabase.co');
  const key = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY', defaultValue: 'sb_publishable_wgmCBFpiSHX3KhdgFXThBw_2J-rkJ7K');
  if (url.isEmpty || key.isEmpty) {
    runApp(const ProviderScope(child: MissingConfigApp()));
    return;
  }
  await Supabase.initialize(url: url, publishableKey: key);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(const ProviderScope(child: LevelUpApp()));
}

class MissingConfigApp extends StatelessWidget {
  const MissingConfigApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData.dark(),
    home: const Scaffold(
      backgroundColor: Color(0xFF0F0F13),
      body: Center(child: Padding(
        padding: EdgeInsets.all(28),
        child: Text('LevelUp: Supabase не настроен. Запусти приложение с --dart-define=SUPABASE_URL=... и --dart-define=SUPABASE_PUBLISHABLE_KEY=...', textAlign: TextAlign.center),
      )),
    ),
  );
}

class LevelUpApp extends StatelessWidget {
  const LevelUpApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'LevelUp',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF0F0F13),
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF6C5CE7), secondary: Color(0xFF00CEC9),
        surface: Color(0xFF1A1A22),
      ),
      textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
      useMaterial3: true,
    ),
    home: const AuthGate(),
  );
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  @override
  Widget build(BuildContext context) {
    final auth = AuthService();
    return StreamBuilder<AuthState>(
      stream: auth.authStateChanges,
      initialData: AuthState(AuthChangeEvent.initialSession, Supabase.instance.client.auth.currentSession),
      builder: (context, snapshot) {
        final session = snapshot.data?.session;
        if (session == null) return const AuthScreen();
        return StreamBuilder<UserModel?>(
          stream: auth.userStream(session.user.id),
          builder: (context, userSnap) {
            if (userSnap.connectionState == ConnectionState.waiting) {
              return const Scaffold(backgroundColor: Color(0xFF0F0F13), body: Center(child: CircularProgressIndicator()));
            }
            final user = userSnap.data;
            if (user == null) return const AuthScreen();
            return HomeScreen(user: user);
          },
        );
      },
    );
  }
}
