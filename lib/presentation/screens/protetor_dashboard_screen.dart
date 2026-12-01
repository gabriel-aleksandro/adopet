import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app_colors.dart';
import '../../bloc/animal/animal_bloc.dart';
import '../../bloc/animal/animal_event.dart';
import '../../bloc/animal/animal_state.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/request/request_bloc.dart';
import '../../bloc/request/request_event.dart';
import '../../bloc/request/request_state.dart';
import '../../data/models/adoption_request.dart';
import '../../data/models/animal.dart';
import '../../data/providers/animal_data_provider.dart';
import '../../data/providers/request_data_provider.dart';
import 'animal_form_screen.dart';

class ProtetorDashboardScreen extends StatefulWidget {
  const ProtetorDashboardScreen({super.key});

  @override
  State<ProtetorDashboardScreen> createState() => _ProtetorDashboardScreenState();
}

class _ProtetorDashboardScreenState extends State<ProtetorDashboardScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _confirmDeleteAnimal(Animal animal, AnimalBloc animalBloc) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Remover animal?'),
        content: Text('${animal.name} será removido da listagem de adoção.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Remover', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      animalBloc.add(AnimalDeleteRequested(animal));
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = context.read<AuthBloc>().state.user!.uid;

    return SafeArea(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            color: AppColors.primary,
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 18, bottom: 4),
                  child: Text('Painel do protetor', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                ),
                TabBar(
                  controller: _tabController,
                  indicatorColor: Colors.white,
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white70,
                  tabs: const [
                    Tab(text: 'Meus animais'),
                    Tab(text: 'Pedidos recebidos'),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                BlocProvider(
                  create: (context) => AnimalBloc(
                    dataProvider: context.read<AnimalDataProvider>(),
                    scope: AnimalScope.mine,
                    protetorId: uid,
                  )..add(const AnimalSubscriptionRequested()),
                  child: _MyAnimalsTab(onDelete: _confirmDeleteAnimal),
                ),
                BlocProvider(
                  create: (context) => RequestBloc(
                    dataProvider: context.read<RequestDataProvider>(),
                    scope: RequestScope.received,
                    ownerId: uid,
                  )..add(const RequestSubscriptionRequested()),
                  child: const _ReceivedRequestsTab(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MyAnimalsTab extends StatelessWidget {
  final void Function(Animal animal, AnimalBloc animalBloc) onDelete;
  const _MyAnimalsTab({required this.onDelete});

  // Pushed routes don't inherit this tab's scoped AnimalBloc, so hand it over explicitly.
  void _openForm(BuildContext context, [Animal? animal]) {
    final animalBloc = context.read<AnimalBloc>();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(value: animalBloc, child: AnimalFormScreen(existingAnimal: animal)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Novo animal', style: TextStyle(color: Colors.white)),
      ),
      body: BlocConsumer<AnimalBloc, AnimalBlocState>(
        // Only list/delete failures set status; form errors are shown by AnimalFormScreen.
        listenWhen: (previous, current) =>
            current.status == AnimalStatus.failure &&
            (previous.status != current.status || previous.errorMessage != current.errorMessage),
        listener: (context, state) => ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(state.errorMessage ?? 'Algo deu errado.'))),
        builder: (context, state) {
          if (state.status == AnimalStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status == AnimalStatus.failure && state.animals.isEmpty) {
            return Center(child: Text(state.errorMessage ?? 'Não foi possível carregar os animais.'));
          }
          if (state.animals.isEmpty) {
            return const Center(child: Text('Você ainda não cadastrou nenhum animal.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
            itemCount: state.animals.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final animal = state.animals[index];
              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                padding: const EdgeInsets.all(10),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: SizedBox(
                        width: 48,
                        height: 48,
                        child: animal.imageUrl.isEmpty
                            ? Container(color: AppColors.photoBg, child: const Icon(Icons.pets, color: AppColors.primary))
                            : Image.network(animal.imageUrl, fit: BoxFit.cover),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(animal.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                          Text('${animal.breed} · ${animal.age}', style: const TextStyle(fontSize: 12, color: AppColors.grayText)),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit, color: AppColors.link),
                      onPressed: () => _openForm(context, animal),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => onDelete(animal, context.read<AnimalBloc>()),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _ReceivedRequestsTab extends StatelessWidget {
  const _ReceivedRequestsTab();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RequestBloc, RequestBlocState>(
      builder: (context, state) {
        if (state.status == RequestLoadStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.status == RequestLoadStatus.failure && state.requests.isEmpty) {
          return Center(child: Text(state.errorMessage ?? 'Não foi possível carregar os pedidos.'));
        }
        if (state.requests.isEmpty) {
          return const Center(child: Text('Nenhum pedido de adoção recebido ainda.'));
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
                  Text('${request.animalName} — ${request.userEmail}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.phone, size: 14, color: AppColors.link),
                      const SizedBox(width: 4),
                      SelectableText(
                        request.telefone.isEmpty ? 'Telefone não informado' : _formatPhone(request.telefone),
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.link),
                      ),
                    ],
                  ),
                  Text('Residência: ${request.residencia}', style: const TextStyle(fontSize: 12, color: AppColors.grayText)),
                  Text('Disponibilidade: ${request.horasDisponiveis}h/dia', style: const TextStyle(fontSize: 12, color: AppColors.grayText)),
                  Text(request.motivo, style: const TextStyle(fontSize: 12, color: AppColors.grayText)),
                  const SizedBox(height: 8),
                  if (request.status == RequestStatus.pendente)
                    Row(
                      children: [
                        ElevatedButton(
                          onPressed: () => context.read<RequestBloc>().add(
                                RequestStatusChanged(requestId: request.id, status: RequestStatus.aceito),
                              ),
                          style: ElevatedButton.styleFrom(backgroundColor: AppColors.badgeText),
                          child: const Text('Aceitar', style: TextStyle(color: Colors.white)),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          onPressed: () => context.read<RequestBloc>().add(
                                RequestStatusChanged(requestId: request.id, status: RequestStatus.recusado),
                              ),
                          child: const Text('Recusar'),
                        ),
                      ],
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.badgeBg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(requestStatusLabel(request.status), style: const TextStyle(fontSize: 11)),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

String _formatPhone(String digits) {
  if (digits.length == 11) {
    return '(${digits.substring(0, 2)}) ${digits.substring(2, 7)}-${digits.substring(7)}';
  }
  if (digits.length == 10) {
    return '(${digits.substring(0, 2)}) ${digits.substring(2, 6)}-${digits.substring(6)}';
  }
  return digits;
}
