import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../repositories/auth_repository.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthRepository repository = FirebaseAuthRepository();
  bool chargement = false;
  String? message;
  bool _ferme = false;

  Future<void> executer(Future<void> Function() action, [String? succes]) async {
    chargement = true;
    message = null;
    _actualiser();
    try {
      await action();
      message = succes;
    } on FirebaseAuthException catch (e) {
      message = switch (e.code) {
        'invalid-credential' => 'Email ou mot de passe incorrect.',
        'invalid-email' => 'Email invalide.',
        'email-non-verifie' => 'Vérifie ton email (lien renvoyé).',
        'network-request-failed' => 'Pas de connexion Internet.',
        _ => 'Opération impossible (${e.code}).',
      };
    } catch (_) {
      message = 'Une erreur est survenue.';
    }
    chargement = false;
    _actualiser();
  }

  void _actualiser() {
    if (!_ferme) notifyListeners();
  }

  @override
  void dispose() {
    _ferme = true;
    super.dispose();
  }
}