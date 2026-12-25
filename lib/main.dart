import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const CompSciTrailApp());
}

class CompSciTrailApp extends StatelessWidget {
  const CompSciTrailApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CompSciTrail',
      debugShowCheckedModeBanner: false,
      home: const SplashScreen(),
    );
  }
}