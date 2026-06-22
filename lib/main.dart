import 'package:flutter/material.dart';
import 'screens/welcome_screen.dart';
import 'screens/record_track_screen.dart';
import 'screens/live_navigation_screen.dart';
import 'screens/recorded_places_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const IndoorNavApp());
}

class IndoorNavApp extends StatelessWidget {
  const IndoorNavApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Indoor Navigator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00C2CB),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF0A0E1A),
        fontFamily: 'SF Pro Display',
      ),
      // Named routes for navigation
      initialRoute: '/',
      routes: {
        '/': (context) => const WelcomeScreen(),
        '/record': (context) => const RecordTrackScreen(),
        '/live': (context) => const LiveNavigationScreen(),
        '/places': (context) => const RecordedPlacesScreen(),
      },
    );
  }
}
