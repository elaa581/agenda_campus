import 'package:flutter/material.dart';
import '../models/evenement.dart';
import '../models/utilisateur.dart';
import '../viewmodels/evenement_viewmodel.dart';
import '../viewmodels/participation_viewmodel.dart';

class DetailView extends StatefulWidget {
  final String evenementId;
  final Utilisateur utilisateur;
  const DetailView(
      {super.key, required this.evenementId, required this.utilisateur});

  @override
  State<DetailView> createState() => _DetailViewState();
}

class _DetailViewState extends State<DetailView> {
  final _evenements = EvenementViewModel();
  final _vm = ParticipationViewModel();
  late final _mes = _vm.repo.mesEvenements(widget.utilisateur.id);
  late final _noms = _vm.repo.nomsInscrits(widget.evenementId);
  bool _chargement = false;

  Future<void> _agir(Future<String> Function() action) async {
    setState(() => _chargement = true);
    final message = await action();
    if (!mounted) return;
    setState(() => _chargement = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final u = widget.utilisateur;
    return Scaffold(
      appBar: AppBar(title: const Text('Détail de l\'événement')),
      body: StreamBuilder<List<Evenement>>(
        stream: _evenements.evenements,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final trouves =
              snap.data!.where((e) => e.id == widget.evenementId);
          if (trouves.isEmpty) {
            return const Center(child: Text('Événement supprimé.'));
          }
          final e = trouves.first;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(e.categorie),
              Text(e.titre,
                  style: Theme.of(context).textTheme.headlineSmall),
              Text('${e.date.day}/${e.date.month}/${e.date.year} à '
                  '${TimeOfDay.fromDateTime(e.date).format(context)}, ${e.lieu}'),
              const SizedBox(height: 12),
              Text(e.description),
              const SizedBox(height: 24),
              Text('${e.nbInscrits} inscrits sur ${e.places}, '
                  '${e.placesRestantes} places restantes'),
              LinearProgressIndicator(value: e.nbInscrits / e.places),
              const SizedBox(height: 16),
              if (u.peutSInscrire)
                StreamBuilder<Set<String>>(
                  stream: _mes,
                  builder: (context, mes) {
                    if (_chargement || !mes.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final inscrit = mes.data!.contains(e.id);
                    return FilledButton(
                      onPressed: !inscrit && (e.estComplet || e.estPasse)
                          ? null
                          : () => _agir(() => inscrit
                              ? _vm.desinscrire(e.id, u)
                              : _vm.inscrire(e.id, u)),
                      child: Text(inscrit
                          ? 'Se désinscrire'
                          : e.estPasse
                              ? 'Événement passé'
                              : e.estComplet
                                  ? 'Événement complet'
                                  : 'S\'inscrire'),
                    );
                  },
                ),
              if (e.organisateurId == u.id)
                StreamBuilder<List<String>>(
                  stream: _noms,
                  builder: (context, noms) => Column(
                    children: [
                      const Text('Liste des inscrits'),
                      for (final nom in noms.data ?? <String>[])
                        ListTile(title: Text(nom)),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}