class Evenement {
  final String id;
  final String titre;
  final String description;
  final String categorie;
  final DateTime date;
  final String lieu;
  final int places;
  final int nbInscrits;
  final String? imageUrl;
  final String organisateurId;

  Evenement({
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

  Map<String, dynamic> toMap() => {
        'titre': titre,
        'description': description,
        'categorie': categorie,
        'date': date,
        'lieu': lieu,
        'places': places,
        'nbInscrits': nbInscrits,
        'imageUrl': imageUrl,
        'organisateurId': organisateurId,
      };

  factory Evenement.fromMap(String id, Map<String, dynamic> map) => Evenement(
        id: id,
        titre: map['titre'],
        description: map['description'],
        categorie: map['categorie'],
        date: map['date'],
        lieu: map['lieu'],
        places: map['places'],
        nbInscrits: map['nbInscrits'] ?? 0,
        imageUrl: map['imageUrl'],
        organisateurId: map['organisateurId'],
      );
}