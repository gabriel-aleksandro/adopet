import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app_colors.dart';
import '../../bloc/animal/animal_bloc.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/request/request_bloc.dart';
import '../../bloc/request/request_event.dart';
import '../../bloc/request/request_state.dart';
import '../../data/models/adoption_request.dart';
import '../../data/models/animal.dart';
import 'interest_form_screen.dart';

class MyRequestsScreen extends StatefulWidget {
  const MyRequestsScreen({super.key});

  @override
  State<MyRequestsScreen> createState() => _MyRequestsScreenState();
}

class _MyRequestsScreenState extends State<MyRequestsScreen> {
  Future<void> _confirmDelete(AdoptionRequest request) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cancelar pedido?'),
        content: Text('Seu pedido de adoção de ${request.animalName} será removido.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Voltar')),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Cancelar pedido', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      context.read<RequestBloc>().add(RequestDeleteRequested(request.id));
    }
  }

  void _editRequest(AdoptionRequest request) {
    final authUser = context.read<AuthBloc>().state.user;
    final animals = context.read<AnimalBloc>().state.animals;
    final matches = animals.where((a) => a.id == request.animalId);
    final animal = matches.isNotEmpty
        ? matches.first
        : Animal(
            id: request.animalId,
            name: request.animalName,
            breed: '',
            age: '',
            city: '',
            species: Species.dog,
            healthBadge: '',
            imageUrl: '',
            description: '',
            protetorId: request.protetorId,
            protetorName: '',
          );
    if (authUser == null) return;
    final requestBloc = context.read<RequestBloc>();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: requestBloc,
          child: InterestFormScreen(animal: animal, existingRequest: request),
        ),
      ),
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
            child: const Text('Meus pedidos de adoção', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          Expanded(
            child: BlocConsumer<RequestBloc, RequestBlocState>(
              // Only list/delete failures set status; form errors are shown by InterestFormScreen.
              listenWhen: (previous, current) =>
                  current.status == RequestLoadStatus.failure &&
                  (previous.status != current.status || previous.errorMessage != current.errorMessage),
              listener: (context, state) => ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(state.errorMessage ?? 'Algo deu errado.'))),
              builder: (context, state) {
                if (state.status == RequestLoadStatus.loading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state.status == RequestLoadStatus.failure && state.requests.isEmpty) {
                  return Center(child: Text(state.errorMessage ?? 'Não foi possível carregar os pedidos.'));
                }
                if (state.requests.isEmpty) {
                  return const Center(child: Text('Você ainda não pediu nenhuma adoção.'));
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: state.requests.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final request = state.requests[index];
                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(request.animalName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: _statusColor(request.status).withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  requestStatusLabel(request.status),
                                  style: TextStyle(color: _statusColor(request.status), fontSize: 11, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(request.motivo, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.grayText)),
                          const SizedBox(height: 8),
                          if (request.status == RequestStatus.pendente)
                            Row(
                              children: [
                                TextButton.icon(
                                  onPressed: () => _editRequest(request),
                                  icon: const Icon(Icons.edit, size: 16),
                                  label: const Text('Editar'),
                                ),
                                TextButton.icon(
                                  onPressed: () => _confirmDelete(request),
                                  icon: const Icon(Icons.delete, size: 16, color: Colors.red),
                                  label: const Text('Cancelar', style: TextStyle(color: Colors.red)),
                                ),
                              ],
                            )
                          else
                            TextButton.icon(
                              onPressed: () => _confirmDelete(request),
                              icon: const Icon(Icons.delete, size: 16, color: Colors.red),
                              label: const Text('Remover do histórico', style: TextStyle(color: Colors.red)),
                            ),
                        ],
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

  Color _statusColor(RequestStatus status) {
    switch (status) {
      case RequestStatus.aceito:
        return AppColors.badgeText;
      case RequestStatus.recusado:
        return Colors.red;
      case RequestStatus.pendente:
        return Colors.orange;
    }
  }
}
