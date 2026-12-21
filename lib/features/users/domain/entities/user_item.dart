import 'package:equatable/equatable.dart';

class UserItem extends Equatable {
  final String username;
  final String fullName;
  final String role;

  const UserItem({
    required this.username,
    required this.fullName,
    required this.role,
  });

  @override
  List<Object?> get props => [username, fullName, role];
}
