import 'package:flutter/material.dart';
import 'package:flutter_application_1/auth/auth_gate.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://ptfqatmmfqjpjcqrcesa.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InB0ZnFhdG1tZnFqcGpjcXJjZXNhIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjY1MjMxODgsImV4cCI6MjA4MjA5OTE4OH0.1jXkq3leHMfSG3iE5fj_Muujit0bQyCm9rdI-IVNLAY',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blueGrey),
      home: const AuthGate(),
    );
  }
}
