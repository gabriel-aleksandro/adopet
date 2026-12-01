import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/providers/auth_data_provider.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthBlocState> {
  final AuthDataProvider _authDataProvider;
  StreamSubscription? _firebaseUserSubscription;
  StreamSubscription? _appUserSubscription;

  AuthBloc({required AuthDataProvider authDataProvider})
      : _authDataProvider = authDataProvider,
        super(const AuthBlocState.unknown()) {
    on<AuthStarted>(_onStarted);
    on<AuthUserChanged>(_onUserChanged);
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthSignUpRequested>(_onSignUpRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
    on<AuthFavoriteToggled>(_onFavoriteToggled);
    on<AuthErrorCleared>(_onErrorCleared);
  }

  void _onStarted(AuthStarted event, Emitter<AuthBlocState> emit) {
    _firebaseUserSubscription?.cancel();
    _firebaseUserSubscription = _authDataProvider.firebaseUserChanges.listen((firebaseUser) {
      _appUserSubscription?.cancel();
      if (firebaseUser == null) {
        add(const AuthUserChanged(null));
        return;
      }
      _appUserSubscription = _authDataProvider.watchAppUser(firebaseUser.uid).listen(
        (appUser) => add(AuthUserChanged(appUser)),
      );
    });
  }

  void _onUserChanged(AuthUserChanged event, Emitter<AuthBlocState> emit) {
    emit(state.copyWith(
      status: event.user == null ? AuthStatus.unauthenticated : AuthStatus.authenticated,
      user: event.user,
      clearUser: event.user == null,
      clearError: true,
      // signUp fires a null user before the users doc exists; the handler's catch resets on failure
      isSubmitting: event.user == null ? state.isSubmitting : false,
    ));
  }

  Future<void> _onLoginRequested(AuthLoginRequested event, Emitter<AuthBlocState> emit) async {
    emit(state.copyWith(isSubmitting: true, clearError: true));
    try {
      await _authDataProvider.signIn(event.email, event.password);
    } catch (e) {
      emit(state.copyWith(isSubmitting: false, errorMessage: _friendlyMessage(e)));
    }
  }

  Future<void> _onSignUpRequested(AuthSignUpRequested event, Emitter<AuthBlocState> emit) async {
    emit(state.copyWith(isSubmitting: true, clearError: true));
    try {
      await _authDataProvider.signUp(
        email: event.email,
        password: event.password,
        displayName: event.displayName,
        role: event.role,
      );
    } catch (e) {
      emit(state.copyWith(isSubmitting: false, errorMessage: _friendlyMessage(e)));
    }
  }

  Future<void> _onLogoutRequested(AuthLogoutRequested event, Emitter<AuthBlocState> emit) async {
    await _authDataProvider.signOut();
  }

  Future<void> _onFavoriteToggled(AuthFavoriteToggled event, Emitter<AuthBlocState> emit) async {
    final user = state.user;
    if (user == null) return;
    final willBeFavorite = !user.isFavorite(event.animalId);
    await _authDataProvider.setFavorite(user.uid, event.animalId, willBeFavorite);
  }

  void _onErrorCleared(AuthErrorCleared event, Emitter<AuthBlocState> emit) {
    emit(state.copyWith(clearError: true));
  }

  String _friendlyMessage(Object error) {
    final text = error.toString();
    if (text.contains('user-not-found') || text.contains('wrong-password') || text.contains('invalid-credential')) {
      return 'E-mail ou senha inválidos.';
    }
    if (text.contains('email-already-in-use')) {
      return 'Já existe uma conta com esse e-mail.';
    }
    if (text.contains('sem cadastro completo')) {
      return 'Cadastro incompleto. Crie a conta novamente com o mesmo e-mail e senha.';
    }
    if (text.contains('weak-password')) {
      return 'Senha muito fraca. Use ao menos 6 caracteres.';
    }
    return 'Não foi possível completar a operação. Tente novamente.';
  }

  @override
  Future<void> close() {
    _firebaseUserSubscription?.cancel();
    _appUserSubscription?.cancel();
    return super.close();
  }
}
