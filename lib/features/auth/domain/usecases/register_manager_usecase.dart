import '../entities/authenticated_user.dart';
import '../repositories/auth_repository.dart';

class RegisterManagerUseCase {
  final AuthRepository repository;

  RegisterManagerUseCase(this.repository);

  Future<AuthenticatedUser> call({
    required String fullName,
    required String username,
    required String password,
    required String shopName,
  }) async {
    return await repository.registerManager(
      fullName: fullName,
      username: username,
      password: password,
      shopName: shopName,
    );
  }
}
