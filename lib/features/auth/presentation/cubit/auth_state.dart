import 'package:equatable/equatable.dart';
import '../../domain/entities/authenticated_user.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class Authenticated extends AuthState {
  final AuthenticatedUser user;

  const Authenticated(this.user);

  @override
  List<Object?> get props => [user];
}

class AuthPendingApproval extends AuthState {
  final AuthenticatedUser user;

  const AuthPendingApproval(this.user);

  @override
  List<Object?> get props => [user];
}

class AuthRejected extends AuthState {
  final AuthenticatedUser user;

  const AuthRejected(this.user);

  @override
  List<Object?> get props => [user];
}

class AuthSuspended extends AuthState {
  final AuthenticatedUser user;

  const AuthSuspended(this.user);

  @override
  List<Object?> get props => [user];
}

class Unauthenticated extends AuthState {}

class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}
