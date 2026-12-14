import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'theme.dart';

void main() {
  runApp(const InternTrailApp());
}

class InternTrailApp extends StatelessWidget {
  const InternTrailApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Intern Trail',
      debugShowCheckedModeBanner: false,
      // Light and dark themes follow the phone's setting.
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      home: const HomeScreen(),
    );
  }
}
