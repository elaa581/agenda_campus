import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/evenement.dart';

abstract interface class EvenementRepository {
  Stream<List<Evenement>> lister();
  Future<void> enregistrer(Evenement e);
  Future<void> supprimer(String id);
}

class FirestoreEvenementRepository implements EvenementRepository {
  final _col = FirebaseFirestore.instance.collection('evenements');

  @override
  Stream<List<Evenement>> lister() =>
      _col.orderBy('date').snapshots().map((s) => s.docs.map((d) {
            final data = d.data();
            data['date'] = (data['date'] as Timestamp).toDate();
            return Evenement.fromMap(d.id, data);
          }).toList());

  @override
  Future<void> enregistrer(Evenement e) {
    if (e.id.isEmpty) return _col.add(e.toMap());
    final data = e.toMap()..remove('nbInscrits');
    return _col.doc(e.id).update(data);
  }

  @override
  Future<void> supprimer(String id) => _col.doc(id).delete();
}