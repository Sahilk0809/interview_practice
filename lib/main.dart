import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:interview_practice/services/db_helper.dart';
import 'package:interview_practice/view/home_view.dart';

void main() async {
  // Ensure Flutter bindings are initialized (required before async ops)
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize the database before running the app
  await DbHelper.instance.initDb();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Todo App',
      debugShowCheckedModeBanner: false,

      // ── Light Theme (Material 3) ──
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF6C63FF), // Deep Indigo-Purple
        brightness: Brightness.light,
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          backgroundColor: Colors.transparent,
        ),
      ),

      // ── Dark Theme (Material 3) ──
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF6C63FF),
        brightness: Brightness.dark,
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          backgroundColor: Colors.transparent,
        ),
      ),

      themeMode: ThemeMode.system, // Follows device setting

      home: const HomeView(),
    );
  }
}
