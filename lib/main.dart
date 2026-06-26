import 'package:flutter/material.dart';
import 'app_database.dart';
import 'home_screen.dart';

final AppDatabase db = AppDatabase();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aplikasi Perpustakaan',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1A5276),
          primary: const Color(0xFF1A5276),
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(namaAplikasi: 'Perpustakaan Digital'),
    );
  }
}
