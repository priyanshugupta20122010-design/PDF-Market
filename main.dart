import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const url = String.fromEnvironment('SUPABASE_URL');
  const key = String.fromEnvironment('SUPABASE_ANON_KEY');
  if (url.isEmpty || key.isEmpty) {
    runApp(const SetupApp());
    return;
  }
  await Supabase.initialize(url: url, anonKey: key);
  runApp(const PdfMarketApp());
}

class SetupApp extends StatelessWidget {
  const SetupApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
    home: const Scaffold(
      body: Center(child: Padding(
        padding: EdgeInsets.all(24),
        child: Text('PDF Market setup required. Run with --dart-define=SUPABASE_URL=... and --dart-define=SUPABASE_ANON_KEY=...'),
      )),
    ),
  );
}

class PdfMarketApp extends StatelessWidget {
  const PdfMarketApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'PDF Market',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
    home: const AuthGate(),
  );
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: Supabase.instance.client.auth.onAuthStateChange,
    builder: (context, snapshot) {
      final user = Supabase.instance.client.auth.currentUser;
      return user == null ? const LoginScreen() : const HomeScreen();
    },
  );
}
