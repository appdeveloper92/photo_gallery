import 'package:flutter/material.dart';
import 'features/gallery/screens/splash_screen.dart';
//import 'screens/splash_screen.dart';  // নতুন splash import

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Photo Gallery',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const SplashScreen(),  // এখানে SplashScreen দাও
    );
  }
}