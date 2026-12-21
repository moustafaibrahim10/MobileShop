import '../entities/authenticated_user.dart';
import '../repositories/auth_repository.dart';

class GetCurrentUserUseCase {
  final AuthRepository repository;

  GetCurrentUserUseCase(this.repository);

  Future<AuthenticatedUser?> call() async {
    return await repository.getCurrentUser();
  }
}
