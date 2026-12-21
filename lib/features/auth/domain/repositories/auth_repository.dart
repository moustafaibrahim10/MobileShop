import '../entities/authenticated_user.dart';

abstract class AuthRepository {
  Future<AuthenticatedUser> login({required String username, required String password});
  Future<AuthenticatedUser> registerManager({
    required String fullName,
    required String username,
    required String password,
    required String shopName,
  });
  Future<void> logout();
  Future<AuthenticatedUser?> getCurrentUser();
  Future<AuthenticatedUser> getProfile();
}
