import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';

class AuthDataProvider {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  AuthDataProvider({FirebaseAuth? auth, FirebaseFirestore? firestore})
      : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  Stream<User?> get firebaseUserChanges => _auth.authStateChanges();

  CollectionReference<Map<String, dynamic>> get _users => _firestore.collection('users');

  Stream<AppUser?> watchAppUser(String uid) {
    return _users.doc(uid).snapshots().map((doc) {
      final data = doc.data();
      if (data == null) return null;
      return AppUser.fromMap(uid, data);
    });
  }

  Future<AppUser> signIn(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(email: email, password: password);
    final uid = credential.user!.uid;
    final doc = await _users.doc(uid).get();
    if (!doc.exists) {
      await _auth.signOut();
      throw Exception('Usuário autenticado, mas sem cadastro completo.');
    }
    return AppUser.fromMap(uid, doc.data()!);
  }

  Future<AppUser> signUp({
    required String email,
    required String password,
    required String displayName,
    required UserRole role,
  }) async {
    UserCredential credential;
    var isNewAccount = true;
    try {
      credential = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      if (e.code != 'email-already-in-use') rethrow;
      // Recover an account whose users doc was never written; a wrong password rethrows the original error.
      final recovered = await _auth
          .signInWithEmailAndPassword(email: email, password: password)
          .then<UserCredential?>((c) => c, onError: (_) => null);
      if (recovered == null) rethrow;
      credential = recovered;
      isNewAccount = false;
      // Complete account and right password: the user is already signed in, so treat it as a login.
      final existing = await _users.doc(credential.user!.uid).get();
      if (existing.exists) return AppUser.fromMap(existing.id, existing.data()!);
    }
    final user = credential.user!;
    final appUser = AppUser(uid: user.uid, email: email, displayName: displayName, role: role);
    try {
      await _users.doc(user.uid).set(appUser.toMap());
    } catch (_) {
      // Don't leave an Auth account without its users doc.
      if (isNewAccount) {
        await user.delete().catchError((_) => _auth.signOut());
      } else {
        await _auth.signOut();
      }
      rethrow;
    }
    return appUser;
  }

  Future<void> signOut() => _auth.signOut();

  Future<void> setFavorite(String uid, String animalId, bool isFavorite) async {
    await _users.doc(uid).update({
      'favoriteAnimalIds':
          isFavorite ? FieldValue.arrayUnion([animalId]) : FieldValue.arrayRemove([animalId]),
    });
  }
}
