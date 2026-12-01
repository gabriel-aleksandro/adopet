import 'package:equatable/equatable.dart';

import '../../data/models/animal.dart';

abstract class AnimalEvent extends Equatable {
  const AnimalEvent();

  @override
  List<Object?> get props => [];
}

class AnimalSubscriptionRequested extends AnimalEvent {
  const AnimalSubscriptionRequested();
}

class AnimalListChanged extends AnimalEvent {
  final List<Animal> animals;
  const AnimalListChanged(this.animals);

  @override
  List<Object?> get props => [animals];
}

class AnimalListFailed extends AnimalEvent {
  final String message;
  const AnimalListFailed(this.message);

  @override
  List<Object?> get props => [message];
}

class AnimalCreateRequested extends AnimalEvent {
  final Animal animal;
  const AnimalCreateRequested(this.animal);

  @override
  List<Object?> get props => [animal];
}

class AnimalUpdateRequested extends AnimalEvent {
  final Animal animal;
  const AnimalUpdateRequested(this.animal);

  @override
  List<Object?> get props => [animal];
}

class AnimalDeleteRequested extends AnimalEvent {
  final Animal animal;
  const AnimalDeleteRequested(this.animal);

  @override
  List<Object?> get props => [animal];
}
