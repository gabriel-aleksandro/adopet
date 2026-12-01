import 'package:equatable/equatable.dart';

import '../../data/models/adoption_request.dart';

abstract class RequestEvent extends Equatable {
  const RequestEvent();

  @override
  List<Object?> get props => [];
}

class RequestSubscriptionRequested extends RequestEvent {
  const RequestSubscriptionRequested();
}

class RequestListChanged extends RequestEvent {
  final List<AdoptionRequest> requests;
  const RequestListChanged(this.requests);

  @override
  List<Object?> get props => [requests];
}

class RequestListFailed extends RequestEvent {
  final String message;
  const RequestListFailed(this.message);

  @override
  List<Object?> get props => [message];
}

class RequestCreateRequested extends RequestEvent {
  final AdoptionRequest request;
  const RequestCreateRequested(this.request);

  @override
  List<Object?> get props => [request];
}

class RequestUpdateRequested extends RequestEvent {
  final AdoptionRequest request;
  const RequestUpdateRequested(this.request);

  @override
  List<Object?> get props => [request];
}

class RequestStatusChanged extends RequestEvent {
  final String requestId;
  final RequestStatus status;
  const RequestStatusChanged({required this.requestId, required this.status});

  @override
  List<Object?> get props => [requestId, status];
}

class RequestDeleteRequested extends RequestEvent {
  final String requestId;
  const RequestDeleteRequested(this.requestId);

  @override
  List<Object?> get props => [requestId];
}
