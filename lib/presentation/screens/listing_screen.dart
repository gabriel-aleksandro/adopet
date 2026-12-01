import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app_colors.dart';
import '../../bloc/animal/animal_bloc.dart';
import '../../bloc/animal/animal_state.dart';
import '../../data/models/animal.dart';
import '../widgets/animal_details_sheet.dart';

class ListingScreen extends StatefulWidget {
  const ListingScreen({super.key});

  @override
  State<ListingScreen> createState() => _ListingScreenState();
}

class _ListingScreenState extends State<ListingScreen> {
  Species _species = Species.dog;
  int _visibleCount = 5;

  void _openDetails(Animal animal) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => AnimalDetailsSheet(animal: animal),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 18),
            color: AppColors.primary,
            child: const Text('Todos os animais', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
          ),
          BlocBuilder<AnimalBloc, AnimalBlocState>(
            builder: (context, state) {
              final dogsCount = state.animals.where((a) => a.species == Species.dog).length;
              final catsCount = state.animals.where((a) => a.species == Species.cat).length;
              return Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: Text('Cães ($dogsCount)'),
                        selected: _species == Species.dog,
                        onSelected: (_) => setState(() {
                          _species = Species.dog;
                          _visibleCount = 5;
                        }),
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(color: _species == Species.dog ? Colors.white : AppColors.primary),
                        backgroundColor: Colors.white,
                        shape: const StadiumBorder(side: BorderSide(color: AppColors.primary)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ChoiceChip(
                        label: Text('Gatos ($catsCount)'),
                        selected: _species == Species.cat,
                        onSelected: (_) => setState(() {
                          _species = Species.cat;
                          _visibleCount = 5;
                        }),
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(color: _species == Species.cat ? Colors.white : AppColors.primary),
                        backgroundColor: Colors.white,
                        shape: const StadiumBorder(side: BorderSide(color: AppColors.primary)),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          Expanded(
            child: BlocBuilder<AnimalBloc, AnimalBlocState>(
              builder: (context, state) {
                if (state.status == AnimalStatus.loading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state.status == AnimalStatus.failure && state.animals.isEmpty) {
                  return Center(child: Text(state.errorMessage ?? 'Não foi possível carregar os animais.'));
                }
                final animals = state.animals.where((a) => a.species == _species).toList();
                final visible = animals.take(_visibleCount).toList();
                final hasMore = visible.length < animals.length;

                if (visible.isEmpty) {
                  return const Center(child: Text('Nenhum animal cadastrado nessa categoria.'));
                }

                return ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: visible.length + (hasMore ? 1 : 0),
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    if (index == visible.length) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: OutlinedButton(
                          onPressed: () => setState(() => _visibleCount += 5),
                          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(44)),
                          child: const Text('Carregar mais', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                        ),
                      );
                    }
                    final animal = visible[index];
                    return InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => _openDetails(animal),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        padding: const EdgeInsets.all(8),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: SizedBox(
                                width: 46,
                                height: 46,
                                child: animal.imageUrl.isEmpty
                                    ? Container(color: AppColors.photoBg, child: const Icon(Icons.pets, color: AppColors.primary))
                                    : Image.network(
                                        animal.imageUrl,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Container(
                                          color: AppColors.photoBg,
                                          child: const Icon(Icons.image_not_supported, color: AppColors.primary),
                                        ),
                                      ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('${animal.name} · ${animal.breed}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                  Text('${animal.age} · ${animal.city}', style: const TextStyle(fontSize: 11, color: AppColors.grayText)),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right, color: AppColors.grayText),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
