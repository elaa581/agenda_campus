import 'package:cloud_firestore/cloud_firestore.dart';

class Inscription {
  final String evenementId;
  final String etudiantId;
  final DateTime dateInscription;

  const Inscription({
    required this.evenementId,
    required this.etudiantId,
    required this.dateInscription,
  });

  // Un seul document possible par étudiant et par événement
  String get id => '${evenementId}_$etudiantId';

  factory Inscription.fromMap(Map<String, dynamic> map) {
    return Inscription(
      evenementId: map['evenementId'] as String,
      etudiantId: map['etudiantId'] as String,
      dateInscription: (map['dateInscription'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
        'evenementId': evenementId,
        'etudiantId': etudiantId,
        'dateInscription': Timestamp.fromDate(dateInscription),
      };
}