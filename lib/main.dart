import 'package:flutter/material.dart';
import 'screens/home_environment.dart';
import 'screens/dashboard.dart'; // <-- Make sure to create this

void main() {
  runApp(const NexusOS());
}

class NexusOS extends StatelessWidget {
  const NexusOS({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NexusOS',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0D0D0D),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Colors.white70),
          bodyMedium: TextStyle(color: Colors.white54),
        ),
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.cyanAccent,
          brightness: Brightness.dark,
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeEnvironment(),
        '/dashboard': (context) => const AssistantHome(),
        // Add more routes here later if needed
      },
    );
  }
}
