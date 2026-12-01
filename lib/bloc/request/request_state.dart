import 'package:equatable/equatable.dart';

import '../../data/models/adoption_request.dart';

enum RequestLoadStatus { loading, success, failure }

class RequestBlocState extends Equatable {
  final RequestLoadStatus status;
  final List<AdoptionRequest> requests;
  final String? errorMessage;
  final bool isSubmitting;
  final bool submitted;

  const RequestBlocState({
    this.status = RequestLoadStatus.loading,
    this.requests = const [],
    this.errorMessage,
    this.isSubmitting = false,
    this.submitted = false,
  });

  RequestBlocState copyWith({
    RequestLoadStatus? status,
    List<AdoptionRequest>? requests,
    String? errorMessage,
    bool clearError = false,
    bool? isSubmitting,
    bool? submitted,
  }) {
    return RequestBlocState(
      status: status ?? this.status,
      requests: requests ?? this.requests,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isSubmitting: isSubmitting ?? this.isSubmitting,
      submitted: submitted ?? this.submitted,
    );
  }

  @override
  List<Object?> get props => [status, requests, errorMessage, isSubmitting, submitted];
}
