abstract class Utilisateur {
  final String id;
  final String nom;
  final String email;
  final String? photoUrl;

  const Utilisateur({
    required this.id,
    required this.nom,
    required this.email,
    this.photoUrl,
  });

  // Défini par chaque sous-classe (polymorphisme)
  String get role;
  bool get peutSInscrire;
  bool get peutPublier;

  // Crée la bonne sous-classe selon le rôle enregistré
  factory Utilisateur.fromMap(String id, Map<String, dynamic> map) {
    final nom = map['nom'] as String;
    final email = map['email'] as String;
    final photoUrl = map['photoUrl'] as String?;

    switch (map['role']) {
      case 'etudiant':
        return Etudiant(id: id, nom: nom, email: email, photoUrl: photoUrl);
      case 'organisateur':
        return Organisateur(id: id, nom: nom, email: email, photoUrl: photoUrl);
      default:
        throw ArgumentError('Rôle inconnu : ${map['role']}');
    }
  }

  Map<String, dynamic> toMap() => {
        'nom': nom,
        'email': email,
        'role': role,
        'photoUrl': photoUrl,
      };
}

class Etudiant extends Utilisateur {
  const Etudiant({
    required super.id,
    required super.nom,
    required super.email,
    super.photoUrl,
  });

  @override
  String get role => 'etudiant';

  @override
  bool get peutSInscrire => true;

  @override
  bool get peutPublier => false;
}

class Organisateur extends Utilisateur {
  const Organisateur({
    required super.id,
    required super.nom,
    required super.email,
    super.photoUrl,
  });

  @override
  String get role => 'organisateur';

  @override
  bool get peutSInscrire => false;

  @override
  bool get peutPublier => true;
}