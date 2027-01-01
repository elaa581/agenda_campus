import 'package:cloud_firestore/cloud_firestore.dart';

abstract interface class UtilisateurRepository {
  Future<void> modifier(String id, Map<String, dynamic> champs);
}

class FirestoreUtilisateurRepository implements UtilisateurRepository {
  @override
  Future<void> modifier(String id, Map<String, dynamic> champs) =>
      FirebaseFirestore.instance
          .collection('utilisateurs')
          .doc(id)
          .update(champs);
}