import 'package:equatable/equatable.dart';
import '../../domain/entities/account.dart';

abstract class AccountsState extends Equatable {
  const AccountsState();

  @override
  List<Object?> get props => [];
}

class AccountsInitial extends AccountsState {}

class AccountsLoading extends AccountsState {}

class AccountsLoaded extends AccountsState {
  final List<Account> accounts;

  const AccountsLoaded(this.accounts);

  List<Account> get cashDrawers => accounts.where((a) => a.isCashDrawer).toList();
  List<Account> get vodafoneWallets => accounts.where((a) => a.type.toLowerCase().contains('vodafone')).toList();
  List<Account> get fawryMachines => accounts.where((a) => a.type.toLowerCase().contains('fawry')).toList();

  @override
  List<Object?> get props => [accounts];
}

class AccountsEmpty extends AccountsState {}

class AccountsError extends AccountsState {
  final String message;

  const AccountsError(this.message);

  @override
  List<Object?> get props => [message];
}

class AccountOperationSuccess extends AccountsState {
  final String message;

  const AccountOperationSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class AccountsActionError extends AccountsLoaded {
  final String errorMessage;

  const AccountsActionError({
    required this.errorMessage,
    required List<Account> accounts,
  }) : super(accounts);

  @override
  List<Object?> get props => [errorMessage, accounts];
}
