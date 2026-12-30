class Inscription {
  final String evenementId;
  final String etudiantId;
  final DateTime dateInscription;

  Inscription({
    required this.evenementId,
    required this.etudiantId,
    required this.dateInscription,
  });

  // Un seul document possible par étudiant et par événement
  String get id => '${evenementId}_$etudiantId';

  Map<String, dynamic> toMap() => {
        'evenementId': evenementId,
        'etudiantId': etudiantId,
        'dateInscription': dateInscription,
      };

  factory Inscription.fromMap(Map<String, dynamic> map) => Inscription(
        evenementId: map['evenementId'],
        etudiantId: map['etudiantId'],
        dateInscription: map['dateInscription'],
      );
}