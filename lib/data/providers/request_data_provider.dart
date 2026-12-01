import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/adoption_request.dart';

class RequestDataProvider {
  final FirebaseFirestore _firestore;

  RequestDataProvider({FirebaseFirestore? firestore}) : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _requests => _firestore.collection('adoption_requests');

  Stream<List<AdoptionRequest>> watchByUser(String userId) {
    return _requests.where('userId', isEqualTo: userId).snapshots().map(
          (snapshot) => snapshot.docs.map((doc) => AdoptionRequest.fromMap(doc.id, doc.data())).toList(),
        );
  }

  Stream<List<AdoptionRequest>> watchByProtetor(String protetorId) {
    return _requests.where('protetorId', isEqualTo: protetorId).snapshots().map(
          (snapshot) => snapshot.docs.map((doc) => AdoptionRequest.fromMap(doc.id, doc.data())).toList(),
        );
  }

  Future<String> create(AdoptionRequest request) async {
    final doc = await _requests.add({
      ...request.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  /// Writes only the adopter-editable fields so a concurrent status change by the protetor is not reverted.
  Future<void> update(AdoptionRequest request) {
    return _requests.doc(request.id).update({
      'telefone': request.telefone,
      'residencia': request.residencia,
      'teveOutrosAnimais': request.teveOutrosAnimais,
      'moradoresConcordam': request.moradoresConcordam,
      'horasDisponiveis': request.horasDisponiveis,
      'motivo': request.motivo,
    });
  }

  Future<void> updateStatus(String requestId, RequestStatus status) {
    return _requests.doc(requestId).update({'status': requestStatusToString(status)});
  }

  Future<void> delete(String requestId) {
    return _requests.doc(requestId).delete();
  }
}
