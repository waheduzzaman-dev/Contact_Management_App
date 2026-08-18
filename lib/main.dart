import 'package:flutter/material.dart';

import 'UI/task_homepage.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const ContactManagementApp());
}

class ContactManagementApp extends StatefulWidget {
  const ContactManagementApp({super.key});

  @override
  State<ContactManagementApp> createState() => _ContactManagementAppState();
}

class _ContactManagementAppState extends State<ContactManagementApp> {
  ThemeMode themeMode = ThemeMode.system;

  void changeTheme(ThemeMode mode) {
    setState(() {
      themeMode = mode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Contact Management',

      themeMode: themeMode,

      theme: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF5146D8),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        cardTheme: const CardThemeData(color: Colors.white),
      ),

      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: const Color(0xFF121212),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF29235F),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        cardTheme: const CardThemeData(color: Color(0xFF1E1E1E)),
      ),

      home: TaskHomepage(currentTheme: themeMode, onThemeChanged: changeTheme),
    );
  }
}
