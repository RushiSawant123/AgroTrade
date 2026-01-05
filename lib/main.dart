import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth/auth_wrapper.dart'; // ✅ IMPORTANT
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 🔥 Firebase Init
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // 🟢 Supabase Init
  await Supabase.initialize(
    url: 'https://tetuisjojxtcisetezfd.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InRldHVpc2pvanh0Y2lzZXRlemZkIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjY3MzIwMjIsImV4cCI6MjA4MjMwODAyMn0.3Ydqvo6ejLYWA8hov75RbpcWMQD58FDg8wViOhLnBEs',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AgroTrade',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),

      // 🚀 THIS IS THE FIX
      home: const AuthWrapper(),
    );
  }
}
