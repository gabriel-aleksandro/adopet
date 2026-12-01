enum RequestStatus { pendente, aceito, recusado }

RequestStatus requestStatusFromString(String? value) {
  switch (value) {
    case 'aceito':
      return RequestStatus.aceito;
    case 'recusado':
      return RequestStatus.recusado;
    default:
      return RequestStatus.pendente;
  }
}

String requestStatusToString(RequestStatus status) {
  switch (status) {
    case RequestStatus.aceito:
      return 'aceito';
    case RequestStatus.recusado:
      return 'recusado';
    case RequestStatus.pendente:
      return 'pendente';
  }
}

String requestStatusLabel(RequestStatus status) {
  switch (status) {
    case RequestStatus.aceito:
      return 'Aceito';
    case RequestStatus.recusado:
      return 'Recusado';
    case RequestStatus.pendente:
      return 'Em análise';
  }
}

class AdoptionRequest {
  final String id;
  final String animalId;
  final String animalName;
  final String protetorId;
  final String userId;
  final String userEmail;
  final String telefone;
  final String residencia;
  final bool teveOutrosAnimais;
  final bool moradoresConcordam;
  final int horasDisponiveis;
  final String motivo;
  final RequestStatus status;

  const AdoptionRequest({
    required this.id,
    required this.animalId,
    required this.animalName,
    required this.protetorId,
    required this.userId,
    required this.userEmail,
    this.telefone = '',
    required this.residencia,
    required this.teveOutrosAnimais,
    required this.moradoresConcordam,
    required this.horasDisponiveis,
    required this.motivo,
    this.status = RequestStatus.pendente,
  });

  factory AdoptionRequest.fromMap(String id, Map<String, dynamic> map) {
    return AdoptionRequest(
      id: id,
      animalId: map['animalId'] as String? ?? '',
      animalName: map['animalName'] as String? ?? '',
      protetorId: map['protetorId'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      userEmail: map['userEmail'] as String? ?? '',
      telefone: map['telefone'] as String? ?? '',
      residencia: map['residencia'] as String? ?? '',
      teveOutrosAnimais: map['teveOutrosAnimais'] as bool? ?? false,
      moradoresConcordam: map['moradoresConcordam'] as bool? ?? true,
      horasDisponiveis: (map['horasDisponiveis'] as num?)?.toInt() ?? 0,
      motivo: map['motivo'] as String? ?? '',
      status: requestStatusFromString(map['status'] as String?),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'animalId': animalId,
      'animalName': animalName,
      'protetorId': protetorId,
      'userId': userId,
      'userEmail': userEmail,
      'telefone': telefone,
      'residencia': residencia,
      'teveOutrosAnimais': teveOutrosAnimais,
      'moradoresConcordam': moradoresConcordam,
      'horasDisponiveis': horasDisponiveis,
      'motivo': motivo,
      'status': requestStatusToString(status),
    };
  }

  AdoptionRequest copyWith({
    String? telefone,
    String? residencia,
    bool? teveOutrosAnimais,
    bool? moradoresConcordam,
    int? horasDisponiveis,
    String? motivo,
    RequestStatus? status,
  }) {
    return AdoptionRequest(
      id: id,
      animalId: animalId,
      animalName: animalName,
      protetorId: protetorId,
      userId: userId,
      userEmail: userEmail,
      telefone: telefone ?? this.telefone,
      residencia: residencia ?? this.residencia,
      teveOutrosAnimais: teveOutrosAnimais ?? this.teveOutrosAnimais,
      moradoresConcordam: moradoresConcordam ?? this.moradoresConcordam,
      horasDisponiveis: horasDisponiveis ?? this.horasDisponiveis,
      motivo: motivo ?? this.motivo,
      status: status ?? this.status,
    );
  }
}
