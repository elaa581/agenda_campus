import 'package:flutter/material.dart';
import '../models/evenement.dart';
import '../models/utilisateur.dart';
import '../viewmodels/evenement_viewmodel.dart';
import 'formulaire_evenement_view.dart';
import 'detail_view.dart';
class EvenementsView extends StatefulWidget {
  final Utilisateur utilisateur;
  final VoidCallback onDeconnexion;
  const EvenementsView(
      {super.key, required this.utilisateur, required this.onDeconnexion});

  @override
  State<EvenementsView> createState() => _EvenementsViewState();
}

class _EvenementsViewState extends State<EvenementsView> {
  final _vm = EvenementViewModel();
  String _texte = '';
  String _categorie = 'Tous';

  void _formulaire([Evenement? e]) => Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => FormulaireEvenementView(
              organisateurId: widget.utilisateur.id, evenement: e)));

  Future<void> _supprimer(Evenement e) async {
    final oui = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Supprimer "${e.titre}" ?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Non')),
          TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Oui')),
        ],
      ),
    );
    if (oui != true) return;
    final erreur = await _vm.supprimer(e.id);
    if (erreur != null && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(erreur)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final u = widget.utilisateur;
    return Scaffold(
      appBar: AppBar(title: const Text('Événements'), actions: [
        IconButton(
            onPressed: widget.onDeconnexion, icon: const Icon(Icons.logout)),
      ]),
      floatingActionButton: u.peutCreerEvenement
          ? FloatingActionButton(
              onPressed: _formulaire, child: const Icon(Icons.add))
          : null,
      body: Column(
        children: [
          TextField(
            decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Rechercher par titre'),
            onChanged: (v) => setState(() => _texte = v),
          ),
          Wrap(
            spacing: 6,
            children: [
              for (final c in ['Tous', 'Atelier', 'Conférence', 'Tournoi'])
                ChoiceChip(
                  label: Text(c),
                  selected: _categorie == c,
                  onSelected: (_) => setState(() => _categorie = c),
                ),
            ],
          ),
          Expanded(
            child: StreamBuilder<List<Evenement>>(
              stream: _vm.evenements,
              builder: (context, snap) {
                if (snap.hasError) {
                  return const Center(child: Text('Erreur de chargement.'));
                }
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final liste = _vm.filtrer(snap.data!, _texte, _categorie);
                if (liste.isEmpty) {
                  return const Center(child: Text('Aucun événement.'));
                }
                return ListView.builder(
                  itemCount: liste.length,
                  itemBuilder: (_, i) {
                    final e = liste[i];
                    final mien = e.organisateurId == u.id;
                    return ListTile(
                      title: Text(e.titre),
                      subtitle: Text(
                          '${e.date.day}/${e.date.month}/${e.date.year}, ${e.lieu}\n'
                          '${e.estComplet ? "Complet" : "${e.placesRestantes} places restantes"}'),
                      onTap: () => Navigator.push(context, MaterialPageRoute(
    builder: (_) => DetailView(evenementId: e.id, utilisateur: u))),
                      trailing: mien
    ? Row(mainAxisSize: MainAxisSize.min, children: [
        IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => _formulaire(e)),
        IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _supprimer(e)),
      ])
    : null,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}