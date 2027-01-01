import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/utilisateur.dart';

class InscriptionException implements Exception {
  final String message;
  InscriptionException(this.message);
}

abstract interface class InscriptionRepository {
  Future<void> inscrire(String evenementId, Utilisateur u);
  Future<void> desinscrire(String evenementId, String etudiantId);
  Stream<Set<String>> mesEvenements(String etudiantId);
  Stream<List<String>> nomsInscrits(String evenementId);
}

class FirestoreInscriptionRepository implements InscriptionRepository {
  final _db = FirebaseFirestore.instance;

  @override
  Future<void> inscrire(String evenementId, Utilisateur u) {
    final evRef = _db.collection('evenements').doc(evenementId);
    final inRef = _db.collection('inscriptions').doc('${evenementId}_${u.id}');
    return _db.runTransaction((tx) async {
      final ev = await tx.get(evRef);
      final ins = await tx.get(inRef);
      if (!ev.exists) throw InscriptionException('Événement supprimé.');
      if (ins.exists) throw InscriptionException('Tu es déjà inscrit.');
      final nb = ev['nbInscrits'] as int;
      if (nb >= ev['places']) throw InscriptionException('Événement complet.');
      if ((ev['date'] as Timestamp).toDate().isBefore(DateTime.now())) {
        throw InscriptionException('La date est déjà passée.');
      }
      tx.set(inRef, {
        'evenementId': evenementId,
        'etudiantId': u.id,
        'nom': u.nom,
        'dateInscription': FieldValue.serverTimestamp(),
      });
      tx.update(evRef, {'nbInscrits': nb + 1});
    });
  }

  @override
  Future<void> desinscrire(String evenementId, String etudiantId) {
    final evRef = _db.collection('evenements').doc(evenementId);
    final inRef =
        _db.collection('inscriptions').doc('${evenementId}_$etudiantId');
    return _db.runTransaction((tx) async {
      final ev = await tx.get(evRef);
      final ins = await tx.get(inRef);
      if (!ins.exists) return;
      tx.delete(inRef);
      if (ev.exists) tx.update(evRef, {'nbInscrits': ev['nbInscrits'] - 1});
    });
  }

  @override
  Stream<Set<String>> mesEvenements(String etudiantId) => _db
      .collection('inscriptions')
      .where('etudiantId', isEqualTo: etudiantId)
      .snapshots()
      .map((s) => s.docs.map((d) => d['evenementId'] as String).toSet());

  @override
  Stream<List<String>> nomsInscrits(String evenementId) => _db
      .collection('inscriptions')
      .where('evenementId', isEqualTo: evenementId)
      .snapshots()
      .map((s) => s.docs.map((d) => d['nom'] as String).toList());
}