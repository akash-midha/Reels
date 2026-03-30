import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'screens/home_screen.dart';
import 'services/reel_repository.dart';

/// Set to `true` after `flutterfire configure` and a populated Firestore `reels` collection.
const bool kUseFirestore = false;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kUseFirestore) {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  }
  runApp(const ReelsApp());
}

class ReelsApp extends StatelessWidget {
  const ReelsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Reels',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFF2C84A),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: HomeScreen(
        repository:
            kUseFirestore ? FirestoreReelRepository() : DemoReelRepository(),
      ),
    );
  }
}
