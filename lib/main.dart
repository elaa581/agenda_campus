import 'package:flutter/material.dart';

void main() {
  runApp(const AgendaCampusApp());
}

class AgendaCampusApp extends StatelessWidget {
  const AgendaCampusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Agenda Campus',
      home: Scaffold(
        body: Center(child: Text('Agenda Campus')),
      ),
    );
  }
}
