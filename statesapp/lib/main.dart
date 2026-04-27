import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'screens/lobby_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const StatesApp());
}

class StatesApp extends StatelessWidget {
  const StatesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'States App Multiplayer',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF08121A),
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue, brightness: Brightness.dark),
      ),
      home: const LobbyScreen(),
    );
  }
}