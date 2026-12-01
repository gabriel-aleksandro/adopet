import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/animal.dart';
import '../../data/providers/animal_data_provider.dart';
import 'animal_event.dart';
import 'animal_state.dart';

enum AnimalScope { all, mine }

class AnimalBloc extends Bloc<AnimalEvent, AnimalBlocState> {
  final AnimalDataProvider _dataProvider;
  final AnimalScope scope;
  final String? protetorId;
  StreamSubscription<List<Animal>>? _subscription;

  AnimalBloc({
    required AnimalDataProvider dataProvider,
    this.scope = AnimalScope.all,
    this.protetorId,
  })  : _dataProvider = dataProvider,
        super(const AnimalBlocState()) {
    on<AnimalSubscriptionRequested>(_onSubscriptionRequested);
    on<AnimalListChanged>(_onListChanged);
    on<AnimalListFailed>(_onListFailed);
    on<AnimalCreateRequested>(_onCreateRequested);
    on<AnimalUpdateRequested>(_onUpdateRequested);
    on<AnimalDeleteRequested>(_onDeleteRequested);
  }

  void _onSubscriptionRequested(AnimalSubscriptionRequested event, Emitter<AnimalBlocState> emit) {
    _subscription?.cancel();
    final stream = (scope == AnimalScope.mine && protetorId != null)
        ? _dataProvider.watchByProtetor(protetorId!)
        : _dataProvider.watchAll();
    _subscription = stream.listen(
      (animals) => add(AnimalListChanged(animals)),
      onError: (_) => add(const AnimalListFailed('Não foi possível carregar os animais.')),
    );
  }

  void _onListChanged(AnimalListChanged event, Emitter<AnimalBlocState> emit) {
    emit(state.copyWith(status: AnimalStatus.success, animals: event.animals, clearError: true));
  }

  void _onListFailed(AnimalListFailed event, Emitter<AnimalBlocState> emit) {
    emit(state.copyWith(status: AnimalStatus.failure, errorMessage: event.message));
  }

  Future<void> _onCreateRequested(AnimalCreateRequested event, Emitter<AnimalBlocState> emit) async {
    emit(state.copyWith(isSubmitting: true, submitted: false, clearError: true));
    try {
      await _dataProvider.create(event.animal);
      emit(state.copyWith(isSubmitting: false, submitted: true));
    } catch (e) {
      emit(state.copyWith(
        isSubmitting: false,
        submitted: false,
        errorMessage: 'Não foi possível cadastrar o animal. Tente novamente.',
      ));
    }
  }

  Future<void> _onUpdateRequested(AnimalUpdateRequested event, Emitter<AnimalBlocState> emit) async {
    emit(state.copyWith(isSubmitting: true, submitted: false, clearError: true));
    try {
      await _dataProvider.update(event.animal);
      emit(state.copyWith(isSubmitting: false, submitted: true));
    } catch (e) {
      emit(state.copyWith(
        isSubmitting: false,
        submitted: false,
        errorMessage: 'Não foi possível salvar as alterações. Tente novamente.',
      ));
    }
  }

  Future<void> _onDeleteRequested(AnimalDeleteRequested event, Emitter<AnimalBlocState> emit) async {
    try {
      await _dataProvider.delete(event.animal);
    } catch (e) {
      emit(state.copyWith(status: AnimalStatus.failure, errorMessage: 'Não foi possível remover ${event.animal.name}.'));
    }
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
