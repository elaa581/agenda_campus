import 'package:flutter/material.dart';
import '../models/evenement.dart';
import '../models/utilisateur.dart';
import '../viewmodels/evenement_viewmodel.dart';
import '../viewmodels/participation_viewmodel.dart';

class MesInscriptionsView extends StatefulWidget {
  final Utilisateur utilisateur;
  const MesInscriptionsView({super.key, required this.utilisateur});

  @override
  State<MesInscriptionsView> createState() => _MesInscriptionsViewState();
}

class _MesInscriptionsViewState extends State<MesInscriptionsView> {
  final _evenements = EvenementViewModel();
  final _vm = ParticipationViewModel();
  late final _mes = _vm.repo.mesEvenements(widget.utilisateur.id);

  Future<void> _desinscrire(String id) async {
    final message = await _vm.desinscrire(id, widget.utilisateur);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mes inscriptions')),
      body: StreamBuilder<Set<String>>(
        stream: _mes,
        builder: (context, mes) => StreamBuilder<List<Evenement>>(
          stream: _evenements.evenements,
          builder: (context, tous) {
            if (mes.hasError || tous.hasError) {
              return const Center(child: Text('Erreur de chargement.'));
            }
            if (!mes.hasData || !tous.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final liste =
                tous.data!.where((e) => mes.data!.contains(e.id)).toList();
            if (liste.isEmpty) {
              return const Center(child: Text('Aucune inscription.'));
            }
            return ListView(
              children: [
                for (final e in liste)
                  ListTile(
                    title: Text(e.titre),
                    subtitle: Text(
                        '${e.date.day}/${e.date.month}/${e.date.year}, ${e.lieu}'),
                    trailing: TextButton(
                        onPressed: () => _desinscrire(e.id),
                        child: const Text('Se désinscrire')),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}