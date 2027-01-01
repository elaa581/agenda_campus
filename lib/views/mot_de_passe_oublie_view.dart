import 'package:flutter/material.dart';
import '../viewmodels/auth_viewmodel.dart';

class MotDePasseOublieView extends StatefulWidget {
  const MotDePasseOublieView({super.key});

  @override
  State<MotDePasseOublieView> createState() => _MotDePasseOublieViewState();
}

class _MotDePasseOublieViewState extends State<MotDePasseOublieView> {
  final _email = TextEditingController();
  final _vm = AuthViewModel();

  @override
  void dispose() {
    _email.dispose();
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mot de passe oublié')),
      body: ListenableBuilder(
        listenable: _vm,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
                controller: _email,
                decoration: const InputDecoration(labelText: 'Email')),
            const SizedBox(height: 16),
            if (_vm.message != null) Text(_vm.message!),
            FilledButton(
              onPressed: _vm.chargement
                  ? null
                  : () => _vm.executer(
                      () => _vm.repository.reinitialiser(_email.text.trim()),
                      'Si ce compte existe, un email a été envoyé.'),
              child: const Text('Réinitialiser'),
            ),
          ],
        ),
      ),
    );
  }
}