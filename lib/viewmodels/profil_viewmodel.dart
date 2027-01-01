import '../repositories/image_repository.dart';
import '../repositories/utilisateur_repository.dart';

class ProfilViewModel {
  final UtilisateurRepository _utilisateurs = FirestoreUtilisateurRepository();
  final ImageRepository _images = CloudinaryImageRepository();

  Future<String> changerNom(String id, String nom) async {
    if (nom.trim().isEmpty) return 'Nom obligatoire.';
    try {
      await _utilisateurs
          .modifier(id, {'nom': nom.trim()})
          .timeout(const Duration(seconds: 10));
      return 'Profil enregistré.';
    } catch (_) {
      return 'Échec. Vérifie ta connexion.';
    }
  }

  Future<String?> changerPhoto(String id) async {
    try {
      final url = await _images.choisirEtEnvoyer();
      if (url == null) return null;
      await _utilisateurs.modifier(id, {'photoUrl': url});
      return 'Photo mise à jour.';
    } catch (_) {
      return 'Envoi de la photo impossible.';
    }
  }
}