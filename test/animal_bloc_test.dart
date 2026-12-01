import 'dart:async';

import 'package:adopet/bloc/animal/animal_bloc.dart';
import 'package:adopet/bloc/animal/animal_event.dart';
import 'package:adopet/bloc/animal/animal_state.dart';
import 'package:adopet/data/models/adoption_request.dart';
import 'package:adopet/data/models/animal.dart';
import 'package:adopet/data/providers/animal_data_provider.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAnimalDataProvider implements AnimalDataProvider {
  final controller = StreamController<List<Animal>>();
  bool failWrites = false;

  @override
  Stream<List<Animal>> watchAll() => controller.stream;

  @override
  Stream<List<Animal>> watchByProtetor(String protetorId) => controller.stream;

  @override
  Future<String> create(Animal animal) async {
    if (failWrites) throw Exception('offline');
    return 'new-id';
  }

  @override
  Future<void> update(Animal animal) async {
    if (failWrites) throw Exception('offline');
  }

  @override
  Future<void> delete(Animal animal) async {
    if (failWrites) throw Exception('offline');
  }
}

const _rex = Animal(
  id: 'a1',
  name: 'Rex',
  breed: 'SRD',
  age: '2 anos',
  city: 'Campinas',
  species: Species.dog,
  healthBadge: 'Vacinado',
  imageUrl: '',
  description: '',
  protetorId: 'p1',
  protetorName: 'Ana',
);

void main() {
  group('AnimalBloc', () {
    late _FakeAnimalDataProvider provider;
    late AnimalBloc bloc;

    setUp(() {
      provider = _FakeAnimalDataProvider();
      bloc = AnimalBloc(dataProvider: provider)..add(const AnimalSubscriptionRequested());
    });

    tearDown(() => bloc.close());

    test('stream error becomes a failure state, not an empty success', () async {
      await Future<void>.delayed(Duration.zero);
      provider.controller.addError(Exception('permission-denied'));
      final state = await bloc.stream.firstWhere((s) => s.status != AnimalStatus.loading);
      expect(state.status, AnimalStatus.failure);
      expect(state.errorMessage, isNotNull);
    });

    test('create reports success only after the write completes', () async {
      bloc.add(const AnimalCreateRequested(_rex));
      final state = await bloc.stream.firstWhere((s) => !s.isSubmitting);
      expect(state.submitted, isTrue);
      expect(state.errorMessage, isNull);
    });

    test('failed create surfaces an error and does not mark submitted', () async {
      provider.failWrites = true;
      bloc.add(const AnimalCreateRequested(_rex));
      final state = await bloc.stream.firstWhere((s) => !s.isSubmitting);
      expect(state.submitted, isFalse);
      expect(state.errorMessage, isNotNull);
    });
  });

  test('AdoptionRequest survives a toMap/fromMap round trip', () {
    const request = AdoptionRequest(
      id: 'r1',
      animalId: 'a1',
      animalName: 'Rex',
      protetorId: 'p1',
      userId: 'u1',
      userEmail: 'u@x.com',
      telefone: '19999998888',
      residencia: 'Apartamento',
      teveOutrosAnimais: true,
      moradoresConcordam: false,
      horasDisponiveis: 3,
      motivo: 'companhia',
      status: RequestStatus.aceito,
    );
    final copy = AdoptionRequest.fromMap('r1', request.toMap());
    expect(copy.toMap(), request.toMap());
  });
}
