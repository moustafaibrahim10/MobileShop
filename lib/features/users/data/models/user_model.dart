import 'package:equatable/equatable.dart';

class UserModel extends Equatable {
  final String id;
  final String username;
  final String fullName;
  final String role;
  final String status;
  final bool isActive;
  final String createdAtUtc;
  final String? shopId;

  const UserModel({
    required this.id,
    required this.username,
    required this.fullName,
    required this.role,
    required this.status,
    required this.isActive,
    required this.createdAtUtc,
    this.shopId,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String? ?? '',
      username: json['username'] as String? ?? '',
      fullName: (json['fullName'] as String?)?.isNotEmpty == true
          ? json['fullName'] as String
          : json['username'] as String? ?? '',
      role: json['role'] as String? ?? 'Cashier',
      status: json['status'] as String? ?? 'Approved',
      isActive: json['isActive'] as bool? ?? true,
      createdAtUtc: json['createdAtUtc'] as String? ?? '',
      shopId: json['shopId'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'fullName': fullName,
      'role': role,
      'status': status,
      'isActive': isActive,
      'createdAtUtc': createdAtUtc,
      'shopId': shopId,
    };
  }

  @override
  List<Object?> get props => [
        id,
        username,
        fullName,
        role,
        status,
        isActive,
        createdAtUtc,
        shopId,
      ];
}
