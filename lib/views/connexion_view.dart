import 'package:flutter/material.dart';
import '../viewmodels/auth_viewmodel.dart';
import 'inscription_view.dart';
import 'mot_de_passe_oublie_view.dart';

class ConnexionView extends StatefulWidget {
  const ConnexionView({super.key});

  @override
  State<ConnexionView> createState() => _ConnexionViewState();
}

class _ConnexionViewState extends State<ConnexionView> {
  final _email = TextEditingController();
  final _mdp = TextEditingController();
  final _vm = AuthViewModel();

  @override
  void dispose() {
    _email.dispose();
    _mdp.dispose();
    _vm.dispose();
    super.dispose();
  }

  void _ouvrir(Widget page) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Connexion')),
      body: ListenableBuilder(
        listenable: _vm,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email')),
            TextField(
                controller: _mdp,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Mot de passe')),
            const SizedBox(height: 16),
            if (_vm.message != null) Text(_vm.message!),
            if (_vm.chargement)
              const Center(child: CircularProgressIndicator())
            else ...[
              FilledButton(
                onPressed: () => _vm.executer(() => _vm.repository
                    .connecter(_email.text.trim(), _mdp.text)),
                child: const Text('Se connecter'),
              ),
              OutlinedButton(
                onPressed: () =>
                    _vm.executer(_vm.repository.connecterGoogle),
                child: const Text('Continuer avec Google'),
              ),
              TextButton(
                onPressed: () => _ouvrir(const MotDePasseOublieView()),
                child: const Text('Mot de passe oublié ?'),
              ),
              TextButton(
                onPressed: () => _ouvrir(const InscriptionView()),
                child: const Text('Créer un compte'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}