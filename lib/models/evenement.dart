import 'package:cloud_firestore/cloud_firestore.dart';

enum Categorie { atelier, conference, tournoi }

class Evenement {
  final String id;
  final String titre;
  final String description;
  final Categorie categorie;
  final DateTime date;
  final String lieu;
  final int places;
  final int nbInscrits;
  final String? imageUrl;
  final String organisateurId;

  const Evenement({
    required this.id,
    required this.titre,
    required this.description,
    required this.categorie,
    required this.date,
    required this.lieu,
    required this.places,
    this.nbInscrits = 0,
    this.imageUrl,
    required this.organisateurId,
  });

  int get placesRestantes => places - nbInscrits;
  bool get estComplet => placesRestantes <= 0;
  bool get estPasse => date.isBefore(DateTime.now());

  factory Evenement.fromMap(String id, Map<String, dynamic> map) {
    return Evenement(
      id: id,
      titre: map['titre'] as String,
      description: map['description'] as String,
      categorie: Categorie.values.byName(map['categorie'] as String),
      date: (map['date'] as Timestamp).toDate(),
      lieu: map['lieu'] as String,
      places: map['places'] as int,
      nbInscrits: map['nbInscrits'] as int? ?? 0,
      imageUrl: map['imageUrl'] as String?,
      organisateurId: map['organisateurId'] as String,
    );
  }

  Map<String, dynamic> toMap() => {
        'titre': titre,
        'description': description,
        'categorie': categorie.name,
        'date': Timestamp.fromDate(date),
        'lieu': lieu,
        'places': places,
        'nbInscrits': nbInscrits,
        'imageUrl': imageUrl,
        'organisateurId': organisateurId,
      };
}