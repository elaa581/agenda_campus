import 'package:firebase_auth/firebase_auth.dart';  
import 'package:flutter/foundation.dart';
import '../repositories/auth_repository.dart';

class InscriptionViewModel extends ChangeNotifier {
  final AuthRepository _repository;
  InscriptionViewModel(this._repository);

  bool chargement = false;
  String? erreur;

  Future<bool> inscrire(String nom, String email, String motDePasse, String role) async {
    chargement = true;
    erreur = null;
    notifyListeners();
    try {
      await _repository.inscrire(nom, email, motDePasse, role);
      return true;
    } on FirebaseAuthException catch (e) {
      erreur = switch (e.code) {
        'email-already-in-use' => 'Cet email est déjà utilisé.',
        'invalid-email' => 'Email invalide.',
        'weak-password' => 'Mot de passe trop faible.',
        'network-request-failed' => 'Pas de connexion Internet.',
        _ => 'Inscription impossible.',
      };
      return false;
    } catch (_) {
      erreur = 'Une erreur est survenue.';
      return false;
    } finally {
      chargement = false;
      notifyListeners();
    }
  }
}