import '../models/evenement.dart';
import '../repositories/evenement_repository.dart';

class EvenementViewModel {
  final EvenementRepository _repo = FirestoreEvenementRepository();
  late final Stream<List<Evenement>> evenements = _repo.lister();

  List<Evenement> filtrer(List<Evenement> liste, String texte, String categorie) =>
      liste
          .where((e) =>
              e.titre.toLowerCase().contains(texte.toLowerCase()) &&
              (categorie == 'Tous' || e.categorie == categorie))
          .toList();

  Future<String?> enregistrer(Evenement e) => _executer(_repo.enregistrer(e));
  Future<String?> supprimer(String id) => _executer(_repo.supprimer(id));

  // Renvoie null si tout va bien, sinon le message d'erreur
  Future<String?> _executer(Future<void> action) async {
    try {
      await action.timeout(const Duration(seconds: 10));
      return null;
    } catch (_) {
      return 'Échec. Vérifie ta connexion.';
    }
  }
}