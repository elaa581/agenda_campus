import 'package:flutter/material.dart';
import '../models/utilisateur.dart';
import 'evenements_view.dart';
import 'mes_inscriptions_view.dart';
import 'profil_view.dart';

class AccueilView extends StatefulWidget {
  final Utilisateur utilisateur;
  final VoidCallback onDeconnexion;
  const AccueilView(
      {super.key, required this.utilisateur, required this.onDeconnexion});

  @override
  State<AccueilView> createState() => _AccueilViewState();
}

class _AccueilViewState extends State<AccueilView> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final u = widget.utilisateur;
    return Scaffold(
      body: IndexedStack(index: _index, children: [
        EvenementsView(utilisateur: u, onDeconnexion: widget.onDeconnexion),
        if (u.peutSInscrire) MesInscriptionsView(utilisateur: u),
        ProfilView(utilisateur: u, onDeconnexion: widget.onDeconnexion),
      ]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          const NavigationDestination(
              icon: Icon(Icons.event), label: 'Événements'),
          if (u.peutSInscrire)
            const NavigationDestination(
                icon: Icon(Icons.confirmation_number), label: 'Inscriptions'),
          const NavigationDestination(
              icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}