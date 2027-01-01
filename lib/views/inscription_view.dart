import 'package:flutter/material.dart';
import '../repositories/auth_repository.dart';
import '../viewmodels/inscription_viewmodel.dart';

class InscriptionView extends StatefulWidget {
  const InscriptionView({super.key});

  @override
  State<InscriptionView> createState() => _InscriptionViewState();
}

class _InscriptionViewState extends State<InscriptionView> {
  final _formKey = GlobalKey<FormState>();
  final _nom = TextEditingController();
  final _email = TextEditingController();
  final _motDePasse = TextEditingController();
  final _viewModel = InscriptionViewModel(FirebaseAuthRepository());
  String _role = 'etudiant';

  @override
  void dispose() {
    _nom.dispose();
    _email.dispose();
    _motDePasse.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _valider() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await _viewModel.inscrire(
        _nom.text.trim(), _email.text.trim(), _motDePasse.text, _role);
    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Vérifie ta boîte mail pour activer ton compte.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rejoindre Agenda Campus')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'etudiant', label: Text('Étudiant')),
                ButtonSegment(value: 'organisateur', label: Text('Organisateur')),
              ],
              selected: {_role},
              onSelectionChanged: (s) => setState(() => _role = s.first),
            ),
            const Text('Le rôle ne pourra plus être modifié.'),
            TextFormField(
              controller: _nom,
              decoration: const InputDecoration(labelText: 'Nom complet'),
              validator: (v) => v!.trim().isEmpty ? 'Nom obligatoire' : null,
            ),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email'),
              validator: (v) => v!.contains('@') ? null : 'Email invalide',
            ),
            TextFormField(
              controller: _motDePasse,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Mot de passe'),
              validator: (v) => v!.length < 6 ? 'Au moins 6 caractères' : null,
            ),
            const SizedBox(height: 16),
            ListenableBuilder(
              listenable: _viewModel,
              builder: (context, _) => Column(
                children: [
                  if (_viewModel.erreur != null)
                    Text(_viewModel.erreur!,
                        style: const TextStyle(color: Colors.red)),
                  _viewModel.chargement
                      ? const CircularProgressIndicator()
                      : FilledButton(
                          onPressed: _valider, child: const Text("S'inscrire")),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}