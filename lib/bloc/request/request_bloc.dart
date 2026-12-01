import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/adoption_request.dart';
import '../../data/providers/request_data_provider.dart';
import 'request_event.dart';
import 'request_state.dart';

enum RequestScope { mine, received }

class RequestBloc extends Bloc<RequestEvent, RequestBlocState> {
  final RequestDataProvider _dataProvider;
  final RequestScope scope;
  final String ownerId;
  StreamSubscription<List<AdoptionRequest>>? _subscription;

  RequestBloc({
    required RequestDataProvider dataProvider,
    required this.scope,
    required this.ownerId,
  })  : _dataProvider = dataProvider,
        super(const RequestBlocState()) {
    on<RequestSubscriptionRequested>(_onSubscriptionRequested);
    on<RequestListChanged>(_onListChanged);
    on<RequestListFailed>(_onListFailed);
    on<RequestCreateRequested>(_onCreateRequested);
    on<RequestUpdateRequested>(_onUpdateRequested);
    on<RequestStatusChanged>(_onStatusChanged);
    on<RequestDeleteRequested>(_onDeleteRequested);
  }

  void _onSubscriptionRequested(RequestSubscriptionRequested event, Emitter<RequestBlocState> emit) {
    _subscription?.cancel();
    final stream = scope == RequestScope.mine
        ? _dataProvider.watchByUser(ownerId)
        : _dataProvider.watchByProtetor(ownerId);
    _subscription = stream.listen(
      (requests) => add(RequestListChanged(requests)),
      onError: (_) => add(const RequestListFailed('Não foi possível carregar os pedidos.')),
    );
  }

  void _onListChanged(RequestListChanged event, Emitter<RequestBlocState> emit) {
    emit(state.copyWith(status: RequestLoadStatus.success, requests: event.requests, clearError: true));
  }

  void _onListFailed(RequestListFailed event, Emitter<RequestBlocState> emit) {
    emit(state.copyWith(status: RequestLoadStatus.failure, errorMessage: event.message));
  }

  Future<void> _onCreateRequested(RequestCreateRequested event, Emitter<RequestBlocState> emit) async {
    emit(state.copyWith(isSubmitting: true, submitted: false, clearError: true));
    try {
      await _dataProvider.create(event.request);
      emit(state.copyWith(isSubmitting: false, submitted: true));
    } catch (e) {
      emit(state.copyWith(
        isSubmitting: false,
        submitted: false,
        errorMessage: 'Não foi possível enviar o pedido. Verifique sua conexão e tente novamente.',
      ));
    }
  }

  Future<void> _onUpdateRequested(RequestUpdateRequested event, Emitter<RequestBlocState> emit) async {
    emit(state.copyWith(isSubmitting: true, submitted: false, clearError: true));
    try {
      await _dataProvider.update(event.request);
      emit(state.copyWith(isSubmitting: false, submitted: true));
    } catch (e) {
      emit(state.copyWith(
        isSubmitting: false,
        submitted: false,
        errorMessage: 'Não foi possível salvar as alterações. Tente novamente.',
      ));
    }
  }

  Future<void> _onStatusChanged(RequestStatusChanged event, Emitter<RequestBlocState> emit) async {
    try {
      await _dataProvider.updateStatus(event.requestId, event.status);
    } catch (e) {
      emit(state.copyWith(status: RequestLoadStatus.failure, errorMessage: 'Não foi possível atualizar o pedido.'));
    }
  }

  Future<void> _onDeleteRequested(RequestDeleteRequested event, Emitter<RequestBlocState> emit) async {
    try {
      await _dataProvider.delete(event.requestId);
    } catch (e) {
      emit(state.copyWith(status: RequestLoadStatus.failure, errorMessage: 'Não foi possível cancelar o pedido.'));
    }
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
