import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/utilisateur.dart';

abstract interface class AuthRepository {
  Future<void> inscrire(String nom, String email, String motDePasse, String role);
  Future<void> connecter(String email, String motDePasse);
  Future<void> connecterGoogle();
  Future<void> reinitialiser(String email);
  Future<void> choisirRole(String role);
  Future<void> deconnecter();
  Stream<User?> get etat;
  Stream<Utilisateur?> profil(String uid);
}

class FirebaseAuthRepository implements AuthRepository {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;
    @override
  Future<void> connecter(String email, String motDePasse) async {
    final r = await _auth.signInWithEmailAndPassword(
        email: email, password: motDePasse);
    if (!r.user!.emailVerified) {
      await r.user!.sendEmailVerification();
      await _auth.signOut();
      throw FirebaseAuthException(code: 'email-non-verifie');
    }
  }

  @override
  Future<void> connecterGoogle() async =>
      await _auth.signInWithProvider(GoogleAuthProvider());

  @override
  Future<void> reinitialiser(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  @override
  Future<void> choisirRole(String role) {
    final u = _auth.currentUser!;
    return _db.collection('utilisateurs').doc(u.uid).set({
      'nom': u.displayName ?? '',
      'email': u.email,
      'role': role,
      'photoUrl': u.photoURL,
    });
  }

  @override
  Future<void> deconnecter() => _auth.signOut();

  @override
  Stream<User?> get etat => _auth.authStateChanges();

  @override
  Stream<Utilisateur?> profil(String uid) =>
      _db.collection('utilisateurs').doc(uid).snapshots().map((d) =>
          d.exists ? Utilisateur.fromMap(d.id, d.data()!) : null);

  @override
  Future<void> inscrire(String nom, String email, String motDePasse, String role) async {
    final resultat = await _auth.createUserWithEmailAndPassword(
        email: email, password: motDePasse);
    final user = resultat.user!;
    try {
      await _db.collection('utilisateurs').doc(user.uid).set(
          {'nom': nom, 'email': email, 'role': role, 'photoUrl': null});
    } catch (e) {
      await user.delete(); // évite un compte sans rôle
      rethrow;
    }
    await user.sendEmailVerification();
    await _auth.signOut();
  }
}