import 'package:equatable/equatable.dart';
import '../../data/models/user_model.dart';

abstract class UsersState extends Equatable {
  const UsersState();

  @override
  List<Object?> get props => [];
}

class UsersInitial extends UsersState {}

class UsersLoading extends UsersState {}

class UsersLoaded extends UsersState {
  final List<UserModel> users;

  const UsersLoaded(this.users);

  @override
  List<Object?> get props => [users];
}

class UserDetailLoaded extends UsersState {
  final UserModel user;

  const UserDetailLoaded(this.user);

  @override
  List<Object?> get props => [user];
}

class UserCreatedSuccess extends UsersState {
  final String message;

  const UserCreatedSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class UsersError extends UsersState {
  final String message;

  const UsersError(this.message);

  @override
  List<Object?> get props => [message];
}
