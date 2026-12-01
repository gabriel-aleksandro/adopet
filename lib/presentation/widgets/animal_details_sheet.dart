import 'package:flutter/material.dart';

import '../../app_colors.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/auth/auth_state.dart';
import '../../bloc/request/request_bloc.dart';
import '../../data/models/animal.dart';
import '../../data/providers/request_data_provider.dart';
import '../screens/interest_form_screen.dart';
import '../screens/login_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AnimalDetailsSheet extends StatelessWidget {
  final Animal animal;

  const AnimalDetailsSheet({super.key, required this.animal});

  Future<void> _handleAdoptTap(BuildContext context) async {
    final authBloc = context.read<AuthBloc>();
    final navigator = Navigator.of(context);
    final requestProvider = context.read<RequestDataProvider>();
    if (authBloc.state.status != AuthStatus.authenticated) {
      final loggedIn = await navigator.push<bool>(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
      if (loggedIn != true) return;
    }
    final user = authBloc.state.user;
    if (user == null) return;
    navigator.pop();
    navigator.push(
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (_) => RequestBloc(
            dataProvider: requestProvider,
            scope: RequestScope.mine,
            ownerId: user.uid,
          ),
          child: InterestFormScreen(animal: animal),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 64,
                  height: 64,
                  child: animal.imageUrl.isEmpty
                      ? Container(color: AppColors.photoBg, child: const Icon(Icons.pets, color: AppColors.primary))
                      : Image.network(
                          animal.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              Container(color: AppColors.photoBg, child: const Icon(Icons.pets, color: AppColors.primary)),
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(animal.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Text(
                      '${animal.breed} · ${animal.age} · ${animal.city}',
                      style: const TextStyle(color: AppColors.grayText, fontSize: 12),
                    ),
                    Text(
                      'Protetor: ${animal.protetorName}',
                      style: const TextStyle(color: AppColors.grayText, fontSize: 11),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.badgeBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(animal.healthBadge, style: const TextStyle(fontSize: 11, color: AppColors.badgeText)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            animal.description.isEmpty
                ? 'Este animal está disponível para adoção responsável. Entre em contato para saber mais.'
                : animal.description,
            style: const TextStyle(height: 1.4),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _handleAdoptTap(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: Text(
                'Quero adotar o ${animal.name}',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
