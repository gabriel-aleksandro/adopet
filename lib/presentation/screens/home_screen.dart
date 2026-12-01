import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app_colors.dart';
import '../../bloc/animal/animal_bloc.dart';
import '../../bloc/animal/animal_state.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/auth/auth_event.dart';
import '../../bloc/auth/auth_state.dart';
import '../../data/models/animal.dart';
import '../widgets/animal_card.dart';
import '../widgets/animal_details_sheet.dart';
import 'login_screen.dart';

enum _FilterOption { todos, caes, gatos }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  _FilterOption _filter = _FilterOption.todos;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Animal> _applyFilters(List<Animal> animals) {
    final query = _searchController.text.trim().toLowerCase();
    return animals.where((a) {
      final matchesFilter = switch (_filter) {
        _FilterOption.todos => true,
        _FilterOption.caes => a.species == Species.dog,
        _FilterOption.gatos => a.species == Species.cat,
      };
      final matchesQuery = query.isEmpty ||
          a.name.toLowerCase().contains(query) ||
          a.breed.toLowerCase().contains(query) ||
          a.city.toLowerCase().contains(query);
      return matchesFilter && matchesQuery;
    }).toList();
  }

  Future<void> _handleFavoriteTap(Animal animal) async {
    final authBloc = context.read<AuthBloc>();
    if (authBloc.state.status != AuthStatus.authenticated) {
      final loggedIn = await Navigator.of(context).push<bool>(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
      if (loggedIn != true) return;
    }
    if (!mounted) return;
    authBloc.add(AuthFavoriteToggled(animal.id));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Atualizando favoritos de ${animal.name}...')),
    );
  }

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
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Column(
                  children: [
                    Text('AdoPet', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                    SizedBox(height: 2),
                    Text('Adote com responsabilidade', style: TextStyle(color: Colors.white70, fontSize: 13)),
                  ],
                ),
                Positioned(
                  right: 12,
                  child: BlocBuilder<AuthBloc, AuthBlocState>(
                    builder: (context, authState) {
                      if (authState.user != null) return const SizedBox.shrink();
                      return OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const LoginScreen()),
                          );
                        },
                        icon: const Icon(Icons.login, size: 18, color: Colors.white),
                        label: const Text('Entrar', style: TextStyle(color: Colors.white)),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.white),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: BlocBuilder<AuthBloc, AuthBlocState>(
              builder: (context, authState) {
                return BlocBuilder<AnimalBloc, AnimalBlocState>(
                  builder: (context, animalState) {
                    if (animalState.status == AnimalStatus.loading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (animalState.status == AnimalStatus.failure && animalState.animals.isEmpty) {
                      return Center(child: Text(animalState.errorMessage ?? 'Não foi possível carregar os animais.'));
                    }
                    final animals = _applyFilters(animalState.animals);
                    return ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        TextField(
                          controller: _searchController,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            hintText: 'Buscar por nome, raça, cidade...',
                            prefixIcon: const Icon(Icons.search),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: const BorderSide(color: AppColors.cardBorder),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 36,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: [
                              _FilterChip(
                                label: 'Todos',
                                selected: _filter == _FilterOption.todos,
                                onTap: () => setState(() => _filter = _FilterOption.todos),
                              ),
                              _FilterChip(
                                label: 'Cães',
                                selected: _filter == _FilterOption.caes,
                                onTap: () => setState(() => _filter = _FilterOption.caes),
                              ),
                              _FilterChip(
                                label: 'Gatos',
                                selected: _filter == _FilterOption.gatos,
                                onTap: () => setState(() => _filter = _FilterOption.gatos),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (animals.isEmpty)
                          const Padding(
                            padding: EdgeInsets.only(top: 40),
                            child: Center(child: Text('Nenhum animal encontrado.')),
                          )
                        else
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: animals.length,
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              childAspectRatio: 0.78,
                            ),
                            itemBuilder: (context, index) {
                              final animal = animals[index];
                              final isFavorite = authState.user?.isFavorite(animal.id) ?? false;
                              return AnimalCard(
                                animal: animal,
                                isFavorite: isFavorite,
                                onTap: () => _openDetails(animal),
                                onFavoriteTap: () => _handleFavoriteTap(animal),
                              );
                            },
                          ),
                      ],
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

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: AppColors.primary,
        labelStyle: TextStyle(color: selected ? Colors.white : AppColors.primary, fontWeight: FontWeight.w600),
        backgroundColor: Colors.white,
        shape: const StadiumBorder(side: BorderSide(color: AppColors.primary)),
      ),
    );
  }
}
