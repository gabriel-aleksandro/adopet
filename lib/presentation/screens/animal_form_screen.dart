import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app_colors.dart';
import '../../bloc/animal/animal_bloc.dart';
import '../../bloc/animal/animal_event.dart';
import '../../bloc/animal/animal_state.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../data/models/animal.dart';
import '../../data/providers/animal_image_data_provider.dart';

class AnimalFormScreen extends StatefulWidget {
  final Animal? existingAnimal;

  const AnimalFormScreen({super.key, this.existingAnimal});

  @override
  State<AnimalFormScreen> createState() => _AnimalFormScreenState();
}

class _AnimalFormScreenState extends State<AnimalFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _breedController;
  late final TextEditingController _ageController;
  late final TextEditingController _cityController;
  late final TextEditingController _healthController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _imageUrlController;
  Species _species = Species.dog;
  bool _fetchingImage = false;

  bool get _isEditing => widget.existingAnimal != null;

  @override
  void initState() {
    super.initState();
    final a = widget.existingAnimal;
    _nameController = TextEditingController(text: a?.name ?? '');
    _breedController = TextEditingController(text: a?.breed ?? '');
    _ageController = TextEditingController(text: a?.age ?? '');
    _cityController = TextEditingController(text: a?.city ?? '');
    _healthController = TextEditingController(text: a?.healthBadge ?? 'Vacinado');
    _descriptionController = TextEditingController(text: a?.description ?? '');
    _imageUrlController = TextEditingController(text: a?.imageUrl ?? '');
    _species = a?.species ?? Species.dog;
    _imageUrlController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _breedController.dispose();
    _ageController.dispose();
    _cityController.dispose();
    _healthController.dispose();
    _descriptionController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _fetchRandomImage() async {
    setState(() => _fetchingImage = true);
    try {
      final provider = AnimalImageDataProvider();
      final url = await provider.fetchRandomImage(_species);
      if (!mounted) return;
      setState(() => _imageUrlController.text = url);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Não foi possível buscar uma imagem: $e')));
    } finally {
      if (mounted) setState(() => _fetchingImage = false);
    }
  }

  void _handleSubmit() {
    if (!_formKey.currentState!.validate()) return;
    final authUser = context.read<AuthBloc>().state.user!;
    final animalBloc = context.read<AnimalBloc>();

    if (_isEditing) {
      final updated = widget.existingAnimal!.copyWith(
        name: _nameController.text.trim(),
        breed: _breedController.text.trim(),
        age: _ageController.text.trim(),
        city: _cityController.text.trim(),
        species: _species,
        healthBadge: _healthController.text.trim(),
        imageUrl: _imageUrlController.text.trim(),
        description: _descriptionController.text.trim(),
      );
      animalBloc.add(AnimalUpdateRequested(updated));
    } else {
      final animal = Animal(
        id: '',
        name: _nameController.text.trim(),
        breed: _breedController.text.trim(),
        age: _ageController.text.trim(),
        city: _cityController.text.trim(),
        species: _species,
        healthBadge: _healthController.text.trim(),
        imageUrl: _imageUrlController.text.trim(),
        description: _descriptionController.text.trim(),
        protetorId: authUser.uid,
        protetorName: authUser.displayName,
      );
      animalBloc.add(AnimalCreateRequested(animal));
    }
  }

  void _handleBlocState(BuildContext context, AnimalBlocState state) {
    if (state.submitted) {
      Navigator.of(context).pop();
      return;
    }
    if (state.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.errorMessage!)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AnimalBloc, AnimalBlocState>(
      listenWhen: (previous, current) =>
          (!previous.submitted && current.submitted) ||
          (current.errorMessage != null && previous.errorMessage != current.errorMessage),
      listener: _handleBlocState,
      child: Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Editar animal' : 'Novo animal')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Espécie', style: TextStyle(fontWeight: FontWeight.bold)),
              Row(
                children: [
                  Expanded(
                    child: RadioListTile<Species>(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Cão'),
                      value: Species.dog,
                      groupValue: _species,
                      activeColor: AppColors.primary,
                      onChanged: (v) => setState(() => _species = v!),
                    ),
                  ),
                  Expanded(
                    child: RadioListTile<Species>(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Gato'),
                      value: Species.cat,
                      groupValue: _species,
                      activeColor: AppColors.primary,
                      onChanged: (v) => setState(() => _species = v!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nome', border: OutlineInputBorder()),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Informe o nome' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _breedController,
                decoration: const InputDecoration(labelText: 'Raça', border: OutlineInputBorder()),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Informe a raça' : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _ageController,
                      decoration: const InputDecoration(labelText: 'Idade', hintText: 'Ex: 2 anos', border: OutlineInputBorder()),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Informe a idade' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _cityController,
                      decoration: const InputDecoration(labelText: 'Cidade', border: OutlineInputBorder()),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Informe a cidade' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _healthController,
                decoration: const InputDecoration(labelText: 'Status de saúde', hintText: 'Ex: Vacinado, Castrada', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Descrição', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 16),
              const Text('Foto do animal', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _imageUrlController,
                decoration: const InputDecoration(labelText: 'URL da imagem', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _fetchingImage ? null : _fetchRandomImage,
                icon: _fetchingImage
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.shuffle),
                label: Text(_fetchingImage ? 'Buscando...' : 'Buscar foto aleatória na internet'),
              ),
              if (_imageUrlController.text.isNotEmpty) ...[
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    _imageUrlController.text,
                    height: 160,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: 160,
                      color: AppColors.photoBg,
                      alignment: Alignment.center,
                      child: const Icon(Icons.image_not_supported, color: AppColors.primary),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: context.watch<AnimalBloc>().state.isSubmitting ? null : _handleSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text(
                    _isEditing ? 'Salvar alterações' : 'Cadastrar animal',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
    );
  }
}
