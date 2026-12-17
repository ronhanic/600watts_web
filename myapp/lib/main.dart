import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'screens/home_screen.dart';
import 'screens/community_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const SixHundredWattsApp());
}

class SixHundredWattsApp extends StatelessWidget {
  const SixHundredWattsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '600WATTS',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00A86B),
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F6F8),
      ),
      
     //  home: const HomeScreen(),
       home: const CommunityScreen(),
    );
  }
}