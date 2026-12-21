import '../repositories/users_repository.dart';

class CreateEmployeeUseCase {
  final UsersRepository repository;

  CreateEmployeeUseCase(this.repository);

  Future<void> call({
    required String username,
    required String password,
    required String fullName,
    required String role,
  }) async {
    return await repository.createEmployee(
      username: username,
      password: password,
      fullName: fullName,
      role: role,
    );
  }
}
