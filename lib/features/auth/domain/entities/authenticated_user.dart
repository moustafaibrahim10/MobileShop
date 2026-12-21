import 'package:equatable/equatable.dart';

enum UserRole {
  manager,
  cashier,
  superAdmin;

  static UserRole fromString(String? roleStr) {
    if (roleStr == null) return UserRole.manager;
    final normalized = roleStr.toLowerCase().trim();
    if (normalized == 'shopadmin' || normalized == 'manager') {
      return UserRole.manager;
    } else if (normalized == 'cashier') {
      return UserRole.cashier;
    } else if (normalized == 'superadmin' || normalized == 'admin') {
      return UserRole.superAdmin;
    }
    return UserRole.manager;
  }

  String get displayName {
    switch (this) {
      case UserRole.manager:
        return 'Manager (ShopAdmin)';
      case UserRole.cashier:
        return 'Cashier';
      case UserRole.superAdmin:
        return 'Super Admin';
    }
  }

  String get backendValue {
    switch (this) {
      case UserRole.manager:
        return 'ShopAdmin';
      case UserRole.cashier:
        return 'Cashier';
      case UserRole.superAdmin:
        return 'SuperAdmin';
    }
  }
}

enum UserStatus {
  active,
  pending,
  rejected,
  suspended;

  static UserStatus fromString(String? statusStr) {
    if (statusStr == null) return UserStatus.active;
    final normalized = statusStr.toLowerCase().trim();
    if (normalized == 'pending') return UserStatus.pending;
    if (normalized == 'rejected') return UserStatus.rejected;
    if (normalized == 'suspended') return UserStatus.suspended;
    if (normalized == 'approved' || normalized == 'active' || normalized == 'true') return UserStatus.active;
    return UserStatus.active;
  }

  String get displayName {
    switch (this) {
      case UserStatus.active:
        return 'Active / Approved';
      case UserStatus.pending:
        return 'Pending Approval';
      case UserStatus.rejected:
        return 'Rejected';
      case UserStatus.suspended:
        return 'Suspended';
    }
  }
}

class AuthenticatedUser extends Equatable {
  final String userId;
  final String username;
  final UserRole role;
  final UserStatus status;
  final String shopId;
  final String shopName;
  final String accessToken;

  const AuthenticatedUser({
    required this.userId,
    required this.username,
    required this.role,
    required this.status,
    required this.shopId,
    required this.shopName,
    required this.accessToken,
  });

  @override
  List<Object?> get props => [userId, username, role, status, shopId, shopName, accessToken];
}
