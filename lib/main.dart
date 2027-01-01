import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import  'views/auth_gate.dart';
import 'views/bandeau_connexion.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const AgendaCampusApp());
}

class AgendaCampusApp extends StatelessWidget {
  const AgendaCampusApp({super.key});

   @override
  Widget build(BuildContext context) {
    return MaterialApp(
      builder: (context, child) => BandeauConnexion(child: child!),
      title: 'Agenda Campus',
      home: const AuthGate(),
    );
  }
}
