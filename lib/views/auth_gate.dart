import 'package:flutter/material.dart';
import '../models/utilisateur.dart';
import '../repositories/auth_repository.dart';
import 'connexion_view.dart';
import 'evenements_view.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = FirebaseAuthRepository();
    return StreamBuilder(
      stream: repo.etat,
      builder: (context, auth) {
        final user = auth.data;
        if (user == null || !user.emailVerified) return const ConnexionView();

        return StreamBuilder<Utilisateur?>(
          stream: repo.profil(user.uid),
          builder: (context, profil) {
            if (profil.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                  body: Center(child: CircularProgressIndicator()));
            }

            final u = profil.data;
            if (u != null) {
              return EvenementsView(
                  utilisateur: u, onDeconnexion: repo.deconnecter);
            }

            // Pas encore de profil : première connexion avec Google
            return Scaffold(
              appBar: AppBar(title: const Text('Agenda Campus')),
              body: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Choisis ton rôle (définitif)'),
                    FilledButton(
                        onPressed: () => repo.choisirRole('etudiant'),
                        child: const Text('Étudiant')),
                    FilledButton(
                        onPressed: () => repo.choisirRole('organisateur'),
                        child: const Text('Organisateur')),
                    TextButton(
                        onPressed: repo.deconnecter,
                        child: const Text('Se déconnecter')),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}