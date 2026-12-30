abstract class Utilisateur {
  final String id;
  final String nom;
  final String email;
  final String? photoUrl;

  Utilisateur({
    required this.id,
    required this.nom,
    required this.email,
    this.photoUrl,
  });

  String get role;
  bool get peutSInscrire;
  bool get peutCreerEvenement;

  Map<String, dynamic> toMap() => {
        'nom': nom,
        'email': email,
        'role': role,
        'photoUrl': photoUrl,
      };

  factory Utilisateur.fromMap(String id, Map<String, dynamic> map) {
    if (map['role'] == 'organisateur') {
      return Organisateur(
          id: id, nom: map['nom'], email: map['email'], photoUrl: map['photoUrl']);
    }
    return Etudiant(
        id: id, nom: map['nom'], email: map['email'], photoUrl: map['photoUrl']);
  }
}

class Etudiant extends Utilisateur {
  Etudiant({required super.id, required super.nom, required super.email, super.photoUrl});

  @override
  String get role => 'etudiant';
  @override
  bool get peutSInscrire => true;
  @override
  bool get peutCreerEvenement => false;
}

class Organisateur extends Utilisateur {
  Organisateur({required super.id, required super.nom, required super.email, super.photoUrl});

  @override
  String get role => 'organisateur';
  @override
  bool get peutSInscrire => false;
  @override
  bool get peutCreerEvenement => true;
}