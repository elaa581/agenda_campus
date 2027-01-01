import '../models/utilisateur.dart';
import '../repositories/inscription_repository.dart';

class ParticipationViewModel {
  final InscriptionRepository repo = FirestoreInscriptionRepository();

  Future<String> inscrire(String id, Utilisateur u) =>
      _executer(repo.inscrire(id, u), 'Inscription confirmée.');

  Future<String> desinscrire(String id, Utilisateur u) =>
      _executer(repo.desinscrire(id, u.id), 'Désinscription effectuée.');

  Future<String> _executer(Future<void> action, String succes) async {
    try {
      await action;
      return succes;
    } on InscriptionException catch (e) {
      return e.message;
    } catch (_) {
      return 'Échec. Vérifie ta connexion.';
    }
  }
}