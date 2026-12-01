import 'package:equatable/equatable.dart';

import '../../data/models/app_user.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthBlocState extends Equatable {
  final AuthStatus status;
  final AppUser? user;
  final String? errorMessage;
  final bool isSubmitting;

  const AuthBlocState({
    this.status = AuthStatus.unknown,
    this.user,
    this.errorMessage,
    this.isSubmitting = false,
  });

  const AuthBlocState.unknown() : this();

  AuthBlocState copyWith({
    AuthStatus? status,
    AppUser? user,
    bool clearUser = false,
    String? errorMessage,
    bool clearError = false,
    bool? isSubmitting,
  }) {
    return AuthBlocState(
      status: status ?? this.status,
      user: clearUser ? null : (user ?? this.user),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }

  @override
  List<Object?> get props => [status, user, errorMessage, isSubmitting];
}
