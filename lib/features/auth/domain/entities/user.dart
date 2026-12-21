import 'package:equatable/equatable.dart';

class User extends Equatable {
  final String id;
  final String email;
  final String name;
  final String shopName;
  final String role;

  const User({
    required this.id,
    required this.email,
    required this.name,
    required this.shopName,
    this.role = 'Manager',
  });

  @override
  List<Object?> get props => [id, email, name, shopName, role];
}
