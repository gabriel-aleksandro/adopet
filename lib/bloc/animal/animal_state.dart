import 'package:equatable/equatable.dart';

import '../../data/models/animal.dart';

enum AnimalStatus { loading, success, failure }

class AnimalBlocState extends Equatable {
  final AnimalStatus status;
  final List<Animal> animals;
  final String? errorMessage;
  final bool isSubmitting;
  final bool submitted;

  const AnimalBlocState({
    this.status = AnimalStatus.loading,
    this.animals = const [],
    this.errorMessage,
    this.isSubmitting = false,
    this.submitted = false,
  });

  AnimalBlocState copyWith({
    AnimalStatus? status,
    List<Animal>? animals,
    String? errorMessage,
    bool clearError = false,
    bool? isSubmitting,
    bool? submitted,
  }) {
    return AnimalBlocState(
      status: status ?? this.status,
      animals: animals ?? this.animals,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isSubmitting: isSubmitting ?? this.isSubmitting,
      submitted: submitted ?? this.submitted,
    );
  }

  @override
  List<Object?> get props => [status, animals, errorMessage, isSubmitting, submitted];
}
