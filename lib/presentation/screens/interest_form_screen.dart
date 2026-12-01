import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app_colors.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/request/request_bloc.dart';
import '../../bloc/request/request_event.dart';
import '../../bloc/request/request_state.dart';
import '../../data/models/adoption_request.dart';
import '../../data/models/animal.dart';
import 'confirmation_screen.dart';

enum _Residencia { casaComQuintal, casaSemQuintal, apartamento }

class InterestFormScreen extends StatefulWidget {
  final Animal animal;
  final AdoptionRequest? existingRequest;

  const InterestFormScreen({super.key, required this.animal, this.existingRequest});

  @override
  State<InterestFormScreen> createState() => _InterestFormScreenState();
}

class _InterestFormScreenState extends State<InterestFormScreen> {
  _Residencia _residencia = _Residencia.casaComQuintal;
  bool _teveOutrosAnimais = false;
  bool _moradoresConcordam = true;
  double _horasDisponiveis = 4;
  final _motivoController = TextEditingController();
  final _telefoneController = TextEditingController();
  String? _telefoneError;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingRequest;
    if (existing != null) {
      _teveOutrosAnimais = existing.teveOutrosAnimais;
      _moradoresConcordam = existing.moradoresConcordam;
      _horasDisponiveis = existing.horasDisponiveis.toDouble();
      _motivoController.text = existing.motivo;
      _telefoneController.text = existing.telefone;
      _residencia = _residenciaFromLabel(existing.residencia);
    }
  }

  @override
  void dispose() {
    _motivoController.dispose();
    _telefoneController.dispose();
    super.dispose();
  }

  _Residencia _residenciaFromLabel(String label) {
    switch (label) {
      case 'Casa sem quintal':
        return _Residencia.casaSemQuintal;
      case 'Apartamento':
        return _Residencia.apartamento;
      default:
        return _Residencia.casaComQuintal;
    }
  }

  Future<void> _handleSubmit() async {
    final isEditing = widget.existingRequest != null;
    final digits = _telefoneController.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 10 || digits.length > 11) {
      setState(() => _telefoneError = 'Informe um telefone com DDD (10 ou 11 dígitos)');
      return;
    }
    setState(() => _telefoneError = null);
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(isEditing ? 'Confirmar alteração?' : 'Confirmar envio?'),
        content: Text(
          isEditing
              ? 'Suas alterações no pedido de adoção de ${widget.animal.name} serão salvas.'
              : 'Seu interesse em adotar ${widget.animal.name} será enviado ao protetor responsável. Deseja continuar?',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: Text(isEditing ? 'Salvar' : 'Enviar', style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmar != true || !mounted) return;

    final authUser = context.read<AuthBloc>().state.user!;
    final requestBloc = context.read<RequestBloc>();

    if (isEditing) {
      final updated = widget.existingRequest!.copyWith(
        telefone: digits,
        residencia: _residenciaLabel(),
        teveOutrosAnimais: _teveOutrosAnimais,
        moradoresConcordam: _moradoresConcordam,
        horasDisponiveis: _horasDisponiveis.round(),
        motivo: _motivoController.text.trim(),
      );
      requestBloc.add(RequestUpdateRequested(updated));
    } else {
      final request = AdoptionRequest(
        id: '',
        animalId: widget.animal.id,
        animalName: widget.animal.name,
        protetorId: widget.animal.protetorId,
        userId: authUser.uid,
        userEmail: authUser.email,
        telefone: digits,
        residencia: _residenciaLabel(),
        teveOutrosAnimais: _teveOutrosAnimais,
        moradoresConcordam: _moradoresConcordam,
        horasDisponiveis: _horasDisponiveis.round(),
        motivo: _motivoController.text.trim(),
      );
      requestBloc.add(RequestCreateRequested(request));
    }

  }

  void _handleBlocState(BuildContext context, RequestBlocState state) {
    final isEditing = widget.existingRequest != null;
    if (state.submitted) {
      if (isEditing) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pedido atualizado com sucesso.')),
        );
        Navigator.of(context).pop();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Interesse em ${widget.animal.name} enviado com sucesso!')),
        );
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => ConfirmationScreen(animal: widget.animal)),
        );
      }
      return;
    }
    if (state.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.errorMessage!)));
    }
  }

  String _residenciaLabel() {
    switch (_residencia) {
      case _Residencia.casaComQuintal:
        return 'Casa com quintal';
      case _Residencia.casaSemQuintal:
        return 'Casa sem quintal';
      case _Residencia.apartamento:
        return 'Apartamento';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingRequest != null;
    return BlocListener<RequestBloc, RequestBlocState>(
      listenWhen: (previous, current) =>
          (!previous.submitted && current.submitted) ||
          (current.errorMessage != null && previous.errorMessage != current.errorMessage),
      listener: _handleBlocState,
      child: Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              color: AppColors.primary,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  Column(
                    children: [
                      Text(
                        isEditing ? 'Editar pedido — ${widget.animal.name}' : 'Quero adotar o ${widget.animal.name}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 2),
                      const Text('Conte um pouco sobre você', style: TextStyle(color: Colors.white70, fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const Text('Telefone para contato', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _telefoneController,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(11)],
                    decoration: InputDecoration(
                      hintText: 'DDD + número, ex: 19999998888',
                      helperText: 'O protetor usará este número para falar com você',
                      errorText: _telefoneError,
                      prefixIcon: const Icon(Icons.phone),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  const Divider(height: 32),
                  const Text('Tipo de residência', style: TextStyle(fontWeight: FontWeight.bold)),
                  RadioListTile<_Residencia>(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Casa com quintal'),
                    value: _Residencia.casaComQuintal,
                    groupValue: _residencia,
                    activeColor: AppColors.primary,
                    onChanged: (v) => setState(() => _residencia = v!),
                  ),
                  RadioListTile<_Residencia>(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Casa sem quintal'),
                    value: _Residencia.casaSemQuintal,
                    groupValue: _residencia,
                    activeColor: AppColors.primary,
                    onChanged: (v) => setState(() => _residencia = v!),
                  ),
                  RadioListTile<_Residencia>(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Apartamento'),
                    value: _Residencia.apartamento,
                    groupValue: _residencia,
                    activeColor: AppColors.primary,
                    onChanged: (v) => setState(() => _residencia = v!),
                  ),
                  const Divider(height: 32),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Já teve outros animais?', style: TextStyle(fontWeight: FontWeight.bold)),
                    value: _teveOutrosAnimais,
                    activeColor: AppColors.primary,
                    onChanged: (v) => setState(() => _teveOutrosAnimais = v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Todos os moradores concordam?', style: TextStyle(fontWeight: FontWeight.bold)),
                    value: _moradoresConcordam,
                    activeColor: AppColors.primary,
                    onChanged: (v) => setState(() => _moradoresConcordam = v),
                  ),
                  const Divider(height: 32),
                  Text('Tempo disponível por dia: ${_horasDisponiveis.round()}h', style: const TextStyle(fontWeight: FontWeight.bold)),
                  Slider(
                    value: _horasDisponiveis,
                    min: 0,
                    max: 8,
                    divisions: 8,
                    activeColor: AppColors.primary,
                    label: '${_horasDisponiveis.round()}h',
                    onChanged: (v) => setState(() => _horasDisponiveis = v),
                  ),
                  const SizedBox(height: 16),
                  const Text('Motivo da adoção', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _motivoController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: 'Quero companhia para minha família...',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: context.watch<RequestBloc>().state.isSubmitting ? null : _handleSubmit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text(
                        isEditing ? 'Salvar alterações' : 'Enviar interesse',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
    );
  }
}
