import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/animal.dart';

class AnimalDataProvider {
  final FirebaseFirestore _firestore;

  AnimalDataProvider({FirebaseFirestore? firestore}) : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _animals => _firestore.collection('animals');

  Stream<List<Animal>> watchAll() {
    return _animals.orderBy('name').snapshots().map(
          (snapshot) => snapshot.docs.map((doc) => Animal.fromMap(doc.id, doc.data())).toList(),
        );
  }

  Stream<List<Animal>> watchByProtetor(String protetorId) {
    return _animals.where('protetorId', isEqualTo: protetorId).snapshots().map(
          (snapshot) => snapshot.docs.map((doc) => Animal.fromMap(doc.id, doc.data())).toList(),
        );
  }

  Future<String> create(Animal animal) async {
    final doc = await _animals.add({
      ...animal.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  Future<void> update(Animal animal) {
    return _animals.doc(animal.id).update(animal.toMap());
  }

  /// Deletes the animal together with its adoption requests.
  Future<void> delete(Animal animal) async {
    // protetorId filter keeps the query within what the security rules let the protetor read.
    final requests = await _firestore
        .collection('adoption_requests')
        .where('animalId', isEqualTo: animal.id)
        .where('protetorId', isEqualTo: animal.protetorId)
        .get();
    // shortcut: one batch holds at most 500 writes, enough for one animal's requests.
    final batch = _firestore.batch();
    for (final doc in requests.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(_animals.doc(animal.id));
    await batch.commit();
  }
}
