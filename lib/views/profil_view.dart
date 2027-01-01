import 'package:flutter/material.dart';
import '../models/utilisateur.dart';
import '../viewmodels/profil_viewmodel.dart';

class ProfilView extends StatefulWidget {
  final Utilisateur utilisateur;
  final VoidCallback onDeconnexion;
  const ProfilView(
      {super.key, required this.utilisateur, required this.onDeconnexion});

  @override
  State<ProfilView> createState() => _ProfilViewState();
}

class _ProfilViewState extends State<ProfilView> {
  final _vm = ProfilViewModel();
  late final _nom = TextEditingController(text: widget.utilisateur.nom);
  bool _chargement = false;

  @override
  void dispose() {
    _nom.dispose();
    super.dispose();
  }

  Future<void> _agir(Future<String?> Function() action) async {
    setState(() => _chargement = true);
    final message = await action();
    if (!mounted) return;
    setState(() => _chargement = false);
    if (message != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final u = widget.utilisateur;
    return Scaffold(
      appBar: AppBar(title: const Text('Mon profil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: CircleAvatar(
              radius: 48,
              backgroundImage:
                  u.photoUrl != null ? NetworkImage(u.photoUrl!) : null,
              child: u.photoUrl == null
                  ? const Icon(Icons.person, size: 48)
                  : null,
            ),
          ),
          TextButton(
              onPressed:
                  _chargement ? null : () => _agir(() => _vm.changerPhoto(u.id)),
              child: const Text('Changer la photo')),
          Center(child: Chip(label: Text(u.role))),
          TextField(
              controller: _nom,
              decoration: const InputDecoration(labelText: 'Nom complet')),
          Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text('Email (vérifié) : ${u.email}')),
          if (_chargement)
            const Center(child: CircularProgressIndicator())
          else
            FilledButton(
                onPressed: () => _agir(() => _vm.changerNom(u.id, _nom.text)),
                child: const Text('Enregistrer')),
          OutlinedButton(
              onPressed: widget.onDeconnexion,
              child: const Text('Se déconnecter')),
        ],
      ),
    );
  }
}